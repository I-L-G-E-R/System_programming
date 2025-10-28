format ELF64
public _start

BUFFER_SIZE equ 4096
SENTENCE_BUFFER_SIZE equ BUFFER_SIZE * 2

section '.text' executable

include 'func.asm'

_start:
    pop    rcx
    cmp    rcx, 3
    jne    wrong_args

    pop    rdi
    pop    rdi
    pop    rsi

    mov    [file_in_name], rdi
    mov    [file_out_name], rsi

    mov    rax, 2
    mov    rdi, [file_in_name]
    mov    rsi, 0
    mov    rdx, 0
    syscall
    cmp    rax, 0
    jl     open_error_in
    mov    [fd_in], rax

    mov    rax, 2
    mov    rdi, [file_out_name]
    mov    rsi, 1 or 64 or 512
    mov    rdx, 0644o
    syscall
    cmp    rax, 0
    jl     open_error_out
    mov    [fd_out], rax

    mov    qword [sentence_len], 0

.read_loop:
    mov    rax, 0
    mov    rdi, [fd_in]
    mov    rsi, read_buffer
    mov    rdx, BUFFER_SIZE
    syscall
    cmp    rax, 0
    jle    .end_of_file

    mov    rbx, rax
    mov    rcx, 0

.process_chunk_loop:
    cmp    rcx, rbx
    je     .read_loop

    mov    rdi, [sentence_len]
    cmp    rdi, SENTENCE_BUFFER_SIZE - 1
    jae    sentence_too_long_error

    mov    al, [read_buffer + rcx]
    mov    [sentence_buffer + rdi], al
    inc    qword [sentence_len]

    cmp    al, '.'
    je     .sentence_end
    cmp    al, '!'
    je     .sentence_end
    cmp    al, '?'
    je     .sentence_end

.continue_loop:
    inc    rcx
    jmp    .process_chunk_loop

.sentence_end:
    call   reverse_and_write_sentence
    mov    qword [sentence_len], 0
    jmp    .continue_loop

.end_of_file:
    cmp    qword [sentence_len], 0
    je     .close_files
    call   reverse_and_write_sentence

.close_files:
    mov    rax, 3
    mov    rdi, [fd_in]
    syscall

    mov    rax, 3
    mov    rdi, [fd_out]
    syscall

    call   exit

reverse_and_write_sentence:
    push   rax
    push   rcx
    push   rdi
    push   rsi
    push   rdx

    mov    rcx, [sentence_len]
    cmp    rcx, 0
    je     .write_reverse_done

.write_reverse_loop:
    dec    rcx
    mov    al, [sentence_buffer + rcx]
    mov    [char_buffer], al

    push   rcx

    mov    rax, 1
    mov    rdi, [fd_out]
    mov    rsi, char_buffer
    mov    rdx, 1
    syscall

    pop    rcx

    cmp    rcx, 0
    jne    .write_reverse_loop

.write_reverse_done:
    pop    rdx
    pop    rsi
    pop    rdi
    pop    rcx
    pop    rax
    ret

wrong_args:
    mov    rsi, wrong_args_msg
    call   print_str
    mov    rdi, 1
    call   exit

open_error_in:
    mov    rsi, open_error_msg
    call   print_str
    mov    rdi, [file_in_name]
    mov    rsi, rdi
    call   print_str
    call   new_line
    mov    rdi, 1
    call   exit

open_error_out:
    mov    rsi, open_error_msg
    call   print_str
    mov    rdi, [file_out_name]
    mov    rsi, rdi
    call   print_str
    call   new_line
    mov    rdi, 1
    call   exit

sentence_too_long_error:
    mov    rsi, sentence_too_long_msg
    call   print_str
    mov    rdi, 1
    call   exit

section '.data' writeable

wrong_args_msg         db 'Использование: ./10 <входной_файл> <выходной_файл>', 0xA, 0
open_error_msg         db 'Ошибка: не удалось открыть файл: ', 0
sentence_too_long_msg  db 'Ошибка: Входной файл содержит предложение, которое слишком длинное для обработки.', 0xA, 0

file_in_name    dq 0
file_out_name   dq 0
fd_in           dq 0
fd_out          dq 0
sentence_len    dq 0

section '.bss' writeable

read_buffer     rb BUFFER_SIZE
sentence_buffer rb SENTENCE_BUFFER_SIZE
char_buffer     rb 1

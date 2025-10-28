format ELF64
public _start

section '.text' executable

_start:
    pop    rcx
    cmp    rcx, 2
    jne    error_args

    mov    rsi, [rsp+8]
    movzx  rdi, byte [rsi]
    call   number_to_string_and_print    ;((((c*b)+a)-b)/c)

    mov    rax, 60
    xor    rdi, rdi
    syscall

number_to_string_and_print:
    mov    rbx, buffer + 10
    mov    byte [rbx], 10
    dec    rbx
    mov    rax, rdi
    mov    rcx, 10 ;делитель
.convert_loop:
    xor    rdx, rdx
    div    rcx
    add    rdx, '0'
    mov    [rbx], dl
    dec    rbx
    test   rax, rax
    jnz    .convert_loop

    inc    rbx
    mov    rsi, rbx
    mov    rdx, buffer + 11
    sub    rdx, rsi
    mov    rax, 1
    mov    rdi, 1
    syscall
    ret

error_args:
    mov    rax, 1
    mov    rdi, 1
    mov    rsi, err_msg
    mov    rdx, err_msg_len
    syscall
    mov    rax, 60
    mov    rdi, 1
    syscall

section '.data' writable

err_msg: db 'Ошибка: Укажите один символ в качестве аргумента.', 10
err_msg_len = $ - err_msg
buffer: rb 11

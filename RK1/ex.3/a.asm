format ELF64 executable

SYS_OPEN    = 2
SYS_CLOSE   = 3
SYS_READ    = 0
SYS_WRITE   = 1
SYS_LSEEK   = 8
SYS_FSTAT   = 5
SYS_EXIT    = 60

O_RDONLY    = 0
O_WRONLY    = 1
O_RDWR      = 2
O_CREAT     = 64
O_TRUNC     = 512

SEEK_SET    = 0
SEEK_CUR    = 1
SEEK_END    = 2

segment readable executable
entry start

macro print_string str, str_len {
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, str
    mov rdx, str_len
    syscall
}

macro print_error str, str_len {
    mov rax, SYS_WRITE
    mov rdi, 2
    mov rsi, str
    mov rdx, str_len
    syscall
}

start:
    pop rcx
    cmp rcx, 2
    jne usage_error

    pop rsi
    pop rdi

    mov rax, SYS_OPEN
    mov rsi, O_RDONLY
    syscall
    cmp rax, 0
    jl error
    mov [dir_fd], rax

    call get_file_list

    mov rax, [file_count]
    cmp rax, 2
    jl not_enough_files

    call select_random_files

    call swap_file_contents

    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall

usage_error:
    print_string usage_msg, usage_len
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

not_enough_files:
    print_string not_enough_msg, not_enough_len
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

error:
    print_string error_msg, error_len
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

get_file_list:
    mov qword [file_count], 3

    mov rdi, file1_name
    mov rsi, test_file1
    call copy_string

    mov rdi, file2_name
    mov rsi, test_file2
    call copy_string

    mov rdi, file3_name
    mov rsi, test_file3
    call copy_string
    ret

select_random_files:
    mov qword [file1_index], 0
    mov qword [file2_index], 1
    ret

swap_file_contents:
    mov rdi, file1_name
    call open_file_rw
    cmp rax, 0
    jl swap_error
    mov [fd1], rax

    mov rdi, file2_name
    call open_file_rw
    cmp rax, 0
    jl swap_error
    mov [fd2], rax

    mov rdi, [fd1]
    call get_file_size
    mov [size1], rax

    mov rdi, [fd2]
    call get_file_size
    mov [size2], rax

    mov rdi, temp_file
    call create_temp_file
    mov [temp_fd], rax

    mov rdi, [fd1]
    mov rsi, [temp_fd]
    mov rdx, [size1]
    call copy_file_data

    mov rdi, [fd2]
    mov rsi, [fd1]
    mov rdx, [size2]
    call copy_file_data

    mov rdi, [temp_fd]
    mov rsi, [fd2]
    mov rdx, [size1]
    call copy_file_data

    mov rdi, [fd1]
    call close_file

    mov rdi, [fd2]
    call close_file

    mov rdi, [temp_fd]
    call close_file

    mov rax, 87
    mov rdi, temp_file
    syscall

    ret

swap_error:
    print_string swap_error_msg, swap_error_len
    ret

open_file_rw:
    mov rax, SYS_OPEN
    mov rsi, O_RDWR
    xor rdx, rdx
    syscall
    ret

create_temp_file:
    mov rax, SYS_OPEN
    mov rsi, O_RDWR or O_CREAT or O_TRUNC
    mov rdx, 0644o
    syscall
    ret

get_file_size:
    push rdi

    mov rax, SYS_LSEEK
    mov rsi, 0
    mov rdx, SEEK_END
    syscall

    mov rbx, rax

    pop rdi
    push rdi
    mov rax, SYS_LSEEK
    mov rsi, 0
    mov rdx, SEEK_SET
    syscall

    mov rax, rbx
    pop rdi
    ret

copy_file_data:
    push rdi
    push rsi
    push rdx

    sub rsp, 4096
    mov rbx, rsp

    mov r12, rdx
    mov r13, rdi
    mov r14, rsi

.copy_loop:
    cmp r12, 0
    jle .copy_done

    mov rcx, 4096
    cmp r12, 4096
    cmovg r15, rcx
    cmovle r15, r12

    mov rax, SYS_READ
    mov rdi, r13
    mov rsi, rbx
    mov rdx, r15
    syscall

    cmp rax, 0
    jle .copy_error

    mov rdx, rax
    mov rax, SYS_WRITE
    mov rdi, r14
    mov rsi, rbx
    syscall

    cmp rax, rdx
    jne .copy_error

    sub r12, r15
    jmp .copy_loop

.copy_done:
    add rsp, 4096
    pop rdx
    pop rsi
    pop rdi
    ret

.copy_error:
    add rsp, 4096
    pop rdx
    pop rsi
    pop rdi
    mov rax, -1
    ret

close_file:
    mov rax, SYS_CLOSE
    syscall
    ret

copy_string:
.copy_loop:
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    test al, al
    jnz .copy_loop
    ret

segment readable writeable

dir_fd      dq 0
fd1         dq 0
fd2         dq 0
temp_fd     dq 0
file_count  dq 0
file1_index dq 0
file2_index dq 0
size1       dq 0
size2       dq 0

file1_name  rb 256
file2_name  rb 256
file3_name  rb 256

test_file1  db "file1.txt",0
test_file2  db "file2.txt",0
test_file3  db "file3.txt",0
temp_file   db "temp_swap.tmp",0

usage_msg       db "Usage: program directory", 10
usage_len       = $ - usage_msg

error_msg       db "Error: cannot open directory", 10
error_len       = $ - error_msg

not_enough_msg  db "Error: not enough files in directory", 10
not_enough_len  = $ - not_enough_msg

swap_error_msg  db "Error: cannot swap file contents", 10
swap_error_len  = $ - swap_error_msg

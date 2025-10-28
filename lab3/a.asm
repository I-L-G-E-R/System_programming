format ELF64
public _start

section '.text' executable

_start:
    pop    rcx
    cmp    rcx, 4
    jne    error_args

    mov    rdi, [rsp+8]
    call   string_to_int
    mov    r12, rax

    mov    rdi, [rsp+16]
    call   string_to_int
    mov    r13, rax

    mov    rdi, [rsp+24]
    call   string_to_int
    mov    r14, rax

    test   r14, r14
    jz     error_div_zero

    mov    rax, r14
    imul   rax, r13
    add    rax, r12
    sub    rax, r13

    cqo
    idiv   r14

    mov    rdi, rax
    call   int_to_string

    mov    rax, 60
    xor    rdi, rdi
    syscall

string_to_int:
    xor    rax, rax
    mov    rcx, 1 ; флаг +
    cmp    byte [rdi], '-'
    jne    .loop
    mov    rcx, -1
    inc    rdi
.loop:
            ;проверки
    movzx  rdx, byte [rdi]
    cmp    rdx, '0'
    jb     .done
    cmp    rdx, '9'
    ja     .done

    sub    rdx, '0'
    imul   rax, 10
    add    rax, rdx
    inc    rdi
    jmp    .loop
.done:
    imul   rax, rcx
    ret

int_to_string:
    mov    rbx, result_buffer + 20
    mov    byte [rbx], 10
    dec    rbx

    ;проверка знака
    mov    rax, rdi
    mov    rcx, 10
    cmp    rax, 0
    jge    .convert_loop

    neg    rax

    push   rax
    mov    rax, 1
    mov    rdi, 1
    mov    rsi, minus_sign
    mov    rdx, 1
    syscall
    pop    rax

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
    mov    rdx, result_buffer + 21
    sub    rdx, rsi

    mov    rax, 1
    mov    rdi, 1
    syscall
    ret

error_args:
    mov    rax, 1
    mov    rdi, 1
    mov    rsi, err_msg_args
    mov    rdx, err_msg_args_len
    syscall
    jmp    exit_error

error_div_zero:
    mov    rax, 1
    mov    rdi, 1
    mov    rsi, err_msg_div
    mov    rdx, err_msg_div_len
    syscall
    jmp    exit_error

exit_error:
    mov    rax, 60
    mov    rdi, 1
    syscall

section '.data' writable

err_msg_args: db 'Ошибка: Укажите три целочисленных аргумента a, b и c.', 10
err_msg_args_len = $ - err_msg_args

err_msg_div: db 'Ошибка: Деление на ноль.', 10
err_msg_div_len = $ - err_msg_div

minus_sign: db '-'
result_buffer: rb 21

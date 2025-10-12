format elf64
public _start

section '.data' writable
    prompt db "Enter n: ", 0
    result db "Sum: ", 0
    newline db 10, 0

section '.bss' writable
    buffer rb 16
    number rd 1
    sum rd 1

section '.text' executable

_start:
    ; Вывод приглашения
    mov rax, 1
    mov rdi, 1
    mov rsi, prompt
    mov rdx, 9
    syscall

    ; Ввод числа n
    mov rax, 0
    mov rdi, 0
    mov rsi, buffer
    mov rdx, 16
    syscall

    ; Преобразование строки в число
    call parse_uint
    mov [number], eax

    ; Вычисление суммы
    call calculate_sum

    ; Вывод результата
    mov rax, 1
    mov rdi, 1
    mov rsi, result
    mov rdx, 6
    syscall

    ; Преобразование и вывод числа
    mov eax, [sum]
    call print_int
    call print_newline

    ; Завершение программы
    mov rax, 60
    mov rdi, 0
    syscall

; Парсинг беззнакового числа из буфера
parse_uint:
    xor eax, eax
    mov rsi, buffer
.next_char:
    movzx ecx, byte [rsi]
    cmp cl, 10
    je .done
    cmp cl, 0
    je .done
    cmp cl, '0'
    jb .done
    cmp cl, '9'
    ja .done
    sub cl, '0'
    imul eax, 10
    add eax, ecx
    inc rsi
    jmp .next_char
.done:
    ret

; Вывод числа (упрощенная версия)
print_int:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    mov rdi, buffer
    mov ebx, 10

    ; Проверка на отрицательное число
    test eax, eax
    jns .positive
    push rax
    ; Вывод знака минус
    mov rax, 1
    mov rdi, 1
    mov rsi, minus_sign
    mov rdx, 1
    syscall
    pop rax
    neg eax
    mov rdi, buffer

.positive:
    ; Преобразование числа в строку
    mov rsi, buffer + 15
    mov byte [rsi], 0

    test eax, eax
    jnz .convert
    dec rsi
    mov byte [rsi], '0'
    jmp .print

.convert:
    xor edx, edx
    div ebx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test eax, eax
    jnz .convert

.print:
    ; Вывод числа
    mov rax, 1
    mov rdi, 1
    mov rdx, buffer + 16
    sub rdx, rsi
    syscall

    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

; Вывод новой строки
print_newline:
    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall
    ret

; Вычисление суммы ряда
calculate_sum:
    mov dword [sum], 0
    mov ecx, 1          ; i = 1
    mov edx, 1          ; sign = +1

.loop:
    cmp ecx, [number]
    jg .done

    ; Добавляем число с текущим знаком
    mov eax, ecx
    imul eax, edx
    add [sum], eax

    ; Меняем знак каждые 2 числа
    test ecx, 1         ; проверяем четность i
    jz .change_sign     ; если i четное, меняем знак

.next:
    inc ecx
    jmp .loop

.change_sign:
    neg edx             ; меняем знак
    jmp .next

.done:
    ret

section '.data' writable
    minus_sign db '-', 0

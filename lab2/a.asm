format ELF64

public _start

section '.bss' writable
    S db 'AMVtdiYVETHnNhuYwnWDVBqL'
    rev_S db 24 dup ?

    N=66
    M=6
    K=11
    matrix db (M*2+1)*K dup ?


section '.data'
    symbol equ '+'
    D = 1+8*N

    sqrt_D = 1
    while sqrt_D * sqrt_D <= D
        sqrt_D = sqrt_D + 1
    end while
    sqrt_D = sqrt_D - 1
    ind = (sqrt_D - 1) / 2

    out_begin db (3*ind+6)*2 dup ?

    N4=5277616985
    result db 16 dup ?  ; буфер для результата


section '.text' executable
_start:

;=================================================
;task1
;=================================================

    mov rsi, S + 23
    mov rdi, rev_S
    mov rcx, 24

.reverse_loop:
    mov al, [rsi]
    mov [rdi], al
    dec rsi
    inc rdi
    dec rcx
    jnz .reverse_loop

    mov byte [rev_S + 24], 0xA

    mov rax, 1           ; sys_write
    mov rdi, 1           ; stdout
    mov rsi, rev_S       ; buffer
    mov rdx, 25          ; size (24 символов + \n)
    syscall

;=================================================
;task2
;=================================================

    mov rdi, matrix
    mov rcx, K           ; количество строк

.column_iter:
    push rcx
    mov rcx, M           ; количество столбцов

.str_iter:
    mov byte [rdi], symbol  ; символ
    inc rdi
    mov byte [rdi], ' '  ; пробел
    inc rdi
    dec rcx
    jnz .str_iter

    mov byte [rdi], 0xA  ; новая строка
    inc rdi
    pop rcx
    dec rcx
    jnz .column_iter


    mov rax, 1           ; sys_write
    mov rdi, 1           ; stdout
    mov rsi, matrix      ; buffer
    mov rdx, (M*2+1)*K   ; размер
    syscall

;=================================================
;task3 - вычисление n = (-1 + sqrt(1 + 8*N)) / 2
;=================================================

    mov rsi, out_begin
    xor rcx, rcx         ; счетчик позиций в буфере
    xor r8, r8           ; номер строки (начинаем с 0)

.task3_column_iter:
    ; вычисляем количество пробелов r9 = ind - r8
    mov r9, ind
    sub r9, r8

    ; рисуем пробелы
.task3_spaces_iter:
    test r9, r9 ;побитовое и
    jz .task3_str_iter

    mov byte [rsi+rcx], ' '
    inc rcx
    dec r9
    jmp .task3_spaces_iter

.task3_str_iter:
    ; рисуем символы (r8+1 штук)
    mov r10, r8
    inc r10

.task3_symbol_iter:
    test r10, r10
    jz .task3_end_line

    mov byte [rsi+rcx], symbol
    inc rcx
    mov byte [rsi+rcx], ' '
    inc rcx

    dec r10
    jmp .task3_symbol_iter

.task3_end_line:
    ; новая строка
    mov byte [rsi+rcx], 0xA
    inc rcx

    ; следующая строка
    inc r8
    cmp r8, ind
    jle .task3_column_iter

    ; вывод
    mov rax, 1           ; sys_write
    mov rdi, 1           ; stdout
    mov rsi, out_begin   ; buffer
    mov rdx, rcx         ; размер (посчитали в rcx)
    syscall

;=================================================
;task4
;=================================================

    mov rax, N4        ; загружаем число в rax
    xor rbx, rbx        ; обнуляем сумму (rbx)

.sum_loop:
    xor rdx, rdx        ; обнуляем rdx для деления
    mov rcx, 10         ; делитель = 10
    div rcx             ; rax = rax/10, rdx = остаток

    add rbx, rdx        ; добавляем цифру к сумме

    test rax, rax       ; проверяем, осталось ли число
    jnz .sum_loop       ; если не ноль, продолжаем

    ; Преобразуем сумму в строку для вывода
    mov rax, rbx        ; сумма в rax
    mov rdi, result + 15 ; конец буфера
    mov byte [rdi], 0   ; нулевой терминатор
    mov rcx, 10         ; основание системы

.convert_loop:
    dec rdi
    xor rdx, rdx //rdx - остаток, rax - делимое и частное, rcx - делитель
    div rcx
    add dl, '0'         ; преобразуем цифру в символ
    mov [rdi], dl
    test rax, rax
    jnz .convert_loop

    ; Вычисляем длину строки
    mov rsi, rdi
    mov rdx, result + 15
    sub rdx, rsi

    ; Вывод результата
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    syscall




;=================================================
;exit
;=================================================

    mov rax, 60          ; sys_exit
    xor rdi, rdi         ; exit code 0
    syscall

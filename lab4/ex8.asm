format ELF64

public _start

; --- Секция для инициализированных данных ---
section '.data' writeable

    prompt_msg      db  'Введите n: ', 0
    prompt_msg_end:
    prompt_len      equ prompt_msg_end - prompt_msg

    result_msg      db  'Результат: ', 0
    result_msg_end:
    result_len      equ result_msg_end - result_msg

    newline         db  10

    input_buffer    rb  20
    result_buffer   rb  20

; --- Секция кода ---
section '.text' executable

; --- Процедура конвертации строки в число (аналогична ex6.asm) ---
string_to_int:
    xor rax, rax
.loop:
    cmp rcx, 0
    je .done
    movzx rbx, byte [rsi]
    inc rsi
    dec rcx
    cmp rbx, '0'
    jl .loop
    cmp rbx, '9'
    jg .loop
    sub rbx, '0'
    imul rax, 10
    add rax, rbx
    jmp .loop
.done:
    ret

; --- Процедура конвертации числа в строку (аналогична ex6.asm) ---
int_to_string:
    mov rbx, 10
    xor rcx, rcx
.push_loop:
    xor rdx, rdx
    div rbx
    add rdx, '0'
    push rdx
    inc rcx
    cmp rax, 0
    jne .push_loop
    mov rsi, rdi
    mov rdx, rcx
.pop_loop:
    cmp rcx, 0
    je .done
    pop rax
    mov [rdi], al
    inc rdi
    dec rcx
    jmp .pop_loop
.done:
    ret

; --- Точка входа в программу ---
_start:
    ; 1. Запрос и чтение ввода
    mov rax, 1
    mov rdi, 1
    mov rsi, prompt_msg
    mov rdx, prompt_len
    syscall

    mov rax, 0
    mov rdi, 0
    mov rsi, input_buffer
    mov rdx, 20
    syscall

    ; 2. Конвертация строки в число n
    mov rcx, rax
    mov rsi, input_buffer
    call string_to_int
    ; Теперь в rax находится введенное число n

    ; --- Основная логика задания 8 ---
    ; Для сборки числа в правильном порядке (123 -> 10203), мы сначала
    ; "перевернем" исходное число (123 -> 321), а затем будем его
    ; обрабатывать, чтобы получить правильный результат.

    ; -- Этап А: Переворачиваем исходное число --
    mov r12, rax            ; r12 = исходное число n
    xor r13, r13            ; r13 будет хранить перевернутое число.
    mov r14, 10             ; Делитель 10
reverse_loop:
    cmp r12, 0
    je reverse_done
    xor rdx, rdx
    mov rax, r12
    div r14                 ; rax = r12 / 10, rdx = r12 % 10 (последняя цифра)
    mov r12, rax            ; Обновляем r12
    imul r13, 10
    add r13, rdx            ; Добавляем цифру к перевернутому числу.
    jmp reverse_loop
reverse_done:
    ; Теперь в r13 лежит перевернутое число (например, для 123 здесь будет 321)

    ; -- Этап Б: Собираем итоговое число из перевернутого --
    xor rbx, rbx            ; ИСПРАВЛЕНИЕ: rbx будет хранить итоговый результат. Обнуляем его.
    mov r12, r13            ; r12 = перевернутое число
build_loop:
    cmp r12, 0
    je build_done
    xor rdx, rdx
    mov rax, r12
    div r14                 ; rax = r12 / 10, rdx = r12 % 10 (первая цифра исходного числа)
    mov r12, rax
    ; Сдвигаем результат влево и добавляем цифру
    imul rbx, 100           ; ИСПРАВЛЕНИЕ: Умножаем результат в РЕГИСТРЕ rbx на 100.
    add rbx, rdx            ; ИСПРАВЛЕНИЕ: Добавляем новую цифру к РЕГИСТРУ rbx.
    jmp build_loop
build_done:
    ; Теперь итоговое число находится в rbx.

    ; 3. Вывод результата
    mov rax, 1
    mov rdi, 1
    mov rsi, result_msg
    mov rdx, result_len
    syscall

    mov rax, rbx            ; Передаем результат из rbx в rax для функции int_to_string.
    mov rdi, result_buffer
    call int_to_string
    mov rax, 1
    mov rdi, 1
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

    ; 4. Выход
    mov rax, 60
    xor rdi, rdi
    syscall

; Секция .bss больше не нужна, так как мы используем регистр.

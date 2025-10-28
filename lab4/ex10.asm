format ELF64

public _start

; --- Секция для инициализированных данных ---
section '.data' writeable

    correct_password  db 'goal'
    correct_password_end:
    password_len      equ correct_password_end - correct_password

    prompt_message    db 'Введите пароль: ', 0
    prompt_message_end:
    prompt_len        equ prompt_message_end - prompt_message

    success_message   db 'Вошли', 10, 0
    success_message_end:
    success_len       equ success_message_end - success_message

    failure_message   db 'Неверный пароль', 10, 0
    failure_message_end:
    failure_len       equ failure_message_end - failure_message

    attempts_exceeded_message db 'Неудача', 10, 0
    attempts_exceeded_end:
    attempts_len      equ attempts_exceeded_end - attempts_exceeded_message

    input_buffer      rb 30

; --- Секция кода ---
section '.text' executable

_start:
    mov r12, 5          ; r12 - счетчик оставшихся попыток.

attempt_loop:
    cmp r12, 0          ; Проверяем, не закончились ли попытки.
    je attempts_exceeded ; Если да, переходим к сообщению о провале.

    ; Выводим приглашение для ввода пароля
    mov rax, 1
    mov rdi, 1
    mov rsi, prompt_message
    mov rdx, prompt_len
    syscall

    ; Считываем ввод пользователя
    mov rax, 0
    mov rdi, 0
    mov rsi, input_buffer
    mov rdx, 30         ; Читаем до 30 байт.
    syscall
    ; После syscall в rax будет количество прочитанных байт, ВКЛЮЧАЯ символ '\n'.

    ; --- Проверка пароля ---
    ; Сначала сравниваем длину. Если пользователь ввел 'password123' и нажал Enter,
    ; sys_read вернет в rax значение 12 (11 символов пароля + 1 символ '\n').
    ; Нам нужно сравнить фактическую длину пароля (11) с прочитанной (12 - 1).

    mov rcx, rax        ; rcx = прочитанная длина (например, 12).
    dec rcx             ; Убираем из длины символ новой строки, rcx = 11.
    cmp rcx, password_len ; Сравниваем с ожидаемой длиной пароля.
    jne wrong_password  ; Если длины не совпадают, пароль точно неверный.

    ; Если длины совпали, сравниваем содержимое строк.
    mov rsi, input_buffer
    mov rdi, correct_password
    mov rcx, password_len ; Устанавливаем счетчик для сравнения нужного кол-ва байт.
    repe cmpsb          ; Повторять сравнение байтов, пока они равны.
    je success          ; Если после rcx сравнений флаг нуля все еще установлен, значит строки совпали.

; -- Ветви выполнения --
wrong_password:
    dec r12             ; Уменьшаем счетчик попыток.

    ; Выводим сообщение о неверном пароле
    mov rax, 1
    mov rdi, 1
    mov rsi, failure_message
    mov rdx, failure_len
    syscall
    jmp attempt_loop    ; Возвращаемся к началу цикла для новой попытки.

success:
    ; Выводим сообщение об успешном входе
    mov rax, 1
    mov rdi, 1
    mov rsi, success_message
    mov rdx, success_len
    syscall
    jmp exit            ; Переходим к завершению программы.

attempts_exceeded:
    ; Выводим сообщение о превышении количества попыток
    mov rax, 1
    mov rdi, 1
    mov rsi, attempts_exceeded_message
    mov rdx, attempts_len
    syscall
    ; Программа просто перейдет к следующей метке 'exit'.

exit:
    ; Завершение программы
    mov rax, 60         ; Системный вызов #60 (sys_exit).
    xor rdi, rdi        ; Код возврата 0.
    syscall

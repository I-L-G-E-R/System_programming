format ELF64

public _start
public exit

section '.bss' writable
  S db 'AMVtdiYVETHnNhuYwnWDVBqL'
  rev_S db 24 dup ?
  symbol equ '+'
  N=66
  M=6
  K=11
  matrix db (M*2+1)*K dup ?

section '.text' executable
  _start:
    section '.task2' executable
      mov rax, 4
      mov rbx, 1
      mov rcx, matrix
      mov rdx, (M*2+1)*K
      xor rsi, rsi
      xor rdi, rdi

      .column_iter:
        xor r8, r8

        .str_iter:
          mov byte [matrix + rdi], symbol
          inc rdi
          mov byte [matrix + rdi], ' '
          inc rdi
          inc r8
          cmp r8, M
          jne .str_iter

        mov [matrix + rdi], 0xA
        inc rdi
        inc rsi
        cmp rsi, K
        jne .column_iter
      int 0x80
      call exit
exit:
  mov rax, 1
  mov rbx, 0
  int 0x80

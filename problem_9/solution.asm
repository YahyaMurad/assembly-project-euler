global _start
section .bss
res resb 21
section .text
_start:
    mov r8, 2               ; start A at 2 because it gets incremented in the beginning

.outer:
    inc r8                  ; increment A, it becomes 3 at first
    mov r9, r8              ; mov A to register that will hold B
    add r9, 1               ; increment B so it is A + 1
    mov r10, 1000           ; mov 1000 to register that will hold C
    sub r10, r8             ; subtract from it A (1000 - A)
    sub r10, r9             ; subtract from it B (1000 - A - B)


.inner:
    mov rax, r8             ; mov A to rax for squaring
    mov rbx, r9             ; mov B to rax for squaring
    mov rcx, r10            ; mov C to rax for squaring
    imul rax, rax           ; square rax (A^2)
    imul rbx, rbx           ; square rbx (B^2)
    imul rcx, rcx           ; square rcx (C^2)

    xor r11, r11            ; zero out r11 to store A^2 + B^2
    add r11, rax            ; add A^2 to r11
    add r11, rbx            ; add B^2 to r11

    cmp r11, rcx            ; compare r11 to rcx (A^2 + B^2 ?= C^2)
    je .done                ; if equal then we found the triplet

    inc r9                  ; if not we increment B
    mov r10, 1000           ; we find new C by doing (1000 - A - B)
    sub r10, r8             ; 1000 - A
    sub r10, r9             ; 1000 - A - B

    cmp r9, r10             ; check if B still less than C
    jl .inner               ; if less then we are still valid we go back to inner loop

    jmp .outer              ; otherwise we need to change B so we go back to outer

.done:
    mov rax, r8             ; mov A to rax
    mul rax, r9             ; multiply rax (A) by r9 (B)
    mul rax, r10            ; multiply rax (A * B) by r10 (C)


    lea rsi, [res + 20]     ; point rsi to end of buffer - 1, because we add newline next
    mov byte [rsi], 10      ; add newline
    mov r9, 10              ; put divisor in register to use for conversion

.convert:
    xor rdx, rdx            ; zero out remainder 
    div r9                  ; divide by 10
    add rdx, '0'            ; convert to ASCII
    dec rsi                 ; move back rsi
    mov [rsi], dl           ; mov digit to rsi
    test rax, rax           ; check if we reached zero
    jnz .convert            ; if not loop back

    lea rdx, [res + 21]     ; point rdx to end of buffer
    sub rdx, rsi            ; point rdx to the start of result
    mov rax, 1              ; say we want to write
    mov rdi, 1              ; say we want stdout
    syscall

    mov rax, 60             ; exit
    xor rdi, rdi            ; exit code 0
    syscall
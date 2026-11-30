global _start
section .bss
res resb 21
section .text
_start:
    mov r8, 1                  ; start primes at 1 because it gets incremented to 2 at first
    xor r9, r9                 ; zero out sum result register

.while:
    inc r8                     ; increment prime to 2 at first
    mov rdi, r8                ; mov prime to rdi for usage by is_prime function
    call is_prime              ; call is_prime function
    cmp rax, 1                 ; cmp result to 1, meaning number is prime
    jne .while                 ; if not prime loop back, otherwise continue

    cmp r8, 2000000            ; check bounds, less than 2,000,000
    jge .done                  ; if out of bounds move to done
    add r9, r8                 ; otherwise add to sum result register
    jmp .while                 ; loop back

.done:
    mov rax, r9                ; mov result to rax for conversion

    lea rsi, [res + 20]        ; point rsi to end of buffer - 1, because we add newline next
    mov byte [rsi], 10         ; add newline
    mov r8, 10                 ; put divisor in register to use for conversion

.convert:
    xor rdx, rdx               ; zero out remainder 
    div r8                     ; divide by 10
    add rdx, '0'               ; convert to ASCII
    dec rsi                    ; move back rsi
    mov [rsi], dl              ; mov digit to rsi
    test rax, rax              ; check if we reached zero
    jnz .convert               ; if not loop back

    lea rdx, [res + 21]      ; point rdx to end of buffer
    sub rdx, rsi               ; point rdx to the start of result
    mov rax, 1                 ; say we want to write
    mov rdi, 1                 ; say we want stdout
    syscall

    mov rax, 60                ; exit
    xor rdi, rdi               ; exit code 0
    syscall

is_prime:
    mov r10, 2                 ; start divisor from 2

.loop:
    mov rax, r10               ; mov divisor to rax
    imul rax, rax              ; multiply it by itself to check sqrt bound
    cmp rax, rdi               ; check if we reached the sqrt bound to original prime candidate
    ja .return_true            ; if we did it is a prime because we did not exit early

    mov rax, rdi               ; mov prime candidate to rax
    xor rdx, rdx               ; zero out rdx
    div r10                    ; divide by current divisor
    inc r10                    ; increment divisor
    test rdx, rdx              ; check remainder, divisible or not
    jnz .loop                  ; if not divisible loop back

.return_false:
    mov rax, 0                 ; mov 0 as in False to rax to use in original code
    ret                        ; stop the function

.return_true:
    mov rax, 1                 ; mov 1 as in True to rax to use in original code
    ret                        ; stop the function
    
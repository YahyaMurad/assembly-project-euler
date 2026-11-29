global _start
section .bss
res resb 21
section .data
digits db "73167176531330624919225119674426574742355349194934969835203127745063262395783180169848018694788518438586156078911"
       db "29494954595017379583319528532088055111254069874715852386305071569329096329522744304355766896648950445244523161731"
       db "85640309871112172238311362229893423380308135336276614282806444486645238749303589072962904915604407723907138105158"
       db "59307960866701724271218839987979087922749219016997208880937766572733300105336788122023542180975125454059475224352"
       db "58490771167055601360483958644670632441572215539753697817977846174064955149290862569321978468622482839722413756570"
       db "56057490261407972968652414535100474821663704844031998900088952434506585412275886668811642717147992444292823086346"
       db "56748139191231628245861786645835912456652947654568284891288314260769004224219022671055626321111109370544217506941"
       db "65896040807198403850962455444362981230987879927244284909188845801561660979191338754992005240636899125607176060588"
       db "611646710940507754100225698315520005593572972571636269561882670428252483600823257530420752963450"
len equ $ - digits
section .text
_start:
    mov r9, 0                                 ; largest number - result
    mov r10, 0                                ; first offset

.outer:
    mov r8, 1                                 ; product holder
    xor rcx, rcx                              ; second offset - 13

.inner:
    movzx rax, byte [digits + rcx + r10]      ; get the digit at the offset
    sub rax, '0'                              ; convert from ASCII to number
    imul r8, rax                              ; multiply to get the running product
    inc rcx                                   ; increment second offset - 13
    cmp rcx, 13                               ; check if we reached bounds
    jl .inner                                 ; if not loop again

    cmp r8, r9                                ; check if the current product is greater than largest
    cmova r9, r8                              ; conditional move if above to largest result

    inc r10                                   ; increment first offset
    cmp r10, len - 13                         ; check if we reached last possible index len - 13
    jbe .outer                                ; jump if below or equal to outer if not we are finished

    mov rax, r9                               ; mov answer to rax for conversion

    lea rsi, [res + 20]                     ; point rsi to end of buffer - 1, because we add newline next
    mov byte [rsi], 10                        ; add newline
    mov r9, 10                                ; put divisor in register to use for conversion

.convert:
    xor rdx, rdx                              ; zero out remainder 
    div r9                                    ; divide by 10
    add rdx, '0'                              ; convert to ASCII
    dec rsi                                   ; move back rsi
    mov [rsi], dl                             ; mov digit to rsi
    test rax, rax                             ; check if we reached zero
    jnz .convert                              ; if not loop back

    lea rdx, [res + 21]                     ; point rdx to end of buffer
    sub rdx, rsi                              ; point rdx to the start of result
    mov rax, 1                                ; say we want to write
    mov rdi, 1                                ; say we want stdout
    syscall

    mov rax, 60                               ; exit
    xor rdi, rdi                              ; exit code 0
    syscall
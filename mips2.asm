.data
prompt_u: .asciiz "Please insert u: "
prompt_v: .asciiz "Please insert v: "
prompt_a: .asciiz "Please insert a: "
prompt_b: .asciiz "Please insert b: "
prompt_c: .asciiz "Please insert c: "
prompt_d: .asciiz "Please insert d: "
prompt_e: .asciiz "Please insert e: "

step:     .float 0.000001
zero:     .float 0.0
neg1:     .float -1.0
result:   .asciiz "Result: "

.text
.globl main

main:
    # Prompt and read u
    li $v0, 4
    la $a0, prompt_u
    syscall
    li $v0, 6
    syscall
    mov.s $f12, $f0 # u

    # Prompt and read v
    li $v0, 4
    la $a0, prompt_v
    syscall
    li $v0, 6
    syscall
    mov.s $f14, $f0 # v
    # Prompt and read a
    li $v0, 4
    la $a0, prompt_a
    syscall
    li $v0, 6
    syscall
    mov.s $f2, $f0  # a

    # Prompt and read b
    li $v0, 4
    la $a0, prompt_b
    syscall
    li $v0, 6
    syscall
    mov.s $f4, $f0  # b

    # Prompt and read c
    li $v0, 4
    la $a0, prompt_c
    syscall
    li $v0, 6
    syscall
    mov.s $f6, $f0  # c

    # Prompt and read d
    li $v0, 4
    la $a0, prompt_d
    syscall
    li $v0, 6
    syscall
    mov.s $f8, $f0  # d

    # Prompt and read e
    li $v0, 4
    la $a0, prompt_e
    syscall
    li $v0, 6
    syscall
    mov.s $f10, $f0 # e

     # Kiểm tra u < v => hoán đổi và đặt flag
    li $t0, 0            # flag = 0
    c.lt.s $f12, $f14
    bc1f skip_swap

    # Swap u và v
    mov.s $f16, $f12     # temp = u
    mov.s $f12, $f14     # u = v
    mov.s $f14, $f16     # v = temp = u
    li $t0, 1            # flag = 1 (đổi dấu kết quả sau)
skip_swap:
    # Tính  d^4 + e^3
    mov.s $f16, $f8      # f16 = d
    mul.s $f17, $f16, $f16     # d^2
    mul.s $f17, $f17, $f17     # d^4

    mov.s $f18, $f10     # f18 = e
    mul.s $f19, $f18, $f18     # e^2
    mul.s $f19, $f19, $f18     # e^3

    add.s $f20, $f17, $f19     # d^4 + e^3

    #start
    l.s $f22, step
    mov.s $f24, $f14 
    l.s $f26, zero       # result = 0.0

loop:
    c.le.s $f24, $f12	#chạy tới khi bằng u
    bc1f end_loop

    # tính = a*x^6 + b*x^5 + c*x
    mov.s $f28, $f24         # x
    mul.s $f30, $f28, $f28   # x^2
    mul.s $f31, $f30, $f28   # x^3
    mul.s $f16, $f30, $f30   # x^4
    mul.s $f17, $f16, $f28   # x^5
    mul.s $f18, $f16, $f30   # x^6

    mul.s $f1, $f2, $f18     # a*x^6
    mul.s $f3, $f4, $f17     # b*x^5
    mul.s $f5, $f6, $f28     # c*x

    add.s $f1, $f1, $f3
    add.s $f1, $f1, $f5      # numerator

    div.s $f1, $f1, $f20     # f1 = tử / mẫu
    add.s $f26, $f26, $f1    # result += value

    add.s $f24, $f24, $f22   # x += step
    j loop

end_loop:
    mul.s $f26, $f26, $f22   # result *= step

    # Nếu flag = 1 (đã swap u,v) thì đổi dấu
    li $t1, 1
    beq $t0, $t1, negate
    j print_result

negate:
    l.s $f30, neg1
    mul.s $f26, $f26, $f30

print_result:
    li $v0, 4
    la $a0, result
    syscall

    li $v0, 2
    mov.s $f12, $f26
    syscall

    # Exit
    li $v0, 10
    syscall

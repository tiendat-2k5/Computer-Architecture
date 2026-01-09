.data
    prompt_a: .asciiz "Please insert a: "
    prompt_b: .asciiz "Please insert b: "
    prompt_c: .asciiz "Please insert c: "
    msg_two: .asciiz "x1 = "
    msg_and: .asciiz " and x2 = "
    msg_one: .asciiz "There is one solution, x = "
    msg_none: .asciiz "There is no real solution\n"
    four: .float 4.0
    zero: .float 0.0
    two: .float 2.0

.text
    .globl main

main:
    # Prompt for a
    li $v0, 4
    la $a0, prompt_a
    syscall

    li $v0, 6
    syscall
    mov.s $f12, $f0  # store a in $f12

    # Prompt for b
    li $v0, 4
    la $a0, prompt_b
    syscall

    li $v0, 6
    syscall
    mov.s $f13, $f0  # store b in $f13

    # Prompt for c
    li $v0, 4
    la $a0, prompt_c
    syscall

    li $v0, 6
    syscall
    mov.s $f14, $f0  # store c in $f14

    # Calculate b^2 - 4ac
    mul.s $f1, $f13, $f13         # b^2
    la $t0, four
    l.s $f2, 0($t0)
    mul.s $f3, $f2, $f12          # 4 * a
    mul.s $f3, $f3, $f14          # 4ac
    sub.s $f4, $f1, $f3           # discriminant in $f4

    # Check case
    la $t0, zero
    l.s $f5, 0($t0)
    c.lt.s $f4, $f5
    bc1t no_real_solution

    c.eq.s $f4, $f5
    bc1t one_solution

    # Two solutions
    sqrt.s $f6, $f4               # sqrt(b^2 - 4ac)
    la $t0, two
    l.s $f7, 0($t0)
    mul.s $f8, $f7, $f12          # 2a

    neg.s $f9, $f13               # -b
    sub.s $f10, $f9, $f6
    div.s $f10, $f10, $f8         # x1
    
    add.s $f11, $f9, $f6
    div.s $f11, $f11, $f8         # x2

    # Print x1 and x2
    li $v0, 4
    la $a0, msg_two
    syscall

    li $v0, 2
    mov.s $f12, $f10
    syscall

    li $v0, 4
    la $a0, msg_and
    syscall

    li $v0, 2
    mov.s $f12, $f11
    syscall

    j end_program

one_solution:
    neg.s $f9, $f13		#-b
    la $t0, two
    l.s $f7, 0($t0)
    mul.s $f8, $f7, $f12          # 2a
    div.s $f10, $f9, $f8          # x

    li $v0, 4
    la $a0, msg_one
    syscall

    li $v0, 2
    mov.s $f12, $f10
    syscall

    j end_program

no_real_solution:
    li $v0, 4
    la $a0, msg_none
    syscall

end_program:
    li $v0, 10
    syscall

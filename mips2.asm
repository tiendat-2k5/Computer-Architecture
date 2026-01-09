.data
prompta: .asciiz "a = "
promptb: .asciiz "b = "
promptGCD: .asciiz "GCD = "
promptLCM: .asciiz "LCM = "
int: .space 16
newLine: .asciiz "\n"
invalid: .asciiz"Please enter a positive integer "
.text
input_a:
li $v0, 4
la $a0, prompta
syscall
li $v0, 5
syscall
add $t0, $zero, $v0

bgtz $t0, input_b
li $v0, 4
la $a0, invalid
syscall
j input_a

input_b:
li $v0, 4
la $a0, promptb
syscall
li $v0, 5
syscall
add $t1, $zero, $v0

bgtz $t1, continue
li $v0, 4
la $a0, invalid
syscall
j input_b

continue:
move $t2, $t0
move $t3, $t1

gcd_loop:
beqz $t3, gcd_done
div $t2, $t3
mfhi $t4
move $t2, $t3
move $t3, $t4
j gcd_loop

gcd_done:
mul $t5, $t0, $t1
div $t5, $t2
mflo $t4
#print result
li $v0, 4
la $a0, promptGCD
syscall
add $a0, $zero, $t2
li $v0, 1
syscall
li $v0, 4
la $a0, newLine
syscall
li $v0, 4
la $a0, promptLCM
syscall
add $a0, $zero, $t4
li $v0, 1
syscall

end:
li $v0, 10
syscall

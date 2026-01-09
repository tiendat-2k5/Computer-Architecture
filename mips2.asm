.data
    array: .space 20
    prompt1: .asciiz "Please input element "
    prompt2: .asciiz "Please enter index: " 

.text
main:
li $t0, 0

input_loop:
li $v0, 4
la $a0, prompt1
syscall

li $v0, 1
move $a0, $t0
syscall

li $v0, 5
syscall 
sll $t3, $t0, 2
sw $v0, array($t3)

addi $t0, $t0, 1

li $t1, 5
blt $t0, $t1, input_loop

# After input loop
li $v0, 4
la $a0, prompt2
syscall

li $v0, 5
syscall
move $t2, $v0

sll $t3, $t2, 2 
lw $t4, array($t3)

li $v0, 1
move $a0, $t4
syscall

li $v0, 10
syscall

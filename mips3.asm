.data
prompt1: .asciiz "Insert a: "
prompt2: .asciiz "Insert b: "
prompt3: .asciiz "Insert c: "
prompt4: .asciiz "Insert d: "
abcd: .space 16
promptF: .asciiz "F = "
remainder: .asciiz "remainder = "

.text
addi $s0, $s0, 0
li $v0, 4
la $a0, prompt1
syscall

li $v0, 5
syscall
sw $v0, abcd($s0)
lw $s1, abcd($s0)

addi $s0, $s0, 4
li $v0, 4
la $a0, prompt2
syscall

li $v0, 5
syscall
sw $v0, abcd($s0)
lw $s2, abcd($s0)

addi $s0, $s0, 4
li $v0, 4
la $a0, prompt3
syscall

li $v0, 5
syscall
sw $v0, abcd($s0)
lw $s3, abcd($s0)

addi $s0, $s0, 4
li $v0, 4
la $a0, prompt4
syscall

li $v0, 5
syscall
sw $v0, abcd($s0)
lw $s4, abcd($s0)

addi $t1, $s1, 10
sub $t2, $s2, $s4
mul $t3, $s1, 2
sub $t3, $s3, $t3
add $t4, $s1, $s2
add $t4, $t4, $s3

mul $t5, $t1, $t2
mul $t5, $t5, $t3
div $t6, $t5, $t4

li $v0, 4
la $a0, promptF
syscall

li $v0, 1
mflo $a0
syscall

li $v0, 4
la $a0, remainder
syscall

li $v0, 1
mflo $a0
syscall

li $v0, 10
syscall
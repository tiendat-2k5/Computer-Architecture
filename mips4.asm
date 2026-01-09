.data
prompt: .asciiz "Please enter a positive integer less than 16: "

.text
main:
li $v0, 4
la $a0, prompt
syscall

li $v0, 5
syscall
move $t0, $v0

li $t1, 4
li $t2, 2
li $s0, 0

convert_bit:
div $t0, $t2
sll $s0, $s0, 1
mfhi $t3
or $s0, $s0, $t3
srl $t0, $t0, 1
subi $t1, $t1, 1

bgtz $t1, convert_bit
li $t1, 4

print_bits:
li $v0, 1
andi $a0, $s0, 1
syscall

srl $s0, $s0, 1
subi $t1, $t1, 1
bgtz $t1, print_bits

li $v0, 10
syscall

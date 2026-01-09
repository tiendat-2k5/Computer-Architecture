.data
array: .space 40
prompt: .asciiz "Please insert a element: "
prompt1: .asciiz "Second largest value is "
coma: .asciiz ", "
prompt2: .asciiz " found in index "

.text
li $t0, 0
li $t1, -2147483648	#largest
li $t2, -2147483648	#second largest
li $t3, 0

input_loop:
li $v0, 4
la $a0, prompt
syscall

li $v0, 5
syscall
add $t3, $v0, $zero

la $t5, array
sll $t4, $t0, 2
add $t5, $t5, $t4
sw $t3, 0($t5)

bgt $t3, $t1, update_largest
bgt $t3, $t2, next_condition
j skip_update
next_condition:
blt $t3, $t1, update_second_largest
j skip_update

update_largest:
move $t2, $t1
move $t1, $t3
j skip_update

update_second_largest:
move $t2, $t3
j skip_update

skip_update:
addi $t0, $t0, 1
blt $t0, 10, input_loop

li $v0, 4
la $a0, prompt1
syscall

li $v0, 1
add $a0, $t2, $zero
syscall

li $v0, 4
la $a0, prompt2
syscall

li $t0, 0

check_indexes:
la $t5, array
sll $t4, $t0, 2
add $t5, $t5, $t4
lw $t3, 0($t5)

beq $t3, $t2, print_index
j next_index

print_index:
move $a0, $t0
li $v0, 1
syscall

li $t6, 9
beq $t0, $t6, skip_coma

li $v0, 4
la $a0, coma
syscall

next_index:
addi $t0, $t0, 1
blt $t0, 10, check_indexes

skip_coma:
li $v0, 10
syscall



.data
prompt: .asciiz "Enter a string: "    
freq:   .space 128                    
string:  .space 100
semicolon: .asciiz "; "
coma: .asciiz ", "

.text
#print promt
li $v0, 4
la $a0, prompt
syscall
#input string
li $v0, 8
la $a0, string
li $a1, 100
syscall
#set index and limit the array size
li $t0, 0
li $t1, 128
freq_zero:
sb $zero, freq($t0)
addi $t0, $t0, 1
bne $t0, $t1, freq_zero

la $a0, string
li $t0, 0
count_freq:
lb $t1, 0($a0)
beq $t1, $zero, sort_chart
li $t2, 97		#"a" in ASCII = 97
sub $t1, $t1, $t2
lb $t2, freq($t1)
addi $t2, $t2, 1
sb $t2, freq($t1)
addi $a0, $a0, 1
j count_freq

sort_chart:
li $t0, 0
li $t1, 128
#select char to print
print_char:
lb $t2, freq($t0)
beqz $t2, next_char

li $v0, 11
addi $a0, $t0, 97
syscall

li $v0, 4
la $a0, coma
syscall

li $v0, 1
move $a0, $t2
syscall

li $v0, 4
la $a0, semicolon
syscall

next_char:
addi $t0, $t0, 1
blt $t0, $t1, print_char

li $v0, 10
syscall

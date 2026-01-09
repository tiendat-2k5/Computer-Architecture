.data
ask: .asciiz "Enter your name:"
greeting: .ascii "Hello,"
name: .space 100

.text
main:
#print ask
li $v0, 4
la $a0, ask
syscall
move $t0, $a0

#read input
li $v0, 8
la $a0, name
li $a1, 100
syscall

#print hello
li $v0, 4
la $a0, greeting
syscall

li $v0, 10
syscall



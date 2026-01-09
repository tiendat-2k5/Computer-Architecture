# Gomoku (Five in a Row) game in MIPS
# Implements a 15x15 board with X and O pieces
# Authors: [Your Names]
# Date: April 2025

.data
board:          .space 900      # 15x15 = 225 cells, each 4 bytes (for simplicity)
prompt_p1:      .asciiz "Player 1, please input your coordinates (x,y): "
prompt_p2:      .asciiz "Player 2, please input your coordinates (x,y): "
invalid_input:  .asciiz "Invalid input! Please enter x,y (0-14,0-14): "
win_p1:         .asciiz "Player 1 wins\n"
win_p2:         .asciiz "Player 2 wins\n"
tie:            .asciiz "Tie\n"
newline:        .asciiz "\n"
space:          .asciiz " "
dash:           .asciiz "-"
pipe:           .asciiz "|"
comma:          .asciiz ","
result_file:    .asciiz "result.txt"
buffer:         .space 1024     # Buffer for file output

.text
main:
    # Initialize board (0 for empty, 1 for X, 2 for O)
    la $t0, board
    li $t1, 225         # 15x15
    li $t2, 0           # Empty cell
init_loop:
    sw $t2, 0($t0)
    addi $t0, $t0, 4
    addi $t1, $t1, -1
    bnez $t1, init_loop

    # Game loop
    li $s0, 0           # Move count (for tie condition)
    li $s1, 1           # Current player (1 or 2)
game_loop:
    # Display board
    jal print_board

    # Prompt for input
    move $a0, $s1
    jal prompt_input
    move $s2, $v0       # x coordinate
    move $s3, $v1       # y coordinate

    # Check if move is valid
    jal check_move
    beq $v0, $zero, invalid_move

    # Place move
    move $a0, $s2
    move $a1, $s3
    move $a2, $s1
    jal place_move

    # Check win condition
    move $a0, $s2
    move $a1, $s3
    move $a2, $s1
    jal check_win
    bne $v0, $zero, game_won

    # Increment move count
    addi $s0, $s0, 1
    li $t0, 225
    beq $s0, $t0, game_tie

    # Switch player
    li $t0, 1
    beq $s1, $t0, set_p2
    li $s1, 1
    j game_loop
set_p2:
    li $s1, 2
    j game_loop

invalid_move:
    la $a0, invalid_input
    li $v0, 4
    syscall
    j game_loop

game_won:
    # Display board
    jal print_board
    # Print win message
    li $t0, 1
    beq $s1, $t0, p1_wins
    la $a0, win_p2
    j print_win
p1_wins:
    la $a0, win_p1
print_win:
    li $v0, 4
    syscall
    # Save result to file
    jal save_result
    j exit

game_tie:
    # Display board
    jal print_board
    # Print tie message
    la $a0, tie
    li $v0, 4
    syscall
    # Save result to file
    jal save_result
    j exit

# Function: print_board
print_board:
    # Print column headers
    li $t0, 0
    la $a0, space
    li $v0, 4
    syscall
col_header:
    move $a0, $t0
    li $v0, 1
    syscall
    la $a0, space
    li $v0, 4
    syscall
    addi $t0, $t0, 1
    li $t1, 15
    blt $t0, $t1, col_header
    la $a0, newline
    li $v0, 4
    syscall

    # Print rows
    li $s4, 0           # Row index
row_loop:
    # Print row number
    move $a0, $s4
    li $v0, 1
    syscall
    la $a0, space
    li $v0, 4
    syscall

    # Print cells
    li $s5, 0           # Column index
cell_loop:
    # Calculate board index
    mul $t0, $s4, 15
    add $t0, $t0, $s5
    mul $t0, $t0, 4
    la $t1, board
    add $t1, $t1, $t0
    lw $t2, 0($t1)

    # Print cell content
    beq $t2, $zero, print_empty
    li $t3, 1
    beq $t2, $t3, print_x
    la $a0, dash
    j print_cell
print_x:
    la $a0, pipe
    j print_cell
print_empty:
    la $a0, space
print_cell:
    li $v0, 4
    syscall
    la $a0, space
    syscall

    addi $s5, $s5, 1
    li $t0, 15
    blt $s5, $t0, cell_loop

    # New line
    la $a0, newline
    li $v0, 4
    syscall

    addi $s4, $s4, 1
    li $t0, 15
    blt $s4, $t0, row_loop

    jr $ra

# Function: prompt_input
# Input: $a0 = player number
# Output: $v0 = x, $v1 = y
prompt_input:
    # Save return address
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # Print prompt
    li $t0, 1
    beq $a0, $t0, p1_prompt
    la $a0, prompt_p2
    j print_prompt
p1_prompt:
    la $a0, prompt_p1
print_prompt:
    li $v0, 4
    syscall

    # Read x
    li $v0, 5
    syscall
    move $s6, $v0       # Store x

    # Read comma
    li $v0, 12
    syscall
    la $t1, 44
    bne $v0, $t1, input_error

    # Read y
    li $v0, 5
    syscall
    move $s7, $v0       # Store y

    # Validate range
    blt $s6, $zero, input_error
    li $t0, 14
    bgt $s6, $t0, input_error
    blt $s7, $zero, input_error
    bgt $s7, $t0, input_error

    # Set return values
    move $v0, $s6
    move $v1, $s7

    # Restore stack
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

input_error:
    la $a0, invalid_input
    li $v0, 4
    syscall
    j prompt_input

# Function: check_move
# Input: $s2 = x, $s3 = y
# Output: $v0 = 1 if valid, 0 if invalid
check_move:
    # Calculate board index
    mul $t0, $s3, 15
    add $t0, $t0, $s2
    mul $t0, $t0, 4
    la $t1, board
    add $t1, $t1, $t0
    lw $t2, 0($t1)

    # Check if cell is empty
    beq $t2, $zero, move_valid
    li $v0, 0
    jr $ra
move_valid:
    li $v0, 1
    jr $ra

# Function: place_move
# Input: $a0 = x, $a1 = y, $a2 = player
place_move:
    # Calculate board index
    mul $t0, $a1, 15
    add $t0, $t0, $a0
    mul $t0, $t0, 4
    la $t1, board
    add $t1, $t1, $t0

    # Place player mark
    sw $a2, 0($t1)
    jr $ra

# Function: check_win
# Input: $a0 = x, $a1 = y, $a2 = player
# Output: $v0 = 1 if win, 0 if not
check_win:
    # Save registers
    addi $sp, $sp, -16
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)

    move $s0, $a0       # x
    move $s1, $a1       # y
    move $s2, $a2       # player

    # Check horizontal
    li $a0, -4
    li $a1, 4
    li $a2, 1
    li $a3, 0
    jal check_direction
    bne $v0, $zero, win_found

    # Check vertical
    li $a0, -4
    li $a1, 4
    li $a2, 0
    li $a3, 1
    jal check_direction
    bne $v0, $zero, win_found

    # Check diagonal (top-left to bottom-right)
    li $a0, -4
    li $a1, 4
    li $a2, 1
    li $a3, 1
    jal check_direction
    bne $v0, $zero, win_found

    # Check diagonal (top-right to bottom-left)
    li $a0, -4
    li $a1, 4
    li $a2, -1
    li $a3, 1
    jal check_direction
    bne $v0, $zero, win_found

    # No win
    li $v0, 0
    j win_exit

win_found:
    li $v0, 1

win_exit:
    # Restore registers
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    addi $sp, $sp, 16
    jr $ra

# Function: check_direction
# Input: $a0 = start offset, $a1 = end offset, $a2 = dx, $a3 = dy
# Output: $v0 = 1 if 5 in a row, 0 otherwise
check_direction:
    li $t0, 0           # Count
    move $t1, $a0       # Current offset

dir_loop:
    # Calculate new x, y
    mul $t2, $t1, $a2
    add $t2, $s0, $t2   # new_x = x + offset * dx
    mul $t3, $t1, $a3
    add $t3, $s1, $t3   # new_y = y + offset * dy

    # Check bounds
    blt $t2, $zero, next_offset
    li $t4, 15
    bge $t2, $t4, next_offset
    blt $t3, $zero, next_offset
    bge $t3, $t4, next_offset

    # Get board value
    mul $t4, $t3, 15
    add $t4, $t4, $t2
    mul $t4, $t4, 4
    la $t5, board
    add $t5, $t5, $t4
    lw $t6, 0($t5)

    # Check if matches player
    bne $t6, $s2, next_offset
    addi $t0, $t0, 1

next_offset:
    addi $t1, $t1, 1
    ble $t1, $a1, dir_loop

    # Check if 5 in a row
    li $t0, 5
    beq $t0, $t0, dir_win
    li $v0, 0
    jr $ra
dir_win:
    li $v0, 1
    jr $ra

# Function: save_result
save_result:
    # Open file
    la $a0, result_file
    li $a1, 1           # Write-only
    li $a2, 0           # Mode ignored
    li $v0, 13          # Open file syscall
    syscall
    move $s0, $v0       # Save file descriptor

    # Write board to buffer
    la $s1, buffer
    li $s2, 0           # Row
save_row:
    li $s3, 0           # Column
save_cell:
    # Calculate board index
    mul $t0, $s2, 15
    add $t0, $t0, $s3
    mul $t0, $t0, 4
    la $t1, board
    add $t1, $t1, $t0
    lw $t2, 0($t1)

    # Store cell content
    beq $t2, $zero, store_empty
    li $t3, 1
    beq $t2, $t3, store_x
    li $t4, 79          # 'O'
    j store_char
store_x:
    li $t4, 88          # 'X'
    j store_char
store_empty:
    li $t4, 32          # Space
store_char:
    sb $t4, 0($s1)
    addi $s1, $s1, 1
    li $t4, 32          # Space
    sb $t4, 0($s1)
    addi $s1, $s1, 1

    addi $s3, $s3, 1
    li $t0, 15
    blt $s3, $t0, save_cell

    # New line
    li $t4, 10          # '\n'
    sb $t4, 0($s1)
    addi $s1, $s1, 1

    addi $s2, $s2, 1
    li $t0, 15
    blt $s2, $t0, save_row

    # Write result message
    li $t0, 225
    beq $s0, $t0, save_tie
    li $t0, 1
    beq $s1, $t0, save_p1
    la $t0, win_p2
    j save_msg
save_p1:
    la $t0, win_p1
    j save_msg
save_tie:
    la $t0, tie
save_msg:
    lb $t1, 0($t0)
save_msg_loop:
    beq $t1, $zero, end_save_msg
    sb $t1, 0($s1)
    addi $s1, $s1, 1
    addi $t0, $t0, 1
    lb $t1, 0($t0)
    j save_msg_loop
end_save_msg:

    # Write buffer to file
    la $a0, buffer
    sub $a1, $s1, $a0   # Length
    move $a0, $s0       # File descriptor
    li $v0, 15          # Write to file
    syscall

    # Close file
    move $a0, $s0
    li $v0, 16          # Close file
    syscall

    jr $ra

exit:
    li $v0, 10
    syscall

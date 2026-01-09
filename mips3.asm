.data
    input_file:    .asciiz "raw_input.txt"
    output_file:   .asciiz "formatted_result.txt"
    header:        .asciiz "---Student personal information---\n"
    name_prompt:   .asciiz "Name: "
    id_prompt:     .asciiz "ID: "
    addr_prompt:   .asciiz "Address: "
    age_prompt:    .asciiz "Age: "
    rel_prompt:    .asciiz "Religion: "
    newline:       .asciiz "\n"
    buffer_read:   .space 256
    buffer_write:  .space 512

.text
    # Open input file for reading
    li   $v0, 13
    la   $a0, input_file
    li   $a1, 0
    li   $a2, 0
    syscall
    move $s6, $v0          # Save file descriptor

    # Read from file
    li   $v0, 14
    move $a0, $s6
    la   $a1, buffer_read
    li   $a2, 256
    syscall
    move $s7, $v0

    # Close the input file
    li   $v0, 16
    move $a0, $s6
    syscall

    # Open output file for writing
    li   $v0, 13
    la   $a0, output_file
    li   $a1, 1
    li   $a2, 0
    syscall
    move $s5, $v0

    # Allocate memory on heap
    li   $v0, 9
    li   $a0, 256
    syscall
    move $s0, $v0          # Save allocated memory address

    # Process fields one by one
    la   $s1, buffer_read	#$s1 là trỏ chứa dữ liệu đọc
    la   $s2, buffer_write	#$s2 là trỏ tới chỗ ghi 

    # Print header
    li   $v0, 4
    la   $a0, header
    syscall
    # Write header to output file
    la   $t0, header
    jal  copy_to_buffer
    jal  write_to_file

    # Process Name
    la   $a0, name_prompt
    jal  process_field

    # Process ID
    la   $a0, id_prompt
    jal  process_field

    # Process Address
    la   $a0, addr_prompt
    jal  process_field

    # Process Age
    la   $a0, age_prompt
    jal  process_field

    # Process Religion
    la   $a0, rel_prompt
    jal  process_field

    # Close the output file
    li   $v0, 16 
    move $a0, $s5
    syscall

    # Exit program
    li   $v0, 10
    syscall

process_field:
    # Save return address and registers
    addi $sp, $sp, -12
    sw   $ra, 0($sp)
    sw   $s3, 4($sp)
    sw   $s4, 8($sp)
    move $s3, $a0          # Save prompt address

    # Reset write buffer pointer
    la   $s2, buffer_write

    # Print and copy prompt
    li   $v0, 4
    move $a0, $s3
    syscall
    move $t0, $s3
    jal  copy_to_buffer

    # Copy field to heap memory (until comma or null)
    move $t1, $s0
copy_loop:
    lb   $t2, 0($s1)
    beq  $t2, $zero, end_copy
    beq  $t2, 44, end_copy 
    beq  $t2, 10, end_copy
    sb   $t2, 0($t1)
    li   $v0, 11
    move $a0, $t2
    syscall
    sb   $t2, 0($s2)       # Copy to write buffer
    addi $s2, $s2, 1
    addi $s1, $s1, 1
    addi $t1, $t1, 1
    j    copy_loop
end_copy:
    sb   $zero, 0($t1)
    lb   $t2, 0($s1)
    beq  $t2, $zero, skip_delimiter
    addi $s1, $s1, 1
skip_delimiter:
    li   $v0, 4
    la   $a0, newline
    syscall
    la   $t0, newline
    jal  copy_to_buffer

    jal  write_to_file

    lw   $ra, 0($sp)
    lw   $s3, 4($sp)
    lw   $s4, 8($sp)
    addi $sp, $sp, 12
    jr   $ra

copy_to_buffer:
    lb   $t1, 0($t0)
    beq  $t1, $zero, end_copy_buffer
    sb   $t1, 0($s2)
    addi $s2, $s2, 1
    addi $t0, $t0, 1
    j    copy_to_buffer
end_copy_buffer:
    jr   $ra

# Function to write buffer to file
write_to_file:
    # Save return address
    addi $sp, $sp, -4
    sw   $ra, 0($sp)

    # Calculate buffer length
    la   $t0, buffer_write
    sub  $t1, $s2, $t0     # Length = current pointer - start

    # Write to file
    li   $v0, 15          
    move $a0, $s5
    la   $a1, buffer_write 
    move $a2, $t1
    syscall

    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra
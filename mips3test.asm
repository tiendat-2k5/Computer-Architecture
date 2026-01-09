.data
    input_file:    .asciiz "raw_input.txt"
    output_file:   .asciiz "formatted_result.txt"
    header:        .asciiz "- Student personal information -\n"
    name_prompt:   .asciiz "Name: "
    id_prompt:     .asciiz "ID: "
    addr_prompt:   .asciiz "Address: "
    age_prompt:    .asciiz "Age: "
    rel_prompt:    .asciiz "Religion: "
    newline:       .asciiz "\n"
    error_msg:     .asciiz "Error: Could not open file\n"
    
    buffer_read:   .space 256 
    buffer_write:  .space 512

.text
main:
    # Open input file reading
    li   $v0, 13        
    la   $a0, input_file  
    li   $a1, 0   
    li   $a2, 0
    syscall
    move $s6, $v0
    blt  $v0, $zero, error_file  # Check if file opened successfully

    # Read from file
    li   $v0, 14           # Syscall for read
    move $a0, $s6          # File descriptor
    la   $a1, buffer_read  # Buffer to store read data
    li   $a2, 256          # Buffer size
    syscall
    move $s7, $v0          # Save number of bytes read

    # Close the input file
    li   $v0, 16           # Syscall for close file
    move $a0, $s6          # File descriptor
    syscall

    # Ensure buffer is null-terminated
    la   $t0, buffer_read
    add  $t0, $t0, $s7     # Point to end of read data
    sb   $zero, 0($t0)     # Null-terminate

    # Step 3: Open formatted_result.txt for writing
    li   $v0, 13           # Syscall for open file
    la   $a0, output_file  # Output file name
    li   $a1, 1            # Flag: 1 for writing
    li   $a2, 0            # Mode: ignored
    syscall
    move $s5, $v0          # Save file descriptor
    blt  $v0, $zero, error_file

    # Step 4: Allocate memory on heap
    li   $v0, 9            # Syscall for dynamic allocation
    li   $a0, 256          # Allocate 256 bytes
    syscall
    move $s0, $v0          # Save allocated memory address

    # Step 5: Process fields one by one
    la   $s1, buffer_read  # Pointer to input string
    la   $s2, buffer_write # Pointer to write buffer

    # Write and print header
    li   $v0, 4
    la   $a0, header
    syscall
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

    # Step 6: Close the output file
    li   $v0, 16           # Syscall for close file
    move $a0, $s5          # File descriptor
    syscall

    # Exit program
    li   $v0, 10           # Syscall for exit
    syscall

error_file:
    li   $v0, 4
    la   $a0, error_msg
    syscall
    li   $v0, 10
    syscall

# Function to process a single field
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
    move $t1, $s0          # Destination (heap memory)
copy_loop:
    lb   $t2, 0($s1)       # Load byte from source
    beq  $t2, $zero, end_copy  # Exit if null
    beq  $t2, 44, end_copy     # Exit if comma
    beq  $t2, 10, end_copy     # Exit if newline
    sb   $t2, 0($t1)       # Store byte to heap
    li   $v0, 11           # Print character
    move $a0, $t2
    syscall
    sb   $t2, 0($s2)       # Copy to write buffer
    addi $s2, $s2, 1
    addi $s1, $s1, 1
    addi $t1, $t1, 1
    j    copy_loop
end_copy:
    # Null-terminate heap memory
    sb   $zero, 0($t1)
    # Skip delimiter
    lb   $t2, 0($s1)
    beq  $t2, $zero, skip_delimiter
    addi $s1, $s1, 1
skip_delimiter:
    # Print and copy newline
    li   $v0, 4
    la   $a0, newline
    syscall
    la   $t0, newline
    jal  copy_to_buffer

    # Write buffer to file
    jal  write_to_file

    # Restore registers and return
    lw   $ra, 0($sp)
    lw   $s3, 4($sp)
    lw   $s4, 8($sp)
    addi $sp, $sp, 12
    jr   $ra

# Function to copy string to write buffer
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
    li   $v0, 15           # Syscall for write to file
    move $a0, $s5          # File descriptor
    la   $a1, buffer_write # Buffer to write
    move $a2, $t1          # Buffer length
    syscall

    # Restore return address
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra
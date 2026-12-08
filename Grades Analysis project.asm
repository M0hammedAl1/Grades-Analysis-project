.data
grades:      .word 75, 90, 55, 80, 40
total:       .word 0
average:     .word 0
maximum:     .word 0
pass_count:  .word 0

.text
main:
    # Register organization:
    # $t0 = address of current grade / base address of data
    # $t1 = total
    # $t2 = student counter
    # $t3 = number of students
    # $t4 = current grade
    # $t5 = maximum grade
    # $t6 = passed students count
    # $t7 = passing threshold
    # $t8 = temporary comparison result
    # $t9 = average

    # Initialize base address of grades (MARS default data base)
    lui  $t0, 0x1001
    lw   $t5, 0($t0)          # maximum = first grade
    addi $t1, $zero, 0        # total = 0
    addi $t2, $zero, 0        # counter = 0
    addi $t3, $zero, 5        # number of students = 5
    addi $t6, $zero, 0        # pass_count = 0
    addi $t7, $zero, 60       # passing threshold = 60

calculate_loop:
    beq  $t2, $t3, calculations_done

    lw   $t4, 0($t0)          # load current grade
    add  $t1, $t1, $t4        # total += current grade

    # Update maximum if current grade is greater
    slt  $t8, $t5, $t4
    beq  $t8, $zero, check_pass
    addu $t5, $t4, $zero     # maximum = current grade

check_pass:
    # Count grades greater than or equal to 60
    slt  $t8, $t4, $t7
    bne  $t8, $zero, next_grade
    addi $t6, $t6, 1          # pass_count++

next_grade:
    addi $t0, $t0, 4          # next array element
    addi $t2, $t2, 1          # counter++
    j    calculate_loop

calculations_done:
    div  $t1, $t3
    mflo $t9                  # average = total / 5 (integer)

    # Reset base address and store results by fixed offsets:
    # total = 20, average = 24, maximum = 28, pass_count = 32
    lui  $t0, 0x1001
    sw   $t1, 20($t0)
    sw   $t9, 24($t0)
    sw   $t5, 28($t0)
    sw   $t6, 32($t0)


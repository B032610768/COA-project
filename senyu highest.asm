# =====================================================================
# MODULE 2: DISPLAY THE HIGHEST RAINFALL EACH WEEK
# =====================================================================
.data
# Test array: 7 rows (days) x 4 columns (weeks), stored row by row
rain: .word 10,20,30,40,  50,5,60,70,  15,25,35,45,  0,0,0,0,  99,12,8,33,  7,88,2,14,  60,3,100,9

msg_week:   .asciiz "Week "
msg_day:    .asciiz ": highest on day "
msg_open:   .asciiz " ("
msg_close:  .asciiz " mm)\n"
msg_all:    .asciiz "Overall highest: "
msg_onday:  .asciiz " mm on day "
msg_inweek: .asciiz ", Week "
msg_nl:     .asciiz "\n"

.text
.globl main
main:
    jal highest
    li $v0, 10              # exit
    syscall

# ---------- Highest module ----------
highest:
    la  $s0, rain           # array base address
    li  $s1, 0              # col = week index (0-3)
    li  $s5, 0              # overall highest: week
    li  $s6, -1             # overall highest: value
    li  $s7, 0              # overall highest: day

week_loop:
    beq $s1, 4, done_weeks  # all 4 weeks done?
    li  $s2, 0              # row = day index (0-6)
    li  $s3, -1             # highest this week
    li  $s4, 0              # day of highest this week

day_loop:
    beq $s2, 7, print_week  # all 7 days done?
    sll $t0, $s2, 2         # row * 4
    add $t0, $t0, $s1       # + col
    sll $t0, $t0, 2         # * 4 bytes
    add $t0, $t0, $s0       # + base address
    lw  $t1, 0($t0)         # t1 = rain[row][col]
    ble $t1, $s3, next_day  # not higher, skip
    move $s3, $t1           # new highest
    addi $s4, $s2, 1        # day number (1-7)
next_day:
    addi $s2, $s2, 1
    j day_loop

print_week:
    la $a0, msg_week
    li $v0, 4
    syscall
    addi $a0, $s1, 1        # week number (1-4)
    li $v0, 1
    syscall
    la $a0, msg_day
    li $v0, 4
    syscall
    move $a0, $s4
    li $v0, 1
    syscall
    la $a0, msg_open
    li $v0, 4
    syscall
    move $a0, $s3
    li $v0, 1
    syscall
    la $a0, msg_close
    li $v0, 4
    syscall

    ble $s3, $s6, next_week # update overall highest if needed
    move $s6, $s3
    move $s7, $s4
    addi $s5, $s1, 1
next_week:
    addi $s1, $s1, 1
    j week_loop

done_weeks:
    la $a0, msg_all
    li $v0, 4
    syscall
    move $a0, $s6
    li $v0, 1
    syscall
    la $a0, msg_onday
    li $v0, 4
    syscall
    move $a0, $s7
    li $v0, 1
    syscall
    la $a0, msg_inweek
    li $v0, 4
    syscall
    move $a0, $s5
    li $v0, 1
    syscall
    la $a0, msg_nl
    li $v0, 4
    syscall
    jr $ra
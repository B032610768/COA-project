.data
# =====================================================================
# MODULE 3: DISPLAY VALUES IN ASCENDING OR DESCENDING ORDER
# =====================================================================

rain:        .word 0:28			# 7days, 4weeks
buffer:      .space 20			# text typed by user
msg_menu:    .asciiz "\n===== Rainfall Menu =====\nDays: 1=Monday 2=Tuesday 3=Wednesday 4=Thursday\n      5=Friday 6=Saturday 7=Sunday\n1. Input/Update values\n2. Search a value\n3. Highest value\n4. Second-highest value\n5. Descending order\n6. Exit\nChoice: "
msg_choice:  .asciiz "Invalid choice. Enter 1-6.\n"
msg_desc:    .asciiz "\n--- Rainfall in Descending Order (mm) ---\n"
msg_space:   .asciiz " "
msg_end:     .asciiz "\n"
msg_stub:    .asciiz "\n[Module not merged yet]\n"
.align 2
sorted:      .word 0:28             # copy of rain, for sorting

.text
.globl main
main:
menu_loop:
    li   $v0, 4
    la   $a0, msg_menu
    syscall
    li   $v0, 8                 # read choice as text
    la   $a0, buffer
    li   $a1, 20
    syscall
    lb   $t0, buffer            # first character
    lb   $t1, buffer+1          # must be followed by Enter
    bne  $t1, 10, bad_choice
    beq  $t0, '1', do_input
    beq  $t0, '2', do_search
    beq  $t0, '3', do_highest
    beq  $t0, '4', do_second
    beq  $t0, '5', do_descending
    beq  $t0, '6', exit
bad_choice:
    li   $v0, 4
    la   $a0, msg_choice
    syscall
    j    menu_loop

do_input:
    jal  input
    j    menu_loop
do_search:
    jal  search
    j    menu_loop
do_highest:
    jal  highest
    j    menu_loop
do_second:
    jal  second_highest_module
    j    menu_loop
do_descending:
    jal  descending
    j    menu_loop
exit:
    li   $v0, 10
    syscall

# ---------- Stubs: REPLACE LATER with teammates' code ----------
input:
search:
highest:
second_highest_module:
    li   $v0, 4
    la   $a0, msg_stub
    syscall
    jr   $ra

# ---------- Descending order ----------
descending:
    # 1) copy rain into sorted, so rain stays unchanged
    la   $t0, rain
    la   $t1, sorted
    li   $t2, 0
desc_copy:
    lw   $t3, 0($t0)
    sw   $t3, 0($t1)
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, 1
    blt  $t2, 28, desc_copy

    # 2) bubble sort, largest first
    li   $t4, 27                # comparisons in this pass
desc_pass:
    la   $t1, sorted
    li   $t2, 0
desc_compare:
    lw   $t5, 0($t1)            # left
    lw   $t6, 4($t1)            # right
    bge  $t5, $t6, desc_no_swap
    sw   $t6, 0($t1)            # swap
    sw   $t5, 4($t1)
desc_no_swap:
    addi $t1, $t1, 4
    addi $t2, $t2, 1
    blt  $t2, $t4, desc_compare
    addi $t4, $t4, -1
    bgtz $t4, desc_pass

    # 3) print the 28 values
    li   $v0, 4
    la   $a0, msg_desc
    syscall
    la   $t1, sorted
    li   $t2, 0
desc_print:
    li   $v0, 1
    lw   $a0, 0($t1)
    syscall
    li   $v0, 4
    la   $a0, msg_space
    syscall
    addi $t1, $t1, 4
    addi $t2, $t2, 1
    blt  $t2, 28, desc_print
    li   $v0, 4
    la   $a0, msg_end
    syscall
    jr   $ra

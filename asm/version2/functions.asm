# args $a0 $a1, ret $v0 $v1

.text

# print_board: 8x8 inner + square numbers, then piece counts
print_board:
	la $t0, board
	addi $t0, $t0, 11       # idx 11 = (1, 1), doi 11 o la vi border *
	li $t1, 0               # r
	li $t3, 1               # n: next dark square

pb_row:
	li $t2, 8               # col cnt

pb_col:
	lb $a0, 0($t0)
	li $v0, 11
	syscall
	addi $t0, $t0, 1
	addi $t2, $t2, -1
	beq $t2, $zero, pb_num  # last col: no space
	li $a0, ' '
	li $v0, 11
	syscall
	j pb_col

pb_num:
	print_str(str_gap)
	li $t2, 0               # c

pb_ncol:
	add $t4, $t1, $t2
	andi $t4, $t4, 1
	bne $t4, $zero, pb_dark # r + c odd: dark
	print_str(str_light)
	j pb_nnext

pb_dark:
	li $a0, ' '
	li $v0, 11
	syscall
	bgt $t3, 9, pb_n        # 2 digits: no pad
	li $a0, ' '
	li $v0, 11
	syscall

pb_n:
	move $a0, $t3
	li $v0, 1
	syscall
	addi $t3, $t3, 1

pb_nnext:
	addi $t2, $t2, 1
	blt $t2, 8, pb_ncol
	li $a0, '\n'
	li $v0, 11
	syscall
	addi $t0, $t0, 2        # skip border
	addi $t1, $t1, 1	# xuong hang
	blt $t1, 8, pb_row
	print_str(msg_cnt_b)
	lw $a0, cnt_b
	li $v0, 1
	syscall
	print_str(msg_cnt_r)
	lw $a0, cnt_r
	li $v0, 1
	syscall
	li $a0, '\n'
	li $v0, 11
	syscall
	jr $ra

# sq_to_idx: n -> idx, n out of 1..32 -> 0 (border)
sq_to_idx:
	li $v0, 0
	blt $a0, 1, si_end
	bgt $a0, 32, si_end
	addi $t0, $a0, -1
	srl $t1, $t0, 2         # r = (n-1) / 4
	andi $t2, $t0, 3        # k = (n-1) mod 4
	sll $t2, $t2, 1         # c = 2k
	andi $t3, $t1, 1
	bne $t3, $zero, si_calc
	addi $t2, $t2, 1        # r even: c = 2k+1

si_calc:
	mul $t1, $t1, 10        # idx = 10r + c + 11
	add $v0, $t1, $t2
	addi $v0, $v0, 11

si_end:
	jr $ra

# check_side: $a0 char, $a1 side -> 1 if pawn or king of side
check_side:
	li $v0, 1
	beq $a0, $a1, cs_end    # pawn
	addi $t0, $a1, -32
	beq $a0, $t0, cs_end    # king
	li $v0, 0

cs_end:
	jr $ra

# check_dir: $a0 piece, $a1 d -> 1 if d in piece's dirs range
check_dir:
	li $t0, 0               # lo
	li $t1, 3               # hi
	bne $a0, 'b', cd_red
	li $t1, 1               # b: 0..1

cd_red:
	bne $a0, 'r', cd_scan
	li $t0, 2               # r: 2..3

cd_scan:
	la $t2, dirs
	sll $t3, $t0, 2
	add $t2, $t2, $t3       # &dirs[lo]
	li $v0, 0

cd_loop:
	bgt $t0, $t1, cd_end
	lw $t3, 0($t2)
	beq $t3, $a1, cd_yes
	addi $t0, $t0, 1
	addi $t2, $t2, 4
	j cd_loop

cd_yes:
	li $v0, 1

cd_end:
	jr $ra

# move_piece: board[t] = board[s], board[s] = '0'
move_piece:
	la $t0, board
	add $t1, $t0, $a0
	add $t2, $t0, $a1
	lb $t3, 0($t1)
	sb $t3, 0($t2)
	li $t3, '0'
	sb $t3, 0($t1)
	jr $ra

# try_promote: b at row 1 / r at row 8 -> -32
try_promote:
	la $t0, board
	add $t0, $t0, $a0
	lb $t1, 0($t0)
	li $t2, 10
	div $a0, $t2
	mflo $t2                # row = idx / 10
	bne $t1, 'b', tp_red
	bne $t2, 1, tp_end
	j tp_up

tp_red:
	bne $t1, 'r', tp_end
	bne $t2, 8, tp_end

tp_up:
	addi $t1, $t1, -32
	sb $t1, 0($t0)

tp_end:
	jr $ra

# remove_piece: board[idx] = '0', opponent cnt - 1
remove_piece:
	la $t0, board
	add $t0, $t0, $a0
	li $t1, '0'
	sb $t1, 0($t0)
	lw $t1, turn
	xori $t1, $t1, 0x10     # opponent
	la $t2, cnt_b
	beq $t1, 'b', rp_dec
	la $t2, cnt_r

rp_dec:
	lw $t3, 0($t2)
	addi $t3, $t3, -1
	sw $t3, 0($t2)
	jr $ra

# can_capture: $a0 s, $a1 d -> 1 if s+d enemy and s+2d empty
can_capture:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0
	move $s1, $a1
	la $t0, board
	add $t0, $t0, $s0
	add $t0, $t0, $s1
	lb $a0, 0($t0)          # mid first: '*' stops before s+2d
	lw $a1, turn
	xori $a1, $a1, 0x10     # opponent
	jal check_side
	beq $v0, $zero, cc_end
	la $t0, board
	add $t0, $t0, $s0
	sll $t1, $s1, 1
	add $t0, $t0, $t1
	lb $t1, 0($t0)          # landing
	li $v0, 0
	bne $t1, '0', cc_end
	li $v0, 1

cc_end:
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# ask_square: $a0 prompt -> $v0 idx, $v1 n as typed
ask_square:
	addi $sp, $sp, -8
	sw $ra, 4($sp)
	li $v0, 4
	syscall
	li $v0, 5
	syscall
	sw $v0, 0($sp)          # n
	move $a0, $v0
	jal sq_to_idx
	lw $v1, 0($sp)
	lw $ra, 4($sp)
	addi $sp, $sp, 8
	jr $ra

# options_menu: -> 1 if game over (draw agreed / resigned)
options_menu:
	print_str(msg_menu)
	li $v0, 5
	syscall
	beq $v0, 1, om_draw
	beq $v0, 2, om_resign
	li $v0, 0               # anything else: back to game
	jr $ra

om_draw:
	lw $t0, turn
	beq $t0, 'b', om_offer_b
	print_str(msg_offer_r)
	j om_answer

om_offer_b:
	print_str(msg_offer_b)

om_answer:
	li $v0, 5
	syscall
	beq $v0, 1, om_agreed
	print_str(msg_declined)
	li $v0, 0
	jr $ra

om_agreed:
	print_str(msg_draw)
	li $v0, 1
	jr $ra

om_resign:
	print_str(msg_resign_ask)
	li $v0, 5
	syscall
	beq $v0, 1, om_quit
	li $v0, 0               # not confirmed
	jr $ra

om_quit:
	lw $t0, turn            # opponent wins
	beq $t0, 'b', om_quit_b
	print_str(msg_resign_r)
	print_str(msg_win_b)
	li $v0, 1
	jr $ra

om_quit_b:
	print_str(msg_resign_b)
	print_str(msg_win_r)
	li $v0, 1
	jr $ra

# do_step: $a0 s, $a1 t -> move, promote
do_step:
	addi $sp, $sp, -8
	sw $ra, 4($sp)
	sw $s0, 0($sp)
	move $s0, $a1
	jal move_piece
	move $a0, $s0
	jal try_promote
	lw $s0, 0($sp)
	lw $ra, 4($sp)
	addi $sp, $sp, 8
	jr $ra

# do_capture: $a0 s, $a1 t -> remove mid, move, promote
do_capture:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0
	move $s1, $a1
	add $a0, $s0, $s1
	sra $a0, $a0, 1         # mid = (s + t) / 2
	jal remove_piece
	move $a0, $s0
	move $a1, $s1
	jal move_piece
	move $a0, $s1
	jal try_promote
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# can_capture_any: $a0 s -> 1 if any allowed dir can capture
can_capture_any:
	addi $sp, $sp, -16
	sw $ra, 12($sp)
	sw $s0, 8($sp)
	sw $s1, 4($sp)
	sw $s2, 0($sp)
	move $s0, $a0
	li $s1, 0               # i*4

cca_loop:
	lw $s2, dirs($s1)       # d
	lb $a0, board($s0)      # reread: promoted mid-chain -> king dirs
	move $a1, $s2
	jal check_dir
	beq $v0, $zero, cca_next
	move $a0, $s0
	move $a1, $s2
	jal can_capture
	bne $v0, $zero, cca_end

cca_next:
	addi $s1, $s1, 4
	blt $s1, 16, cca_loop
	li $v0, 0

cca_end:
	lw $s2, 0($sp)
	lw $s1, 4($sp)
	lw $s0, 8($sp)
	lw $ra, 12($sp)
	addi $sp, $sp, 16
	jr $ra

# side_can_capture: -> 1 if any piece of turn can capture
side_can_capture:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	li $s0, 1               # n

scc_loop:
	move $a0, $s0
	jal sq_to_idx
	move $s1, $v0           # idx
	lb $a0, board($s1)
	lw $a1, turn
	jal check_side
	beq $v0, $zero, scc_next
	move $a0, $s1
	jal can_capture_any
	bne $v0, $zero, scc_end # found, $v0 = 1

scc_next:
	addi $s0, $s0, 1
	ble $s0, 32, scc_loop
	li $v0, 0

scc_end:
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# print_capturers: print squares of turn's pieces that can capture
print_capturers:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	print_str(msg_must_cap)
	li $s0, 1               # n

pcp_loop:
	move $a0, $s0
	jal sq_to_idx
	move $s1, $v0           # idx
	lb $a0, board($s1)
	lw $a1, turn
	jal check_side
	beq $v0, $zero, pcp_next
	move $a0, $s1
	jal can_capture_any
	beq $v0, $zero, pcp_next
	li $a0, ' '             # space before each n: no trailing space
	li $v0, 11
	syscall
	move $a0, $s0
	li $v0, 1
	syscall

pcp_next:
	addi $s0, $s0, 1
	ble $s0, 32, pcp_loop
	li $a0, '\n'
	li $v0, 11
	syscall
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# is_legal: $a0 s, $a1 t -> 1 if s -> t legal (V2, F5)
is_legal:
	addi $sp, $sp, -16
	sw $ra, 12($sp)
	sw $s0, 8($sp)
	sw $s1, 4($sp)
	sw $s2, 0($sp)
	move $s0, $a0
	move $s1, $a1
	lb $s2, board($s0)      # piece
	move $a0, $s2
	lw $a1, turn
	jal check_side
	beq $v0, $zero, il_end
	sub $s1, $s1, $s0       # diff = t - s
	andi $t0, $s1, 1
	beq $t0, $zero, il_jump

	lw $t0, must_cap        # odd: step, not allowed if must capture
	li $v0, 0
	bne $t0, $zero, il_end
	move $a0, $s2           # d = diff
	move $a1, $s1
	jal check_dir
	beq $v0, $zero, il_end
	add $t0, $s0, $s1
	lb $t1, board($t0)      # t
	li $v0, 0
	bne $t1, '0', il_end
	li $v0, 1
	j il_end

il_jump:
	sra $s1, $s1, 1         # even: jump, d = diff / 2
	move $a0, $s2
	move $a1, $s1
	jal check_dir
	beq $v0, $zero, il_end
	move $a0, $s0
	move $a1, $s1
	jal can_capture

il_end:
	lw $s2, 0($sp)
	lw $s1, 4($sp)
	lw $s0, 8($sp)
	lw $ra, 12($sp)
	addi $sp, $sp, 16
	jr $ra

# has_move: $a0 s -> 1 if piece at s has a legal move
has_move:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0
	li $s1, 1               # n

hm_loop:
	move $a0, $s1
	jal sq_to_idx
	move $a1, $v0           # t
	move $a0, $s0
	jal is_legal
	bne $v0, $zero, hm_end  # found, $v0 = 1
	addi $s1, $s1, 1
	ble $s1, 32, hm_loop
	li $v0, 0

hm_end:
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# side_has_move: -> 1 if any piece of turn has a legal move
side_has_move:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	lw $v0, must_cap        # can capture = has move
	bne $v0, $zero, shm_end
	li $s0, 1               # n

shm_loop:
	move $a0, $s0
	jal sq_to_idx
	move $s1, $v0           # idx
	lb $a0, board($s1)
	lw $a1, turn
	jal check_side
	beq $v0, $zero, shm_next
	move $a0, $s1
	jal has_move
	bne $v0, $zero, shm_end # found, $v0 = 1

shm_next:
	addi $s0, $s0, 1
	ble $s0, 32, shm_loop
	li $v0, 0

shm_end:
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# print_moves: $a0 s -> print squares the piece at s can reach
print_moves:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0
	print_str(msg_moves)
	li $s1, 1               # n

pm_loop:
	move $a0, $s1
	jal sq_to_idx
	move $a1, $v0           # t
	move $a0, $s0
	jal is_legal
	beq $v0, $zero, pm_next
	li $a0, ' '             # space before each n: no trailing space
	li $v0, 11
	syscall
	move $a0, $s1
	li $v0, 1
	syscall

pm_next:
	addi $s1, $s1, 1
	ble $s1, 32, pm_loop
	li $a0, '\n'
	li $v0, 11
	syscall
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# ask_move: -> $v0 s, $v1 t, retry until legal; s = 0: game ended in menu
ask_move:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)

am_loop:
	la $a0, msg_start
	jal ask_square
	move $s0, $v0
	bne $v1, $zero, am_start
	jal options_menu        # typed 0
	beq $v0, $zero, am_loop
	li $v0, 0               # game over: s = 0
	j am_end

am_start:
	beq $s0, $zero, am_e1   # out of 1..32
	lb $a0, board($s0)
	lw $a1, turn
	jal check_side
	beq $v0, $zero, am_e2   # not own piece
	move $a0, $s0
	jal has_move
	beq $v0, $zero, am_e34
	move $a0, $s0
	jal print_moves
	la $a0, msg_land
	jal ask_square
	move $s1, $v0
	beq $s1, $zero, am_e1
	move $a0, $s0
	move $a1, $s1
	jal is_legal
	bne $v0, $zero, am_ok
	print_str(msg_e5)       # bad landing: back to start
	j am_loop

am_e1:
	print_str(msg_e1)
	j am_loop

am_e2:
	print_str(msg_e2)
	j am_loop

am_e34:
	lw $t0, must_cap        # no move: E3 if must capture, else E4
	beq $t0, $zero, am_e4
	print_str(msg_e3)
	j am_loop

am_e4:
	print_str(msg_e4)
	j am_loop

am_ok:
	move $v0, $s0
	move $v1, $s1

am_end:
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# ask_chain_landing: $a0 s -> t, must_cap = 1 here so capture only (V4, V5)
ask_chain_landing:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0

acl_loop:
	la $a0, msg_land
	jal ask_square
	move $s1, $v0
	beq $s1, $zero, acl_e1  # out of 1..32
	move $a0, $s0
	move $a1, $s1
	jal is_legal
	bne $v0, $zero, acl_ok
	print_str(msg_e5)
	j acl_loop

acl_e1:
	print_str(msg_e1)
	j acl_loop

acl_ok:
	move $v0, $s1
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# play_captures: $a0 s, $a1 t (first capture legal) -> 1 if game over
play_captures:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0
	move $s1, $a1

pc_loop:
	move $a0, $s0
	move $a1, $s1
	jal do_capture
	lw $t0, turn            # O5: opponent's color
	beq $t0, 'b', pc_cap_r
	print_str(msg_cap_b)
	j pc_board

pc_cap_r:
	print_str(msg_cap_r)

pc_board:
	jal print_board
	lw $t0, turn
	lw $t1, cnt_r           # opponent cnt
	beq $t0, 'b', pc_left
	lw $t1, cnt_b

pc_left:
	bne $t1, $zero, pc_more
	beq $t0, 'b', pc_win_b  # O7: turn wins
	print_str(msg_win_r)
	j pc_over

pc_win_b:
	print_str(msg_win_b)

pc_over:
	li $v0, 1
	j pc_end

pc_more:
	move $a0, $s1
	jal can_capture_any
	beq $v0, $zero, pc_end  # chain done, $v0 = 0
	print_str(msg_chain)
	move $s0, $s1
	move $a0, $s0
	jal print_moves
	move $a0, $s0
	jal ask_chain_landing
	move $s1, $v0
	j pc_loop

pc_end:
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# play_turn: -> 1 if game over
play_turn:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	jal side_can_capture
	sw $v0, must_cap        # fixed for the whole turn
	jal side_has_move
	bne $v0, $zero, pt_turn
	lw $t0, turn            # no move: opponent wins
	beq $t0, 'b', pt_stuck_b
	print_str(msg_stuck_r)
	print_str(msg_win_b)
	j pt_over

pt_stuck_b:
	print_str(msg_stuck_b)
	print_str(msg_win_r)

pt_over:
	li $v0, 1
	j pt_end

pt_turn:
	lw $t0, turn            # O2
	beq $t0, 'b', pt_b
	print_str(msg_turn_r)
	j pt_hint

pt_b:
	print_str(msg_turn_b)

pt_hint:
	lw $t0, must_cap
	beq $t0, $zero, pt_ask
	jal print_capturers

pt_ask:
	jal ask_move
	move $s0, $v0
	move $s1, $v1
	beq $s0, $zero, pt_over # ended in menu
	sub $t0, $s1, $s0
	andi $t0, $t0, 1
	beq $t0, $zero, pt_cap  # even = capture
	move $a0, $s0
	move $a1, $s1
	jal do_step
	lw $t0, turn
	xori $t0, $t0, 0x10     # swap turn
	sw $t0, turn
	jal print_board
	li $v0, 0
	j pt_end

pt_cap:
	move $a0, $s0
	move $a1, $s1
	jal play_captures
	bne $v0, $zero, pt_end  # game over, $v0 = 1
	lw $t0, turn
	xori $t0, $t0, 0x10     # swap turn
	sw $t0, turn
	li $v0, 0

pt_end:
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

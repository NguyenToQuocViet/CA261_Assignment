.include "macros.asm"

.data
# 10x10
#'*' border
#(r, c) -> idx (r+1)*10 + (c+1)
board:          .ascii "**********"
                .ascii "*-r-r-r-r*"
                .ascii "*r-r-r-r-*"
                .ascii "*-r-r-r-r*"
                .ascii "*0-0-0-0-*"
                .ascii "*-0-0-0-0*"
                .ascii "*b-b-b-b-*"
                .ascii "*-b-b-b-b*"
                .ascii "*b-b-b-b-*"
                .ascii "**********"

# UL UR DL DR
dirs:           .word -11, -9, 9, 11

turn:           .word 'b'   # 'b' / 'r', swap: xor 0x10
cnt_b:          .word 12
cnt_r:          .word 12
must_cap:       .word 0     # 1: turn must capture

msg_turn_b:     .asciiz "Black's turn.\n"
msg_turn_r:     .asciiz "Red's turn.\n"
msg_start:      .asciiz "Enter starting square: "
msg_land:       .asciiz "Enter landing square: "
msg_moves:      .asciiz "Possible moves:"
msg_e1:         .asciiz "Square must be from 1 to 32.\n"
msg_e2:         .asciiz "That square does not have your piece.\n"
msg_e3:         .asciiz "That piece cannot capture. Choose one from the list.\n"
msg_e4:         .asciiz "That piece has no valid move.\n"
msg_e5:         .asciiz "That piece cannot move there.\n"
msg_cap_b:      .asciiz "Captured Black's piece.\n"
msg_cap_r:      .asciiz "Captured Red's piece.\n"
msg_chain:      .asciiz "Chaining possible.\n"
msg_win_b:      .asciiz "Black wins!\n"
msg_win_r:      .asciiz "Red wins!\n"
msg_stuck_b:    .asciiz "Black has no valid move.\n"
msg_stuck_r:    .asciiz "Red has no valid move.\n"
msg_must_cap:   .asciiz "Capture possible. You must start from:"
msg_cnt_b:      .asciiz "Black: "
msg_cnt_r:      .asciiz "  Red: "
msg_hint:       .asciiz "Enter 0 at the starting square for options.\n"
msg_menu:       .asciiz "1. Offer a draw\n2. Resign\n3. Back to game\nChoose: "
msg_offer_b:    .asciiz "Black offers a draw. Red, accept? (1 = yes, 0 = no): "
msg_offer_r:    .asciiz "Red offers a draw. Black, accept? (1 = yes, 0 = no): "
msg_declined:   .asciiz "Draw declined.\n"
msg_draw:       .asciiz "Draw!\n"
msg_resign_ask: .asciiz "Resign? (1 = yes, 0 = no): "
msg_resign_b:   .asciiz "Black resigns.\n"
msg_resign_r:   .asciiz "Red resigns.\n"
str_gap:        .asciiz "    "
str_light:      .asciiz "  -"

.text
main:
	jal print_board
	print_str(msg_hint)

mn_loop:
	jal play_turn
	beq $v0, $zero, mn_loop
	li $v0, 10
	syscall

.include "functions.asm"

.data
gridsize: .byte 8,8
character: .byte 0,0
match: .byte 0,0
stick: .byte 0,0
shadowMonster: .byte 0,0
fearFactor: .byte 0
hasMatch: .byte 0
litCandle: .byte 0
msgStatus: .string "Fear: "
msgMatch: .string "Match: "
msgCandle: .string "Candle: "
msgYes: .string "Yes"
msgNo: .string "No"
msgWin: .string "The candle is lit! You Win!\n"
msgLoss: .string "The shadow consumed you... Game Over!\n"
msgRestart: .string "--Game Restarted--\n"
msgBlock: .string "You bumped into a wall.\n"
promptWidth: .string "Enter the grid width (6-20): "
promptHeight: .string "Enter the grid height (6-20): "
msgInvalidDim: .string "Invalid. Please enter a number from 6 to 20.\n"
msgControls: .string "Controls: W/A/S/D move | R restart | Q quit\n"
msgPlayAgain: .string "Play again? (Y/N): "
msgUseSame: .string "Use same size? (Y = same / N = new): "
    .align 2
seed:   .word 1

.text
.global _start


# ===== STARTUP/SETUP ===== #


_start:
    jal getGridSize
    jal reseedRand
    jal placeAllEntities
    jal gameLoop
    j exit


# ===== Grid size prompt (width then height, with validation) ===== #


getGridSize:
    addi sp, sp, -4
    sw ra, 0(sp)


getWidth:
    la a0, promptWidth
    li a7, 4
    ecall
    li a7, 5
    ecall
    mv t0, a0
    li t2, 6
    blt t0, t2, invalidWidth
    li t3, 20
    bgt t0, t3, invalidWidth
    j getHeight


invalidWidth:
    la a0, msgInvalidDim
    li a7, 4
    ecall
    j getWidth


getHeight:
    li a0, 10
    li a7, 11
    ecall
    la a0, promptHeight
    li a7, 4
    ecall
    li a7, 5
    ecall
    mv t1, a0
    li t2, 6
    blt t1, t2, invalidHeight
    li t3, 20
    bgt t1, t3, invalidHeight
    j validHeight


invalidHeight:
    la a0, msgInvalidDim
    li a7, 4
    ecall
    j getHeight


validHeight:
    la t4, gridsize
    sb t0, 0(t4)
    sb t1, 1(t4)
    lw ra, 0(sp)
    addi sp, sp, 4
    ret


# ===== MAIN GAME LOOP ===== #


gameLoop:
    addi sp, sp, -4
    sw ra, 0(sp)
    jal printBoard
    jal printHud


gameLoopTop:
    jal printControls
    jal readKey

    mv t0, a0
    li a0, 10
    li a7, 11
    ecall
    mv a0, t0

    addi t3, x0, 'q'
    beq a0, t3, exitLoop
    addi t3, x0, 'r'
    beq a0, t3, restart
    addi t3, x0, 'Q'
    beq a0, t3, exitLoop
    addi t3, x0, 'R'
    beq a0, t3, restart

    jal processKey
    beq a0, x0, gameLoopTop
    jal movePlayer
    bne a0, x0, blockedMove
    jal moveShadowToPlayer
    jal checkInteractions

    lbu t0, litCandle
    bne t0, x0, winGame
    lbu t1, fearFactor
    li t2, 100
    bge t1, t2, loseGame

    jal printBoard
    jal printHud
    j gameLoopTop


blockedMove:
    li a0, 10
    li a7, 11
    ecall
    la a0, msgBlock
    li a7, 4
    ecall


afterTurn:
    lbu t0, litCandle
    bne t0, x0, winGame
    lbu t1, fearFactor
    li t2, 100
    bge t1, t2, loseGame
    jal printBoard
    jal printHud
    j gameLoopTop


restart:
    li a0, 10
    li a7, 11
    ecall
    jal getGridSize
    jal restartGame
    jal printRestart
    jal printBoard
    jal printHud
    j gameLoopTop


restartGame:
    addi sp, sp, -4
    sw ra, 0(sp)

    la t0, hasMatch
    sb x0, 0(t0)
    la t0, litCandle
    sb x0, 0(t0)
    la t0, fearFactor
    sb x0, 0(t0)
    jal reseedRand
    jal placeAllEntities

    lw ra, 0(sp)
    addi sp, sp, 4
    ret


restartSameGame:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)

    la a0, msgRestart
    li a7, 4
    ecall

    jal reseedRand

    la t0, fearFactor
    sb x0, 0(t0)
    la t0, hasMatch
    sb x0, 0(t0)
    la t0, litCandle
    sb x0, 0(t0)

    jal placeAllEntities
    jal printBoard
    jal printHud
    j gameLoopTop

    lw ra, 12(sp)
    lw s0, 8(sp)
    lw s1, 4(sp)
    lw s2, 0(sp)
    addi sp, sp, 16
    ret


# ===== WIN/LOSE/EXIT ===== #


winGame:
    j printWin


loseGame:
    j printLoss


exitLoop:
    lw ra, 0(sp)
    addi sp, sp, 4
    ret


exit:
    li a7, 10
    ecall


# ===== END SCREENS ===== #


printWin:
    la a0, msgWin
    li a7, 4
    ecall
    jal askReplay
    beq a0, x0, exitLoop
    li t0, 1
    beq a0, t0, restartSameGame
    j restart


printLoss:
    la a0, msgLoss
    li a7, 4
    ecall
    jal askReplay
    beq a0, x0, exitLoop
    li t0, 1
    beq a0, t0, restartSameGame
    j restart


askReplay:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)


askAgain:
    la a0, msgPlayAgain
    li a7, 4
    ecall

    jal readKey
    mv s0, a0
    li a0, 10
    li a7, 11
    ecall

    addi t0, x0, 'y'
    beq s0, t0, askSameGame
    addi t0, x0, 'Y'
    beq s0, t0, askSameGame
    addi t0, x0, 'n'
    beq s0, t0, quitGame
    addi t0, x0, 'N'
    beq s0, t0, quitGame
    j askAgain


askSameGame:
    li a0, 10
    li a7, 11
    ecall
    la a0, msgUseSame
    li a7, 4
    ecall

    jal readKey
    mv s1, a0
    li a0, 10
    li a7, 11
    ecall

    addi t0, x0, 'y'
    beq s1, t0, sameGame
    addi t0, x0, 'Y'
    beq s1, t0, sameGame
    addi t0, x0, 'n'
    beq s1, t0, newGame
    addi t0, x0, 'N'
    beq s1, t0, newGame
    j askSameGame


sameGame:
    li a0, 1
    j done


newGame:
    li a0, 2
    j done


quitGame:
    li a0, 0


done:
    lw ra, 12(sp)
    lw s0, 8(sp)
    lw s1, 4(sp)
    lw s2, 0(sp)
    addi sp, sp, 16
    ret


# ===== DISPLAYING ===== #


printBoard:
    # Draw per cell:
    #   1) Wall if on border
    #   2) Player '@'
    #   3) Shadow 'S'
    #   4) Match 'm' (hidden when hasMatch == 1)
    #   5) Candle 'c' (hidden when litCandle == 1)
    #   6) Else '.'

    addi sp, sp, -36
    sw s0, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    sw s3, 12(sp)
    sw s4, 16(sp)
    sw s5, 20(sp)
    sw s6, 24(sp)
    sw s7, 28(sp)
    sw ra, 32(sp)

    la t0, gridsize
    lbu t2, 0(t0)
    lbu t1, 1(t0)
    li t3, 0
    li t4, 0
    addi t5, t1, -1
    addi t6, t2, -1

    la t0, character
    lbu s0, 0(t0)
    lbu s1, 1(t0)
    la t0, shadowMonster
    lbu s2, 0(t0)
    lbu s3, 1(t0)
    la t0, match
    lbu s4, 0(t0)
    lbu s5, 1(t0)
    la t0, stick
    lbu s6, 0(t0)
    lbu s7, 1(t0)
    la t0, hasMatch
    lbu a4, 0(t0)
    la t0, litCandle
    lbu a5, 0(t0)

    li t3, 0
    j loopRows


loopRows:
    beq t3, t1, boardComplete
    li t4, 0
    j loopCols


loopCols:
    beq t4, t2, endRow

    li a0, '.'
    beq t3, x0, drawWall
    beq t4, x0, drawWall
    beq t3, t5, drawWall
    beq t4, t6, drawWall

    bne t3, s1, checkShadow
    bne t4, s0, checkShadow
    li a0, '@'
    j emit


checkShadow:
    bne t3, s3, checkMatchGate
    bne t4, s2, checkMatchGate
    li a0, 'S'
    j emit


checkMatchGate:
    bne a4, x0, checkStickGate
    bne t3, s5, checkStickGate
    bne t4, s4, checkStickGate
    li a0, 'm'
    j emit
    

checkStickGate:
    bne a5, x0, emit
    bne t3, s7, emit
    bne t4, s6, emit
    li a0, 'c'
    j emit


drawWall:
    li a0, '#'


emit:
    li a7, 11
    ecall
    addi t4, t4, 1
    j loopCols


endRow:
    li a0, 10
    li a7, 11
    ecall
    addi t3, t3, 1
    j loopRows


boardComplete:
    lw s0, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    lw s4, 16(sp)
    lw s5, 20(sp)
    lw s6, 24(sp)
    lw s7, 28(sp)
    lw ra, 32(sp)
    addi sp, sp, 36
    ret


printHud:
    la t0, hasMatch
    lbu t1, 0(t0)
    la t0, litCandle
    lbu t2, 0(t0)
    la t0, fearFactor
    lbu t3, 0(t0)

    la a0, msgStatus
    li a7, 4
    ecall
    mv a0, t3
    li a7, 1
    ecall

    li a0, 10
    li a7, 11
    ecall

    la a0, msgMatch
    li a7, 4
    ecall
    beq t1, x0, noMatch
    la a0, msgYes
    j showLit


noMatch:
    la a0, msgNo


showLit:
    li a7, 4
    ecall
    li a0, 10
    li a7, 11
    ecall

    la a0, msgCandle
    li a7, 4
    ecall
    beq t2, x0, notLit
    la a0, msgYes
    j hudEnd


notLit:
    la a0, msgNo


hudEnd:
    li a7, 4
    ecall
    li a0, 10
    li a7, 11
    ecall

    li a0, 10
    li a7, 11
    ecall
    ret


printControls:
    la a0, msgControls
    li a7, 4
    ecall
    li a0, '>'
    li a7, 11
    ecall
    li a0, ' '
    li a7, 11
    ecall
    ret


printRestart:
    la a0, msgRestart
    li a7, 4
    ecall 
    ret


# ===== INPUT ===== #


readKey:
    li a7, 12
    ecall
    ret


processKey:
    addi t0, x0, 'w'
    beq a0, t0, up
    addi t0, x0, 'W'
    beq a0, t0, up

    addi t0, x0, 's'
    beq a0, t0, down
    addi t0, x0, 'S'
    beq a0, t0, down

    addi t0, x0, 'a'
    beq a0, t0, left
    addi t0, x0, 'A'
    beq a0, t0, left

    addi t0, x0, 'd'
    beq a0, t0, right
    addi t0, x0, 'D'
    beq a0, t0, right

    mv a0, x0
    mv a1, x0
    mv a2, x0
    ret


up:
    li a0, 1
    li a1, 0
    li a2, -1
    ret


down:
    li a0, 1
    li a1, 0
    li a2, 1
    ret


left:
    li a0, 1
    li a1, -1
    li a2, 0
    ret


right:
    li a0, 1
    li a1, 1
    li a2, 0
    ret


# ===== MOVEMENT/RULES ===== #


movePlayer:
    la t0, character
    lbu t1, 0(t0)
    lbu t2, 1(t0)
    add t3, t1, a1
    add t4, t2, a2
    la t5, gridsize
    lbu t6, 0(t5)
    lbu a4, 1(t5)
    addi a5, t6, -1
    addi a6, a4, -1

    beq t3, x0, blockedTile
    beq t4, x0, blockedTile
    beq t3, a5, blockedTile
    beq t4, a6, blockedTile

    sb t3, 0(t0)
    sb t4, 1(t0)
    li a0, 0
    ret


blockedTile:
    li a0, 1
    ret


moveShadowToPlayer:
    # Purpose: Move shadow one tile toward player (greedy Manhattan step),
    #          then clamp inside the inner play area (avoid touching walls).
    # Logic:
    #   - Adjust X toward player.x (+/-1 or 0), clamp to [1, width-2]
    #   - Adjust Y toward player.y (+/-1 or 0), clamp to [1, height-2]
    #   - Store updated (x,y)

    la t0, character
    lbu t1, 0(t0)
    lbu t2, 1(t0)
    la t3, shadowMonster
    lbu t4, 0(t3)
    lbu t5, 1(t3)

    la t6, gridsize
    lbu a3, 0(t6)
    lbu a4, 1(t6)
    addi a5, a3, -1
    addi a6, a4, -1


checkShadowX:
    blt t4, t1, moveShadowRight
    bgt t4, t1, moveShadowLeft
    j checkShadowY


moveShadowRight:
    addi t4, t4, 1
    bge t4, a5, keepShadowInRightWall
    j checkShadowY


moveShadowLeft:
    addi t4, t4, -1
    ble t4, x0, keepShadowInLeftWall
    j checkShadowY


keepShadowInRightWall:
    addi t4, a5, -1
    j checkShadowY


keepShadowInLeftWall:
    li t4, 1
    j checkShadowY


checkShadowY:
    blt t5, t2, moveShadowDown
    bgt t5, t2, moveShadowUp
    j saveShadowPosition


moveShadowDown:
    addi t5, t5, 1
    bge t5, a6, keepShadowInBottomWall
    j saveShadowPosition


moveShadowUp:
    addi t5, t5, -1
    ble t5, x0, keepShadowInTopWall
    j saveShadowPosition


keepShadowInBottomWall:
    addi t5, a6, -1
    j saveShadowPosition


keepShadowInTopWall:
    li t5, 1
    j saveShadowPosition


saveShadowPosition:
    la t3, shadowMonster
    sb t4, 0(t3)
    sb t5, 1(t3)
    ret


checkInteractions:
    # - If player on match: set hasMatch = 1
    # - If hasMatch and player on candle (stick): set litCandle = 1 and clear hasMatch
    # - If Manhattan distance(player, shadow) < 2: fear += 10 (max 100) and
    #   respawn the shadow at a new random location (generateShadowPos)

    la t0, character
    lbu t1, 0(t0)
    lbu t2, 1(t0)


checkMatchPickup:
    la t3, match
    lbu t4, 0(t3)
    lbu t5, 1(t3)
    bne t1, t4, checkCandlePickup
    bne t2, t5, checkCandlePickup
    la t6, hasMatch 
    li a0, 1
    sb a0, 0(t6)


checkCandlePickup:
    la t6, hasMatch
    lbu a0, 0(t6)
    beq a0, x0, checkFearFactor
    la t3, stick
    lbu t4, 0(t3)
    lbu t5, 1(t3)
    bne t1, t4, checkFearFactor
    bne t2, t5, checkFearFactor
    la t6, litCandle
    li a0, 1
    sb a0, 0(t6)
    la t6, hasMatch
    sb x0, 0(t6)


checkFearFactor:
    addi sp, sp, -4
    sw ra, 0(sp)

    la t3, shadowMonster
    lbu a1, 0(t3)
    lbu a2, 1(t3)
    sub a3, a1, t1
    blt a3, x0, absX
    j absXDone


absX:
    sub a3, x0, a3


absXDone:
    sub a4, a2, t2
    blt a4, x0, absY
    j absYDone


absY:
    sub a4, x0, a4


absYDone:
    add a5, a3, a4
    li t0, 2
    bge a5, t0, endInteractions
    la t6, fearFactor
    lbu a0, 0(t6)
    addi a0, a0, 10
    li t1, 100
    ble a0, t1, storeFear
    li a0, 100


storeFear:
    sb a0, 0(t6)
    jal generateShadowPos


endInteractions:
    lw ra, 0(sp)
    addi sp, sp, 4
    ret


# ===== PLACEMENT/RANDOM ===== #


placeAllEntities:
    addi sp, sp, -4
    sw ra, 0(sp)

    la t5, gridsize
    lbu t6, 0(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi t0, a0, 1
    la t6, character
    sb t0, 0(t6)

    la t5, gridsize
    lbu t6, 1(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi t1, a0, 1
    la t6, character
    sb t1, 1(t6)

    jal generateMatchPos
    jal generateStickPos
    jal generateShadowPos
    lw ra, 0(sp)
    addi sp, sp, 4
    ret


generateMatchPos:
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)


retryMatch:
    la t5, gridsize
    lbu t6, 0(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi s0, a0, 1

    la t5, gridsize
    lbu t6, 1(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi s1, a0, 1

    la t6, character
    lbu t2, 0(t6)
    lbu t3, 1(t6)
    bne s0, t2, validMatch
    bne s1, t3, validMatch
    j retryMatch


validMatch:
    la t6, match
    sb s0, 0(t6)
    sb s1, 1(t6)
    lw s1, 8(sp)
    lw s0, 4(sp)
    lw ra, 0(sp)
    addi sp, sp, 12
    ret


generateStickPos:
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)


retryStick:
    la t5, gridsize
    lbu t6, 0(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi s0, a0, 1

    la t5, gridsize
    lbu t6, 1(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi s1, a0, 1

    la t6, character
    lbu t2, 0(t6)
    lbu t3, 1(t6)
    bne s0, t2, checkMatchPos
    bne s1, t3, checkMatchPos
    j retryStick
    

checkMatchPos:
    la t6, match
    lbu t4, 0(t6)
    lbu t5, 1(t6)
    bne s0, t4, validStick
    bne s1, t5, validStick
    j retryStick


validStick:
    la t6, stick
    sb s0, 0(t6)
    sb s1, 1(t6)
    lw s1, 8(sp)
    lw s0, 4(sp)
    lw ra, 0(sp)
    addi sp, sp, 12
    ret


generateShadowPos:
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s0, 4(sp)
    sw s1, 8(sp)
    

retryShadow:
    la t5, gridsize
    lbu t6, 0(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi s0, a0, 1

    la t5, gridsize
    lbu t6, 1(t5)
    addi a3, t6, -2
    jal randLowerBound
    addi s1, a0, 1

    la t6, character
    lbu t2, 0(t6)
    lbu t3, 1(t6)
    bne s0, t2, checkShadowMatch
    bne s1, t3, checkShadowMatch
    j retryShadow


checkShadowMatch:
    la t6, match
    lbu t4, 0(t6)
    lbu t5, 1(t6)
    bne s0, t4, checkShadowStick
    bne s1, t5, checkShadowStick
    j retryShadow


checkShadowStick:
    la t6, stick
    lbu a4, 0(t6)
    lbu a5, 1(t6)
    bne s0, a4, validShadow
    bne s1, a5, validShadow
    j retryShadow


validShadow:
    la t6, shadowMonster
    sb s0, 0(t6)
    sb s1, 1(t6)
    lw s1, 8(sp)
    lw s0, 4(sp)
    lw ra, 0(sp)
    addi sp, sp, 12
    ret


reseedRand:
    li a7, 30
    ecall

    add a0, a0, sp
    xor a0, a0, ra
    slli t2, a0, 13
    xor a0, a0, t2
    srli t2, a0, 17
    xor a0, a0, t2
    slli t2, a0, 5
    xor a0, a0, t2

    la t3, seed
    sw a0, 0(t3)
    ret


rand:
    la t0, seed
    lw t1, 0(t0)
    slli t2, t1, 13
    xor t1, t1, t2
    srli t2, t1, 17
    xor t1, t1, t2
    slli t2, t1, 5
    xor t1, t1, t2
    sw t1, 0(t0)
    li t3, 0x7fffffff
    and a0, t1, t3
    ret

     
randLowerBound:
    # Input:  a3 = bound (> 0)
    # Output: a0 uniform integer in [0, bound)
    # Method:
    #   1) Build bit_filter = (smallest power-of-two >= bound) - 1 in binary
    #   2) Draw R = rand(), X = R & bit_filter  (keep only low bits)
    #   3) If X >= bound, resample (reject tail); else return X
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   a1, 4(sp)
    li   a1, 1


expandBitFilterToCoverBound:
    bgeu a1, a3, finalizeBitFilter
    slli a1, a1, 1
    j    expandBitFilterToCoverBound


finalizeBitFilter:
    addi a1, a1, -1


resampleUntilBelowBound:
    jal  ra, rand
    and  a0, a0, a1
    bgeu a0, a3, resampleUntilBelowBound

    lw   a1, 4(sp)
    lw   ra, 0(sp)
    addi sp, sp, 8
    ret


# Citation of xorshift32 prng (Marsaglia 2003) and unbiased ranged int via mask/reject
#
# George Marsaglia. 2003. Xorshift RNGs. Journal of Statistical Software 8, 14 (2003), 1–6.
# https://doi.org/10.18637/jss.v008.i14
#
# Daniel Lemire. 2019. Fast Random Integer Generation in an Interval.
# ACM Transactions on Modeling and Computer Simulation 29, 1 (2019), Article 3, 12 pages.
# https://doi.org/10.1145/3230636

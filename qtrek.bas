'qtrek
'star trek themed game for dos / dosemu / dosbox
'run: qbasic /run qtrek.bas

DECLARE SUB display ()
DECLARE SUB explode10 ()
DECLARE SUB explode11 ()
DECLARE SUB explode9 ()
DECLARE SUB explode12 ()
DECLARE SUB box (boxW%)
DECLARE SUB box1 ()
DECLARE SUB capLeft ()
DECLARE SUB capRight ()
DECLARE SUB c ()
DECLARE SUB d ()
DECLARE SUB f ()
DECLARE SUB h ()
DECLARE SUB i ()
DECLARE SUB l ()
DECLARE SUB r ()
DECLARE SUB s ()
DECLARE SUB e ()
DECLARE SUB k ()
DECLARE SUB empty (px%)
DECLARE SUB n ()
DECLARE SUB letterY ()
DECLARE SUB p ()
DECLARE SUB t ()
DECLARE SUB u ()
DECLARE SUB colon ()
DECLARE SUB blankDigit ()
DECLARE SUB minus ()

DECLARE SUB digit1 ()
DECLARE SUB digit2 ()
DECLARE SUB digit3 ()
DECLARE SUB digit4 ()
DECLARE SUB digit5 ()
DECLARE SUB digit6 ()
DECLARE SUB digit7 ()
DECLARE SUB digit8 ()
DECLARE SUB digit9 ()
DECLARE SUB digit0 ()

DECLARE SUB crash ()
DECLARE SUB playSfx ()
DECLARE SUB explode5 ()
DECLARE SUB explode6 ()
DECLARE SUB explode7 ()
DECLARE SUB explode8 ()
DECLARE SUB explode1 ()
DECLARE SUB explode2 ()
DECLARE SUB explode3 ()
DECLARE SUB explode4 ()
DECLARE SUB enemy ()
DECLARE SUB bounce ()
DECLARE SUB ship ()
DECLARE SUB photon (xf%, yf%)
DECLARE SUB prnumber (num&, digits%)
DECLARE SUB drawDigit (value%)
DECLARE SUB a ()
DECLARE SUB b ()
DECLARE SUB g ()
DECLARE SUB parenOpen ()
DECLARE SUB angleOpen ()
DECLARE SUB parenClose ()
DECLARE SUB angleClose ()
DECLARE SUB m ()
DECLARE SUB o ()
DECLARE SUB period ()
DECLARE SUB q ()
DECLARE SUB v ()
DECLARE SUB w ()
DECLARE SUB z ()
DECLARE SUB moveStars ()
DECLARE SUB resetGame ()
DECLARE SUB titleScreen ()
DECLARE SUB gameOver ()
DECLARE SUB pauseGame ()
DECLARE SUB levelUp ()
DECLARE SUB damagePlayer ()
DECLARE SUB enemyFire ()
DECLARE SUB loadHiScore ()
DECLARE SUB saveHiScore ()
DECLARE SUB centerText (row%, colour%, text$)
DECLARE SUB waitFrame ()

DIM SHARED x%, y%, engineFrame%
DIM SHARED ex%, ey%, enemyShields%, driftTimer%, drift%, explodeFrame%
DIM SHARED sfx%, sfxOn%, bg%, fg%
DIM SHARED hits%, score&, shields%
DIM SHARED level%, enemySpeed%, hiScore&, quitGame%, hitFlash%, bannerTime%
'Enemy disruptor bolt (one at a time)
DIM SHARED boltOn%, boltX%, boltY%

'Starfield
DIM SHARED ys%(49), zs%(49), xs(49) AS SINGLE
'Plasma shots: state (0 = free, 1 = fired, 2 = flying) and position
DIM SHARED pb%(2), xp%(2), yp%(2)
'Photon torpedos: state and position
DIM SHARED fb%(5), xf%(5), yf%(5)

CONST maxShields = 10
CONST killsPerLevel = 5

ON ERROR GOTO errorhandler
SCREEN 13
'Sound starts off; press "s" to toggle
 sfxOn% = 0
CLS
RANDOMIZE TIMER
PALETTE 6, 60
PALETTE 5, 50
PALETTE 4, 40
PALETTE 3, 30
PALETTE 2, 20

'Precompute starfield
 FOR star% = 0 TO 49
 xs(star%) = RND * 320
 zs%(star%) = RND * 14 + 2
 ys%(star%) = RND * 180
 NEXT

loadHiScore

DO
titleScreen
IF quitGame% THEN EXIT DO
resetGame

DO

moveStars

display

in$ = INKEY$
SELECT CASE in$

CASE CHR$(0) + CHR$(72)
 LINE (x%, y%)-(x% + 20, y% + 9), 0, BF: y% = y% - 8
CASE CHR$(0) + CHR$(80)
 LINE (x%, y%)-(x% + 20, y% + 9), 0, BF: y% = y% + 8
CASE CHR$(0) + CHR$(75)
 LINE (x%, y%)-(x% + 20, y% + 9), 0, BF: x% = x% - 8
CASE CHR$(0) + CHR$(77)
 LINE (x%, y%)-(x% + 20, y% + 9), 0, BF: x% = x% + 8

CASE "n"
 fv% = 1
CASE "g"
 pv% = 1
CASE "h"
 IF lv% = 0 THEN lv% = 1

CASE "s"
 IF sfxOn% = 0 THEN sfxOn% = 1 ELSE sfxOn% = 0
CASE "p"
 pauseGame

END SELECT
bounce

crash
IF enemyShields% = 0 THEN explodeFrame% = explodeFrame% + 1
LINE (ex%, ey%)-STEP(21, 7), 0, BF 'erase enemy
IF explodeFrame% > 1 THEN LINE (ex%, ey% - 3)-(ex% + 25, ey% + 15), 0, BF
'Move enemy
ex% = ex% - enemySpeed%
'Enemy got past: respawn on the right, score penalty
IF ex% < -25 THEN ex% = 340: enemyShields% = 15: explodeFrame% = 0: sfx% = 0: ey% = INT(RND * 100) + 50: score& = score& - 100
'Keep enemy on screen
IF ey% > 170 THEN ey% = 170: driftTimer% = 0
IF ey% < 0 THEN ey% = 0: driftTimer% = 0

IF explodeFrame% = 1 THEN hits% = hits% + 1: score& = score& + 400 * level%
SELECT CASE INT(explodeFrame% / 2)
CASE 0: enemy
CASE 1: explode1: sfx% = 1
CASE 2: explode2
CASE 3: explode3
CASE 4: explode4
CASE 5: explode5
CASE 6: explode6
CASE 7: explode7
CASE 8: explode8
CASE 9: explode9
CASE 10: explode10
CASE 11: explode11
CASE 12: explode12
CASE 13: LINE (ex%, ey% - 3)-(ex% + 25, ey% + 15), 0, BF: ex% = -21: enemyShields% = 15: explodeFrame% = 0
END SELECT
ship
enemyFire
playSfx

' Laser
IF lv% = 1 THEN lx% = x% + 20: ly% = y% + 7: IF ly% >= ey% AND ly% <= ey% + 7 AND ex% > x% AND explodeFrame% = 0 THEN lx2% = ex% + 7: sfx% = 17: enemyShields% = enemyShields% - 4: score& = score& + 10 ELSE lx2% = 320: sfx% = 17: score& = score& - 5
IF lv% >= 1 THEN
lv% = lv% + 1
LINE (lx%, ly%)-(lx2%, ly%), 46
IF lv% = 3 THEN lv% = 0: LINE (lx%, ly%)-(lx2%, ly%), 0
END IF

' Engine - Plasma
FOR fa% = 0 TO 2
 IF pv% = 1 AND pb%(fa%) = 0 THEN pb%(fa%) = 1: pv% = 0: sfx% = 21
 IF pb%(fa%) = 1 THEN xp%(fa%) = x% + 14: yp%(fa%) = y% + 7: pb%(fa%) = 2
 IF pb%(fa%) = 2 THEN
  xp%(fa%) = xp%(fa%) + 9
  LINE (xp%(fa%), yp%(fa%))-(xp%(fa%) + 9, yp%(fa%)), 6
  LINE (xp%(fa%), yp%(fa%))-(xp%(fa%) - 8, yp%(fa%)), 0
  IF xp%(fa%) > 340 THEN pb%(fa%) = 0: score& = score& - 7
  IF xp%(fa%) > ex% AND xp%(fa%) < ex% + 17 AND yp%(fa%) >= ey% AND yp%(fa%) <= ey% + 7 AND explodeFrame% = 0 THEN pb%(fa%) = 0: LINE (xp%(fa%) + 9, yp%(fa%))-(xp%(fa%) - 8, yp%(fa%)), 0: enemyShields% = enemyShields% - 4: score& = score& + 14
  END IF
 NEXT

' Photon Torpedos
FOR fa% = 0 TO 5
 IF fv% = 1 AND fb%(fa%) = 0 THEN fb%(fa%) = 1: fv% = 0: sfx% = 10
 IF fb%(fa%) = 1 THEN xf%(fa%) = x% + 16: yf%(fa%) = y% + 7: fb%(fa%) = 2
  IF fb%(fa%) = 2 THEN
  xf%(fa%) = xf%(fa%) + 3
  photon xf%(fa%), yf%(fa%)
  IF xf%(fa%) > 320 THEN fb%(fa%) = 0: score& = score& - 8
  IF xf%(fa%) > ex% AND xf%(fa%) < ex% + 21 AND yf%(fa%) >= ey% AND yf%(fa%) <= ey% + 7 AND explodeFrame% = 0 THEN fb%(fa%) = 0: LINE (xf%(fa%), yf%(fa%) - 1)-(xf%(fa%) + 10, yf%(fa%) + 1), 0, BF: enemyShields% = enemyShields% - 5: score& = score& + 16
  END IF
 NEXT

'Red flash while the player is being hit
IF hitFlash% > 0 THEN
 hitFlash% = hitFlash% - 1
 IF hitFlash% > 0 THEN PALETTE 0, 20 ELSE PALETTE 0, 0
END IF

'Level up every few kills
IF hits% >= level% * killsPerLevel THEN levelUp
IF bannerTime% > 0 THEN
 bannerTime% = bannerTime% - 1
 IF bannerTime% = 0 THEN LINE (100, 80)-(220, 104), 0, BF ELSE COLOR 44: LOCATE 11, 17: PRINT "LEVEL"; level%
END IF

LOOP UNTIL in$ = CHR$(27) OR shields% <= 0
lv% = 0: pv% = 0: fv% = 0
PALETTE 0, 0
IF shields% <= 0 THEN gameOver

LOOP
SCREEN 0: WIDTH 80, 25
SYSTEM

'Handle errors by not handling errors
errorhandler:
RESUME NEXT

SUB a
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%
END SUB

SUB display
fg% = 43
DRAW "bm5,198"
capLeft

box1
empty 1
: s: c: o: r: e: colon
fg% = 43 + 48
prnumber score&, 5

box1
empty 1
fg% = 43
: h: i: t: s: colon
fg% = 43 + 48
IF hits% > 99 THEN prnumber 99, 2 ELSE prnumber CLNG(hits%), 2

box1
empty 1
fg% = 43
: s: h: i: e: l: d: s: colon
LINE STEP(3, -4)-STEP(shields% * 2, 4), 41, BF
IF shields% < 0 THEN shields% = 0
IF shields% = 10 THEN LINE STEP(1, -4)-STEP(0, 4), 41 ELSE LINE STEP(1, -4)-STEP(20 - shields% * 2, 4), 113, BF
DRAW "bm+2,0"

box1
empty 1
fg% = 43
: l: v: colon
fg% = 43 + 48
prnumber CLNG(level%), 2

box1
empty 1
fg% = 43
: e: n: e: m: letterY
IF enemyShields% < 0 THEN enemyShields% = 0
LINE STEP(3, -4)-STEP(enemyShields% * 2, 4), 41, BF
IF enemyShields% = 15 THEN LINE STEP(1, -4)-STEP(0, 4), 41 ELSE LINE STEP(1, -4)-STEP(30 - enemyShields% * 2, 4), 113, BF
DRAW "bm+2,0"
box1
capRight

END SUB

SUB b
PSET STEP(2, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-1, 1), fg%
PSET STEP(2, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
DRAW "bm+1, 0"
END SUB

SUB box (boxW%)
LINE STEP(3, -6)-STEP(boxW%, 8), 104, B
PAINT STEP(-1, -1), 32, 104
DRAW "bm+2,-1"
END SUB

SUB box1
LINE STEP(3, -6)-STEP(4, 8), 104, B
PAINT STEP(-1, -1), 32, 104
DRAW "bm+1,-1"
END SUB

SUB c
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(1, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
END SUB

SUB crash
IF x% >= ex% - 20 AND x% <= ex% + 15 AND y% >= ey% - 8 AND y% <= ey% + 7 AND enemyShields% > 0 THEN enemyShields% = 0: hits% = hits% - 1: score& = score& - 400 * level%: damagePlayer
END SUB

SUB d
PSET STEP(2, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-1, 1), fg%
PSET STEP(2, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
DRAW "bm+1, 0"
END SUB

SUB colon
PSET STEP(2, -3), fg%

PSET STEP(0, 2), fg%

DRAW "bm+0,1"
END SUB

SUB e
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
END SUB

SUB f
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%
DRAW "bm+2, 0"
END SUB

SUB enemy
'Jump line
driftTimer% = driftTimer% + 1
IF driftTimer% = 10 THEN drift% = CINT(RND * 2 - 1): driftTimer% = 0
IF driftTimer% = 20 THEN drift% = 0
ey% = ey% + drift%
PSET (ex% + 8, ey%), 178
PSET (ex% + 9, ey%), 130
PSET (ex% + 10, ey%), 24
PSET (ex% + 11, ey%), 25
PSET (ex% + 12, ey%), 24
PSET (ex% + 13, ey%), 24
PSET (ex% + 14, ey%), 24
PSET (ex% + 15, ey%), 24
PSET (ex% + 16, ey%), 23
PSET (ex% + 17, ey%), 21
PSET (ex% + 18, ey%), 19
PSET (ex% + 5, ey% + 1), 178
PSET (ex% + 6, ey% + 1), 106
PSET (ex% + 7, ey% + 1), 106
PSET (ex% + 8, ey% + 1), 106
PSET (ex% + 9, ey% + 1), 130
PSET (ex% + 10, ey% + 1), 154
PSET (ex% + 11, ey% + 1), 25
PSET (ex% + 12, ey% + 1), 25
PSET (ex% + 13, ey% + 1), 25
PSET (ex% + 14, ey% + 1), 25
PSET (ex% + 15, ey% + 1), 25
PSET (ex% + 16, ey% + 1), 25
PSET (ex% + 17, ey% + 1), 24
PSET (ex% + 18, ey% + 1), 23
PSET (ex% + 19, ey% + 1), 22
PSET (ex% + 20, ey% + 1), 19
PSET (ex% + 2, ey% + 2), 178
PSET (ex% + 3, ey% + 2), 106
PSET (ex% + 4, ey% + 2), 106
PSET (ex% + 5, ey% + 2), 106
PSET (ex% + 6, ey% + 2), 130
PSET (ex% + 7, ey% + 2), 154
PSET (ex% + 8, ey% + 2), 24
PSET (ex% + 9, ey% + 2), 24
PSET (ex% + 10, ey% + 2), 24
PSET (ex% + 11, ey% + 2), 24
PSET (ex% + 12, ey% + 2), 21
PSET (ex% + 13, ey% + 2), 22
PSET (ex% + 14, ey% + 2), 23
PSET (ex% + 15, ey% + 2), 25
PSET (ex% + 16, ey% + 2), 25
PSET (ex% + 17, ey% + 2), 25
PSET (ex% + 18, ey% + 2), 25
PSET (ex% + 19, ey% + 2), 24
PSET (ex% + 20, ey% + 2), 23
PSET (ex% + 21, ey% + 2), 20
PSET (ex%, ey% + 3), 21
PSET (ex% + 1, ey% + 3), 22
PSET (ex% + 2, ey% + 3), 23
PSET (ex% + 3, ey% + 3), 23
PSET (ex% + 4, ey% + 3), 24
PSET (ex% + 5, ey% + 3), 24
PSET (ex% + 6, ey% + 3), 24
PSET (ex% + 7, ey% + 3), 24
PSET (ex% + 8, ey% + 3), 24
PSET (ex% + 9, ey% + 3), 22
PSET (ex% + 10, ey% + 3), 20
PSET (ex% + 11, ey% + 3), 19
PSET (ex% + 15, ey% + 3), 22
PSET (ex% + 16, ey% + 3), 25
PSET (ex% + 17, ey% + 3), 25
PSET (ex% + 18, ey% + 3), 25
PSET (ex% + 19, ey% + 3), 23
PSET (ex% + 20, ey% + 3), 20
PSET (ex% + 3, ey% + 4), 20
PSET (ex% + 4, ey% + 4), 22
PSET (ex% + 5, ey% + 4), 22
PSET (ex% + 6, ey% + 4), 20
PSET (ex% + 7, ey% + 4), 19
PSET (ex% + 14, ey% + 4), 23
PSET (ex% + 15, ey% + 4), 26
PSET (ex% + 16, ey% + 4), 25
PSET (ex% + 17, ey% + 4), 24
PSET (ex% + 18, ey% + 4), 21
PSET (ex% + 19, ey% + 4), 19
PSET (ex% + 20, ey% + 4), 17
PSET (ex% + 9, ey% + 5), 18
PSET (ex% + 10, ey% + 5), 21
PSET (ex% + 11, ey% + 5), 23
PSET (ex% + 12, ey% + 5), 24
PSET (ex% + 13, ey% + 5), 26
PSET (ex% + 14, ey% + 5), 27
PSET (ex% + 15, ey% + 5), 25
PSET (ex% + 16, ey% + 5), 22
PSET (ex% + 17, ey% + 5), 20
PSET (ex% + 18, ey% + 5), 18
PSET (ex% + 8, ey% + 6), 42
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 10, ey% + 6), 42
PSET (ex% + 11, ey% + 6), 43
PSET (ex% + 12, ey% + 6), 44
PSET (ex% + 13, ey% + 6), 26
PSET (ex% + 14, ey% + 6), 24
PSET (ex% + 15, ey% + 6), 20
PSET (ex% + 16, ey% + 6), 18
PSET (ex% + 10, ey% + 7), 19
PSET (ex% + 11, ey% + 7), 21
PSET (ex% + 12, ey% + 7), 23
PSET (ex% + 13, ey% + 7), 21
END SUB

SUB g
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%
PSET STEP(2, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
END SUB

SUB h
PSET STEP(2, -4), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%
END SUB

SUB i
PSET STEP(2, -4), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-1, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(-1, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
END SUB

SUB k
PSET STEP(2, -4), fg%
PSET STEP(2, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(2, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%
END SUB

SUB parenOpen
PSET STEP(3, -4), fg%

PSET STEP(-1, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(1, 1), fg%
END SUB

SUB angleOpen
PSET STEP(4, -4), fg%

PSET STEP(-1, 1), fg%

PSET STEP(-1, 1), fg%

PSET STEP(1, 1), fg%

PSET STEP(1, 1), fg%
END SUB

SUB parenClose
PSET STEP(2, -4), fg%

PSET STEP(1, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(-1, 1), fg%
DRAW "bm+1,0"
END SUB

SUB angleClose
PSET STEP(2, -4), fg%

PSET STEP(1, 1), fg%

PSET STEP(1, 1), fg%

PSET STEP(-1, 1), fg%

PSET STEP(-1, 1), fg%
DRAW "bm+2,0"
END SUB

SUB capLeft
'Left HUD end cap: a filled half-disc, drawn line by line (no PAINT, so it
'can never leak, whatever CIRCLE does on the current BASIC)
cx% = POINT(0) + 6: cy% = POINT(1) - 3
FOR dy% = -4 TO 4
 hw% = CINT(SQR(25 - (dy% * 6 / 5) ^ 2))
 LINE (cx% - hw%, cy% + dy%)-(cx%, cy% + dy%), 32
 PSET (cx% - hw%, cy% + dy%), 104
NEXT
LINE (cx%, cy% - 4)-(cx%, cy% + 4), 104
DRAW "bm" + STR$(cx%) + "," + STR$(cy% + 2)
END SUB

SUB capRight
'Right HUD end cap, mirror image of capLeft
cx% = POINT(0) + 3: cy% = POINT(1) - 2
FOR dy% = -4 TO 4
 hw% = CINT(SQR(25 - (dy% * 6 / 5) ^ 2))
 LINE (cx%, cy% + dy%)-(cx% + hw%, cy% + dy%), 32
 PSET (cx% + hw%, cy% + dy%), 104
NEXT
LINE (cx%, cy% - 4)-(cx%, cy% + 4), 104
DRAW "bm" + STR$(cx% + 5) + "," + STR$(cy% + 2)
END SUB

SUB l
PSET STEP(2, -4), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
END SUB

SUB empty (px%)
DRAW "bm +" + STR$(px%) + ",0"
END SUB

SUB blankDigit
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
END SUB

SUB m
PSET STEP(3, -4), fg%
PSET STEP(2, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(2, 0), fg%
PSET STEP(2, 0), fg%

PSET STEP(-4, 1), fg%
PSET STEP(4, 0), fg%

PSET STEP(-4, 1), fg%
PSET STEP(4, 0), fg%
END SUB

SUB minus
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
END SUB

SUB n
PSET STEP(2, -4), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(2, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(2, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%
END SUB

SUB o
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(1, 0), fg%
DRAW "bm+1, 0"
END SUB

SUB p
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%
DRAW "bm+3, 0"
END SUB

SUB photon (xf%, yf%)
PSET (xf% + 3, yf% - 1), 0
PSET (xf% + 4, yf% - 1), 0
PSET (xf% + 5, yf% - 1), 0
PSET (xf% + 6, yf% - 1), 185 + INT(RND * 3)
PSET (xf% + 7, yf% - 1), 113 + INT(RND * 3)
PSET (xf% + 8, yf% - 1), 41 + INT(RND * 3)
PSET (xf% + 9, yf% - 1), 113 + INT(RND * 3)
PSET (xf% + 1, yf%), 0
PSET (xf% + 2, yf%), 0
PSET (xf% + 3, yf%), 0
PSET (xf% + 4, yf%), 185 + INT(RND * 3)
PSET (xf% + 5, yf%), 113 + INT(RND * 3)
PSET (xf% + 6, yf%), 113 + INT(RND * 3)
PSET (xf% + 7, yf%), 41 + INT(RND * 3)
PSET (xf% + 8, yf%), 41 + INT(RND * 3)
PSET (xf% + 9, yf%), 41 + INT(RND * 3)
PSET (xf% + 10, yf%), 113 + INT(RND * 3)
PSET (xf% + 3, yf% + 1), 0
PSET (xf% + 4, yf% + 1), 0
PSET (xf% + 5, yf% + 1), 0
PSET (xf% + 6, yf% + 1), 185 + INT(RND * 3)
PSET (xf% + 7, yf% + 1), 113 + INT(RND * 3)
PSET (xf% + 8, yf% + 1), 41 + INT(RND * 3)
PSET (xf% + 9, yf% + 1), 113 + INT(RND * 3)
END SUB

SUB period
PSET STEP(2, 0), fg%
END SUB

SUB q
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(2, 0), fg%

PSET STEP(-1, 1), fg%
PSET STEP(2, 0), fg%
END SUB

SUB r
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(2, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(3, 0), fg%
END SUB

SUB s
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-3, 1), fg%

PSET STEP(1, 1), fg%
PSET STEP(1, 0), fg%

PSET STEP(1, 1), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
DRAW "bm+1, 0"
END SUB

SUB ship
PSET (x% + 3, y%), 20
PSET (x% + 4, y%), 22
PSET (x% + 5, y%), 23
PSET (x% + 6, y%), 23
PSET (x% + 7, y%), 21
PSET (x% + 8, y%), 177
PSET (x% + 2, y% + 1), 21
PSET (x% + 3, y% + 1), 23
PSET (x% + 4, y% + 1), 23
PSET (x% + 5, y% + 1), 21
PSET (x% + 6, y% + 1), 21
PSET (x% + 7, y% + 1), 201
PSET (x% + 8, y% + 1), 105
PSET (x% + 9, y% + 1), 105
PSET (x% + 10, y% + 1), 177
PSET (x% + 11, y% + 1), 177
PSET (x% + 1, y% + 2), 21
PSET (x% + 2, y% + 2), 23
PSET (x% + 3, y% + 2), 23
PSET (x% + 4, y% + 2), 22
PSET (x% + 5, y% + 2), 21
PSET (x% + 6, y% + 2), 200
PSET (x% + 7, y% + 2), 105
PSET (x% + 8, y% + 2), 104
PSET (x% + 9, y% + 2), 104
PSET (x% + 10, y% + 2), 104
PSET (x% + 11, y% + 2), 104
PSET (x% + 12, y% + 2), 105
PSET (x% + 13, y% + 2), 177
PSET (x% + 14, y% + 2), 177
PSET (x%, y% + 3), 20
PSET (x% + 1, y% + 3), 23
PSET (x% + 2, y% + 3), 23
PSET (x% + 3, y% + 3), 22
PSET (x% + 4, y% + 3), 21
PSET (x% + 5, y% + 3), 21
PSET (x% + 6, y% + 3), 21
PSET (x% + 7, y% + 3), 200
PSET (x% + 8, y% + 3), 105
PSET (x% + 9, y% + 3), 105
PSET (x% + 10, y% + 3), 200
PSET (x% + 11, y% + 3), 223
PSET (x% + 12, y% + 3), 21
PSET (x% + 13, y% + 3), 21
PSET (x% + 14, y% + 3), 20
PSET (x% + 15, y% + 3), 19
PSET (x% + 16, y% + 3), 18
PSET (x%, y% + 4), 21
PSET (x% + 1, y% + 4), 22
PSET (x% + 2, y% + 4), 21
PSET (x% + 3, y% + 4), 20
PSET (x% + 4, y% + 4), 20
PSET (x% + 5, y% + 4), 20
PSET (x% + 6, y% + 4), 21
PSET (x% + 7, y% + 4), 21
PSET (x% + 8, y% + 4), 21
PSET (x% + 9, y% + 4), 21
PSET (x% + 10, y% + 4), 21
PSET (x% + 11, y% + 4), 21
PSET (x% + 12, y% + 4), 20
PSET (x% + 13, y% + 4), 19
PSET (x% + 14, y% + 4), 19
PSET (x% + 15, y% + 4), 18
PSET (x% + 16, y% + 4), 17
PSET (x% + 1, y% + 5), 18
PSET (x% + 2, y% + 5), 19
PSET (x% + 3, y% + 5), 19
PSET (x% + 4, y% + 5), 19
PSET (x% + 5, y% + 5), 19
PSET (x% + 6, y% + 5), 19
PSET (x% + 7, y% + 5), 20
PSET (x% + 8, y% + 5), 21
PSET (x% + 9, y% + 5), 21
PSET (x% + 10, y% + 5), 20
PSET (x% + 11, y% + 5), 19
PSET (x% + 12, y% + 5), 18
PSET (x% + 13, y% + 5), 17
PSET (x% + 2, y% + 6), 17
PSET (x% + 3, y% + 6), 18
PSET (x% + 4, y% + 6), 18
PSET (x% + 5, y% + 6), 18
PSET (x% + 6, y% + 6), 18
PSET (x% + 7, y% + 6), 18
PSET (x% + 8, y% + 6), 21
PSET (x% + 9, y% + 6), 22
PSET (x% + 10, y% + 6), 23
PSET (x% + 11, y% + 6), 23
PSET (x% + 12, y% + 6), 23
PSET (x% + 13, y% + 6), 23
PSET (x% + 14, y% + 6), 22
PSET (x% + 15, y% + 6), 23
PSET (x% + 16, y% + 6), 117
PSET (x% + 17, y% + 6), 189
PSET (x% + 6, y% + 7), 23
PSET (x% + 8, y% + 7), 24
PSET (x% + 10, y% + 7), 24
PSET (x% + 12, y% + 7), 25
PSET (x% + 13, y% + 7), 24
PSET (x% + 14, y% + 7), 24
PSET (x% + 15, y% + 7), 144
PSET (x% + 16, y% + 7), 44 + INT(RND * -4)
PSET (x% + 17, y% + 7), 43 + INT(RND * -4)
PSET (x% + 18, y% + 7), 117
PSET (x% + 19, y% + 7), 189
PSET (x% + 7, y% + 8), 19
PSET (x% + 8, y% + 8), 20
PSET (x% + 9, y% + 8), 20
PSET (x% + 10, y% + 8), 21
PSET (x% + 11, y% + 8), 21
PSET (x% + 12, y% + 8), 21
PSET (x% + 13, y% + 8), 21
PSET (x% + 14, y% + 8), 21
PSET (x% + 15, y% + 8), 22
PSET (x% + 16, y% + 8), 117
PSET (x% + 17, y% + 8), 189

engineFrame% = engineFrame% + 1
SELECT CASE engineFrame%
CASE 1
PSET (x% + 4, y% + 7), 6
PSET (x% + 5, y% + 7), 5
PSET (x% + 7, y% + 7), 4
PSET (x% + 9, y% + 7), 3
PSET (x% + 11, y% + 7), 2
CASE 2
PSET (x% + 4, y% + 7), 5
PSET (x% + 5, y% + 7), 4
PSET (x% + 7, y% + 7), 3
PSET (x% + 9, y% + 7), 2
PSET (x% + 11, y% + 7), 6
CASE 3
PSET (x% + 4, y% + 7), 4
PSET (x% + 5, y% + 7), 3
PSET (x% + 7, y% + 7), 2
PSET (x% + 9, y% + 7), 6
PSET (x% + 11, y% + 7), 5
CASE 4
PSET (x% + 4, y% + 7), 3
PSET (x% + 5, y% + 7), 2
PSET (x% + 7, y% + 7), 6
PSET (x% + 9, y% + 7), 5
PSET (x% + 11, y% + 7), 4
CASE 5
PSET (x% + 4, y% + 7), 2
PSET (x% + 5, y% + 7), 6
PSET (x% + 7, y% + 7), 5
PSET (x% + 9, y% + 7), 4
PSET (x% + 11, y% + 7), 3
engineFrame% = 0
END SELECT
END SUB

SUB bounce
IF x% > 300 THEN x% = 300
IF x% < 0 THEN x% = 0
IF y% > 180 THEN y% = 180
IF y% < 0 THEN y% = 0
END SUB

SUB playSfx
IF sfxOn% = 0 THEN sfx% = 0 ELSE PLAY "l64"
SELECT CASE sfx%

CASE 0
 PLAY "p64"

CASE 1      'Explosion
 PLAY "n15"
 sfx% = 2
CASE 2
 PLAY "n25"
 sfx% = 3
CASE 3
 PLAY "n10"
 sfx% = 4
CASE 4
 PLAY "n20"
 sfx% = 5
CASE 5
 PLAY "n16"
 sfx% = 6
CASE 6
 PLAY "n12"
 sfx% = 7
CASE 7
 PLAY "n29"
 sfx% = 8
CASE 8
 PLAY "n17"
 sfx% = 9
CASE 9
 PLAY "n20"
 sfx% = 0

CASE 10     'Torpedos
 PLAY "n20"
 sfx% = 11
CASE 11
 PLAY "n22"
 sfx% = 12
CASE 12
 PLAY "n24"
 sfx% = 13
CASE 13
 PLAY "n26"
 sfx% = 14
CASE 14
 PLAY "n28"
 sfx% = 15
CASE 15
 PLAY "n30"
 sfx% = 0

CASE 17     'Phaser
 PLAY "n32"
 sfx% = 18
CASE 18
 PLAY "n31"
 sfx% = 19
CASE 19
 PLAY "n32"
 sfx% = 0

CASE 21     'Plasma
 PLAY "n28"
 sfx% = 22
CASE 22
 PLAY "n27"
 sfx% = 23
CASE 23
 PLAY "n26"
 sfx% = 24
CASE 24
 PLAY "n24"
 sfx% = 25
CASE 25
 PLAY "n22"
 sfx% = 26
CASE 26
 PLAY "n20"
 sfx% = 0

END SELECT
END SUB

SUB t
PSET STEP(2, -4), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-2, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%

PSET STEP(0, 1), fg%
DRAW "bm+2, 0"
END SUB

SUB u
PSET STEP(2, -4), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(1, 0), fg%
DRAW "bm+1, 0"
END SUB

SUB v
PSET STEP(2, -4), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(2, 0), fg%

PSET STEP(-1, 1), fg%
DRAW "bm+2, 0"
END SUB

SUB w
PSET STEP(2, -4), fg%
PSET STEP(4, 0), fg%

PSET STEP(-4, 1), fg%
PSET STEP(2, 0), fg%
PSET STEP(2, 0), fg%

PSET STEP(-4, 1), fg%
PSET STEP(2, 0), fg%
PSET STEP(2, 0), fg%

PSET STEP(-4, 1), fg%
PSET STEP(2, 0), fg%
PSET STEP(2, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(2, 0), fg%
DRAW "bm+1, 0"
END SUB

SUB letterY
PSET STEP(2, -4), fg%
PSET STEP(3, 0), fg%

PSET STEP(-3, 1), fg%
PSET STEP(3, 0), fg%

PSET STEP(-2, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(0, 1), fg%

PSET STEP(-3, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
DRAW "bm+1, 0"
END SUB

SUB explode1
PSET (ex% + 8, ey% + 0), 178
PSET (ex% + 9, ey% + 0), 130
PSET (ex% + 10, ey% + 0), 23
PSET (ex% + 11, ey% + 0), 24
PSET (ex% + 12, ey% + 0), 24
PSET (ex% + 13, ey% + 0), 24
PSET (ex% + 14, ey% + 0), 24
PSET (ex% + 15, ey% + 0), 25
PSET (ex% + 16, ey% + 0), 25
PSET (ex% + 17, ey% + 0), 24
PSET (ex% + 18, ey% + 0), 21
PSET (ex% + 19, ey% + 0), 19
PSET (ex% + 5, ey% + 1), 178
PSET (ex% + 6, ey% + 1), 106
PSET (ex% + 7, ey% + 1), 106
PSET (ex% + 8, ey% + 1), 106
PSET (ex% + 9, ey% + 1), 130
PSET (ex% + 10, ey% + 1), 154
PSET (ex% + 11, ey% + 1), 26
PSET (ex% + 12, ey% + 1), 26
PSET (ex% + 13, ey% + 1), 42
PSET (ex% + 14, ey% + 1), 43
PSET (ex% + 15, ey% + 1), 44
PSET (ex% + 16, ey% + 1), 43
PSET (ex% + 17, ey% + 1), 44
PSET (ex% + 18, ey% + 1), 42
PSET (ex% + 19, ey% + 1), 19
PSET (ex% + 20, ey% + 1), 19
PSET (ex% + 2, ey% + 2), 178
PSET (ex% + 3, ey% + 2), 106
PSET (ex% + 4, ey% + 2), 106
PSET (ex% + 5, ey% + 2), 106
PSET (ex% + 6, ey% + 2), 130
PSET (ex% + 7, ey% + 2), 154
PSET (ex% + 8, ey% + 2), 25
PSET (ex% + 9, ey% + 2), 25
PSET (ex% + 10, ey% + 2), 25
PSET (ex% + 11, ey% + 2), 23
PSET (ex% + 12, ey% + 2), 21
PSET (ex% + 13, ey% + 2), 21
PSET (ex% + 14, ey% + 2), 22
PSET (ex% + 15, ey% + 2), 43
PSET (ex% + 16, ey% + 2), 44
PSET (ex% + 17, ey% + 2), 44
PSET (ex% + 18, ey% + 2), 43
PSET (ex% + 19, ey% + 2), 42
PSET (ex% + 20, ey% + 2), 23
PSET (ex% + 21, ey% + 2), 21
PSET (ex% + 0, ey% + 3), 21
PSET (ex% + 1, ey% + 3), 22
PSET (ex% + 2, ey% + 3), 23
PSET (ex% + 3, ey% + 3), 23
PSET (ex% + 4, ey% + 3), 24
PSET (ex% + 5, ey% + 3), 24
PSET (ex% + 6, ey% + 3), 24
PSET (ex% + 7, ey% + 3), 24
PSET (ex% + 8, ey% + 3), 24
PSET (ex% + 9, ey% + 3), 21
PSET (ex% + 10, ey% + 3), 21
PSET (ex% + 11, ey% + 3), 20
PSET (ex% + 12, ey% + 3), 20
PSET (ex% + 14, ey% + 3), 24
PSET (ex% + 15, ey% + 3), 25
PSET (ex% + 16, ey% + 3), 25
PSET (ex% + 17, ey% + 3), 43
PSET (ex% + 18, ey% + 3), 24
PSET (ex% + 19, ey% + 3), 20
PSET (ex% + 20, ey% + 3), 19
PSET (ex% + 21, ey% + 3), 19
PSET (ex% + 3, ey% + 4), 20
PSET (ex% + 4, ey% + 4), 22
PSET (ex% + 5, ey% + 4), 22
PSET (ex% + 6, ey% + 4), 20
PSET (ex% + 7, ey% + 4), 19
PSET (ex% + 13, ey% + 4), 24
PSET (ex% + 14, ey% + 4), 25
PSET (ex% + 15, ey% + 4), 25
PSET (ex% + 16, ey% + 4), 25
PSET (ex% + 17, ey% + 4), 21
PSET (ex% + 18, ey% + 4), 20
PSET (ex% + 19, ey% + 4), 20
PSET (ex% + 20, ey% + 4), 19
PSET (ex% + 9, ey% + 5), 22
PSET (ex% + 10, ey% + 5), 24
PSET (ex% + 11, ey% + 5), 25
PSET (ex% + 12, ey% + 5), 25
PSET (ex% + 13, ey% + 5), 25
PSET (ex% + 14, ey% + 5), 25
PSET (ex% + 15, ey% + 5), 24
PSET (ex% + 16, ey% + 5), 20
PSET (ex% + 17, ey% + 5), 20
PSET (ex% + 18, ey% + 5), 19
PSET (ex% + 8, ey% + 6), 42
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 10, ey% + 6), 42
PSET (ex% + 11, ey% + 6), 43
PSET (ex% + 12, ey% + 6), 44
PSET (ex% + 13, ey% + 6), 25
PSET (ex% + 14, ey% + 6), 20
PSET (ex% + 15, ey% + 6), 19
PSET (ex% + 16, ey% + 6), 19
PSET (ex% + 9, ey% + 7), 20
PSET (ex% + 10, ey% + 7), 21
PSET (ex% + 11, ey% + 7), 22
PSET (ex% + 12, ey% + 7), 22
PSET (ex% + 13, ey% + 7), 20
PSET (ex% + 14, ey% + 7), 19
END SUB

SUB explode10
PSET (ex% + 15, ey% + -1), 40
PSET (ex% + 16, ey% + -1), 41
PSET (ex% + 13, ey% + 0), 41
PSET (ex% + 14, ey% + 0), 40
PSET (ex% + 15, ey% + 0), 42
PSET (ex% + 16, ey% + 0), 40
PSET (ex% + 17, ey% + 0), 40
PSET (ex% + 8, ey% + 1), 40
PSET (ex% + 14, ey% + 1), 40
PSET (ex% + 16, ey% + 3), 40
PSET (ex% + 19, ey% + 3), 41
PSET (ex% + 21, ey% + 3), 40
PSET (ex% + 8, ey% + 4), 40
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 40
PSET (ex% + 20, ey% + 4), 41
PSET (ex% + 11, ey% + 5), 41
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 15, ey% + 6), 42
PSET (ex% + 19, ey% + 6), 42
PSET (ex% + 12, ey% + 7), 41
PSET (ex% + 14, ey% + 7), 41
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 41
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 11, ey% + 8), 41
PSET (ex% + 13, ey% + 8), 42
PSET (ex% + 14, ey% + 8), 41
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 11, ey% + 9), 40
PSET (ex% + 12, ey% + 9), 41
PSET (ex% + 13, ey% + 9), 41
PSET (ex% + 14, ey% + 9), 40
PSET (ex% + 12, ey% + 10), 40
END SUB

SUB explode11
PSET (ex% + 13, ey% + 0), 41
PSET (ex% + 16, ey% + 0), 40
PSET (ex% + 14, ey% + 1), 40
PSET (ex% + 21, ey% + 3), 43
PSET (ex% + 14, ey% + 4), 40
PSET (ex% + 15, ey% + 6), 42
PSET (ex% + 12, ey% + 7), 41
PSET (ex% + 13, ey% + 8), 41
PSET (ex% + 14, ey% + 8), 43
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 11, ey% + 9), 42
PSET (ex% + 13, ey% + 9), 43
PSET (ex% + 12, ey% + 10), 40
END SUB

SUB explode12
PSET (ex% + 14, ey% + 8), 40
PSET (ex% + 11, ey% + 9), 41
PSET (ex% + 13, ey% + 9), 42
PSET (ex% + 14, ey% + 10), 40
END SUB

SUB explode2
PSET (ex% + 16, ey% + -1), 41
PSET (ex% + 8, ey% + 0), 178
PSET (ex% + 9, ey% + 0), 130
PSET (ex% + 10, ey% + 0), 23
PSET (ex% + 11, ey% + 0), 24
PSET (ex% + 12, ey% + 0), 42
PSET (ex% + 13, ey% + 0), 24
PSET (ex% + 14, ey% + 0), 24
PSET (ex% + 15, ey% + 0), 42
PSET (ex% + 16, ey% + 0), 42
PSET (ex% + 17, ey% + 0), 41
PSET (ex% + 18, ey% + 0), 21
PSET (ex% + 19, ey% + 0), 19
PSET (ex% + 5, ey% + 1), 178
PSET (ex% + 6, ey% + 1), 106
PSET (ex% + 7, ey% + 1), 106
PSET (ex% + 8, ey% + 1), 106
PSET (ex% + 9, ey% + 1), 130
PSET (ex% + 10, ey% + 1), 154
PSET (ex% + 11, ey% + 1), 42
PSET (ex% + 12, ey% + 1), 43
PSET (ex% + 13, ey% + 1), 43
PSET (ex% + 14, ey% + 1), 42
PSET (ex% + 15, ey% + 1), 43
PSET (ex% + 16, ey% + 1), 43
PSET (ex% + 17, ey% + 1), 44
PSET (ex% + 18, ey% + 1), 42
PSET (ex% + 19, ey% + 1), 19
PSET (ex% + 20, ey% + 1), 19
PSET (ex% + 2, ey% + 2), 178
PSET (ex% + 3, ey% + 2), 106
PSET (ex% + 4, ey% + 2), 106
PSET (ex% + 5, ey% + 2), 106
PSET (ex% + 6, ey% + 2), 130
PSET (ex% + 7, ey% + 2), 154
PSET (ex% + 8, ey% + 2), 25
PSET (ex% + 9, ey% + 2), 25
PSET (ex% + 10, ey% + 2), 25
PSET (ex% + 11, ey% + 2), 23
PSET (ex% + 12, ey% + 2), 42
PSET (ex% + 13, ey% + 2), 21
PSET (ex% + 14, ey% + 2), 44
PSET (ex% + 15, ey% + 2), 43
PSET (ex% + 16, ey% + 2), 44
PSET (ex% + 17, ey% + 2), 44
PSET (ex% + 18, ey% + 2), 43
PSET (ex% + 19, ey% + 2), 42
PSET (ex% + 20, ey% + 2), 23
PSET (ex% + 21, ey% + 2), 21
PSET (ex% + 0, ey% + 3), 21
PSET (ex% + 1, ey% + 3), 22
PSET (ex% + 2, ey% + 3), 23
PSET (ex% + 3, ey% + 3), 23
PSET (ex% + 4, ey% + 3), 24
PSET (ex% + 5, ey% + 3), 24
PSET (ex% + 6, ey% + 3), 24
PSET (ex% + 7, ey% + 3), 24
PSET (ex% + 8, ey% + 3), 24
PSET (ex% + 9, ey% + 3), 21
PSET (ex% + 10, ey% + 3), 21
PSET (ex% + 11, ey% + 3), 20
PSET (ex% + 12, ey% + 3), 20
PSET (ex% + 14, ey% + 3), 24
PSET (ex% + 15, ey% + 3), 25
PSET (ex% + 16, ey% + 3), 44
PSET (ex% + 17, ey% + 3), 43
PSET (ex% + 18, ey% + 3), 42
PSET (ex% + 19, ey% + 3), 20
PSET (ex% + 20, ey% + 3), 19
PSET (ex% + 21, ey% + 3), 19
PSET (ex% + 3, ey% + 4), 20
PSET (ex% + 4, ey% + 4), 22
PSET (ex% + 5, ey% + 4), 22
PSET (ex% + 6, ey% + 4), 20
PSET (ex% + 7, ey% + 4), 19
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 43
PSET (ex% + 15, ey% + 4), 44
PSET (ex% + 16, ey% + 4), 43
PSET (ex% + 17, ey% + 4), 42
PSET (ex% + 18, ey% + 4), 20
PSET (ex% + 19, ey% + 4), 20
PSET (ex% + 20, ey% + 4), 19
PSET (ex% + 9, ey% + 5), 19
PSET (ex% + 10, ey% + 5), 21
PSET (ex% + 11, ey% + 5), 22
PSET (ex% + 12, ey% + 5), 24
PSET (ex% + 13, ey% + 5), 25
PSET (ex% + 14, ey% + 5), 25
PSET (ex% + 15, ey% + 5), 43
PSET (ex% + 16, ey% + 5), 20
PSET (ex% + 17, ey% + 5), 20
PSET (ex% + 18, ey% + 5), 19
PSET (ex% + 8, ey% + 6), 19
PSET (ex% + 9, ey% + 6), 19
PSET (ex% + 10, ey% + 6), 42
PSET (ex% + 11, ey% + 6), 44
PSET (ex% + 12, ey% + 6), 43
PSET (ex% + 13, ey% + 6), 24
PSET (ex% + 14, ey% + 6), 20
PSET (ex% + 15, ey% + 6), 19
PSET (ex% + 16, ey% + 6), 19
PSET (ex% + 8, ey% + 7), 41
PSET (ex% + 9, ey% + 7), 42
PSET (ex% + 10, ey% + 7), 44
PSET (ex% + 11, ey% + 7), 26
PSET (ex% + 12, ey% + 7), 23
PSET (ex% + 13, ey% + 7), 21
PSET (ex% + 14, ey% + 7), 19
PSET (ex% + 8, ey% + 8), 19
PSET (ex% + 9, ey% + 8), 22
PSET (ex% + 10, ey% + 8), 24
PSET (ex% + 11, ey% + 8), 22
END SUB

SUB explode3
PSET (ex% + 18, ey% + -3), 41
PSET (ex% + 11, ey% + -2), 41
PSET (ex% + 13, ey% + -2), 41
PSET (ex% + 16, ey% + -2), 42
PSET (ex% + 17, ey% + -2), 44
PSET (ex% + 18, ey% + -2), 43
PSET (ex% + 19, ey% + -2), 42
PSET (ex% + 10, ey% + -1), 41
PSET (ex% + 11, ey% + -1), 42
PSET (ex% + 12, ey% + -1), 43
PSET (ex% + 15, ey% + -1), 42
PSET (ex% + 16, ey% + -1), 44
PSET (ex% + 17, ey% + -1), 43
PSET (ex% + 18, ey% + -1), 44
PSET (ex% + 21, ey% + -1), 41
PSET (ex% + 8, ey% + 0), 178
PSET (ex% + 9, ey% + 0), 41
PSET (ex% + 10, ey% + 0), 42
PSET (ex% + 11, ey% + 0), 43
PSET (ex% + 12, ey% + 0), 43
PSET (ex% + 13, ey% + 0), 42
PSET (ex% + 14, ey% + 0), 24
PSET (ex% + 15, ey% + 0), 42
PSET (ex% + 16, ey% + 0), 44
PSET (ex% + 17, ey% + 0), 43
PSET (ex% + 18, ey% + 0), 43
PSET (ex% + 19, ey% + 0), 42
PSET (ex% + 20, ey% + 0), 42
PSET (ex% + 21, ey% + 0), 44
PSET (ex% + 22, ey% + 0), 43
PSET (ex% + 23, ey% + 0), 42
PSET (ex% + 5, ey% + 1), 42
PSET (ex% + 6, ey% + 1), 43
PSET (ex% + 7, ey% + 1), 106
PSET (ex% + 8, ey% + 1), 106
PSET (ex% + 9, ey% + 1), 130
PSET (ex% + 10, ey% + 1), 43
PSET (ex% + 11, ey% + 1), 42
PSET (ex% + 12, ey% + 1), 44
PSET (ex% + 13, ey% + 1), 43
PSET (ex% + 14, ey% + 1), 44
PSET (ex% + 15, ey% + 1), 43
PSET (ex% + 16, ey% + 1), 43
PSET (ex% + 17, ey% + 1), 44
PSET (ex% + 18, ey% + 1), 42
PSET (ex% + 19, ey% + 1), 44
PSET (ex% + 20, ey% + 1), 44
PSET (ex% + 21, ey% + 1), 43
PSET (ex% + 22, ey% + 1), 42
PSET (ex% + 2, ey% + 2), 178
PSET (ex% + 3, ey% + 2), 106
PSET (ex% + 4, ey% + 2), 42
PSET (ex% + 5, ey% + 2), 43
PSET (ex% + 6, ey% + 2), 44
PSET (ex% + 7, ey% + 2), 43
PSET (ex% + 8, ey% + 2), 25
PSET (ex% + 9, ey% + 2), 25
PSET (ex% + 10, ey% + 2), 43
PSET (ex% + 11, ey% + 2), 44
PSET (ex% + 12, ey% + 2), 43
PSET (ex% + 13, ey% + 2), 21
PSET (ex% + 14, ey% + 2), 44
PSET (ex% + 15, ey% + 2), 43
PSET (ex% + 16, ey% + 2), 44
PSET (ex% + 17, ey% + 2), 44
PSET (ex% + 18, ey% + 2), 43
PSET (ex% + 19, ey% + 2), 43
PSET (ex% + 20, ey% + 2), 43
PSET (ex% + 21, ey% + 2), 44
PSET (ex% + 0, ey% + 3), 21
PSET (ex% + 1, ey% + 3), 22
PSET (ex% + 2, ey% + 3), 23
PSET (ex% + 3, ey% + 3), 23
PSET (ex% + 4, ey% + 3), 24
PSET (ex% + 5, ey% + 3), 43
PSET (ex% + 6, ey% + 3), 43
PSET (ex% + 7, ey% + 3), 24
PSET (ex% + 8, ey% + 3), 24
PSET (ex% + 9, ey% + 3), 41
PSET (ex% + 10, ey% + 3), 42
PSET (ex% + 11, ey% + 3), 42
PSET (ex% + 12, ey% + 3), 44
PSET (ex% + 14, ey% + 3), 24
PSET (ex% + 15, ey% + 3), 25
PSET (ex% + 16, ey% + 3), 44
PSET (ex% + 17, ey% + 3), 43
PSET (ex% + 18, ey% + 3), 44
PSET (ex% + 19, ey% + 3), 42
PSET (ex% + 20, ey% + 3), 44
PSET (ex% + 21, ey% + 3), 43
PSET (ex% + 22, ey% + 3), 41
PSET (ex% + 3, ey% + 4), 20
PSET (ex% + 4, ey% + 4), 22
PSET (ex% + 5, ey% + 4), 22
PSET (ex% + 6, ey% + 4), 20
PSET (ex% + 7, ey% + 4), 19
PSET (ex% + 10, ey% + 4), 41
PSET (ex% + 12, ey% + 4), 43
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 43
PSET (ex% + 15, ey% + 4), 44
PSET (ex% + 16, ey% + 4), 43
PSET (ex% + 17, ey% + 4), 42
PSET (ex% + 18, ey% + 4), 43
PSET (ex% + 19, ey% + 4), 44
PSET (ex% + 20, ey% + 4), 43
PSET (ex% + 12, ey% + 5), 43
PSET (ex% + 13, ey% + 5), 44
PSET (ex% + 14, ey% + 5), 44
PSET (ex% + 15, ey% + 5), 43
PSET (ex% + 16, ey% + 5), 44
PSET (ex% + 17, ey% + 5), 42
PSET (ex% + 18, ey% + 5), 42
PSET (ex% + 19, ey% + 5), 41
PSET (ex% + 21, ey% + 5), 42
PSET (ex% + 11, ey% + 6), 42
PSET (ex% + 12, ey% + 6), 41
PSET (ex% + 13, ey% + 6), 43
PSET (ex% + 14, ey% + 6), 44
PSET (ex% + 15, ey% + 6), 44
PSET (ex% + 16, ey% + 6), 42
PSET (ex% + 18, ey% + 6), 41
PSET (ex% + 10, ey% + 7), 19
PSET (ex% + 11, ey% + 7), 23
PSET (ex% + 12, ey% + 7), 43
PSET (ex% + 13, ey% + 7), 42
PSET (ex% + 14, ey% + 7), 24
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 43
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 9, ey% + 8), 19
PSET (ex% + 10, ey% + 8), 24
PSET (ex% + 11, ey% + 8), 44
PSET (ex% + 12, ey% + 8), 42
PSET (ex% + 13, ey% + 8), 25
PSET (ex% + 14, ey% + 8), 23
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 10, ey% + 9), 43
PSET (ex% + 11, ey% + 9), 42
PSET (ex% + 12, ey% + 9), 22
PSET (ex% + 13, ey% + 9), 21
END SUB

SUB explode4
PSET (ex% + 18, ey% + -3), 42
PSET (ex% + 20, ey% + -3), 40
PSET (ex% + 11, ey% + -2), 41
PSET (ex% + 13, ey% + -2), 41
PSET (ex% + 16, ey% + -2), 42
PSET (ex% + 17, ey% + -2), 44
PSET (ex% + 18, ey% + -2), 43
PSET (ex% + 19, ey% + -2), 44
PSET (ex% + 20, ey% + -2), 42
PSET (ex% + 10, ey% + -1), 41
PSET (ex% + 11, ey% + -1), 42
PSET (ex% + 12, ey% + -1), 43
PSET (ex% + 14, ey% + -1), 44
PSET (ex% + 15, ey% + -1), 44
PSET (ex% + 16, ey% + -1), 44
PSET (ex% + 17, ey% + -1), 43
PSET (ex% + 18, ey% + -1), 44
PSET (ex% + 19, ey% + -1), 44
PSET (ex% + 21, ey% + -1), 43
PSET (ex% + 22, ey% + -1), 43
PSET (ex% + 6, ey% + 0), 40
PSET (ex% + 7, ey% + 0), 42
PSET (ex% + 8, ey% + 0), 178
PSET (ex% + 9, ey% + 0), 41
PSET (ex% + 10, ey% + 0), 42
PSET (ex% + 11, ey% + 0), 43
PSET (ex% + 12, ey% + 0), 43
PSET (ex% + 13, ey% + 0), 42
PSET (ex% + 14, ey% + 0), 24
PSET (ex% + 15, ey% + 0), 42
PSET (ex% + 16, ey% + 0), 44
PSET (ex% + 17, ey% + 0), 43
PSET (ex% + 18, ey% + 0), 43
PSET (ex% + 19, ey% + 0), 42
PSET (ex% + 20, ey% + 0), 42
PSET (ex% + 21, ey% + 0), 44
PSET (ex% + 22, ey% + 0), 43
PSET (ex% + 23, ey% + 0), 42
PSET (ex% + 4, ey% + 1), 41
PSET (ex% + 5, ey% + 1), 43
PSET (ex% + 6, ey% + 1), 43
PSET (ex% + 7, ey% + 1), 44
PSET (ex% + 8, ey% + 1), 43
PSET (ex% + 9, ey% + 1), 130
PSET (ex% + 10, ey% + 1), 43
PSET (ex% + 11, ey% + 1), 42
PSET (ex% + 12, ey% + 1), 44
PSET (ex% + 13, ey% + 1), 43
PSET (ex% + 14, ey% + 1), 44
PSET (ex% + 15, ey% + 1), 42
PSET (ex% + 16, ey% + 1), 43
PSET (ex% + 17, ey% + 1), 42
PSET (ex% + 18, ey% + 1), 43
PSET (ex% + 19, ey% + 1), 44
PSET (ex% + 20, ey% + 1), 44
PSET (ex% + 21, ey% + 1), 43
PSET (ex% + 22, ey% + 1), 43
PSET (ex% + 23, ey% + 1), 44
PSET (ex% + 2, ey% + 2), 178
PSET (ex% + 3, ey% + 2), 43
PSET (ex% + 4, ey% + 2), 42
PSET (ex% + 5, ey% + 2), 43
PSET (ex% + 6, ey% + 2), 44
PSET (ex% + 7, ey% + 2), 43
PSET (ex% + 8, ey% + 2), 25
PSET (ex% + 9, ey% + 2), 25
PSET (ex% + 10, ey% + 2), 43
PSET (ex% + 11, ey% + 2), 44
PSET (ex% + 12, ey% + 2), 43
PSET (ex% + 13, ey% + 2), 21
PSET (ex% + 14, ey% + 2), 42
PSET (ex% + 15, ey% + 2), 43
PSET (ex% + 16, ey% + 2), 41
PSET (ex% + 17, ey% + 2), 42
PSET (ex% + 18, ey% + 2), 42
PSET (ex% + 19, ey% + 2), 43
PSET (ex% + 20, ey% + 2), 43
PSET (ex% + 21, ey% + 2), 44
PSET (ex% + 0, ey% + 3), 21
PSET (ex% + 1, ey% + 3), 22
PSET (ex% + 2, ey% + 3), 41
PSET (ex% + 3, ey% + 3), 42
PSET (ex% + 4, ey% + 3), 41
PSET (ex% + 5, ey% + 3), 43
PSET (ex% + 6, ey% + 3), 43
PSET (ex% + 7, ey% + 3), 43
PSET (ex% + 8, ey% + 3), 44
PSET (ex% + 9, ey% + 3), 43
PSET (ex% + 10, ey% + 3), 44
PSET (ex% + 11, ey% + 3), 42
PSET (ex% + 12, ey% + 3), 44
PSET (ex% + 14, ey% + 3), 24
PSET (ex% + 15, ey% + 3), 25
PSET (ex% + 16, ey% + 3), 43
PSET (ex% + 17, ey% + 3), 41
PSET (ex% + 18, ey% + 3), 44
PSET (ex% + 19, ey% + 3), 42
PSET (ex% + 20, ey% + 3), 44
PSET (ex% + 21, ey% + 3), 43
PSET (ex% + 22, ey% + 3), 42
PSET (ex% + 3, ey% + 4), 20
PSET (ex% + 4, ey% + 4), 22
PSET (ex% + 5, ey% + 4), 42
PSET (ex% + 6, ey% + 4), 42
PSET (ex% + 7, ey% + 4), 19
PSET (ex% + 8, ey% + 4), 42
PSET (ex% + 9, ey% + 4), 43
PSET (ex% + 10, ey% + 4), 41
PSET (ex% + 12, ey% + 4), 43
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 43
PSET (ex% + 15, ey% + 4), 44
PSET (ex% + 16, ey% + 4), 43
PSET (ex% + 17, ey% + 4), 43
PSET (ex% + 18, ey% + 4), 43
PSET (ex% + 19, ey% + 4), 44
PSET (ex% + 20, ey% + 4), 43
PSET (ex% + 10, ey% + 5), 44
PSET (ex% + 12, ey% + 5), 43
PSET (ex% + 13, ey% + 5), 44
PSET (ex% + 14, ey% + 5), 44
PSET (ex% + 15, ey% + 5), 43
PSET (ex% + 16, ey% + 5), 44
PSET (ex% + 17, ey% + 5), 44
PSET (ex% + 18, ey% + 5), 43
PSET (ex% + 19, ey% + 5), 42
PSET (ex% + 21, ey% + 5), 42
PSET (ex% + 22, ey% + 5), 42
PSET (ex% + 11, ey% + 6), 42
PSET (ex% + 12, ey% + 6), 41
PSET (ex% + 13, ey% + 6), 43
PSET (ex% + 14, ey% + 6), 44
PSET (ex% + 15, ey% + 6), 44
PSET (ex% + 16, ey% + 6), 42
PSET (ex% + 18, ey% + 6), 43
PSET (ex% + 19, ey% + 6), 43
PSET (ex% + 10, ey% + 7), 43
PSET (ex% + 11, ey% + 7), 44
PSET (ex% + 12, ey% + 7), 43
PSET (ex% + 13, ey% + 7), 42
PSET (ex% + 14, ey% + 7), 24
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 43
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 18, ey% + 7), 43
PSET (ex% + 20, ey% + 7), 42
PSET (ex% + 21, ey% + 7), 41
PSET (ex% + 9, ey% + 8), 43
PSET (ex% + 10, ey% + 8), 23
PSET (ex% + 11, ey% + 8), 42
PSET (ex% + 12, ey% + 8), 44
PSET (ex% + 13, ey% + 8), 43
PSET (ex% + 14, ey% + 8), 43
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 18, ey% + 8), 41
PSET (ex% + 10, ey% + 9), 43
PSET (ex% + 11, ey% + 9), 43
PSET (ex% + 12, ey% + 9), 22
PSET (ex% + 13, ey% + 9), 43
PSET (ex% + 14, ey% + 9), 42
END SUB

SUB explode5
PSET (ex% + 13, ey% + -3), 42
PSET (ex% + 14, ey% + -3), 41
PSET (ex% + 15, ey% + -3), 41
PSET (ex% + 18, ey% + -3), 41
PSET (ex% + 20, ey% + -3), 40
PSET (ex% + 23, ey% + -3), 41
PSET (ex% + 11, ey% + -2), 41
PSET (ex% + 13, ey% + -2), 41
PSET (ex% + 14, ey% + -2), 42
PSET (ex% + 16, ey% + -2), 42
PSET (ex% + 17, ey% + -2), 42
PSET (ex% + 18, ey% + -2), 43
PSET (ex% + 19, ey% + -2), 41
PSET (ex% + 20, ey% + -2), 42
PSET (ex% + 21, ey% + -2), 42
PSET (ex% + 22, ey% + -2), 41
PSET (ex% + 4, ey% + -1), 40
PSET (ex% + 9, ey% + -1), 41
PSET (ex% + 10, ey% + -1), 42
PSET (ex% + 11, ey% + -1), 42
PSET (ex% + 12, ey% + -1), 41
PSET (ex% + 14, ey% + -1), 44
PSET (ex% + 15, ey% + -1), 44
PSET (ex% + 16, ey% + -1), 44
PSET (ex% + 17, ey% + -1), 43
PSET (ex% + 18, ey% + -1), 44
PSET (ex% + 19, ey% + -1), 44
PSET (ex% + 21, ey% + -1), 43
PSET (ex% + 22, ey% + -1), 43
PSET (ex% + 24, ey% + -1), 41
PSET (ex% + 6, ey% + 0), 40
PSET (ex% + 7, ey% + 0), 42
PSET (ex% + 8, ey% + 0), 44
PSET (ex% + 9, ey% + 0), 41
PSET (ex% + 10, ey% + 0), 42
PSET (ex% + 11, ey% + 0), 43
PSET (ex% + 12, ey% + 0), 43
PSET (ex% + 13, ey% + 0), 42
PSET (ex% + 14, ey% + 0), 44
PSET (ex% + 15, ey% + 0), 42
PSET (ex% + 16, ey% + 0), 44
PSET (ex% + 17, ey% + 0), 43
PSET (ex% + 18, ey% + 0), 43
PSET (ex% + 19, ey% + 0), 42
PSET (ex% + 20, ey% + 0), 42
PSET (ex% + 21, ey% + 0), 44
PSET (ex% + 22, ey% + 0), 42
PSET (ex% + 23, ey% + 0), 42
PSET (ex% + 3, ey% + 1), 40
PSET (ex% + 4, ey% + 1), 41
PSET (ex% + 5, ey% + 1), 43
PSET (ex% + 6, ey% + 1), 43
PSET (ex% + 7, ey% + 1), 44
PSET (ex% + 8, ey% + 1), 43
PSET (ex% + 9, ey% + 1), 44
PSET (ex% + 10, ey% + 1), 43
PSET (ex% + 11, ey% + 1), 42
PSET (ex% + 12, ey% + 1), 44
PSET (ex% + 13, ey% + 1), 44
PSET (ex% + 14, ey% + 1), 44
PSET (ex% + 15, ey% + 1), 42
PSET (ex% + 16, ey% + 1), 43
PSET (ex% + 17, ey% + 1), 42
PSET (ex% + 18, ey% + 1), 43
PSET (ex% + 19, ey% + 1), 44
PSET (ex% + 20, ey% + 1), 44
PSET (ex% + 21, ey% + 1), 43
PSET (ex% + 22, ey% + 1), 43
PSET (ex% + 23, ey% + 1), 43
PSET (ex% + 24, ey% + 1), 42
PSET (ex% + 25, ey% + 1), 41
PSET (ex% + 1, ey% + 2), 41
PSET (ex% + 2, ey% + 2), 42
PSET (ex% + 3, ey% + 2), 43
PSET (ex% + 4, ey% + 2), 42
PSET (ex% + 5, ey% + 2), 43
PSET (ex% + 6, ey% + 2), 44
PSET (ex% + 7, ey% + 2), 43
PSET (ex% + 8, ey% + 2), 44
PSET (ex% + 9, ey% + 2), 44
PSET (ex% + 10, ey% + 2), 44
PSET (ex% + 11, ey% + 2), 44
PSET (ex% + 12, ey% + 2), 43
PSET (ex% + 13, ey% + 2), 44
PSET (ex% + 14, ey% + 2), 42
PSET (ex% + 15, ey% + 2), 42
PSET (ex% + 16, ey% + 2), 41
PSET (ex% + 17, ey% + 2), 42
PSET (ex% + 18, ey% + 2), 41
PSET (ex% + 19, ey% + 2), 43
PSET (ex% + 20, ey% + 2), 43
PSET (ex% + 21, ey% + 2), 44
PSET (ex% + 24, ey% + 2), 40
PSET (ex% + 0, ey% + 3), 41
PSET (ex% + 1, ey% + 3), 43
PSET (ex% + 2, ey% + 3), 43
PSET (ex% + 3, ey% + 3), 42
PSET (ex% + 4, ey% + 3), 41
PSET (ex% + 5, ey% + 3), 43
PSET (ex% + 6, ey% + 3), 43
PSET (ex% + 7, ey% + 3), 43
PSET (ex% + 8, ey% + 3), 44
PSET (ex% + 9, ey% + 3), 43
PSET (ex% + 10, ey% + 3), 44
PSET (ex% + 11, ey% + 3), 42
PSET (ex% + 12, ey% + 3), 44
PSET (ex% + 13, ey% + 3), 44
PSET (ex% + 14, ey% + 3), 44
PSET (ex% + 15, ey% + 3), 43
PSET (ex% + 16, ey% + 3), 42
PSET (ex% + 17, ey% + 3), 41
PSET (ex% + 18, ey% + 3), 44
PSET (ex% + 19, ey% + 3), 42
PSET (ex% + 20, ey% + 3), 44
PSET (ex% + 21, ey% + 3), 43
PSET (ex% + 22, ey% + 3), 42
PSET (ex% + 2, ey% + 4), 41
PSET (ex% + 3, ey% + 4), 43
PSET (ex% + 4, ey% + 4), 43
PSET (ex% + 5, ey% + 4), 42
PSET (ex% + 6, ey% + 4), 42
PSET (ex% + 7, ey% + 4), 44
PSET (ex% + 8, ey% + 4), 42
PSET (ex% + 9, ey% + 4), 43
PSET (ex% + 10, ey% + 4), 41
PSET (ex% + 12, ey% + 4), 43
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 43
PSET (ex% + 15, ey% + 4), 44
PSET (ex% + 16, ey% + 4), 43
PSET (ex% + 17, ey% + 4), 43
PSET (ex% + 18, ey% + 4), 43
PSET (ex% + 19, ey% + 4), 44
PSET (ex% + 20, ey% + 4), 43
PSET (ex% + 23, ey% + 4), 41
PSET (ex% + 3, ey% + 5), 42
PSET (ex% + 4, ey% + 5), 43
PSET (ex% + 6, ey% + 5), 41
PSET (ex% + 8, ey% + 5), 42
PSET (ex% + 9, ey% + 5), 43
PSET (ex% + 10, ey% + 5), 43
PSET (ex% + 11, ey% + 5), 44
PSET (ex% + 12, ey% + 5), 43
PSET (ex% + 13, ey% + 5), 44
PSET (ex% + 14, ey% + 5), 43
PSET (ex% + 15, ey% + 5), 43
PSET (ex% + 16, ey% + 5), 44
PSET (ex% + 17, ey% + 5), 44
PSET (ex% + 18, ey% + 5), 43
PSET (ex% + 19, ey% + 5), 42
PSET (ex% + 21, ey% + 5), 42
PSET (ex% + 22, ey% + 5), 42
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 11, ey% + 6), 42
PSET (ex% + 12, ey% + 6), 41
PSET (ex% + 13, ey% + 6), 43
PSET (ex% + 14, ey% + 6), 44
PSET (ex% + 15, ey% + 6), 44
PSET (ex% + 16, ey% + 6), 42
PSET (ex% + 18, ey% + 6), 43
PSET (ex% + 19, ey% + 6), 43
PSET (ex% + 23, ey% + 6), 41
PSET (ex% + 10, ey% + 7), 41
PSET (ex% + 11, ey% + 7), 43
PSET (ex% + 12, ey% + 7), 42
PSET (ex% + 13, ey% + 7), 42
PSET (ex% + 14, ey% + 7), 44
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 43
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 18, ey% + 7), 43
PSET (ex% + 20, ey% + 7), 42
PSET (ex% + 21, ey% + 7), 41
PSET (ex% + 9, ey% + 8), 41
PSET (ex% + 10, ey% + 8), 23
PSET (ex% + 11, ey% + 8), 42
PSET (ex% + 12, ey% + 8), 43
PSET (ex% + 13, ey% + 8), 43
PSET (ex% + 14, ey% + 8), 43
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 16, ey% + 8), 40
PSET (ex% + 18, ey% + 8), 41
PSET (ex% + 22, ey% + 8), 40
PSET (ex% + 10, ey% + 9), 40
PSET (ex% + 11, ey% + 9), 42
PSET (ex% + 12, ey% + 9), 22
PSET (ex% + 13, ey% + 9), 43
PSET (ex% + 14, ey% + 9), 42
PSET (ex% + 15, ey% + 9), 41
PSET (ex% + 13, ey% + 10), 40
END SUB

SUB explode6
PSET (ex% + 13, ey% + -3), 42
PSET (ex% + 14, ey% + -3), 41
PSET (ex% + 15, ey% + -3), 41
PSET (ex% + 18, ey% + -3), 41
PSET (ex% + 21, ey% + -3), 40
PSET (ex% + 11, ey% + -2), 41
PSET (ex% + 13, ey% + -2), 41
PSET (ex% + 14, ey% + -2), 42
PSET (ex% + 16, ey% + -2), 42
PSET (ex% + 17, ey% + -2), 41
PSET (ex% + 18, ey% + -2), 42
PSET (ex% + 19, ey% + -2), 40
PSET (ex% + 21, ey% + -2), 42
PSET (ex% + 22, ey% + -2), 41
PSET (ex% + 24, ey% + -2), 41
PSET (ex% + 4, ey% + -1), 43
PSET (ex% + 9, ey% + -1), 41
PSET (ex% + 10, ey% + -1), 42
PSET (ex% + 11, ey% + -1), 42
PSET (ex% + 12, ey% + -1), 41
PSET (ex% + 14, ey% + -1), 40
PSET (ex% + 15, ey% + -1), 43
PSET (ex% + 16, ey% + -1), 43
PSET (ex% + 17, ey% + -1), 43
PSET (ex% + 18, ey% + -1), 43
PSET (ex% + 19, ey% + -1), 41
PSET (ex% + 21, ey% + -1), 43
PSET (ex% + 22, ey% + -1), 43
PSET (ex% + 5, ey% + 0), 41
PSET (ex% + 6, ey% + 0), 40
PSET (ex% + 7, ey% + 0), 42
PSET (ex% + 8, ey% + 0), 44
PSET (ex% + 9, ey% + 0), 41
PSET (ex% + 10, ey% + 0), 42
PSET (ex% + 11, ey% + 0), 43
PSET (ex% + 12, ey% + 0), 43
PSET (ex% + 13, ey% + 0), 42
PSET (ex% + 14, ey% + 0), 43
PSET (ex% + 15, ey% + 0), 42
PSET (ex% + 16, ey% + 0), 44
PSET (ex% + 17, ey% + 0), 42
PSET (ex% + 18, ey% + 0), 40
PSET (ex% + 19, ey% + 0), 42
PSET (ex% + 20, ey% + 0), 42
PSET (ex% + 21, ey% + 0), 44
PSET (ex% + 22, ey% + 0), 41
PSET (ex% + 23, ey% + 0), 42
PSET (ex% + 3, ey% + 1), 41
PSET (ex% + 4, ey% + 1), 43
PSET (ex% + 5, ey% + 1), 42
PSET (ex% + 6, ey% + 1), 43
PSET (ex% + 7, ey% + 1), 44
PSET (ex% + 8, ey% + 1), 43
PSET (ex% + 9, ey% + 1), 43
PSET (ex% + 10, ey% + 1), 43
PSET (ex% + 11, ey% + 1), 42
PSET (ex% + 12, ey% + 1), 40
PSET (ex% + 13, ey% + 1), 43
PSET (ex% + 14, ey% + 1), 44
PSET (ex% + 15, ey% + 1), 43
PSET (ex% + 16, ey% + 1), 41
PSET (ex% + 17, ey% + 1), 42
PSET (ex% + 19, ey% + 1), 41
PSET (ex% + 20, ey% + 1), 43
PSET (ex% + 21, ey% + 1), 42
PSET (ex% + 22, ey% + 1), 40
PSET (ex% + 24, ey% + 1), 40
PSET (ex% + 1, ey% + 2), 41
PSET (ex% + 2, ey% + 2), 42
PSET (ex% + 3, ey% + 2), 42
PSET (ex% + 4, ey% + 2), 41
PSET (ex% + 6, ey% + 2), 41
PSET (ex% + 7, ey% + 2), 43
PSET (ex% + 8, ey% + 2), 44
PSET (ex% + 9, ey% + 2), 42
PSET (ex% + 10, ey% + 2), 41
PSET (ex% + 11, ey% + 2), 41
PSET (ex% + 13, ey% + 2), 40
PSET (ex% + 14, ey% + 2), 42
PSET (ex% + 15, ey% + 2), 41
PSET (ex% + 16, ey% + 2), 41
PSET (ex% + 19, ey% + 2), 40
PSET (ex% + 20, ey% + 2), 42
PSET (ex% + 21, ey% + 2), 44
PSET (ex% + 0, ey% + 3), 41
PSET (ex% + 1, ey% + 3), 43
PSET (ex% + 2, ey% + 3), 43
PSET (ex% + 3, ey% + 3), 41
PSET (ex% + 6, ey% + 3), 40
PSET (ex% + 7, ey% + 3), 42
PSET (ex% + 8, ey% + 3), 44
PSET (ex% + 9, ey% + 3), 43
PSET (ex% + 10, ey% + 3), 44
PSET (ex% + 11, ey% + 3), 42
PSET (ex% + 12, ey% + 3), 41
PSET (ex% + 13, ey% + 3), 41
PSET (ex% + 14, ey% + 3), 44
PSET (ex% + 15, ey% + 3), 43
PSET (ex% + 16, ey% + 3), 42
PSET (ex% + 17, ey% + 3), 41
PSET (ex% + 18, ey% + 3), 42
PSET (ex% + 19, ey% + 3), 41
PSET (ex% + 20, ey% + 3), 44
PSET (ex% + 21, ey% + 3), 40
PSET (ex% + 22, ey% + 3), 42
PSET (ex% + 2, ey% + 4), 41
PSET (ex% + 3, ey% + 4), 42
PSET (ex% + 4, ey% + 4), 41
PSET (ex% + 5, ey% + 4), 42
PSET (ex% + 6, ey% + 4), 41
PSET (ex% + 7, ey% + 4), 44
PSET (ex% + 8, ey% + 4), 42
PSET (ex% + 9, ey% + 4), 43
PSET (ex% + 10, ey% + 4), 41
PSET (ex% + 12, ey% + 4), 42
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 43
PSET (ex% + 15, ey% + 4), 44
PSET (ex% + 16, ey% + 4), 42
PSET (ex% + 17, ey% + 4), 42
PSET (ex% + 18, ey% + 4), 42
PSET (ex% + 19, ey% + 4), 44
PSET (ex% + 20, ey% + 4), 41
PSET (ex% + 24, ey% + 4), 42
PSET (ex% + 25, ey% + 4), 41
PSET (ex% + 3, ey% + 5), 42
PSET (ex% + 4, ey% + 5), 43
PSET (ex% + 6, ey% + 5), 41
PSET (ex% + 8, ey% + 5), 42
PSET (ex% + 9, ey% + 5), 43
PSET (ex% + 10, ey% + 5), 43
PSET (ex% + 11, ey% + 5), 44
PSET (ex% + 12, ey% + 5), 43
PSET (ex% + 13, ey% + 5), 44
PSET (ex% + 14, ey% + 5), 43
PSET (ex% + 15, ey% + 5), 43
PSET (ex% + 16, ey% + 5), 44
PSET (ex% + 17, ey% + 5), 41
PSET (ex% + 18, ey% + 5), 43
PSET (ex% + 19, ey% + 5), 41
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 11, ey% + 6), 42
PSET (ex% + 12, ey% + 6), 41
PSET (ex% + 13, ey% + 6), 43
PSET (ex% + 14, ey% + 6), 44
PSET (ex% + 15, ey% + 6), 44
PSET (ex% + 16, ey% + 6), 42
PSET (ex% + 18, ey% + 6), 41
PSET (ex% + 19, ey% + 6), 42
PSET (ex% + 23, ey% + 6), 41
PSET (ex% + 24, ey% + 6), 42
PSET (ex% + 10, ey% + 7), 41
PSET (ex% + 11, ey% + 7), 43
PSET (ex% + 12, ey% + 7), 42
PSET (ex% + 13, ey% + 7), 42
PSET (ex% + 14, ey% + 7), 44
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 43
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 18, ey% + 7), 43
PSET (ex% + 9, ey% + 8), 41
PSET (ex% + 10, ey% + 8), 44
PSET (ex% + 11, ey% + 8), 43
PSET (ex% + 12, ey% + 8), 44
PSET (ex% + 13, ey% + 8), 43
PSET (ex% + 14, ey% + 8), 43
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 16, ey% + 8), 40
PSET (ex% + 18, ey% + 8), 41
PSET (ex% + 22, ey% + 8), 40
PSET (ex% + 23, ey% + 8), 40
PSET (ex% + 10, ey% + 9), 40
PSET (ex% + 11, ey% + 9), 42
PSET (ex% + 12, ey% + 9), 43
PSET (ex% + 13, ey% + 9), 43
PSET (ex% + 14, ey% + 9), 42
PSET (ex% + 15, ey% + 9), 41
PSET (ex% + 11, ey% + 10), 40
PSET (ex% + 12, ey% + 10), 42
PSET (ex% + 13, ey% + 10), 40
END SUB

SUB explode7
PSET (ex% + 14, ey% + -3), 39
PSET (ex% + 15, ey% + -3), 41
PSET (ex% + 18, ey% + -3), 41
PSET (ex% + 11, ey% + -2), 41
PSET (ex% + 13, ey% + -2), 41
PSET (ex% + 14, ey% + -2), 42
PSET (ex% + 16, ey% + -2), 42
PSET (ex% + 17, ey% + -2), 41
PSET (ex% + 18, ey% + -2), 42
PSET (ex% + 19, ey% + -2), 40
PSET (ex% + 21, ey% + -2), 40
PSET (ex% + 25, ey% + -2), 41
PSET (ex% + 4, ey% + -1), 43
PSET (ex% + 9, ey% + -1), 41
PSET (ex% + 10, ey% + -1), 42
PSET (ex% + 11, ey% + -1), 42
PSET (ex% + 12, ey% + -1), 41
PSET (ex% + 14, ey% + -1), 40
PSET (ex% + 15, ey% + -1), 43
PSET (ex% + 16, ey% + -1), 43
PSET (ex% + 17, ey% + -1), 43
PSET (ex% + 18, ey% + -1), 42
PSET (ex% + 19, ey% + -1), 41
PSET (ex% + 21, ey% + -1), 41
PSET (ex% + 22, ey% + -1), 40
PSET (ex% + 5, ey% + 0), 41
PSET (ex% + 6, ey% + 0), 40
PSET (ex% + 7, ey% + 0), 42
PSET (ex% + 8, ey% + 0), 42
PSET (ex% + 9, ey% + 0), 41
PSET (ex% + 10, ey% + 0), 42
PSET (ex% + 11, ey% + 0), 43
PSET (ex% + 12, ey% + 0), 42
PSET (ex% + 13, ey% + 0), 41
PSET (ex% + 14, ey% + 0), 43
PSET (ex% + 15, ey% + 0), 42
PSET (ex% + 16, ey% + 0), 44
PSET (ex% + 17, ey% + 0), 42
PSET (ex% + 19, ey% + 0), 40
PSET (ex% + 20, ey% + 0), 42
PSET (ex% + 22, ey% + 0), 43
PSET (ex% + 23, ey% + 0), 42
PSET (ex% + 3, ey% + 1), 41
PSET (ex% + 4, ey% + 1), 43
PSET (ex% + 5, ey% + 1), 42
PSET (ex% + 6, ey% + 1), 43
PSET (ex% + 7, ey% + 1), 42
PSET (ex% + 8, ey% + 1), 43
PSET (ex% + 9, ey% + 1), 42
PSET (ex% + 10, ey% + 1), 41
PSET (ex% + 11, ey% + 1), 40
PSET (ex% + 14, ey% + 1), 40
PSET (ex% + 15, ey% + 1), 43
PSET (ex% + 16, ey% + 1), 41
PSET (ex% + 20, ey% + 1), 42
PSET (ex% + 21, ey% + 1), 41
PSET (ex% + 22, ey% + 1), 40
PSET (ex% + 1, ey% + 2), 41
PSET (ex% + 2, ey% + 2), 42
PSET (ex% + 3, ey% + 2), 42
PSET (ex% + 6, ey% + 2), 41
PSET (ex% + 7, ey% + 2), 42
PSET (ex% + 8, ey% + 2), 41
PSET (ex% + 14, ey% + 2), 42
PSET (ex% + 15, ey% + 2), 41
PSET (ex% + 20, ey% + 2), 42
PSET (ex% + 21, ey% + 2), 44
PSET (ex% + 0, ey% + 3), 41
PSET (ex% + 1, ey% + 3), 43
PSET (ex% + 2, ey% + 3), 43
PSET (ex% + 8, ey% + 3), 42
PSET (ex% + 9, ey% + 3), 41
PSET (ex% + 13, ey% + 3), 41
PSET (ex% + 14, ey% + 3), 42
PSET (ex% + 15, ey% + 3), 43
PSET (ex% + 16, ey% + 3), 42
PSET (ex% + 17, ey% + 3), 41
PSET (ex% + 19, ey% + 3), 41
PSET (ex% + 20, ey% + 3), 44
PSET (ex% + 21, ey% + 3), 40
PSET (ex% + 22, ey% + 3), 42
PSET (ex% + 2, ey% + 4), 41
PSET (ex% + 3, ey% + 4), 42
PSET (ex% + 5, ey% + 4), 42
PSET (ex% + 6, ey% + 4), 41
PSET (ex% + 7, ey% + 4), 42
PSET (ex% + 8, ey% + 4), 42
PSET (ex% + 9, ey% + 4), 42
PSET (ex% + 10, ey% + 4), 41
PSET (ex% + 12, ey% + 4), 42
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 43
PSET (ex% + 15, ey% + 4), 41
PSET (ex% + 16, ey% + 4), 42
PSET (ex% + 17, ey% + 4), 42
PSET (ex% + 18, ey% + 4), 42
PSET (ex% + 19, ey% + 4), 44
PSET (ex% + 20, ey% + 4), 41
PSET (ex% + 3, ey% + 5), 42
PSET (ex% + 4, ey% + 5), 43
PSET (ex% + 6, ey% + 5), 41
PSET (ex% + 8, ey% + 5), 42
PSET (ex% + 9, ey% + 5), 43
PSET (ex% + 10, ey% + 5), 42
PSET (ex% + 11, ey% + 5), 41
PSET (ex% + 12, ey% + 5), 42
PSET (ex% + 13, ey% + 5), 43
PSET (ex% + 14, ey% + 5), 43
PSET (ex% + 16, ey% + 5), 40
PSET (ex% + 18, ey% + 5), 43
PSET (ex% + 19, ey% + 5), 41
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 11, ey% + 6), 42
PSET (ex% + 12, ey% + 6), 41
PSET (ex% + 13, ey% + 6), 43
PSET (ex% + 14, ey% + 6), 42
PSET (ex% + 15, ey% + 6), 42
PSET (ex% + 16, ey% + 6), 42
PSET (ex% + 18, ey% + 6), 41
PSET (ex% + 19, ey% + 6), 42
PSET (ex% + 10, ey% + 7), 41
PSET (ex% + 11, ey% + 7), 43
PSET (ex% + 12, ey% + 7), 42
PSET (ex% + 13, ey% + 7), 42
PSET (ex% + 14, ey% + 7), 44
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 43
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 18, ey% + 7), 43
PSET (ex% + 24, ey% + 7), 40
PSET (ex% + 9, ey% + 8), 41
PSET (ex% + 10, ey% + 8), 44
PSET (ex% + 11, ey% + 8), 43
PSET (ex% + 12, ey% + 8), 44
PSET (ex% + 13, ey% + 8), 43
PSET (ex% + 14, ey% + 8), 43
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 16, ey% + 8), 40
PSET (ex% + 18, ey% + 8), 41
PSET (ex% + 10, ey% + 9), 40
PSET (ex% + 11, ey% + 9), 42
PSET (ex% + 12, ey% + 9), 43
PSET (ex% + 13, ey% + 9), 43
PSET (ex% + 14, ey% + 9), 42
PSET (ex% + 15, ey% + 9), 41
PSET (ex% + 11, ey% + 10), 40
PSET (ex% + 12, ey% + 10), 42
PSET (ex% + 13, ey% + 10), 40
END SUB

SUB explode8
PSET (ex% + 15, ey% + -3), 41
PSET (ex% + 18, ey% + -3), 41
PSET (ex% + 13, ey% + -2), 41
PSET (ex% + 17, ey% + -2), 41
PSET (ex% + 18, ey% + -2), 42
PSET (ex% + 19, ey% + -2), 40
PSET (ex% + 21, ey% + -2), 40
PSET (ex% + 4, ey% + -1), 42
PSET (ex% + 9, ey% + -1), 41
PSET (ex% + 10, ey% + -1), 42
PSET (ex% + 11, ey% + -1), 42
PSET (ex% + 12, ey% + -1), 41
PSET (ex% + 15, ey% + -1), 40
PSET (ex% + 16, ey% + -1), 42
PSET (ex% + 17, ey% + -1), 42
PSET (ex% + 18, ey% + -1), 42
PSET (ex% + 22, ey% + -1), 40
PSET (ex% + 7, ey% + 0), 40
PSET (ex% + 8, ey% + 0), 42
PSET (ex% + 9, ey% + 0), 41
PSET (ex% + 10, ey% + 0), 41
PSET (ex% + 12, ey% + 0), 41
PSET (ex% + 13, ey% + 0), 41
PSET (ex% + 14, ey% + 0), 43
PSET (ex% + 15, ey% + 0), 41
PSET (ex% + 16, ey% + 0), 44
PSET (ex% + 17, ey% + 0), 42
PSET (ex% + 20, ey% + 0), 42
PSET (ex% + 22, ey% + 0), 42
PSET (ex% + 23, ey% + 0), 40
PSET (ex% + 4, ey% + 1), 41
PSET (ex% + 6, ey% + 1), 40
PSET (ex% + 7, ey% + 1), 41
PSET (ex% + 8, ey% + 1), 41
PSET (ex% + 9, ey% + 1), 42
PSET (ex% + 14, ey% + 1), 40
PSET (ex% + 15, ey% + 1), 43
PSET (ex% + 16, ey% + 1), 41
PSET (ex% + 21, ey% + 1), 41
PSET (ex% + 1, ey% + 2), 40
PSET (ex% + 7, ey% + 2), 41
PSET (ex% + 14, ey% + 2), 42
PSET (ex% + 15, ey% + 2), 41
PSET (ex% + 20, ey% + 2), 42
PSET (ex% + 21, ey% + 2), 44
PSET (ex% + 0, ey% + 3), 41
PSET (ex% + 1, ey% + 3), 42
PSET (ex% + 8, ey% + 3), 42
PSET (ex% + 9, ey% + 3), 41
PSET (ex% + 13, ey% + 3), 41
PSET (ex% + 14, ey% + 3), 41
PSET (ex% + 15, ey% + 3), 41
PSET (ex% + 16, ey% + 3), 42
PSET (ex% + 17, ey% + 3), 41
PSET (ex% + 19, ey% + 3), 41
PSET (ex% + 20, ey% + 3), 44
PSET (ex% + 21, ey% + 3), 40
PSET (ex% + 22, ey% + 3), 42
PSET (ex% + 3, ey% + 4), 42
PSET (ex% + 7, ey% + 4), 42
PSET (ex% + 8, ey% + 4), 42
PSET (ex% + 9, ey% + 4), 42
PSET (ex% + 10, ey% + 4), 41
PSET (ex% + 12, ey% + 4), 42
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 42
PSET (ex% + 17, ey% + 4), 42
PSET (ex% + 18, ey% + 4), 42
PSET (ex% + 19, ey% + 4), 42
PSET (ex% + 20, ey% + 4), 41
PSET (ex% + 4, ey% + 5), 43
PSET (ex% + 6, ey% + 5), 41
PSET (ex% + 8, ey% + 5), 42
PSET (ex% + 9, ey% + 5), 43
PSET (ex% + 10, ey% + 5), 42
PSET (ex% + 11, ey% + 5), 41
PSET (ex% + 12, ey% + 5), 42
PSET (ex% + 13, ey% + 5), 40
PSET (ex% + 18, ey% + 5), 43
PSET (ex% + 19, ey% + 5), 41
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 15, ey% + 6), 42
PSET (ex% + 18, ey% + 6), 41
PSET (ex% + 19, ey% + 6), 42
PSET (ex% + 12, ey% + 7), 41
PSET (ex% + 13, ey% + 7), 41
PSET (ex% + 14, ey% + 7), 41
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 43
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 11, ey% + 8), 41
PSET (ex% + 12, ey% + 8), 43
PSET (ex% + 13, ey% + 8), 43
PSET (ex% + 14, ey% + 8), 43
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 16, ey% + 8), 40
PSET (ex% + 10, ey% + 9), 40
PSET (ex% + 11, ey% + 9), 42
PSET (ex% + 12, ey% + 9), 43
PSET (ex% + 13, ey% + 9), 44
PSET (ex% + 14, ey% + 9), 42
PSET (ex% + 15, ey% + 9), 41
PSET (ex% + 11, ey% + 10), 40
PSET (ex% + 12, ey% + 10), 42
PSET (ex% + 13, ey% + 10), 40
END SUB

SUB explode9
PSET (ex% + 16, ey% + -3), 40
PSET (ex% + 13, ey% + -2), 41
PSET (ex% + 18, ey% + -2), 42
PSET (ex% + 9, ey% + -1), 41
PSET (ex% + 10, ey% + -1), 42
PSET (ex% + 11, ey% + -1), 42
PSET (ex% + 12, ey% + -1), 41
PSET (ex% + 15, ey% + -1), 40
PSET (ex% + 16, ey% + -1), 42
PSET (ex% + 17, ey% + -1), 42
PSET (ex% + 18, ey% + -1), 42
PSET (ex% + 8, ey% + 0), 42
PSET (ex% + 12, ey% + 0), 41
PSET (ex% + 13, ey% + 0), 41
PSET (ex% + 14, ey% + 0), 43
PSET (ex% + 15, ey% + 0), 41
PSET (ex% + 16, ey% + 0), 44
PSET (ex% + 17, ey% + 0), 42
PSET (ex% + 22, ey% + 0), 42
PSET (ex% + 8, ey% + 1), 40
PSET (ex% + 9, ey% + 1), 42
PSET (ex% + 14, ey% + 1), 40
PSET (ex% + 15, ey% + 1), 43
PSET (ex% + 16, ey% + 1), 41
PSET (ex% + 14, ey% + 2), 42
PSET (ex% + 15, ey% + 2), 41
PSET (ex% + 20, ey% + 2), 40
PSET (ex% + 21, ey% + 2), 41
PSET (ex% + 13, ey% + 3), 41
PSET (ex% + 14, ey% + 3), 41
PSET (ex% + 15, ey% + 3), 42
PSET (ex% + 16, ey% + 3), 40
PSET (ex% + 19, ey% + 3), 41
PSET (ex% + 20, ey% + 3), 42
PSET (ex% + 21, ey% + 3), 40
PSET (ex% + 22, ey% + 3), 42
PSET (ex% + 7, ey% + 4), 41
PSET (ex% + 8, ey% + 4), 40
PSET (ex% + 12, ey% + 4), 42
PSET (ex% + 13, ey% + 4), 42
PSET (ex% + 14, ey% + 4), 40
PSET (ex% + 17, ey% + 4), 42
PSET (ex% + 18, ey% + 4), 42
PSET (ex% + 19, ey% + 4), 42
PSET (ex% + 20, ey% + 4), 41
PSET (ex% + 8, ey% + 5), 41
PSET (ex% + 9, ey% + 5), 42
PSET (ex% + 10, ey% + 5), 42
PSET (ex% + 11, ey% + 5), 41
PSET (ex% + 12, ey% + 5), 41
PSET (ex% + 18, ey% + 5), 41
PSET (ex% + 19, ey% + 5), 41
PSET (ex% + 9, ey% + 6), 41
PSET (ex% + 15, ey% + 6), 42
PSET (ex% + 18, ey% + 6), 41
PSET (ex% + 19, ey% + 6), 42
PSET (ex% + 12, ey% + 7), 41
PSET (ex% + 14, ey% + 7), 41
PSET (ex% + 15, ey% + 7), 42
PSET (ex% + 16, ey% + 7), 43
PSET (ex% + 17, ey% + 7), 42
PSET (ex% + 11, ey% + 8), 41
PSET (ex% + 12, ey% + 8), 42
PSET (ex% + 13, ey% + 8), 42
PSET (ex% + 14, ey% + 8), 43
PSET (ex% + 15, ey% + 8), 41
PSET (ex% + 11, ey% + 9), 40
PSET (ex% + 12, ey% + 9), 43
PSET (ex% + 13, ey% + 9), 41
PSET (ex% + 14, ey% + 9), 42
PSET (ex% + 12, ey% + 10), 40
END SUB

SUB z
PSET STEP(3, -4), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-1, 1), fg%

PSET STEP(-1, 1), fg%

PSET STEP(-1, 1), fg%

PSET STEP(-1, 1), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
END SUB

SUB digit0
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
END SUB

SUB digit1
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
END SUB

SUB digit2
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
END SUB

SUB digit3
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
END SUB

SUB digit4
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
END SUB

SUB digit5
PSET STEP(1, -4), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
END SUB

SUB digit6
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
END SUB

SUB digit7
PSET STEP(1, -4), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
END SUB

SUB digit8
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
END SUB

SUB digit9
PSET STEP(1, -4), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), bg%
PSET STEP(1, 0), fg%

PSET STEP(-4, 1), bg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), fg%
PSET STEP(1, 0), bg%
END SUB

'Draw one digit (0-9), a minus sign (-2) or a blank (-1)
SUB drawDigit (value%)
SELECT CASE value%
CASE -2: minus
CASE -1: blankDigit
CASE 0: digit0
CASE 1: digit1
CASE 2: digit2
CASE 3: digit3
CASE 4: digit4
CASE 5: digit5
CASE 6: digit6
CASE 7: digit7
CASE 8: digit8
CASE 9: digit9
END SELECT
END SUB

'Print number on the screen
SUB prnumber (num&, digits%)
'Right-aligned in digits% + 1 cells: blank leading cells, a minus sign
'in front of negative numbers, only the lowest digits if it doesn't fit
DIM cell%(9)
FOR ix% = 0 TO digits%: cell%(ix%) = -1: NEXT
rest& = ABS(num&)
ix% = digits%
DO
 cell%(ix%) = rest& MOD 10
 rest& = rest& \ 10
 ix% = ix% - 1
LOOP WHILE rest& > 0 AND ix% >= 1
IF num& < 0 THEN cell%(ix%) = -2
FOR ix% = 0 TO digits%: drawDigit cell%(ix%): NEXT
END SUB

'---------------------------------------------------------------- game flow

SUB resetGame
'Start a new game
CLS
x% = 20: y% = 100
ex% = 300: ey% = 102
enemyShields% = 15: explodeFrame% = 0: drift% = 0: driftTimer% = 0
shields% = maxShields: score& = 0: hits% = 0
level% = 1: enemySpeed% = 3
boltOn% = 0: hitFlash% = 0: bannerTime% = 40: sfx% = 0
FOR ix% = 0 TO 2: pb%(ix%) = 0: NEXT
FOR ix% = 0 TO 5: fb%(ix%) = 0: NEXT
END SUB

SUB levelUp
level% = level% + 1
'The enemy gets faster (capped so plasma shots can't tunnel through it)
enemySpeed% = 2 + level%
IF enemySpeed% > 6 THEN enemySpeed% = 6
'Field repairs
shields% = shields% + 2
IF shields% > maxShields THEN shields% = maxShields
bannerTime% = 40
END SUB

SUB damagePlayer
shields% = shields% - 1
hitFlash% = 4
sfx% = 1
END SUB

SUB enemyFire
'The enemy fires disruptor bolts at the player, more often on higher levels
IF boltOn% = 0 THEN
 IF explodeFrame% = 0 AND ex% < 300 AND ex% > x% + 40 THEN
  IF RND < .006 + level% * .005 THEN boltOn% = 1: boltX% = ex% - 6: boltY% = ey% + 3
 END IF
 EXIT SUB
END IF
LINE (boltX%, boltY%)-STEP(6, 0), 0
boltX% = boltX% - 7
IF boltX% < -7 THEN boltOn% = 0: EXIT SUB
IF boltX% <= x% + 20 AND boltX% + 6 >= x% AND boltY% >= y% AND boltY% <= y% + 9 THEN
 boltOn% = 0
 damagePlayer
ELSE
 LINE (boltX%, boltY%)-STEP(6, 0), 40
END IF
END SUB

SUB moveStars
FOR star% = 0 TO 49
 PSET (xs(star%), ys%(star%)), 0
 xs(star%) = xs(star%) - zs%(star%) / 8 - 1
 IF xs(star%) < 0 THEN xs(star%) = 320
 PSET (xs(star%), ys%(star%)), zs%(star%) + 15
NEXT
END SUB

SUB waitFrame
'One frame of delay; PLAY is what paces the game loop too (see playSfx)
PLAY "l64p64"
END SUB

SUB centerText (row%, colour%, text$)
COLOR colour%
LOCATE row%, 21 - LEN(text$) \ 2
PRINT text$;
END SUB

SUB titleScreen
CLS
DO
 moveStars
 'Text and sprites are redrawn every frame so the stars pass behind them
 centerText 4, 44, "q T R E K"
 centerText 6, 43, "a space shooter from the late nineties"
 x% = 120: y% = 70: ship
 ex% = 180: ey% = 71: enemy
 COLOR 7
 LOCATE 11, 7: PRINT "Arrows  move";
 LOCATE 12, 7: PRINT "H       phaser   fast, weak";
 LOCATE 13, 7: PRINT "G       plasma";
 LOCATE 14, 7: PRINT "N       torpedo  slow, strong";
 LOCATE 16, 7: PRINT "S sound   P pause   Esc quit";
 centerText 19, 43, "High score:" + STR$(hiScore&)
 centerText 22, 44, "Press SPACE to start"
 waitFrame
 pressed$ = INKEY$
LOOP UNTIL pressed$ = " " OR pressed$ = CHR$(13) OR pressed$ = CHR$(27)
quitGame% = (pressed$ = CHR$(27))
END SUB

SUB pauseGame
centerText 11, 44, "PAUSED"
DO: LOOP UNTIL INKEY$ <> ""
LINE (100, 80)-(220, 96), 0, BF
END SUB

SUB gameOver
display
centerText 9, 40, "GAME OVER"
centerText 12, 43, "Score:" + STR$(score&) + "   Level:" + STR$(level%)
IF score& > hiScore& THEN
 hiScore& = score&
 saveHiScore
 centerText 14, 44, "NEW HIGH SCORE!"
END IF
centerText 17, 7, "Press SPACE"
'Ignore keys for a moment so a held fire key doesn't skip this screen
FOR ix% = 1 TO 30: waitFrame: NEXT
WHILE INKEY$ <> "": WEND
DO
 pressed$ = INKEY$
LOOP UNTIL pressed$ = " " OR pressed$ = CHR$(13) OR pressed$ = CHR$(27)
END SUB

SUB loadHiScore
hiScore& = 0
'Opening for APPEND creates the file if it's missing
OPEN "QTREK.HI" FOR APPEND AS #1: CLOSE #1
OPEN "QTREK.HI" FOR INPUT AS #1
IF NOT EOF(1) THEN INPUT #1, hiScore&
CLOSE #1
END SUB

SUB saveHiScore
OPEN "QTREK.HI" FOR OUTPUT AS #1
PRINT #1, hiScore&
CLOSE #1
END SUB

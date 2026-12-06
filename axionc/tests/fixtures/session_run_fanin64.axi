-- A fan-out/fan-in of 64 workers: main spawns them, sends each 10, and receives 64 results
-- (64 recv suspensions in one task). Each suspension's resume region holds only the code up to
-- the next one, so the native step function is linear in their count (it was O(N³): 40 workers
-- made 367k lines of LLVM IR, 60 did not compile; tests/run.rs bounds the IR). 64 × fib 10 = 3520.
fib :: Int -> Int
fib n = if n < 2 then n else fib (n - 1) + fib (n - 2)

worker :: Ep (Recv Int (Send Int End)) %1 -> IO ()
worker d = do
  (n, d2) <- recv d
  d3 <- send d2 (fib n)
  close d3

main :: Int
main = bound $ do
  w1 <- spawn worker
  w2 <- spawn worker
  w3 <- spawn worker
  w4 <- spawn worker
  w5 <- spawn worker
  w6 <- spawn worker
  w7 <- spawn worker
  w8 <- spawn worker
  w9 <- spawn worker
  w10 <- spawn worker
  w11 <- spawn worker
  w12 <- spawn worker
  w13 <- spawn worker
  w14 <- spawn worker
  w15 <- spawn worker
  w16 <- spawn worker
  w17 <- spawn worker
  w18 <- spawn worker
  w19 <- spawn worker
  w20 <- spawn worker
  w21 <- spawn worker
  w22 <- spawn worker
  w23 <- spawn worker
  w24 <- spawn worker
  w25 <- spawn worker
  w26 <- spawn worker
  w27 <- spawn worker
  w28 <- spawn worker
  w29 <- spawn worker
  w30 <- spawn worker
  w31 <- spawn worker
  w32 <- spawn worker
  w33 <- spawn worker
  w34 <- spawn worker
  w35 <- spawn worker
  w36 <- spawn worker
  w37 <- spawn worker
  w38 <- spawn worker
  w39 <- spawn worker
  w40 <- spawn worker
  w41 <- spawn worker
  w42 <- spawn worker
  w43 <- spawn worker
  w44 <- spawn worker
  w45 <- spawn worker
  w46 <- spawn worker
  w47 <- spawn worker
  w48 <- spawn worker
  w49 <- spawn worker
  w50 <- spawn worker
  w51 <- spawn worker
  w52 <- spawn worker
  w53 <- spawn worker
  w54 <- spawn worker
  w55 <- spawn worker
  w56 <- spawn worker
  w57 <- spawn worker
  w58 <- spawn worker
  w59 <- spawn worker
  w60 <- spawn worker
  w61 <- spawn worker
  w62 <- spawn worker
  w63 <- spawn worker
  w64 <- spawn worker
  x1 <- send w1 10
  x2 <- send w2 10
  x3 <- send w3 10
  x4 <- send w4 10
  x5 <- send w5 10
  x6 <- send w6 10
  x7 <- send w7 10
  x8 <- send w8 10
  x9 <- send w9 10
  x10 <- send w10 10
  x11 <- send w11 10
  x12 <- send w12 10
  x13 <- send w13 10
  x14 <- send w14 10
  x15 <- send w15 10
  x16 <- send w16 10
  x17 <- send w17 10
  x18 <- send w18 10
  x19 <- send w19 10
  x20 <- send w20 10
  x21 <- send w21 10
  x22 <- send w22 10
  x23 <- send w23 10
  x24 <- send w24 10
  x25 <- send w25 10
  x26 <- send w26 10
  x27 <- send w27 10
  x28 <- send w28 10
  x29 <- send w29 10
  x30 <- send w30 10
  x31 <- send w31 10
  x32 <- send w32 10
  x33 <- send w33 10
  x34 <- send w34 10
  x35 <- send w35 10
  x36 <- send w36 10
  x37 <- send w37 10
  x38 <- send w38 10
  x39 <- send w39 10
  x40 <- send w40 10
  x41 <- send w41 10
  x42 <- send w42 10
  x43 <- send w43 10
  x44 <- send w44 10
  x45 <- send w45 10
  x46 <- send w46 10
  x47 <- send w47 10
  x48 <- send w48 10
  x49 <- send w49 10
  x50 <- send w50 10
  x51 <- send w51 10
  x52 <- send w52 10
  x53 <- send w53 10
  x54 <- send w54 10
  x55 <- send w55 10
  x56 <- send w56 10
  x57 <- send w57 10
  x58 <- send w58 10
  x59 <- send w59 10
  x60 <- send w60 10
  x61 <- send w61 10
  x62 <- send w62 10
  x63 <- send w63 10
  x64 <- send w64 10
  (r1, y1) <- recv x1
  (r2, y2) <- recv x2
  (r3, y3) <- recv x3
  (r4, y4) <- recv x4
  (r5, y5) <- recv x5
  (r6, y6) <- recv x6
  (r7, y7) <- recv x7
  (r8, y8) <- recv x8
  (r9, y9) <- recv x9
  (r10, y10) <- recv x10
  (r11, y11) <- recv x11
  (r12, y12) <- recv x12
  (r13, y13) <- recv x13
  (r14, y14) <- recv x14
  (r15, y15) <- recv x15
  (r16, y16) <- recv x16
  (r17, y17) <- recv x17
  (r18, y18) <- recv x18
  (r19, y19) <- recv x19
  (r20, y20) <- recv x20
  (r21, y21) <- recv x21
  (r22, y22) <- recv x22
  (r23, y23) <- recv x23
  (r24, y24) <- recv x24
  (r25, y25) <- recv x25
  (r26, y26) <- recv x26
  (r27, y27) <- recv x27
  (r28, y28) <- recv x28
  (r29, y29) <- recv x29
  (r30, y30) <- recv x30
  (r31, y31) <- recv x31
  (r32, y32) <- recv x32
  (r33, y33) <- recv x33
  (r34, y34) <- recv x34
  (r35, y35) <- recv x35
  (r36, y36) <- recv x36
  (r37, y37) <- recv x37
  (r38, y38) <- recv x38
  (r39, y39) <- recv x39
  (r40, y40) <- recv x40
  (r41, y41) <- recv x41
  (r42, y42) <- recv x42
  (r43, y43) <- recv x43
  (r44, y44) <- recv x44
  (r45, y45) <- recv x45
  (r46, y46) <- recv x46
  (r47, y47) <- recv x47
  (r48, y48) <- recv x48
  (r49, y49) <- recv x49
  (r50, y50) <- recv x50
  (r51, y51) <- recv x51
  (r52, y52) <- recv x52
  (r53, y53) <- recv x53
  (r54, y54) <- recv x54
  (r55, y55) <- recv x55
  (r56, y56) <- recv x56
  (r57, y57) <- recv x57
  (r58, y58) <- recv x58
  (r59, y59) <- recv x59
  (r60, y60) <- recv x60
  (r61, y61) <- recv x61
  (r62, y62) <- recv x62
  (r63, y63) <- recv x63
  (r64, y64) <- recv x64
  close y1
  close y2
  close y3
  close y4
  close y5
  close y6
  close y7
  close y8
  close y9
  close y10
  close y11
  close y12
  close y13
  close y14
  close y15
  close y16
  close y17
  close y18
  close y19
  close y20
  close y21
  close y22
  close y23
  close y24
  close y25
  close y26
  close y27
  close y28
  close y29
  close y30
  close y31
  close y32
  close y33
  close y34
  close y35
  close y36
  close y37
  close y38
  close y39
  close y40
  close y41
  close y42
  close y43
  close y44
  close y45
  close y46
  close y47
  close y48
  close y49
  close y50
  close y51
  close y52
  close y53
  close y54
  close y55
  close y56
  close y57
  close y58
  close y59
  close y60
  close y61
  close y62
  close y63
  close y64
  r1 + r2 + r3 + r4 + r5 + r6 + r7 + r8 + r9 + r10 + r11 + r12 + r13 + r14 + r15 + r16 + r17 + r18 + r19 + r20 + r21 + r22 + r23 + r24 + r25 + r26 + r27 + r28 + r29 + r30 + r31 + r32 + r33 + r34 + r35 + r36 + r37 + r38 + r39 + r40 + r41 + r42 + r43 + r44 + r45 + r46 + r47 + r48 + r49 + r50 + r51 + r52 + r53 + r54 + r55 + r56 + r57 + r58 + r59 + r60 + r61 + r62 + r63 + r64

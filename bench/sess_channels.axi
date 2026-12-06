-- Channel-bound session workload for the M:N scaling benchmark (scripts/session-scaling.sh):
-- 64 client/server pairs, each client drives 20 000 request/response rounds with its own server
-- (select + send + recv per round, a recursive protocol), and main sums what the clients report.
-- Almost no compute between channel ops: it measures the scheduler. 64 * (20000*20001/2 + 20000)
-- = 12801920000.
data Cmd = More (Ep End) | Closed (Ep End)

server :: Ep (Rec (Offer (More (Recv Int (Send Int Loop))) (Closed End))) %1 -> IO ()
server d = case offer d of
  More d2 -> do
    (n, d3) <- recv d2
    d4 <- send d3 (n + 1)
    server d4
  Closed d2 -> close d2

drive :: Ep (Rec (Select (More (Send Int (Recv Int Loop))) (Closed End))) %1 -> Int -> Int -> Ep (Send Int End) %1 -> IO ()
drive c m acc back =
  if m == 0
  then do
    c2 <- select Closed c
    close c2
    b2 <- send back acc
    close b2
  else do
    c2 <- select More c
    c3 <- send c2 m
    (r, c4) <- recv c3
    drive c4 (m - 1) (acc + r) back

client :: Ep (Recv Int (Send Int End)) %1 -> IO ()
client d = do
  (m, d2) <- recv d
  s <- spawn server
  drive s m 0 d2


main :: Int
main = bound $ do
  a1 <- spawn client
  a2 <- spawn client
  a3 <- spawn client
  a4 <- spawn client
  a5 <- spawn client
  a6 <- spawn client
  a7 <- spawn client
  a8 <- spawn client
  a9 <- spawn client
  a10 <- spawn client
  a11 <- spawn client
  a12 <- spawn client
  a13 <- spawn client
  a14 <- spawn client
  a15 <- spawn client
  a16 <- spawn client
  a17 <- spawn client
  a18 <- spawn client
  a19 <- spawn client
  a20 <- spawn client
  a21 <- spawn client
  a22 <- spawn client
  a23 <- spawn client
  a24 <- spawn client
  a25 <- spawn client
  a26 <- spawn client
  a27 <- spawn client
  a28 <- spawn client
  a29 <- spawn client
  a30 <- spawn client
  a31 <- spawn client
  a32 <- spawn client
  a33 <- spawn client
  a34 <- spawn client
  a35 <- spawn client
  a36 <- spawn client
  a37 <- spawn client
  a38 <- spawn client
  a39 <- spawn client
  a40 <- spawn client
  a41 <- spawn client
  a42 <- spawn client
  a43 <- spawn client
  a44 <- spawn client
  a45 <- spawn client
  a46 <- spawn client
  a47 <- spawn client
  a48 <- spawn client
  a49 <- spawn client
  a50 <- spawn client
  a51 <- spawn client
  a52 <- spawn client
  a53 <- spawn client
  a54 <- spawn client
  a55 <- spawn client
  a56 <- spawn client
  a57 <- spawn client
  a58 <- spawn client
  a59 <- spawn client
  a60 <- spawn client
  a61 <- spawn client
  a62 <- spawn client
  a63 <- spawn client
  a64 <- spawn client
  b1 <- send a1 20000
  b2 <- send a2 20000
  b3 <- send a3 20000
  b4 <- send a4 20000
  b5 <- send a5 20000
  b6 <- send a6 20000
  b7 <- send a7 20000
  b8 <- send a8 20000
  b9 <- send a9 20000
  b10 <- send a10 20000
  b11 <- send a11 20000
  b12 <- send a12 20000
  b13 <- send a13 20000
  b14 <- send a14 20000
  b15 <- send a15 20000
  b16 <- send a16 20000
  b17 <- send a17 20000
  b18 <- send a18 20000
  b19 <- send a19 20000
  b20 <- send a20 20000
  b21 <- send a21 20000
  b22 <- send a22 20000
  b23 <- send a23 20000
  b24 <- send a24 20000
  b25 <- send a25 20000
  b26 <- send a26 20000
  b27 <- send a27 20000
  b28 <- send a28 20000
  b29 <- send a29 20000
  b30 <- send a30 20000
  b31 <- send a31 20000
  b32 <- send a32 20000
  b33 <- send a33 20000
  b34 <- send a34 20000
  b35 <- send a35 20000
  b36 <- send a36 20000
  b37 <- send a37 20000
  b38 <- send a38 20000
  b39 <- send a39 20000
  b40 <- send a40 20000
  b41 <- send a41 20000
  b42 <- send a42 20000
  b43 <- send a43 20000
  b44 <- send a44 20000
  b45 <- send a45 20000
  b46 <- send a46 20000
  b47 <- send a47 20000
  b48 <- send a48 20000
  b49 <- send a49 20000
  b50 <- send a50 20000
  b51 <- send a51 20000
  b52 <- send a52 20000
  b53 <- send a53 20000
  b54 <- send a54 20000
  b55 <- send a55 20000
  b56 <- send a56 20000
  b57 <- send a57 20000
  b58 <- send a58 20000
  b59 <- send a59 20000
  b60 <- send a60 20000
  b61 <- send a61 20000
  b62 <- send a62 20000
  b63 <- send a63 20000
  b64 <- send a64 20000
  (r1, c1) <- recv b1
  (r2, c2) <- recv b2
  (r3, c3) <- recv b3
  (r4, c4) <- recv b4
  (r5, c5) <- recv b5
  (r6, c6) <- recv b6
  (r7, c7) <- recv b7
  (r8, c8) <- recv b8
  (r9, c9) <- recv b9
  (r10, c10) <- recv b10
  (r11, c11) <- recv b11
  (r12, c12) <- recv b12
  (r13, c13) <- recv b13
  (r14, c14) <- recv b14
  (r15, c15) <- recv b15
  (r16, c16) <- recv b16
  (r17, c17) <- recv b17
  (r18, c18) <- recv b18
  (r19, c19) <- recv b19
  (r20, c20) <- recv b20
  (r21, c21) <- recv b21
  (r22, c22) <- recv b22
  (r23, c23) <- recv b23
  (r24, c24) <- recv b24
  (r25, c25) <- recv b25
  (r26, c26) <- recv b26
  (r27, c27) <- recv b27
  (r28, c28) <- recv b28
  (r29, c29) <- recv b29
  (r30, c30) <- recv b30
  (r31, c31) <- recv b31
  (r32, c32) <- recv b32
  (r33, c33) <- recv b33
  (r34, c34) <- recv b34
  (r35, c35) <- recv b35
  (r36, c36) <- recv b36
  (r37, c37) <- recv b37
  (r38, c38) <- recv b38
  (r39, c39) <- recv b39
  (r40, c40) <- recv b40
  (r41, c41) <- recv b41
  (r42, c42) <- recv b42
  (r43, c43) <- recv b43
  (r44, c44) <- recv b44
  (r45, c45) <- recv b45
  (r46, c46) <- recv b46
  (r47, c47) <- recv b47
  (r48, c48) <- recv b48
  (r49, c49) <- recv b49
  (r50, c50) <- recv b50
  (r51, c51) <- recv b51
  (r52, c52) <- recv b52
  (r53, c53) <- recv b53
  (r54, c54) <- recv b54
  (r55, c55) <- recv b55
  (r56, c56) <- recv b56
  (r57, c57) <- recv b57
  (r58, c58) <- recv b58
  (r59, c59) <- recv b59
  (r60, c60) <- recv b60
  (r61, c61) <- recv b61
  (r62, c62) <- recv b62
  (r63, c63) <- recv b63
  (r64, c64) <- recv b64
  close c1
  close c2
  close c3
  close c4
  close c5
  close c6
  close c7
  close c8
  close c9
  close c10
  close c11
  close c12
  close c13
  close c14
  close c15
  close c16
  close c17
  close c18
  close c19
  close c20
  close c21
  close c22
  close c23
  close c24
  close c25
  close c26
  close c27
  close c28
  close c29
  close c30
  close c31
  close c32
  close c33
  close c34
  close c35
  close c36
  close c37
  close c38
  close c39
  close c40
  close c41
  close c42
  close c43
  close c44
  close c45
  close c46
  close c47
  close c48
  close c49
  close c50
  close c51
  close c52
  close c53
  close c54
  close c55
  close c56
  close c57
  close c58
  close c59
  close c60
  close c61
  close c62
  close c63
  close c64
  r1 + r2 + r3 + r4 + r5 + r6 + r7 + r8 + r9 + r10 + r11 + r12 + r13 + r14 + r15 + r16 + r17 + r18 + r19 + r20 + r21 + r22 + r23 + r24 + r25 + r26 + r27 + r28 + r29 + r30 + r31 + r32 + r33 + r34 + r35 + r36 + r37 + r38 + r39 + r40 + r41 + r42 + r43 + r44 + r45 + r46 + r47 + r48 + r49 + r50 + r51 + r52 + r53 + r54 + r55 + r56 + r57 + r58 + r59 + r60 + r61 + r62 + r63 + r64

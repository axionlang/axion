







































              drop _t18 : String
              let _d1000000 = putStrLn _t18  ; Δ{_t18}
              let _t15 = con V2 20 12  ; Δ{} · makes V2
              let _t16 = con V2 5 4  ; Δ{_t15} · makes V2
              let _t17 = call /$V2$own0_1 _t15 _t16  ; Δ{_t15 _t16} · moves{_t15 _t16} · makes V2
              let _t18 = call showV$own0 _t17  ; Δ{_t17} · moves{_t17} · makes String
              ret _d1000000  ; Δ{}
            _ ->
          drop _t13 : String
          drop b
          drop b
          drop b
          drop b
          drop b
          drop b
          drop b
          drop b
          let _t0 = * ax bx  ; Δ{}
          let _t0 = * ax bx  ; Δ{}
          let _t0 = * ax bx  ; Δ{}
          let _t0 = * ax bx  ; Δ{}
          let _t0 = + ax bx  ; Δ{}
          let _t0 = + ax bx  ; Δ{}
          let _t0 = + ax bx  ; Δ{}
          let _t0 = + ax bx  ; Δ{}
          let _t0 = - ax bx  ; Δ{}
          let _t0 = - ax bx  ; Δ{}
          let _t0 = - ax bx  ; Δ{}
          let _t0 = - ax bx  ; Δ{}
          let _t0 = div ax bx  ; Δ{}
          let _t0 = div ax bx  ; Δ{}
          let _t0 = div ax bx  ; Δ{}
          let _t0 = div ax bx  ; Δ{}
          let _t1 = * ay by  ; Δ{}
          let _t1 = * ay by  ; Δ{}
          let _t1 = * ay by  ; Δ{}
          let _t1 = * ay by  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t1 = - ay by  ; Δ{}
          let _t1 = - ay by  ; Δ{}
          let _t1 = - ay by  ; Δ{}
          let _t1 = - ay by  ; Δ{}
          let _t1 = div ay by  ; Δ{}
          let _t1 = div ay by  ; Δ{}
          let _t1 = div ay by  ; Δ{}
          let _t1 = div ay by  ; Δ{}
          let _t10 = con V2 2 3  ; Δ{} · makes V2
          let _t11 = con V2 3 4  ; Δ{_t10} · makes V2
          let _t12 = call *$V2$own0_1 _t10 _t11  ; Δ{_t10 _t11} · moves{_t10 _t11} · makes V2
          let _t13 = call showV$own0 _t12  ; Δ{_t12} · moves{_t12} · makes String
          let _t14 = putStrLn _t13  ; Δ{_t13}
          ret case _t14 of
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
          ret con V2 _t0 _t1  ; Δ{} · makes V2
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        V2 bx by ->
        _ ->
      drop _t8 : String
      drop a
      drop a
      drop a
      drop a
      drop a
      drop a
      drop a
      drop a
      drop v
      let _t5 = con V2 10 9  ; Δ{} · makes V2
      let _t6 = con V2 3 4  ; Δ{_t5} · makes V2
      let _t7 = call -$V2$own0_1 _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes V2
      let _t8 = call showV$own0 _t7  ; Δ{_t7} · moves{_t7} · makes String
      let _t9 = putStrLn _t8  ; Δ{_t8}
      ret case _t9 of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret x  ; Δ{}
      ret y  ; Δ{}
      ret y  ; Δ{}
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 ax ay ->
    V2 x y ->
    V2 x y ->
    V2 x y ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  drop _t1 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t4 : String
  drop _t4 : String
  else
  let _d1000000 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call fstV v  ; Δ{}
  let _t0 = call fstV v  ; Δ{}
  let _t0 = con V2 1 2  ; Δ{} · makes V2
  let _t1 = con V2 3 4  ; Δ{_t0} · makes V2
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = call +$V2$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes V2
  let _t2 = call sndV v  ; Δ{_t1}
  let _t2 = call sndV$own0 v  ; Δ{_t1}
  let _t3 = call showV$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  let _t3 = showInt _t2  ; Δ{_t1} · makes String
  let _t3 = showInt _t2  ; Δ{_t1} · makes String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let _t4 = rtcall axion_strcat " " _t3  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat " " _t3  ; Δ{_t1 _t3} · makes String
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call addV a b  ; Δ{} · makes V2
  ret call addV$own0 a b  ; Δ{} · makes V2
  ret call addV$own0_1 a b  ; Δ{} · makes V2
  ret call addV$own1 a b  ; Δ{} · makes V2
  ret call divV a b  ; Δ{} · makes V2
  ret call divV$own0 a b  ; Δ{} · makes V2
  ret call divV$own0_1 a b  ; Δ{} · makes V2
  ret call divV$own1 a b  ; Δ{} · makes V2
  ret call mulV a b  ; Δ{} · makes V2
  ret call mulV$own0 a b  ; Δ{} · makes V2
  ret call mulV$own0_1 a b  ; Δ{} · makes V2
  ret call mulV$own1 a b  ; Δ{} · makes V2
  ret call subV a b  ; Δ{} · makes V2
  ret call subV$own0 a b  ; Δ{} · makes V2
  ret call subV$own0_1 a b  ; Δ{} · makes V2
  ret call subV$own1 a b  ; Δ{} · makes V2
  ret case _t4 of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case v of
  ret case v of
  ret case v of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
*$V2 a b  =
*$V2$own0 a b  =
*$V2$own0_1 a b  =
*$V2$own1 a b  =
+$V2 a b  =
+$V2$own0 a b  =
+$V2$own0_1 a b  =
+$V2$own1 a b  =
-$V2 a b  =
-$V2$own0 a b  =
-$V2$own0_1 a b  =
-$V2$own1 a b  =
/$V2 a b  =
/$V2$own0 a b  =
/$V2$own0_1 a b  =
/$V2$own1 a b  =
addV a b  =
addV$own0 a b  =
addV$own0_1 a b  =
addV$own1 a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
divV a b  =
divV$own0 a b  =
divV$own0_1 a b  =
divV$own1 a b  =
fstV v  =
main  =
mulV a b  =
mulV$own0 a b  =
mulV$own0_1 a b  =
mulV$own1 a b  =
showV v  =
showV$own0 v  =
sndV v  =
sndV$own0 v  =
subV a b  =
subV$own0 a b  =
subV$own0_1 a b  =
subV$own1 a b  =













                  drop _t19 : String
                  let _d1000000 = putStrLn _t19  ; Δ{_t19}
                  let _t18 = call pick 5 5  ; Δ{}
                  let _t19 = showInt _t18  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t16 : String
              let _t15 = call pick 0 9  ; Δ{}
              let _t16 = showInt _t15  ; Δ{} · makes String
              let _t17 = putStrLn _t16  ; Δ{_t16}
              ret case _t17 of
            _ ->
          drop _t13 : String
          drop b
          drop b
          let _t0 = + ax bx  ; Δ{}
          let _t0 = + ax bx  ; Δ{}
          let _t0 = + ax bx  ; Δ{}
          let _t0 = + ax bx  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t1 = + ay by  ; Δ{}
          let _t12 = call pick 0 0  ; Δ{}
          let _t13 = showInt _t12  ; Δ{} · makes String
          let _t14 = putStrLn _t13  ; Δ{_t13}
          ret 10  ; Δ{}
          ret 11  ; Δ{}
          ret case _t14 of
          ret con C _t0 _t1  ; Δ{} · makes C
          ret con C _t0 _t1  ; Δ{} · makes C
          ret con C _t0 _t1  ; Δ{} · makes C
          ret con C _t0 _t1  ; Δ{} · makes C
        0 ->
        C bx by ->
        C bx by ->
        C bx by ->
        C bx by ->
        _ ->
        _ ->
      drop _t10 : String
      drop a
      drop a
      drop c
      drop c
      let _t10 = showInt _t9  ; Δ{} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10}
      let _t6 = con C 1 2  ; Δ{} · makes C
      let _t7 = con C 3 4  ; Δ{_t6} · makes C
      let _t8 = call add$own0_1 _t6 _t7  ; Δ{_t6 _t7} · moves{_t6 _t7} · makes C
      let _t9 = call sndC$own0 _t8  ; Δ{_t8} · moves{_t8}
      ret 12  ; Δ{}
      ret case _t11 of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret x  ; Δ{}
      ret x  ; Δ{}
      ret y  ; Δ{}
      ret y  ; Δ{}
    0 ->
    C ax ay ->
    C ax ay ->
    C ax ay ->
    C ax ay ->
    C x y ->
    C x y ->
    C x y ->
    C x y ->
    _ ->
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
  drop _t4 : String
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con C 1 2  ; Δ{} · makes C
  let _t1 = con C 3 4  ; Δ{_t0} · makes C
  let _t2 = call add$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes C
  let _t3 = call fstC$own0 _t2  ; Δ{_t2} · moves{_t2}
  let _t4 = showInt _t3  ; Δ{} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4}
  ret case _t5 of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case c of
  ret case c of
  ret case c of
  ret case c of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
add a b  =
add$own0 a b  =
add$own0_1 a b  =
add$own1 a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
fstC c  =
fstC$own0 c  =
main  =
pick a b  =
sndC c  =
sndC$own0 c  =

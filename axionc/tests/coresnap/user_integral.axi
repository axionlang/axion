




















              drop _t16 : String
              let _d1000000 = putStrLn _t16  ; Δ{_t16}
              let _t12 = con M 17  ; Δ{} · makes M
              let _t13 = con M 5  ; Δ{_t12} · makes M
              let _t14 = call mod$M$own0_1 _t12 _t13  ; Δ{_t12 _t13} · moves{_t12 _t13} · makes M
              let _t15 = call unM$own0 _t14  ; Δ{_t14} · moves{_t14}
              let _t16 = showInt _t15  ; Δ{} · makes String
              ret _d1000000  ; Δ{}
            _ ->
          drop _t10 : String
          let _t10 = showInt _t9  ; Δ{} · makes String
          let _t11 = putStrLn _t10  ; Δ{_t10}
          let _t6 = con M 17  ; Δ{} · makes M
          let _t7 = con M 5  ; Δ{_t6} · makes M
          let _t8 = call div$M$own0_1 _t6 _t7  ; Δ{_t6 _t7} · moves{_t6 _t7} · makes M
          let _t9 = call unM$own0 _t8  ; Δ{_t8} · moves{_t8}
          ret case _t11 of
        _ ->
      drop _t4 : String
      drop m
      let _t3 = mod 17 5  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret case _t5 of
      ret n  ; Δ{}
      ret n  ; Δ{}
    M n ->
    M n ->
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
  drop _t1 : String
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call unM a  ; Δ{}
  let _t0 = call unM a  ; Δ{}
  let _t0 = call unM a  ; Δ{}
  let _t0 = call unM a  ; Δ{}
  let _t0 = call unM$own0 a  ; Δ{}
  let _t0 = call unM$own0 a  ; Δ{}
  let _t0 = call unM$own0 a  ; Δ{}
  let _t0 = call unM$own0 a  ; Δ{}
  let _t0 = div 17 5  ; Δ{}
  let _t1 = call unM b  ; Δ{}
  let _t1 = call unM b  ; Δ{}
  let _t1 = call unM b  ; Δ{}
  let _t1 = call unM b  ; Δ{}
  let _t1 = call unM$own0 b  ; Δ{}
  let _t1 = call unM$own0 b  ; Δ{}
  let _t1 = call unM$own0 b  ; Δ{}
  let _t1 = call unM$own0 b  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = div _t0 _t1  ; Δ{}
  let _t2 = div _t0 _t1  ; Δ{}
  let _t2 = div _t0 _t1  ; Δ{}
  let _t2 = div _t0 _t1  ; Δ{}
  let _t2 = mod _t0 _t1  ; Δ{}
  let _t2 = mod _t0 _t1  ; Δ{}
  let _t2 = mod _t0 _t1  ; Δ{}
  let _t2 = mod _t0 _t1  ; Δ{}
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret call divM a b  ; Δ{} · makes M
  ret call divM$own0 a b  ; Δ{} · makes M
  ret call divM$own0_1 a b  ; Δ{} · makes M
  ret call divM$own1 a b  ; Δ{} · makes M
  ret call modM a b  ; Δ{} · makes M
  ret call modM$own0 a b  ; Δ{} · makes M
  ret call modM$own0_1 a b  ; Δ{} · makes M
  ret call modM$own1 a b  ; Δ{} · makes M
  ret case _t2 of
  ret case m of
  ret case m of
  ret con M _t2  ; Δ{} · makes M
  ret con M _t2  ; Δ{} · makes M
  ret con M _t2  ; Δ{} · makes M
  ret con M _t2  ; Δ{} · makes M
  ret con M _t2  ; Δ{} · makes M
  ret con M _t2  ; Δ{} · makes M
  ret con M _t2  ; Δ{} · makes M
  ret con M _t2  ; Δ{} · makes M
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
div$M a b  =
div$M$own0 a b  =
div$M$own0_1 a b  =
div$M$own1 a b  =
divM a b  =
divM$own0 a b  =
divM$own0_1 a b  =
divM$own1 a b  =
main  =
mod$M a b  =
mod$M$own0 a b  =
mod$M$own0_1 a b  =
mod$M$own1 a b  =
modM a b  =
modM$own0 a b  =
modM$own0_1 a b  =
modM$own1 a b  =
unM m  =
unM$own0 m  =

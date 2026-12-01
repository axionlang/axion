








              drop _t19 : String
              let _d1000000 = putStrLn _t19  ; Δ{_t19}
              let _t18 = call wrap 30 12  ; Δ{}
              let _t19 = call show$Int _t18  ; Δ{} · makes String
              ret _d1000000  ; Δ{}
            _ ->
          drop _t12 : Clock
          drop _t13 : Clock
          drop _t14 : Clock
          drop _t16 : String
          let _t0 = div x y  ; Δ{}
          let _t0 = mod x y  ; Δ{}
          let _t12 = con Clock 30  ; Δ{} · makes Clock
          let _t13 = con Clock 12  ; Δ{_t12} · makes Clock
          let _t14 = call wrap$Clock _t12 _t13  ; Δ{_t12 _t13} · makes Clock
          let _t15 = call val _t14  ; Δ{_t14}
          let _t16 = call show$Int _t15  ; Δ{} · makes String
          let _t17 = putStrLn _t16  ; Δ{_t16}
          ret case _t17 of
          ret con Clock _t0  ; Δ{} · makes Clock
          ret con Clock _t0  ; Δ{} · makes Clock
        Clock y ->
        Clock y ->
        _ ->
      drop _t10 : String
      drop _t6 : Clock
      drop _t7 : Clock
      drop _t8 : Clock
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _t10 = call show$Int _t9  ; Δ{} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10}
      let _t6 = con Clock 27  ; Δ{} · makes Clock
      let _t7 = con Clock 12  ; Δ{_t6} · makes Clock
      let _t8 = call div$Clock _t6 _t7  ; Δ{_t6 _t7} · makes Clock
      let _t9 = call val _t8  ; Δ{_t8}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t11 of
      ret case b of
      ret case b of
      ret n  ; Δ{}
    Clock n ->
    Clock x ->
    Clock x ->
    _ ->
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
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
  drop _t0 : Clock
  drop _t1 : Clock
  drop _t2 : Clock
  drop _t4 : String
  else
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _t0 = con Clock 27  ; Δ{} · makes Clock
  let _t1 = con Clock 12  ; Δ{_t0} · makes Clock
  let _t2 = call mod$Clock _t0 _t1  ; Δ{_t0 _t1} · makes Clock
  let _t3 = call val _t2  ; Δ{_t2}
  let _t4 = call show$Int _t3  ; Δ{} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4}
  ret 0  ; Δ{}
  ret call mod$Clock x n  ; Δ{} · makes Clock
  ret case _t5 of
  ret case a of
  ret case a of
  ret case c of
  ret mod x n  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
div$Clock a b  =
main  =
mod$Clock a b  =
show$Int x  =
val c  =
wrap x n  =
wrap$Clock x n  =

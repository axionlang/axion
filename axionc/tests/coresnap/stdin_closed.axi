





              drop _t10 : String
              let _d1000000 = putStrLn _t10  ; Δ{_t10}
              let _t10 = call show$Int _t9  ; Δ{} · makes String
              let _t9 = rtcall axion_stdin_closed 0  ; Δ{}
              ret _d1000000  ; Δ{}
            _ ->
          drop _t7 : String
          let _t6 = call ticks 5  ; Δ{}
          let _t7 = call show$Int _t6  ; Δ{} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
        let _t7 = + n 1  ; Δ{}
        ret call waitClosed _t7  ; Δ{}
        ret n  ; Δ{}
      drop _t4 : String
      else
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _t3 = call waitClosed 0  ; Δ{}
      let _t4 = + n 1  ; Δ{}
      let _t4 = - k 1  ; Δ{}
      let _t4 = call show$Int _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      let _t5 = rtcall axion_stdin_closed 0  ; Δ{}
      let _t6 = == _t5 1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret call ticks _t4  ; Δ{}
      ret call waitClosed _t4  ; Δ{}
      ret case _t5 of
      ret if _t6 then
    _ ->
    drop _t1 : String
    drop _t1 : String
    else
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = rtcall axion_read_key_timeout 100  ; Δ{} · makes String
    let _t1 = rtcall axion_read_key_timeout 100  ; Δ{} · makes String
    let _t2 = rtcall axion_str_len _t1  ; Δ{_t1}
    let _t2 = rtcall axion_str_len _t1  ; Δ{_t1}
    let _t3 = > _t2 0  ; Δ{}
    let _t3 = > _t2 0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret if _t3 then
    ret if _t3 then
    ret n  ; Δ{}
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
  else
  else
  else
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _t0 = == k 0  ; Δ{}
  let _t0 = > n 50  ; Δ{}
  let _t0 = rtcall axion_stdin_closed 0  ; Δ{}
  let _t1 = call show$Int _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret 0  ; Δ{}
  ret case _t2 of
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
show$Int x  =
ticks k  =
waitClosed n  =

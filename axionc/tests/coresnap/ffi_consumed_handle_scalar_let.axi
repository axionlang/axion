



      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  drop _t2 : String
  else
  let _d1000000 = putStrLn _t2  ; Δ{_t2}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = ffi close h [o]  ; Δ{}
  let _t0 = ffi dup 1  ; Δ{}
  let _t1 = call finish _t0  ; Δ{}
  let _t2 = showInt _t1  ; Δ{} · makes String
  let c = + _t0 1  ; Δ{}
  ret * c 2  ; Δ{}
  ret _d1000000  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
finish h  =
main  =

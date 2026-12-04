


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
  drop _t0 : Array
  drop _t2 : Array
  drop _t3 : Array
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = rtcall axion_array_iota 10  ; Δ{} · makes Array
  let _t1 = rtcall axion_array_sum _t0  ; Δ{_t0}
  let _t2 = rtcall axion_array_iota 10  ; Δ{} · makes Array
  let _t3 = rtcall axion_array_iota 10  ; Δ{_t2} · makes Array
  let _t4 = rtcall axion_array_dot _t2 _t3  ; Δ{_t2 _t3}
  ret + _t1 _t4  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =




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
  drop _t0 : I8Array
  drop _t3 : I8Array
  drop _t4 : Array
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = rtcall axion_i8_iota 10  ; Δ{} · makes I8Array
  let _t1 = rtcall axion_i8_sum _t0  ; Δ{_t0}
  let _t2 = * _t1 100  ; Δ{}
  let _t3 = rtcall axion_i8_iota 10  ; Δ{} · makes I8Array
  let _t4 = rtcall axion_array_iota 10  ; Δ{_t3} · makes Array
  let _t5 = rtcall axion_i8_dot _t3 _t4  ; Δ{_t3 _t4}
  ret + _t2 _t5  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

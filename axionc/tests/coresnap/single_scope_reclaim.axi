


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
  drop a : I8Array
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = rtcall axion_i8_iota 20  ; Δ{} · makes I8Array
  let _t1 = rtcall axion_i8_get a 0  ; Δ{a}
  let _t2 = rtcall axion_i8_get a 3  ; Δ{a}
  let _t3 = + _t1 _t2  ; Δ{a}
  let _t4 = rtcall axion_i8_len a  ; Δ{a}
  let a = rtcall axion_i8_set _t0 0 5  ; Δ{_t0} · moves{_t0} · makes I8Array
  ret + _t3 _t4  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

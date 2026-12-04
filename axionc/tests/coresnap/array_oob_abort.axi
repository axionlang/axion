


    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop _t1 : Array
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = newArray 5 0  ; Δ{} · makes Array
  let _t1 = rtcall axion_array_set _t0 0 10  ; Δ{_t0} · moves{_t0} · makes Array
  let _t2 = rtcall axion_array_get _t1 10  ; Δ{_t1}
  ret _t2  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

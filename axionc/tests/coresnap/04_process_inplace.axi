





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop p : Process skip{0 1 3}
  else
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = field ticks p  ; Δ{}
  let _t1 = + _t0 1  ; Δ{}
  let p' = update p { status = "Running"}  ; Δ{} · makes heap
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret if _dd1 then
  ret p'  ; Δ{p p'} · moves{p'}
  ret rtcall axion_array_free _p  ; Δ{}
  ret update! p { ticks = _t1}  ; Δ{} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Process _p  =
axion_drop_Process_skip_0_1_3 _p  =
tick p  =
updateKernel p  =

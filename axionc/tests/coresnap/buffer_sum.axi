


    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let b = rtcall axion_buf_new 100  ; Δ{} · makes Buffer
  let b1 = rtcall axion_buf_iota b  ; Δ{b} · moves{b} · makes Buffer
  let done = rtcall axion_buf_free b1  ; Δ{b1} · moves{b1}
  let s = rtcall axion_buf_sum b1  ; Δ{b1}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret s  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

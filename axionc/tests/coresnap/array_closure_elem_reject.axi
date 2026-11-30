





      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  else
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let a = call fill$Closure 2 _t0  ; Δ{_t0} · makes Array
  ret + x 1  ; Δ{}
  ret 0  ; Δ{}
  ret call getArray a 0 41  ; Δ{a} · moves{a}
  ret newArray n x  ; Δ{} · makes Array
  ret newArray n x  ; Δ{} · makes Array
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
fill n x  =
fill$Closure n x  =
lam$0 [env ]x  =
main  =

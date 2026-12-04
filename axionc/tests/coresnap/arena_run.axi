





      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _t1 = - _p1 1  ; Δ{}
    let _t2 = call allocN _p0 _t1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let c = allocateCell _p0  ; Δ{}
    let u = call useCell c  ; Δ{}
    ret + 1 _t2  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  else
  else
  let _d1000000 = withArena _t0  ; Δ{_t0}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = == _p1 0  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call allocN a 100  ; Δ{}
  ret if _dd2 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
allocN _p0 _p1  =
axion_drop_Array _p  =
axion_drop_List _p  =
lam$0 [env ]a  =
main  =
useCell c  =

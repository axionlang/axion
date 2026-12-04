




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
  drop b : Box
  else
  let _d1000000 = field val b  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = call make 42  ; Δ{} · makes Box
  ret _d1000000  ; Δ{}
  ret call take _t0  ; Δ{_t0} · moves{_t0}
  ret if _dd2 then
  ret record Box { val = n}  ; Δ{} · makes Box
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
make n  =
take b  =

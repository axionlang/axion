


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
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = &prod$step  ; Δ{}
  let _t1 = &relay$step  ; Δ{}
  let _t2 = &cons$step  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_pipe3 _t0 32 16 _t1 56 16 24 _t2 40 16  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

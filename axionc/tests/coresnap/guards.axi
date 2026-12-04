



      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret - 0 1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _t0 = == n 0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret if _dd1 then
    ret if _t0 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = - 0 7  ; Δ{}
  let _t1 = > n 0  ; Δ{}
  let _t1 = call sign _t0  ; Δ{}
  let _t2 = call sign 5  ; Δ{}
  let _t3 = + _t1 _t2  ; Δ{}
  let _t4 = call sign 0  ; Δ{}
  ret + _t3 _t4  ; Δ{}
  ret if _dd2 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
sign n  =

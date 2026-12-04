




      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _t1 = - x 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret call f$go m _t1  ; Δ{}
    ret if _dd1 then
    ret m  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = == x 0  ; Δ{}
  let _t0 = call f 3 99  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  ret _d1000000  ; Δ{}
  ret call f$go m a  ; Δ{}
  ret if _dd2 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
f a m  =
f$go m x  =
main  =

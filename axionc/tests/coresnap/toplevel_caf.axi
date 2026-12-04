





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
  drop _t1 : String
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = call answer  ; Δ{}
  let _t0 = call base  ; Δ{}
  let _t1 = call bonus  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  ret + _t0 _t1  ; Δ{}
  ret 2  ; Δ{}
  ret 40  ; Δ{}
  ret _d1000000  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
answer  =
axion_drop_Array _p  =
axion_drop_List _p  =
base  =
bonus  =
main  =

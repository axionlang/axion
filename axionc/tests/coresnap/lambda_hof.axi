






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
  drop _t2 : String
  else
  let _d1000000 = putStrLn _t2  ; Δ{_t2}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = call apply$$hoflam10 20  ; Δ{}
  let _t1 = call add _t0 21  ; Δ{}
  let _t2 = call show$Int _t1  ; Δ{} · makes String
  ret + n 1  ; Δ{}
  ret + x y  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call hoflam10 x  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
add x y  =
apply$$hoflam10 x  =
axion_drop_Array _p  =
axion_drop_List _p  =
hoflam10 n  =
main  =
show$Int x  =

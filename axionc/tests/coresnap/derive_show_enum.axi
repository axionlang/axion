



      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret "Blue"  ; Δ{}
      ret "Green"  ; Δ{}
      ret "Red"  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    Blue ->
    Green ->
    Red ->
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = con Green  ; Δ{}
  let _t1 = call show$Color _t0  ; Δ{} · makes String
  ret _d1000000  ; Δ{}
  ret case x of
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
show$Color x  =

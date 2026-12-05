






      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop x
      drop x
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1 a0} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{} · makes String
      let _t1 = call showArg$Color a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$Color a0  ; Δ{_t0} · makes String
      ret "Blue"  ; Δ{}
      ret "Green"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "Red"  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 a0} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    Blue ->
    Green ->
    None ->
    None ->
    Red ->
    Some a0 ->
    Some a0 ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t2 : String
  else
  else
  let _d1000000 = putStrLn _t2  ; Δ{_t2}
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Green  ; Δ{}
  let _t1 = con Some _t0  ; Δ{} · makes Option$Color
  let _t2 = call show$Option$Color$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret _d1000000  ; Δ{}
  ret case x of
  ret case x of
  ret case x of
  ret if _dd0 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Option$Color _p  =
main  =
show$Option$Color x  =
show$Option$Color$own0 x  =
showArg$Color x  =

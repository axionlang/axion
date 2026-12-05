



















      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t8 : String
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      let _d1000000 = putStrLn _t8  ; Δ{_t8}
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3 a0} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Some" " "  ; Δ{} · makes String
      let _t1 = call showArg$Bool a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$Bool a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Option$Bool a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Option$Bool$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Option$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Option$Int$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Option$Option$Bool a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Option$Option$Bool$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1 a0} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2 a0} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t4 = < 5 6  ; Δ{}
      let _t5 = con Some _t4  ; Δ{} · makes Option$Bool
      let _t6 = con Some _t5  ; Δ{_t5} · moves{_t5} · makes Option$Option$Bool
      let _t7 = con Some _t6  ; Δ{_t6} · moves{_t6} · makes Option$Option$Option$Bool
      let _t8 = call show$Option$Option$Option$Bool$own0 _t7  ; Δ{_t7} · moves{_t7} · makes String
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret "None"  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 a0} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{}
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_Option$Bool _dd0  ; Δ{}
    ret call axion_drop_Option$Int _dd0  ; Δ{}
    ret call axion_drop_Option$Option$Bool _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t2 : String
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Some 3  ; Δ{} · makes Option$Int
  let _t1 = con Some _t0  ; Δ{_t0} · moves{_t0} · makes Option$Option$Int
  let _t2 = call show$Option$Option$Int$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2}
  ret case _t3 of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret if _dd0 then
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Option$Bool _p  =
axion_drop_Option$Int _p  =
axion_drop_Option$Option$Bool _p  =
axion_drop_Option$Option$Int _p  =
axion_drop_Option$Option$Option$Bool _p  =
main  =
show$Option$Option$Int x  =
show$Option$Option$Int$own0 x  =
show$Option$Option$Option$Bool x  =
show$Option$Option$Option$Bool$own0 x  =
showArg$Bool x  =
showArg$Int x  =
showArg$Option$Bool x  =
showArg$Option$Bool$own0 x  =
showArg$Option$Int x  =
showArg$Option$Int$own0 x  =
showArg$Option$Option$Bool x  =
showArg$Option$Option$Bool$own0 x  =

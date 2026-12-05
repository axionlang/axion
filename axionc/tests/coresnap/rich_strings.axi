








      ret 0  ; Δ{}
      ret 1  ; Δ{}
    Cons y ys ->
    Nil ->
    drop _t1 : String
    drop _t1 : String
    drop xs : List$String
    drop xs : List$String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t3 : String
  drop _t7 : String
  drop _t8 : String
  drop _t9 : String
  drop xs : List$String
  else
  else
  else
  else
  let _d1000000 = putStr _t9  ; Δ{_t9}
  let _d1000000 = rtcall axion_str_join " " xs  ; Δ{} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t1 = con Cons "Axion" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t2 = con Cons "Hello" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = call unwords$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  let _t4 = con Nil  ; Δ{_t3} · makes List$String
  let _t5 = con Cons "line 2" _t4  ; Δ{_t3 _t4} · moves{_t4} · makes List$String
  let _t6 = con Cons "line 1" _t5  ; Δ{_t3 _t5} · moves{_t5} · makes List$String
  let _t7 = call unlines$own0 _t6  ; Δ{_t3 _t6} · moves{_t6} · makes String
  let _t8 = rtcall axion_strcat "!\n" _t7  ; Δ{_t3 _t7} · makes String
  let _t9 = rtcall axion_strcat _t3 _t8  ; Δ{_t3 _t8} · makes String
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join " " xs  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
main  =
null xs  =
unlines xs  =
unlines$own0 xs  =
unwords xs  =
unwords$own0 xs  =

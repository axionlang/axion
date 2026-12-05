





      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t5 : String
      drop _t5 : String
      drop _t6 : String
      drop _t6 : String
      drop x
      drop x
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000001 = rtcall axion_strcat _t5 _t6  ; Δ{_t5 _t6} · makes String
      let _d1000001 = rtcall axion_strcat _t5 _t6  ; Δ{_t5 _t6} · makes String
      let _t0 = rtcall axion_strcat "Circle" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Circle" " "  ; Δ{} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t2 = rtcall axion_strcat "Rect" " "  ; Δ{} · makes String
      let _t2 = rtcall axion_strcat "Rect" " "  ; Δ{} · makes String
      let _t3 = call showArg$Int a0$1  ; Δ{_t2} · makes String
      let _t3 = call showArg$Int a0$1  ; Δ{_t2} · makes String
      let _t4 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3} · makes String
      let _t4 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3} · makes String
      let _t5 = rtcall axion_strcat _t4 " "  ; Δ{_t4} · makes String
      let _t5 = rtcall axion_strcat _t4 " "  ; Δ{_t4} · makes String
      let _t6 = call showArg$Int a1  ; Δ{_t5} · makes String
      let _t6 = call showArg$Int a1  ; Δ{_t5} · makes String
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    Circle a0 ->
    Circle a0 ->
    Rect a0$1 a1 ->
    Rect a0$1 a1 ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Rect 2 3  ; Δ{} · makes Shape
  let _t1 = call show$Shape$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret _d1000000  ; Δ{}
  ret case x of
  ret case x of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
show$Shape x  =
show$Shape$own0 x  =
showArg$Int x  =

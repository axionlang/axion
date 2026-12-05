





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop _t1 : Point
  drop _t3 : String
  drop p : Point skip{1}
  else
  let _d1000000 = putStrLn _t3  ; Δ{_t3}
  let _d1000000 = update p { x = 99}  ; Δ{} · makes heap
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = record Point { x = 1 y = 2}  ; Δ{} · makes Point
  let _t1 = call shiftX$own0 _t0  ; Δ{_t0} · moves{_t0} · makes Point
  let _t2 = field x _t1  ; Δ{_t1}
  let _t3 = call show$Int _t2  ; Δ{} · makes String
  ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret update p { x = 99}  ; Δ{} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
shiftX p  =
shiftX$own0 p  =
show$Int x  =

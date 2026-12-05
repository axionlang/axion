





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop p : Point
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call sumP$own0 p0  ; Δ{p0 p1} · moves{p0}
  let _t0 = field x p  ; Δ{}
  let _t0 = field x p  ; Δ{}
  let _t1 = call sumP$own0 p1  ; Δ{p1} · moves{p1}
  let _t1 = field y p  ; Δ{}
  let _t1 = field y p  ; Δ{}
  let p0 = record Point { x = 1 y = 2}  ; Δ{} · makes Point
  let p1 = call shiftX p0  ; Δ{p0} · makes Point
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update p { x = 99}  ; Δ{} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
shiftX p  =
sumP p  =
sumP$own0 p  =

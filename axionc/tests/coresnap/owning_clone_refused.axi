








        let _t2 = field act s  ; Δ{}
        ret call run rest _t2  ; Δ{}
        ret call tick steps now  ; Δ{}
      else
      let _t0 = field at s  ; Δ{}
      let _t1 = call >=$Int now _t0  ; Δ{}
      ret if _t1 then
      ret now  ; Δ{}
    Cons s rest ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + now 1  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Step _dd1  ; Δ{}
    ret call step steps _t1  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t4 : List$Step
  else
  else
  else
  else
  let _d1000000 = call step _t4 0  ; Δ{_t4}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = > now 100  ; Δ{}
  let _t0 = call step rest 0  ; Δ{}
  let _t0 = record Step { at = 3 act = 10}  ; Δ{} · makes Step
  let _t1 = record Step { at = 5 act = 20}  ; Δ{_t0} · makes Step
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$Step
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$Step
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$Step
  ret + a _t0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret case steps of
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Step _p  =
le$Int x y  =
main  =
run rest a  =
step steps now  =
tick steps now  =

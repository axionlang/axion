




      drop s
      drop s : Sig
      drop s : Sig
      ret - 0 1  ; Δ{}
      ret - 0 1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret n  ; Δ{}
      ret n  ; Δ{}
    Neg ->
    Neg ->
    Pos n ->
    Pos n ->
    Zero ->
    Zero ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  --> axionc/tests/fixtures/sum_type.axi:8:10
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Pos 7  ; Δ{} · makes Sig
  let _t1 = call val$own0 _t0  ; Δ{_t0} · moves{_t0}
  let _t2 = con Neg  ; Δ{} · makes Sig
  let _t3 = call val$own0 _t2  ; Δ{_t2} · moves{_t2}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t5 = con Zero  ; Δ{} · makes Sig
  let _t6 = call val$own0 _t5  ; Δ{_t5} · moves{_t5}
  ret + _t4 _t6  ; Δ{}
  ret case s of
  ret case s of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  |
  |          ^^^^^ write `-1` (`(-1)` as an argument)
8 |   Neg -> 0 - 1
axion_drop_Array _p  =
axion_drop_List _p  =
hint[AX0925]: `0 - 1` is the literal `-1`
main  =
val s  =
val$own0 s  =









      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop e : String
      drop xs
      drop xs
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = call consume e  ; Δ{e rest} · makes String
      let _t0 = call consume e  ; Δ{} · makes String
      let _t1 = call work rest  ; Δ{_t0} · makes String
      let _t1 = call work$own0 rest  ; Δ{_t0 rest} · moves{rest} · makes String
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    Cons e rest ->
    Cons e rest ->
    Nil ->
    Nil ->
    drop _t1 : String
    let $aliascopy0 = rtcall axion_strcat name ""  ; Δ{} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = showInt n  ; Δ{} · makes String
    let _t2 = rtcall axion_strcat "e" _t1  ; Δ{_t1} · makes String
    let _t3 = - n 1  ; Δ{_t2}
    let _t4 = call mk _t3  ; Δ{_t2} · makes List$String
    ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$String
    ret con Nil  ; Δ{} · makes List$String
    ret rtcall axion_strcat "x" "y"  ; Δ{} · makes String
   --> axionc/tests/fixtures/borrowed_list_elem_consume.axi:17:18
   |
   |                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ each level copies everything the deeper calls built
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: collect the pieces in a `List String` and join them once with `strConcat` (or `strJoin sep`): a list `++` copies only its left list's cells
  drop _t1 : String
  else
  else
  else
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call mk 3  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_len name  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = call work$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret _d1000000  ; Δ{}
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
17 |   Cons e rest -> strAppend (consume e) (work rest)
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
consume name  =
main  =
mk n  =
warning[AX0921]: `work` builds a String one step at a time: it returns `++` around a call to itself, so its time grows with the square of the result's length
work xs  =
work$own0 xs  =

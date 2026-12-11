













      drop b
      drop bs
      drop bs
      drop bs : List$Box
      drop bs : List$Box
      drop p : List$Int
      drop q : List$Int
      let _t0 = call lenBox b  ; Δ{}
      let _t0 = call lenBox b  ; Δ{}
      let _t0 = call lenBox$own0 b  ; Δ{b rest} · moves{b}
      let _t0 = call lenBox$own0 b  ; Δ{b rest} · moves{b}
      let _t0 = call length p  ; Δ{p q}
      let _t0 = call length p  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t1 = call lenRest rest  ; Δ{}
      let _t1 = call lenRest rest  ; Δ{}
      let _t1 = call lenRest$own0 rest  ; Δ{rest} · moves{rest}
      let _t1 = call lenRest$own0 rest  ; Δ{rest} · moves{rest}
      let _t1 = call length q  ; Δ{q}
      let _t1 = call length q  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
    Box p q ->
    Box p q ->
    Cons b rest ->
    Cons b rest ->
    Cons b rest ->
    Cons b rest ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Box _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Box _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
   --> axionc/tests/fixtures/record_update_escape.axi:21:14
   |
   |              ^ this is `foldr` with a function of the element and the rest's result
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
  = help: `foldr (\b r -> …) … bs` reads (or consumes) the list the same way, natively too
  drop b0 : Box skip{1}
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t2 = con Nil  ; Δ{_t1} · makes List$Int
  let _t3 = con Cons 2 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons 2 _t3  ; Δ{_t1 _t3} · moves{_t3} · makes List$Int
  let _t5 = con Nil  ; Δ{b0} · makes List$Int
  let _t6 = con Cons 3 _t5  ; Δ{_t5 b0} · moves{_t5} · makes List$Int
  let _t7 = con Cons 3 _t6  ; Δ{_t6 b0} · moves{_t6} · makes List$Int
  let _t8 = con Cons 3 _t7  ; Δ{_t7 b0} · moves{_t7} · makes List$Int
  let _t9 = con Nil  ; Δ{b0 b1} · makes List$Box
  let b0 = record Box { xs = _t1 ys = _t4}  ; Δ{_t1 _t4} · moves{_t1 _t4} · makes Box
  let b1 = update b0 { xs = _t8}  ; Δ{_t8 b0} · moves{_t8} · makes heap
  let lst = con Cons b1 _t9  ; Δ{_t9 b0 b1} · moves{_t9 b1} · makes List$Box
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call firstLen$own0 lst  ; Δ{b0 lst} · moves{lst}
  ret case b of
  ret case b of
  ret case bs of
  ret case bs of
  ret case bs of
  ret case bs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
21 | lenRest bs = case bs of
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_Box_skip_1 _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
axion_drop_List$Int _p  =
firstLen bs  =
firstLen$own0 bs  =
hint[AX0927]: `lenRest` walks its list as the prelude's `foldr` does
lenBox b  =
lenBox$own0 b  =
lenRest bs  =
lenRest$own0 bs  =
length xs  =
main  =

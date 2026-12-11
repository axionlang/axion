










      drop _d1000000 : String
      drop xs
      drop xs : List$String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _d1000000 = loadraw xs+0  ; Δ{r xs}
      let _t0 = call lenS r  ; Δ{}
      let _t0 = call lenS$own0 r  ; Δ{r} · moves{r}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call nameOf y  ; Δ{}
      let _t1 = call names ys  ; Δ{} · makes List$String
      ret + 1 _t0  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret a  ; Δ{}
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    Cons _ r ->
    Cons _ r ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    P a _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
   --> axionc/tests/fixtures/getter_result_embedded.axi:11:12
   --> axionc/tests/fixtures/getter_result_embedded.axi:16:11
   |
   |
   |            ^ this is `map` with a function of the element
   |           ^ this is `length`
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `length xs` reads (or consumes) the list the same way, natively too
  = help: `map (\y -> …) xs` reads (or consumes) the list the same way, natively too
  drop _t10 : String
  drop ps : List$P
  else
  else
  else
  let _d1000000 = putStrLn _t10  ; Δ{_t10}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = rtcall axion_strcat "a" ""  ; Δ{} · makes String
  let _t1 = con P _t0 1  ; Δ{_t0} · moves{_t0} · makes P
  let _t10 = showInt _t9  ; Δ{} · makes String
  let _t2 = rtcall axion_strcat "bb" ""  ; Δ{_t1} · makes String
  let _t3 = con P _t2 2  ; Δ{_t1 _t2} · moves{_t2} · makes P
  let _t4 = con Nil  ; Δ{_t1 _t3} · makes List$P
  let _t5 = con Cons _t3 _t4  ; Δ{_t1 _t3 _t4} · moves{_t3 _t4} · makes List$P
  let _t6 = call names ps  ; Δ{ps} · makes List$String
  let _t7 = call lenS$own0 _t6  ; Δ{_t6 ps} · moves{_t6}
  let _t8 = call length ps  ; Δ{ps}
  let _t9 = + _t7 _t8  ; Δ{}
  let ps = con Cons _t1 _t5  ; Δ{_t1 _t5} · moves{_t1 _t5} · makes List$P
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case p of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
11 | names xs = case xs of
16 | lenS xs = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$P _p  =
axion_drop_List$String _p  =
axion_drop_P _p  =
hint[AX0927]: `lenS` walks its list as the prelude's `length` does
hint[AX0927]: `names` walks its list as the prelude's `map` does
lenS xs  =
lenS$own0 xs  =
length xs  =
main  =
nameOf p  =
names xs  =

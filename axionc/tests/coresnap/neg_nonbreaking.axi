








          drop _t11 : String
          let _d1000000 = putStrLn _t11  ; Δ{_t11}
          let _t10 = call sumList$own0 _t9  ; Δ{_t9} · moves{_t9}
          let _t11 = showInt _t10  ; Δ{} · makes String
          let _t6 = con Nil  ; Δ{} · makes List$Int
          let _t7 = con Cons -3 _t6  ; Δ{_t6} · moves{_t6} · makes List$Int
          let _t8 = con Cons -2 _t7  ; Δ{_t7} · moves{_t7} · makes List$Int
          let _t9 = con Cons -1 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
          ret _d1000000  ; Δ{}
        _ ->
      drop _t4 : String
      drop xs
      drop xs : List$Int
      let _t0 = call sumList t  ; Δ{}
      let _t0 = call sumList$own0 t  ; Δ{h t} · moves{t}
      let _t3 = call compose$$inc$$dbl 5  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + h _t0  ; Δ{h}
      ret + h _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t5 of
    Cons h t ->
    Cons h t ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
   --> axionc/tests/fixtures/neg_nonbreaking.axi:12:14
   |
   |              ^ this is `sum`
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `sum xs` reads (or consumes) the list the same way, natively too
  drop _t1 : String
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = - a 3  ; Δ{}
  let _t0 = call dbl x  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let a = 10  ; Δ{}
  ret * x 2  ; Δ{}
  ret + x 1  ; Δ{}
  ret call inc _t0  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
12 | sumList xs = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
compose$$inc$$dbl x  =
dbl x  =
hint[AX0927]: `sumList` walks its list as the prelude's `sum` does
inc x  =
main  =
sumList xs  =
sumList$own0 xs  =

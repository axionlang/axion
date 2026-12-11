











        ret call myDropWhile$$lt5 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$Int
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      else
      let _t0 = call lt5 y  ; Δ{y ys}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret if _t0 then
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t2 = + acc lo  ; Δ{}
    let _t2 = call range _t1 hi  ; Δ{} · makes List$Int
    let _t2 = callclo c lo n  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret n  ; Δ{}
  --> axionc/tests/fixtures/user_view.axi:9:50
  ; Δ{y ys}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: the scrutinee is the same value; building it again allocates a copy
  drop _t3 : String
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t3  ; Δ{_t3}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = call range 1 6  ; Δ{} · makes List$Int
  let _t1 = call myDropWhile$$lt5 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t2 = call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  let _t3 = call show$Int _t2  ; Δ{} · makes String
  ret < n 5  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  |
  |                                                  ^^^^^^^^^ write `xs`
9 |   Cons y ys -> if p y then myDropWhile p ys else Cons y ys
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
hint[AX0928]: this builds again the `Cons` it matched: it is `xs`
lt5 n  =
main  =
myDropWhile$$lt5 xs  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =
show$Int x  =
sum xs  =
sum$own0 xs  =

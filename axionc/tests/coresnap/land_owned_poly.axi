





      drop xs
      drop xs : List$Int
      let _t0 = call sum ys  ; Δ{y ys} · moves{ys}
      ret + y _t0  ; Δ{y}
      ret 0  ; Δ{}
    Cons y ys ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t2 = call build _t1  ; Δ{} · makes List$Int
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret con Cons n _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
   --> axionc/tests/fixtures/land_owned_poly.axi:13:10
   |
   |          ^ this is `sum`
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `sum xs` reads (or consumes) the list the same way, natively too
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call build 3  ; Δ{} · makes List$Int
  ret call sum _t0  ; Δ{_t0} · moves{_t0}
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
13 | sum xs = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
build n  =
hint[AX0927]: `sum` walks its list as the prelude's `sum` does
main  =
sum xs  =

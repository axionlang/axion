








      drop xs
      drop xs : List$Int
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t1 = call replicateElemCopy x  ; Δ{}
    let _t2 = - n 1  ; Δ{}
    let _t2 = call fib _t1  ; Δ{}
    let _t3 = - n 2  ; Δ{}
    let _t3 = call replicate _t2 x  ; Δ{} · makes List
    let _t4 = call fib _t3  ; Δ{}
    ret + _t2 _t4  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret con Cons _t1 _t3  ; Δ{_t3} · moves{_t3}
    ret con Nil  ; Δ{}
    ret n  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = call replicate 4 25  ; Δ{} · makes List$Int
  let _t1 = &worker$step  ; Δ{_t0}
  let _t2 = rtcall axion_par_map _t1 48 16 _t0  ; Δ{_t0} · moves{_t0} · makes List
  ret call sum$own0 _t2  ; Δ{_t2} · moves{_t2}
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret x  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
fib n  =
main  =
replicate n x  =
replicateElemCopy x  =
sum xs  =
sum$own0 xs  =

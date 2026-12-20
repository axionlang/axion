













          ret call mapM_$Int f ys  ; Δ{}
          ret call mapM_$Int$own1 f ys  ; Δ{ys} · moves{ys}
        _ ->
        _ ->
        ret "Buzz"  ; Δ{}
        ret call show$Int n  ; Δ{} · makes String
      drop xs
      drop xs : List$Int
      else
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = callclo f y  ; Δ{}
      let _t0 = mod n 5  ; Δ{}
      let _t1 = == _t0 0  ; Δ{}
      ret "Fizz"  ; Δ{}
      ret case _t0 of
      ret case _t0 of
      ret if _t1 then
      ret putStr ""  ; Δ{}
      ret putStr ""  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    else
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
    let _t2 = mod n 3  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    ret "FizzBuzz"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret if _t3 then
    ret n  ; Δ{}
  ; Δ{ys}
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
  ; Δ{}
  drop _t0
  drop _t0 : String
  else
  else
  else
  else
  else
  else
  let _d1000000 = call mapM_$Int$own1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t1}
  let _d1000000 = call putStrLn$fn _t0  ; Δ{_t0}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = call fizzbuzz x  ; Δ{} · makes String
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t1 = call range 1 15  ; Δ{_t0} · makes List$Int
  let _t4 = mod n 15  ; Δ{}
  let _t5 = == _t4 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call compose$$putStrLn$fn$$fizzbuzz eta$1  ; Δ{}
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t5 then
  ret putStrLn x0  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
compose$$putStrLn$fn$$fizzbuzz x  =
fizzbuzz n  =
lam$0 [env ]eta$1  =
main  =
mapM_$Int f xs  =
mapM_$Int$own1 f xs  =
putStrLn$fn x0  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =
show$Int x  =

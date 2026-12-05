



























            drop _t2 : tuple2$Int$List$Int skip{1}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z} · makes List$Int
            ret tuple y2 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes heap
          (y2, r) ->
          drop _t0 : tuple2$Int$List$Int skip{1}
          let _t1 = call nubBy$$eqi rest  ; Δ{_t0} · makes List$Int
          ret con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
        (y2, rest) ->
        let _t1 = call count$$big ys  ; Δ{}
        let _t1 = call count$$big$own0 ys  ; Δ{y ys} · moves{ys}
        let _t2 = call nubByDrop$$eqi y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Int$List$Int
        ret + 1 _t1  ; Δ{y}
        ret + 1 _t1  ; Δ{}
        ret call count$$big ys  ; Δ{}
        ret call count$$big$own0 ys  ; Δ{y ys} · moves{ys}
        ret call maximumByOr$$gti d ys  ; Δ{}
        ret call maximumByOr$$gti y ys  ; Δ{}
        ret call maximumByOr$$gti$own1 d ys  ; Δ{y ys} · moves{ys}
        ret call maximumByOr$$gti$own1 y ys  ; Δ{y ys} · moves{y ys}
        ret call minimumByOr$$lti d ys  ; Δ{}
        ret call minimumByOr$$lti y ys  ; Δ{}
        ret call minimumByOr$$lti$own1 d ys  ; Δ{y ys} · moves{ys}
        ret call minimumByOr$$lti$own1 y ys  ; Δ{y ys} · moves{y ys}
        ret call nubByDrop$$eqi y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Int$List$Int
        ret case _t2 of
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop xs : List$Int
      else
      else
      else
      else
      else
      else
      else
      let _t0 = call add z y  ; Δ{y ys}
      let _t0 = call add z y  ; Δ{}
      let _t0 = call big y  ; Δ{y ys}
      let _t0 = call big y  ; Δ{}
      let _t0 = call gti y d  ; Δ{y ys}
      let _t0 = call gti y d  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call lti y d  ; Δ{y ys}
      let _t0 = call lti y d  ; Δ{}
      let _t0 = call nubByDrop$$eqi y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Int$List$Int
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t1 = call eqi y z  ; Δ{z zs}
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call scanl$$add _t0 ys  ; Δ{} · makes List$Int
      ret call scanl$$add y ys  ; Δ{} · makes List$Int
      ret call scanl$$add$own1 _t0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
      ret call scanl$$add$own1 y ys  ; Δ{y ys} · moves{y ys} · makes List$Int
      ret case _t0 of
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
      ret tuple y _t0  ; Δ{_t0} · moves{_t0} · makes heap
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{_t0}
  ; Δ{_t2 z}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{z zs}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t33 : String
  drop _t5 : List$Int
  else
  else
  let _d1000000 = putStrLn _t33  ; Δ{_t33}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call scanlGo$$add z xs  ; Δ{} · makes List$Int
  let _t0 = call scanlGo$$add$own1 z xs  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = con Cons 3 _t9  ; Δ{_t9} · moves{_t9} · makes List$Int
  let _t11 = call maximumByOr$$gti$own1 0 _t10  ; Δ{_t10} · moves{_t10}
  let _t12 = + _t6 _t11  ; Δ{}
  let _t13 = con Nil  ; Δ{} · makes List$Int
  let _t14 = con Cons 5 _t13  ; Δ{_t13} · moves{_t13} · makes List$Int
  let _t15 = con Cons 9 _t14  ; Δ{_t14} · moves{_t14} · makes List$Int
  let _t16 = con Cons 3 _t15  ; Δ{_t15} · moves{_t15} · makes List$Int
  let _t17 = call minimumByOr$$lti$own1 100 _t16  ; Δ{_t16} · moves{_t16}
  let _t18 = + _t12 _t17  ; Δ{}
  let _t19 = con Nil  ; Δ{} · makes List$Int
  let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t20 = con Cons 3 _t19  ; Δ{_t19} · moves{_t19} · makes List$Int
  let _t21 = con Cons 2 _t20  ; Δ{_t20} · moves{_t20} · makes List$Int
  let _t22 = con Cons 1 _t21  ; Δ{_t21} · moves{_t21} · makes List$Int
  let _t23 = call scanl1$$add$own0 _t22  ; Δ{_t22} · moves{_t22} · makes List$Int
  let _t24 = call sum$own0 _t23  ; Δ{_t23} · moves{_t23}
  let _t25 = + _t18 _t24  ; Δ{}
  let _t26 = con Nil  ; Δ{} · makes List$Int
  let _t27 = con Cons 2 _t26  ; Δ{_t26} · moves{_t26} · makes List$Int
  let _t28 = con Cons 9 _t27  ; Δ{_t27} · moves{_t27} · makes List$Int
  let _t29 = con Cons 5 _t28  ; Δ{_t28} · moves{_t28} · makes List$Int
  let _t3 = con Cons 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t30 = con Cons 1 _t29  ; Δ{_t29} · moves{_t29} · makes List$Int
  let _t31 = call count$$big$own0 _t30  ; Δ{_t30} · moves{_t30}
  let _t32 = + _t25 _t31  ; Δ{}
  let _t33 = call show$Int _t32  ; Δ{} · makes String
  let _t4 = con Cons 1 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  let _t5 = call nubBy$$eqi _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
  let _t6 = call length _t5  ; Δ{_t5}
  let _t7 = con Nil  ; Δ{} · makes List$Int
  let _t8 = con Cons 5 _t7  ; Δ{_t7} · moves{_t7} · makes List$Int
  let _t9 = con Cons 9 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
  ret + a b  ; Δ{}
  ret 0  ; Δ{}
  ret < a b  ; Δ{}
  ret == a b  ; Δ{}
  ret > a b  ; Δ{}
  ret > n 3  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons z _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret con Cons z _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
add a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_tuple2$Int$List$Int _p  =
big n  =
count$$big xs  =
count$$big$own0 xs  =
eqi a b  =
gti a b  =
length xs  =
lti a b  =
main  =
maximumByOr$$gti d xs  =
maximumByOr$$gti$own1 d xs  =
minimumByOr$$lti d xs  =
minimumByOr$$lti$own1 d xs  =
nubBy$$eqi xs  =
nubByDrop$$eqi y xs  =
scanl$$add z xs  =
scanl$$add$own1 z xs  =
scanl1$$add xs  =
scanl1$$add$own0 xs  =
scanlGo$$add z xs  =
scanlGo$$add$own1 z xs  =
show$Int x  =
sum xs  =
sum$own0 xs  =

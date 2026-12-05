


































              drop as_ : List$Int
              drop as_ : List$Int
              drop as_ : List$Int
              drop as_ : List$Int
              drop bs : List$Int
              drop bs : List$Int
              drop bs : List$Int
              drop zs
              drop zs
              drop zs
              drop zs
              drop zs
              drop zs
              let _t0 = call add3 a b c  ; Δ{a as_ b bs c cs}
              let _t0 = call add3 a b c  ; Δ{a as_ b bs}
              let _t0 = call add3 a b c  ; Δ{a as_ c cs}
              let _t0 = call add3 a b c  ; Δ{a as_}
              let _t0 = call add3 a b c  ; Δ{b bs}
              let _t0 = call add3 a b c  ; Δ{c cs}
              let _t0 = call add3 a b c  ; Δ{}
              let _t1 = call zipWith3$$add3 as_ bs cs  ; Δ{} · makes List$Int
              let _t1 = call zipWith3$$add3$own0 as_ bs cs  ; Δ{a as_} · moves{as_} · makes List$Int
              let _t1 = call zipWith3$$add3$own0_1 as_ bs cs  ; Δ{a as_ b bs} · moves{as_ bs} · makes List$Int
              let _t1 = call zipWith3$$add3$own0_1_2 as_ bs cs  ; Δ{a as_ b bs c cs} · moves{as_ bs cs} · makes List$Int
              let _t1 = call zipWith3$$add3$own0_2 as_ bs cs  ; Δ{a as_ c cs} · moves{as_ cs} · makes List$Int
              let _t1 = call zipWith3$$add3$own1 as_ bs cs  ; Δ{b bs} · moves{bs} · makes List$Int
              let _t1 = call zipWith3$$add3$own2 as_ bs cs  ; Δ{c cs} · moves{cs} · makes List$Int
              ret con Cons _t0 _t1  ; Δ{_t1 a b c} · moves{_t1} · makes List$Int
              ret con Cons _t0 _t1  ; Δ{_t1 a b} · moves{_t1} · makes List$Int
              ret con Cons _t0 _t1  ; Δ{_t1 a c} · moves{_t1} · makes List$Int
              ret con Cons _t0 _t1  ; Δ{_t1 a} · moves{_t1} · makes List$Int
              ret con Cons _t0 _t1  ; Δ{_t1 b} · moves{_t1} · makes List$Int
              ret con Cons _t0 _t1  ; Δ{_t1 c} · moves{_t1} · makes List$Int
              ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
              ret con Nil  ; Δ{a b} · makes List$Int
              ret con Nil  ; Δ{a b} · makes List$Int
              ret con Nil  ; Δ{a} · makes List$Int
              ret con Nil  ; Δ{a} · makes List$Int
              ret con Nil  ; Δ{b} · makes List$Int
              ret con Nil  ; Δ{} · makes List$Int
              ret con Nil  ; Δ{} · makes List$Int
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
          drop as_ : List$Int
          drop as_ : List$Int
          drop as_ : List$Int
          drop as_ : List$Int
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          drop zs : List$Int
          drop zs : List$Int
          drop zs : List$Int
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret con Nil  ; Δ{a} · makes List$Int
          ret con Nil  ; Δ{a} · makes List$Int
          ret con Nil  ; Δ{a} · makes List$Int
          ret con Nil  ; Δ{a} · makes List$Int
          ret con Nil  ; Δ{} · makes List$Int
          ret con Nil  ; Δ{} · makes List$Int
          ret con Nil  ; Δ{} · makes List$Int
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        let _t1 = + i 1  ; Δ{y ys}
        let _t1 = + i 1  ; Δ{y ys}
        let _t1 = + i 1  ; Δ{}
        let _t1 = + i 1  ; Δ{}
        let _t2 = call findIndicesFrom$$hoflamc1$Int _cap0 _t1 ys  ; Δ{} · makes List$Int
        let _t2 = call findIndicesFrom$$hoflamc1$Int$own2 _cap0 _t1 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        let _t2 = call findIndicesFrom$$isBig _t1 ys  ; Δ{} · makes List$Int
        let _t2 = call findIndicesFrom$$isBig$own1 _t1 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        let _t3 = + i 1  ; Δ{y ys}
        let _t3 = + i 1  ; Δ{y ys}
        let _t3 = + i 1  ; Δ{}
        let _t3 = + i 1  ; Δ{}
        ret call findIndicesFrom$$hoflamc1$Int _cap0 _t3 ys  ; Δ{} · makes List$Int
        ret call findIndicesFrom$$hoflamc1$Int$own2 _cap0 _t3 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        ret call findIndicesFrom$$isBig _t3 ys  ; Δ{} · makes List$Int
        ret call findIndicesFrom$$isBig$own1 _t3 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        ret con Cons i _t2  ; Δ{_t2 y} · moves{_t2} · makes List$Int
        ret con Cons i _t2  ; Δ{_t2 y} · moves{_t2} · makes List$Int
        ret con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
        ret con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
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
      drop xs
      drop xs : List$Int
      drop ys : List$Int
      drop ys : List$Int
      drop ys : List$Int
      drop zs : List$Int
      drop zs : List$Int
      drop zs : List$Int
      else
      else
      else
      else
      let _t0 = call add z y  ; Δ{y ys}
      let _t0 = call add z y  ; Δ{}
      let _t0 = call hoflamc1$Int _cap0 y  ; Δ{y ys}
      let _t0 = call hoflamc1$Int _cap0 y  ; Δ{}
      let _t0 = call isBig y  ; Δ{y ys}
      let _t0 = call isBig y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call scanl$$add _t0 ys  ; Δ{} · makes List$Int
      ret call scanl$$add$own1 _t0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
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
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 7  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{a as_ b bs}
  ; Δ{a as_ b bs}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{b bs}
  ; Δ{y ys}
  ; Δ{y ys}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t38 : String
  else
  else
  else
  else
  let _d1000000 = putStrLn _t38  ; Δ{_t38}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = + a b  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call dbl x  ; Δ{}
  let _t0 = call dbl x  ; Δ{}
  let _t0 = call scanlGo$$add z xs  ; Δ{} · makes List$Int
  let _t0 = call scanlGo$$add$own1 z xs  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = call dbl y  ; Δ{}
  let _t1 = call dbl y  ; Δ{}
  let _t1 = con Cons 3 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = con Cons 20 _t9  ; Δ{_t8 _t9} · moves{_t9} · makes List$Int
  let _t11 = con Cons 10 _t10  ; Δ{_t10 _t8} · moves{_t10} · makes List$Int
  let _t12 = con Nil  ; Δ{_t11 _t8} · makes List$Int
  let _t13 = con Cons 200 _t12  ; Δ{_t11 _t12 _t8} · moves{_t12} · makes List$Int
  let _t14 = con Cons 100 _t13  ; Δ{_t11 _t13 _t8} · moves{_t13} · makes List$Int
  let _t15 = call zipWith3$$add3$own0_1_2 _t8 _t11 _t14  ; Δ{_t11 _t14 _t8} · moves{_t11 _t14 _t8} · makes List$Int
  let _t16 = call sum$own0 _t15  ; Δ{_t15} · moves{_t15}
  let _t17 = + _t5 _t16  ; Δ{}
  let _t18 = con Nil  ; Δ{} · makes List$Int
  let _t19 = con Cons 2 _t18  ; Δ{_t18} · moves{_t18} · makes List$Int
  let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t20 = con Cons 9 _t19  ; Δ{_t19} · moves{_t19} · makes List$Int
  let _t21 = con Cons 1 _t20  ; Δ{_t20} · moves{_t20} · makes List$Int
  let _t22 = con Cons 5 _t21  ; Δ{_t21} · moves{_t21} · makes List$Int
  let _t23 = call findIndices$$isBig$own0 _t22  ; Δ{_t22} · moves{_t22} · makes List$Int
  let _t24 = call sum$own0 _t23  ; Δ{_t23} · moves{_t23}
  let _t25 = + _t17 _t24  ; Δ{}
  let _t26 = con Nil  ; Δ{} · makes List$Int
  let _t27 = con Cons 3 _t26  ; Δ{_t26} · moves{_t26} · makes List$Int
  let _t28 = con Cons 1 _t27  ; Δ{_t27} · moves{_t27} · makes List$Int
  let _t29 = con Cons 3 _t28  ; Δ{_t28} · moves{_t28} · makes List$Int
  let _t3 = con Cons 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t30 = call elemIndices$Int$own1 3 _t29  ; Δ{_t29} · moves{_t29} · makes List$Int
  let _t31 = call sum$own0 _t30  ; Δ{_t30} · moves{_t30}
  let _t32 = + _t25 _t31  ; Δ{}
  let _t33 = call comparing$$dbl 5 2  ; Δ{}
  let _t34 = if _t33 then
  let _t35 = + _t32 _t34  ; Δ{}
  let _t36 = call on$$add$$dbl 3 4  ; Δ{}
  let _t37 = + _t35 _t36  ; Δ{}
  let _t38 = call show$Int _t37  ; Δ{} · makes String
  let _t4 = call scanl$$add$own1 0 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  let _t5 = call sum$own0 _t4  ; Δ{_t4} · moves{_t4}
  let _t6 = con Nil  ; Δ{} · makes List$Int
  let _t7 = con Cons 2 _t6  ; Δ{_t6} · moves{_t6} · makes List$Int
  let _t8 = con Cons 1 _t7  ; Δ{_t7} · moves{_t7} · makes List$Int
  let _t9 = con Nil  ; Δ{_t8} · makes List$Int
  ret + _t0 c  ; Δ{}
  ret + a b  ; Δ{}
  ret + n n  ; Δ{}
  ret == x y  ; Δ{}
  ret > n 3  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call add _t0 _t1  ; Δ{}
  ret call eq$Int x y  ; Δ{}
  ret call findIndicesFrom$$hoflamc1$Int x 0 xs  ; Δ{} · makes List$Int
  ret call findIndicesFrom$$hoflamc1$Int$own2 x 0 xs  ; Δ{} · makes List$Int
  ret call findIndicesFrom$$isBig 0 xs  ; Δ{} · makes List$Int
  ret call findIndicesFrom$$isBig$own1 0 xs  ; Δ{} · makes List$Int
  ret call le$Int _t0 _t1  ; Δ{}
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
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
add a b  =
add3 a b c  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
comparing$$dbl x y  =
dbl n  =
elemIndices$Int x xs  =
elemIndices$Int$own1 x xs  =
eq$Int x y  =
findIndices$$isBig xs  =
findIndices$$isBig$own0 xs  =
findIndicesFrom$$hoflamc1$Int _cap0 i xs  =
findIndicesFrom$$hoflamc1$Int$own2 _cap0 i xs  =
findIndicesFrom$$isBig i xs  =
findIndicesFrom$$isBig$own1 i xs  =
hoflamc1$Int x y  =
isBig n  =
le$Int x y  =
main  =
on$$add$$dbl x y  =
scanl$$add z xs  =
scanl$$add$own1 z xs  =
scanlGo$$add z xs  =
scanlGo$$add$own1 z xs  =
show$Int x  =
sum xs  =
sum$own0 xs  =
zipWith3$$add3 xs ys zs  =
zipWith3$$add3$own0 xs ys zs  =
zipWith3$$add3$own0_1 xs ys zs  =
zipWith3$$add3$own0_1_2 xs ys zs  =
zipWith3$$add3$own0_2 xs ys zs  =
zipWith3$$add3$own1 xs ys zs  =
zipWith3$$add3$own2 xs ys zs  =

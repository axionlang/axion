






















        let _t2 = call evens rest  ; Δ{rest y} · moves{rest} · makes List$Int
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 1  ; Δ{}
        ret 30  ; Δ{}
        ret call allSmall rest  ; Δ{}
        ret call evens rest  ; Δ{rest y} · moves{rest} · makes List$Int
        ret call firstBig rest  ; Δ{} · makes Maybe$Int
        ret call hasBig rest  ; Δ{}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$Int
        ret con Just y  ; Δ{} · makes Maybe$Int
      drop _t4
      drop _t4 : Maybe$Int
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      else
      else
      else
      else
      else
      let _t0 = + acc y  ; Δ{rest y}
      let _t0 = + acc y  ; Δ{}
      let _t0 = + y 1  ; Δ{rest y}
      let _t0 = + y 1  ; Δ{}
      let _t0 = < y 5  ; Δ{}
      let _t0 = > y 5  ; Δ{}
      let _t0 = > y 5  ; Δ{}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call total rest  ; Δ{}
      let _t0 = mod y 2  ; Δ{rest y}
      let _t1 = == _t0 0  ; Δ{rest y}
      let _t1 = call bump rest  ; Δ{} · makes List$Int
      let _t1 = call bump$own0 rest  ; Δ{rest y} · moves{rest} · makes List$Int
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t2 = == k 3  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{xs}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 20  ; Δ{}
      ret 20  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret b  ; Δ{b xs} · moves{b}
      ret call keepState _t0 rest  ; Δ{}
      ret call keepState$own1 _t0 rest  ; Δ{rest y} · moves{rest}
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1 y} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
      ret if _t2 then
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y ys ->
    Cons y ys ->
    Just b ->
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
    Nothing ->
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = == k 2  ; Δ{}
    let _t1 = == k 2  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 10  ; Δ{}
    ret 10  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret if _t1 then
    ret if _t1 then
   --> axionc/tests/fixtures/lint_simpler_forms.axi:14:13
   --> axionc/tests/fixtures/lint_simpler_forms.axi:19:15
   --> axionc/tests/fixtures/lint_simpler_forms.axi:24:15
   --> axionc/tests/fixtures/lint_simpler_forms.axi:29:12
   --> axionc/tests/fixtures/lint_simpler_forms.axi:34:11
   --> axionc/tests/fixtures/lint_simpler_forms.axi:54:32
   |
   |
   |
   |
   |
   |
   |                                ^^^^^ write `-3` (`(-3)` as an argument)
   |               ^ this is `all` with a function of the element
   |               ^ this is `find` with a function of the element
   |             ^ this is `any` with a function of the element
   |            ^ this is `filter` with a function of the element
   |           ^ this is `map` with a function of the element
  --> axionc/tests/fixtures/lint_simpler_forms.axi:8:14
  ; Δ{_t4 xs}
  ; Δ{rest y}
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
  = help: `all (\y -> …) xs` reads (or consumes) the list the same way, natively too
  = help: `any (\y -> …) xs` reads (or consumes) the list the same way, natively too
  = help: `filter (\y -> …) xs` reads (or consumes) the list the same way, natively too
  = help: `find (\y -> …) xs` reads (or consumes) the list the same way, natively too
  = help: `map (\y -> …) xs` reads (or consumes) the list the same way, natively too
  = help: a `case` on integer literals names each value once and is checked for repeats
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t39 : List$String
  drop _t40 : String
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t40  ; Δ{_t40}
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = == k 1  ; Δ{}
  let _t0 = == k 1  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 4 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = call hasBig xs  ; Δ{_t6 _t9 xs}
  let _t11 = call show$Bool _t10  ; Δ{_t6 _t9 xs} · makes String
  let _t12 = call allSmall xs  ; Δ{_t11 _t6 _t9 xs}
  let _t13 = call show$Bool _t12  ; Δ{_t11 _t6 _t9 xs} · makes String
  let _t14 = call show$Int big  ; Δ{_t11 _t13 _t6 _t9 xs} · makes String
  let _t15 = call evens xs  ; Δ{_t11 _t13 _t14 _t6 _t9 xs} · moves{xs} · makes List$Int
  let _t16 = call show$List$Int$own0 _t15  ; Δ{_t11 _t13 _t14 _t15 _t6 _t9} · moves{_t15} · makes String
  let _t17 = con Nil  ; Δ{_t11 _t13 _t14 _t16 _t6 _t9} · makes List$Int
  let _t18 = con Cons 3 _t17  ; Δ{_t11 _t13 _t14 _t16 _t17 _t6 _t9} · moves{_t17} · makes List$Int
  let _t19 = con Cons 2 _t18  ; Δ{_t11 _t13 _t14 _t16 _t18 _t6 _t9} · moves{_t18} · makes List$Int
  let _t2 = con Cons 7 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t20 = con Cons 1 _t19  ; Δ{_t11 _t13 _t14 _t16 _t19 _t6 _t9} · moves{_t19} · makes List$Int
  let _t21 = call bump$own0 _t20  ; Δ{_t11 _t13 _t14 _t16 _t20 _t6 _t9} · moves{_t20} · makes List$Int
  let _t22 = call show$List$Int$own0 _t21  ; Δ{_t11 _t13 _t14 _t16 _t21 _t6 _t9} · moves{_t21} · makes String
  let _t23 = con Nil  ; Δ{_t11 _t13 _t14 _t16 _t22 _t6 _t9} · makes List$Int
  let _t24 = con Cons 4 _t23  ; Δ{_t11 _t13 _t14 _t16 _t22 _t23 _t6 _t9} · moves{_t23} · makes List$Int
  let _t25 = con Cons 3 _t24  ; Δ{_t11 _t13 _t14 _t16 _t22 _t24 _t6 _t9} · moves{_t24} · makes List$Int
  let _t26 = con Cons 2 _t25  ; Δ{_t11 _t13 _t14 _t16 _t22 _t25 _t6 _t9} · moves{_t25} · makes List$Int
  let _t27 = call keepState$own1 0 _t26  ; Δ{_t11 _t13 _t14 _t16 _t22 _t26 _t6 _t9} · moves{_t26}
  let _t28 = call classify 9  ; Δ{_t11 _t13 _t14 _t16 _t22 _t6 _t9}
  let _t29 = + _t27 _t28  ; Δ{_t11 _t13 _t14 _t16 _t22 _t6 _t9}
  let _t3 = con Cons 2 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t30 = call show$Int _t29  ; Δ{_t11 _t13 _t14 _t16 _t22 _t6 _t9} · makes String
  let _t31 = con Nil  ; Δ{_t11 _t13 _t14 _t16 _t22 _t30 _t6 _t9} · makes List$String
  let _t32 = con Cons _t30 _t31  ; Δ{_t11 _t13 _t14 _t16 _t22 _t30 _t31 _t6 _t9} · moves{_t30 _t31} · makes List$String
  let _t33 = con Cons _t22 _t32  ; Δ{_t11 _t13 _t14 _t16 _t22 _t32 _t6 _t9} · moves{_t22 _t32} · makes List$String
  let _t34 = con Cons _t16 _t33  ; Δ{_t11 _t13 _t14 _t16 _t33 _t6 _t9} · moves{_t16 _t33} · makes List$String
  let _t35 = con Cons _t14 _t34  ; Δ{_t11 _t13 _t14 _t34 _t6 _t9} · moves{_t14 _t34} · makes List$String
  let _t36 = con Cons _t13 _t35  ; Δ{_t11 _t13 _t35 _t6 _t9} · moves{_t13 _t35} · makes List$String
  let _t37 = con Cons _t11 _t36  ; Δ{_t11 _t36 _t6 _t9} · moves{_t11 _t36} · makes List$String
  let _t38 = con Cons _t9 _t37  ; Δ{_t37 _t6 _t9} · moves{_t37 _t9} · makes List$String
  let _t39 = con Cons _t6 _t38  ; Δ{_t38 _t6} · moves{_t38 _t6} · makes List$String
  let _t4 = call firstBig xs  ; Δ{xs} · makes Maybe$Int
  let _t40 = rtcall axion_str_join " " _t39  ; Δ{_t39} · makes String
  let _t5 = - 0 3  ; Δ{xs}
  let _t6 = call show$Int _t5  ; Δ{xs} · makes String
  let _t7 = call twoChain 2  ; Δ{_t6 xs}
  let _t8 = div _t7 10  ; Δ{_t6 xs}
  let _t9 = call show$Int _t8  ; Δ{_t6 xs} · makes String
  let big = case _t4 of
  let xs = con Cons 1 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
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
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  |
  |              ^ `case k of 1 -> …; …; _ -> …`
14 | hasBig xs = case xs of
19 | allSmall xs = case xs of
24 | firstBig xs = case xs of
29 | evens xs = case xs of
34 | bump xs = case xs of
54 |   putStrLn (strJoin " " [show (0 - 3), show (twoChain 2 / 10), show (hasBig xs), show (allSmall xs), show big, show (evens xs), show (bump [1, 2, 3]), show (keepState 0 [2, 3, 4] + classify 9)])
8 | classify k = if k == 1 then 10 else if k == 2 then 20 else if k == 3 then 30 else 0
allSmall xs  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
bump xs  =
bump$own0 xs  =
classify k  =
evens xs  =
firstBig xs  =
hasBig xs  =
hint[AX0925]: `0 - 3` is the literal `-3`
hint[AX0926]: this `if` chain tests `k` against 3 integers: it is a `case`
hint[AX0927]: `allSmall` walks its list as the prelude's `all` does
hint[AX0927]: `bump` walks its list as the prelude's `map` does
hint[AX0927]: `evens` walks its list as the prelude's `filter` does
hint[AX0927]: `firstBig` walks its list as the prelude's `find` does
hint[AX0927]: `hasBig` walks its list as the prelude's `any` does
keepState acc xs  =
keepState$own1 acc xs  =
main  =
show$Bool x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
total xs  =
twoChain k  =

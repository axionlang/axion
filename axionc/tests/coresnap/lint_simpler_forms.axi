










































        drop rest : List$Int
        let _t2 = call evens rest  ; Δ{rest y} · moves{rest} · makes List$Int
        ret 0  ; Δ{b}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 1  ; Δ{b}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 30  ; Δ{}
        ret call allSmall rest  ; Δ{}
        ret call evens rest  ; Δ{rest y} · moves{rest} · makes List$Int
        ret call firstBig rest  ; Δ{} · makes Maybe$Int
        ret call hasBig rest  ; Δ{}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$Int
        ret con Cons y rest  ; Δ{rest y} · moves{rest y} · makes List$Int
        ret con Cons y rest  ; Δ{rest y} · moves{rest y} · makes List$Int
        ret con Just y  ; Δ{} · makes Maybe$Int
        ret con Nil  ; Δ{y} · makes List$Int
        ret rest  ; Δ{rest y} · moves{rest}
      drop _d1000000 : List$Int
      drop _t4
      drop _t4 : Maybe$Int
      drop _t65 : P
      drop _t76
      drop _t76 : Either$String$Int
      drop e : String
      drop p
      drop r
      drop r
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
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop xs : List$Int
      drop xs : List$Int
      drop xs : List$Int
      else
      else
      else
      else
      else
      else
      else
      else
      else
      let $borrowcopy0 = rtcall axion_strcat e ""  ; Δ{e} · makes String
      let $borrowcopy0 = rtcall axion_strcat e ""  ; Δ{} · makes String
      let _d1000000 = loadraw xs+8  ; Δ{xs y}
      let _t0 = + a y  ; Δ{rest y}
      let _t0 = + a y  ; Δ{}
      let _t0 = + acc y  ; Δ{rest y}
      let _t0 = + acc y  ; Δ{}
      let _t0 = + y 1  ; Δ{rest y}
      let _t0 = + y 1  ; Δ{}
      let _t0 = < y 5  ; Δ{}
      let _t0 = > n 100  ; Δ{rest y}
      let _t0 = > y 100  ; Δ{rest y}
      let _t0 = > y 5  ; Δ{}
      let _t0 = > y 5  ; Δ{}
      let _t0 = call alt rest  ; Δ{}
      let _t0 = call alt$own0 rest  ; Δ{rest y} · moves{rest}
      let _t0 = call count rest  ; Δ{}
      let _t0 = call count$own0 rest  ; Δ{rest} · moves{rest}
      let _t0 = call prod rest  ; Δ{}
      let _t0 = call prod$own0 rest  ; Δ{rest y} · moves{rest}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call total rest  ; Δ{}
      let _t0 = con Nil  ; Δ{y} · makes List$Int
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t0 = if b then
      let _t0 = if b then
      let _t0 = mod y 2  ; Δ{rest y}
      let _t1 = * b y  ; Δ{rest y}
      let _t1 = * b y  ; Δ{}
      let _t1 = == _t0 0  ; Δ{rest y}
      let _t1 = call bump rest  ; Δ{} · makes List$Int
      let _t1 = call bump$own0 rest  ; Δ{rest y} · moves{rest} · makes List$Int
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t2 = == k 3  ; Δ{}
      let _t66 = * a 10  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t65 _t8}
      ret * _t0 y  ; Δ{y}
      ret * _t0 y  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + _t66 b$1  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t8}
      ret + a b  ; Δ{}
      ret + a b  ; Δ{}
      ret + y _t0  ; Δ{}
      ret - y _t0  ; Δ{y}
      ret - y _t0  ; Δ{}
      ret 0  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t8}
      ret 0  ; Δ{xs}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 20  ; Δ{}
      ret 20  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret b  ; Δ{b xs} · moves{b}
      ret call keepState _t0 rest  ; Δ{}
      ret call keepState$own1 _t0 rest  ; Δ{rest y} · moves{rest}
      ret call twoAcc _t0 _t1 rest  ; Δ{}
      ret call twoAcc$own2 _t0 _t1 rest  ; Δ{rest y} · moves{rest}
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1 y} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$Int
      ret con Cons y _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
      ret con Left $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Either$String$Int
      ret con Left $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Either$String$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret con P b a  ; Δ{} · makes P
      ret con P b a  ; Δ{} · makes P
      ret con Right _t0  ; Δ{b} · makes Either$String$Int
      ret con Right _t0  ; Δ{} · makes Either$String$Int
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
      ret if _t2 then
      ret n  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t8 n} · moves{n}
    --> axionc/tests/fixtures/lint_simpler_forms.axi:107:32
    Cons _ rest ->
    Cons _ rest ->
    Cons y _ ->
    Cons y _ ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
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
    Left _ ->
    Left e ->
    Left e ->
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
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    P a b ->
    P a b ->
    P a b$1 ->
    Right b ->
    Right b ->
    Right n ->
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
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
    ret 0  ; Δ{}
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
    |
    |                                ^^^^^ write `-3` (`(-3)` as an argument)
   --> axionc/tests/fixtures/lint_simpler_forms.axi:10:14
   --> axionc/tests/fixtures/lint_simpler_forms.axi:16:13
   --> axionc/tests/fixtures/lint_simpler_forms.axi:21:15
   --> axionc/tests/fixtures/lint_simpler_forms.axi:26:15
   --> axionc/tests/fixtures/lint_simpler_forms.axi:31:12
   --> axionc/tests/fixtures/lint_simpler_forms.axi:36:11
   --> axionc/tests/fixtures/lint_simpler_forms.axi:41:12
   --> axionc/tests/fixtures/lint_simpler_forms.axi:46:11
   --> axionc/tests/fixtures/lint_simpler_forms.axi:49:12
   --> axionc/tests/fixtures/lint_simpler_forms.axi:54:11
   --> axionc/tests/fixtures/lint_simpler_forms.axi:59:10
   --> axionc/tests/fixtures/lint_simpler_forms.axi:71:43
   --> axionc/tests/fixtures/lint_simpler_forms.axi:97:20
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |                                           ^^^^^^^^^^^ write `xs`
   |                    ^ this is `foldl` with a function of the accumulator and the element
   |               ^ this is `all` with a function of the element
   |               ^ this is `find` with a function of the element
   |              ^ `case k of 1 -> …; …; _ -> …`
   |             ^ this is `any` with a function of the element
   |            ^ this is `filter` with a function of the element
   |            ^ this is `length`
   |            ^ this is `sum`
   |           ^ this is `map` with a function of the element
   |           ^ this is `product`
   |           ^^^^^ write `-x` (`(-x)` as an argument)
   |          ^ this is `foldr` with a function of the element and the rest's result
  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t65 _t8}
  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t76 _t8}
  ; Δ{_t4 xs}
  ; Δ{b}
  ; Δ{rest y}
  ; Δ{rest y}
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
  = help: `foldl (\acc y -> …) … xs` reads (or consumes) the list the same way, natively too
  = help: `foldr (\y r -> …) … xs` reads (or consumes) the list the same way, natively too
  = help: `length xs` reads (or consumes) the list the same way, natively too
  = help: `map (\y -> …) xs` reads (or consumes) the list the same way, natively too
  = help: `product xs` reads (or consumes) the list the same way, natively too
  = help: `sum xs` reads (or consumes) the list the same way, natively too
  = help: a `case` on integer literals names each value once and is checked for repeats
  = help: the scrutinee is the same value; building it again allocates a copy
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t57 : String
  drop _t62 : String
  drop _t93 : List$String
  drop _t94 : String
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t94  ; Δ{_t94}
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = == k 1  ; Δ{}
  let _t0 = == k 1  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 4 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = div _t9 10  ; Δ{_t6 _t8 xs}
  let _t11 = call show$Int _t10  ; Δ{_t6 _t8 xs} · makes String
  let _t12 = call hasBig xs  ; Δ{_t11 _t6 _t8 xs}
  let _t13 = call show$Bool _t12  ; Δ{_t11 _t6 _t8 xs} · makes String
  let _t14 = call allSmall xs  ; Δ{_t11 _t13 _t6 _t8 xs}
  let _t15 = call show$Bool _t14  ; Δ{_t11 _t13 _t6 _t8 xs} · makes String
  let _t16 = call show$Int big  ; Δ{_t11 _t13 _t15 _t6 _t8 xs} · makes String
  let _t17 = call evens xs  ; Δ{_t11 _t13 _t15 _t16 _t6 _t8 xs} · moves{xs} · makes List$Int
  let _t18 = call show$List$Int$own0 _t17  ; Δ{_t11 _t13 _t15 _t16 _t17 _t6 _t8} · moves{_t17} · makes String
  let _t19 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t6 _t8} · makes List$Int
  let _t2 = con Cons 7 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t20 = con Cons 3 _t19  ; Δ{_t11 _t13 _t15 _t16 _t18 _t19 _t6 _t8} · moves{_t19} · makes List$Int
  let _t21 = con Cons 2 _t20  ; Δ{_t11 _t13 _t15 _t16 _t18 _t20 _t6 _t8} · moves{_t20} · makes List$Int
  let _t22 = con Cons 1 _t21  ; Δ{_t11 _t13 _t15 _t16 _t18 _t21 _t6 _t8} · moves{_t21} · makes List$Int
  let _t23 = call bump$own0 _t22  ; Δ{_t11 _t13 _t15 _t16 _t18 _t22 _t6 _t8} · moves{_t22} · makes List$Int
  let _t24 = call show$List$Int$own0 _t23  ; Δ{_t11 _t13 _t15 _t16 _t18 _t23 _t6 _t8} · moves{_t23} · makes String
  let _t25 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t6 _t8} · makes List$Int
  let _t26 = con Cons 4 _t25  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t25 _t6 _t8} · moves{_t25} · makes List$Int
  let _t27 = con Cons 3 _t26  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t26 _t6 _t8} · moves{_t26} · makes List$Int
  let _t28 = con Cons 2 _t27  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t27 _t6 _t8} · moves{_t27} · makes List$Int
  let _t29 = call keepState$own1 0 _t28  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t28 _t6 _t8} · moves{_t28}
  let _t3 = con Cons 2 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t30 = call classify 9  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t6 _t8}
  let _t31 = + _t29 _t30  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t6 _t8}
  let _t32 = call show$Int _t31  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t6 _t8} · makes String
  let _t33 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8} · makes List$Int
  let _t34 = con Cons 3 _t33  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t33 _t6 _t8} · moves{_t33} · makes List$Int
  let _t35 = con Cons 2 _t34  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t34 _t6 _t8} · moves{_t34} · makes List$Int
  let _t36 = con Cons 1 _t35  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t35 _t6 _t8} · moves{_t35} · makes List$Int
  let _t37 = call count$own0 _t36  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t36 _t6 _t8} · moves{_t36}
  let _t38 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8} · makes List$Int
  let _t39 = con Cons 3 _t38  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t38 _t6 _t8} · moves{_t38} · makes List$Int
  let _t4 = call firstBig xs  ; Δ{xs} · makes Maybe$Int
  let _t40 = con Cons 2 _t39  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t39 _t6 _t8} · moves{_t39} · makes List$Int
  let _t41 = call prod$own0 _t40  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t40 _t6 _t8} · moves{_t40}
  let _t42 = + _t37 _t41  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8}
  let _t43 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8} · makes List$Int
  let _t44 = con Cons 1 _t43  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t43 _t6 _t8} · moves{_t43} · makes List$Int
  let _t45 = con Cons 5 _t44  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t44 _t6 _t8} · moves{_t44} · makes List$Int
  let _t46 = call alt$own0 _t45  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t45 _t6 _t8} · moves{_t45}
  let _t47 = + _t42 _t46  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8}
  let _t48 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8} · makes List$Int
  let _t49 = con Cons 2 _t48  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t48 _t6 _t8} · moves{_t48} · makes List$Int
  let _t5 = - 0 3  ; Δ{xs}
  let _t50 = call twoAcc$own2 0 1 _t49  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t49 _t6 _t8} · moves{_t49}
  let _t51 = + _t47 _t50  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8}
  let _t52 = call show$Int _t51  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8} · makes String
  let _t53 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t8} · makes List$Int
  let _t54 = con Cons 200 _t53  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t53 _t6 _t8} · moves{_t53} · makes List$Int
  let _t55 = con Cons 1 _t54  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t54 _t6 _t8} · moves{_t54} · makes List$Int
  let _t56 = call same 1 _t55  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t55 _t6 _t8} · moves{_t55} · makes List$Int
  let _t57 = call show$List$Int$own0 _t56  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t56 _t6 _t8} · moves{_t56} · makes String
  let _t58 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t57 _t6 _t8} · makes List$Int
  let _t59 = con Cons 200 _t58  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t57 _t58 _t6 _t8} · moves{_t58} · makes List$Int
  let _t6 = call show$Int _t5  ; Δ{xs} · makes String
  let _t60 = con Cons 1 _t59  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t57 _t59 _t6 _t8} · moves{_t59} · makes List$Int
  let _t61 = call same2 _t60  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t57 _t6 _t60 _t8} · moves{_t60} · makes List$Int
  let _t62 = call show$List$Int$own0 _t61  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t57 _t6 _t61 _t8} · moves{_t61} · makes String
  let _t63 = rtcall axion_strcat _t57 _t62  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t57 _t6 _t62 _t8} · makes String
  let _t64 = con P 1 2  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t8} · makes P
  let _t65 = call swap$own0 _t64  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t64 _t8} · moves{_t64} · makes P
  let _t67 = case _t65 of
  let _t68 = call show$Int _t67  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t8} · makes String
  let _t69 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t8} · makes List$Int
  let _t7 = call flipS 2  ; Δ{_t6 xs}
  let _t70 = con Cons 5 _t69  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t69 _t8} · moves{_t69} · makes List$Int
  let _t71 = con Cons 4 _t70  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t70 _t8} · moves{_t70} · makes List$Int
  let _t72 = call headOr$own0 _t71  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t71 _t8} · moves{_t71} · makes List$Int
  let _t73 = call show$List$Int$own0 _t72  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t72 _t8} · moves{_t72} · makes String
  let _t74 = 1  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t8}
  let _t75 = con Right _t74  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t8} · makes Either$String$Bool
  let _t76 = call lenOf$own0 _t75  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t75 _t8} · moves{_t75} · makes Either$String$Int
  let _t77 = case _t76 of
  let _t78 = call show$Int _t77  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t8} · makes String
  let _t79 = con Nil  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t78 _t8} · makes List$String
  let _t8 = call show$Int _t7  ; Δ{_t6 xs} · makes String
  let _t80 = con Cons _t78 _t79  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t78 _t79 _t8} · moves{_t78 _t79} · makes List$String
  let _t81 = con Cons _t73 _t80  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t73 _t8 _t80} · moves{_t73 _t80} · makes List$String
  let _t82 = con Cons _t68 _t81  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t68 _t8 _t81} · moves{_t68 _t81} · makes List$String
  let _t83 = con Cons _t63 _t82  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t63 _t8 _t82} · moves{_t63 _t82} · makes List$String
  let _t84 = con Cons _t52 _t83  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t52 _t6 _t8 _t83} · moves{_t52 _t83} · makes List$String
  let _t85 = con Cons _t32 _t84  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t32 _t6 _t8 _t84} · moves{_t32 _t84} · makes List$String
  let _t86 = con Cons _t24 _t85  ; Δ{_t11 _t13 _t15 _t16 _t18 _t24 _t6 _t8 _t85} · moves{_t24 _t85} · makes List$String
  let _t87 = con Cons _t18 _t86  ; Δ{_t11 _t13 _t15 _t16 _t18 _t6 _t8 _t86} · moves{_t18 _t86} · makes List$String
  let _t88 = con Cons _t16 _t87  ; Δ{_t11 _t13 _t15 _t16 _t6 _t8 _t87} · moves{_t16 _t87} · makes List$String
  let _t89 = con Cons _t15 _t88  ; Δ{_t11 _t13 _t15 _t6 _t8 _t88} · moves{_t15 _t88} · makes List$String
  let _t9 = call twoChain 2  ; Δ{_t6 _t8 xs}
  let _t90 = con Cons _t13 _t89  ; Δ{_t11 _t13 _t6 _t8 _t89} · moves{_t13 _t89} · makes List$String
  let _t91 = con Cons _t11 _t90  ; Δ{_t11 _t6 _t8 _t90} · moves{_t11 _t90} · makes List$String
  let _t92 = con Cons _t8 _t91  ; Δ{_t6 _t8 _t91} · moves{_t8 _t91} · makes List$String
  let _t93 = con Cons _t6 _t92  ; Δ{_t6 _t92} · moves{_t6 _t92} · makes List$String
  let _t94 = rtcall axion_str_join " " _t93  ; Δ{_t93} · makes String
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let big = case _t4 of
  let xs = con Cons 1 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  ret - 0 x  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret case p of
  ret case p of
  ret case r of
  ret case r of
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
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
10 | classify k = if k == 1 then 10 else if k == 2 then 20 else if k == 3 then 30 else 0
107 |   putStrLn (strJoin " " [show (0 - 3), show (flipS 2), show (twoChain 2 / 10), show (hasBig xs), show (allSmall xs), show big, show (evens xs), show (bump [1, 2, 3]), show (keepState 0 [2, 3, 4] + classify 9), show (count [1, 2, 3] + prod [2, 3] + alt [5, 1] + twoAcc 0 1 [2]), show (same 1 [1, 200]) ++ show (same2 [1, 200]), show (case swap (P 1 2) of
16 | hasBig xs = case xs of
21 | allSmall xs = case xs of
26 | firstBig xs = case xs of
31 | evens xs = case xs of
36 | bump xs = case xs of
41 | total xs = case xs of
46 | flipS x = 0 - x
49 | count xs = case xs of
54 | prod xs = case xs of
59 | alt xs = case xs of
71 |   Cons y rest -> if n > 100 then Nil else Cons y rest
97 | keepState acc xs = case xs of
allSmall xs  =
alt xs  =
alt$own0 xs  =
axion_drop_Array _p  =
axion_drop_Either$String _p  =
axion_drop_Either$String$Bool _p  =
axion_drop_Either$String$Int _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
bump xs  =
bump$own0 xs  =
classify k  =
count xs  =
count$own0 xs  =
evens xs  =
firstBig xs  =
flipS x  =
hasBig xs  =
headOr xs  =
headOr$own0 xs  =
hint[AX0925]: `0 - 3` is the literal `-3`
hint[AX0925]: `0 - x` is `-x`
hint[AX0926]: this `if` chain tests `k` against 3 integers: it is a `case`
hint[AX0927]: `allSmall` walks its list as the prelude's `all` does
hint[AX0927]: `alt` walks its list as the prelude's `foldr` does
hint[AX0927]: `bump` walks its list as the prelude's `map` does
hint[AX0927]: `count` walks its list as the prelude's `length` does
hint[AX0927]: `evens` walks its list as the prelude's `filter` does
hint[AX0927]: `firstBig` walks its list as the prelude's `find` does
hint[AX0927]: `hasBig` walks its list as the prelude's `any` does
hint[AX0927]: `keepState` walks its list as the prelude's `foldl` does
hint[AX0927]: `prod` walks its list as the prelude's `product` does
hint[AX0927]: `total` walks its list as the prelude's `sum` does
hint[AX0928]: this builds again the `Cons` it matched: it is `xs`
keepState acc xs  =
keepState$own1 acc xs  =
lenOf r  =
lenOf$own0 r  =
main  =
prod xs  =
prod$own0 xs  =
same n xs  =
same2 xs  =
show$Bool x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
swap p  =
swap$own0 p  =
total xs  =
twoAcc a b xs  =
twoAcc$own2 a b xs  =
twoChain k  =

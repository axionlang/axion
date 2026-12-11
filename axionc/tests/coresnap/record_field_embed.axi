


















              drop _t10 : List$Int
              drop _t13 : List$Int
              drop _t40 : String
              drop _t42 : String
              drop _t43 : String
              drop _t44 : String
              drop t : T
              let _d1000000 = putStrLn _t44  ; Δ{_t44 b c p}
              let _t37 = field inner t  ; Δ{b c p t}
              let _t38 = field xs _t37  ; Δ{b c p t}
              let _t39 = call sumL _t38  ; Δ{b c p t}
              let _t40 = showInt _t39  ; Δ{b c p t} · makes String
              let _t41 = field tag t  ; Δ{_t40 b c p t}
              let _t42 = showInt _t41  ; Δ{_t40 b c p} · makes String
              let _t43 = rtcall axion_strcat " " _t42  ; Δ{_t40 _t42 b c p} · makes String
              let _t44 = rtcall axion_strcat _t40 _t43  ; Δ{_t40 _t43 b c p} · makes String
              ret _d1000000  ; Δ{b c p}
            _ ->
          drop _t26 : String
          drop _t29 : String
          drop _t31 : String
          drop _t32 : String
          drop _t33 : String
          drop _t34 : String
          drop _t35 : String
          drop e : S
          drop p : tuple2$List$Int$Int skip{0}
          let _t21 = call sumL$own0 l  ; Δ{b c d e p t}
          let _t25 = call sumL$own0 d  ; Δ{b c d e p t} · moves{d}
          let _t26 = showInt _t25  ; Δ{b c e p t} · makes String
          let _t27 = field xs e  ; Δ{_t26 b c e p t}
          let _t28 = call sumL _t27  ; Δ{_t26 b c e p t}
          let _t29 = showInt _t28  ; Δ{_t26 b c e p t} · makes String
          let _t30 = field n e  ; Δ{_t26 _t29 b c e p t}
          let _t31 = showInt _t30  ; Δ{_t26 _t29 b c p t} · makes String
          let _t32 = rtcall axion_strcat " " _t31  ; Δ{_t26 _t29 _t31 b c p t} · makes String
          let _t33 = rtcall axion_strcat _t29 _t32  ; Δ{_t26 _t29 _t32 b c p t} · makes String
          let _t34 = rtcall axion_strcat " " _t33  ; Δ{_t26 _t33 b c p t} · makes String
          let _t35 = rtcall axion_strcat _t26 _t34  ; Δ{_t26 _t34 b c p t} · makes String
          let _t36 = putStrLn _t35  ; Δ{_t35 b c p t}
          ret + _t21 k  ; Δ{b c d e p t}
          ret case _t36 of
        (l, k) ->
        _ ->
      drop _t23 : String
      drop l
      drop l : List$Int
      drop s : S
      drop s : S
      drop vs
      drop vs
      drop vs
      drop vs
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let _t0 = call push s v  ; Δ{rest v} · moves{v} · makes S
      let _t0 = call push s v  ; Δ{} · makes S
      let _t0 = call push$own0 s v  ; Δ{rest v} · moves{v} · makes S
      let _t0 = call push$own0 s v  ; Δ{} · makes S
      let _t0 = call sumL t  ; Δ{}
      let _t0 = call sumL$own0 t  ; Δ{h t} · moves{t}
      let _t22 = case p of
      let _t23 = showInt _t22  ; Δ{b c d e p t} · makes String
      let _t24 = putStrLn _t23  ; Δ{_t23 b c d e p t}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret + h _t0  ; Δ{h}
      ret + h _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call pushAll$own0 _t0 rest  ; Δ{_t0} · moves{_t0} · makes S
      ret call pushAll$own0 _t0 rest  ; Δ{_t0} · moves{_t0} · makes S
      ret call pushAll$own0_1 _t0 rest  ; Δ{_t0 rest} · moves{_t0 rest} · makes S
      ret call pushAll$own0_1 _t0 rest  ; Δ{_t0 rest} · moves{_t0 rest} · makes S
      ret case _t24 of
    Cons h t ->
    Cons h t ->
    Cons v rest ->
    Cons v rest ->
    Cons v rest ->
    Cons v rest ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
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
   --> axionc/tests/fixtures/record_field_embed.axi:26:16
   --> axionc/tests/fixtures/record_field_embed.axi:31:10
   |
   |
   |                ^ this is `foldl` with a function of the accumulator and the element
   |          ^ this is `sum`
  ; Δ{b c d e p t}
  ; Δ{b c d e p t}
  ; Δ{b c d e p t}
  ; Δ{b c p t}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `foldl (\acc v -> …) … vs` reads (or consumes) the list the same way, natively too
  = help: `sum l` reads (or consumes) the list the same way, natively too
  drop _t12 : String
  drop _t15 : String
  drop _t16 : String
  drop _t17 : String
  drop _t18 : String
  drop _t19 : String
  drop _t9 : String
  drop b : S skip{0}
  drop c : S skip{0}
  drop s : S
  else
  else
  let $embedfield0 = field xs _t0  ; Δ{}
  let $embedfield0 = field xs s  ; Δ{}
  let $embedfield0 = field xs s  ; Δ{}
  let $embedfield0 = field xs s  ; Δ{}
  let $embedfield0 = field xs s  ; Δ{}
  let $embedfield0 = field xs s  ; Δ{}
  let _d1000000 = update s { xs = _t1 n = _t3}  ; Δ{_t1} · moves{_t1} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field inner t  ; Δ{}
  let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t1 = con Cons 3 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons v _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons v _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons v _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = field n s  ; Δ{_t0}
  let _t10 = field xs b  ; Δ{_t9 b c d e p t}
  let _t11 = call sumL _t10  ; Δ{_t9 b c d e p t}
  let _t12 = showInt _t11  ; Δ{_t9 b c d e p t} · makes String
  let _t13 = field xs c  ; Δ{_t12 _t9 b c d e p t}
  let _t14 = call sumL _t13  ; Δ{_t12 _t9 b c d e p t}
  let _t15 = showInt _t14  ; Δ{_t12 _t9 b c d e p t} · makes String
  let _t16 = rtcall axion_strcat " " _t15  ; Δ{_t12 _t15 _t9 b c d e p t} · makes String
  let _t17 = rtcall axion_strcat _t12 _t16  ; Δ{_t12 _t16 _t9 b c d e p t} · makes String
  let _t18 = rtcall axion_strcat " " _t17  ; Δ{_t17 _t9 b c d e p t} · makes String
  let _t19 = rtcall axion_strcat _t9 _t18  ; Δ{_t18 _t9 b c d e p t} · makes String
  let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = field n s  ; Δ{_t1}
  let _t2 = field n s  ; Δ{_t1}
  let _t2 = field n s  ; Δ{_t1}
  let _t20 = putStrLn _t19  ; Δ{_t19 b c d e p t}
  let _t3 = + _t2 1  ; Δ{_t1}
  let _t3 = + _t2 1  ; Δ{_t1}
  let _t3 = + _t2 1  ; Δ{_t1}
  let _t3 = con Cons 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = con Nil  ; Δ{a b c d p t} · makes List$Int
  let _t5 = con Cons 6 _t4  ; Δ{_t4 a b c d p t} · moves{_t4} · makes List$Int
  let _t6 = con Cons 5 _t5  ; Δ{_t5 a b c d p t} · moves{_t5} · makes List$Int
  let _t7 = con Cons 4 _t6  ; Δ{_t6 a b c d p t} · moves{_t6} · makes List$Int
  let _t8 = call sumL$own0 a  ; Δ{a b c d e p t} · moves{a}
  let _t9 = showInt _t8  ; Δ{b c d e p t} · makes String
  let a = call consField s 10  ; Δ{s} · makes List$Int
  let b = call rebuild s 20  ; Δ{a s} · makes S
  let c = call push s 30  ; Δ{a b s} · makes S
  let d = call deep t 40  ; Δ{a b c p t} · makes List$Int
  let e = call pushAll$own1 c _t7  ; Δ{_t7 a b c d p t} · moves{_t7} · makes S
  let p = call pair s  ; Δ{a b c s} · makes tuple2$List$Int$Int
  let s = record S { xs = _t3 n = 0}  ; Δ{_t3} · moves{_t3} · makes S
  let t = record T { inner = s tag = 7}  ; Δ{a b c p s} · moves{s} · makes T
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_S _dd0  ; Δ{}
  ret case _t20 of
  ret case l of
  ret case l of
  ret case vs of
  ret case vs of
  ret case vs of
  ret case vs of
  ret con Cons v _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret con Cons v _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  ret if _dd1 then
  ret if _dd1 then
  ret record S { xs = _t1 n = _t3}  ; Δ{_t1} · moves{_t1} · makes S
  ret rtcall axion_array_free _p  ; Δ{}
  ret tuple _t0 _t1  ; Δ{_t0} · moves{_t0} · makes heap
  ret update s { xs = _t1 n = _t3}  ; Δ{_t1} · moves{_t1} · makes heap
26 | pushAll s vs = case vs of
31 | sumL l = case l of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_S _p  =
axion_drop_T _p  =
axion_drop_tuple2$List$Int$Int _p  =
consField s v  =
deep t v  =
hint[AX0927]: `pushAll` walks its list as the prelude's `foldl` does
hint[AX0927]: `sumL` walks its list as the prelude's `sum` does
main  =
pair s  =
push s v  =
push$own0 s v  =
pushAll s vs  =
pushAll$own0 s vs  =
pushAll$own0_1 s vs  =
pushAll$own1 s vs  =
rebuild s v  =
sumL l  =
sumL$own0 l  =

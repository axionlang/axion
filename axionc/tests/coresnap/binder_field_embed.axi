

























          drop _t13 : tuple2$String$List$Int
          let $embedfield0 = field name d  ; Δ{}
          let _d1000001 = + _t14 _t15  ; Δ{_t13 l}
          let _t0 = rtcall axion_strcat $embedfield0 ""  ; Δ{} · makes String
          let _t14 = rtcall axion_str_len a  ; Δ{_t13 l}
          let _t15 = call sumL b  ; Δ{_t13 l}
          ret _d1000001  ; Δ{l}
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$String
          ret con Nothing  ; Δ{} · makes Maybe$String
        (a, b) ->
        Cons d _ ->
        _ ->
        drop c : C
        let $embedfield0 = field tags c  ; Δ{_t3}
        let $embedfield1 = field name c  ; Δ{}
        let _t2 = call dropC w rest  ; Δ{c rest} · moves{rest} · makes List$C
        let _t2 = field cid c  ; Δ{}
        let _t3 = rtcall axion_strcat $embedfield1 ""  ; Δ{} · makes String
        let _t4 = call axion_copy_List$Int $embedfield0  ; Δ{_t3} · makes List$Int
        let _t5 = record C { cid = _t2 name = _t3 tags = _t4}  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes C
        ret call pick w rest  ; Δ{} · makes Maybe$C
        ret con Cons c _t2  ; Δ{_t2 c} · moves{_t2 c} · makes List$C
        ret con Just _t5  ; Δ{_t5} · moves{_t5} · makes Maybe$C
        ret rest  ; Δ{rest} · moves{rest}
      drop _t0
      drop _t0
      drop _t16 : String
      drop _t18 : String
      drop _t19 : String
      drop _t21 : String
      drop _t23 : String
      drop _t24 : String
      drop _t25 : String
      drop _t26 : String
      drop _t27 : String
      drop _t28 : String
      drop _t29 : String
      drop _t6 : List$Int
      drop c : C skip{2}
      drop cs
      drop cs
      drop d : String
      drop l
      drop l
      drop l : List$C
      drop l : List$String
      drop m
      drop m
      drop s : String
      else
      else
      let $embedfield0 = field name c  ; Δ{}
      let $embedfield0 = field tags c  ; Δ{_t1}
      let $embedfield1 = field name c  ; Δ{}
      let _d1000000 = putStrLn _t29  ; Δ{_t29}
      let _t0 = call sumL t  ; Δ{}
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t0 = field cid c  ; Δ{c rest}
      let _t0 = field cid c  ; Δ{c r}
      let _t0 = field cid c  ; Δ{}
      let _t0 = field cid c  ; Δ{}
      let _t0 = rtcall axion_str_len s  ; Δ{r s}
      let _t0 = rtcall axion_str_len s  ; Δ{}
      let _t0 = rtcall axion_strcat $embedfield0 ""  ; Δ{} · makes String
      let _t1 = * _t0 100  ; Δ{c r}
      let _t1 = * _t0 100  ; Δ{}
      let _t1 = == _t0 w  ; Δ{c rest}
      let _t1 = == _t0 w  ; Δ{}
      let _t1 = call dropC w cs  ; Δ{c} · makes List$C
      let _t1 = call lens r  ; Δ{}
      let _t1 = call lens$own0 r  ; Δ{r} · moves{r}
      let _t1 = call names rest  ; Δ{_t0} · makes List$String
      let _t1 = rtcall axion_strcat $embedfield1 ""  ; Δ{} · makes String
      let _t10 = * _t9 1000  ; Δ{c}
      let _t10 = * _t9 1000  ; Δ{}
      let _t10 = call mk 4 "bcd"  ; Δ{_t9} · makes C
      let _t11 = con Nil  ; Δ{_t10 _t9} · makes List$C
      let _t12 = con Cons _t10 _t11  ; Δ{_t10 _t11 _t9} · moves{_t10 _t11} · makes List$C
      let _t13 = call firstPair l  ; Δ{l} · makes tuple2$String$List$Int
      let _t16 = showInt pairLen  ; Δ{l n s} · makes String
      let _t17 = call lens$own0 n  ; Δ{_t16 l n s} · moves{n}
      let _t18 = showInt _t17  ; Δ{_t16 l s} · makes String
      let _t19 = call fromMaybe$String "" s  ; Δ{_t16 _t18 l s} · moves{s} · makes String
      let _t2 = * 10 _t1  ; Δ{}
      let _t2 = * 10 _t1  ; Δ{}
      let _t2 = call axion_copy_List$Int $embedfield0  ; Δ{_t1} · makes List$Int
      let _t2 = field name c  ; Δ{c r}
      let _t2 = field name c  ; Δ{}
      let _t20 = rtcall axion_str_len _t19  ; Δ{_t16 _t18 _t19 l}
      let _t21 = showInt _t20  ; Δ{_t16 _t18 l} · makes String
      let _t22 = call total$own0 l  ; Δ{_t16 _t18 _t21 l} · moves{l}
      let _t23 = showInt _t22  ; Δ{_t16 _t18 _t21} · makes String
      let _t24 = rtcall axion_strcat " " _t23  ; Δ{_t16 _t18 _t21 _t23} · makes String
      let _t25 = rtcall axion_strcat _t21 _t24  ; Δ{_t16 _t18 _t21 _t24} · makes String
      let _t26 = rtcall axion_strcat " " _t25  ; Δ{_t16 _t18 _t25} · makes String
      let _t27 = rtcall axion_strcat _t18 _t26  ; Δ{_t16 _t18 _t26} · makes String
      let _t28 = rtcall axion_strcat " " _t27  ; Δ{_t16 _t27} · makes String
      let _t29 = rtcall axion_strcat _t16 _t28  ; Δ{_t16 _t28} · makes String
      let _t3 = rtcall axion_str_len _t2  ; Δ{c r}
      let _t3 = rtcall axion_str_len _t2  ; Δ{}
      let _t4 = * _t3 10  ; Δ{c r}
      let _t4 = * _t3 10  ; Δ{}
      let _t5 = + _t1 _t4  ; Δ{c r}
      let _t5 = + _t1 _t4  ; Δ{}
      let _t6 = field tags c  ; Δ{c r}
      let _t6 = field tags c  ; Δ{}
      let _t7 = call sumL _t6  ; Δ{c r}
      let _t7 = call sumL _t6  ; Δ{}
      let _t8 = + _t5 _t7  ; Δ{c r}
      let _t8 = + _t5 _t7  ; Δ{}
      let _t9 = call mk 3 "a"  ; Δ{} · makes C
      let _t9 = call total r  ; Δ{}
      let _t9 = call total$own0 r  ; Δ{c r} · moves{r}
      let l = con Cons _t9 _t12  ; Δ{_t12 _t9} · moves{_t12 _t9} · makes List$C
      let n = call names l  ; Δ{l} · makes List$String
      let pairLen = case _t13 of
      let s = call second l  ; Δ{l n} · makes Maybe$String
      ret + _t0 _t2  ; Δ{}
      ret + _t0 _t2  ; Δ{}
      ret + _t8 _t10  ; Δ{c}
      ret + _t8 _t10  ; Δ{}
      ret + h _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret callclo f x  ; Δ{x} · moves{x}
      ret case $nf1 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons c _t1  ; Δ{_t1 c} · moves{_t1 c} · makes List$C
      ret con Nil  ; Δ{} · makes List$C
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$C
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret cs  ; Δ{}
      ret d  ; Δ{}
      ret if _t1 then
      ret if _t1 then
      ret tuple "" _t0  ; Δ{_t0} · moves{_t0} · makes heap
      ret tuple _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes heap
    Cons _ $nf1 ->
    Cons c _ ->
    Cons c r ->
    Cons c r ->
    Cons c rest ->
    Cons c rest ->
    Cons c rest ->
    Cons h t ->
    Cons s r ->
    Cons s r ->
    Just c ->
    Just x ->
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
    Nothing ->
    _ ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_C _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_C _dd0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$C _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
   --> axionc/tests/fixtures/binder_field_embed.axi:34:12
   --> axionc/tests/fixtures/binder_field_embed.axi:45:10
   |
   |
   |            ^ this is `map` with a function of the element
   |          ^ this is `sum`
  ; Δ{_t0}
  ; Δ{_t13 l}
  ; Δ{c rest}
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
  = help: `map (\c -> …) cs` reads (or consumes) the list the same way, natively too
  = help: `sum l` reads (or consumes) the list the same way, natively too
  drop _t0
  drop _t7 : String
  else
  else
  else
  else
  else
  else
  let _d1000000 = call maybe$String$String d _t0 m  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call mk 1 "ab"  ; Δ{} · makes C
  let _t0 = call pick w cs  ; Δ{} · makes Maybe$C
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = rtcall axion_strcat s "!"  ; Δ{} · makes String
  let _t1 = call mk 2 "xyz"  ; Δ{_t0} · makes C
  let _t1 = con Nil  ; Δ{_t0} · makes List$Int
  let _t2 = con Cons i _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$C
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$C
  let _t3 = con Cons i _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$C
  let _t5 = call toFront 2 _t4  ; Δ{_t4} · moves{_t4} · makes List$C
  let _t6 = call total$own0 _t5  ; Δ{_t5} · moves{_t5}
  let _t7 = showInt _t6  ; Δ{} · makes String
  let _t8 = putStrLn _t7  ; Δ{_t7}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret case _t0 of
  ret case _t8 of
  ret case cs of
  ret case cs of
  ret case cs of
  ret case cs of
  ret case cs of
  ret case l of
  ret case l of
  ret case l of
  ret case l of
  ret case l of
  ret case m of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret record C { cid = i name = _t0 tags = _t3}  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes C
  ret rtcall axion_array_free _p  ; Δ{}
  ret x  ; Δ{}
34 | names cs = case cs of
45 | sumL l = case l of
axion_drop_Array _p  =
axion_drop_C _p  =
axion_drop_C_skip_2 _p  =
axion_drop_List _p  =
axion_drop_List$C _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$C _p  =
axion_drop_Maybe$String _p  =
axion_drop_tuple2$String$List$Int _p  =
dropC w cs  =
firstPair cs  =
fromMaybe$String d m  =
hint[AX0927]: `names` walks its list as the prelude's `map` does
hint[AX0927]: `sumL` walks its list as the prelude's `sum` does
lam$0 [env ]x  =
lens l  =
lens$own0 l  =
main  =
maybe$String$String d f m  =
mk i s  =
names cs  =
pick w cs  =
second cs  =
sumL l  =
toFront w cs  =
total l  =
total$own0 l  =

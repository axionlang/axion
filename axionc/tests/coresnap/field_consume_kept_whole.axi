


































              drop _t29 : Inner
              drop _t38 : String
              drop p : tuple2$W$Int skip{0}
              let _d1000000 = putStrLn _t38  ; Δ{_t38 p w5}
              let _t37 = call local 3  ; Δ{p w5}
              let _t38 = call show$Int _t37  ; Δ{p w5} · makes String
              ret _d1000000  ; Δ{p w5}
            _ ->
          drop _t25 : String
          drop _t28 : String
          drop _t31 : String
          drop _t32 : String
          drop _t33 : String
          drop _t34 : String
          drop _t35 : String
          drop w5 : W skip{1}
          let _t24 = field cs w5  ; Δ{p w5}
          let _t25 = call names _t24  ; Δ{p w5} · makes String
          let _t26 = field inner w5  ; Δ{_t25 p w5}
          let _t27 = field items _t26  ; Δ{_t25 p w5}
          let _t28 = call names _t27  ; Δ{_t25 p w5} · makes String
          let _t29 = field inner w5  ; Δ{_t25 _t28 p w5}
          let _t30 = field tag _t29  ; Δ{_t25 _t28 p w5}
          let _t31 = call show$Int _t30  ; Δ{_t25 _t28 p w5} · makes String
          let _t32 = rtcall axion_strcat " " _t31  ; Δ{_t25 _t28 _t31 p w5} · makes String
          let _t33 = rtcall axion_strcat _t28 _t32  ; Δ{_t25 _t28 _t32 p w5} · makes String
          let _t34 = rtcall axion_strcat " " _t33  ; Δ{_t25 _t33 p w5} · makes String
          let _t35 = rtcall axion_strcat _t25 _t34  ; Δ{_t25 _t34 p w5} · makes String
          let _t36 = putStrLn _t35  ; Δ{_t35 p w5}
          ret case _t36 of
        _ ->
        drop c : C
        let _t3 = call keep rest  ; Δ{c rest} · moves{rest} · makes List$C
        ret call keep rest  ; Δ{rest} · moves{rest} · makes List$C
        ret con Cons c _t3  ; Δ{_t3 c} · moves{_t3 c} · makes List$C
      drop _t13 : String
      drop _t15 : String
      drop _t18 : String
      drop _t19 : String
      drop _t20 : String
      drop _t21 : String
      drop _t22 : String
      drop c : C
      drop kept : Maybe$C
      drop kept : Maybe$C
      drop s : String
      drop s : String
      drop ws
      drop ws : List$Int
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      else
      let _d1000000 = + _t4 _t6  ; Δ{k kept}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call total rest  ; Δ{}
      let _t0 = call total$own0 rest  ; Δ{rest w} · moves{rest}
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$C
      let _t0 = field cid c  ; Δ{c rest}
      let _t0 = field cid c  ; Δ{}
      let _t0 = field cname c  ; Δ{c rest}
      let _t0 = field cname c  ; Δ{}
      let _t1 = call ids rest  ; Δ{} · makes List$Int
      let _t1 = call ids$own0 rest  ; Δ{rest} · moves{rest} · makes List$Int
      let _t1 = rtcall axion_str_len _t0  ; Δ{c rest}
      let _t1 = rtcall axion_strcat _t0 ""  ; Δ{} · makes String
      let _t13 = call show$Int k  ; Δ{p w5} · makes String
      let _t14 = field n w5  ; Δ{_t13 p w5}
      let _t15 = call show$Int _t14  ; Δ{_t13 p w5} · makes String
      let _t16 = field cs w5  ; Δ{_t13 _t15 p w5}
      let _t17 = call length _t16  ; Δ{_t13 _t15 p w5}
      let _t18 = call show$Int _t17  ; Δ{_t13 _t15 p w5} · makes String
      let _t19 = rtcall axion_strcat " " _t18  ; Δ{_t13 _t15 _t18 p w5} · makes String
      let _t2 = == _t1 0  ; Δ{c rest}
      let _t2 = call nameList rest  ; Δ{_t1} · makes List$String
      let _t20 = rtcall axion_strcat _t15 _t19  ; Δ{_t13 _t15 _t19 p w5} · makes String
      let _t21 = rtcall axion_strcat " " _t20  ; Δ{_t13 _t20 p w5} · makes String
      let _t22 = rtcall axion_strcat _t13 _t21  ; Δ{_t13 _t21 p w5} · makes String
      let _t23 = putStrLn _t22  ; Δ{_t22 p w5}
      let _t4 = rtcall axion_str_len s  ; Δ{k kept s}
      let _t5 = field cname k  ; Δ{k kept}
      let _t6 = rtcall axion_str_len _t5  ; Δ{k kept}
      let w5 = call deep w4  ; Δ{p} · makes W
      ret + 1 _t0  ; Δ{}
      ret + w _t0  ; Δ{w}
      ret + w _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret acc  ; Δ{}
      ret call reverseOnto$C ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$C
      ret case _t23 of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$String
      ret con Nil  ; Δ{} · makes List$C
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret if _t2 then
      ret w  ; Δ{}
    (w4, k) ->
    Cons c rest ->
    Cons c rest ->
    Cons c rest ->
    Cons c rest ->
    Cons w rest ->
    Cons w rest ->
    Cons y ys ->
    Cons y ys ->
    Just k ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    _ ->
    drop _t2 : String
    let _d1000000 = rtcall axion_strcat "c" _t2  ; Δ{_t2} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_C _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = call show$Int i  ; Δ{} · makes String
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret call axion_drop_C _dd0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$C _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret rtcall axion_strcat "" ""  ; Δ{} · makes String
    ret w  ; Δ{}
    ret w  ; Δ{}
    ret w  ; Δ{}
    ret w  ; Δ{}
   --> axionc/tests/fixtures/field_consume_kept_whole.axi:19:10
   --> axionc/tests/fixtures/field_consume_kept_whole.axi:24:12
   --> axionc/tests/fixtures/field_consume_kept_whole.axi:32:15
   |
   |
   |
   |               ^ this is `map` with a function of the element
   |            ^ this is `sum`
   |          ^ this is `map` with a function of the element
  ; Δ{c rest}
  ; Δ{kept s}
  ; Δ{p w5}
  ; Δ{p w5}
  ; Δ{p}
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
  = help: `map (\c -> …) xs` reads (or consumes) the list the same way, natively too
  = help: `map (\c -> …) xs` reads (or consumes) the list the same way, natively too
  = help: `sum ws` reads (or consumes) the list the same way, natively too
  drop _t1 : List$C
  drop _t1 : List$C
  drop _t1 : List$C
  drop _t3 : String
  drop w : W
  drop w : W
  drop xs : List$String
  else
  else
  else
  else
  else
  else
  else
  else
  let $embedfield0 = field cname c  ; Δ{c}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field items _t0  ; Δ{}
  let $updfield1 = field cs w  ; Δ{}
  let $updfield1 = field cs w  ; Δ{}
  let $updfield1 = field cs w  ; Δ{}
  let $updfield1 = field cs w  ; Δ{}
  let $updfield1c0 = call axion_copy_List$C $updfield1  ; Δ{} · makes List$C
  let $updfield1c0 = call axion_copy_List$C $updfield1  ; Δ{} · makes List$C
  let $updfield1c0 = call axion_copy_List$C $updfield1  ; Δ{} · makes List$C
  let $updfield1c0 = call axion_copy_List$C $updfield1  ; Δ{} · makes List$C
  let $updfield2 = field inner w  ; Δ{$updfield1c0}
  let $updfield2 = field inner w  ; Δ{$updfield1c0}
  let $updfield2 = field inner w  ; Δ{$updfield1c0}
  let $updfield2 = field inner w  ; Δ{$updfield1c0}
  let $updfield2c1 = call axion_copy_Inner $updfield2  ; Δ{$updfield1c0} · makes Inner
  let $updfield2c1 = call axion_copy_Inner $updfield2  ; Δ{$updfield1c0} · makes Inner
  let $updfield2c1 = call axion_copy_Inner $updfield2  ; Δ{$updfield1c0} · makes Inner
  let $updfield2c1 = call axion_copy_Inner $updfield2  ; Δ{$updfield1c0} · makes Inner
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = update w { n = _t1 inner = $updfield2c1 cs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_W _dd0  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$C _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t0 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t0 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t0 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t0 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t0 = call mk 1  ; Δ{} · makes C
  let _t0 = call nameList xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$C
  let _t0 = field inner w  ; Δ{}
  let _t0 = field n w  ; Δ{}
  let _t0 = field n w  ; Δ{}
  let _t0 = rtcall axion_strcat $embedfield0 ""  ; Δ{c} · makes String
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = == i 2  ; Δ{}
  let _t1 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t1 = call keep _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  let _t1 = call keep _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  let _t1 = call keep _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  let _t1 = call keep _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  let _t1 = call mk 2  ; Δ{_t0} · makes C
  let _t1 = call reverse$C _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  let _t1 = con Nil  ; Δ{_t0 c} · makes List$String
  let _t10 = con Cons _t8 _t9  ; Δ{_t6 _t7 _t8 _t9} · moves{_t8 _t9} · makes List$C
  let _t11 = con Cons _t7 _t10  ; Δ{_t10 _t6 _t7} · moves{_t10 _t7} · makes List$C
  let _t12 = con Inner _t11 9  ; Δ{_t11 _t6} · moves{_t11} · makes Inner
  let _t2 = call ids$own0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = call keep _t1  ; Δ{_t1} · moves{_t1} · makes List$C
  let _t2 = call length _t1  ; Δ{_t1}
  let _t2 = call mk 3  ; Δ{_t0 _t1} · makes C
  let _t2 = call total$own0 xs  ; Δ{xs} · moves{xs}
  let _t2 = con Cons "!" _t1  ; Δ{_t0 _t1 c} · moves{_t1} · makes List$String
  let _t2 = field n w  ; Δ{}
  let _t2 = field n w  ; Δ{}
  let _t3 = + _t2 k  ; Δ{}
  let _t3 = + _t2 k  ; Δ{}
  let _t3 = > _t2 2  ; Δ{}
  let _t3 = call ids$own0 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = call show$Int _t2  ; Δ{} · makes String
  let _t3 = con Cons _t0 _t2  ; Δ{_t0 _t2 c} · moves{_t0 _t2} · makes List$String
  let _t3 = con Nil  ; Δ{_t0 _t1 _t2} · makes List$C
  let _t3 = if _t1 then
  let _t4 = > k 0  ; Δ{}
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t1 _t2 _t3} · moves{_t2 _t3} · makes List$C
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let _t4 = update w { n = _t3 inner = $updfield2c1 cs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let _t4 = update w { n = _t3 inner = $updfield2c1 cs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let _t5 = con Cons _t1 _t4  ; Δ{_t0 _t1 _t4} · moves{_t1 _t4} · makes List$C
  let _t6 = con Cons _t0 _t5  ; Δ{_t0 _t5} · moves{_t0 _t5} · makes List$C
  let _t7 = call mk 4  ; Δ{_t6} · makes C
  let _t8 = call mk 2  ; Δ{_t6 _t7} · makes C
  let _t9 = con Nil  ; Δ{_t6 _t7 _t8} · makes List$C
  let c = call mk i  ; Δ{} · makes C
  let k = call length _t1  ; Δ{_t1}
  let k = call length _t1  ; Δ{_t1}
  let k = call total$own0 _t2  ; Δ{_t2} · moves{_t2}
  let k = call total$own0 _t3  ; Δ{_t3} · moves{_t3}
  let kept = con Just c  ; Δ{c s} · moves{c} · makes Maybe$C
  let p = call withCount w3  ; Δ{w3} · moves{w3} · makes tuple2$W$Int
  let s = call strConcat$own0 _t3  ; Δ{_t3 c} · moves{_t3} · makes String
  let w0 = con W _t6 _t12 7  ; Δ{_t12 _t6} · moves{_t12 _t6} · makes W
  let w1 = call overview w0  ; Δ{w0} · moves{w0} · makes W
  let w2 = call check w1  ; Δ{w1} · moves{w1} · makes W
  let w3 = call passOn$own0 w2  ; Δ{w2} · moves{w2} · makes W
  let xs = call ids$own0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_Inner _dd1  ; Δ{}
  ret call axion_drop_List$C _dd0  ; Δ{}
  ret call axion_drop_List$C _dd0  ; Δ{}
  ret call bumpN$own0 _t4  ; Δ{_t4} · moves{_t4} · makes W
  ret call bumpN$own0 _t4  ; Δ{_t4} · moves{_t4} · makes W
  ret call reverseOnto$C xs _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret case _t4 of
  ret case kept of
  ret case p of
  ret case ws of
  ret case ws of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con C i _t3  ; Δ{} · makes C
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t3 then
  ret if _t4 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret tuple w k  ; Δ{} · makes heap
  ret update w { n = _t1 inner = $updfield2c1 cs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
19 | ids xs = case xs of
24 | total ws = case ws of
32 | nameList xs = case xs of
axion_drop_Array _p  =
axion_drop_C _p  =
axion_drop_Inner _p  =
axion_drop_List _p  =
axion_drop_List$C _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$C _p  =
axion_drop_W _p  =
axion_drop_W_skip_1 _p  =
axion_drop_tuple2$W$Int _p  =
bumpN w  =
bumpN$own0 w  =
check w  =
deep w  =
hint[AX0927]: `ids` walks its list as the prelude's `map` does
hint[AX0927]: `nameList` walks its list as the prelude's `map` does
hint[AX0927]: `total` walks its list as the prelude's `sum` does
ids xs  =
ids$own0 xs  =
keep xs  =
length xs  =
local i  =
main  =
mk i  =
nameList xs  =
names xs  =
overview w  =
passOn w  =
passOn$own0 w  =
reverse$C xs  =
reverseOnto$C xs acc  =
show$Int x  =
strConcat xs  =
strConcat$own0 xs  =
total ws  =
total$own0 ws  =
withCount w  =

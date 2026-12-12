

















                      drop _t14 : String
                      drop _t15 : List$Int
                      drop _t24 : String
                      drop _t7 : String
                      drop _t8 : List$Int
                      let _d1000000 = putStrLn _t24  ; Δ{_t24 m2 p}
                      let _t23 = 0  ; Δ{m2 p}
                      let _t24 = call pick _t23 1  ; Δ{m2 p} · makes String
                      ret _d1000000  ; Δ{m2 p}
                    _ ->
                  drop _t21 : String
                  let _t20 = 1  ; Δ{m2 p}
                  let _t21 = call pick _t20 1  ; Δ{m2 p} · makes String
                  let _t22 = putStrLn _t21  ; Δ{_t21 m2 p}
                  ret case _t22 of
                _ ->
              drop _t17 : String
              drop _t18 : String
              drop p : Pair skip{0 1}
              let _t14 = field pname p  ; Δ{m2 p}
              let _t15 = field ptags p  ; Δ{m2 p}
              let _t16 = call sumL _t15  ; Δ{m2 p}
              let _t17 = showInt _t16  ; Δ{m2 p} · makes String
              let _t18 = rtcall axion_strcat _t14 _t17  ; Δ{_t17 m2 p} · makes String
              let _t19 = putStrLn _t18  ; Δ{_t18 m2 p}
              let p = call split 7  ; Δ{m2} · makes Pair
              ret case _t19 of
            _ ->
          drop _t12 : String
          let _t12 = call three 5  ; Δ{m2} · makes String
          let _t13 = putStrLn _t12  ; Δ{_t12 m2}
          ret case _t13 of
        _ ->
      drop _t10 : String
      drop _t9 : String
      drop m2 : Mon skip{0 1}
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call sumL t  ; Δ{}
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t10 = rtcall axion_strcat _t7 _t9  ; Δ{_t9 m2} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10 m2}
      let _t5 = con Nil  ; Δ{} · makes List$Int
      let _t6 = con Cons 3 _t5  ; Δ{_t5} · moves{_t5} · makes List$Int
      let _t7 = field name m2  ; Δ{m2}
      let _t8 = field tags m2  ; Δ{m2}
      let _t9 = call show$List$Int _t8  ; Δ{m2} · makes String
      let m2 = con Mon "two" _t6 4 "y"  ; Δ{_t6} · moves{_t6} · makes Mon
      ret + h _t0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t11 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    Cons h t ->
    Cons y ys ->
    Nil ->
    Nil ->
    _ ->
    drop a : String
    drop z : String
    let _d1000000 = a  ; Δ{m}
    let _d1000001 = z  ; Δ{m}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{m}
    ret _d1000001  ; Δ{m}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  --> axionc/tests/fixtures/field_group_moveout.axi:8:10
  ; Δ{m2 p}
  ; Δ{m2 p}
  ; Δ{m2}
  ; Δ{m2}
  ; Δ{m}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `sum l` reads (or consumes) the list the same way, natively too
  drop _t0 : List$String
  drop _t1 : String
  drop _t10 : String
  drop _t11 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t3 : String
  drop a : String
  drop m : Mon
  drop m : Mon skip{0 1 3}
  drop m : Mon skip{0 1}
  drop m : Mon skip{0 3}
  drop t : List$Int
  drop z : String
  else
  else
  else
  else
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat a _t11  ; Δ{_t11 m} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+24  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field name m  ; Δ{}
  let _t0 = field name m  ; Δ{}
  let _t0 = showInt k  ; Δ{} · makes String
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = field tags m  ; Δ{}
  let _t1 = field tags m  ; Δ{}
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = showInt _t9  ; Δ{m} · makes String
  let _t11 = rtcall axion_strcat z _t10  ; Δ{_t10 m} · makes String
  let _t2 = + k 1  ; Δ{_t0}
  let _t2 = call show$List$Int _t1  ; Δ{} · makes String
  let _t2 = call show$List$Int _t1  ; Δ{} · makes String
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons k _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = call label$own0 m  ; Δ{m} · moves{m} · makes String
  let _t3 = con Nil  ; Δ{_t0} · makes List$Int
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let _t5 = con Cons k _t4  ; Δ{_t0 _t4} · moves{_t4} · makes List$Int
  let _t6 = * k 2  ; Δ{_t0 _t5}
  let _t7 = call sumL t  ; Δ{m}
  let _t8 = + _t7 n  ; Δ{m}
  let _t9 = + _t8 w  ; Δ{m}
  let a = field name m  ; Δ{m}
  let a = field name m  ; Δ{m}
  let a = field name m  ; Δ{m}
  let m = con Mon "left" _t2 k "right"  ; Δ{_t2} · moves{_t2} · makes Mon
  let m = con Mon "one" _t2 3 "x"  ; Δ{_t2} · moves{_t2} · makes Mon
  let m = con Mon "p" _t1 k "q"  ; Δ{_t1} · moves{_t1} · makes Mon
  let m = con Mon _t0 _t5 _t6 "s"  ; Δ{_t0 _t5} · moves{_t0 _t5} · makes Mon
  let n = field num m  ; Δ{m}
  let t = field tags m  ; Δ{m}
  let t = field tags m  ; Δ{m}
  let w = + k 1  ; Δ{m}
  let z = field sym m  ; Δ{m}
  let z = field sym m  ; Δ{m}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 m} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret case _t4 of
  ret case l of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if b then
  ret record Pair { pname = a ptags = t}  ; Δ{m} · makes Pair
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  |
  |          ^ this is `sum`
8 | sumL l = case l of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Mon _p  =
axion_drop_Mon_skip_0_1 _p  =
axion_drop_Mon_skip_0_3 _p  =
axion_drop_Pair _p  =
hint[AX0927]: `sumL` walks its list as the prelude's `sum` does
label m  =
label$own0 m  =
main  =
pick b k  =
show$Int x  =
show$List$Int xs  =
showListItems$Int xs  =
split k  =
sumL l  =
three k  =























              drop _t32 : String
              let _d1000000 = putStrLn _t32  ; Δ{_t32}
              let _t26 = con Nil  ; Δ{} · makes List$Int
              let _t27 = con Cons 5 _t26  ; Δ{_t26} · moves{_t26} · makes List$Int
              let _t28 = con Cons 3 _t27  ; Δ{_t27} · moves{_t27} · makes List$Int
              let _t29 = con Cons 1 _t28  ; Δ{_t28} · moves{_t28} · makes List$Int
              let _t30 = call delete$Int 3 _t29  ; Δ{_t29} · moves{_t29} · makes List$Int
              let _t31 = call sum$own0 _t30  ; Δ{_t30} · moves{_t30}
              let _t32 = showInt _t31  ; Δ{} · makes String
              ret _d1000000  ; Δ{}
            _ ->
          drop _t24 : String
          let _t18 = showInt 4  ; Δ{} · makes String
          let _t19 = showInt 55  ; Δ{_t18} · makes String
          let _t20 = con Nil  ; Δ{_t18 _t19} · makes List$String
          let _t21 = con Cons _t19 _t20  ; Δ{_t18 _t19 _t20} · moves{_t19 _t20} · makes List$String
          let _t22 = con Cons _t18 _t21  ; Δ{_t18 _t21} · moves{_t18 _t21} · makes List$String
          let _t23 = call dropShort _t22  ; Δ{_t22} · moves{_t22} · makes List$String
          let _t24 = call show$List$String$own0 _t23  ; Δ{_t23} · moves{_t23} · makes String
          let _t25 = putStrLn _t24  ; Δ{_t24}
          ret case _t25 of
        _ ->
        drop y : String
        drop y : String
        let _t1 = call delete$Int x ys  ; Δ{y ys} · moves{ys} · makes List$Int
        ret call dropShort ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call dropWhile$$short ys  ; Δ{ys} · moves{ys} · makes List$String
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y}
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$String
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$String
        ret ys  ; Δ{y ys} · moves{ys}
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t16 : String
      drop x
      drop x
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
      drop xs : List$String
      drop y : String
      drop y : String
      else
      else
      else
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = == x y  ; Δ{y ys}
      let _t0 = call short y  ; Δ{y ys}
      let _t0 = call show$String y  ; Δ{y ys} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = rtcall axion_str_len y  ; Δ{y ys}
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t1 = < _t0 2  ; Δ{y ys}
      let _t1 = call showArg$List$String a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$List$String$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = showInt 3  ; Δ{_t8 _t9} · makes String
      let _t11 = con Nil  ; Δ{_t10 _t8 _t9} · makes List$String
      let _t12 = con Cons _t10 _t11  ; Δ{_t10 _t11 _t8 _t9} · moves{_t10 _t11} · makes List$String
      let _t13 = con Cons _t9 _t12  ; Δ{_t12 _t8 _t9} · moves{_t12 _t9} · makes List$String
      let _t14 = con Cons _t8 _t13  ; Δ{_t13 _t8} · moves{_t13 _t8} · makes List$String
      let _t15 = call dropWhile$$short _t14  ; Δ{_t14} · moves{_t14} · makes List$String
      let _t16 = call show$List$String$own0 _t15  ; Δ{_t15} · moves{_t15} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16}
      let _t8 = showInt 1  ; Δ{} · makes String
      let _t9 = showInt 22  ; Δ{_t8} · makes String
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t17 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Just ys  ; Δ{ys} · moves{ys}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just a0 ->
    Just a0 ->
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
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  --> axionc/tests/fixtures/view_consumes_reclaim.axi:9:55
  ; Δ{y ys}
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
  = help: the scrutinee is the same value; building it again allocates a copy
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t6 : String
  else
  else
  else
  else
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = showInt 1  ; Δ{} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = showInt 33  ; Δ{_t0} · makes String
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$String
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$String
  let _t5 = call tail$String _t4  ; Δ{_t4} · moves{_t4} · makes Maybe$List$String
  let _t6 = call show$Maybe$List$String$own0 _t5  ; Δ{_t5} · moves{_t5} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6}
  ret < _t0 2  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t7 of
  ret case x of
  ret case x of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  |
  |                                                       ^^^^^^^^^ write `xs`
9 |   Cons y ys -> if strLen y < 2 then dropShort ys else Cons y ys
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$List$String _p  =
delete$Int x xs  =
dropShort xs  =
dropWhile$$short xs  =
hint[AX0928]: this builds again the `Cons` it matched: it is `xs`
main  =
short s  =
show$List$String xs  =
show$List$String$own0 xs  =
show$Maybe$List$String x  =
show$Maybe$List$String$own0 x  =
show$String s  =
showArg$List$String xs  =
showArg$List$String$own0 xs  =
showListItems$String xs  =
showListItems$String$own0 xs  =
sum xs  =
sum$own0 xs  =
tail$String xs  =

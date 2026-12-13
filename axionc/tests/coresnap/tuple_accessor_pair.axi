












                          drop _d1000002 : String
                          drop p
                          let _d1000001 = d  ; Δ{c d n t u v} · moves{d}
                          let _d1000002 = loadraw p+0  ; Δ{c d n p t u v}
                          ret _d1000001  ; Δ{c n t u v}
                          ret rtcall axion_strcat c ""  ; Δ{c n p t u v} · makes String
                        P _ d ->
                        P c _ ->
                      drop _t2 : String
                      drop _t20 : String
                      drop _t29 : Integer
                      drop _t3 : String
                      drop _t31 : String
                      drop _t36 : String
                      drop _t37 : String
                      drop _t38 : String
                      drop n : tuple2$Integer$String skip{1}
                      drop x : String
                      drop y : String
                      let _d1000000 = putStrLn _t38  ; Δ{_t38 c n t u v}
                      let _d1000003 = $tup9  ; Δ{_t30 n t u v}
                      let _t34 = rtcall axion_strcat "m" "n"  ; Δ{n t u v} · makes String
                      let _t35 = rtcall axion_strcat "o" "p"  ; Δ{_t34 n t u v} · makes String
                      let _t36 = case p of
                      let _t37 = case p of
                      let _t38 = rtcall axion_strcat _t36 _t37  ; Δ{c n t u v} · makes String
                      let p = con P _t34 _t35  ; Δ{_t34 _t35 n t u v} · moves{_t34 _t35} · makes P
                      ret _d1000000  ; Δ{c n t u v}
                      ret _d1000003  ; Δ{_t30 n t u v}
                      ret rtcall axion_bignum_copy $tup8  ; Δ{n t u v} · makes Integer
                    ($tup8, _) ->
                    (_, $tup9) ->
                    _ ->
                  drop _t25 : Integer
                  drop _t26 : Integer
                  drop _t30 : String
                  drop _t32 : String
                  drop w : tuple2$String$Int
                  let _t25 = rtcall axion_bignum_from_i64 1234567  ; Δ{t u v} · makes Integer
                  let _t26 = rtcall axion_bignum_from_i64 7654321  ; Δ{_t25 t u v} · makes Integer
                  let _t27 = rtcall axion_bignum_mul _t25 _t26  ; Δ{_t25 _t26 t u v} · makes Integer
                  let _t28 = rtcall axion_strcat "z" "z"  ; Δ{_t27 t u v} · makes String
                  let _t29 = case n of
                  let _t30 = rtcall axion_bignum_to_string _t29  ; Δ{n t u v} · makes String
                  let _t31 = case n of
                  let _t32 = rtcall axion_strcat _t30 _t31  ; Δ{_t30 n t u v} · makes String
                  let _t33 = putStrLn _t32  ; Δ{_t32 n t u v}
                  let n = tuple _t27 _t28  ; Δ{_t27 _t28 t u v} · moves{_t27 _t28} · makes heap
                  ret $tup7  ; Δ{t u v}
                  ret case _t33 of
                  ret rtcall axion_strcat $tup6 ""  ; Δ{t u v w} · makes String
                ($tup6, _) ->
                (_, $tup7) ->
                _ ->
              drop _t22 : String
              drop _t23 : String
              drop v : tuple2$String$String skip{1}
              let _d1000004 = $tup5  ; Δ{t u v}
              let _t19 = rtcall axion_strcat "k" "l"  ; Δ{t u v} · makes String
              let _t20 = case w of
              let _t21 = case w of
              let _t22 = showInt _t21  ; Δ{t u v} · makes String
              let _t23 = rtcall axion_strcat _t20 _t22  ; Δ{_t22 t u v} · makes String
              let _t24 = putStrLn _t23  ; Δ{_t23 t u v}
              let w = tuple _t19 7  ; Δ{_t19 t u v} · moves{_t19} · makes heap
              ret _d1000004  ; Δ{t u v}
              ret case _t24 of
              ret rtcall axion_strcat $tup4 ""  ; Δ{t u v} · makes String
            ($tup4, _) ->
            (_, $tup5) ->
            _ ->
          drop _t17 : String
          drop u : tuple2$String$String skip{1}
          let _d1000005 = $tup3  ; Δ{t u}
          let _t15 = rtcall axion_strcat "p" "q"  ; Δ{t u} · makes String
          let _t16 = rtcall axion_strcat "r" "s"  ; Δ{_t15 t u} · makes String
          let _t17 = rtcall axion_strcat y x  ; Δ{t u v} · makes String
          let _t18 = putStrLn _t17  ; Δ{_t17 t u v}
          let v = tuple _t15 _t16  ; Δ{_t15 _t16 t u} · moves{_t15 _t16} · makes heap
          let x = case v of
          let y = case v of
          ret _d1000005  ; Δ{t u}
          ret case _t18 of
          ret rtcall axion_strcat $tup2 ""  ; Δ{t u} · makes String
        ($tup2, _) ->
        (_, $tup3) ->
        _ ->
      drop _t13 : String
      drop a : String
      drop b : String
      drop t : tuple2$String$String skip{1}
      let _d1000006 = $tup1  ; Δ{a b t}
      let _t10 = con Nil  ; Δ{t u} · makes List$String
      let _t11 = con Cons _t9 _t10  ; Δ{_t10 t u} · moves{_t10} · makes List$String
      let _t12 = con Cons _t8 _t11  ; Δ{_t11 t u} · moves{_t11} · makes List$String
      let _t13 = call strConcat$own0 _t12  ; Δ{_t12 t u} · moves{_t12} · makes String
      let _t14 = putStrLn _t13  ; Δ{_t13 t u}
      let _t6 = rtcall axion_strcat a "1"  ; Δ{a b t} · makes String
      let _t7 = rtcall axion_strcat b "2"  ; Δ{_t6 b t} · makes String
      let _t8 = case u of
      let _t9 = case u of
      let u = tuple _t6 _t7  ; Δ{_t6 _t7 t} · moves{_t6 _t7} · makes heap
      ret _d1000006  ; Δ{a b t}
      ret case _t14 of
      ret rtcall axion_strcat $tup0 ""  ; Δ{a b t} · makes String
    ($tup0, _) ->
    (_, $tup1) ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{_t30 n t u v}
  ; Δ{a b t}
  ; Δ{a b t}
  ; Δ{a b t}
  ; Δ{c n p t u v}
  ; Δ{n p t u v}
  ; Δ{n t u v}
  ; Δ{n t u v}
  ; Δ{t u v w}
  ; Δ{t u v w}
  ; Δ{t u v}
  ; Δ{t u v}
  ; Δ{t u v}
  ; Δ{t u v}
  ; Δ{t u}
  ; Δ{t u}
  ; Δ{t u}
  ; Δ{}
  ; Δ{}
  drop _t4 : String
  drop xs : List$String
  else
  else
  let $aliascopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_bignum_free _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_bignum_free _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call copy~$String a  ; Δ{a b} · makes String
  let _t1 = call copy~$String b  ; Δ{_t0 a b} · makes String
  let _t2 = case t of
  let _t3 = case t of
  let _t4 = rtcall axion_strcat _t2 _t3  ; Δ{a b t} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4 a b t}
  let a = rtcall axion_strcat "ab" "cd"  ; Δ{} · makes String
  let b = rtcall axion_strcat "x" "y"  ; Δ{a} · makes String
  let t = tuple _t0 _t1  ; Δ{_t0 _t1 a b} · moves{_t0 _t1} · makes heap
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t5 of
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_P _p  =
axion_drop_tuple2$Integer$String _p  =
axion_drop_tuple2$Integer$String_skip_1 _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple2$String$String_skip_1 _p  =
copy~$String x  =
main  =
strConcat xs  =
strConcat$own0 xs  =

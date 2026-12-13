



















                      drop _t18 : String
                      let _d1000000 = putStrLn _t18  ; Δ{_t18}
                      let _t17 = rtcall axion_strcat "u" "v"  ; Δ{} · makes String
                      let _t18 = call commas _t17  ; Δ{_t17} · moves{_t17} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t15 : String
                  let _t14 = rtcall axion_strcat "h" "i"  ; Δ{} · makes String
                  let _t15 = call bang _t14  ; Δ{_t14} · moves{_t14} · makes String
                  let _t16 = putStrLn _t15  ; Δ{_t15}
                  ret case _t16 of
                _ ->
              drop _t10 : Integer
              drop _t12 : String
              drop _t9 : Integer
              let _t10 = rtcall axion_bignum_from_i64 7654321  ; Δ{_t9} · makes Integer
              let _t11 = rtcall axion_bignum_mul _t9 _t10  ; Δ{_t10 _t9} · makes Integer
              let _t12 = call bigPair _t11  ; Δ{_t11} · moves{_t11} · makes String
              let _t13 = putStrLn _t12  ; Δ{_t12}
              let _t9 = rtcall axion_bignum_from_i64 1234567  ; Δ{} · makes Integer
              ret case _t13 of
            _ ->
          drop _t7 : String
          let _t6 = rtcall axion_strcat "p" "q"  ; Δ{} · makes String
          let _t7 = call pairUp _t6  ; Δ{_t6} · moves{_t6} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _t1 : tuple2$Integer$Integer skip{0 1}
      drop _t2 : Integer
      drop _t4 : String
      drop a : Integer
      drop b : Integer
      drop p : tuple2$String$String skip{0}
      drop p : tuple2$String$String skip{1}
      let _d1000000 = rtcall axion_bignum_to_string _t2  ; Δ{_t1 _t2} · makes String
      let _t2 = rtcall axion_bignum_add a b  ; Δ{_t1} · makes Integer
      let _t3 = rtcall axion_strcat "x" "y"  ; Δ{} · makes String
      let _t4 = call joined _t3  ; Δ{_t3} · moves{_t3} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret _d1000000  ; Δ{_d1000000 _t1} · moves{_d1000000}
      ret a  ; Δ{p}
      ret b  ; Δ{p}
      ret case _t5 of
    (a, b) ->
    (a, b) ->
    (a, b) ->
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
  ; Δ{_t1}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  drop _t3 : List$String
  drop _t3 : String
  drop _t5 : List$String
  drop _t6 : String
  drop xs : List$String
  else
  else
  let $aliascopy0 = rtcall axion_bignum_copy x  ; Δ{} · makes Integer
  let $aliascopy1 = rtcall axion_strcat x ""  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "," _t3  ; Δ{_t3} · makes String
  let _d1000000 = rtcall axion_str_join "," _t5  ; Δ{_t5} · makes String
  let _d1000000 = rtcall axion_strcat _t3 _t6  ; Δ{_t3 _t6} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_bignum_free _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_bignum_free _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call copy~$Integer n  ; Δ{} · makes Integer
  let _t0 = call copy~$String s  ; Δ{} · makes String
  let _t0 = call copy~$String s  ; Δ{} · makes String
  let _t0 = call copy~$String s  ; Δ{} · makes String
  let _t0 = call copy~$String s  ; Δ{} · makes String
  let _t0 = call copy~$String s  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat "ab" "cd"  ; Δ{} · makes String
  let _t1 = call copy~$String s  ; Δ{_t0} · makes String
  let _t1 = call copy~$String s  ; Δ{_t0} · makes String
  let _t1 = call twice _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t1 = tuple _t0 n  ; Δ{_t0} · moves{_t0} · makes heap
  let _t2 = con Cons s _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t2 = con Cons s _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t2 = con Cons s _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
  let _t3 = call fst$String$String _t2  ; Δ{_t2} · moves{_t2} · makes String
  let _t3 = con Cons "!" _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$String
  let _t3 = con Cons "-" _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$String
  let _t3 = con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
  let _t3 = con Cons s _t2  ; Δ{_t0 _t1 _t2} · moves{_t2} · makes List$String
  let _t4 = call copy~$String s  ; Δ{_t3} · makes String
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$String
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$String
  let _t4 = con Cons _t1 _t3  ; Δ{_t0 _t1 _t3} · moves{_t1 _t3} · makes List$String
  let _t5 = con Cons _t0 _t4  ; Δ{_t0 _t4} · moves{_t0 _t4} · makes List$String
  let _t5 = tuple _t4 s  ; Δ{_t3 _t4} · moves{_t4} · makes heap
  let _t6 = call snd$String$String _t5  ; Δ{_t3 _t5} · moves{_t5} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call strConcat$own0 _t4  ; Δ{_t4} · moves{_t4} · makes String
  ret call strConcat$own0 _t4  ; Δ{_t4} · moves{_t4} · makes String
  ret case _t1 of
  ret case _t2 of
  ret case p of
  ret case p of
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$Integer$Integer _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple2$String$String_skip_0 _p  =
axion_drop_tuple2$String$String_skip_1 _p  =
bang s  =
bigPair n  =
commas s  =
copy~$Integer x  =
copy~$String x  =
fst$String$String p  =
joined s  =
main  =
pairUp s  =
snd$String$String p  =
strConcat xs  =
strConcat$own0 xs  =
twice s  =

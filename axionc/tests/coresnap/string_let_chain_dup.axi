








              drop t : tuple2$String$String skip{1}
              let _d1000001 = $tup1  ; Δ{t}
              ret _d1000001  ; Δ{t}
              ret rtcall axion_strcat $tup0 ""  ; Δ{t} · makes String
            ($tup0, _) ->
            (_, $tup1) ->
          drop _t18 : String
          drop _t19 : String
          drop _t20 : String
          let _d1000000 = putStrLn _t20  ; Δ{_t20 t}
          let _t17 = call copy~$String s3  ; Δ{s3} · makes String
          let _t18 = case t of
          let _t19 = case t of
          let _t20 = rtcall axion_strcat _t18 _t19  ; Δ{t} · makes String
          let t = tuple _t17 s3  ; Δ{_t17 s3} · moves{_t17 s3} · makes heap
          ret _d1000000  ; Δ{t}
        _ ->
      drop _t15 : String
      drop s1 : String
      let _t10 = con Cons s2 _t9  ; Δ{_t7 _t8 _t9 s2 s3} · moves{_t9 s2} · makes List$String
      let _t11 = con Cons "-" _t10  ; Δ{_t10 _t7 _t8 s3} · moves{_t10} · makes List$String
      let _t12 = con Cons _t8 _t11  ; Δ{_t11 _t7 _t8 s3} · moves{_t11 _t8} · makes List$String
      let _t13 = con Cons "-" _t12  ; Δ{_t12 _t7 s3} · moves{_t12} · makes List$String
      let _t14 = con Cons _t7 _t13  ; Δ{_t13 _t7 s3} · moves{_t13 _t7} · makes List$String
      let _t15 = call strConcat$own0 _t14  ; Δ{_t14 s3} · moves{_t14} · makes String
      let _t16 = putStrLn _t15  ; Δ{_t15 s3}
      let _t7 = call copy~$String s3  ; Δ{s2 s3} · makes String
      let _t8 = call copy~$String s3  ; Δ{_t7 s2 s3} · makes String
      let _t9 = con Nil  ; Δ{_t7 _t8 s2 s3} · makes List$String
      let s2 = rtcall axion_strcat s1 s1  ; Δ{s1} · makes String
      let s3 = rtcall axion_strcat s2 s0  ; Δ{s2} · makes String
      ret case _t16 of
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
  ; Δ{s1}
  ; Δ{s3}
  ; Δ{t}
  ; Δ{t}
  ; Δ{}
  ; Δ{}
  drop _t4 : List$String
  drop _t5 : String
  drop xs : List$String
  else
  else
  let $aliascopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call copy~$String s1  ; Δ{s1} · makes String
  let _t1 = call copy~$String s1  ; Δ{_t0 s1} · makes String
  let _t2 = con Nil  ; Δ{_t0 _t1 s1} · makes List$String
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2 s1} · moves{_t1 _t2} · makes List$String
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3 s1} · moves{_t0 _t3} · makes List$String
  let _t5 = rtcall axion_str_join "," _t4  ; Δ{_t4 s1} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5 s1}
  let s0 = "ab"  ; Δ{}
  let s1 = rtcall axion_strcat s0 s0  ; Δ{} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t6 of
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple2$String$String_skip_1 _p  =
copy~$String x  =
main  =
strConcat xs  =
strConcat$own0 xs  =

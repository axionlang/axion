















              drop _t19 : List$String
              drop _t20 : String
              drop _t5 : String
              let _d1000000 = putStrLn _t20  ; Δ{_t20 t}
              let _t17 = con Nil  ; Δ{q t} · makes List$P
              let _t18 = con Cons q _t17  ; Δ{_t17 q t} · moves{_t17 q} · makes List$P
              let _t19 = call map$$hoflam10$own0 _t18  ; Δ{_t18 t} · moves{_t18} · makes List$String
              let _t20 = rtcall axion_str_join "," _t19  ; Δ{_t19 t} · makes String
              ret _d1000000  ; Δ{t}
            _ ->
          drop _t15 : String
          drop t : tuple2$String$Int skip{0}
          let _d1000001 = $tup0  ; Δ{q s t}
          let _t10 = rtcall axion_chr 33  ; Δ{_t9 q s t} · makes String
          let _t11 = con Nil  ; Δ{_t10 _t9 q s t} · makes List$String
          let _t12 = con Cons s _t11  ; Δ{_t10 _t11 _t9 q s t} · moves{_t11 s} · makes List$String
          let _t13 = con Cons _t10 _t12  ; Δ{_t10 _t12 _t9 q t} · moves{_t10 _t12} · makes List$String
          let _t14 = con Cons _t9 _t13  ; Δ{_t13 _t9 q t} · moves{_t13 _t9} · makes List$String
          let _t15 = call strConcat$own0 _t14  ; Δ{_t14 q t} · moves{_t14} · makes String
          let _t16 = putStrLn _t15  ; Δ{_t15 q t}
          let _t9 = call copy~$String s  ; Δ{q s t} · makes String
          ret _d1000001  ; Δ{q s t}
          ret case _t16 of
        ($tup0, _) ->
        _ ->
      drop _t6 : String
      drop _t7 : String
      drop xs
      drop xs
      drop y : P
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1 y} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _t0 = call hoflam10 y  ; Δ{y ys}
      let _t0 = call hoflam10 y  ; Δ{}
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$String
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t2 = call copy~$String s  ; Δ{s} · makes String
      let _t3 = call copy~$String s  ; Δ{q s} · makes String
      let _t4 = field nm q  ; Δ{q s t}
      let _t5 = case t of
      let _t6 = rtcall axion_strcat _t5 s  ; Δ{q s t} · makes String
      let _t7 = rtcall axion_strcat _t4 _t6  ; Δ{_t6 q s t} · makes String
      let _t8 = putStrLn _t7  ; Δ{_t7 q s t}
      let q = record P { nm = _t2 k = 1}  ; Δ{_t2 s} · moves{_t2} · makes P
      let t = tuple _t3 2  ; Δ{_t3 q s} · moves{_t3} · makes heap
      ret case _t8 of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret t  ; Δ{}
    Box t ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{q s t}
  ; Δ{q s t}
  ; Δ{q t}
  ; Δ{s}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : String
  drop p : Box
  drop xs : List$String
  else
  else
  else
  let $aliascopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_strcat _t1 a  ; Δ{p} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call copy~$String a  ; Δ{} · makes String
  let _t0 = call reuse s  ; Δ{s} · makes String
  let _t1 = call unb p  ; Δ{p}
  let _t1 = putStrLn _t0  ; Δ{_t0 s}
  let p = con Box _t0  ; Δ{_t0} · moves{_t0} · makes Box
  let s = rtcall axion_strcat "x" "y"  ; Δ{} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t1 of
  ret case b of
  ret case xs of
  ret case xs of
  ret field nm eta$1  ; Δ{}
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_List _p  =
axion_drop_List$P _p  =
axion_drop_List$String _p  =
axion_drop_P _p  =
axion_drop_tuple2$String$Int _p  =
copy~$String x  =
hoflam10 eta$1  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
reuse a  =
strConcat xs  =
strConcat$own0 xs  =
unb b  =

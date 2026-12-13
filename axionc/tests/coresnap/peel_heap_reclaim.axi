














          drop _t13 : String
          drop _t2 : List$String
          drop _t2 : List$String
          drop p : tuple2$String$List$String skip{0 1}
          drop p : tuple2$String$List$String skip{0 1}
          drop p : tuple2$String$List$String skip{0}
          drop p : tuple2$String$List$String skip{0}
          let _d1000000 = call length _t2  ; Δ{_t2 p}
          let _d1000000 = call length _t2  ; Δ{_t2 p}
          let _d1000000 = putStrLn _t13  ; Δ{_t13}
          let _t10 = con Cons "y" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
          let _t11 = con Cons "x" _t10  ; Δ{_t10} · moves{_t10} · makes List$String
          let _t12 = call rebuildLen$own0 _t11  ; Δ{_t11} · moves{_t11}
          let _t13 = showInt _t12  ; Δ{} · makes String
          let _t2 = con Cons h t  ; Δ{p} · makes List$String
          let _t2 = con Cons h t  ; Δ{p} · makes List$String
          let _t8 = con Nil  ; Δ{} · makes List$String
          let _t9 = con Cons "z" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
          ret _d1000000  ; Δ{p}
          ret _d1000000  ; Δ{p}
          ret _d1000000  ; Δ{}
          ret x  ; Δ{p}
          ret x  ; Δ{p}
        (h, t) ->
        (h, t) ->
        (x, _) ->
        (x, _) ->
        _ ->
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t1 : Maybe$tuple2$String$List$String
      drop _t1 : Maybe$tuple2$String$List$String
      drop _t6 : String
      drop xs
      drop xs
      let _t0 = call length ys  ; Δ{}
      let _t0 = tuple y ys  ; Δ{y ys} · moves{y ys} · makes heap
      let _t5 = con Nil  ; Δ{} · makes List$String
      let _t6 = call firstOr$own0 _t5  ; Δ{_t5} · moves{_t5} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret "none"  ; Δ{}
      ret "none"  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t7 of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$String$List$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$String$List$String
    Cons y ys ->
    Cons y ys ->
    Just p ->
    Just p ->
    Just p ->
    Just p ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_tuple2$String$List$String _dd0  ; Δ{}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{p}
  ; Δ{p}
  ; Δ{p}
  ; Δ{p}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t3 : String
  drop x : List$String
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let $aliascopy0 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t1 = call uncons$String _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$String$List$String
  let _t1 = call uncons$String _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$String$List$String
  let _t1 = call uncons$String _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$String$List$String
  let _t1 = call uncons$String _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$String$List$String
  let _t1 = con Cons "b" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t2 = con Cons "a" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = call firstOr$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t4 of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$tuple2$String$List$String _p  =
axion_drop_tuple2$String$List$String _p  =
axion_drop_tuple2$String$List$String_skip_0 _p  =
copy~$List$String x  =
copy~$List$String$own0 x  =
firstOr xs  =
firstOr$own0 xs  =
length xs  =
main  =
rebuildLen xs  =
rebuildLen$own0 xs  =
uncons$String xs  =

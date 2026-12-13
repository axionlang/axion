






















            drop _t5 : tuple2$List$String$List$String skip{0 1}
            drop _t5 : tuple2$List$String$List$String skip{0 1}
            let _t6 = call sortByMerge$$byLen a b  ; Δ{_t2 _t5} · makes List$String
            let _t6 = call sortMerge$String a b  ; Δ{_t2 _t5} · makes List$String
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          (b, r2) ->
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop xs
        drop xs
        let _t1 = call sortByMergeR$$byLen y yt xt  ; Δ{x xt} · moves{xt} · makes List$String
        let _t1 = call sortByMergeR$$byLen y yt xt  ; Δ{y yt} · moves{y yt} · makes List$String
        let _t1 = call sortMergeR$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$String
        let _t1 = call sortMergeR$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$String
        let _t2 = call sortByMergeL$$byLen x xt yt  ; Δ{x xt} · moves{x xt} · makes List$String
        let _t2 = call sortByMergeL$$byLen x xt yt  ; Δ{y yt} · moves{yt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$String
        let _t2 = con Nil  ; Δ{} · makes List$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$String
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$String
        let _t5 = call sortByTake$$byLen _t4 r  ; Δ{_t2} · makes tuple2$List$String$List$String
        let _t5 = call sortTake$String _t4 r  ; Δ{_t2} · makes tuple2$List$String$List$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$String
        ret case _t5 of
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x} · makes List$String
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$String
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$String
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2} · makes List$String
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
      (a, r) ->
      (a, r) ->
      Cons x xt ->
      Nil ->
      drop _t1 : tuple2$List$String$List$String skip{0}
      drop _t1 : tuple2$List$String$List$String skip{0}
      drop _t14 : String
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$String
      drop ys
      drop ys
      drop ys
      drop ys : List$String
      else
      else
      else
      else
      let _d1000000 = putStr _t14  ; Δ{_t14}
      let _t0 = + n 1  ; Δ{}
      let _t0 = call byLen x y  ; Δ{x xt}
      let _t0 = call byLen x y  ; Δ{y yt}
      let _t0 = call le$String x y  ; Δ{x xt}
      let _t0 = call le$String x y  ; Δ{y yt}
      let _t10 = con Cons "dddd" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
      let _t11 = con Cons "a" _t10  ; Δ{_t10} · moves{_t10} · makes List$String
      let _t12 = con Cons "ccc" _t11  ; Δ{_t11} · moves{_t11} · makes List$String
      let _t13 = call sortBy$$byLen _t12  ; Δ{_t12} · moves{_t12} · makes List$String
      let _t14 = call unlines$own0 _t13  ; Δ{_t13} · moves{_t13} · makes String
      let _t8 = con Nil  ; Δ{} · makes List$String
      let _t9 = con Cons "bb" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call sortByMergeL$$byLen x xt ys  ; Δ{x xt} · moves{x xt} · makes List$String
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$String
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{} · makes List$String
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{} · makes List$String
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (s, _) ->
    (s, _) ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons y ys ->
    Cons y ys ->
    Cons y yt ->
    Cons y yt ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop _t1 : String
    drop _t1 : String
    drop xs : List$String
    drop xs : List$String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nil  ; Δ{} · makes List$String
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t2 = call sortByTake$$byLen _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = call sortTake$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call sortLeaf$String n xs  ; Δ{} · makes tuple2$List$String$List$String
    ret call sortLeaf$String n xs  ; Δ{} · makes tuple2$List$String$List$String
    ret case _t2 of
    ret case _t2 of
    ret case xs of
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2 _t5}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{y yt}
  ; Δ{y yt}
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
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$String _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_len a  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call sortByTake$$byLen _t0 xs  ; Δ{} · makes tuple2$List$String$List$String
  let _t1 = call sortTake$String _t0 xs  ; Δ{} · makes tuple2$List$String$List$String
  let _t1 = con Cons "date" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = rtcall axion_str_len b  ; Δ{}
  let _t2 = con Cons "kiwi" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = con Cons "fig" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t4 = con Cons "pear" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t5 = call sort$String _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = call unlines$own0 _t5  ; Δ{_t5} · moves{_t5} · makes String
  let _t7 = putStr _t6  ; Δ{_t6}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret < _t0 _t1  ; Δ{}
  ret case _t1 of
  ret case _t1 of
  ret case _t7 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case ys of
  ret case ys of
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$List$String$List$String _p  =
axion_drop_tuple2$List$String$List$String_skip_0 _p  =
byLen a b  =
le$String x y  =
main  =
null xs  =
sort$String xs  =
sortBy$$byLen xs  =
sortByMerge$$byLen xs ys  =
sortByMergeL$$byLen x xt ys  =
sortByMergeR$$byLen y yt xs  =
sortByTake$$byLen n xs  =
sortLeaf$String n xs  =
sortLength xs n  =
sortMerge$String xs ys  =
sortMergeL$String x xt ys  =
sortMergeR$String y yt xs  =
sortTake$String n xs  =
unlines xs  =
unlines$own0 xs  =

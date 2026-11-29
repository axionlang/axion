

















            let _t1 = con Cons y yt  ; Δ{x xt y yt} · moves{y yt}
            let _t1 = con Cons y yt  ; Δ{x xt y yt} · moves{y yt} · makes List$String
            let _t2 = call sortByMerge$$byLen xt _t1  ; Δ{_t1 x xt} · moves{_t1 xt} · makes List$String
            let _t2 = call sortMerge$String xt _t1  ; Δ{x xt} · moves{xt} · makes List$String
            let _t3 = con Cons x xt  ; Δ{x xt y yt} · moves{x xt}
            let _t3 = con Cons x xt  ; Δ{x xt y yt} · moves{x xt} · makes List$String
            let _t4 = call sortByMerge$$byLen _t3 yt  ; Δ{_t3 y yt} · moves{_t3 yt} · makes List$String
            let _t4 = call sortMerge$String _t3 yt  ; Δ{y yt} · moves{yt} · makes List$String
            ret con Cons x _t2  ; Δ{_t2 x} · moves{_t2 x}
            ret con Cons x _t2  ; Δ{_t2 x} · moves{_t2 x} · makes List$String
            ret con Cons y _t4  ; Δ{_t4 y} · moves{_t4 y}
            ret con Cons y _t4  ; Δ{_t4 y} · moves{_t4 y} · makes List$String
          drop ys
          drop ys
          drop ys
          drop ys
          else
          else
          let _t0 = call byLen x y  ; Δ{x xt y yt}
          let _t0 = call le$String x y  ; Δ{x xt y yt}
          ret con Cons x xt  ; Δ{x xt} · moves{x xt}
          ret con Cons x xt  ; Δ{x xt} · moves{x xt} · makes List$String
          ret if _t0 then
          ret if _t0 then
        Cons y yt ->
        Cons y yt ->
        Nil ->
        Nil ->
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        let _t3 = con Nil  ; Δ{y ys}
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = call sortByRun$$byLen _t3 l  ; Δ{_t2} · makes List$String
        let _t4 = call sortRun$String _t3 l  ; Δ{_t2} · makes List$String
        let _t4 = con Cons y ys  ; Δ{y ys} · moves{y ys}
        let _t5 = - n 1  ; Δ{y ys}
        let _t5 = div n 2  ; Δ{_t2 _t4}
        let _t5 = div n 2  ; Δ{_t2 _t4}
        let _t6 = - n _t5  ; Δ{_t2 _t4}
        let _t6 = - n _t5  ; Δ{_t2 _t4}
        let _t6 = call splitAt$String _t5 ys  ; Δ{y ys} · moves{ys} · makes tuple2$List$String$List$String
        let _t7 = call sortByRun$$byLen _t6 r  ; Δ{_t2 _t4} · makes List$String
        let _t7 = call sortRun$String _t6 r  ; Δ{_t2 _t4} · makes List$String
        ret call consFst$String y _t6  ; Δ{_t6 y} · moves{_t6 y} · makes tuple2$List$String$List$String
        ret call sortByMerge$$byLen _t4 _t7  ; Δ{_t2 _t4 _t7} · moves{_t4 _t7} · makes List$String
        ret call sortMerge$String _t4 _t7  ; Δ{_t2 _t4 _t7} · moves{_t4 _t7} · makes List$String
        ret tuple _t3 _t4  ; Δ{} · makes heap
      (l, r) ->
      (l, r) ->
      drop _t13 : List$String
      drop _t14 : String
      drop ab : tuple2$List$String$List$String skip{0 1}
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      else
      let _d1000000 = putStr _t14  ; Δ{_t14}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = + n 1  ; Δ{}
      let _t0 = con Cons y a  ; Δ{ab}
      let _t0 = con Nil  ; Δ{}
      let _t1 = con Nil  ; Δ{}
      let _t10 = con Cons "dddd" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
      let _t11 = con Cons "a" _t10  ; Δ{_t10} · moves{_t10} · makes List$String
      let _t12 = con Cons "ccc" _t11  ; Δ{_t11} · moves{_t11} · makes List$String
      let _t13 = call sortBy$$byLen _t12  ; Δ{_t12} · moves{_t12} · makes List$String
      let _t14 = call unlines _t13  ; Δ{_t13} · makes String
      let _t2 = < n 1  ; Δ{y ys}
      let _t8 = con Nil  ; Δ{} · makes List$String
      let _t9 = con Cons "bb" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call sortLength ys _t0  ; Δ{}
      ret case ys of
      ret case ys of
      ret if _t2 then
      ret n  ; Δ{}
      ret tuple _t0 _t1  ; Δ{} · makes heap
      ret tuple _t0 b  ; Δ{ab} · makes heap
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (a, b) ->
    Cons x xt ->
    Cons x xt ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop _t1 : String
    else
    else
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t2 = call splitAt$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = call splitAt$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret ""  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret case _t2 of
    ret case _t2 of
    ret xs  ; Δ{}
    ret xs  ; Δ{}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{x xt y yt}
  ; Δ{x xt y yt}
  ; Δ{x xt}
  ; Δ{x xt}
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
  drop _t5 : List$String
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = call axion_drop_List$String _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_len a  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = con Cons "date" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = rtcall axion_str_len b  ; Δ{}
  let _t2 = con Cons "kiwi" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = con Cons "fig" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t4 = con Cons "pear" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t5 = call sort$String _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = call unlines _t5  ; Δ{_t5} · makes String
  let _t7 = putStr _t6  ; Δ{_t6}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret < _t0 _t1  ; Δ{}
  ret call sortByRun$$byLen _t0 xs  ; Δ{} · makes List$String
  ret call sortRun$String _t0 xs  ; Δ{} · makes List$String
  ret case _t7 of
  ret case ab of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$List$String$List$String _p  =
byLen a b  =
consFst$String y ab  =
le$String x y  =
main  =
null xs  =
sort$String xs  =
sortBy$$byLen xs  =
sortByMerge$$byLen xs ys  =
sortByRun$$byLen n xs  =
sortLength xs n  =
sortMerge$String xs ys  =
sortRun$String n xs  =
splitAt$String n xs  =
unlines xs  =

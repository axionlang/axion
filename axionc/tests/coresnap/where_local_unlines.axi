















            let _t1 = con Cons y yt  ; Δ{x xt y yt} · moves{y yt}
            let _t2 = call sortMerge$String xt _t1  ; Δ{x xt} · moves{xt} · makes List$String
            let _t3 = con Cons x xt  ; Δ{x xt y yt} · moves{x xt}
            let _t4 = call sortMerge$String _t3 yt  ; Δ{y yt} · moves{yt} · makes List$String
            ret con Cons x _t2  ; Δ{_t2 x} · moves{_t2 x}
            ret con Cons y _t4  ; Δ{_t4 y} · moves{_t4 y}
          drop a : String
          drop a : String
          drop b : String
          drop b : String
          drop r
          drop r
          drop r
          drop r
          drop ys
          drop ys
          else
          let _t0 = call le$String x y  ; Δ{x xt y yt}
          let _t0 = con Nil  ; Δ{a} · makes List$String
          let _t0 = rtcall axion_strcat a b  ; Δ{a b m} · makes String
          let _t1 = call ulines$ulPairs m  ; Δ{_t0 a m} · moves{m} · makes List$String
          let _t1 = rtcall axion_strcat a b  ; Δ{a b m} · makes String
          let _t2 = call ulines$ulPairs m  ; Δ{_t1 a m} · moves{m} · makes List$String
          let _t2 = con Cons _t0 _t1  ; Δ{_t0 _t1 a} · moves{_t0 _t1} · makes List$String
          ret a  ; Δ{a} · moves{a}
          ret call ulines$ulBal _t2  ; Δ{_t2} · moves{_t2} · makes String
          ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$String
          ret con Cons a _t0  ; Δ{_t0 a} · moves{_t0 a} · makes List$String
          ret con Cons x xt  ; Δ{x xt} · moves{x xt}
          ret if _t0 then
        Cons b m ->
        Cons b m ->
        Cons y yt ->
        Nil ->
        Nil ->
        Nil ->
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        let _t3 = con Nil  ; Δ{y ys}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = call sortRun$String _t3 l  ; Δ{_t2} · makes List$String
        let _t4 = con Cons y ys  ; Δ{y ys} · moves{y ys}
        let _t5 = - n 1  ; Δ{y ys}
        let _t5 = div n 2  ; Δ{_t2 _t4}
        let _t6 = - n _t5  ; Δ{_t2 _t4}
        let _t6 = call splitAt$String _t5 ys  ; Δ{y ys} · moves{ys} · makes tuple2$List$String$List$String
        let _t7 = call sortRun$String _t6 r  ; Δ{_t2 _t4} · makes List$String
        ret call consFst$String y _t6  ; Δ{_t6 y} · moves{_t6 y} · makes tuple2$List$String$List$String
        ret call sortMerge$String _t4 _t7  ; Δ{_t2 _t4 _t7} · moves{_t4 _t7} · makes List$String
        ret tuple _t3 _t4  ; Δ{} · makes heap
      (l, r) ->
      drop ab : tuple2$List$String$List$String skip{0 1}
      drop xs
      drop xs
      drop xs
      drop xs
      drop ys
      drop ys
      drop ys
      drop ys
      else
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = + n 1  ; Δ{}
      let _t0 = con Cons y a  ; Δ{ab}
      let _t0 = con Nil  ; Δ{}
      let _t0 = rtcall axion_strcat y "\n"  ; Δ{} · makes String
      let _t1 = call ulines$ulTag yss  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{}
      let _t2 = < n 1  ; Δ{y ys}
      ret ""  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call sortLength ys _t0  ; Δ{}
      ret case r of
      ret case r of
      ret case ys of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _t2 then
      ret n  ; Δ{}
      ret tuple _t0 _t1  ; Δ{} · makes heap
      ret tuple _t0 b  ; Δ{ab} · makes heap
      ret ys  ; Δ{}
    (a, b) ->
    Cons a r ->
    Cons a r ->
    Cons x xt ->
    Cons y ys ->
    Cons y ys ->
    Cons y yss ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t2 = call splitAt$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret case _t2 of
    ret xs  ; Δ{}
  ; Δ{_t2}
  ; Δ{a r}
  ; Δ{a r}
  ; Δ{x xt y yt}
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
  drop _t5 : List$String
  drop _t6 : String
  else
  else
  else
  else
  let _d1000000 = putStr _t6  ; Δ{_t6}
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
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call ulines$ulTag xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = con Cons "aa" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t2 = con Cons "bb" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = con Cons "cc" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t4 = con Cons "dd" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t5 = call sort$String _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = call ulines _t5  ; Δ{_t5} · makes String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call sortRun$String _t0 xs  ; Δ{} · makes List$String
  ret call ulines$ulBal _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret case ab of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case ys of
  ret case ys of
  ret case ys of
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$List$String$List$String _p  =
consFst$String y ab  =
le$String x y  =
main  =
sort$String xs  =
sortLength xs n  =
sortMerge$String xs ys  =
sortRun$String n xs  =
splitAt$String n xs  =
ulines xs  =
ulines$ulBal ys  =
ulines$ulPairs ys  =
ulines$ulTag ys  =

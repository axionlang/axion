
















            drop _t5 : tuple2$List$String$List$String skip{0 1}
            let _t6 = call sortMerge$String a b  ; Δ{_t2 _t5} · makes List$String
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          drop a : String
          drop a : String
          drop b : String
          drop b : String
          drop r
          drop r
          drop r
          drop r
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
        Cons b m ->
        Cons b m ->
        Nil ->
        Nil ->
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop xs
        drop xs
        let _t1 = call sortMergeR$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$String
        let _t1 = call sortMergeR$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$String
        let _t2 = con Nil  ; Δ{}
        let _t3 = con Nil  ; Δ{}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt}
        let _t5 = call sortTake$String _t4 r  ; Δ{_t2} · makes tuple2$List$String$List$String
        let _t5 = con Cons x _t4  ; Δ{x xt} · moves{x}
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret tuple _t2 _t3  ; Δ{} · makes heap
        ret tuple _t5 xt  ; Δ{xt} · moves{xt} · makes heap
      (a, r) ->
      Cons x xt ->
      Nil ->
      drop _t1 : tuple2$List$String$List$String skip{0}
      drop xs
      drop xs
      drop xs
      drop xs : List$String
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys : List$String
      else
      else
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = + n 1  ; Δ{}
      let _t0 = call le$String x y  ; Δ{x xt}
      let _t0 = call le$String x y  ; Δ{y yt}
      let _t0 = rtcall axion_strcat y "\n"  ; Δ{} · makes String
      let _t1 = call ulines$ulTag yss  ; Δ{_t0} · makes List$String
      ret ""  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$String
      ret case r of
      ret case r of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons x xt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _t0 then
      ret if _t0 then
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret ys  ; Δ{}
    (s, _) ->
    Cons a r ->
    Cons a r ->
    Cons x xt ->
    Cons x xt ->
    Cons y ys ->
    Cons y yss ->
    Cons y yt ->
    Nil ->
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
    let _t1 = con Nil  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t2 = call sortTake$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret call sortLeaf$String n xs  ; Δ{} · makes tuple2$List$String$List$String
    ret case _t2 of
    ret case xs of
    ret tuple _t1 xs  ; Δ{} · makes heap
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2}
  ; Δ{a r}
  ; Δ{a r}
  ; Δ{x xt}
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
  drop _t5 : List$String
  drop _t6 : String
  else
  else
  else
  else
  else
  let _d1000000 = putStr _t6  ; Δ{_t6}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call ulines$ulTag xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call sortTake$String _t0 xs  ; Δ{} · makes tuple2$List$String$List$String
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
  ret call ulines$ulBal _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret case _t1 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$List$String$List$String_skip_0 _p  =
le$String x y  =
main  =
sort$String xs  =
sortLeaf$String n xs  =
sortLength xs n  =
sortMerge$String xs ys  =
sortMergeL$String x xt ys  =
sortMergeR$String y yt xs  =
sortTake$String n xs  =
ulines xs  =
ulines$ulBal ys  =
ulines$ulPairs ys  =
ulines$ulTag ys  =

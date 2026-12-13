





















            drop _t5 : tuple2$List$String$List$String skip{0 1}
            let _t6 = call sortMerge$String a b  ; Δ{_t2 _t5} · makes List$String
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          drop a : String
          drop a : String
          drop a : String
          drop a : String
          drop b : String
          drop b : String
          drop r
          drop r
          drop r
          drop r
          let $borrowcopy0 = rtcall axion_strcat a ""  ; Δ{_t0 a} · makes String
          let $borrowcopy0 = rtcall axion_strcat a ""  ; Δ{_t0} · makes String
          let $fieldcopy1000 = rtcall axion_strcat a ""  ; Δ{a} · makes String
          let $fieldcopy1000 = rtcall axion_strcat a ""  ; Δ{} · makes String
          let _t0 = con Nil  ; Δ{a} · makes List$String
          let _t0 = con Nil  ; Δ{} · makes List$String
          let _t0 = rtcall axion_strcat a b  ; Δ{a b m} · makes String
          let _t0 = rtcall axion_strcat a b  ; Δ{} · makes String
          let _t1 = call ulines$ulPairs m  ; Δ{_t0} · makes List$String
          let _t1 = call ulines$ulPairs$own0 m  ; Δ{_t0 m} · moves{m} · makes List$String
          let _t1 = rtcall axion_strcat a b  ; Δ{a b m} · makes String
          let _t1 = rtcall axion_strcat a b  ; Δ{} · makes String
          let _t2 = call ulines$ulPairs m  ; Δ{_t1} · makes List$String
          let _t2 = call ulines$ulPairs$own0 m  ; Δ{_t1 m} · moves{m} · makes List$String
          let _t2 = con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
          let _t2 = con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
          ret $fieldcopy1000  ; Δ{$fieldcopy1000} · moves{$fieldcopy1000}
          ret $fieldcopy1000  ; Δ{$fieldcopy1000} · moves{$fieldcopy1000}
          ret call ulines$ulBal$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
          ret call ulines$ulBal$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
          ret con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$String
          ret con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$String
          ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$String
          ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$String
        Cons b m ->
        Cons b m ->
        Cons b m ->
        Cons b m ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop xs
        drop xs
        let _t1 = call sortMergeR$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$String
        let _t1 = call sortMergeR$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$String
        let _t2 = con Nil  ; Δ{} · makes List$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$String
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$String
        let _t5 = call sortTake$String _t4 r  ; Δ{_t2} · makes tuple2$List$String$List$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$String
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
      (a, r) ->
      Cons x xt ->
      Nil ->
      drop _t1 : tuple2$List$String$List$String skip{0}
      drop xs
      drop xs
      drop xs
      drop xs : List$String
      drop y : String
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys : List$String
      else
      else
      let _t0 = + n 1  ; Δ{}
      let _t0 = call le$String x y  ; Δ{x xt}
      let _t0 = call le$String x y  ; Δ{y yt}
      let _t0 = rtcall axion_strcat y "\n"  ; Δ{y yss} · makes String
      let _t0 = rtcall axion_strcat y "\n"  ; Δ{} · makes String
      let _t1 = call ulines$ulTag yss  ; Δ{_t0} · makes List$String
      let _t1 = call ulines$ulTag$own0 yss  ; Δ{_t0 yss} · moves{yss} · makes List$String
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$String
      ret case r of
      ret case r of
      ret case r of
      ret case r of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons x xt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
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
    Cons a r ->
    Cons a r ->
    Cons x xt ->
    Cons x xt ->
    Cons y ys ->
    Cons y yss ->
    Cons y yss ->
    Cons y yt ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nil  ; Δ{} · makes List$String
    let _t1 = div n 2  ; Δ{}
    let _t2 = call sortTake$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call sortLeaf$String n xs  ; Δ{} · makes tuple2$List$String$List$String
    ret case _t2 of
    ret case xs of
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
   --> axionc/tests/fixtures/where_local_unlines.axi:13:16
   |
   |                ^ this is `map` with a function of the element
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `map (\y -> …) ys` reads (or consumes) the list the same way, natively too
  drop _t6 : String
  else
  else
  else
  else
  else
  let _d1000000 = putStr _t6  ; Δ{_t6}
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
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call ulines$ulTag xs  ; Δ{} · makes List$String
  let _t0 = call ulines$ulTag$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call sortTake$String _t0 xs  ; Δ{} · makes tuple2$List$String$List$String
  let _t1 = con Cons "aa" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t2 = con Cons "bb" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = con Cons "cc" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t4 = con Cons "dd" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t5 = call sort$String _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = call ulines$own0 _t5  ; Δ{_t5} · moves{_t5} · makes String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call ulines$ulBal$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call ulines$ulBal$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret case _t1 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
13 |     ulTag ys = case ys of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$List$String$List$String _p  =
axion_drop_tuple2$List$String$List$String_skip_0 _p  =
hint[AX0927]: `ulTag` walks its list as the prelude's `map` does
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
ulines$own0 xs  =
ulines$ulBal ys  =
ulines$ulBal$own0 ys  =
ulines$ulPairs ys  =
ulines$ulPairs$own0 ys  =
ulines$ulTag ys  =
ulines$ulTag$own0 ys  =

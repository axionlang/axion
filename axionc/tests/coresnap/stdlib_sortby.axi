















            drop _t5 : tuple2$List$Int$List$Int skip{0 1}
            let _t6 = call sortByMerge$$ge a b  ; Δ{_t2 _t5} · makes List$Int
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
        drop _t2 : tuple2$List$Int$List$Int skip{0 1}
        drop xs
        drop xs
        let _t1 = call sortByMergeR$$ge y yt xt  ; Δ{x xt} · moves{xt} · makes List$Int
        let _t1 = call sortByMergeR$$ge y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Int
        let _t2 = call sortByMergeL$$ge x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Int
        let _t2 = call sortByMergeL$$ge x xt yt  ; Δ{y yt} · moves{yt} · makes List$Int
        let _t2 = con Nil  ; Δ{}
        let _t3 = con Nil  ; Δ{}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt}
        let _t5 = call sortByTake$$ge _t4 r  ; Δ{_t2} · makes tuple2$List$Int$List$Int
        let _t5 = con Cons x _t4  ; Δ{x xt} · moves{x}
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x} · makes List$Int
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$Int
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
        ret tuple _t2 _t3  ; Δ{} · makes heap
        ret tuple _t5 xt  ; Δ{xt} · moves{xt} · makes heap
      (a, r) ->
      Cons x xt ->
      Nil ->
      drop _t1 : tuple2$List$Int$List$Int skip{0}
      drop xs
      drop xs
      drop xs
      drop xs
      drop ys
      drop ys
      else
      else
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _t0 = + n 1  ; Δ{}
      let _t0 = call ge x y  ; Δ{x xt}
      let _t0 = call ge x y  ; Δ{y yt}
      let _t0 = call sum ys  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call sortByMergeL$$ge x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Int
      ret call sortLength ys _t0  ; Δ{}
      ret con Cons x xt  ; Δ{} · makes List$Int
      ret con Cons y yt  ; Δ{} · makes List$Int
      ret if _t0 then
      ret if _t0 then
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret ys  ; Δ{}
    (s, _) ->
    Cons x xt ->
    Cons x xt ->
    Cons y ys ->
    Cons y ys ->
    Cons y yt ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nil  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t2 = call sortByTake$$ge _t1 xs  ; Δ{} · makes tuple2$List$Int$List$Int
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == a b  ; Δ{}
    ret call sortLeaf$Int n xs  ; Δ{} · makes tuple2$List$Int$List$Int
    ret case _t2 of
    ret case xs of
    ret tuple _t1 xs  ; Δ{} · makes heap
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2}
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
  drop _t5 : List$Int
  drop _t7 : String
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t7  ; Δ{_t7}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = > a b  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = call sortByTake$$ge _t0 xs  ; Δ{} · makes tuple2$List$Int$List$Int
  let _t1 = con Cons 5 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = con Cons 9 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons 2 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  let _t5 = call sortBy$$ge _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
  let _t6 = call sum _t5  ; Δ{_t5}
  let _t7 = call show$Int _t6  ; Δ{} · makes String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case _t1 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case ys of
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
axion_drop_tuple2$List$Int$List$Int_skip_0 _p  =
ge a b  =
main  =
show$Int x  =
sortBy$$ge xs  =
sortByMerge$$ge xs ys  =
sortByMergeL$$ge x xt ys  =
sortByMergeR$$ge y yt xs  =
sortByTake$$ge n xs  =
sortLeaf$Int n xs  =
sortLength xs n  =
sum xs  =

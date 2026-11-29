













            let _t1 = con Cons y yt  ; Δ{x xt y yt} · moves{y yt} · makes List$Int
            let _t2 = call sortByMerge$$ge xt _t1  ; Δ{_t1 x xt} · moves{_t1 xt} · makes List$Int
            let _t3 = con Cons x xt  ; Δ{x xt y yt} · moves{x xt} · makes List$Int
            let _t4 = call sortByMerge$$ge _t3 yt  ; Δ{_t3 y yt} · moves{_t3 yt} · makes List$Int
            ret con Cons x _t2  ; Δ{_t2 x} · moves{_t2 x} · makes List$Int
            ret con Cons y _t4  ; Δ{_t4 y} · moves{_t4 y} · makes List$Int
          drop ys
          drop ys
          else
          let _t0 = call ge x y  ; Δ{x xt y yt}
          ret con Cons x xt  ; Δ{x xt} · moves{x xt} · makes List$Int
          ret if _t0 then
        Cons y yt ->
        Nil ->
        drop _t2 : tuple2$List$Int$List$Int skip{0 1}
        let _t3 = con Nil  ; Δ{y ys}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = call sortByRun$$ge _t3 l  ; Δ{_t2} · makes List$Int
        let _t4 = con Cons y ys  ; Δ{y ys} · moves{y ys}
        let _t5 = - n 1  ; Δ{y ys}
        let _t5 = div n 2  ; Δ{_t2 _t4}
        let _t6 = - n _t5  ; Δ{_t2 _t4}
        let _t6 = call splitAt$Int _t5 ys  ; Δ{y ys} · moves{ys} · makes tuple2$List$Int$List$Int
        let _t7 = call sortByRun$$ge _t6 r  ; Δ{_t2 _t4} · makes List$Int
        ret call consFst$Int y _t6  ; Δ{_t6 y} · moves{_t6 y} · makes tuple2$List$Int$List$Int
        ret call sortByMerge$$ge _t4 _t7  ; Δ{_t2 _t4 _t7} · moves{_t4 _t7} · makes List$Int
        ret tuple _t3 _t4  ; Δ{} · makes heap
      (l, r) ->
      drop ab : tuple2$List$Int$List$Int skip{0 1}
      drop xs
      drop xs
      drop xs
      drop xs
      else
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _t0 = + n 1  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = con Cons y a  ; Δ{ab}
      let _t0 = con Nil  ; Δ{}
      let _t1 = con Nil  ; Δ{}
      let _t2 = < n 1  ; Δ{y ys}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call sortLength ys _t0  ; Δ{}
      ret case ys of
      ret if _t2 then
      ret n  ; Δ{}
      ret tuple _t0 _t1  ; Δ{} · makes heap
      ret tuple _t0 b  ; Δ{ab} · makes heap
      ret ys  ; Δ{}
    (a, b) ->
    Cons x xt ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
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
    let _t1 = div n 2  ; Δ{}
    let _t2 = call splitAt$Int _t1 xs  ; Δ{} · makes tuple2$List$Int$List$Int
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == a b  ; Δ{}
    ret case _t2 of
    ret xs  ; Δ{}
  ; Δ{_t2}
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
  drop _t5 : List$Int
  drop _t7 : String
  else
  else
  else
  else
  let _d1000000 = putStrLn _t7  ; Δ{_t7}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = > a b  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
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
  ret _d1000000  ; Δ{}
  ret call sortByRun$$ge _t0 xs  ; Δ{} · makes List$Int
  ret case ab of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
consFst$Int y ab  =
ge a b  =
main  =
show$Int x  =
sortBy$$ge xs  =
sortByMerge$$ge xs ys  =
sortByRun$$ge n xs  =
sortLength xs n  =
splitAt$Int n xs  =
sum xs  =

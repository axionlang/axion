







          drop _t6 : String
          drop p : tuple2$String$String
          let $borrowcopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
          let $borrowcopy1 = rtcall axion_strcat y ""  ; Δ{$borrowcopy0} · makes String
          let _d1000000 = putStrLn _t6  ; Δ{_t6 p}
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes heap
          let _t0 = tuple x y  ; Δ{} · makes heap
          let _t6 = rtcall axion_strcat x y  ; Δ{p} · makes String
          ret _d1000000  ; Δ{}
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Nothing  ; Δ{}
          ret con Nothing  ; Δ{}
        (x, y) ->
        Cons y _ ->
        Cons y _ ->
        Nil ->
        Nil ->
      drop _t5
      drop _t5 : Maybe$tuple2$String$String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case p of
      ret case ys of
      ret case ys of
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret putStrLn "none"  ; Δ{}
    Cons x _ ->
    Cons x _ ->
    Just p ->
    Nil ->
    Nil ->
    Nothing ->
    else
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{_t5}
  ; Δ{p}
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
  drop _t2 : List$String
  drop _t4 : List$String
  else
  else
  else
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t1 = con Cons "b" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t2 = con Cons "a" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = con Nil  ; Δ{_t2} · makes List$String
  let _t4 = con Cons "c" _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$String
  let _t5 = call grabHeads$String$String _t2 _t4  ; Δ{_t2 _t4} · makes Maybe$tuple2$String$String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret case _t5 of
  ret case xs of
  ret case xs of
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$tuple2$String$String _p  =
axion_drop_tuple2$String$String _p  =
grabHeads xs ys  =
grabHeads$String$String xs ys  =
main  =

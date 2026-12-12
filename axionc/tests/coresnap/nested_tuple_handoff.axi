









            drop a1 : tuple2$Int$String
            drop b1 : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Int$String
            drop y : tuple2$Int$String
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            let _d1000000 = + _t1 1  ; Δ{x y}
            let _d1000000 = call eqIS a1 b1  ; Δ{x y}
            let _t1 = rtcall axion_str_cmp a1 b1  ; Δ{x y}
            ret 0  ; Δ{x y}
            ret 0  ; Δ{}
            ret _d1000000  ; Δ{x y}
            ret _d1000000  ; Δ{}
          else
          else
          let _t0 = == a0 b0  ; Δ{x y}
          let _t0 = == a0 b0  ; Δ{x y}
          ret if _t0 then
          ret if _t0 then
        (b0, b1) ->
        (b0, b1) ->
      ret case y of
      ret case y of
    (a0, a1) ->
    (a0, a1) ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - i 1  ; Δ{}
    let _t2 = call mk i  ; Δ{} · makes tuple2$Int$tuple2$Int$String
    let _t3 = call mk i  ; Δ{_t2} · makes tuple2$Int$tuple2$Int$String
    let _t4 = call eqN _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3}
    let _t5 = + acc _t4  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call loop _t1 _t5  ; Δ{}
  ; Δ{x y}
  ; Δ{x y}
  ; Δ{x}
  ; Δ{x}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_tuple2$Int$String _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == i 0  ; Δ{}
  let _t0 = call loop 100 0  ; Δ{}
  let _t0 = rtcall axion_strcat "s" ""  ; Δ{} · makes String
  let _t1 = call show$Int _t0  ; Δ{} · makes String
  let _t1 = tuple n _t0  ; Δ{_t0} · moves{_t0} · makes heap
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case x of
  ret case x of
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret tuple n _t1  ; Δ{_t1} · moves{_t1} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_tuple2$Int$String _p  =
axion_drop_tuple2$Int$tuple2$Int$String _p  =
eqIS x y  =
eqN x y  =
loop i acc  =
main  =
mk n  =
show$Int x  =

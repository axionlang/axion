

















                      drop _t25 : Deep
                      drop _t26 : String
                      let _d1000000 = putStrLn _t26  ; Δ{_t26}
                      let _t21 = rtcall axion_strcat "x" ""  ; Δ{} · makes String
                      let _t22 = rtcall axion_strcat "y" ""  ; Δ{_t21} · makes String
                      let _t23 = tuple _t21 _t22  ; Δ{_t21 _t22} · moves{_t21 _t22} · makes heap
                      let _t24 = tuple _t23 1  ; Δ{_t23} · moves{_t23} · makes heap
                      let _t25 = con Deep _t24  ; Δ{_t24} · moves{_t24} · makes Deep
                      let _t26 = call inner _t25  ; Δ{_t25} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t18 : Both$String
                  drop _t19 : String
                  let _t15 = rtcall axion_strcat "a" ""  ; Δ{} · makes String
                  let _t16 = rtcall axion_strcat "b" ""  ; Δ{_t15} · makes String
                  let _t17 = tuple _t15 _t16  ; Δ{_t15 _t16} · moves{_t15 _t16} · makes heap
                  let _t18 = con Both _t17  ; Δ{_t17} · moves{_t17} · makes Both$String
                  let _t19 = call joinBoth _t18  ; Δ{_t18} · makes String
                  let _t20 = putStrLn _t19  ; Δ{_t19}
                  ret case _t20 of
                _ ->
              drop _t11 : Both$Int
              drop _t13 : String
              let _t10 = tuple 7 9  ; Δ{} · makes heap
              let _t11 = con Both _t10  ; Δ{_t10} · moves{_t10} · makes Both$Int
              let _t12 = call larger _t11  ; Δ{_t11}
              let _t13 = call show$Int _t12  ; Δ{} · makes String
              let _t14 = putStrLn _t13  ; Δ{_t13}
              ret case _t14 of
              ret rtcall axion_strcat a b  ; Δ{} · makes String
            (a, b) ->
            _ ->
            ret x  ; Δ{}
            ret y  ; Δ{}
          drop _t0 : String
          drop _t8 : String
          drop e2 : Entry
          else
          let _d1000000 = rtcall axion_strcat x _t0  ; Δ{_t0} · makes String
          let _t0 = < x y  ; Δ{}
          let _t0 = rtcall axion_strcat "+" y  ; Δ{} · makes String
          let _t7 = call total e2  ; Δ{e2}
          let _t8 = call show$Int _t7  ; Δ{} · makes String
          let _t9 = putStrLn _t8  ; Δ{_t8}
          let e2 = call bump e  ; Δ{e} · moves{e} · makes Entry
          ret + k n  ; Δ{}
          ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
          ret case _t9 of
          ret case q of
          ret if _t0 then
          ret s  ; Δ{}
        (_, k) ->
        (q, _) ->
        (s, _) ->
        (x, y) ->
        (x, y) ->
        _ ->
      drop _t5 : String
      drop e
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _t0 = + n 1  ; Δ{p}
      let _t4 = call total e  ; Δ{e}
      let _t5 = call show$Int _t4  ; Δ{e} · makes String
      let _t6 = putStrLn _t5  ; Δ{_t5 e}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t6 of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case t of
      ret con Entry p _t0  ; Δ{p} · moves{p} · makes Entry
    Both p ->
    Both p ->
    Deep t ->
    Entry p _ ->
    Entry p n ->
    Entry p n ->
    _ ->
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{e}
  ; Δ{e}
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
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$tuple2$String$String$Int _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = rtcall axion_strcat "k" "ey"  ; Δ{} · makes String
  let _t1 = tuple _t0 4  ; Δ{_t0} · moves{_t0} · makes heap
  let _t2 = call key e  ; Δ{e}
  let _t3 = putStrLn _t2  ; Δ{e}
  let e = con Entry _t1 3  ; Δ{_t1} · moves{_t1} · makes Entry
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret case _t3 of
  ret case b of
  ret case b of
  ret case d of
  ret case e of
  ret case e of
  ret case e of
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Both$Int _p  =
axion_drop_Both$String _p  =
axion_drop_Deep _p  =
axion_drop_Entry _p  =
axion_drop_List _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple2$tuple2$String$String$Int _p  =
bump e  =
inner d  =
joinBoth b  =
key e  =
larger b  =
main  =
show$Int x  =
total e  =

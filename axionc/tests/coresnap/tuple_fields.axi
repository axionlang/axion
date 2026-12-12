





















                      drop _t26 : String
                      let _d1000000 = putStrLn _t26  ; Δ{_t26}
                      let _t21 = rtcall axion_strcat "x" ""  ; Δ{} · makes String
                      let _t22 = rtcall axion_strcat "y" ""  ; Δ{_t21} · makes String
                      let _t23 = tuple _t21 _t22  ; Δ{_t21 _t22} · moves{_t21 _t22} · makes heap
                      let _t24 = tuple _t23 1  ; Δ{_t23} · moves{_t23} · makes heap
                      let _t25 = con Deep _t24  ; Δ{_t24} · moves{_t24} · makes Deep
                      let _t26 = call inner$own0 _t25  ; Δ{_t25} · moves{_t25} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t19 : String
                  let _t15 = rtcall axion_strcat "a" ""  ; Δ{} · makes String
                  let _t16 = rtcall axion_strcat "b" ""  ; Δ{_t15} · makes String
                  let _t17 = tuple _t15 _t16  ; Δ{_t15 _t16} · moves{_t15 _t16} · makes heap
                  let _t18 = con Both _t17  ; Δ{_t17} · moves{_t17} · makes Both$String
                  let _t19 = call joinBoth$own0 _t18  ; Δ{_t18} · moves{_t18} · makes String
                  let _t20 = putStrLn _t19  ; Δ{_t19}
                  ret case _t20 of
                _ ->
              drop _t13 : String
              drop a : String
              drop b : String
              drop q : tuple2$String$String skip{0 1}
              let _d1000000 = rtcall axion_strcat a b  ; Δ{t} · makes String
              let _t10 = tuple 7 9  ; Δ{} · makes heap
              let _t11 = con Both _t10  ; Δ{_t10} · moves{_t10} · makes Both$Int
              let _t12 = call larger$own0 _t11  ; Δ{_t11} · moves{_t11}
              let _t13 = call show$Int _t12  ; Δ{} · makes String
              let _t14 = putStrLn _t13  ; Δ{_t13}
              ret _d1000000  ; Δ{_d1000000 t} · moves{_d1000000}
              ret case _t14 of
              ret rtcall axion_strcat a b  ; Δ{} · makes String
            (a, b) ->
            (a, b) ->
            _ ->
            ret x  ; Δ{}
            ret x  ; Δ{}
            ret y  ; Δ{}
            ret y  ; Δ{}
          drop _t0 : String
          drop _t0 : String
          drop _t8 : String
          drop p : tuple2$Int$Int
          drop p : tuple2$String$Int
          drop p : tuple2$String$String skip{0 1}
          drop t : tuple2$tuple2$String$String$Int skip{0}
          drop x : String
          drop y : String
          else
          else
          let _d1000000 = rtcall axion_strcat x _t0  ; Δ{_t0 p} · makes String
          let _d1000000 = rtcall axion_strcat x _t0  ; Δ{_t0} · makes String
          let _t0 = < x y  ; Δ{}
          let _t0 = < x y  ; Δ{}
          let _t0 = rtcall axion_strcat "+" y  ; Δ{p} · makes String
          let _t0 = rtcall axion_strcat "+" y  ; Δ{} · makes String
          let _t7 = call total$own0 e2  ; Δ{e2} · moves{e2}
          let _t8 = call show$Int _t7  ; Δ{} · makes String
          let _t9 = putStrLn _t8  ; Δ{_t8}
          let e2 = call bump e  ; Δ{e} · moves{e} · makes Entry
          ret + k n  ; Δ{}
          ret + k n  ; Δ{}
          ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
          ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
          ret case _t9 of
          ret case q of
          ret case q of
          ret if _t0 then
          ret if _t0 then
          ret s  ; Δ{}
        (_, k) ->
        (_, k) ->
        (q, _) ->
        (q, _) ->
        (s, _) ->
        (x, y) ->
        (x, y) ->
        (x, y) ->
        (x, y) ->
        _ ->
      drop _t5 : String
      drop b
      drop b
      drop d
      drop e
      drop e
      let _t0 = + n 1  ; Δ{p}
      let _t4 = call total e  ; Δ{e}
      let _t5 = call show$Int _t4  ; Δ{e} · makes String
      let _t6 = putStrLn _t5  ; Δ{_t5 e}
      ret case _t6 of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case t of
      ret case t of
      ret con Entry p _t0  ; Δ{p} · moves{p} · makes Entry
    Both p ->
    Both p ->
    Both p ->
    Both p ->
    Deep t ->
    Deep t ->
    Entry p _ ->
    Entry p n ->
    Entry p n ->
    Entry p n ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{e}
  ; Δ{e}
  ; Δ{p}
  ; Δ{p}
  ; Δ{p}
  ; Δ{t}
  ; Δ{t}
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
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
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
  ret call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  ret call axion_drop_tuple2$String$Int _dd0  ; Δ{}
  ret call axion_drop_tuple2$String$String _dd0  ; Δ{}
  ret call axion_drop_tuple2$tuple2$String$String$Int _dd0  ; Δ{}
  ret case _t3 of
  ret case b of
  ret case b of
  ret case b of
  ret case b of
  ret case d of
  ret case d of
  ret case e of
  ret case e of
  ret case e of
  ret case e of
  ret if _dd1 then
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
inner$own0 d  =
joinBoth b  =
joinBoth$own0 b  =
key e  =
larger b  =
larger$own0 b  =
main  =
show$Int x  =
total e  =
total$own0 e  =

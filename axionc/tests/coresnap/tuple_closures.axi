

























                              drop $tup11 : Closure
                              drop l : tuple2$String$Closure skip{1}
                              let _d1000001 = rtcall axion_closure_copy $tup11  ; Δ{g l} · makes Closure
                              ret _d1000001  ; Δ{_d1000001 g l} · moves{_d1000001}
                            (_, $tup11) ->
                          drop _t0 : Closure
                          drop _t21 : Closure
                          drop _t24 : Closure
                          drop _t28 : String
                          drop _t30 : Closure
                          drop _t32 : String
                          drop _t4 : Closure
                          let _d1000000 = putStrLn _t32  ; Δ{_t32 g l}
                          let _t30 = case l of
                          let _t31 = callclo _t30 10  ; Δ{g l}
                          let _t32 = showInt _t31  ; Δ{g l} · makes String
                          ret _d1000000  ; Δ{g l}
                          ret rtcall axion_strcat $tup10 ""  ; Δ{g l} · makes String
                        ($tup10, _) ->
                        _ ->
                      drop $tup9 : Closure
                      drop _t27 : String
                      drop g : tuple2$Closure$Closure skip{1}
                      let _d1000002 = rtcall axion_closure_copy $tup9  ; Δ{g} · makes Closure
                      let _t27 = rtcall axion_strcat "ab" "c"  ; Δ{g} · makes String
                      let _t28 = case l of
                      let _t29 = putStrLn _t28  ; Δ{g l}
                      let l = call labelled _t27  ; Δ{_t27 g} · makes tuple2$String$Closure
                      ret _d1000002  ; Δ{_d1000002 g} · moves{_d1000002}
                      ret case _t29 of
                    (_, $tup9) ->
                    _ ->
                  drop _t25 : String
                  let _t24 = case g of
                  let _t25 = callclo _t24 "rui"  ; Δ{g} · makes String
                  let _t26 = putStrLn _t25  ; Δ{_t25 g}
                  ret case _t26 of
                  ret rtcall axion_closure_copy $tup8  ; Δ{g} · makes Closure
                ($tup8, _) ->
                _ ->
              drop _t20 : String
              drop _t22 : String
              let _t20 = rtcall axion_strcat "hel" "lo"  ; Δ{} · makes String
              let _t21 = case g of
              let _t22 = callclo _t21 "ana"  ; Δ{g} · makes String
              let _t23 = putStrLn _t22  ; Δ{_t22 g}
              let g = call greeters _t20  ; Δ{_t20} · makes tuple2$Closure$Closure
              ret case _t23 of
            _ ->
          drop _t10 : tuple2$Closure$Closure
          drop _t13 : tuple2$Closure$Closure
          drop _t18 : String
          drop _t8 : tuple2$Closure$Closure
          drop p : tuple2$Closure$Closure
          let _t10 = call pairOf 4  ; Δ{p} · makes tuple2$Closure$Closure
          let _t11 = call firstOnly _t10  ; Δ{_t10 p}
          let _t12 = + _t9 _t11  ; Δ{p}
          let _t13 = call pairOf 5  ; Δ{p} · makes tuple2$Closure$Closure
          let _t14 = call byPattern _t13  ; Δ{_t13 p}
          let _t15 = + _t12 _t14  ; Δ{p}
          let _t16 = call twice p  ; Δ{p}
          let _t17 = + _t15 _t16  ; Δ{}
          let _t18 = showInt _t17  ; Δ{} · makes String
          let _t19 = putStrLn _t18  ; Δ{_t18}
          let _t8 = call pairOf 2  ; Δ{p} · makes tuple2$Closure$Closure
          let _t9 = call useBoth _t8  ; Δ{_t8 p}
          ret case _t19 of
          ret rtcall axion_closure_copy $tup7  ; Δ{p} · makes Closure
        (_, $tup7) ->
        _ ->
      drop _t6 : String
      drop f : Closure
      drop g : Closure
      drop p : tuple2$Closure$Closure skip{0 1}
      let _d1000000 = callclo f _t0  ; Δ{p}
      let _t0 = callclo g 4  ; Δ{p}
      let _t0 = callclo g 4  ; Δ{}
      let _t4 = case p of
      let _t5 = callclo _t4 10  ; Δ{p}
      let _t6 = showInt _t5  ; Δ{p} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6 p}
      ret $tup0  ; Δ{}
      ret $tup1  ; Δ{}
      ret $tup2  ; Δ{}
      ret $tup3  ; Δ{}
      ret $tup4  ; Δ{}
      ret $tup5  ; Δ{}
      ret _d1000000  ; Δ{p}
      ret callclo f _t0  ; Δ{}
      ret case _t7 of
      ret rtcall axion_closure_copy $tup6  ; Δ{p} · makes Closure
    ($tup0, _) ->
    ($tup2, _) ->
    ($tup3, _) ->
    ($tup4, _) ->
    ($tup6, _) ->
    (_, $tup1) ->
    (_, $tup5) ->
    (f, g) ->
    (f, g) ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{g l}
  ; Δ{g l}
  ; Δ{g l}
  ; Δ{g}
  ; Δ{g}
  ; Δ{g}
  ; Δ{g}
  ; Δ{p}
  ; Δ{p}
  ; Δ{p}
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
  drop _c0 : String
  drop _c0 : String
  drop _c0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t2 : String
  drop n : String
  drop n : String
  else
  let $clocopy0 = rtcall axion_strcat g ""  ; Δ{_t0} · makes String
  let $clocopy1 = rtcall axion_strcat g ""  ; Δ{} · makes String
  let $clocopy2 = rtcall axion_strcat s ""  ; Δ{_t0} · makes String
  let _c0 = loadraw _p+24  ; Δ{}
  let _c0 = loadraw _p+24  ; Δ{}
  let _c0 = loadraw _p+24  ; Δ{}
  let _d1000000 = rtcall axion_strcat g _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat n _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = rtcall axion_closure_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = closure lam$0 k owning  ; Δ{} · makes Closure
  let _t0 = closure lam$2 $clocopy1 owning  ; Δ{$clocopy1} · moves{$clocopy1} · makes Closure
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_strcat "! " g  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat ", " n  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s ":"  ; Δ{} · makes String
  let _t1 = callclo _t0 1  ; Δ{}
  let _t1 = callclo _t0 10  ; Δ{p}
  let _t1 = case p of
  let _t1 = closure lam$1 k owning  ; Δ{_t0} · makes Closure
  let _t1 = closure lam$3 $clocopy0 owning  ; Δ{$clocopy0 _t0} · moves{$clocopy0} · makes Closure
  let _t1 = closure lam$4 $clocopy2 owning  ; Δ{$clocopy2 _t0} · moves{$clocopy2} · makes Closure
  let _t2 = callclo _t1 1  ; Δ{}
  let _t2 = case p of
  let _t2 = showInt _t1  ; Δ{p} · makes String
  let _t3 = callclo _t0 _t2  ; Δ{}
  let _t3 = callclo _t2 2  ; Δ{}
  let _t3 = putStrLn _t2  ; Δ{_t2 p}
  let _t4 = case p of
  let _t5 = callclo _t4 3  ; Δ{}
  let p = call pairOf 3  ; Δ{} · makes tuple2$Closure$Closure
  ret * x k  ; Δ{}
  ret + _t1 _t3  ; Δ{}
  ret + _t3 _t5  ; Δ{}
  ret + x _t0  ; Δ{}
  ret + x k  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret callclo _t0 5  ; Δ{}
  ret case _t3 of
  ret case p of
  ret case p of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
  ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
  ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_clo$lam$0 _p  =
axion_drop_clo$lam$1 _p  =
axion_drop_clo$lam$2 _p  =
axion_drop_clo$lam$3 _p  =
axion_drop_clo$lam$4 _p  =
axion_drop_tuple2$Closure$Closure _p  =
axion_drop_tuple2$Closure$Closure_skip_0 _p  =
axion_drop_tuple2$Closure$Closure_skip_1 _p  =
axion_drop_tuple2$String$Closure _p  =
axion_drop_tuple2$String$Closure_skip_1 _p  =
byPattern p  =
byPattern$own0 p  =
firstOnly p  =
greeters g  =
labelled s  =
lam$0 [env k]x  =
lam$1 [env k]x  =
lam$2 [env g]n  =
lam$3 [env g]n  =
lam$4 [env s]x  =
main  =
pairOf k  =
twice p  =
useBoth p  =

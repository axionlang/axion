






























                          drop _t36
                          drop _t37
                          drop _t43 : List$Closure
                          drop _t46 : String
                          drop f2 : Closure
                          let $clocp0 = rtcall axion_closure_copy f2  ; Δ{_t42 f2} · makes Closure
                          let $clocp1 = rtcall axion_closure_copy f2  ; Δ{_t41 f2} · makes Closure
                          let _d1000000 = putStrLn _t46  ; Δ{_t46}
                          let _t35 = 1  ; Δ{}
                          let _t36 = closure lam$5  ; Δ{} · makes Closure
                          let _t37 = closure lam$6  ; Δ{_t36} · makes Closure
                          let _t38 = callclo f2 6  ; Δ{f2}
                          let _t39 = callclo f2 7  ; Δ{f2}
                          let _t40 = + _t38 _t39  ; Δ{f2}
                          let _t41 = con Nil  ; Δ{f2} · makes List$Closure
                          let _t42 = con Cons $clocp1 _t41  ; Δ{$clocp1 _t41 f2} · moves{$clocp1 _t41} · makes List$Closure
                          let _t43 = con Cons $clocp0 _t42  ; Δ{$clocp0 _t42} · moves{$clocp0 _t42} · makes List$Closure
                          let _t44 = call callAll _t43 1  ; Δ{_t43}
                          let _t45 = + _t40 _t44  ; Δ{}
                          let _t46 = call show$Int _t45  ; Δ{} · makes String
                          let f2 = call pick _t35 _t36 _t37  ; Δ{_t36 _t37} · makes Closure
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t30 : Maybe$Closure
                      drop _t31 : List$Closure
                      drop _t33 : String
                      drop satclo3
                      drop satclo4 : Closure
                      let _t30 = call store satclo3  ; Δ{satclo3} · makes Maybe$Closure
                      let _t31 = call twice satclo4  ; Δ{satclo4} · makes List$Closure
                      let _t32 = call callAll _t31 1  ; Δ{_t31}
                      let _t33 = call show$Int _t32  ; Δ{} · makes String
                      let _t34 = putStrLn _t33  ; Δ{_t33}
                      let satclo3 = closure lam$4  ; Δ{} · makes Closure
                      let satclo4 = call getF _t30  ; Δ{_t30} · makes Closure
                      ret case _t34 of
                    _ ->
                  drop _t26 : Maybe$Closure
                  drop _t28 : String
                  drop satclo2 : Closure
                  let _t26 = call store$$hoflam9  ; Δ{} · makes Maybe$Closure
                  let _t27 = call useBoth satclo2  ; Δ{satclo2}
                  let _t28 = call show$Int _t27  ; Δ{} · makes String
                  let _t29 = putStrLn _t28  ; Δ{_t28}
                  let satclo2 = call getF _t26  ; Δ{_t26} · makes Closure
                  ret case _t29 of
                _ ->
              drop _t22 : Maybe$Closure
              drop _t24 : String
              drop satclo0 : Closure
              drop satclo1 : Closure
              let _t21 = call show$Int 381  ; Δ{} · makes String
              let _t22 = call store satclo0  ; Δ{satclo0} · makes Maybe$Closure
              let _t23 = call useBoth satclo1  ; Δ{satclo1}
              let _t24 = call show$Int _t23  ; Δ{} · makes String
              let _t25 = putStrLn _t24  ; Δ{_t24}
              let satclo0 = call mkT _t21 9  ; Δ{_t21} · moves{_t21} · makes Closure
              let satclo1 = call getF _t22  ; Δ{_t22} · makes Closure
              ret case _t25 of
            _ ->
          drop _t15 : Closure
          drop _t16 : Closure
          drop _t17 : Closure
          drop _t19 : String
          let _t14 = 1  ; Δ{}
          let _t15 = call mkSL 8  ; Δ{} · makes Closure
          let _t16 = call mkSL 0  ; Δ{_t15} · makes Closure
          let _t17 = call pick _t14 _t15 _t16  ; Δ{_t15 _t16} · makes Closure
          let _t18 = callclo _t17 1  ; Δ{_t17}
          let _t19 = call show$Int _t18  ; Δ{} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19}
          ret case _t20 of
        _ ->
      drop _t0 : tuple2$Closure$Closure
      drop _t10 : Closure
      drop _t12 : String
      drop _t8 : Closure
      drop _t9
      let $fieldcopy0 = rtcall axion_closure_copy f  ; Δ{} · makes Closure
      let _d1000000 = + _t1 _t2  ; Δ{_t0}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Closure _dd0  ; Δ{}
      let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_closure_drop _dd2  ; Δ{}
      let _t0 = callclo f x  ; Δ{}
      let _t0 = rtcall axion_str_len a  ; Δ{}
      let _t1 = + _t0 b  ; Δ{}
      let _t1 = call callAll r x  ; Δ{}
      let _t1 = callclo g 1  ; Δ{_t0}
      let _t10 = call pick _t7 _t8 _t9  ; Δ{_t8 _t9} · makes Closure
      let _t11 = callclo _t10 6  ; Δ{_t10}
      let _t12 = call show$Int _t11  ; Δ{} · makes String
      let _t13 = putStrLn _t12  ; Δ{_t12}
      let _t2 = callclo h 2  ; Δ{_t0}
      let _t7 = 0  ; Δ{}
      let _t8 = call mkSL 0  ; Δ{} · makes Closure
      let _t9 = closure lam$3  ; Δ{_t8} · makes Closure
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret + _t0 _t1  ; Δ{}
      ret + _t1 z  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret case _t13 of
      ret closure lam$2  ; Δ{} · makes Closure
    (a, b) ->
    (g, h) ->
    Cons f r ->
    Just f ->
    Nil ->
    Nothing ->
    _ ->
    else
    else
    else
    let $aliascopy0 = rtcall axion_closure_copy f  ; Δ{} · makes Closure
    let $aliascopy1 = rtcall axion_closure_copy g  ; Δ{} · makes Closure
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
    ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
    ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{_t0}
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
  drop _c0 : String
  drop _c0 : tuple2$String$Int
  drop _t0 : String
  drop _t1 : Closure
  drop _t2 : Closure
  drop _t3 : Closure
  drop _t5 : String
  drop s : String
  drop t : tuple2$String$Int
  else
  else
  else
  else
  let $clocopy0 = rtcall axion_strcat s ""  ; Δ{s} · makes String
  let $clocopy1 = call axion_copy_tuple2$String$Int t  ; Δ{t} · makes tuple2$String$Int
  let $clocp0 = rtcall axion_closure_copy f  ; Δ{_t1} · makes Closure
  let $clocp0 = rtcall axion_closure_copy f  ; Δ{} · makes Closure
  let $clocp0 = rtcall axion_closure_copy f  ; Δ{} · makes Closure
  let $clocp1 = rtcall axion_closure_copy f  ; Δ{$clocp0} · makes Closure
  let $clocp1 = rtcall axion_closure_copy f  ; Δ{_t0} · makes Closure
  let _c0 = loadraw _p+24  ; Δ{}
  let _c0 = loadraw _p+24  ; Δ{}
  let _d1000000 = call mkS _t0 eta$1  ; Δ{_t0}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = rtcall axion_closure_drop _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = call both f  ; Δ{} · makes tuple2$Closure$Closure
  let _t0 = call show$Int 3  ; Δ{} · makes String
  let _t0 = closure lam$7 owning  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Closure
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = call mkSL 8  ; Δ{} · makes Closure
  let _t1 = con Cons $clocp1 _t0  ; Δ{$clocp1 _t0} · moves{$clocp1 _t0} · makes List$Closure
  let _t2 = call mkSL 0  ; Δ{_t1} · makes Closure
  let _t3 = call pick _t0 _t1 _t2  ; Δ{_t1 _t2} · makes Closure
  let _t4 = callclo _t3 1  ; Δ{_t3}
  let _t5 = call show$Int _t4  ; Δ{} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5}
  let s = call show$Int n  ; Δ{} · makes String
  let t = tuple nm k  ; Δ{} · makes heap
  ret * z 2  ; Δ{}
  ret * z 2  ; Δ{}
  ret + _t0 z  ; Δ{}
  ret + _t0 z  ; Δ{}
  ret + z 1  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call hoflam9 eta$5  ; Δ{}
  ret call mkS "bc" eta$3  ; Δ{}
  ret case _t0 of
  ret case _t6 of
  ret case fs of
  ret case m of
  ret case t of
  ret closure lam$0 $clocopy0 owning  ; Δ{$clocopy0} · moves{$clocopy0} · makes Closure
  ret closure lam$1 $clocopy1 owning  ; Δ{$clocopy1} · moves{$clocopy1} · makes Closure
  ret con Cons $clocp0 _t1  ; Δ{$clocp0 _t1} · moves{$clocp0 _t1} · makes List$Closure
  ret con Just $clocp0  ; Δ{$clocp0} · moves{$clocp0} · makes Maybe$Closure
  ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$Closure
  ret if b then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret tuple $clocp0 $clocp1  ; Δ{$clocp0 $clocp1} · moves{$clocp0 $clocp1} · makes heap
  ret z  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Closure _p  =
axion_drop_Maybe$Closure _p  =
axion_drop_clo$lam$0 _p  =
axion_drop_clo$lam$1 _p  =
axion_drop_clo$lam$7 _p  =
axion_drop_tuple2$Closure$Closure _p  =
axion_drop_tuple2$String$Int _p  =
both f  =
callAll fs x  =
getF m  =
hoflam9 z  =
lam$0 [env s]z  =
lam$1 [env t]z  =
lam$2 [env ]z  =
lam$3 [env ]z  =
lam$4 [env ]eta$1  =
lam$5 [env ]eta$3  =
lam$6 [env ]z  =
lam$7 [env ]eta$5  =
main  =
mkS s z  =
mkSL n  =
mkT nm k  =
pick b f g  =
show$Int x  =
store f  =
store$$hoflam9  =
twice f  =
useBoth f  =

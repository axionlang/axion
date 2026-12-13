
















                              drop _t26 : Cfg
                              drop _t28 : String
                              drop mkc
                              let _d1000000 = putStrLn _t28  ; Δ{_t28}
                              let _t26 = callclo mkc 5  ; Δ{mkc} · makes Cfg
                              let _t27 = field level _t26  ; Δ{_t26}
                              let _t28 = call show$Int _t27  ; Δ{} · makes String
                              let mkc = closure lam$6  ; Δ{} · makes Closure
                              ret _d1000000  ; Δ{}
                            _ ->
                          drop _t24 : String
                          drop k
                          let _t21 = callclo k 1  ; Δ{k}
                          let _t22 = callclo k 2  ; Δ{k}
                          let _t23 = + _t21 _t22  ; Δ{}
                          let _t24 = call show$Int _t23  ; Δ{} · makes String
                          let _t25 = putStrLn _t24  ; Δ{_t24}
                          let k = closure lam$5 m  ; Δ{} · makes Closure
                          let m = + 3 4  ; Δ{}
                          ret case _t25 of
                        _ ->
                      drop _t14 : String
                      drop _t16 : String
                      drop _t17 : String
                      drop _t18 : String
                      drop _t19 : String
                      drop b : Box
                      drop fld
                      drop num
                      let _t13 = rtcall axion_strcat "d" ""  ; Δ{} · makes String
                      let _t14 = callclo fld 1  ; Δ{b fld num} · makes String
                      let _t15 = callclo num 1  ; Δ{_t14 b fld num}
                      let _t16 = call show$Int _t15  ; Δ{_t14 b fld} · makes String
                      let _t17 = callclo fld 2  ; Δ{_t14 _t16 b fld} · makes String
                      let _t18 = rtcall axion_strcat _t16 _t17  ; Δ{_t14 _t16 _t17} · makes String
                      let _t19 = rtcall axion_strcat _t14 _t18  ; Δ{_t14 _t18} · makes String
                      let _t20 = putStrLn _t19  ; Δ{_t19}
                      let b = con Box _t13 3  ; Δ{_t13} · moves{_t13} · makes Box
                      let fld = closure lam$3 b  ; Δ{b} · makes Closure
                      let num = closure lam$4 b  ; Δ{b fld} · makes Closure
                      ret case _t20 of
                    _ ->
                  drop s : String
                  let _t12 = putStrLn s  ; Δ{s}
                  ret case _t12 of
                _ ->
              drop _t10 : String
              drop h
              drop xs : List$String
              let _t10 = rtcall axion_str_join "," xs  ; Δ{s xs} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10 s}
              let _t6 = callclo h 1  ; Δ{h s} · makes String
              let _t7 = callclo h 2  ; Δ{_t6 h s} · makes String
              let _t8 = con Nil  ; Δ{_t6 _t7 s} · makes List$String
              let _t9 = con Cons _t7 _t8  ; Δ{_t6 _t7 _t8 s} · moves{_t7 _t8} · makes List$String
              let h = closure lam$2 s  ; Δ{s} · makes Closure
              let s = rtcall axion_strcat "c" ""  ; Δ{} · makes String
              let xs = con Cons _t6 _t9  ; Δ{_t6 _t9 s} · moves{_t6 _t9} · makes List$String
              ret case _t11 of
            _ ->
          drop _t4 : String
          drop f0
          let _t4 = callclo f0 "x"  ; Δ{f0} · makes String
          let _t5 = putStrLn _t4  ; Δ{_t4}
          let f0 = closure lam$1  ; Δ{} · makes Closure
          ret case _t5 of
        _ ->
      drop _t2 : String
      let $aliascopy1 = rtcall axion_strcat t ""  ; Δ{} · makes String
      let _t2 = call app$$hoflam10 "b"  ; Δ{} · makes String
      let _t3 = putStrLn _t2  ; Δ{_t2}
      ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
      ret case _t3 of
      ret n  ; Δ{}
    Box t n ->
    Box t n ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{s}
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
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop eta$1 : String
  drop eta$3 : String
  drop g
  else
  else
  let $aliascopy0 = rtcall axion_strcat s ""  ; Δ{} · makes String
  let _d1000000 = call hoflam10 eta$1  ; Δ{} · makes String
  let _d1000000 = call mk _t0 eta$3  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call show$Int l  ; Δ{} · makes String
  let _t0 = callclo g "a"  ; Δ{g} · makes String
  let _t0 = rtcall axion_strcat "s7" ""  ; Δ{} · makes String
  let _t1 = putStrLn _t0  ; Δ{_t0}
  let _t1 = rtcall axion_strcat "n" _t0  ; Δ{_t0} · makes String
  let g = closure lam$0  ; Δ{} · makes Closure
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call hoflam10 s  ; Δ{} · makes String
  ret case _t1 of
  ret case b of
  ret case b of
  ret if _dd1 then
  ret if _dd3 then
  ret m  ; Δ{}
  ret record Cfg { name = _t1 level = l}  ; Δ{_t1} · moves{_t1} · makes Cfg
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_strcat d xs  ; Δ{} · makes String
  ret rtcall axion_strcat x "!"  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
app$$hoflam10 s  =
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_Cfg _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
hoflam10 x  =
lam$0 [env ]eta$1  =
lam$1 [env ]eta$3  =
lam$2 [env s]n  =
lam$3 [env b]k  =
lam$4 [env b]k  =
lam$5 [env m]u  =
lam$6 [env ]l  =
main  =
mk d xs  =
show$Int x  =

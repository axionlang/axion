




















              drop _t10 : String
              let _d1000000 = putStrLn _t10  ; Δ{_t10}
              let _t10 = showInt _t9  ; Δ{} · makes String
              let _t9 = call readLast 4  ; Δ{}
              ret _d1000000  ; Δ{}
            _ ->
          drop _t7 : String
          let _t6 = call readThenShare 4  ; Δ{}
          let _t7 = showInt _t6  ; Δ{} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _t4 : String
      drop l
      drop l : List$Int
      let _t0 = call sumL r  ; Δ{}
      let _t0 = call sumL$own0 r  ; Δ{r y} · moves{r}
      let _t3 = call shellFirst 3  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t5 of
    Cons y r ->
    Cons y r ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
   --> axionc/tests/fixtures/update_share_chain.axi:10:10
   |
   |          ^ this is `sum`
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `sum l` reads (or consumes) the list the same way, natively too
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t5 : String
  drop b0 : P skip{1 3}
  drop b0 : P skip{1 3}
  drop b1 : P skip{1 2 3}
  drop b1 : P skip{1 2 3}
  drop b1 : P skip{1 2 3}
  drop b1 : P skip{1 2 3}
  drop b2 : P skip{2}
  drop b2 : P skip{2}
  drop b2 : P skip{2}
  drop p : P
  else
  else
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+24  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call m b2  ; Δ{b0 b1 b2}
  let _t0 = call two 2  ; Δ{}
  let _t0 = con Nil  ; Δ{b0} · makes List$Int
  let _t0 = con Nil  ; Δ{b0} · makes List$Int
  let _t0 = field n p  ; Δ{}
  let _t0 = field n p  ; Δ{}
  let _t0 = rtcall axion_strcat "x" "y"  ; Δ{b0 b1} · makes String
  let _t0 = showInt k  ; Δ{} · makes String
  let _t1 = call m b1  ; Δ{b0 b1 b2}
  let _t1 = call m b2  ; Δ{b0 b1 b2}
  let _t1 = con Cons 2 _t0  ; Δ{_t0 b0} · moves{_t0} · makes List$Int
  let _t1 = field s b1  ; Δ{b0 b1 b2}
  let _t1 = field s p  ; Δ{}
  let _t1 = field s p  ; Δ{}
  let _t1 = rtcall axion_strcat "s" _t0  ; Δ{_t0} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = + _t0 _t1  ; Δ{b0 b1 b2}
  let _t2 = + k 1  ; Δ{_t1}
  let _t2 = call m b1  ; Δ{b0 b1 b2}
  let _t2 = con Cons 1 _t1  ; Δ{_t1 b0} · moves{_t1} · makes List$Int
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_str_len _t1  ; Δ{b0 b1 b2}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t3 = + _t0 _t2  ; Δ{}
  let _t3 = + _t0 _t2  ; Δ{}
  let _t3 = + _t1 _t2  ; Δ{b0 b1 b2}
  let _t3 = con Nil  ; Δ{_t1} · makes List$Int
  let _t3 = field xs b2  ; Δ{b0 b1 b2}
  let _t3 = field xs b2  ; Δ{b0 b1 b2}
  let _t3 = showInt 0  ; Δ{b0 b1} · makes String
  let _t4 = call m b1  ; Δ{b0 b1 b2}
  let _t4 = call sumL _t3  ; Δ{b0 b1 b2}
  let _t4 = call sumL$own0 _t3  ; Δ{b0 b1 b2}
  let _t4 = con Cons _t2 _t3  ; Δ{_t1 _t3} · moves{_t3} · makes List$Int
  let _t4 = field xs b2  ; Δ{b0 b1 b2}
  let _t4 = field xs p  ; Δ{}
  let _t4 = field xs p  ; Δ{}
  let _t5 = + _t2 _t4  ; Δ{b0 b1 b2}
  let _t5 = call sumL _t4  ; Δ{b0 b1 b2}
  let _t5 = call sumL _t4  ; Δ{}
  let _t5 = call sumL _t4  ; Δ{}
  let _t5 = con Cons k _t4  ; Δ{_t1 _t4} · moves{_t4} · makes List$Int
  let _t5 = field s b1  ; Δ{b0 b1 b2}
  let _t6 = + _t3 _t5  ; Δ{b0 b1 b2}
  let _t6 = + _t3 _t5  ; Δ{}
  let _t6 = + _t3 _t5  ; Δ{}
  let _t6 = call m$own0 b0  ; Δ{b0 b1 b2} · moves{b0}
  let _t6 = rtcall axion_str_len _t5  ; Δ{b0 b1 b2}
  let _t7 = + _t4 _t6  ; Δ{b0 b1 b2}
  let _t7 = call m$own0 b0  ; Δ{b0 b1 b2} · moves{b0}
  let _t7 = field t p  ; Δ{}
  let _t7 = field t p  ; Δ{}
  let _t8 = call m$own0 b2  ; Δ{b0 b1 b2} · moves{b2}
  let _t8 = rtcall axion_str_len _t7  ; Δ{}
  let _t8 = rtcall axion_str_len _t7  ; Δ{}
  let b0 = call mk k  ; Δ{} · makes P
  let b0 = call mk k  ; Δ{} · makes P
  let b0 = call mk k  ; Δ{} · makes P
  let b0 = call mk k  ; Δ{} · makes P
  let b1 = update b0 { n = 0 xs = _t2}  ; Δ{_t2 b0} · moves{_t2} · makes heap
  let b1 = update b0 { t = "" s = "w"}  ; Δ{b0} · makes heap
  let b1 = update b0 { t = ""}  ; Δ{b0} · makes heap
  let b1 = update b0 { xs = _t0}  ; Δ{_t0 b0} · moves{_t0} · makes heap
  let b2 = update b1 { n = 0 s = _t0}  ; Δ{_t0 b0 b1} · moves{_t0} · makes heap
  let b2 = update b1 { n = 2}  ; Δ{b0 b1} · makes heap
  let b2 = update b1 { s = "w"}  ; Δ{b0 b1} · makes heap
  let b2 = update b1 { s = _t3}  ; Δ{_t3 b0 b1} · moves{_t3} · makes heap
  ret + _t2 _t4  ; Δ{b0 b1 b2}
  ret + _t5 _t6  ; Δ{b1 b2}
  ret + _t6 _t7  ; Δ{b1 b2}
  ret + _t6 _t8  ; Δ{}
  ret + _t6 _t8  ; Δ{}
  ret + _t7 _t8  ; Δ{b0 b1}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret case _t2 of
  ret case l of
  ret case l of
  ret if _dd1 then
  ret if _dd1 then
  ret record P { n = k s = _t1 xs = _t5 t = "t"}  ; Δ{_t1 _t5} · moves{_t1 _t5} · makes P
  ret rtcall axion_array_free _p  ; Δ{}
10 | sumL l = case l of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_P _p  =
axion_drop_P_skip_0_1_2 _p  =
axion_drop_P_skip_0_1_3 _p  =
axion_drop_P_skip_0_2 _p  =
axion_drop_P_skip_0_2_3 _p  =
axion_drop_P_skip_1_3 _p  =
axion_drop_P_skip_2 _p  =
axion_drop_P_skip_2_3 _p  =
hint[AX0927]: `sumL` walks its list as the prelude's `sum` does
m p  =
m$own0 p  =
main  =
mk k  =
readLast k  =
readThenShare k  =
shellFirst k  =
sumL l  =
sumL$own0 l  =
two k  =

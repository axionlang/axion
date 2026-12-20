




















                      ret call framed "x"  ; Δ{}
                    _ ->
                  drop _t13 : String
                  drop b : Buffer
                  let _t13 = call shadowed b  ; Δ{b} · makes String
                  let _t14 = putStrLn _t13  ; Δ{_t13}
                  ret case _t14 of
                _ ->
              drop _t11 : String
              drop _t7
              let _t10 = call map$Int _t7 _t9  ; Δ{_t7 _t9 b} · moves{_t9} · makes List$String
              let _t11 = call strConcat$own0 _t10  ; Δ{_t10 b} · moves{_t10} · makes String
              let _t12 = putStrLn _t11  ; Δ{_t11 b}
              let _t7 = closure lam$4 b  ; Δ{b} · makes Closure
              let _t8 = con Nil  ; Δ{_t7 b} · makes List$Int
              let _t9 = con Cons 9 _t8  ; Δ{_t7 _t8 b} · moves{_t8} · makes List$Int
              ret case _t12 of
            _ ->
          drop _t2
          drop _t5 : String
          let _t2 = closure lam$3 b  ; Δ{b} · makes Closure
          let _t3 = call range 0 1  ; Δ{_t2 b} · makes List$Int
          let _t4 = call map$Int _t2 _t3  ; Δ{_t2 _t3 b} · moves{_t3} · makes List$String
          let _t5 = call strConcat$own0 _t4  ; Δ{_t4 b} · moves{_t4} · makes String
          let _t6 = putStrLn _t5  ; Δ{_t5 b}
          ret case _t6 of
        _ ->
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      let _t0 = call hoflamcap0 _cap0 _cap1 y  ; Δ{y ys} · makes String
      let _t0 = call hoflamcap0 _cap0 _cap1 y  ; Δ{} · makes String
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t1 = call map$$hoflamcap0 _cap0 _cap1 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflamcap0$own2 _cap0 _cap1 ys  ; Δ{_t0 y ys} · moves{ys} · makes List$String
      let _t1 = call map$Int f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = rtcall axion_poke_u8 b 1 105  ; Δ{b}
      ret case _t1 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1 y} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t2 = + acc lo  ; Δ{}
    let _t2 = call range _t1 hi  ; Δ{} · makes List$Int
    let _t2 = callclo c lo n  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret n  ; Δ{}
  ; Δ{b}
  ; Δ{b}
  ; Δ{b}
  ; Δ{b}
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
  drop _t1 : String
  drop _t2 : String
  drop _t3 : String
  drop _t4 : String
  drop _t5 : String
  drop abs
  drop chr
  drop putStrLn
  drop t : String
  drop xs : List$String
  else
  else
  else
  else
  else
  else
  let $clargcopy0 = rtcall axion_strcat s ""  ; Δ{putStrLn} · makes String
  let _d1000000 = callclo putStrLn $clargcopy0  ; Δ{$clargcopy0 putStrLn} · moves{$clargcopy0}
  let _d1000000 = putStr _t1  ; Δ{_t1}
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t2 _t5  ; Δ{_t2 _t5} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = call range 0 1  ; Δ{abs chr} · makes List$Int
  let _t0 = rtcall axion_buf_len b  ; Δ{}
  let _t0 = rtcall axion_getarg i  ; Δ{} · makes String
  let _t0 = rtcall axion_peek_u8 b i  ; Δ{}
  let _t0 = rtcall axion_peek_u8 b i  ; Δ{}
  let _t0 = rtcall axion_poke_u8 b 0 104  ; Δ{b}
  let _t0 = rtcall axion_strcat t "]\n"  ; Δ{} · makes String
  let _t1 = + k _t0  ; Δ{}
  let _t1 = call map$$hoflamcap0$own2 b chr _t0  ; Δ{_t0 abs chr} · moves{_t0} · makes List$String
  let _t1 = rtcall axion_buf_len b  ; Δ{_t0}
  let _t1 = rtcall axion_strcat "[" _t0  ; Δ{_t0} · makes String
  let _t2 = + _t1 93  ; Δ{_t0}
  let _t2 = call strConcat$own0 _t1  ; Δ{_t1 abs} · moves{_t1} · makes String
  let _t3 = callclo abs 3  ; Δ{_t2 abs}
  let _t3 = rtcall axion_chr _t2  ; Δ{_t0} · makes String
  let _t4 = showInt _t3  ; Δ{_t2} · makes String
  let _t5 = rtcall axion_strcat " " _t4  ; Δ{_t2 _t4} · makes String
  let abs = closure lam$1  ; Δ{chr} · makes Closure
  let b = rtcall axion_buf_new 4  ; Δ{} · makes Buffer
  let chr = closure lam$0 b  ; Δ{} · makes Closure
  let putStrLn = closure lam$2  ; Δ{} · makes Closure
  ret * k 10  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret callclo chr _t0  ; Δ{}
  ret case _t0 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_chr _t0  ; Δ{} · makes String
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret showInt _t1  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
framed s  =
hoflamcap0 b chr i  =
lam$0 [env b]k  =
lam$1 [env ]k  =
lam$2 [env ]t  =
lam$3 [env b]i  =
lam$4 [env b]i  =
main  =
map$$hoflamcap0 _cap0 _cap1 xs  =
map$$hoflamcap0$own2 _cap0 _cap1 xs  =
map$Int f xs  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =
shadowed b  =
strConcat xs  =
strConcat$own0 xs  =



































                              drop _t13 : String
                              drop _t17 : String
                              drop _t36 : String
                              drop _t37 : List$String
                              drop _t38 : String
                              drop _t39 : String
                              let _d1000000 = putStrLn _t39  ; Δ{_t39}
                              let _t36 = call strConcat ws  ; Δ{ws} · makes String
                              let _t37 = call rev$String ws  ; Δ{_t36 ws} · moves{ws} · makes List$String
                              let _t38 = call strConcat _t37  ; Δ{_t36 _t37} · makes String
                              let _t39 = rtcall axion_strcat _t36 _t38  ; Δ{_t36 _t38} · makes String
                              ret _d1000000  ; Δ{}
                            _ ->
                          drop _t34 : String
                          drop env : List$tuple2$String$String
                          let _t33 = call findKey "x" env  ; Δ{env ws} · makes Maybe$String
                          let _t34 = call fromMaybe$String "?" _t33  ; Δ{_t33 ws} · moves{_t33} · makes String
                          let _t35 = putStrLn _t34  ; Δ{_t34 ws}
                          ret case _t35 of
                        _ ->
                      drop $nf2 : tuple2$String$Int skip{0}
                      drop _t16 : String
                      drop _t28 : String
                      drop _t30 : String
                      drop _t31 : String
                      drop s$1 : String
                      let _d1000001 = rtcall axion_strcat s$1 _t16  ; Δ{$nf2 _t16 ws} · makes String
                      let _t16 = showInt n$2  ; Δ{$nf2 ws} · makes String
                      let _t23 = tuple "x" "1"  ; Δ{ws} · makes heap
                      let _t24 = tuple "y" "22"  ; Δ{_t23 ws} · makes heap
                      let _t25 = con Nil  ; Δ{_t23 _t24 ws} · makes List$tuple2$String$String
                      let _t26 = con Cons _t24 _t25  ; Δ{_t23 _t24 _t25 ws} · moves{_t24 _t25} · makes List$tuple2$String$String
                      let _t27 = call findKey "y" env  ; Δ{env ws} · makes Maybe$String
                      let _t28 = call fromMaybe$String "?" _t27  ; Δ{_t27 env ws} · moves{_t27} · makes String
                      let _t29 = call findKey "z" env  ; Δ{_t28 env ws} · makes Maybe$String
                      let _t30 = call fromMaybe$String "?" _t29  ; Δ{_t28 _t29 env ws} · moves{_t29} · makes String
                      let _t31 = rtcall axion_strcat _t28 _t30  ; Δ{_t28 _t30 env ws} · makes String
                      let _t32 = putStrLn _t31  ; Δ{_t31 env ws}
                      let env = con Cons _t23 _t26  ; Δ{_t23 _t26 ws} · moves{_t23 _t26} · makes List$tuple2$String$String
                      ret _d1000001  ; Δ{$nf2 _d1000001 ws} · moves{_d1000001}
                      ret case _t32 of
                    (s$1, n$2) ->
                    _ ->
                  drop $nf1 : tuple2$String$Int skip{0}
                  drop _t12 : String
                  drop _t15
                  drop _t15
                  drop _t19 : String
                  drop _t20 : String
                  drop _t21 : String
                  drop s : String
                  let _d1000002 = rtcall axion_strcat s _t12  ; Δ{$nf1 _t12 ns ws} · makes String
                  let _t12 = showInt n  ; Δ{$nf1 ns ws} · makes String
                  let _t19 = call lastOr$String "none" ws  ; Δ{ws} · makes String
                  let _t20 = call lastOr$String "none" ws  ; Δ{_t19 ws} · makes String
                  let _t21 = rtcall axion_strcat _t19 _t20  ; Δ{_t19 _t20 ws} · makes String
                  let _t22 = putStrLn _t21  ; Δ{_t21 ws}
                  ret _d1000002  ; Δ{$nf1 _d1000002 ns ws} · moves{_d1000002}
                  ret case $nf2 of
                  ret case _t22 of
                  ret rtcall axion_strcat "-" ""  ; Δ{ws} · makes String
                (s, n) ->
                Just $nf2 ->
                Nothing ->
                _ ->
              drop _t11
              drop _t11
              drop ns : List$Int
              let _t15 = call heads$String$Int ws ns  ; Δ{ns ws} · makes Maybe$tuple2$String$Int
              let _t17 = case _t15 of
              let _t18 = putStrLn _t17  ; Δ{ws}
              ret case $nf1 of
              ret case _t18 of
              ret rtcall axion_strcat "-" ""  ; Δ{ns ws} · makes String
            Just $nf1 ->
            Nothing ->
            _ ->
            let $borrowcopy0 = rtcall axion_strcat b ""  ; Δ{} · makes String
            ret call findKey$go k rest  ; Δ{} · makes Maybe$String
            ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$Int
          else
          let $borrowcopy0 = rtcall axion_strcat a ""  ; Δ{} · makes String
          let _t0 = rtcall axion_str_cmp a k  ; Δ{}
          let _t0 = tuple $borrowcopy0 b  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
          let _t0 = tuple a b  ; Δ{} · makes heap
          let _t1 = == _t0 0  ; Δ{}
          let _t11 = call heads$String$Int ws ns  ; Δ{ns ws} · makes Maybe$tuple2$String$Int
          let _t13 = case _t11 of
          let _t14 = putStrLn _t13  ; Δ{ns ws}
          ret case _t14 of
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$Int$Int
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$Int$Int
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$Int$Int
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$Int$Int
          ret if _t1 then
        (a, b) ->
        Cons b _ ->
        Cons b _ ->
        Nil ->
        Nil ->
        _ ->
        let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
        ret call findJ$$long$go rest  ; Δ{} · makes Maybe$String
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
      drop _t9 : String
      drop m
      drop m
      drop ys
      drop ys
      else
      let $aliascopy2000 = rtcall axion_strcat acc ""  ; Δ{} · makes String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$tuple2$String$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
      let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = call axion_drop_tuple2$String$String _dd2  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = call long y  ; Δ{}
      let _t0 = con Cons y acc  ; Δ{rest y} · moves{y} · makes List$Int
      let _t0 = con Cons y acc  ; Δ{} · makes List$Int
      let _t10 = putStrLn _t9  ; Δ{_t9 ns ws}
      let _t8 = call findJ$$long ws  ; Δ{ns ws} · makes Maybe$String
      let _t9 = call fromMaybe$String "none" _t8  ; Δ{_t8 ns ws} · moves{_t8} · makes String
      ret $aliascopy2000  ; Δ{$aliascopy2000} · moves{$aliascopy2000}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret call lastOr$String$go y rest  ; Δ{} · makes String
      ret call lastOr$go y rest  ; Δ{}
      ret call rev$String$go _t0 rest  ; Δ{_t0 rest} · moves{_t0 rest} · makes List$String
      ret call rev$go _t0 rest  ; Δ{_t0} · moves{_t0}
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t10 of
      ret case bs of
      ret case bs of
      ret case p of
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$Int$Int
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$Int$Int
      ret d  ; Δ{}
      ret if _t0 then
    Cons a _ ->
    Cons a _ ->
    Cons p rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Just x ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    _ ->
    else
    else
    else
    else
    else
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{$nf1 ns ws}
  ; Δ{$nf2 ws}
  ; Δ{_t11 ns ws}
  ; Δ{_t15 ws}
  ; Δ{env ws}
  ; Δ{ns ws}
  ; Δ{ns ws}
  ; Δ{ns ws}
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{ws}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = call maybe$String d _t0 m  ; Δ{_t0}
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = if _dd0 then
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{}
  let _t0 = con Nil  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = con Cons "def" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t2 = con Cons "bc" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = con Nil  ; Δ{ws} · makes List$Int
  let _t4 = con Cons 2 _t3  ; Δ{_t3 ws} · moves{_t3} · makes List$Int
  let _t5 = call findJ$$long ws  ; Δ{ns ws} · makes Maybe$String
  let _t6 = call fromMaybe$String "none" _t5  ; Δ{_t5 ns ws} · moves{_t5} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6 ns ws}
  let ns = con Cons 1 _t4  ; Δ{_t4 ws} · moves{_t4} · makes List$Int
  let ws = con Cons "a" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret > _t0 1  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call findJ$$long$go xs  ; Δ{} · makes Maybe$String
  ret call findKey$go k env  ; Δ{} · makes Maybe$String
  ret call heads$String$Int$go xs ys  ; Δ{} · makes Maybe$tuple2$String$Int
  ret call heads$go xs ys  ; Δ{}
  ret call lastOr$String$go d xs  ; Δ{} · makes String
  ret call lastOr$go d xs  ; Δ{}
  ret call rev$String$go _t0 xs  ; Δ{} · makes List$String
  ret call rev$go _t0 xs  ; Δ{}
  ret case _t7 of
  ret case m of
  ret case us of
  ret case us of
  ret case xs of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret x  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$String$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_Maybe$tuple2$Int$Int _p  =
axion_drop_Maybe$tuple2$String$Int _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$String$String _p  =
findJ$$long xs  =
findJ$$long$go ys  =
findKey k env  =
findKey$go k xs  =
fromMaybe$String d m  =
heads xs ys  =
heads$String$Int xs ys  =
heads$String$Int$go us bs  =
heads$go us bs  =
lam$0 [env ]x  =
lastOr d xs  =
lastOr$String d xs  =
lastOr$String$go acc ys  =
lastOr$go acc ys  =
long s  =
main  =
maybe$String d f m  =
rev xs  =
rev$String xs  =
rev$String$go acc ys  =
rev$go acc ys  =
strConcat xs  =

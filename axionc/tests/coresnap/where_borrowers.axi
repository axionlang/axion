



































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
            drop b : String
            drop b : String
            drop rest : List$tuple2$String$String
            let $borrowcopy0 = rtcall axion_strcat b ""  ; Δ{p rest} · makes String
            let $borrowcopy0 = rtcall axion_strcat b ""  ; Δ{} · makes String
            ret call findKey$go k rest  ; Δ{} · makes Maybe$String
            ret call findKey$go$own1 k rest  ; Δ{p rest} · moves{rest} · makes Maybe$String
            ret con Just $borrowcopy0  ; Δ{$borrowcopy0 p} · moves{$borrowcopy0} · makes Maybe$String
            ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
          drop _d1000000 : List$Int
          drop a : String
          drop bs
          drop bs
          drop p : tuple2$String$String skip{0 1}
          else
          else
          let $borrowcopy0 = rtcall axion_strcat a ""  ; Δ{b} · makes String
          let $borrowcopy0 = rtcall axion_strcat a ""  ; Δ{} · makes String
          let _d1000000 = loadraw bs+8  ; Δ{b bs}
          let _t0 = rtcall axion_str_cmp a k  ; Δ{p rest}
          let _t0 = rtcall axion_str_cmp a k  ; Δ{}
          let _t0 = tuple $borrowcopy0 b  ; Δ{$borrowcopy0 b} · moves{$borrowcopy0 b} · makes heap
          let _t0 = tuple $borrowcopy0 b  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
          let _t0 = tuple a b  ; Δ{} · makes heap
          let _t1 = == _t0 0  ; Δ{p rest}
          let _t1 = == _t0 0  ; Δ{}
          let _t11 = call heads$String$Int ws ns  ; Δ{ns ws} · makes Maybe$tuple2$String$Int
          let _t13 = case _t11 of
          let _t14 = putStrLn _t13  ; Δ{ns ws}
          ret case _t14 of
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$String$Int
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$String$Int
          ret con Nothing  ; Δ{}
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$String$Int
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$String$Int
          ret if _t1 then
          ret if _t1 then
        (a, b) ->
        (a, b) ->
        Cons b _ ->
        Cons b _ ->
        Cons b _ ->
        Nil ->
        Nil ->
        Nil ->
        _ ->
        let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
        ret call findJ$$long$go rest  ; Δ{} · makes Maybe$String
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
      drop _t9 : String
      drop bs : List$Int
      drop m
      drop m
      drop xs
      drop xs
      drop ys
      drop ys
      else
      let $aliascopy2000 = rtcall axion_strcat acc ""  ; Δ{} · makes String
      let _t0 = call long y  ; Δ{}
      let _t0 = con Cons y acc  ; Δ{rest y} · moves{y} · makes List$String
      let _t0 = con Cons y acc  ; Δ{}
      let _t10 = putStrLn _t9  ; Δ{_t9 ns ws}
      let _t8 = call findJ$$long ws  ; Δ{ns ws} · makes Maybe$String
      let _t9 = call fromMaybe$String "none" _t8  ; Δ{_t8 ns ws} · moves{_t8} · makes String
      ret $aliascopy2000  ; Δ{$aliascopy2000} · moves{$aliascopy2000}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret call lastOr$String$go y rest  ; Δ{} · makes String
      ret call lastOr$go y rest  ; Δ{}
      ret call rev$String$go _t0 rest  ; Δ{_t0 rest} · moves{_t0 rest} · makes List$String
      ret call rev$go _t0 rest  ; Δ{}
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t10 of
      ret case bs of
      ret case bs of
      ret case bs of
      ret case p of
      ret case p of
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$String$Int
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$String$Int
      ret d  ; Δ{}
      ret if _t0 then
    Cons a _ ->
    Cons a _ ->
    Cons a _ ->
    Cons p rest ->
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
    Nil ->
    Nil ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$String _dd1  ; Δ{}
    ret call axion_drop_tuple2$String$Int _dd0  ; Δ{}
   --> axionc/tests/fixtures/where_borrowers.axi:35:21
   |
   |                     ^ this is `foldl` with a function of the accumulator and the element
  --> axionc/tests/fixtures/where_borrowers.axi:8:17
  ; Δ{$nf1 ns ws}
  ; Δ{$nf2 ws}
  ; Δ{_t11 ns ws}
  ; Δ{_t15 ws}
  ; Δ{env ws}
  ; Δ{ns ws}
  ; Δ{ns ws}
  ; Δ{ns ws}
  ; Δ{p rest}
  ; Δ{p rest}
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
  = help: `find (\y -> …) ys` reads (or consumes) the list the same way, natively too
  = help: `foldl (\acc y -> …) … ys` reads (or consumes) the list the same way, natively too
  drop _t0
  drop _t6 : String
  drop xs : List$String
  else
  else
  else
  else
  else
  else
  let _d1000000 = call maybe$String d _t0 m  ; Δ{_t0}
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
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
  ret > _t0 1  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret call findJ$$long$go xs  ; Δ{} · makes Maybe$String
  ret call findKey$go k env  ; Δ{} · makes Maybe$String
  ret call findKey$go$own1 k env  ; Δ{} · makes Maybe$String
  ret call heads$String$Int$go xs ys  ; Δ{} · makes Maybe$tuple2$String$Int
  ret call heads$String$Int$go$own1 xs ys  ; Δ{} · makes Maybe$tuple2$String$Int
  ret call heads$go xs ys  ; Δ{}
  ret call lastOr$String$go d xs  ; Δ{} · makes String
  ret call lastOr$go d xs  ; Δ{}
  ret call rev$String$go _t0 xs  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call rev$go _t0 xs  ; Δ{}
  ret case _t7 of
  ret case m of
  ret case us of
  ret case us of
  ret case us of
  ret case xs of
  ret case xs of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret x  ; Δ{}
  |
  |                 ^ this is `find` with a function of the element
35 |   where go acc ys = case ys of
8 |   where go ys = case ys of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$String$String _p  =
axion_drop_Maybe$String _p  =
axion_drop_Maybe$tuple2$String$Int _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$String$String _p  =
findJ$$long xs  =
findJ$$long$go ys  =
findKey k env  =
findKey$go k xs  =
findKey$go$own1 k xs  =
findKey$own1 k env  =
fromMaybe$String d m  =
heads xs ys  =
heads$String$Int xs ys  =
heads$String$Int$go us bs  =
heads$String$Int$go$own1 us bs  =
heads$String$Int$own1 xs ys  =
heads$go us bs  =
hint[AX0927]: `go` walks its list as the prelude's `find` does
hint[AX0927]: `go` walks its list as the prelude's `foldl` does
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
strConcat$own0 xs  =

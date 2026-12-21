




























































                                                  drop _t49 : String
                                                  let _d1000000 = putStrLn _t49  ; Δ{_t49}
                                                  let _t48 = call sharerFreed 2  ; Δ{}
                                                  let _t49 = showInt _t48  ; Δ{} · makes String
                                                  ret _d1000000  ; Δ{}
                                                _ ->
                                              drop _t46 : String
                                              let _t43 = call earlyHeir 2  ; Δ{}
                                              let _t44 = call earlyHeir 0  ; Δ{}
                                              let _t45 = + _t43 _t44  ; Δ{}
                                              let _t46 = showInt _t45  ; Δ{} · makes String
                                              let _t47 = putStrLn _t46  ; Δ{_t46}
                                              ret case _t47 of
                                            _ ->
                                          drop _t41 : String
                                          let _t40 = call baseRead 2  ; Δ{}
                                          let _t41 = showInt _t40  ; Δ{} · makes String
                                          let _t42 = putStrLn _t41  ; Δ{_t41}
                                          ret case _t42 of
                                        _ ->
                                      drop _t38 : String
                                      let _t37 = call sharerPiece 2  ; Δ{}
                                      let _t38 = showInt _t37  ; Δ{} · makes String
                                      let _t39 = putStrLn _t38  ; Δ{_t38}
                                      ret case _t39 of
                                    _ ->
                                  drop _t35 : String
                                  let _t32 = call movedShared 2  ; Δ{}
                                  let _t33 = call movedShared 5  ; Δ{}
                                  let _t34 = + _t32 _t33  ; Δ{}
                                  let _t35 = showInt _t34  ; Δ{} · makes String
                                  let _t36 = putStrLn _t35  ; Δ{_t35}
                                  ret case _t36 of
                                _ ->
                              drop _t30 : String
                              let _t27 = call armsHanded 2  ; Δ{}
                              let _t28 = call armsHanded 5  ; Δ{}
                              let _t29 = + _t27 _t28  ; Δ{}
                              let _t30 = showInt _t29  ; Δ{} · makes String
                              let _t31 = putStrLn _t30  ; Δ{_t30}
                              ret case _t31 of
                            _ ->
                          drop _t25 : String
                          let _t22 = call shareDesc 8  ; Δ{}
                          let _t23 = call shareDesc 1  ; Δ{}
                          let _t24 = + _t22 _t23  ; Δ{}
                          let _t25 = showInt _t24  ; Δ{} · makes String
                          let _t26 = putStrLn _t25  ; Δ{_t25}
                          ret case _t26 of
                        _ ->
                      drop _t20 : String
                      let _t19 = call skipPieces 2  ; Δ{}
                      let _t20 = showInt _t19  ; Δ{} · makes String
                      let _t21 = putStrLn _t20  ; Δ{_t20}
                      ret case _t21 of
                    _ ->
                  drop _t17 : String
                  let _t14 = call joinRoot 3  ; Δ{}
                  let _t15 = call joinRoot 0  ; Δ{}
                  let _t16 = + _t14 _t15  ; Δ{}
                  let _t17 = showInt _t16  ; Δ{} · makes String
                  let _t18 = putStrLn _t17  ; Δ{_t17}
                  ret case _t18 of
                _ ->
              drop _t12 : String
              let _t11 = call aliasSharer 2  ; Δ{}
              let _t12 = showInt _t11  ; Δ{} · makes String
              let _t13 = putStrLn _t12  ; Δ{_t12}
              ret case _t13 of
            _ ->
          drop _t9 : String
          let _t10 = putStrLn _t9  ; Δ{_t9}
          let _t6 = call armReads 8  ; Δ{}
          let _t7 = call armReads 0  ; Δ{}
          let _t8 = + _t6 _t7  ; Δ{}
          let _t9 = showInt _t8  ; Δ{} · makes String
          ret case _t10 of
        _ ->
        let $borrowcopy0 = call axion_copy_P y  ; Δ{} · makes P
        ret call find$$hoflamcap0 _cap0 ys  ; Δ{} · makes Maybe$P
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$P
      drop _t10
      drop _t10
      drop _t10 : Maybe$P
      drop _t10 : Maybe$P
      drop _t14 : M skip{2}
      drop _t4 : String
      drop m
      drop m : Maybe$P
      drop p : P skip{2}
      drop p : P skip{2}
      drop r : O skip{0 1 2}
      drop r : O skip{1 2}
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      else
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call eatL rest  ; Δ{rest x} · moves{rest}
      let _t0 = call hoflam11 z y  ; Δ{y ys}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call wP y  ; Δ{}
      let _t1 = * 2 _t0  ; Δ{x}
      let _t1 = call map$$wP ys  ; Δ{} · makes List$Int
      let _t11 = call wP p  ; Δ{p r u1}
      let _t11 = call wP p  ; Δ{p r u3}
      let _t12 = field pl p  ; Δ{p r u1}
      let _t12 = field pl p  ; Δ{p r u3}
      let _t13 = call sumL$own0 _t12  ; Δ{p r u1}
      let _t13 = call sumL$own0 _t12  ; Δ{p r u3}
      let _t14 = field od r  ; Δ{_t10 r u1}
      let _t14 = field om r  ; Δ{_t10 r u3}
      let _t15 = field ml _t14  ; Δ{_t10 r u3}
      let _t3 = call selfPiece 8  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + 1 _t0  ; Δ{}
      ret + _t11 _t13  ; Δ{p r u1}
      ret + _t11 _t13  ; Δ{p r u3}
      ret + x _t1  ; Δ{x}
      ret - 0 1  ; Δ{}
      ret - 0 1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret call sumL _t14  ; Δ{r u1}
      ret call sumL$own0 _t15  ; Δ{r u3}
      ret call wP p  ; Δ{}
      ret call wP$own0 p  ; Δ{p} · moves{p}
      ret case _t5 of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nothing  ; Δ{} · makes Maybe$P
      ret if _t0 then
      ret ys  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Just p ->
    Just p ->
    Just p ->
    Just p ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    let $embedfield0 = field ml _t4  ; Δ{_t3 r}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t17 = field od u1  ; Δ{p r u1}
    let _t18 = field om u1  ; Δ{p r u1}
    let _t19 = field ps _t18  ; Δ{p r u1}
    let _t2 = con Nil  ; Δ{r} · makes List$Int
    let _t20 = call map$$wP _t19  ; Δ{p r u1} · makes List$Int
    let _t3 = con Cons x _t2  ; Δ{_t2 r} · moves{_t2} · makes List$Int
    let _t3 = field om r  ; Δ{r}
    let _t3 = field om u1  ; Δ{r u1 u4}
    let _t4 = field ml _t3  ; Δ{r}
    let _t4 = field ms _t3  ; Δ{r u1 u4}
    let _t4 = field om r  ; Δ{_t3 r}
    let _t5 = call axion_copy_List$Int $embedfield0  ; Δ{_t3 r} · makes List$Int
    let _t5 = field om u1  ; Δ{r u1 u4}
    let _t6 = call keepL _t3 _t5  ; Δ{_t3 _t5 r} · moves{_t3 _t5} · makes List$Int
    let _t6 = field ps _t5  ; Δ{r u1 u4}
    let _t7 = call findP x _t6  ; Δ{r u1 u4} · makes Maybe$P
    let _t7 = field om r  ; Δ{r}
    let _t8 = field ps _t7  ; Δ{r}
    ret 0  ; Δ{r}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_P _dd0  ; Δ{}
    ret call eatL _t6  ; Δ{_t6 r} · moves{_t6}
    ret call length _t17  ; Δ{p r u1}
    ret call length _t4  ; Δ{r}
    ret call length _t8  ; Δ{r}
    ret call mP$own0 _t7  ; Δ{_t7 r u1 u4} · moves{_t7}
    ret call sumL$own0 _t20  ; Δ{_t20 p r u1} · moves{_t20}
    ret rtcall axion_str_len _t4  ; Δ{r u1 u4}
   --> axionc/tests/fixtures/nested_field_gaps.axi:53:14
   |
   |              ^^^^^ write `-1` (`(-1)` as an argument)
  ; Δ{_t10 r u1}
  ; Δ{_t10 r u3}
  ; Δ{p r u1}
  ; Δ{r u1 u4}
  ; Δ{r}
  ; Δ{r}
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
  drop _t0 : String
  drop _t1 : M skip{2}
  drop _t1 : String
  drop _t10 : M skip{3}
  drop _t10 : String
  drop _t15 : M skip{3}
  drop _t18 : M skip{2}
  drop _t3 : List$Int
  drop _t3 : M skip{0}
  drop _t6 : M skip{3}
  drop _t6 : String
  drop _t6 : String
  drop a3 : List$Int
  drop a3 : String
  drop a5 : List$P
  drop o : O
  drop p : P
  drop r : O
  drop r : O
  drop r : O skip{0 1 2}
  drop r : O skip{0 1 2}
  drop r : O skip{0 1}
  drop r : O skip{0 2}
  drop r : O skip{0}
  drop r : O skip{0}
  drop r : O skip{0}
  drop r : O skip{0}
  drop r : O skip{1 2}
  drop r : O skip{1 2}
  drop s : String
  drop u1 : O
  drop u1 : O skip{0 1}
  drop u1 : O skip{1 2}
  drop u1 : O skip{1}
  drop u2 : O skip{0 2}
  drop u3 : O skip{0}
  drop u4 : O
  drop u4 : O skip{1 2}
  else
  else
  else
  else
  else
  else
  else
  else
  let $embedfield0 = field ml _t4  ; Δ{_t3 r}
  let $embedfield0 = field ml _t5  ; Δ{r u1}
  let $embedfield0 = field od r  ; Δ{_t2 r}
  let $embedfield0 = field od u4  ; Δ{r u4}
  let $updfield1 = field ps _t1  ; Δ{_t4 r}
  let $updfield1 = field ps _t1  ; Δ{_t5 r}
  let $updfield1 = field ps _t1  ; Δ{_t5 r}
  let $updfield1 = field ps _t5  ; Δ{_t8 r}
  let $updfield1c0 = call axion_copy_List$P $updfield1  ; Δ{_t4 r} · makes List$P
  let $updfield1c0 = call axion_copy_List$P $updfield1  ; Δ{_t5 r} · makes List$P
  let $updfield1c0 = call axion_copy_List$P $updfield1  ; Δ{_t5 r} · makes List$P
  let $updfield1c0 = call axion_copy_List$P $updfield1  ; Δ{_t8 r} · makes List$P
  let $updfield2 = field ms _t1  ; Δ{$updfield1c0 _t4 r}
  let $updfield2 = field ms _t1  ; Δ{$updfield1c0 _t5 r}
  let $updfield2 = field ms _t1  ; Δ{$updfield1c0 _t5 r}
  let $updfield2 = field ms _t5  ; Δ{$updfield1c0 _t8 r}
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t4 r} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t5 r} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t5 r} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t8 r} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$P _dd0  ; Δ{}
  let _dd2 = call axion_drop_M _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_List$P _dd0  ; Δ{}
  let _dd4 = call axion_drop_M _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + x 0  ; Δ{}
  let _t0 = + x 3  ; Δ{}
  let _t0 = + x 3  ; Δ{}
  let _t0 = + x 4  ; Δ{}
  let _t0 = + x 5  ; Δ{}
  let _t0 = + x 5  ; Δ{}
  let _t0 = + x 7  ; Δ{}
  let _t0 = + x 8  ; Δ{}
  let _t0 = + x 8  ; Δ{}
  let _t0 = + x 9  ; Δ{}
  let _t0 = + x 9  ; Δ{}
  let _t0 = + x 9  ; Δ{}
  let _t0 = + x 9  ; Δ{}
  let _t0 = call earlierPiece 8  ; Δ{}
  let _t0 = call mkM k  ; Δ{} · makes M
  let _t0 = call mkP k  ; Δ{} · makes P
  let _t0 = call sumL xs  ; Δ{}
  let _t0 = call sumL xs  ; Δ{}
  let _t0 = field om o  ; Δ{}
  let _t0 = field om o  ; Δ{}
  let _t0 = field pid p  ; Δ{}
  let _t0 = field pid p  ; Δ{}
  let _t0 = field pid p  ; Δ{}
  let _t0 = field ps m  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = showInt k  ; Δ{} · makes String
  let _t1 = * 2 k  ; Δ{_t0}
  let _t1 = + k 1  ; Δ{_t0}
  let _t1 = > x 0  ; Δ{r}
  let _t1 = call eatL ins  ; Δ{}
  let _t1 = call length _t0  ; Δ{}
  let _t1 = call length ins  ; Δ{}
  let _t1 = call wM _t0  ; Δ{}
  let _t1 = call wM _t0  ; Δ{}
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = field od r  ; Δ{r}
  let _t1 = field om r  ; Δ{r u1}
  let _t1 = field om r  ; Δ{r}
  let _t1 = field om r  ; Δ{r}
  let _t1 = field om r  ; Δ{r}
  let _t1 = field om r  ; Δ{r}
  let _t1 = field om r  ; Δ{r}
  let _t1 = field om r  ; Δ{r}
  let _t1 = field om u1  ; Δ{r u1}
  let _t1 = field pw p  ; Δ{}
  let _t1 = field pw p  ; Δ{}
  let _t1 = rtcall axion_strcat "p" _t0  ; Δ{_t0} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t10 = + _t9 n5  ; Δ{r u4}
  let _t10 = call findP _t7 _t9  ; Δ{r u1} · makes Maybe$P
  let _t10 = call findP _t7 _t9  ; Δ{r u3} · makes Maybe$P
  let _t10 = call mP$own0 _t9  ; Δ{_t9 r u1 u4} · moves{_t9}
  let _t10 = field om r  ; Δ{r u4}
  let _t10 = showInt k  ; Δ{_t5 _t9} · makes String
  let _t11 = + _t8 _t10  ; Δ{r u1 u4}
  let _t11 = call axion_copy_List$Int $embedfield0  ; Δ{r u4} · makes List$Int
  let _t11 = field ms _t10  ; Δ{r u4}
  let _t11 = rtcall axion_strcat "m" _t10  ; Δ{_t10 _t5 _t9} · makes String
  let _t12 = call go a3 _t11  ; Δ{_t11 r u4} · moves{_t11}
  let _t12 = call wO u4  ; Δ{r u4}
  let _t12 = call wO$own0 u4  ; Δ{r u1 u4} · moves{u4}
  let _t13 = + _t11 _t12  ; Δ{r u1}
  let _t13 = + _t12 n1  ; Δ{r u4}
  let _t14 = + _t13 n2  ; Δ{r u4}
  let _t15 = + _t14 n5  ; Δ{r u4}
  let _t15 = field om r  ; Δ{p r u1}
  let _t16 = > x 1  ; Δ{p r u1}
  let _t16 = call wO u3  ; Δ{p r u3}
  let _t16 = field od u4  ; Δ{r u4}
  let _t17 = + _t16 n5  ; Δ{p r u3}
  let _t17 = call lend a3 _t16  ; Δ{r u4}
  let _t18 = field om u3  ; Δ{p r u3}
  let _t19 = field ml _t18  ; Δ{p r u3}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * k 3  ; Δ{_t1}
  let _t2 = > x 1  ; Δ{r}
  let _t2 = > x 4  ; Δ{r u1 u4}
  let _t2 = call mkP _t1  ; Δ{_t0} · makes P
  let _t2 = call wM a2  ; Δ{r}
  let _t2 = call wO u1  ; Δ{r u1}
  let _t2 = con Cons 4 _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Cons 7 _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Cons x _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{_t0} · makes List$Int
  let _t2 = con Nil  ; Δ{r} · makes List$Int
  let _t2 = con Nil  ; Δ{r} · makes List$Int
  let _t2 = field mn m  ; Δ{}
  let _t2 = field od o  ; Δ{}
  let _t2 = field od o  ; Δ{}
  let _t2 = field ot r  ; Δ{r}
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t20 = call eatL _t19  ; Δ{p r u3}
  let _t21 = + n4 n2  ; Δ{p r u1}
  let _t22 = call wO u1  ; Δ{p r u1}
  let _t23 = + _t21 _t22  ; Δ{p r u1}
  let _t24 = rtcall axion_str_len a3  ; Δ{p r u1}
  let _t3 = + _t0 _t2  ; Δ{}
  let _t3 = + _t0 _t2  ; Δ{}
  let _t3 = + _t1 _t2  ; Δ{}
  let _t3 = call axion_copy_List$Int $embedfield0  ; Δ{_t2 r} · makes List$Int
  let _t3 = call length a3  ; Δ{r}
  let _t3 = call sumL _t2  ; Δ{}
  let _t3 = call sumL _t2  ; Δ{}
  let _t3 = con Cons 7 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons x _t2  ; Δ{_t2 r} · moves{_t2} · makes List$Int
  let _t3 = con Cons x _t2  ; Δ{_t2 r} · moves{_t2} · makes List$Int
  let _t3 = con Nil  ; Δ{_t0 _t2} · makes List$P
  let _t3 = con Nil  ; Δ{_t1} · makes List$Int
  let _t3 = con Nil  ; Δ{r} · makes List$Int
  let _t3 = con Nil  ; Δ{r} · makes List$Int
  let _t3 = field od r  ; Δ{r}
  let _t3 = field od u1  ; Δ{r u1}
  let _t3 = field om r  ; Δ{r u2}
  let _t3 = field om u1  ; Δ{r u1}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = call go a3 _t3  ; Δ{r u1}
  let _t4 = call keepL _t2 _t3  ; Δ{_t2 _t3 r} · moves{_t2 _t3} · makes List$Int
  let _t4 = call length _t3  ; Δ{r}
  let _t4 = call wM a3  ; Δ{r u2}
  let _t4 = call wO u1  ; Δ{r u1}
  let _t4 = con Cons 9 _t3  ; Δ{_t3 r} · moves{_t3} · makes List$Int
  let _t4 = con Cons _t1 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t2 _t3} · moves{_t2 _t3} · makes List$P
  let _t4 = con Cons _t2 _t3  ; Δ{_t1 _t3} · moves{_t3} · makes List$Int
  let _t4 = con Cons x _t3  ; Δ{_t3 r} · moves{_t3} · makes List$Int
  let _t4 = con Cons x _t3  ; Δ{_t3 r} · moves{_t3} · makes List$Int
  let _t4 = field ml m  ; Δ{}
  let _t4 = field om r  ; Δ{_t3 r}
  let _t4 = field pl p  ; Δ{}
  let _t4 = field pl p  ; Δ{}
  let _t5 = + n3 n1  ; Δ{r}
  let _t5 = + n5 _t4  ; Δ{r}
  let _t5 = call axion_copy_List$Int $embedfield0  ; Δ{_t3 r} · makes List$Int
  let _t5 = call sumL _t4  ; Δ{}
  let _t5 = call sumL _t4  ; Δ{}
  let _t5 = call sumL _t4  ; Δ{}
  let _t5 = call wO u2  ; Δ{r u2}
  let _t5 = con Cons 6 _t4  ; Δ{_t4 r} · moves{_t4} · makes List$Int
  let _t5 = con Cons 8 _t4  ; Δ{_t4 r} · moves{_t4} · makes List$Int
  let _t5 = con Cons _t0 _t4  ; Δ{_t0 _t4} · moves{_t0 _t4} · makes List$P
  let _t5 = con Cons k _t4  ; Δ{_t0 _t4} · moves{_t4} · makes List$Int
  let _t5 = con Cons k _t4  ; Δ{_t1 _t4} · moves{_t4} · makes List$Int
  let _t5 = field om r  ; Δ{r u1}
  let _t5 = field om r  ; Δ{r}
  let _t5 = field ot o  ; Δ{}
  let _t5 = field ot o  ; Δ{}
  let _t5 = update _t1 { ml = _t4 ms = $updfield2c1 ps = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t4 r} · moves{$updfield1c0 $updfield2c1 _t4} · makes heap
  let _t6 = + _t3 _t5  ; Δ{}
  let _t6 = + _t4 _t5  ; Δ{r u2}
  let _t6 = + k 2  ; Δ{_t5}
  let _t6 = call axion_copy_List$Int $embedfield0  ; Δ{r u1} · makes List$Int
  let _t6 = call keepL _t3 _t5  ; Δ{_t3 _t5 r} · moves{_t3 _t5} · makes List$Int
  let _t6 = call sumL a3  ; Δ{r}
  let _t6 = con Nil  ; Δ{r} · makes List$Int
  let _t6 = field om r  ; Δ{r u4}
  let _t6 = field ot r  ; Δ{r}
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = showInt k  ; Δ{_t0 _t5} · makes String
  let _t6 = update _t1 { ml = _t5 ms = $updfield2c1 ps = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t5 r} · moves{$updfield1c0 $updfield2c1 _t5} · makes heap
  let _t6 = update _t1 { ml = _t5 ms = $updfield2c1 ps = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t5 r} · moves{$updfield1c0 $updfield2c1 _t5} · makes heap
  let _t7 = + _t4 _t6  ; Δ{}
  let _t7 = + _t4 _t6  ; Δ{}
  let _t7 = + x 1  ; Δ{r u1}
  let _t7 = + x 3  ; Δ{r u3}
  let _t7 = call go a2 _t6  ; Δ{_t6 r u1} · moves{_t6}
  let _t7 = call map$$wP a5  ; Δ{r u2} · makes List$Int
  let _t7 = con Cons x _t6  ; Δ{_t6 r} · moves{_t6} · makes List$Int
  let _t7 = con Nil  ; Δ{_t5} · makes List$Int
  let _t7 = field ms _t6  ; Δ{r u4}
  let _t7 = field ms m  ; Δ{}
  let _t7 = rtcall axion_str_len _t6  ; Δ{r}
  let _t7 = rtcall axion_str_len a2  ; Δ{r}
  let _t7 = rtcall axion_strcat "o" _t6  ; Δ{_t0 _t5 _t6} · makes String
  let _t8 = call sumL$own0 _t7  ; Δ{_t7 r u2} · moves{_t7}
  let _t8 = call wO u1  ; Δ{r u1 u4}
  let _t8 = call wO u4  ; Δ{r u4}
  let _t8 = con Cons 9 _t7  ; Δ{_t7 r} · moves{_t7} · makes List$Int
  let _t8 = con Cons k _t7  ; Δ{_t5 _t7} · moves{_t7} · makes List$Int
  let _t8 = field oc o  ; Δ{}
  let _t8 = field oc o  ; Δ{}
  let _t8 = field om r  ; Δ{r u1}
  let _t8 = field om r  ; Δ{r u3}
  let _t8 = rtcall axion_str_len _t7  ; Δ{}
  let _t9 = + _t8 n1  ; Δ{r u4}
  let _t9 = call findP x a3  ; Δ{r u1 u4} · makes Maybe$P
  let _t9 = call sumL a1  ; Δ{r}
  let _t9 = con Cons _t6 _t8  ; Δ{_t5 _t8} · moves{_t8} · makes List$Int
  let _t9 = field ps _t8  ; Δ{r u1}
  let _t9 = field ps _t8  ; Δ{r u3}
  let _t9 = update _t5 { ml = _t8 ms = $updfield2c1 ps = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t8 r} · moves{$updfield1c0 $updfield2c1 _t8} · makes heap
  let a1 = field od r  ; Δ{r}
  let a2 = field ml _t3  ; Δ{r u1}
  let a2 = field ms _t1  ; Δ{r}
  let a2 = field om r  ; Δ{r}
  let a3 = field ml _t1  ; Δ{r u1}
  let a3 = field ml _t1  ; Δ{r}
  let a3 = field ml _t1  ; Δ{r}
  let a3 = field ms _t15  ; Δ{p r u1}
  let a3 = field od r  ; Δ{r}
  let a3 = field od r  ; Δ{r}
  let a3 = field om r  ; Δ{r u2}
  let a3 = field ps _t1  ; Δ{r u1}
  let a5 = field ps _t3  ; Δ{r u2}
  let n1 = call eatL _t1  ; Δ{r}
  let n1 = call wO r  ; Δ{r}
  let n1 = call wO r  ; Δ{r}
  let n2 = call eatL _t4  ; Δ{_t4 r} · moves{_t4}
  let n2 = case _t10 of
  let n3 = call sumL$own0 _t6  ; Δ{_t6 r} · moves{_t6}
  let n3 = if _t1 then
  let n3 = if _t2 then
  let n4 = if _t16 then
  let n5 = call eatS _t11  ; Δ{r u4}
  let n5 = call eatS _t2  ; Δ{r}
  let n5 = call eatS _t7  ; Δ{r u4}
  let n5 = case _t10 of
  let n5 = if _t2 then
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let u1 = update r { oc = 3}  ; Δ{r} · makes heap
  let u1 = update r { od = _t2}  ; Δ{_t2 r} · moves{_t2} · makes heap
  let u1 = update r { om = _t6}  ; Δ{_t6 r} · moves{_t6} · makes heap
  let u1 = update r { ot = "u8"}  ; Δ{r} · makes heap
  let u2 = update r { od = _t2}  ; Δ{_t2 r} · moves{_t2} · makes heap
  let u3 = update r { om = _t6}  ; Δ{_t6 r} · moves{_t6} · makes heap
  let u4 = update r { om = _t5}  ; Δ{_t5 r} · moves{_t5} · makes heap
  let u4 = update r { om = _t9}  ; Δ{_t9 r} · moves{_t9} · makes heap
  let u4 = update u1 { ot = "u1"}  ; Δ{r u1} · makes heap
  ret * 11 _t0  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t10 _t12  ; Δ{r u4}
  ret + _t13 n5  ; Δ{r u1}
  ret + _t15 _t17  ; Δ{r}
  ret + _t17 _t20  ; Δ{p r u3}
  ret + _t2 _t3  ; Δ{r}
  ret + _t2 _t4  ; Δ{r u1}
  ret + _t23 _t24  ; Δ{p r u1}
  ret + _t3 _t5  ; Δ{}
  ret + _t3 _t5  ; Δ{}
  ret + _t4 _t7  ; Δ{r}
  ret + _t5 _t6  ; Δ{r}
  ret + _t5 _t7  ; Δ{r}
  ret + _t6 _t8  ; Δ{r u2}
  ret + _t6 _t8  ; Δ{}
  ret + _t7 _t8  ; Δ{}
  ret + _t7 _t8  ; Δ{}
  ret + a x  ; Δ{}
  ret + n3 _t7  ; Δ{}
  ret + n3 _t9  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == _t0 i  ; Δ{}
  ret call append a b  ; Δ{} · makes List$Int
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$P _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call find$$hoflamcap0 i xs  ; Δ{} · makes Maybe$P
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret call foldl$$hoflam11$own1 0 xs  ; Δ{}
  ret case _t2 of
  ret case m of
  ret case m of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con M _t5 k _t9 _t11  ; Δ{_t11 _t5 _t9} · moves{_t11 _t5 _t9} · makes M
  ret con O _t0 _t5 _t7 k  ; Δ{_t0 _t5 _t7} · moves{_t0 _t5 _t7} · makes O
  ret con P k _t1 _t5  ; Δ{_t1 _t5} · moves{_t1 _t5} · makes P
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
53 |   Nothing -> 0 - 1
aliasSharer x  =
append xs ys  =
armReads x  =
armsHanded x  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_M _p  =
axion_drop_M_skip_0 _p  =
axion_drop_M_skip_2 _p  =
axion_drop_M_skip_3 _p  =
axion_drop_Maybe$P _p  =
axion_drop_O _p  =
axion_drop_O_skip_0 _p  =
axion_drop_O_skip_0_1 _p  =
axion_drop_O_skip_0_1_3 _p  =
axion_drop_O_skip_0_2 _p  =
axion_drop_O_skip_0_2_3 _p  =
axion_drop_O_skip_1 _p  =
axion_drop_O_skip_1_2 _p  =
axion_drop_O_skip_1_2_3 _p  =
axion_drop_O_skip_2 _p  =
axion_drop_P _p  =
axion_drop_P_skip_2 _p  =
baseRead x  =
earlierPiece x  =
earlyHeir x  =
eatL xs  =
eatS s  =
find$$hoflamcap0 _cap0 xs  =
findP i xs  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
go xs ins  =
hint[AX0925]: `0 - 1` is the literal `-1`
hoflam11 a x  =
hoflamcap0 i p  =
joinRoot x  =
keepL a b  =
lend xs ins  =
length xs  =
mP m  =
mP$own0 m  =
main  =
map$$wP xs  =
mkM k  =
mkO k  =
mkP k  =
movedShared x  =
selfPiece x  =
shareDesc x  =
sharerFreed x  =
sharerPiece x  =
skipPieces x  =
sumL xs  =
sumL$own0 xs  =
wM m  =
wO o  =
wO$own0 o  =
wP p  =
wP$own0 p  =

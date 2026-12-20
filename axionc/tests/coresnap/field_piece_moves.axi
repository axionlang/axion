










































                                  drop _t41 : String
                                  drop _t43 : String
                                  drop _t44 : String
                                  drop _t45 : String
                                  let _d1000000 = putStrLn _t45  ; Δ{_t45}
                                  let _t40 = call armPiece 8  ; Δ{}
                                  let _t41 = showInt _t40  ; Δ{} · makes String
                                  let _t42 = call armPiece 1  ; Δ{_t41}
                                  let _t43 = showInt _t42  ; Δ{_t41} · makes String
                                  let _t44 = rtcall axion_strcat " " _t43  ; Δ{_t41 _t43} · makes String
                                  let _t45 = rtcall axion_strcat _t41 _t44  ; Δ{_t41 _t44} · makes String
                                  ret _d1000000  ; Δ{}
                                _ ->
                              drop _t34 : String
                              drop _t36 : String
                              drop _t37 : String
                              drop _t38 : String
                              let _t33 = call sharedPart 3  ; Δ{}
                              let _t34 = showInt _t33  ; Δ{} · makes String
                              let _t35 = call sharedField 3  ; Δ{_t34}
                              let _t36 = showInt _t35  ; Δ{_t34} · makes String
                              let _t37 = rtcall axion_strcat " " _t36  ; Δ{_t34 _t36} · makes String
                              let _t38 = rtcall axion_strcat _t34 _t37  ; Δ{_t34 _t37} · makes String
                              let _t39 = putStrLn _t38  ; Δ{_t38}
                              ret case _t39 of
                            _ ->
                          drop _t27 : String
                          drop _t29 : String
                          drop _t30 : String
                          drop _t31 : String
                          let _t26 = call liveRoot 9  ; Δ{}
                          let _t27 = showInt _t26  ; Δ{} · makes String
                          let _t28 = call liveRoot 2  ; Δ{_t27}
                          let _t29 = showInt _t28  ; Δ{_t27} · makes String
                          let _t30 = rtcall axion_strcat " " _t29  ; Δ{_t27 _t29} · makes String
                          let _t31 = rtcall axion_strcat _t27 _t30  ; Δ{_t27 _t30} · makes String
                          let _t32 = putStrLn _t31  ; Δ{_t31}
                          ret case _t32 of
                        _ ->
                      drop _t20 : String
                      drop _t22 : String
                      drop _t23 : String
                      drop _t24 : String
                      let _t19 = call inArm 8  ; Δ{}
                      let _t20 = showInt _t19  ; Δ{} · makes String
                      let _t21 = call inArm 2  ; Δ{_t20}
                      let _t22 = showInt _t21  ; Δ{_t20} · makes String
                      let _t23 = rtcall axion_strcat " " _t22  ; Δ{_t20 _t22} · makes String
                      let _t24 = rtcall axion_strcat _t20 _t23  ; Δ{_t20 _t23} · makes String
                      let _t25 = putStrLn _t24  ; Δ{_t24}
                      ret case _t25 of
                    _ ->
                  drop _t17 : String
                  let _t16 = call shared 1  ; Δ{}
                  let _t17 = showInt _t16  ; Δ{} · makes String
                  let _t18 = putStrLn _t17  ; Δ{_t17}
                  ret case _t18 of
                _ ->
              drop _t14 : String
              let _t13 = call sibling 5  ; Δ{}
              let _t14 = showInt _t13  ; Δ{} · makes String
              let _t15 = putStrLn _t14  ; Δ{_t14}
              ret case _t15 of
            _ ->
          drop _t10 : String
          drop _t11 : String
          drop _t7 : String
          drop _t9 : String
          let _t10 = rtcall axion_strcat " " _t9  ; Δ{_t7 _t9} · makes String
          let _t11 = rtcall axion_strcat _t7 _t10  ; Δ{_t10 _t7} · makes String
          let _t12 = putStrLn _t11  ; Δ{_t11}
          let _t6 = call movedArms 8  ; Δ{}
          let _t7 = showInt _t6  ; Δ{} · makes String
          let _t8 = call movedArms 1  ; Δ{_t7}
          let _t9 = showInt _t8  ; Δ{_t7} · makes String
          ret case _t12 of
        _ ->
        ret call find$$hoflamcap0 _cap0 ys  ; Δ{} · makes Maybe$Int
        ret con Just y  ; Δ{} · makes Maybe$Int
      drop _t12
      drop _t12 : Maybe$Int
      drop _t4 : String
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
      let _t1 = * 2 _t0  ; Δ{x}
      let _t13 = field qm r  ; Δ{_t12 r}
      let _t14 = field ql _t13  ; Δ{_t12 r}
      let _t3 = call moved 8  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + 1 _t0  ; Δ{}
      ret + x _t1  ; Δ{x}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret call length _t14  ; Δ{r}
      ret case _t5 of
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret if _t0 then
      ret p  ; Δ{p r} · moves{p}
      ret ys  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Just p ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    _ ->
    drop _t4 : List$Int
    drop _t5 : M skip{0}
    drop _t6 : List$Int
    drop u2 : O skip{0}
    drop u2 : O skip{1}
    let $embedfield0 = field ms _t1  ; Δ{r}
    let $embedfield0 = field ps _t3  ; Δ{_t2 r}
    let _d1000000 = call length _t4  ; Δ{r u2}
    let _d1000001 = call length _t6  ; Δ{r u2}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nil  ; Δ{r} · makes List$Int
    let _t1 = field om r  ; Δ{r}
    let _t2 = con Cons x _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
    let _t2 = rtcall axion_strcat $embedfield0 ""  ; Δ{r} · makes String
    let _t3 = field om r  ; Δ{_t2 r}
    let _t3 = field om r  ; Δ{r}
    let _t4 = call axion_copy_List$Int $embedfield0  ; Δ{_t2 r} · makes List$Int
    let _t4 = field od u2  ; Δ{r u2}
    let _t4 = field ps _t3  ; Δ{r}
    let _t5 = call keepL _t2 _t4  ; Δ{_t2 _t4 r} · moves{_t2 _t4} · makes List$Int
    let _t5 = field om u2  ; Δ{r u2}
    let _t6 = field om r  ; Δ{r}
    let _t6 = field ps _t5  ; Δ{r u2}
    let _t7 = field ps _t6  ; Δ{r}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{r u2}
    ret _d1000001  ; Δ{r u2}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call eatS _t2  ; Δ{_t2 r} · moves{_t2}
    ret call length _t4  ; Δ{r}
    ret call length _t7  ; Δ{r}
    ret call sumL$own0 _t5  ; Δ{_t5 r} · moves{_t5}
  ; Δ{_t12 r}
  ; Δ{r u2}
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
  drop $embedfield0 : List$Int
  drop _t1 : String
  drop _t17 : List$Int
  drop _t3 : M skip{0}
  drop _t4 : M skip{0}
  drop _t6 : List$Int
  drop a5 : List$Int
  drop ins : List$Int
  drop ins : List$Int
  drop o : O
  drop r : O
  drop r : O skip{0 1 2}
  drop r : O skip{0 1 2}
  drop r : O skip{0 1}
  drop r : O skip{0 1}
  drop r : O skip{0}
  drop r : O skip{0}
  drop r : O skip{1}
  drop r : O skip{1}
  drop r : O2 skip{1}
  drop s : String
  drop u1 : O skip{1 2}
  drop u2 : O skip{1}
  else
  else
  else
  else
  else
  else
  let $embedfield0 = field od r  ; Δ{_t1 r u1}
  let $embedfield0 = field od r  ; Δ{_t1 r}
  let $embedfield0 = field ps _t2  ; Δ{_t1 r u1}
  let $embedfield0 = field ql _t15  ; Δ{r}
  let $updfield1 = field ms _t0  ; Δ{_t2 r}
  let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{_t2 r} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_M2 _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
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
  let _t0 = > x 5  ; Δ{r}
  let _t0 = > x 6  ; Δ{r}
  let _t0 = call earlier 4  ; Δ{}
  let _t0 = call sumL xs  ; Δ{}
  let _t0 = call sumL$own0 xs  ; Δ{}
  let _t0 = con Nil  ; Δ{r u1} · makes List$Int
  let _t0 = con Nil  ; Δ{r u1} · makes List$Int
  let _t0 = con Nil  ; Δ{r} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field od r  ; Δ{r}
  let _t0 = field od r  ; Δ{r}
  let _t0 = field od r  ; Δ{r}
  let _t0 = field om o  ; Δ{}
  let _t0 = field om o  ; Δ{}
  let _t0 = field om r  ; Δ{r}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = call length ins  ; Δ{}
  let _t1 = call length ins  ; Δ{}
  let _t1 = con Cons 1 _t0  ; Δ{_t0 r} · moves{_t0} · makes List$Int
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons x _t0  ; Δ{_t0 r u1} · moves{_t0} · makes List$Int
  let _t1 = con Cons x _t0  ; Δ{_t0 r u1} · moves{_t0} · makes List$Int
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = field ps _t0  ; Δ{}
  let _t1 = field ps _t0  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t10 = field ot o  ; Δ{}
  let _t10 = field ot o  ; Δ{}
  let _t10 = field qm r  ; Δ{r}
  let _t11 = field qs _t10  ; Δ{r}
  let _t11 = rtcall axion_str_len _t10  ; Δ{}
  let _t11 = rtcall axion_str_len _t10  ; Δ{}
  let _t12 = call find$$hoflamcap0 x _t11  ; Δ{r} · makes Maybe$Int
  let _t15 = field qm r  ; Δ{r}
  let _t16 = call axion_copy_List$Int $embedfield0  ; Δ{r} · makes List$Int
  let _t17 = field qd r  ; Δ{r}
  let _t18 = call length _t17  ; Δ{r}
  let _t19 = + _t18 n3  ; Δ{r}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = call axion_copy_List$Int $embedfield0  ; Δ{_t1 r u1} · makes List$Int
  let _t2 = call axion_copy_List$Int $embedfield0  ; Δ{_t1 r} · makes List$Int
  let _t2 = call sumL _t1  ; Δ{}
  let _t2 = call sumL _t1  ; Δ{}
  let _t2 = con Cons 0 _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Cons 0 _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons 6 _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Cons k _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = field om r  ; Δ{_t1 r u1}
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t3 = > x 3  ; Δ{r u2}
  let _t3 = call axion_copy_List$Int $embedfield0  ; Δ{_t1 r u1} · makes List$Int
  let _t3 = call keepL _t1 _t2  ; Δ{_t1 _t2 r} · moves{_t1 _t2} · makes List$Int
  let _t3 = call wO$own0 u1  ; Δ{r u1} · moves{u1}
  let _t3 = con M _t2 "m"  ; Δ{_t2} · moves{_t2} · makes M
  let _t3 = field om o  ; Δ{}
  let _t3 = field om o  ; Δ{}
  let _t3 = field om r  ; Δ{_t2 r}
  let _t3 = field om u2  ; Δ{r u2}
  let _t3 = update _t0 { ps = _t2 ms = $updfield1c0}  ; Δ{$updfield1c0 _t2 r} · moves{$updfield1c0 _t2} · makes heap
  let _t4 = call sumL a1  ; Δ{r}
  let _t4 = call wO$own0 u1  ; Δ{r u1} · moves{u1}
  let _t4 = con Nil  ; Δ{_t2} · makes List$Int
  let _t4 = con Nil  ; Δ{_t3} · makes List$Int
  let _t4 = field ms _t3  ; Δ{}
  let _t4 = field ms _t3  ; Δ{}
  let _t4 = field om r  ; Δ{r u1}
  let _t4 = field ps _t3  ; Δ{_t2 r}
  let _t4 = field ps _t3  ; Δ{r u2}
  let _t5 = call keepL _t2 _t4  ; Δ{_t2 r} · moves{_t2} · makes List$Int
  let _t5 = call length _t4  ; Δ{r u2}
  let _t5 = call wO u1  ; Δ{r u1}
  let _t5 = con Cons 3 _t4  ; Δ{_t3 _t4} · moves{_t4} · makes List$Int
  let _t5 = con Cons 4 _t4  ; Δ{_t2 _t4} · moves{_t4} · makes List$Int
  let _t5 = field od r  ; Δ{r}
  let _t5 = rtcall axion_str_len _t4  ; Δ{}
  let _t5 = rtcall axion_str_len _t4  ; Δ{}
  let _t6 = + _t2 _t5  ; Δ{}
  let _t6 = + _t2 _t5  ; Δ{}
  let _t6 = + n2 _t5  ; Δ{r u1}
  let _t6 = + n3 n2  ; Δ{r}
  let _t6 = call sumL$own0 _t5  ; Δ{r}
  let _t6 = con Cons k _t5  ; Δ{_t3 _t5} · moves{_t5} · makes List$Int
  let _t6 = con Cons x _t5  ; Δ{_t2 _t5} · moves{_t5} · makes List$Int
  let _t6 = field od u2  ; Δ{r u2}
  let _t7 = call length _t6  ; Δ{r u2}
  let _t7 = call length a5  ; Δ{r u1}
  let _t7 = call sumL a1  ; Δ{r}
  let _t7 = con M2 _t2 _t6  ; Δ{_t2 _t6} · moves{_t2 _t6} · makes M2
  let _t7 = field od o  ; Δ{}
  let _t7 = field od o  ; Δ{}
  let _t8 = + _t5 _t7  ; Δ{r u2}
  let _t8 = call sumL _t7  ; Δ{}
  let _t8 = call sumL _t7  ; Δ{}
  let _t8 = con Nil  ; Δ{_t7} · makes List$Int
  let _t8 = field ps a1  ; Δ{r}
  let _t9 = + _t6 _t8  ; Δ{}
  let _t9 = + _t6 _t8  ; Δ{}
  let _t9 = call sumL _t8  ; Δ{r}
  let _t9 = con Cons 5 _t8  ; Δ{_t7 _t8} · moves{_t8} · makes List$Int
  let a1 = field od r  ; Δ{r}
  let a1 = field od r  ; Δ{r}
  let a1 = field om r  ; Δ{r}
  let a5 = field ps _t4  ; Δ{r u1}
  let n1 = call eatL _t0  ; Δ{r}
  let n1 = call eatL _t0  ; Δ{r}
  let n2 = call length _t0  ; Δ{r}
  let n2 = call wO u1  ; Δ{r u1}
  let n2 = case _t12 of
  let n3 = call eatL _t16  ; Δ{_t16 r} · moves{_t16}
  let n3 = call sumL$own0 _t3  ; Δ{_t3 r} · moves{_t3}
  let n3 = call sumL$own0 _t5  ; Δ{_t5 r} · moves{_t5}
  let n4 = call goL$own0 _t1 _t2  ; Δ{_t1 _t2 r u1} · moves{_t1 _t2}
  let n4 = call goL$own0 _t1 _t3  ; Δ{_t1 _t3 r u1} · moves{_t1 _t3}
  let n4 = if _t3 then
  let n5 = if _t0 then
  let n5 = if _t0 then
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = call mk x  ; Δ{} · makes O
  let r = con O2 _t7 _t9  ; Δ{_t7 _t9} · moves{_t7 _t9} · makes O2
  let u1 = update r { om = _t3}  ; Δ{_t3 r} · moves{_t3} · makes heap
  let u1 = update r { ot = "u6"}  ; Δ{r} · makes heap
  let u1 = update r { ot = "u6"}  ; Δ{r} · makes heap
  let u2 = update r { od = _t2}  ; Δ{_t2 r} · moves{_t2} · makes heap
  let u2 = update r { od = _t2}  ; Δ{_t2 r} · moves{_t2} · makes heap
  ret * 11 _t0  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t19 n2  ; Δ{r}
  ret + _t4 n3  ; Δ{r}
  ret + _t6 _t7  ; Δ{r u1}
  ret + _t6 _t7  ; Δ{r}
  ret + _t8 n1  ; Δ{r u2}
  ret + _t9 _t11  ; Δ{}
  ret + _t9 _t11  ; Δ{}
  ret + a x  ; Δ{}
  ret + n4 _t3  ; Δ{r}
  ret + n4 _t4  ; Δ{r}
  ret + n4 n1  ; Δ{r u2}
  ret + n5 _t6  ; Δ{r}
  ret + n5 _t9  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == p x  ; Δ{}
  ret call append a b  ; Δ{} · makes List$Int
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call axion_drop_M2 _dd0  ; Δ{}
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret call foldl$$hoflam11$own1 0 xs  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con O _t3 _t6 "t"  ; Δ{_t3 _t6} · moves{_t3 _t6} · makes O
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
append xs ys  =
armPiece x  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_M _p  =
axion_drop_M2 _p  =
axion_drop_M_skip_0 _p  =
axion_drop_Maybe$Int _p  =
axion_drop_O _p  =
axion_drop_O2 _p  =
axion_drop_O2_skip_1 _p  =
axion_drop_O_skip_0 _p  =
axion_drop_O_skip_0_1 _p  =
axion_drop_O_skip_0_2 _p  =
axion_drop_O_skip_1 _p  =
axion_drop_O_skip_1_2 _p  =
earlier x  =
eatL xs  =
eatS s  =
find$$hoflamcap0 _cap0 xs  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
goL xs ins  =
goL$own0 xs ins  =
hoflam11 a x  =
hoflamcap0 x p  =
inArm x  =
keepL a b  =
length xs  =
liveRoot x  =
main  =
mk k  =
moved x  =
movedArms x  =
shared x  =
sharedField x  =
sharedPart x  =
sibling x  =
sumL xs  =
sumL$own0 xs  =
wO o  =
wO$own0 o  =





































                                              drop _t60 : List$String
                                              drop _t61 : String
                                              let _d1000000 = putStrLn _t61  ; Δ{_t61}
                                              let _t60 = call map$$showR$own0 rs  ; Δ{rs} · moves{rs} · makes List$String
                                              let _t61 = rtcall axion_str_join "," _t60  ; Δ{_t60} · makes String
                                              ret _d1000000  ; Δ{}
                                            _ ->
                                          drop _t57 : List$String
                                          drop _t58 : String
                                          let _t56 = call everyOther$R rs  ; Δ{rs} · makes List$R
                                          let _t57 = call map$$showR$own0 _t56  ; Δ{_t56 rs} · moves{_t56} · makes List$String
                                          let _t58 = rtcall axion_str_join "," _t57  ; Δ{_t57 rs} · makes String
                                          let _t59 = putStrLn _t58  ; Δ{_t58 rs}
                                          ret case _t59 of
                                        _ ->
                                      drop _t53 : List$String
                                      drop _t54 : String
                                      let _t45 = con R "x" 1  ; Δ{} · makes R
                                      let _t46 = showInt 7  ; Δ{_t45} · makes String
                                      let _t47 = con R _t46 2  ; Δ{_t45 _t46} · moves{_t46} · makes R
                                      let _t48 = con R "z" 3  ; Δ{_t45 _t47} · makes R
                                      let _t49 = con Nil  ; Δ{_t45 _t47 _t48} · makes List$R
                                      let _t50 = con Cons _t48 _t49  ; Δ{_t45 _t47 _t48 _t49} · moves{_t48 _t49} · makes List$R
                                      let _t51 = con Cons _t47 _t50  ; Δ{_t45 _t47 _t50} · moves{_t47 _t50} · makes List$R
                                      let _t52 = call keep$$okR rs  ; Δ{rs} · makes List$R
                                      let _t53 = call map$$showR$own0 _t52  ; Δ{_t52 rs} · moves{_t52} · makes List$String
                                      let _t54 = rtcall axion_str_join "," _t53  ; Δ{_t53 rs} · makes String
                                      let _t55 = putStrLn _t54  ; Δ{_t54 rs}
                                      let rs = con Cons _t45 _t51  ; Δ{_t45 _t51} · moves{_t45 _t51} · makes List$R
                                      ret case _t55 of
                                    _ ->
                                  drop _t42 : List$String
                                  drop _t43 : String
                                  let _t42 = call map$$showInteger$fn$own0 ns  ; Δ{ns} · moves{ns} · makes List$String
                                  let _t43 = rtcall axion_str_join "," _t42  ; Δ{_t42} · makes String
                                  let _t44 = putStrLn _t43  ; Δ{_t43}
                                  ret case _t44 of
                                _ ->
                              drop _t37 : Integer
                              drop _t39 : List$String
                              drop _t40 : String
                              let _t31 = rtcall axion_bignum_from_i64 5  ; Δ{} · makes Integer
                              let _t32 = rtcall axion_bignum_from_i64 1  ; Δ{_t31} · makes Integer
                              let _t33 = rtcall axion_bignum_from_i64 9  ; Δ{_t31 _t32} · makes Integer
                              let _t34 = con Nil  ; Δ{_t31 _t32 _t33} · makes List$Integer
                              let _t35 = con Cons _t33 _t34  ; Δ{_t31 _t32 _t33 _t34} · moves{_t33 _t34} · makes List$Integer
                              let _t36 = con Cons _t32 _t35  ; Δ{_t31 _t32 _t35} · moves{_t32 _t35} · makes List$Integer
                              let _t37 = rtcall axion_bignum_from_i64 2  ; Δ{ns} · makes Integer
                              let _t38 = call bigOnes$Integer _t37 ns  ; Δ{_t37 ns} · makes List$Integer
                              let _t39 = call map$$showInteger$fn$own0 _t38  ; Δ{_t38 ns} · moves{_t38} · makes List$String
                              let _t40 = rtcall axion_str_join "," _t39  ; Δ{_t39 ns} · makes String
                              let _t41 = putStrLn _t40  ; Δ{_t40 ns}
                              let ns = con Cons _t31 _t36  ; Δ{_t31 _t36} · moves{_t31 _t36} · makes List$Integer
                              ret case _t41 of
                            _ ->
                          drop _t26 : String
                          drop _t27 : String
                          drop _t28 : String
                          drop _t29 : String
                          drop ws : List$String
                          let _t25 = call length ws  ; Δ{ws}
                          let _t26 = showInt _t25  ; Δ{ws} · makes String
                          let _t27 = rtcall axion_str_join "," ws  ; Δ{_t26 ws} · makes String
                          let _t28 = rtcall axion_strcat ":" _t27  ; Δ{_t26 _t27} · makes String
                          let _t29 = rtcall axion_strcat _t26 _t28  ; Δ{_t26 _t28} · makes String
                          let _t30 = putStrLn _t29  ; Δ{_t29}
                          ret case _t30 of
                        _ ->
                      drop _t22 : List$String
                      drop _t23 : String
                      let _t21 = call myTake$String 3 ws  ; Δ{ws} · makes List$String
                      let _t22 = call keep$$longS$own0 _t21  ; Δ{_t21 ws} · moves{_t21} · makes List$String
                      let _t23 = rtcall axion_str_join "," _t22  ; Δ{_t22 ws} · makes String
                      let _t24 = putStrLn _t23  ; Δ{_t23 ws}
                      ret case _t24 of
                    _ ->
                  drop _t18 : List$String
                  drop _t19 : String
                  let _t18 = call keep$$longS ws  ; Δ{ws} · makes List$String
                  let _t19 = rtcall axion_str_join "," _t18  ; Δ{_t18 ws} · makes String
                  let _t20 = putStrLn _t19  ; Δ{_t19 ws}
                  ret case _t20 of
                _ ->
              drop _t15 : List$String
              drop _t16 : String
              let _t15 = call bigOnes$String "b" ws  ; Δ{ws} · makes List$String
              let _t16 = rtcall axion_str_join "," _t15  ; Δ{_t15 ws} · makes String
              let _t17 = putStrLn _t16  ; Δ{_t16 ws}
              ret case _t17 of
            _ ->
            let $borrowcopy0 = call axion_copy_R x  ; Δ{_t0} · makes R
            let $borrowcopy0 = rtcall axion_bignum_copy y  ; Δ{_t2} · makes Integer
            let $borrowcopy0 = rtcall axion_strcat x ""  ; Δ{_t0} · makes String
            let $borrowcopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
            let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{_t3} · makes String
            let $borrowcopy1 = rtcall axion_strcat y ""  ; Δ{$borrowcopy0} · makes String
            let _t0 = call everyOther rest  ; Δ{} · makes List
            let _t0 = call everyOther$R rest  ; Δ{} · makes List$R
            let _t0 = call everyOther$String rest  ; Δ{} · makes List$String
            let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes heap
            let _t0 = tuple x y  ; Δ{} · makes heap
            let _t1 = call pairs rest  ; Δ{_t0} · makes List
            let _t1 = call pairs$String rest  ; Δ{_t0} · makes List$tuple2$String$String
            let _t2 = call bigOnes _p0 ys  ; Δ{} · makes List
            let _t2 = call bigOnes$Integer _p0 ys  ; Δ{} · makes List$Integer
            let _t3 = call bigOnes$String _p0 ys  ; Δ{} · makes List$String
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret call bigOnes _p0 ys  ; Δ{} · makes List
            ret call bigOnes$Integer _p0 ys  ; Δ{} · makes List$Integer
            ret call bigOnes$String _p0 ys  ; Δ{} · makes List$String
            ret con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$R
            ret con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$String
            ret con Cons $borrowcopy0 _t2  ; Δ{$borrowcopy0 _t2} · moves{$borrowcopy0 _t2}
            ret con Cons $borrowcopy0 _t3  ; Δ{$borrowcopy0 _t3} · moves{$borrowcopy0 _t3}
            ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
            ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$String$String
            ret con Cons x _t0  ; Δ{_t0} · moves{_t0}
            ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
          Cons _t2 rest ->
          Cons _t2 rest ->
          Cons _t2 rest ->
          Cons y rest ->
          Cons y rest ->
          Nil ->
          Nil ->
          Nil ->
          _ ->
          _ ->
          _ ->
          drop _t12 : List$String
          drop _t13 : String
          else
          else
          else
          let $borrowcopy1 = call axion_copy_R x$1  ; Δ{_t5} · makes R
          let $borrowcopy1 = rtcall axion_strcat x$1 ""  ; Δ{_t5} · makes String
          let _t1 = < _p0 y  ; Δ{}
          let _t1 = rtcall axion_bignum_lt _p0 y  ; Δ{}
          let _t1 = rtcall axion_str_cmp _p0 y  ; Δ{}
          let _t11 = call pairs$String ws  ; Δ{ws} · makes List$tuple2$String$String
          let _t12 = call map$$hoflam10$own0 _t11  ; Δ{_t11 ws} · moves{_t11} · makes List$String
          let _t13 = rtcall axion_str_join "," _t12  ; Δ{_t12 ws} · makes String
          let _t14 = putStrLn _t13  ; Δ{_t13 ws}
          let _t2 = < _t1 0  ; Δ{}
          let _t5 = con Nil  ; Δ{}
          let _t5 = con Nil  ; Δ{} · makes List$R
          let _t5 = con Nil  ; Δ{} · makes List$String
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret case _t14 of
          ret con Cons $borrowcopy1 _t5  ; Δ{$borrowcopy1 _t5} · moves{$borrowcopy1 _t5} · makes List$R
          ret con Cons $borrowcopy1 _t5  ; Δ{$borrowcopy1 _t5} · moves{$borrowcopy1 _t5} · makes List$String
          ret con Cons x$1 _t5  ; Δ{}
          ret if _t1 then
          ret if _t1 then
          ret if _t2 then
        Cons _ _ ->
        Cons _ _ ->
        Cons _ _ ->
        Cons _ _ ->
        Cons _ _ ->
        Cons x$1 _t6 ->
        Cons x$1 _t6 ->
        Cons x$1 _t6 ->
        Cons y ys ->
        Cons y ys ->
        Cons y ys ->
        Nil ->
        Nil ->
        Nil ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop y : String
        drop y : String
        let $borrowcopy0 = call axion_copy_R y  ; Δ{_t1} · makes R
        let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{_t1 y} · makes String
        let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{_t1} · makes String
        let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{_t2} · makes String
        let _t1 = - n 1  ; Δ{}
        let _t1 = - n 1  ; Δ{}
        let _t1 = call keep$$longS ys  ; Δ{} · makes List$String
        let _t1 = call keep$$longS$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
        let _t1 = call keep$$okR ys  ; Δ{} · makes List$R
        let _t2 = call myTake _t1 ys  ; Δ{} · makes List
        let _t2 = call myTake$String _t1 ys  ; Δ{} · makes List$String
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret call keep$$longS ys  ; Δ{} · makes List$String
        ret call keep$$longS$own0 ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call keep$$okR ys  ; Δ{} · makes List$R
        ret case _t1 of
        ret case _t1 of
        ret case _t1 of
        ret case _t2 of
        ret case _t2 of
        ret case _t7 of
        ret case _t7 of
        ret case _t7 of
        ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$R
        ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
        ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
        ret con Cons $borrowcopy0 _t2  ; Δ{$borrowcopy0 _t2} · moves{$borrowcopy0 _t2} · makes List$String
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Nil  ; Δ{}
        ret con Nil  ; Δ{}
        ret con Nil  ; Δ{} · makes List$R
        ret con Nil  ; Δ{} · makes List$String
        ret con Nil  ; Δ{} · makes List$String
        ret rtcall axion_contract_fail "axion: no clause of 'everyOther' matched the arguments"  ; Δ{}
        ret rtcall axion_contract_fail "axion: no clause of 'everyOther' matched the arguments"  ; Δ{}
        ret rtcall axion_contract_fail "axion: no clause of 'everyOther' matched the arguments"  ; Δ{}
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _t7 ->
      Cons _ _t7 ->
      Cons _ _t7 ->
      Cons x _t1 ->
      Cons x _t1 ->
      Cons x _t1 ->
      Cons x _t2 ->
      Cons x _t2 ->
      Cons y ys ->
      Cons y ys ->
      Nil ->
      Nil ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t8 : List$String
      drop _t9 : String
      drop a : String
      drop b : String
      drop p : tuple2$String$String skip{0 1}
      drop r
      drop s : String
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop y : Integer
      else
      else
      else
      else
      else
      else
      let _d1000000 = rtcall axion_strcat a _t0  ; Δ{_t0 p} · makes String
      let _d1000000 = rtcall axion_strcat a _t0  ; Δ{_t0} · makes String
      let _d1000000 = rtcall axion_strcat s _t0  ; Δ{_t0 s} · makes String
      let _d1000000 = rtcall axion_strcat s _t0  ; Δ{_t0} · makes String
      let _t0 = call hoflam10 y  ; Δ{} · makes String
      let _t0 = call hoflam10$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call longS y  ; Δ{y ys}
      let _t0 = call longS y  ; Δ{}
      let _t0 = call okR y  ; Δ{}
      let _t0 = call showInteger$fn y  ; Δ{y ys} · makes String
      let _t0 = call showInteger$fn y  ; Δ{} · makes String
      let _t0 = call showR y  ; Δ{} · makes String
      let _t0 = call showR$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = rtcall axion_strcat "/" b  ; Δ{p} · makes String
      let _t0 = rtcall axion_strcat "/" b  ; Δ{} · makes String
      let _t0 = showInt n  ; Δ{s} · makes String
      let _t0 = showInt n  ; Δ{} · makes String
      let _t1 = call map$$hoflam10 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$showInteger$fn ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$showInteger$fn$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$showR ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$showR$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = putStrLn _t9  ; Δ{_t9 ws}
      let _t8 = call everyOther$String ws  ; Δ{ws} · makes List$String
      let _t9 = case _p0 of
      let _t9 = case _p0 of
      let _t9 = case _p0 of
      let _t9 = rtcall axion_str_join "," _t8  ; Δ{_t8 ws} · makes String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret > n 1  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _p0 of
      ret case _p0 of
      ret case _p0 of
      ret case _p1 of
      ret case _p1 of
      ret case _p1 of
      ret case _t10 of
      ret case _t3 of
      ret case _t3 of
      ret case _t3 of
      ret case _t3 of
      ret case _t3 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$R
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t9 then
      ret if _t9 then
      ret if _t9 then
      ret rtcall axion_contract_fail "axion: no clause of 'bigOnes' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'bigOnes' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'bigOnes' matched the arguments"  ; Δ{}
    (a, b) ->
    (a, b) ->
    Cons _ _t3 ->
    Cons _ _t3 ->
    Cons _ _t3 ->
    Cons _ _t3 ->
    Cons _ _t3 ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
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
    Nil ->
    Nil ->
    Nil ->
    R _ n ->
    R s n ->
    R s n ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    else
    else
    else
    else
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_R _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
    let _dd2 = rtcall axion_bignum_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t3 = case _p1 of
    let _t3 = case _p1 of
    let _t4 = case _p1 of
    let _t8 = case _p0 of
    let _t8 = case _p0 of
    let _t8 = case _p0 of
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Integer _dd1  ; Δ{}
    ret call axion_drop_List$R _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$String _dd1  ; Δ{}
    ret case _p0 of
    ret case _p0 of
    ret case _p0 of
    ret case _p0 of
    ret case _p0 of
    ret case xs of
    ret case xs of
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{} · makes List$String
    ret con Nil  ; Δ{} · makes List$tuple2$String$String
    ret if _t3 then
    ret if _t3 then
    ret if _t4 then
    ret if _t8 then
    ret if _t8 then
    ret if _t8 then
   --> axionc/tests/fixtures/user_generic_borrowers.axi:34:13
   |
   |             ^ this is `filter` with a function of the element
  ; Δ{ns}
  ; Δ{rs}
  ; Δ{rs}
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{y ys}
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
  ; Δ{}
  ; Δ{}
  = help: `filter (\y -> …) xs` reads (or consumes) the list the same way, natively too
  drop _t5 : List$String
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = showInt 22  ; Δ{} · makes String
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t2 = con Cons "dd" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t3 = con Cons "c" _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$String
  let _t4 = case _p0 of
  let _t4 = case _p0 of
  let _t4 = case _p0 of
  let _t4 = case _p0 of
  let _t4 = case _p0 of
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$String
  let _t5 = call myTake$String 2 ws  ; Δ{ws} · makes List$String
  let _t6 = rtcall axion_str_join "," _t5  ; Δ{_t5 ws} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6 ws}
  let ws = con Cons "a" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret > _t0 1  ; Δ{}
  ret case _t7 of
  ret case p of
  ret case p of
  ret case r of
  ret case r of
  ret case r of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t4 then
  ret if _t4 then
  ret if _t4 then
  ret if _t4 then
  ret if _t4 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_to_string x0  ; Δ{} · makes String
34 | keep p xs = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Integer _p  =
axion_drop_List$R _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$String$String _p  =
axion_drop_R _p  =
axion_drop_tuple2$String$String _p  =
bigOnes _p0 _p1  =
bigOnes$Integer _p0 _p1  =
bigOnes$String _p0 _p1  =
everyOther _p0  =
everyOther$R _p0  =
everyOther$String _p0  =
hint[AX0927]: `keep` walks its list as the prelude's `filter` does
hoflam10 p  =
hoflam10$own0 p  =
keep$$longS xs  =
keep$$longS$own0 xs  =
keep$$okR xs  =
length xs  =
longS s  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$$showInteger$fn xs  =
map$$showInteger$fn$own0 xs  =
map$$showR xs  =
map$$showR$own0 xs  =
myTake n xs  =
myTake$String n xs  =
okR r  =
pairs _p0  =
pairs$String _p0  =
showInteger$fn x0  =
showR r  =
showR$own0 r  =

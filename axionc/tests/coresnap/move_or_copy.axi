












































                                          drop _t69 : List$String
                                          drop _t72 : List$String
                                          drop _t77 : String
                                          drop ls : List$String
                                          let _d1000000 = putStrLn _t77  ; Δ{_t77}
                                          let _t68 = call copy~$List$String ls  ; Δ{ls} · makes List$String
                                          let _t69 = call reverse$String _t68  ; Δ{_t68 ls} · moves{_t68} · makes List$String
                                          let _t70 = call length _t69  ; Δ{_t69 ls}
                                          let _t71 = call copy~$List$String ls  ; Δ{ls} · makes List$String
                                          let _t72 = call dropWhile$$isBlank _t71  ; Δ{_t71 ls} · moves{_t71} · makes List$String
                                          let _t73 = call length _t72  ; Δ{_t72 ls}
                                          let _t74 = + _t70 _t73  ; Δ{ls}
                                          let _t75 = call length ls  ; Δ{ls}
                                          let _t76 = + _t74 _t75  ; Δ{}
                                          let _t77 = call show$Int _t76  ; Δ{} · makes String
                                          ret _d1000000  ; Δ{}
                                        _ ->
                                      drop _t66 : String
                                      let _t60 = con Nil  ; Δ{ls} · makes List$Int
                                      let _t61 = con Cons 4 _t60  ; Δ{_t60 ls} · moves{_t60} · makes List$Int
                                      let _t62 = con Cons 3 _t61  ; Δ{_t61 ls} · moves{_t61} · makes List$Int
                                      let _t63 = con Cons 2 _t62  ; Δ{_t62 ls} · moves{_t62} · makes List$Int
                                      let _t64 = con Cons 1 _t63  ; Δ{_t63 ls} · moves{_t63} · makes List$Int
                                      let _t65 = call total 0 _t64  ; Δ{_t64 ls} · moves{_t64}
                                      let _t66 = call show$Int _t65  ; Δ{ls} · makes String
                                      let _t67 = putStrLn _t66  ; Δ{_t66 ls}
                                      ret case _t67 of
                                    _ ->
                                  drop _t58 : String
                                  drop ts : List$T
                                  let _t57 = call nested ts  ; Δ{ls ts}
                                  let _t58 = call show$Int _t57  ; Δ{ls} · makes String
                                  let _t59 = putStrLn _t58  ; Δ{_t58 ls}
                                  ret case _t59 of
                                _ ->
                              drop _t53 : List$String
                              drop _t55 : String
                              let _t51 = con Nil  ; Δ{ls ts} · makes List$String
                              let _t52 = con Cons "you" _t51  ; Δ{_t51 ls ts} · moves{_t51} · makes List$String
                              let _t53 = con Cons "hey" _t52  ; Δ{_t52 ls ts} · moves{_t52} · makes List$String
                              let _t54 = call headThenAll _t53  ; Δ{_t53 ls ts}
                              let _t55 = call show$Int _t54  ; Δ{ls ts} · makes String
                              let _t56 = putStrLn _t55  ; Δ{_t55 ls ts}
                              ret case _t56 of
                            _ ->
                          drop _t47 : List$Int
                          drop _t49 : String
                          let _t43 = con Nil  ; Δ{ls ts} · makes List$Int
                          let _t44 = con Cons 4 _t43  ; Δ{_t43 ls ts} · moves{_t43} · makes List$Int
                          let _t45 = con Cons 3 _t44  ; Δ{_t44 ls ts} · moves{_t44} · makes List$Int
                          let _t46 = con Cons 2 _t45  ; Δ{_t45 ls ts} · moves{_t45} · makes List$Int
                          let _t47 = con Cons 1 _t46  ; Δ{_t46 ls ts} · moves{_t46} · makes List$Int
                          let _t48 = call spanBoth _t47  ; Δ{_t47 ls ts}
                          let _t49 = call show$Int _t48  ; Δ{ls ts} · makes String
                          let _t50 = putStrLn _t49  ; Δ{_t49 ls ts}
                          ret case _t50 of
                        _ ->
                      drop _t41 : String
                      let _t40 = call viaWhere ts  ; Δ{ls ts}
                      let _t41 = call show$Int _t40  ; Δ{ls ts} · makes String
                      let _t42 = putStrLn _t41  ; Δ{_t41 ls ts}
                      ret case _t42 of
                    _ ->
                  drop _t36 : List$Int
                  drop _t38 : String
                  let _t33 = con Nil  ; Δ{ls ts} · makes List$Int
                  let _t34 = con Cons 3 _t33  ; Δ{_t33 ls ts} · moves{_t33} · makes List$Int
                  let _t35 = con Cons 2 _t34  ; Δ{_t34 ls ts} · moves{_t34} · makes List$Int
                  let _t36 = con Cons 1 _t35  ; Δ{_t35 ls ts} · moves{_t35} · makes List$Int
                  let _t37 = call inLambda ls _t36  ; Δ{_t36 ls ts}
                  let _t38 = call show$Int _t37  ; Δ{ls ts} · makes String
                  let _t39 = putStrLn _t38  ; Δ{_t38 ls ts}
                  ret case _t39 of
                _ ->
              drop _t31 : String
              let _t21 = 1  ; Δ{ls ts}
              let _t22 = con Nil  ; Δ{ls ts} · makes List$String
              let _t23 = con Cons "b" _t22  ; Δ{_t22 ls ts} · moves{_t22} · makes List$String
              let _t24 = con Cons "a" _t23  ; Δ{_t23 ls ts} · moves{_t23} · makes List$String
              let _t25 = call branchy _t21 _t24  ; Δ{_t24 ls ts} · moves{_t24}
              let _t26 = 0  ; Δ{ls ts}
              let _t27 = con Nil  ; Δ{ls ts} · makes List$String
              let _t28 = con Cons "c" _t27  ; Δ{_t27 ls ts} · moves{_t27} · makes List$String
              let _t29 = call branchy _t26 _t28  ; Δ{_t28 ls ts} · moves{_t28}
              let _t30 = + _t25 _t29  ; Δ{ls ts}
              let _t31 = call show$Int _t30  ; Δ{ls ts} · makes String
              let _t32 = putStrLn _t31  ; Δ{_t31 ls ts}
              ret case _t32 of
            _ ->
          drop _t19 : String
          let _t18 = call prefixAndAll ls  ; Δ{ls ts}
          let _t19 = call show$Int _t18  ; Δ{ls ts} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19 ls ts}
          ret case _t20 of
        _ ->
        drop _t1 : List$String
        drop _t1 : List$String
        drop y : String
        drop y : String
        drop y : T
        drop ys : List$String
        let _t1 = - n 1  ; Δ{y ys}
        let _t1 = call filter$$big ys  ; Δ{y ys} · moves{ys} · makes List$T
        let _t1 = call takeWhile$$isBlank ys  ; Δ{y ys} · moves{ys} · makes List$String
        let _t3 = call span$$hoflam10 ys  ; Δ{y ys} · moves{ys} · makes tuple2$List$Int$List$Int
        let _t4 = call length ls  ; Δ{_t1 m}
        let _t4 = con Nil  ; Δ{y ys} · makes List$Int
        let _t5 = con Cons y ys  ; Δ{_t4 y ys} · moves{y ys} · makes List$Int
        ret 0  ; Δ{}
        ret > _t4 2  ; Δ{}
        ret call consFst$Int y _t3  ; Δ{_t3 y} · moves{_t3 y} · makes tuple2$List$Int$List$Int
        ret call drop$Int _t1 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        ret call dropWhile$$isBlank ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call filter$$big ys  ; Δ{ys} · moves{ys} · makes List$T
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$String
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$T
        ret con Cons y ys  ; Δ{y ys} · moves{y ys}
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$String
        ret con Nil  ; Δ{} · makes List$String
        ret tuple _t4 _t5  ; Δ{_t4 _t5} · moves{_t4 _t5} · makes heap
      drop _t1 : List$String
      drop _t1 : Maybe$String
      drop _t1 : Maybe$String
      drop _t1 : tuple2$List$Int$List$Int
      drop _t16 : String
      drop ab : tuple2$List$Int$List$Int skip{0 1}
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop xs : List$String
      drop xs : List$String
      drop xs : List$T
      drop ys : List$String
      else
      else
      else
      else
      else
      else
      let _d1000000 = + _t2 _t3  ; Δ{_t1 h}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$T _dd0  ; Δ{}
      let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = call axion_drop_T _dd2  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = + acc y  ; Δ{xs y}
      let _t0 = < n 1  ; Δ{y ys}
      let _t0 = call append$String zs ys  ; Δ{z zs} · moves{zs} · makes List$String
      let _t0 = call append$T zs ys  ; Δ{z zs} · moves{zs} · makes List$T
      let _t0 = call big y  ; Δ{y ys}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call isBlank y  ; Δ{y ys}
      let _t0 = call isBlank y  ; Δ{y ys}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call reverse$String ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t0 = call reverse$T ys  ; Δ{y ys} · moves{ys} · makes List$T
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call tsize y  ; Δ{}
      let _t0 = con Cons y a  ; Δ{ab}
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t1 = call drop$Int 1 xs  ; Δ{xs y} · moves{xs} · makes List$Int
      let _t1 = call map$$hoflamcap0 _cap0 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$tsize ys  ; Δ{} · makes List$Int
      let _t1 = con Nil  ; Δ{_t0 y}
      let _t1 = con Nil  ; Δ{_t0 y}
      let _t1 = con Nil  ; Δ{_t0} · makes List$Int
      let _t15 = call nextLong ls  ; Δ{ls ts}
      let _t16 = call show$Bool _t15  ; Δ{ls ts} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16 ls ts}
      let _t2 = call hoflam10 y  ; Δ{y ys}
      let _t2 = call length a  ; Δ{_t1}
      let _t2 = con Cons y _t1  ; Δ{_t0 y} · moves{y}
      let _t2 = con Cons y _t1  ; Δ{_t0 y} · moves{y}
      let _t2 = rtcall axion_str_len h  ; Δ{_t1 h}
      let _t2 = rtcall axion_str_len m  ; Δ{_t1 m}
      let _t3 = * _t2 100  ; Δ{_t1}
      let _t3 = > _t2 1  ; Δ{_t1 m}
      let _t3 = call length xs  ; Δ{_t1 h}
      let _t4 = call length b  ; Δ{_t1}
      let _t5 = * _t4 10  ; Δ{_t1}
      let _t6 = + _t3 _t5  ; Δ{_t1}
      let _t7 = call length xs  ; Δ{_t1}
      ret + 1 _t0  ; Δ{}
      ret + _t6 _t7  ; Δ{}
      ret + y _t0  ; Δ{}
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
      ret _d1000000  ; Δ{}
      ret acc  ; Δ{}
      ret call append$String _t0 _t2  ; Δ{_t0} · moves{_t0} · makes List$String
      ret call append$T _t0 _t2  ; Δ{_t0} · moves{_t0} · makes List$T
      ret call total _t0 _t1  ; Δ{_t1 y} · moves{_t1}
      ret case _t17 of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Just y  ; Δ{y} · moves{y}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$T
      ret con Nothing  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t2 then
      ret if _t3 then
      ret n  ; Δ{}
      ret rtcall axion_str_len s  ; Δ{}
      ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
      ret tuple _t0 b  ; Δ{ab} · makes heap
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (a, b) ->
    (a, b) ->
    A n ->
    B s ->
    Cons m _ ->
    Cons y _ ->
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
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Cons z zs ->
    Just h ->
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
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    _ ->
    drop _t0 : List$String
    drop xs : List$String
    else
    else
    else
    else
    else
    let _d1000000 = call length _t0  ; Δ{_t0}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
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
    let _rcl2000000 = call length xs  ; Δ{}
    let _t0 = call reverse$String xs  ; Δ{} · makes List$String
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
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
    ret _d1000000  ; Δ{}
    ret _rcl2000000  ; Δ{}
  ; Δ{_t1 m}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{ls ts}
  ; Δ{ls ts}
  ; Δ{ls ts}
  ; Δ{ls ts}
  ; Δ{ls ts}
  ; Δ{ls ts}
  ; Δ{ls ts}
  ; Δ{ls ts}
  ; Δ{ls}
  ; Δ{ls}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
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
  drop _t0 : List$Int
  drop _t1 : List$Int
  drop _t1 : List$String
  drop _t1 : List$String
  drop _t1 : List$String
  drop _t1 : List$T
  drop _t13 : String
  drop _t2 : List$T
  drop _t3 : List$Int
  else
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $aliascopy1 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let $aliascopy2 = call axion_copy_List$T x  ; Δ{} · makes List$T
  let _d1000000 = call sum _t0  ; Δ{_t0}
  let _d1000000 = call sum _t1  ; Δ{_t1}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = == _tag 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dd3 = if _dd2 then
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call copy~$List$Int xs  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$String ls  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String ls  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$T ts  ; Δ{} · makes List$T
  let _t0 = call copy~$List$T ts  ; Δ{} · makes List$T
  let _t0 = call map$$hoflamcap0 xs ns  ; Δ{} · makes List$Int
  let _t0 = call tsize t  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = call dropWhile$$isBlank _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call filter$$big _t0  ; Δ{_t0} · moves{_t0} · makes List$T
  let _t1 = call head$String _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$String
  let _t1 = call map$$tsize ts  ; Δ{} · makes List$Int
  let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call reverse$T _t0  ; Δ{_t0} · moves{_t0} · makes List$T
  let _t1 = call span$$hoflam10 _t0  ; Δ{_t0} · moves{_t0} · makes tuple2$List$Int$List$Int
  let _t1 = call takeWhile$$isBlank _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = con Cons "d" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t10 = con Cons _t6 _t9  ; Δ{_t4 _t5 _t6 _t9 ls} · moves{_t6 _t9} · makes List$T
  let _t11 = con Cons _t5 _t10  ; Δ{_t10 _t4 _t5 ls} · moves{_t10 _t5} · makes List$T
  let _t12 = call revBoth ls  ; Δ{ls ts}
  let _t13 = call show$Int _t12  ; Δ{ls ts} · makes String
  let _t14 = putStrLn _t13  ; Δ{_t13 ls ts}
  let _t2 = call length _t1  ; Δ{_t1}
  let _t2 = call length _t1  ; Δ{_t1}
  let _t2 = call length _t1  ; Δ{_t1}
  let _t2 = call length _t1  ; Δ{_t1}
  let _t2 = call reverse$T _t1  ; Δ{_t1} · moves{_t1} · makes List$T
  let _t2 = con Cons "abc" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = * _t2 10  ; Δ{}
  let _t3 = call length xs  ; Δ{}
  let _t3 = call map$$tsize _t2  ; Δ{_t2} · makes List$Int
  let _t3 = call viaWhere$extra ts  ; Δ{}
  let _t3 = con Cons "" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t4 = call length ls  ; Δ{}
  let _t4 = call sum _t3  ; Δ{_t3}
  let _t4 = con A 1  ; Δ{ls} · makes T
  let _t5 = call length ts  ; Δ{}
  let _t5 = con B "xyz"  ; Δ{_t4 ls} · makes T
  let _t6 = con A 4  ; Δ{_t4 _t5 ls} · makes T
  let _t7 = con B ""  ; Δ{_t4 _t5 _t6 ls} · makes T
  let _t8 = con Nil  ; Δ{_t4 _t5 _t6 _t7 ls} · makes List$T
  let _t9 = con Cons _t7 _t8  ; Δ{_t4 _t5 _t6 _t7 _t8 ls} · moves{_t7 _t8} · makes List$T
  let _tag = loadraw _p+0  ; Δ{}
  let ls = con Cons "" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let ts = con Cons _t4 _t11  ; Δ{_t11 _t4 ls} · moves{_t11 _t4} · makes List$T
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret $aliascopy2  ; Δ{$aliascopy2} · moves{$aliascopy2}
  ret + _t2 _t3  ; Δ{}
  ret + _t2 _t3  ; Δ{}
  ret + _t3 _t4  ; Δ{}
  ret + _t4 _t5  ; Δ{}
  ret + n _t2  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret < x 3  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret > _t0 1  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t14 of
  ret case ab of
  ret case t of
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
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if b then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
append$String xs ys  =
append$T xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$T _p  =
axion_drop_Maybe$String _p  =
axion_drop_T _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
big t  =
branchy b xs  =
consFst$Int y ab  =
copy~$List$Int x  =
copy~$List$String x  =
copy~$List$T x  =
drop$Int n xs  =
dropWhile$$isBlank xs  =
filter$$big xs  =
head$String xs  =
headThenAll xs  =
hoflam10 x  =
hoflamcap0 xs n  =
inLambda xs ns  =
isBlank s  =
length xs  =
main  =
map$$hoflamcap0 _cap0 xs  =
map$$tsize xs  =
nested ts  =
nextLong ls  =
prefixAndAll ls  =
revBoth xs  =
reverse$String xs  =
reverse$T xs  =
show$Bool x  =
show$Int x  =
span$$hoflam10 xs  =
spanBoth xs  =
sum xs  =
takeWhile$$isBlank xs  =
total acc xs  =
tsize t  =
viaWhere ts  =
viaWhere$extra ts  =

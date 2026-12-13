

























































                                                  drop _t88 : List$String
                                                  drop _t91 : List$String
                                                  drop _t96 : String
                                                  drop ls : List$String
                                                  let _d1000000 = putStrLn _t96  ; Δ{_t96}
                                                  let _t87 = call copy~$List$String ls  ; Δ{ls} · makes List$String
                                                  let _t88 = call reverse$String _t87  ; Δ{_t87 ls} · moves{_t87} · makes List$String
                                                  let _t89 = call length _t88  ; Δ{_t88 ls}
                                                  let _t90 = call copy~$List$String ls  ; Δ{ls} · makes List$String
                                                  let _t91 = call dropWhile$$isBlank _t90  ; Δ{_t90 ls} · moves{_t90} · makes List$String
                                                  let _t92 = call length _t91  ; Δ{_t91 ls}
                                                  let _t93 = + _t89 _t92  ; Δ{ls}
                                                  let _t94 = call length ls  ; Δ{ls}
                                                  let _t95 = + _t93 _t94  ; Δ{}
                                                  let _t96 = call show$Int _t95  ; Δ{} · makes String
                                                  ret _d1000000  ; Δ{}
                                                _ ->
                                              drop _t85 : String
                                              let _t79 = con Nil  ; Δ{ls} · makes List$Int
                                              let _t80 = con Cons 4 _t79  ; Δ{_t79 ls} · moves{_t79} · makes List$Int
                                              let _t81 = con Cons 3 _t80  ; Δ{_t80 ls} · moves{_t80} · makes List$Int
                                              let _t82 = con Cons 2 _t81  ; Δ{_t81 ls} · moves{_t81} · makes List$Int
                                              let _t83 = con Cons 1 _t82  ; Δ{_t82 ls} · moves{_t82} · makes List$Int
                                              let _t84 = call total 0 _t83  ; Δ{_t83 ls} · moves{_t83}
                                              let _t85 = call show$Int _t84  ; Δ{ls} · makes String
                                              let _t86 = putStrLn _t85  ; Δ{_t85 ls}
                                              ret case _t86 of
                                            _ ->
                                          drop _t77 : String
                                          let _t76 = call nested$own0 ts  ; Δ{ls ts} · moves{ts}
                                          let _t77 = call show$Int _t76  ; Δ{ls} · makes String
                                          let _t78 = putStrLn _t77  ; Δ{_t77 ls}
                                          ret case _t78 of
                                        _ ->
                                      drop _t74 : String
                                      let _t70 = con Nil  ; Δ{ls ts} · makes List$String
                                      let _t71 = con Cons "you" _t70  ; Δ{_t70 ls ts} · moves{_t70} · makes List$String
                                      let _t72 = con Cons "hey" _t71  ; Δ{_t71 ls ts} · moves{_t71} · makes List$String
                                      let _t73 = call headThenAll$own0 _t72  ; Δ{_t72 ls ts} · moves{_t72}
                                      let _t74 = call show$Int _t73  ; Δ{ls ts} · makes String
                                      let _t75 = putStrLn _t74  ; Δ{_t74 ls ts}
                                      ret case _t75 of
                                    _ ->
                                  drop _t68 : String
                                  let _t62 = con Nil  ; Δ{ls ts} · makes List$Int
                                  let _t63 = con Cons 4 _t62  ; Δ{_t62 ls ts} · moves{_t62} · makes List$Int
                                  let _t64 = con Cons 3 _t63  ; Δ{_t63 ls ts} · moves{_t63} · makes List$Int
                                  let _t65 = con Cons 2 _t64  ; Δ{_t64 ls ts} · moves{_t64} · makes List$Int
                                  let _t66 = con Cons 1 _t65  ; Δ{_t65 ls ts} · moves{_t65} · makes List$Int
                                  let _t67 = call spanBoth$own0 _t66  ; Δ{_t66 ls ts} · moves{_t66}
                                  let _t68 = call show$Int _t67  ; Δ{ls ts} · makes String
                                  let _t69 = putStrLn _t68  ; Δ{_t68 ls ts}
                                  ret case _t69 of
                                _ ->
                              drop _t60 : String
                              let _t59 = call viaWhere ts  ; Δ{ls ts}
                              let _t60 = call show$Int _t59  ; Δ{ls ts} · makes String
                              let _t61 = putStrLn _t60  ; Δ{_t60 ls ts}
                              ret case _t61 of
                            _ ->
                          drop _t57 : String
                          let _t52 = con Nil  ; Δ{ls ts} · makes List$Int
                          let _t53 = con Cons 3 _t52  ; Δ{_t52 ls ts} · moves{_t52} · makes List$Int
                          let _t54 = con Cons 2 _t53  ; Δ{_t53 ls ts} · moves{_t53} · makes List$Int
                          let _t55 = con Cons 1 _t54  ; Δ{_t54 ls ts} · moves{_t54} · makes List$Int
                          let _t56 = call inLambda$own1 ls _t55  ; Δ{_t55 ls ts} · moves{_t55}
                          let _t57 = call show$Int _t56  ; Δ{ls ts} · makes String
                          let _t58 = putStrLn _t57  ; Δ{_t57 ls ts}
                          ret case _t58 of
                        _ ->
                      drop _t48 : List$String
                      drop _t50 : String
                      let _t43 = con Nil  ; Δ{ls ts} · makes List$String
                      let _t44 = con Nil  ; Δ{_t43 ls ts} · makes List$String
                      let _t45 = con Cons "r" _t44  ; Δ{_t43 _t44 ls ts} · moves{_t44} · makes List$String
                      let _t46 = con Cons "q" _t45  ; Δ{_t43 _t45 ls ts} · moves{_t45} · makes List$String
                      let _t47 = con Cons "p" _t46  ; Δ{_t43 _t46 ls ts} · moves{_t46} · makes List$String
                      let _t48 = call revAcc _t43 _t47  ; Δ{_t43 _t47 ls ts} · moves{_t43 _t47} · makes List$String
                      let _t49 = call length _t48  ; Δ{_t48 ls ts}
                      let _t50 = call show$Int _t49  ; Δ{ls ts} · makes String
                      let _t51 = putStrLn _t50  ; Δ{_t50 ls ts}
                      ret case _t51 of
                    _ ->
                  drop _t33 : String
                  drop _t35 : String
                  drop _t37 : String
                  drop _t38 : String
                  drop _t39 : String
                  drop _t40 : String
                  drop _t41 : String
                  let _t32 = call startsAt 3 ls  ; Δ{ls ts}
                  let _t33 = call show$Bool _t32  ; Δ{ls ts} · makes String
                  let _t34 = call startsAt 4 ls  ; Δ{_t33 ls ts}
                  let _t35 = call show$Bool _t34  ; Δ{_t33 ls ts} · makes String
                  let _t36 = call length ls  ; Δ{_t33 _t35 ls ts}
                  let _t37 = call show$Int _t36  ; Δ{_t33 _t35 ls ts} · makes String
                  let _t38 = rtcall axion_strcat " " _t37  ; Δ{_t33 _t35 _t37 ls ts} · makes String
                  let _t39 = rtcall axion_strcat _t35 _t38  ; Δ{_t33 _t35 _t38 ls ts} · makes String
                  let _t40 = rtcall axion_strcat " " _t39  ; Δ{_t33 _t39 ls ts} · makes String
                  let _t41 = rtcall axion_strcat _t33 _t40  ; Δ{_t33 _t40 ls ts} · makes String
                  let _t42 = putStrLn _t41  ; Δ{_t41 ls ts}
                  ret case _t42 of
                _ ->
              drop _t30 : String
              let _t21 = 1  ; Δ{ls ts}
              let _t22 = call branchy _t21 ls  ; Δ{ls ts}
              let _t23 = 0  ; Δ{ls ts}
              let _t24 = call branchy _t23 ls  ; Δ{ls ts}
              let _t25 = + _t22 _t24  ; Δ{ls ts}
              let _t26 = call lastLen ls  ; Δ{ls ts}
              let _t27 = + _t25 _t26  ; Δ{ls ts}
              let _t28 = call length ls  ; Δ{ls ts}
              let _t29 = + _t27 _t28  ; Δ{ls ts}
              let _t30 = call show$Int _t29  ; Δ{ls ts} · makes String
              let _t31 = putStrLn _t30  ; Δ{_t30 ls ts}
              ret case _t31 of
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
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$Int
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$String
        ret con Nil  ; Δ{} · makes List$String
        ret tuple _t4 _t5  ; Δ{_t4 _t5} · moves{_t4 _t5} · makes heap
      drop _d1000001 : List$String
      drop _t1
      drop _t1 : List$String
      drop _t1 : List$String
      drop _t1 : List$String
      drop _t1 : List$String
      drop _t1 : Maybe$String
      drop _t1 : Maybe$String
      drop _t1 : Maybe$String
      drop _t1 : Maybe$String
      drop _t1 : tuple2$List$Int$List$Int
      drop _t1 : tuple2$List$Int$List$Int
      drop _t16 : String
      drop ab : tuple2$List$Int$List$Int skip{0 1}
      drop l : String
      drop s : String
      drop t
      drop t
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
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop xs : List$Int
      drop xs : List$String
      drop xs : List$String
      drop ys : List$String
      else
      else
      else
      else
      else
      else
      let _d1000000 = + _t2 _t3  ; Δ{_t1 h}
      let _d1000000 = + _t2 _t3  ; Δ{_t1 h}
      let _d1000000 = call >=$Int _t2 col  ; Δ{_t1 l}
      let _d1000000 = rtcall axion_str_len l  ; Δ{l}
      let _d1000000 = rtcall axion_str_len s  ; Δ{s}
      let _d1000001 = loadraw _t1+8  ; Δ{_t1 l}
      let _t0 = + acc y  ; Δ{xs y}
      let _t0 = < n 1  ; Δ{y ys}
      let _t0 = call big y  ; Δ{y ys}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{y ys}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call isBlank y  ; Δ{y ys}
      let _t0 = call isBlank y  ; Δ{y ys}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = call tsize y  ; Δ{}
      let _t0 = call tsize$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = con Cons y a  ; Δ{ab} · makes List$Int
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$String
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$String
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$T
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t1 = call drop$Int 1 xs  ; Δ{xs y} · moves{xs} · makes List$Int
      let _t1 = call map$$hoflamcap0 _cap0 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflamcap0$own1 _cap0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
      let _t1 = call map$$tsize ys  ; Δ{} · makes List$Int
      let _t1 = call map$$tsize$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = con Nil  ; Δ{_t0} · makes List$Int
      let _t15 = call nextLong ls  ; Δ{ls ts}
      let _t16 = call show$Bool _t15  ; Δ{ls ts} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16 ls ts}
      let _t2 = call hoflam10 y  ; Δ{y ys}
      let _t2 = call length a  ; Δ{_t1}
      let _t2 = call length a  ; Δ{_t1}
      let _t2 = rtcall axion_str_len h  ; Δ{_t1 h}
      let _t2 = rtcall axion_str_len h  ; Δ{_t1 h}
      let _t2 = rtcall axion_str_len l  ; Δ{_t1 l}
      let _t2 = rtcall axion_str_len m  ; Δ{_t1 m}
      let _t3 = * _t2 100  ; Δ{_t1}
      let _t3 = * _t2 100  ; Δ{_t1}
      let _t3 = > _t2 1  ; Δ{_t1 m}
      let _t3 = call length xs  ; Δ{_t1 h}
      let _t3 = call length xs  ; Δ{_t1 h}
      let _t4 = call length b  ; Δ{_t1}
      let _t4 = call length b  ; Δ{_t1}
      let _t5 = * _t4 10  ; Δ{_t1}
      let _t5 = * _t4 10  ; Δ{_t1}
      let _t6 = + _t3 _t5  ; Δ{_t1}
      let _t6 = + _t3 _t5  ; Δ{_t1}
      let _t7 = call length xs  ; Δ{_t1}
      let _t7 = call length xs  ; Δ{_t1}
      ret + 1 _t0  ; Δ{}
      ret + _t6 _t7  ; Δ{}
      ret + _t6 _t7  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret call revAcc _t0 ys  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$String
      ret call reverse$String acc  ; Δ{} · makes List$String
      ret call reverseOnto$String ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$String
      ret call reverseOnto$T ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$T
      ret call total _t0 _t1  ; Δ{_t1 y} · moves{_t1}
      ret case _t17 of
      ret con Cons _t0 _t1  ; Δ{_t1 y} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Just y  ; Δ{y} · moves{y} · makes Maybe$String
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$T
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t2 then
      ret if _t3 then
      ret n  ; Δ{}
      ret n  ; Δ{}
      ret rtcall axion_str_len s  ; Δ{}
      ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
      ret tuple _t0 b  ; Δ{_t0 ab} · moves{_t0} · makes heap
    (a, b) ->
    (a, b) ->
    (a, b) ->
    A n ->
    A n ->
    B s ->
    B s ->
    Cons l _ ->
    Cons l _ ->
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
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just h ->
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
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    _ ->
    drop _t1 : List$String
    let _d1000000 = call length _t1  ; Δ{_t1}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_T _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
    let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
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
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret _d1000000  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$T _dd1  ; Δ{}
    ret call length xs  ; Δ{}
  ; Δ{_t1 m}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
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
  drop _t1 : List$String
  drop _t1 : List$String
  drop _t1 : List$String
  drop _t1 : List$T
  drop _t13 : String
  drop ts : List$T
  else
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
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = == _tag 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call copy~$List$Int xs  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$Int xs  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$String ls  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String ls  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String ls  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$T ts  ; Δ{} · makes List$T
  let _t0 = call copy~$List$T ts  ; Δ{} · makes List$T
  let _t0 = call copy~$List$T ts  ; Δ{} · makes List$T
  let _t0 = call tsize t  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$T
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = call dropWhile$$isBlank _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call dropWhile$$isBlank _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call filter$$big _t0  ; Δ{_t0} · moves{_t0} · makes List$T
  let _t1 = call head$String _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$String
  let _t1 = call head$String _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$String
  let _t1 = call map$$hoflamcap0 xs ns  ; Δ{} · makes List$Int
  let _t1 = call map$$hoflamcap0$own1 xs ns  ; Δ{} · makes List$Int
  let _t1 = call map$$tsize ts  ; Δ{} · makes List$Int
  let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call reverse$T _t0  ; Δ{_t0} · moves{_t0} · makes List$T
  let _t1 = call reverse$T _t0  ; Δ{_t0} · moves{_t0} · makes List$T
  let _t1 = call span$$hoflam10 _t0  ; Δ{_t0} · moves{_t0} · makes tuple2$List$Int$List$Int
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
  let _t2 = call reverse$T _t1  ; Δ{_t1} · moves{_t1} · makes List$T
  let _t2 = con Cons "abc" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t3 = * _t2 10  ; Δ{}
  let _t3 = call length xs  ; Δ{}
  let _t3 = call map$$tsize$own0 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = call map$$tsize$own0 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = call viaWhere$extra ts  ; Δ{}
  let _t3 = con Cons "" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t4 = call length ls  ; Δ{}
  let _t4 = call sum$own0 _t3  ; Δ{_t3} · moves{_t3}
  let _t4 = call sum$own0 _t3  ; Δ{_t3} · moves{_t3}
  let _t4 = con A 1  ; Δ{ls} · makes T
  let _t5 = call length ts  ; Δ{}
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
  ret + _t4 _t5  ; Δ{}
  ret + n _t2  ; Δ{}
  ret 0  ; Δ{}
  ret < x 3  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret > _t0 1  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call reverseOnto$String xs _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call reverseOnto$T xs _t0  ; Δ{_t0} · moves{_t0} · makes List$T
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t14 of
  ret case ab of
  ret case t of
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
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if b then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
>=$Int x y  =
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
headThenAll$own0 xs  =
hoflam10 x  =
hoflamcap0 xs n  =
inLambda xs ns  =
inLambda$own1 xs ns  =
isBlank s  =
lastLen xs  =
le$Int x y  =
length xs  =
main  =
map$$hoflamcap0 _cap0 xs  =
map$$hoflamcap0$own1 _cap0 xs  =
map$$tsize xs  =
map$$tsize$own0 xs  =
nested ts  =
nested$own0 ts  =
nextLong ls  =
prefixAndAll ls  =
revAcc acc xs  =
revBoth xs  =
reverse$String xs  =
reverse$T xs  =
reverseOnto$String xs acc  =
reverseOnto$T xs acc  =
show$Bool x  =
show$Int x  =
span$$hoflam10 xs  =
spanBoth xs  =
spanBoth$own0 xs  =
startsAt col ls  =
sum xs  =
sum$own0 xs  =
takeWhile$$isBlank xs  =
total acc xs  =
tsize t  =
tsize$own0 t  =
viaWhere ts  =
viaWhere$extra ts  =

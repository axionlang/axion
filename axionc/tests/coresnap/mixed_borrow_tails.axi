





































                              drop _t106 : String
                              drop _t107 : String
                              drop _t108 : String
                              drop _t109 : String
                              drop _t110 : String
                              drop _t111 : String
                              drop _t112 : String
                              drop _t113 : String
                              drop _t114 : String
                              drop _t115 : String
                              drop _t18 : List$Int
                              drop n : Named skip{0}
                              let _d1000000 = putStrLn _t115  ; Δ{_t115 n w}
                              let _t101 = con Leave  ; Δ{n w} · makes Act
                              let _t102 = call paramOrFresh$own0 _t101 4  ; Δ{_t101 n w} · moves{_t101}
                              let _t103 = con Leave  ; Δ{n w} · makes Act
                              let _t104 = call paramOrFresh$own0 _t103 1  ; Δ{_t103 n w} · moves{_t103}
                              let _t105 = + _t102 _t104  ; Δ{n w}
                              let _t106 = showInt _t105  ; Δ{n w} · makes String
                              let _t107 = call fieldOrLit n 6  ; Δ{_t106 n w} · makes String
                              let _t108 = call fieldOrLit n 0  ; Δ{_t106 _t107 n w} · makes String
                              let _t109 = field nm n  ; Δ{_t106 _t107 _t108 n w}
                              let _t110 = rtcall axion_strcat " " _t109  ; Δ{_t106 _t107 _t108 n w} · makes String
                              let _t111 = rtcall axion_strcat _t108 _t110  ; Δ{_t106 _t107 _t108 _t110 n w} · makes String
                              let _t112 = rtcall axion_strcat " " _t111  ; Δ{_t106 _t107 _t111 n w} · makes String
                              let _t113 = rtcall axion_strcat _t107 _t112  ; Δ{_t106 _t107 _t112 n w} · makes String
                              let _t114 = rtcall axion_strcat " " _t113  ; Δ{_t106 _t113 n w} · makes String
                              let _t115 = rtcall axion_strcat _t106 _t114  ; Δ{_t106 _t114 n w} · makes String
                              let n = con Named "abcd" 1  ; Δ{w} · makes Named
                              ret _d1000000  ; Δ{n w}
                            _ ->
                          drop _t92 : String
                          drop _t97 : String
                          drop _t98 : String
                          drop _t99 : String
                          let _t100 = putStrLn _t99  ; Δ{_t99 w}
                          let _t88 = con Named "pq" 1  ; Δ{w} · makes Named
                          let _t89 = con Named "z" 1  ; Δ{_t88 w} · makes Named
                          let _t90 = con Hold _t89 1  ; Δ{_t88 _t89 w} · moves{_t89} · makes Hold
                          let _t91 = call getterOrFresh$own0 _t88 _t90 6  ; Δ{_t88 _t90 w} · moves{_t88 _t90}
                          let _t92 = showInt _t91  ; Δ{w} · makes String
                          let _t93 = con Named "pq" 1  ; Δ{_t92 w} · makes Named
                          let _t94 = con Named "z" 1  ; Δ{_t92 _t93 w} · makes Named
                          let _t95 = con Hold _t94 1  ; Δ{_t92 _t93 _t94 w} · moves{_t94} · makes Hold
                          let _t96 = call getterOrFresh$own0 _t93 _t95 5  ; Δ{_t92 _t93 _t95 w} · moves{_t93 _t95}
                          let _t97 = showInt _t96  ; Δ{_t92 w} · makes String
                          let _t98 = rtcall axion_strcat " " _t97  ; Δ{_t92 _t97 w} · makes String
                          let _t99 = rtcall axion_strcat _t92 _t98  ; Δ{_t92 _t98 w} · makes String
                          ret case _t100 of
                        _ ->
                      drop _t80 : String
                      drop _t84 : String
                      drop _t85 : String
                      drop _t86 : String
                      let _t77 = con Named "abc" 1  ; Δ{w} · makes Named
                      let _t78 = con Hold _t77 2  ; Δ{_t77 w} · moves{_t77} · makes Hold
                      let _t79 = call fieldOrFresh _t78 2  ; Δ{_t78 w} · moves{_t78}
                      let _t80 = showInt _t79  ; Δ{w} · makes String
                      let _t81 = con Named "abc" 1  ; Δ{_t80 w} · makes Named
                      let _t82 = con Hold _t81 2  ; Δ{_t80 _t81 w} · moves{_t81} · makes Hold
                      let _t83 = call fieldOrFresh _t82 3  ; Δ{_t80 _t82 w} · moves{_t82}
                      let _t84 = showInt _t83  ; Δ{_t80 w} · makes String
                      let _t85 = rtcall axion_strcat " " _t84  ; Δ{_t80 _t84 w} · makes String
                      let _t86 = rtcall axion_strcat _t80 _t85  ; Δ{_t80 _t85 w} · makes String
                      let _t87 = putStrLn _t86  ; Δ{_t86 w}
                      ret case _t87 of
                    _ ->
                  drop _t70 : List$String
                  drop _t71 : String
                  drop _t72 : List$String
                  drop _t73 : String
                  drop _t74 : String
                  drop _t75 : String
                  let _t70 = call keepName rs  ; Δ{rs w} · makes List$String
                  let _t71 = rtcall axion_str_join "," _t70  ; Δ{_t70 rs w} · makes String
                  let _t72 = call map$$hoflam10$own0 rs  ; Δ{_t71 rs w} · moves{rs} · makes List$String
                  let _t73 = rtcall axion_str_join "," _t72  ; Δ{_t71 _t72 w} · makes String
                  let _t74 = rtcall axion_strcat " " _t73  ; Δ{_t71 _t73 w} · makes String
                  let _t75 = rtcall axion_strcat _t71 _t74  ; Δ{_t71 _t74 w} · makes String
                  let _t76 = putStrLn _t75  ; Δ{_t75 w}
                  ret case _t76 of
                _ ->
                let $borrowcopy0 = call axion_copy_Act a0  ; Δ{} · makes Act
                let _t2 = call min$Int py 5  ; Δ{}
                ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
                ret con Move px _t2  ; Δ{} · makes Act
              drop _t64 : String
              drop _t66 : String
              drop _t67 : String
              drop _t68 : String
              else
              let $borrowcopy1 = call axion_copy_Act a0  ; Δ{} · makes Act
              let _t0 = field wn w  ; Δ{}
              let _t1 = > _t0 1000  ; Δ{}
              let _t59 = con Named "ann" 3  ; Δ{w} · makes Named
              let _t60 = con Named "bo" 1  ; Δ{_t59 w} · makes Named
              let _t61 = con Nil  ; Δ{_t59 _t60 w} · makes List$Named
              let _t62 = con Cons _t60 _t61  ; Δ{_t59 _t60 _t61 w} · moves{_t60 _t61} · makes List$Named
              let _t63 = con Named "cy" 5  ; Δ{rs w} · makes Named
              let _t64 = call label$own0 _t63  ; Δ{_t63 rs w} · moves{_t63} · makes String
              let _t65 = con Named "di" 1  ; Δ{_t64 rs w} · makes Named
              let _t66 = call label$own0 _t65  ; Δ{_t64 _t65 rs w} · moves{_t65} · makes String
              let _t67 = rtcall axion_strcat " " _t66  ; Δ{_t64 _t66 rs w} · makes String
              let _t68 = rtcall axion_strcat _t64 _t67  ; Δ{_t64 _t67 rs w} · makes String
              let _t69 = putStrLn _t68  ; Δ{_t68 rs w}
              let rs = con Cons _t59 _t62  ; Δ{_t59 _t62 w} · moves{_t59 _t62} · makes List$Named
              ret $borrowcopy1  ; Δ{$borrowcopy1} · moves{$borrowcopy1}
              ret case _t69 of
              ret if _t1 then
            Move px py ->
            _ ->
            _ ->
          drop _t48 : String
          drop _t55 : String
          drop _t56 : String
          drop _t57 : String
          drop a0
          drop a0
          drop w
          drop x
          drop x
          drop x
          let $borrowcopy0 = call axion_copy_Act a0  ; Δ{a0 rest} · makes Act
          let $borrowcopy0 = call axion_copy_Act a0  ; Δ{} · makes Act
          let _t3 = + n 100  ; Δ{l}
          let _t3 = call use a w  ; Δ{} · makes W
          let _t4 = con Nil  ; Δ{l} · makes List$Act
          let _t47 = call peek$own0 acts  ; Δ{acts w} · moves{acts}
          let _t48 = showInt _t47  ; Δ{w} · makes String
          let _t49 = con Leave  ; Δ{_t48 w} · makes Act
          let _t5 = con Cons a _t4  ; Δ{_t4 l} · moves{_t4} · makes List$Act
          let _t50 = con Leave  ; Δ{_t48 _t49 w} · makes Act
          let _t51 = con Nil  ; Δ{_t48 _t49 _t50 w} · makes List$Act
          let _t52 = con Cons _t50 _t51  ; Δ{_t48 _t49 _t50 _t51 w} · moves{_t50 _t51} · makes List$Act
          let _t53 = con Cons _t49 _t52  ; Δ{_t48 _t49 _t52 w} · moves{_t49 _t52} · makes List$Act
          let _t54 = call peek$own0 _t53  ; Δ{_t48 _t53 w} · moves{_t53}
          let _t55 = showInt _t54  ; Δ{_t48 w} · makes String
          let _t56 = rtcall axion_strcat " " _t55  ; Δ{_t48 _t55 w} · makes String
          let _t57 = rtcall axion_strcat _t48 _t56  ; Δ{_t48 _t56 w} · makes String
          let _t58 = putStrLn _t57  ; Δ{_t57 w}
          let _t6 = call sink _t5  ; Δ{_t5 l} · moves{_t5}
          let _t7 = + _t3 _t6  ; Δ{l}
          let _t8 = con Cons n l  ; Δ{l} · moves{l} · makes List$Int
          let a = case a0 of
          ret $borrowcopy0  ; Δ{$borrowcopy0 rest} · moves{$borrowcopy0}
          ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
          ret * x y  ; Δ{rest}
          ret * x y  ; Δ{}
          ret + a b  ; Δ{rest}
          ret 0  ; Δ{rest}
          ret 0  ; Δ{}
          ret 1  ; Δ{rest}
          ret a$1  ; Δ{rest}
          ret call go rest _t3  ; Δ{_t3} · moves{_t3} · makes W
          ret call go rest w  ; Δ{} · makes W
          ret case _t58 of
          ret con Move 7 7  ; Δ{rest} · makes Act
          ret con Move 7 7  ; Δ{} · makes Act
          ret con W _t7 _t8  ; Δ{_t8} · moves{_t8} · makes W
          ret k  ; Δ{rest}
          ret k  ; Δ{}
        Do a0 ->
        Key a$1 _ ->
        Key k _ ->
        Key k _ ->
        Leave ->
        Leave ->
        Leave ->
        Leave ->
        Leave ->
        Move a b ->
        Move x y ->
        Move x y ->
        Quit ->
        W n l ->
        _ ->
        _ ->
        _ ->
        drop a0 : Act
        let $borrowcopy0 = a0  ; Δ{}
        let $borrowcopy0 = call axion_copy_Act a0  ; Δ{} · makes Act
        let $borrowcopy0 = call axion_copy_Act a0  ; Δ{} · makes Act
        let $borrowcopy0 = rtcall axion_strcat $fieldread0 ""  ; Δ{} · makes String
        let $fieldread0 = field nm r  ; Δ{}
        let _t2 = field nn r  ; Δ{}
        ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
        ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
        ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
        ret $borrowcopy0  ; Δ{}
        ret con Key n 0  ; Δ{} · makes Act
        ret con Move 1 x  ; Δ{} · makes Act
        ret con Move 1 x  ; Δ{} · makes Act
        ret showInt _t2  ; Δ{} · makes String
      drop _t37 : String
      drop _t39 : String
      drop _t41 : String
      drop _t42 : String
      drop _t43 : String
      drop _t44 : String
      drop _t45 : String
      drop a
      drop a : Act
      drop a : Act
      drop a0 : Act
      drop v : String
      drop v : String
      drop v : String
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Act
      drop xs : List$Act
      drop y : Named
      else
      else
      else
      else
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1 y} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _rcl2000003 = rtcall axion_str_len v  ; Δ{}
      let _rcl2000004 = rtcall axion_str_len v  ; Δ{}
      let _rcl2000006 = rtcall axion_str_len v  ; Δ{}
      let _t0 = > n 50  ; Δ{}
      let _t0 = call hoflam10 y  ; Δ{y ys}
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = case a of
      let _t0 = case a of
      let _t0 = case x of
      let _t0 = field nn r  ; Δ{}
      let _t0 = field wn w  ; Δ{}
      let _t1 = + _t0 x  ; Δ{}
      let _t1 = > _t0 2  ; Δ{}
      let _t1 = > x 2  ; Δ{}
      let _t1 = > x 2  ; Δ{}
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$String
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t1 = call peek rest  ; Δ{}
      let _t1 = call peek$own0 rest  ; Δ{rest} · moves{rest}
      let _t1 = call sink rest  ; Δ{rest} · moves{rest}
      let _t2 = + _t1 y  ; Δ{}
      let _t2 = con Nil  ; Δ{} · makes List$Act
      let _t28 = con Move 1 2  ; Δ{w} · makes Act
      let _t29 = con Key 60 0  ; Δ{_t28 w} · makes Act
      let _t3 = call keepName rest  ; Δ{} · makes List$String
      let _t3 = con Cons b _t2  ; Δ{_t2} · moves{_t2} · makes List$Act
      let _t30 = con Leave  ; Δ{_t28 _t29 w} · makes Act
      let _t31 = con Move 4 4  ; Δ{_t28 _t29 _t30 w} · makes Act
      let _t32 = con Nil  ; Δ{_t28 _t29 _t30 _t31 w} · makes List$Act
      let _t33 = con Cons _t31 _t32  ; Δ{_t28 _t29 _t30 _t31 _t32 w} · moves{_t31 _t32} · makes List$Act
      let _t34 = con Cons _t30 _t33  ; Δ{_t28 _t29 _t30 _t33 w} · moves{_t30 _t33} · makes List$Act
      let _t35 = con Cons _t29 _t34  ; Δ{_t28 _t29 _t34 w} · moves{_t29 _t34} · makes List$Act
      let _t36 = call go2 acts 0  ; Δ{acts w}
      let _t37 = showInt _t36  ; Δ{acts w} · makes String
      let _t38 = call go2 acts 49  ; Δ{_t37 acts w}
      let _t39 = showInt _t38  ; Δ{_t37 acts w} · makes String
      let _t4 = call sink _t3  ; Δ{_t3} · moves{_t3}
      let _t40 = call length acts  ; Δ{_t37 _t39 acts w}
      let _t41 = showInt _t40  ; Δ{_t37 _t39 acts w} · makes String
      let _t42 = rtcall axion_strcat " " _t41  ; Δ{_t37 _t39 _t41 acts w} · makes String
      let _t43 = rtcall axion_strcat _t39 _t42  ; Δ{_t37 _t39 _t42 acts w} · makes String
      let _t44 = rtcall axion_strcat " " _t43  ; Δ{_t37 _t43 acts w} · makes String
      let _t45 = rtcall axion_strcat _t37 _t44  ; Δ{_t37 _t44 acts w} · makes String
      let _t46 = putStrLn _t45  ; Δ{_t45 acts w}
      let _t5 = + n _t4  ; Δ{}
      let a = case a0 of
      let a = case a0 of
      let a = if _t0 then
      let acts = con Cons _t28 _t35  ; Δ{_t28 _t35 w} · moves{_t28 _t35} · makes List$Act
      let b = a  ; Δ{}
      let s = if _t1 then
      ret + 1 _t0  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _rcl2000003  ; Δ{}
      ret _rcl2000004  ; Δ{}
      ret _rcl2000006  ; Δ{}
      ret call go2 rest _t5  ; Δ{}
      ret case _t46 of
      ret case w of
      ret case x of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons s _t3  ; Δ{_t3} · moves{_t3} · makes List$String
      ret con Move 1 x  ; Δ{} · makes Act
      ret con Move 1 x  ; Δ{} · makes Act
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _t1 then
      ret if _t1 then
      ret n  ; Δ{}
      ret update! w { wn = _t2}  ; Δ{} · makes heap
      ret w  ; Δ{}
    0 ->
    0 ->
    Cons a0 rest ->
    Cons a0 rest ->
    Cons a0 rest ->
    Cons r rest ->
    Cons x rest ->
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Move x y ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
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
    drop p : Named
    drop p : Named
    drop r : Named
    drop r : Named
    let $borrowcopy0 = rtcall axion_strcat $callread0 ""  ; Δ{} · makes String
    let $borrowcopy0 = rtcall axion_strcat $callread0 ""  ; Δ{} · makes String
    let $borrowcopy0 = rtcall axion_strcat $fieldread0 ""  ; Δ{} · makes String
    let $borrowcopy0 = rtcall axion_strcat $fieldread0 ""  ; Δ{} · makes String
    let $borrowcopy0 = rtcall axion_strcat $fieldread0 ""  ; Δ{} · makes String
    let $borrowcopy0 = rtcall axion_strcat $fieldread0 ""  ; Δ{} · makes String
    let $callread0 = call getName p  ; Δ{}
    let $callread0 = call getName p  ; Δ{}
    let $fieldread0 = field nm _t1  ; Δ{}
    let $fieldread0 = field nm p  ; Δ{}
    let $fieldread0 = field nm r  ; Δ{}
    let $fieldread0 = field nm r  ; Δ{}
    let _d1000000 = rtcall axion_strcat _t1 "!"  ; Δ{} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = call axion_drop_InAct _dd0  ; Δ{}
    let _dd2 = call axion_drop_Named _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = field held h  ; Δ{}
    let _t1 = field nm p  ; Δ{}
    let _t1 = field nm p  ; Δ{}
    ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
    ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
    ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
    ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
    ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
    ret $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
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
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Act _dd1  ; Δ{}
    ret call axion_drop_List$InAct _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Named _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret rtcall axion_strcat "anon" ""  ; Δ{} · makes String
    ret rtcall axion_strcat "anon" ""  ; Δ{} · makes String
    ret rtcall axion_strcat "s2" ""  ; Δ{} · makes String
    ret rtcall axion_strcat "s5" ""  ; Δ{} · makes String
    ret rtcall axion_strcat _t1 "!"  ; Δ{} · makes String
    ret x  ; Δ{}
    ret y  ; Δ{}
   --> axionc/tests/fixtures/mixed_borrow_tails.axi:13:11
   |
   |           ^ this is `foldr` with a function of the element and the rest's result
  ; Δ{a0 rest}
  ; Δ{acts w}
  ; Δ{rest x}
  ; Δ{rest}
  ; Δ{rs w}
  ; Δ{w}
  ; Δ{w}
  ; Δ{w}
  ; Δ{w}
  ; Δ{w}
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
  = help: `foldr (\x r -> …) … xs` reads (or consumes) the list the same way, natively too
  drop _t17 : String
  drop _t20 : String
  drop _t22 : String
  drop _t23 : String
  drop _t24 : String
  drop _t25 : String
  drop _t26 : String
  drop h : Hold
  drop l : List$Act
  drop l : List$InAct
  drop s : String
  drop s : String
  drop w : W skip{1}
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
  let _d1000000 = call length l  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _rcl2000000 = rtcall axion_strcat s "!"  ; Δ{} · makes String
  let _rcl2000005 = rtcall axion_strcat s "!"  ; Δ{} · makes String
  let _t0 = < x y  ; Δ{}
  let _t0 = == x 2  ; Δ{}
  let _t0 = == x 6  ; Δ{}
  let _t0 = == x 6  ; Δ{}
  let _t0 = > x 0  ; Δ{}
  let _t0 = call le$Int x y  ; Δ{}
  let _t0 = con Move 3 9  ; Δ{} · makes Act
  let _t0 = field held h  ; Δ{}
  let _t0 = field held h  ; Δ{}
  let _t0 = field nn r  ; Δ{}
  let _t0 = field nn r  ; Δ{}
  let _t0 = mod x 2  ; Δ{}
  let _t0 = mod x 2  ; Δ{}
  let _t1 = > _t0 2  ; Δ{}
  let _t1 = > _t0 2  ; Δ{}
  let _t1 = con Do _t0  ; Δ{_t0} · moves{_t0} · makes InAct
  let _t1 = field nm _t0  ; Δ{}
  let _t1 = field nm _t0  ; Δ{}
  let _t10 = con Cons _t8 _t9  ; Δ{_t1 _t3 _t5 _t6 _t8 _t9} · moves{_t8 _t9} · makes List$InAct
  let _t11 = con Cons _t6 _t10  ; Δ{_t1 _t10 _t3 _t5 _t6} · moves{_t10 _t6} · makes List$InAct
  let _t12 = con Cons _t5 _t11  ; Δ{_t1 _t11 _t3 _t5} · moves{_t11 _t5} · makes List$InAct
  let _t13 = con Cons _t3 _t12  ; Δ{_t1 _t12 _t3} · moves{_t12 _t3} · makes List$InAct
  let _t14 = con Nil  ; Δ{l} · makes List$Int
  let _t15 = con W 2 _t14  ; Δ{_t14 l} · moves{_t14} · makes W
  let _t16 = field wn w  ; Δ{l w}
  let _t17 = showInt _t16  ; Δ{l w} · makes String
  let _t18 = field wl w  ; Δ{_t17 l w}
  let _t19 = call length _t18  ; Δ{_t17 l w}
  let _t2 = call useHold$own0 h  ; Δ{}
  let _t2 = call useHold$own0 h  ; Δ{}
  let _t2 = call useHold$own0 h  ; Δ{}
  let _t2 = con Key 4 0  ; Δ{_t1} · makes Act
  let _t2 = con Nil  ; Δ{} · makes List$Act
  let _t2 = con Nil  ; Δ{} · makes List$Act
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t20 = showInt _t19  ; Δ{_t17 l w} · makes String
  let _t21 = call length l  ; Δ{_t17 _t20 l w}
  let _t22 = showInt _t21  ; Δ{_t17 _t20 w} · makes String
  let _t23 = rtcall axion_strcat " " _t22  ; Δ{_t17 _t20 _t22 w} · makes String
  let _t24 = rtcall axion_strcat _t20 _t23  ; Δ{_t17 _t20 _t23 w} · makes String
  let _t25 = rtcall axion_strcat " " _t24  ; Δ{_t17 _t24 w} · makes String
  let _t26 = rtcall axion_strcat _t17 _t25  ; Δ{_t17 _t25 w} · makes String
  let _t27 = putStrLn _t26  ; Δ{_t26 w}
  let _t3 = con Cons v _t2  ; Δ{_t2} · moves{_t2} · makes List$Act
  let _t3 = con Cons v _t2  ; Δ{_t2} · moves{_t2} · makes List$Act
  let _t3 = con Do _t2  ; Δ{_t1 _t2} · moves{_t2} · makes InAct
  let _t3 = field hk h  ; Δ{}
  let _t3 = field hk h  ; Δ{}
  let _t4 = con Leave  ; Δ{_t1 _t3} · makes Act
  let _t5 = con Do _t4  ; Δ{_t1 _t3 _t4} · moves{_t4} · makes InAct
  let _t6 = con Quit  ; Δ{_t1 _t3 _t5} · makes InAct
  let _t7 = con Move 1 2  ; Δ{_t1 _t3 _t5 _t6} · makes Act
  let _t8 = con Do _t7  ; Δ{_t1 _t3 _t5 _t6 _t7} · moves{_t7} · makes InAct
  let _t9 = con Nil  ; Δ{_t1 _t3 _t5 _t6 _t8} · makes List$InAct
  let l = con Cons _t1 _t13  ; Δ{_t1 _t13} · moves{_t1 _t13} · makes List$InAct
  let s = if _t1 then
  let s = if _t1 then
  let v = case _t0 of
  let v = case _t0 of
  let v = if _t0 then
  let v = if _t0 then
  let v = if _t0 then
  let v = if _t0 then
  let w = call go l _t15  ; Δ{_t15 l} · moves{_t15} · makes W
  ret + _t2 _t3  ; Δ{}
  ret + _t2 _t3  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
  ret _rcl2000005  ; Δ{_rcl2000005} · moves{_rcl2000005}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_Named _dd0  ; Δ{}
  ret call eatActs$own0 _t3  ; Δ{_t3} · moves{_t3}
  ret call eatActs$own0 _t3  ; Δ{_t3} · moves{_t3}
  ret call length l  ; Δ{}
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t27 of
  ret case a of
  ret case rs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret field nm eta$1  ; Δ{}
  ret field nm r  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret v  ; Δ{}
13 | sink xs = case xs of
axion_drop_Array _p  =
axion_drop_Hold _p  =
axion_drop_InAct _p  =
axion_drop_List _p  =
axion_drop_List$Act _p  =
axion_drop_List$InAct _p  =
axion_drop_List$Int _p  =
axion_drop_List$Named _p  =
axion_drop_List$String _p  =
axion_drop_Named _p  =
axion_drop_W _p  =
eatActs l  =
eatActs$own0 l  =
fieldOrFresh h x  =
fieldOrLit p x  =
getName r  =
getterOrFresh p h x  =
getterOrFresh$own0 p h x  =
go xs w  =
go2 xs n  =
hint[AX0927]: `sink` walks its list as the prelude's `foldr` does
hoflam10 eta$1  =
keepName rs  =
label r  =
label$own0 r  =
le$Int x y  =
length xs  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
min$Int x y  =
paramOrFresh a0 x  =
paramOrFresh$own0 a0 x  =
peek xs  =
peek$own0 xs  =
sink xs  =
use a w  =
useHold h  =
useHold$own0 h  =




































                              drop _t96 : String
                              let _d1000000 = putStrLn _t96  ; Δ{_t85 _t96}
                              let _t95 = call score$own0 s  ; Δ{_t85 s} · moves{s}
                              let _t96 = showInt _t95  ; Δ{_t85} · makes String
                              ret _d1000000  ; Δ{_t85}
                            _ ->
                          drop _t85 : S skip{0 1}
                          drop _t88 : String
                          drop _t91 : String
                          drop _t92 : String
                          drop _t93 : String
                          let _t85 = update s { n = 2}  ; Δ{s} · makes heap
                          let _t86 = call closed _t85 2  ; Δ{_t85 s} · makes S
                          let _t87 = call score$own0 _t86  ; Δ{_t85 _t86 s} · moves{_t86}
                          let _t88 = showInt _t87  ; Δ{_t85 s} · makes String
                          let _t89 = call closed s 2  ; Δ{_t85 _t88 s} · makes S
                          let _t90 = call score$own0 _t89  ; Δ{_t85 _t88 _t89 s} · moves{_t89}
                          let _t91 = showInt _t90  ; Δ{_t85 _t88 s} · makes String
                          let _t92 = rtcall axion_strcat " " _t91  ; Δ{_t85 _t88 _t91 s} · makes String
                          let _t93 = rtcall axion_strcat _t88 _t92  ; Δ{_t85 _t88 _t92 s} · makes String
                          let _t94 = putStrLn _t93  ; Δ{_t85 _t93 s}
                          ret case _t94 of
                        _ ->
                      drop _t77 : String
                      drop _t81 : String
                      drop _t82 : String
                      drop _t83 : String
                      let _t74 = call mk 2  ; Δ{s} · makes S
                      let _t75 = call zoom _t74  ; Δ{_t74 s} · moves{_t74} · makes S
                      let _t76 = call score$own0 _t75  ; Δ{_t75 s} · moves{_t75}
                      let _t77 = showInt _t76  ; Δ{s} · makes String
                      let _t78 = call mk 0  ; Δ{_t77 s} · makes S
                      let _t79 = call zoom _t78  ; Δ{_t77 _t78 s} · moves{_t78} · makes S
                      let _t80 = call score$own0 _t79  ; Δ{_t77 _t79 s} · moves{_t79}
                      let _t81 = showInt _t80  ; Δ{_t77 s} · makes String
                      let _t82 = rtcall axion_strcat " " _t81  ; Δ{_t77 _t81 s} · makes String
                      let _t83 = rtcall axion_strcat _t77 _t82  ; Δ{_t77 _t82 s} · makes String
                      let _t84 = putStrLn _t83  ; Δ{_t83 s}
                      ret case _t84 of
                    _ ->
                  drop _t66 : String
                  drop _t70 : String
                  drop _t71 : String
                  drop _t72 : String
                  let _t63 = 1  ; Δ{s}
                  let _t64 = call chained s _t63  ; Δ{s} · makes S
                  let _t65 = call score$own0 _t64  ; Δ{_t64 s} · moves{_t64}
                  let _t66 = showInt _t65  ; Δ{s} · makes String
                  let _t67 = 0  ; Δ{_t66 s}
                  let _t68 = call chained s _t67  ; Δ{_t66 s} · makes S
                  let _t69 = call score$own0 _t68  ; Δ{_t66 _t68 s} · moves{_t68}
                  let _t70 = showInt _t69  ; Δ{_t66 s} · makes String
                  let _t71 = rtcall axion_strcat " " _t70  ; Δ{_t66 _t70 s} · makes String
                  let _t72 = rtcall axion_strcat _t66 _t71  ; Δ{_t66 _t71 s} · makes String
                  let _t73 = putStrLn _t72  ; Δ{_t72 s}
                  ret case _t73 of
                _ ->
              drop _t55 : String
              drop _t59 : String
              drop _t60 : String
              drop _t61 : String
              let _t52 = 1  ; Δ{s}
              let _t53 = call withEffect s _t52  ; Δ{s} · makes S
              let _t54 = call score$own0 _t53  ; Δ{_t53 s} · moves{_t53}
              let _t55 = showInt _t54  ; Δ{s} · makes String
              let _t56 = 0  ; Δ{_t55 s}
              let _t57 = call withEffect s _t56  ; Δ{_t55 s} · makes S
              let _t58 = call score$own0 _t57  ; Δ{_t55 _t57 s} · moves{_t57}
              let _t59 = showInt _t58  ; Δ{_t55 s} · makes String
              let _t60 = rtcall axion_strcat " " _t59  ; Δ{_t55 _t59 s} · makes String
              let _t61 = rtcall axion_strcat _t55 _t60  ; Δ{_t55 _t60 s} · makes String
              let _t62 = putStrLn _t61  ; Δ{_t61 s}
              ret case _t62 of
            _ ->
          drop _t50 : String
          let _t33 = con Inc  ; Δ{s} · makes Op
          let _t34 = con Push 4  ; Δ{_t33 s} · makes Op
          let _t35 = con Rename "xyz"  ; Δ{_t33 _t34 s} · makes Op
          let _t36 = con Keep  ; Δ{_t33 _t34 _t35 s} · makes Op
          let _t37 = con Dec  ; Δ{_t33 _t34 _t35 _t36 s} · makes Op
          let _t38 = con Inc  ; Δ{_t33 _t34 _t35 _t36 _t37 s} · makes Op
          let _t39 = con Push 5  ; Δ{_t33 _t34 _t35 _t36 _t37 _t38 s} · makes Op
          let _t40 = con Nil  ; Δ{_t33 _t34 _t35 _t36 _t37 _t38 _t39 s} · makes List$Op
          let _t41 = con Cons _t39 _t40  ; Δ{_t33 _t34 _t35 _t36 _t37 _t38 _t39 _t40 s} · moves{_t39 _t40} · makes List$Op
          let _t42 = con Cons _t38 _t41  ; Δ{_t33 _t34 _t35 _t36 _t37 _t38 _t41 s} · moves{_t38 _t41} · makes List$Op
          let _t43 = con Cons _t37 _t42  ; Δ{_t33 _t34 _t35 _t36 _t37 _t42 s} · moves{_t37 _t42} · makes List$Op
          let _t44 = con Cons _t36 _t43  ; Δ{_t33 _t34 _t35 _t36 _t43 s} · moves{_t36 _t43} · makes List$Op
          let _t45 = con Cons _t35 _t44  ; Δ{_t33 _t34 _t35 _t44 s} · moves{_t35 _t44} · makes List$Op
          let _t46 = con Cons _t34 _t45  ; Δ{_t33 _t34 _t45 s} · moves{_t34 _t45} · makes List$Op
          let _t47 = con Cons _t33 _t46  ; Δ{_t33 _t46 s} · moves{_t33 _t46} · makes List$Op
          let _t48 = call run$own1 s _t47  ; Δ{_t47 s} · moves{_t47} · makes S
          let _t49 = call score$own0 _t48  ; Δ{_t48 s} · moves{_t48}
          let _t50 = showInt _t49  ; Δ{s} · makes String
          let _t51 = putStrLn _t50  ; Δ{_t50 s}
          ret case _t51 of
        _ ->
        drop s2 : S skip{0 1}
        drop s2 : S skip{0 1}
        drop s2 : S skip{0}
        let _rcl2000002 = update s2 { label = "two"}  ; Δ{s2} · makes heap
        let _rcl2000003 = update s2 { xs = _t6}  ; Δ{_t6 s2} · moves{_t6} · makes heap
        let _rcl2000008 = update s2 { n = 7}  ; Δ{s2} · makes heap
        let _t1 = call filter$$hoflamcap0 _cap0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        let _t5 = field xs s2  ; Δ{s2}
        let _t6 = con Cons k _t5  ; Δ{s2} · makes List$Int
        ret _rcl2000002  ; Δ{_rcl2000002 s2} · moves{_rcl2000002}
        ret _rcl2000003  ; Δ{_rcl2000003 s2} · moves{_rcl2000003}
        ret _rcl2000008  ; Δ{_rcl2000008 s2} · moves{_rcl2000008}
        ret call filter$$hoflamcap0 _cap0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$Int
      _ ->
      drop _t16 : String
      drop _t19 : String
      drop _t22 : String
      drop _t25 : String
      drop _t26 : String
      drop _t27 : String
      drop _t28 : String
      drop _t29 : String
      drop _t30 : String
      drop _t31 : String
      drop op
      drop op
      drop op
      drop op
      drop op
      drop op
      drop op
      drop op
      drop op
      drop op
      drop ops
      drop ops
      drop ops
      drop ops
      drop s : S
      drop s : S
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0 1}
      drop s2 : S skip{0}
      drop s2 : S skip{0}
      drop s2 : S skip{0}
      drop s2 : S skip{0}
      drop t : String
      drop t : String
      drop xs
      drop xs
      else
      else
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let $aliascopy0 = call axion_copy_S s  ; Δ{} · makes S
      let $borrowcopy0 = rtcall axion_strcat t ""  ; Δ{s2 t} · makes String
      let $borrowcopy0 = rtcall axion_strcat t ""  ; Δ{s2 t} · makes String
      let $borrowcopy0 = rtcall axion_strcat t ""  ; Δ{s2} · makes String
      let $borrowcopy0 = rtcall axion_strcat t ""  ; Δ{s2} · makes String
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _rcl2000001 = update s2 { n = 100}  ; Δ{s2} · makes heap
      let _rcl2000004 = update s2 { n = _t3}  ; Δ{s2} · makes heap
      let _rcl2000005 = update s2 { n = _t5}  ; Δ{s2} · makes heap
      let _rcl2000006 = update s2 { xs = _t7}  ; Δ{_t7 s2} · moves{_t7} · makes heap
      let _rcl2000007 = update s2 { label = $borrowcopy0}  ; Δ{$borrowcopy0 s2} · moves{$borrowcopy0} · makes heap
      let _rcl2000012 = update s2 { n = _t3}  ; Δ{s2} · makes heap
      let _rcl2000013 = update s2 { n = _t5}  ; Δ{s2} · makes heap
      let _rcl2000014 = update s2 { xs = _t7}  ; Δ{_t7 s2} · moves{_t7} · makes heap
      let _rcl2000015 = update s2 { label = $borrowcopy0}  ; Δ{$borrowcopy0 s2} · moves{$borrowcopy0} · makes heap
      let _rcl2000016 = update s2 { n = _t3}  ; Δ{s2} · makes heap
      let _rcl2000017 = update s2 { n = _t5}  ; Δ{s2} · makes heap
      let _rcl2000018 = update s2 { xs = _t7}  ; Δ{_t7 s2} · moves{_t7} · makes heap
      let _rcl2000019 = update s2 { label = $borrowcopy0}  ; Δ{$borrowcopy0 s2} · moves{$borrowcopy0} · makes heap
      let _rcl2000020 = update s2 { n = _t3}  ; Δ{s2} · makes heap
      let _rcl2000021 = update s2 { n = _t5}  ; Δ{s2} · makes heap
      let _rcl2000022 = update s2 { xs = _t7}  ; Δ{_t7 s2} · moves{_t7} · makes heap
      let _rcl2000023 = update s2 { label = $borrowcopy0}  ; Δ{$borrowcopy0 s2} · moves{$borrowcopy0} · makes heap
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{y ys}
      let _t0 = call step s o  ; Δ{} · makes S
      let _t0 = call step$own0 s o  ; Δ{} · makes S
      let _t0 = call step$own0_1 s o  ; Δ{o rest} · moves{o} · makes S
      let _t0 = call step$own1 s o  ; Δ{o rest} · moves{o} · makes S
      let _t0 = call sumL t  ; Δ{}
      let _t14 = call manyBranches s 0  ; Δ{s} · makes S
      let _t15 = call score$own0 _t14  ; Δ{_t14 s} · moves{_t14}
      let _t16 = showInt _t15  ; Δ{s} · makes String
      let _t17 = call manyBranches s 1  ; Δ{_t16 s} · makes S
      let _t18 = call score$own0 _t17  ; Δ{_t16 _t17 s} · moves{_t17}
      let _t19 = showInt _t18  ; Δ{_t16 s} · makes String
      let _t2 = field n s2  ; Δ{s2}
      let _t2 = field n s2  ; Δ{s2}
      let _t2 = field n s2  ; Δ{s2}
      let _t2 = field n s2  ; Δ{s2}
      let _t20 = call manyBranches s 2  ; Δ{_t16 _t19 s} · makes S
      let _t21 = call score$own0 _t20  ; Δ{_t16 _t19 _t20 s} · moves{_t20}
      let _t22 = showInt _t21  ; Δ{_t16 _t19 s} · makes String
      let _t23 = call manyBranches s 5  ; Δ{_t16 _t19 _t22 s} · makes S
      let _t24 = call score$own0 _t23  ; Δ{_t16 _t19 _t22 _t23 s} · moves{_t23}
      let _t25 = showInt _t24  ; Δ{_t16 _t19 _t22 s} · makes String
      let _t26 = rtcall axion_strcat " " _t25  ; Δ{_t16 _t19 _t22 _t25 s} · makes String
      let _t27 = rtcall axion_strcat _t22 _t26  ; Δ{_t16 _t19 _t22 _t26 s} · makes String
      let _t28 = rtcall axion_strcat " " _t27  ; Δ{_t16 _t19 _t27 s} · makes String
      let _t29 = rtcall axion_strcat _t19 _t28  ; Δ{_t16 _t19 _t28 s} · makes String
      let _t3 = + _t2 1  ; Δ{s2}
      let _t3 = + _t2 1  ; Δ{s2}
      let _t3 = + _t2 1  ; Δ{s2}
      let _t3 = + _t2 1  ; Δ{s2}
      let _t30 = rtcall axion_strcat " " _t29  ; Δ{_t16 _t29 s} · makes String
      let _t31 = rtcall axion_strcat _t16 _t30  ; Δ{_t16 _t30 s} · makes String
      let _t32 = putStrLn _t31  ; Δ{_t31 s}
      let _t4 = == k 2  ; Δ{s2}
      let _t4 = field n s2  ; Δ{s2}
      let _t4 = field n s2  ; Δ{s2}
      let _t4 = field n s2  ; Δ{s2}
      let _t4 = field n s2  ; Δ{s2}
      let _t5 = - _t4 1  ; Δ{s2}
      let _t5 = - _t4 1  ; Δ{s2}
      let _t5 = - _t4 1  ; Δ{s2}
      let _t5 = - _t4 1  ; Δ{s2}
      let _t6 = field xs s2  ; Δ{s2}
      let _t6 = field xs s2  ; Δ{s2}
      let _t6 = field xs s2  ; Δ{s2}
      let _t6 = field xs s2  ; Δ{s2}
      let _t7 = con Cons v _t6  ; Δ{s2} · makes List$Int
      let _t7 = con Cons v _t6  ; Δ{s2} · makes List$Int
      let _t7 = con Cons v _t6  ; Δ{s2} · makes List$Int
      let _t7 = con Cons v _t6  ; Δ{s2} · makes List$Int
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret + h _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _rcl2000001  ; Δ{_rcl2000001 s2} · moves{_rcl2000001}
      ret _rcl2000004  ; Δ{_rcl2000004 s2} · moves{_rcl2000004}
      ret _rcl2000005  ; Δ{_rcl2000005 s2} · moves{_rcl2000005}
      ret _rcl2000006  ; Δ{_rcl2000006 s2} · moves{_rcl2000006}
      ret _rcl2000007  ; Δ{_rcl2000007 s2} · moves{_rcl2000007}
      ret _rcl2000012  ; Δ{_rcl2000012 s2} · moves{_rcl2000012}
      ret _rcl2000013  ; Δ{_rcl2000013 s2} · moves{_rcl2000013}
      ret _rcl2000014  ; Δ{_rcl2000014 s2} · moves{_rcl2000014}
      ret _rcl2000015  ; Δ{_rcl2000015 s2} · moves{_rcl2000015}
      ret _rcl2000016  ; Δ{_rcl2000016 s2} · moves{_rcl2000016}
      ret _rcl2000017  ; Δ{_rcl2000017 s2} · moves{_rcl2000017}
      ret _rcl2000018  ; Δ{_rcl2000018 s2} · moves{_rcl2000018}
      ret _rcl2000019  ; Δ{_rcl2000019 s2} · moves{_rcl2000019}
      ret _rcl2000020  ; Δ{_rcl2000020 s2} · moves{_rcl2000020}
      ret _rcl2000021  ; Δ{_rcl2000021 s2} · moves{_rcl2000021}
      ret _rcl2000022  ; Δ{_rcl2000022 s2} · moves{_rcl2000022}
      ret _rcl2000023  ; Δ{_rcl2000023 s2} · moves{_rcl2000023}
      ret call run$own0 _t0 rest  ; Δ{_t0} · moves{_t0} · makes S
      ret call run$own0 _t0 rest  ; Δ{_t0} · moves{_t0} · makes S
      ret call run$own0_1 _t0 rest  ; Δ{_t0 rest} · moves{_t0 rest} · makes S
      ret call run$own0_1 _t0 rest  ; Δ{_t0 rest} · moves{_t0 rest} · makes S
      ret case _t32 of
      ret con Nil  ; Δ{} · makes List$Int
      ret d  ; Δ{}
      ret if _t0 then
      ret if _t4 then
      ret s2  ; Δ{s2} · moves{s2}
      ret s2  ; Δ{s2} · moves{s2}
      ret s2  ; Δ{s2} · moves{s2}
      ret s2  ; Δ{s2} · moves{s2}
      ret y  ; Δ{}
    Cons h t ->
    Cons o rest ->
    Cons o rest ->
    Cons o rest ->
    Cons o rest ->
    Cons y _ ->
    Cons y ys ->
    Dec ->
    Dec ->
    Dec ->
    Dec ->
    Inc ->
    Inc ->
    Inc ->
    Inc ->
    Keep ->
    Keep ->
    Keep ->
    Keep ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Push v ->
    Push v ->
    Push v ->
    Push v ->
    Rename t ->
    Rename t ->
    Rename t ->
    Rename t ->
    _ ->
    drop s : S
    drop s : S
    drop s2 : S skip{0 1}
    drop s2 : S skip{0 1}
    drop s3 : S skip{0 1}
    else
    else
    let $updfield1 = field label s  ; Δ{_t6}
    let $updfield1 = field xs s  ; Δ{}
    let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
    let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{_t6} · makes String
    let $updfield2 = field label s  ; Δ{$updfield1c0}
    let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = == _tag 3  ; Δ{}
    let _dd2 = call axion_drop_Op _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = update s2 { n = 1}  ; Δ{s2} · makes heap
    let _rcl2000009 = update s3 { n = 2 xs = _t1}  ; Δ{_t1 s2 s3} · moves{_t1} · makes heap
    let _rcl2000010 = update s { xs = _t6 label = $updfield1c0}  ; Δ{$updfield1c0 _t6} · moves{$updfield1c0 _t6} · makes heap
    let _rcl2000011 = update s { n = k label = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
    let _t0 = ffi getpid [->i32]  ; Δ{s2}
    let _t0 = field xs s3  ; Δ{s2 s3}
    let _t1 = con Cons 3 _t0  ; Δ{s2 s3} · makes List$Int
    let _t2 = field n s  ; Δ{}
    let _t3 = == k 1  ; Δ{s2}
    let _t3 = field n s  ; Δ{}
    let _t4 = field xs s  ; Δ{}
    let _t4 = update s2 { n = 0}  ; Δ{s2} · makes heap
    let _t5 = call without _t3 _t4  ; Δ{} · makes List$Int
    let _t5 = field xs s2  ; Δ{_t4 s2}
    let _t6 = call headOr 0 _t5  ; Δ{_t4 s2}
    let _t6 = con Cons _t2 _t5  ; Δ{_t5} · moves{_t5} · makes List$Int
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret _rcl2000000  ; Δ{_rcl2000000 s2} · moves{_rcl2000000}
    ret _rcl2000009  ; Δ{_rcl2000009 s2 s3} · moves{_rcl2000009}
    ret _rcl2000010  ; Δ{_rcl2000010} · moves{_rcl2000010}
    ret _rcl2000011  ; Δ{_rcl2000011} · moves{_rcl2000011}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Op _dd1  ; Δ{}
    ret call setN _t4 _t6  ; Δ{_t4 s2} · moves{_t4} · makes S
    ret case _t0 of
    ret if _dd2 then
    ret if _t3 then
    ret s  ; Δ{}
    ret s  ; Δ{}
    ret s2  ; Δ{s2} · moves{s2}
    ret s2  ; Δ{s2} · moves{s2}
    ret s2  ; Δ{s2} · moves{s2}
    ret s2  ; Δ{s2} · moves{s2}
    ret s3  ; Δ{s2 s3} · moves{s3}
   --> axionc/tests/fixtures/record_cond_update.axi:20:10
   --> axionc/tests/fixtures/record_cond_update.axi:35:3
   --> axionc/tests/fixtures/record_cond_update.axi:87:13
   |
   |
   |
   |             ^ this is `foldl` with a function of the accumulator and the element
   |          ^ this is `sum`
   |   ^ `case k of 0 -> …; …; _ -> …`
  ; Δ{_t85 s}
  ; Δ{s2 s3}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s2}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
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
  = help: `foldl (\acc o -> …) … ops` reads (or consumes) the list the same way, natively too
  = help: `sum l` reads (or consumes) the list the same way, natively too
  = help: a `case` on integer literals names each value once and is checked for repeats
  drop _t10 : String
  drop _t11 : String
  drop _t12 : String
  drop _t6 : String
  drop s : S
  drop s : S
  drop s : S
  drop s2 : S skip{0}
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
  let $aliascopy1 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $embedfield0 = field xs s  ; Δ{}
  let $updfield1 = field label s  ; Δ{_t1}
  let $updfield1 = field label s  ; Δ{_t1}
  let $updfield1 = field xs s  ; Δ{}
  let $updfield1 = field xs s  ; Δ{}
  let $updfield1 = field xs s  ; Δ{}
  let $updfield1 = field xs s  ; Δ{}
  let $updfield1 = field xs s  ; Δ{}
  let $updfield1 = field xs s  ; Δ{}
  let $updfield1 = field xs s  ; Δ{}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{_t1} · makes String
  let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{_t1} · makes String
  let $updfield2 = field label s  ; Δ{$updfield1c0}
  let $updfield2 = field label s  ; Δ{$updfield1c0}
  let $updfield2 = field label s  ; Δ{$updfield1c0}
  let $updfield2 = field label s  ; Δ{$updfield1c0}
  let $updfield2 = field label s  ; Δ{$updfield1c0}
  let $updfield2 = field label s  ; Δ{$updfield1c0}
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$Int l  ; Δ{} · makes List$Int
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field n s  ; Δ{}
  let _t0 = field n s  ; Δ{}
  let _t0 = field n s  ; Δ{}
  let _t0 = field n s  ; Δ{}
  let _t0 = field n s  ; Δ{}
  let _t0 = field n s  ; Δ{}
  let _t0 = field n s  ; Δ{}
  let _t0 = field xs s  ; Δ{}
  let _t0 = field xs s  ; Δ{}
  let _t0 = field xs s  ; Δ{}
  let _t1 = + _t0 0  ; Δ{}
  let _t1 = + _t0 0  ; Δ{}
  let _t1 = + _t0 0  ; Δ{}
  let _t1 = + _t0 0  ; Δ{}
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == k _t0  ; Δ{}
  let _t1 = call sumL _t0  ; Δ{}
  let _t1 = call sumL _t0  ; Δ{}
  let _t1 = call without w _t0  ; Δ{} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons 9 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = showInt _t9  ; Δ{_t6 s} · makes String
  let _t11 = rtcall axion_strcat " " _t10  ; Δ{_t10 _t6 s} · makes String
  let _t12 = rtcall axion_strcat _t6 _t11  ; Δ{_t11 _t6 s} · makes String
  let _t13 = putStrLn _t12  ; Δ{_t12 s}
  let _t2 = * _t1 100  ; Δ{}
  let _t2 = * _t1 100  ; Δ{}
  let _t2 = == k 0  ; Δ{s2}
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = field n s2  ; Δ{s2}
  let _t3 = 1  ; Δ{s}
  let _t3 = == _t2 w  ; Δ{s2}
  let _t3 = field label s  ; Δ{}
  let _t3 = field label s  ; Δ{}
  let _t4 = call oneBranch s _t3  ; Δ{s} · makes S
  let _t4 = rtcall axion_str_len _t3  ; Δ{}
  let _t4 = rtcall axion_str_len _t3  ; Δ{}
  let _t5 = * _t4 10  ; Δ{}
  let _t5 = * _t4 10  ; Δ{}
  let _t5 = call score$own0 _t4  ; Δ{_t4 s} · moves{_t4}
  let _t6 = + _t2 _t5  ; Δ{}
  let _t6 = + _t2 _t5  ; Δ{}
  let _t6 = showInt _t5  ; Δ{s} · makes String
  let _t7 = 0  ; Δ{_t6 s}
  let _t7 = field n s  ; Δ{}
  let _t7 = field n s  ; Δ{}
  let _t8 = call oneBranch s _t7  ; Δ{_t6 s} · makes S
  let _t9 = call score$own0 _t8  ; Δ{_t6 _t8 s} · moves{_t8}
  let s = record S { xs = _t2 label = "ab" n = 0}  ; Δ{_t2} · moves{_t2} · makes S
  let s2 = update s { label = "e" xs = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  let s2 = update s { n = 1 label = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let s2 = update s { n = _t1 label = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let s2 = update s { n = _t1 label = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let s2 = update s { n = _t1 label = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let s2 = update s { n = _t1 label = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let s2 = update s { n = _t1 label = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let s2 = update s { xs = _t1 label = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
  let s2 = update s { xs = _t1 label = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
  let s3 = update s2 { label = "c"}  ; Δ{s2} · makes heap
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret + _t6 _t7  ; Δ{}
  ret + _t6 _t7  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == x y  ; Δ{}
  ret call /=$Int y x  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call filter$$hoflamcap0 x _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret case _t13 of
  ret case l of
  ret case l of
  ret case op of
  ret case op of
  ret case op of
  ret case op of
  ret case ops of
  ret case ops of
  ret case ops of
  ret case ops of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t3 then
  ret if c then
  ret if c then
  ret if c then
  ret record S { xs = _t2 label = "ab" n = k}  ; Δ{_t2} · moves{_t2} · makes S
  ret rtcall axion_array_free _p  ; Δ{}
/=$Int x y  =
20 | sumL l = case l of
35 |   if k == 0 then s2
87 | run s ops = case ops of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$Op _p  =
axion_drop_Op _p  =
axion_drop_S _p  =
axion_drop_S_skip_0 _p  =
axion_drop_S_skip_0_2 _p  =
chained s c  =
closed s w  =
copy~$List$Int x  =
eq$Int x y  =
filter$$hoflamcap0 _cap0 xs  =
headOr d l  =
hint[AX0926]: this `if` chain tests `k` against 3 integers: it is a `case`
hint[AX0927]: `run` walks its list as the prelude's `foldl` does
hint[AX0927]: `sumL` walks its list as the prelude's `sum` does
hoflamcap0 x y  =
main  =
manyBranches s k  =
mk k  =
oneBranch s c  =
run s ops  =
run$own0 s ops  =
run$own0_1 s ops  =
run$own1 s ops  =
score s  =
score$own0 s  =
setN s k  =
step s op  =
step$own0 s op  =
step$own0_1 s op  =
step$own1 s op  =
sumL l  =
withEffect s c  =
without x l  =
zoom s  =

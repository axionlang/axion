






















                                      drop _t87 : String
                                      drop _t89 : String
                                      drop _t90 : String
                                      drop _t91 : String
                                      let _d1000000 = putStrLn _t91  ; Δ{_t91}
                                      let _t86 = call mk  ; Δ{} · makes W
                                      let _t87 = call d4 9 _t86  ; Δ{_t86} · moves{_t86} · makes String
                                      let _t88 = call mk  ; Δ{_t87} · makes W
                                      let _t89 = call d4 1 _t88  ; Δ{_t87 _t88} · moves{_t88} · makes String
                                      let _t90 = rtcall axion_strcat " " _t89  ; Δ{_t87 _t89} · makes String
                                      let _t91 = rtcall axion_strcat _t87 _t90  ; Δ{_t87 _t90} · makes String
                                      ret _d1000000  ; Δ{}
                                    _ ->
                                  drop _t74 : String
                                  drop _t77 : String
                                  drop _t80 : String
                                  drop _t81 : String
                                  drop _t82 : String
                                  drop _t83 : String
                                  drop _t84 : String
                                  let _t72 = call mk  ; Δ{} · makes W
                                  let _t73 = call d3 0 _t72  ; Δ{_t72} · moves{_t72} · makes W
                                  let _t74 = call shw$own0 _t73  ; Δ{_t73} · moves{_t73} · makes String
                                  let _t75 = call mk  ; Δ{_t74} · makes W
                                  let _t76 = call d3 1 _t75  ; Δ{_t74 _t75} · moves{_t75} · makes W
                                  let _t77 = call shw$own0 _t76  ; Δ{_t74 _t76} · moves{_t76} · makes String
                                  let _t78 = call mk  ; Δ{_t74 _t77} · makes W
                                  let _t79 = call d3 4 _t78  ; Δ{_t74 _t77 _t78} · moves{_t78} · makes W
                                  let _t80 = call shw$own0 _t79  ; Δ{_t74 _t77 _t79} · moves{_t79} · makes String
                                  let _t81 = rtcall axion_strcat " " _t80  ; Δ{_t74 _t77 _t80} · makes String
                                  let _t82 = rtcall axion_strcat _t77 _t81  ; Δ{_t74 _t77 _t81} · makes String
                                  let _t83 = rtcall axion_strcat " " _t82  ; Δ{_t74 _t82} · makes String
                                  let _t84 = rtcall axion_strcat _t74 _t83  ; Δ{_t74 _t83} · makes String
                                  let _t85 = putStrLn _t84  ; Δ{_t84}
                                  ret case _t85 of
                                _ ->
                              drop _t65 : String
                              drop _t68 : String
                              drop _t69 : String
                              drop _t70 : String
                              let _t63 = call mk  ; Δ{} · makes W
                              let _t64 = call d2 9 _t63  ; Δ{_t63} · moves{_t63} · makes W
                              let _t65 = call shw$own0 _t64  ; Δ{_t64} · moves{_t64} · makes String
                              let _t66 = call mk  ; Δ{_t65} · makes W
                              let _t67 = call d2 1 _t66  ; Δ{_t65 _t66} · moves{_t66} · makes W
                              let _t68 = call shw$own0 _t67  ; Δ{_t65 _t67} · moves{_t67} · makes String
                              let _t69 = rtcall axion_strcat " " _t68  ; Δ{_t65 _t68} · makes String
                              let _t70 = rtcall axion_strcat _t65 _t69  ; Δ{_t65 _t69} · makes String
                              let _t71 = putStrLn _t70  ; Δ{_t70}
                              ret case _t71 of
                            _ ->
                          drop _t61 : String
                          let _t59 = call mk  ; Δ{} · makes W
                          let _t60 = call st 3 _t59  ; Δ{_t59} · moves{_t59} · makes W
                          let _t61 = call shw$own0 _t60  ; Δ{_t60} · moves{_t60} · makes String
                          let _t62 = putStrLn _t61  ; Δ{_t61}
                          ret case _t62 of
                        _ ->
                      drop _t52 : String
                      drop _t55 : String
                      drop _t56 : String
                      drop _t57 : String
                      let _t50 = call mk  ; Δ{} · makes W
                      let _t51 = call a6 9 _t50  ; Δ{_t50} · moves{_t50} · makes W
                      let _t52 = call shw$own0 _t51  ; Δ{_t51} · moves{_t51} · makes String
                      let _t53 = call mk  ; Δ{_t52} · makes W
                      let _t54 = call a6 1 _t53  ; Δ{_t52 _t53} · moves{_t53} · makes W
                      let _t55 = call shw$own0 _t54  ; Δ{_t52 _t54} · moves{_t54} · makes String
                      let _t56 = rtcall axion_strcat " " _t55  ; Δ{_t52 _t55} · makes String
                      let _t57 = rtcall axion_strcat _t52 _t56  ; Δ{_t52 _t56} · makes String
                      let _t58 = putStrLn _t57  ; Δ{_t57}
                      ret case _t58 of
                    _ ->
                  drop _t43 : String
                  drop _t46 : String
                  drop _t47 : String
                  drop _t48 : String
                  let _t41 = call mk  ; Δ{} · makes W
                  let _t42 = call a5 9 _t41  ; Δ{_t41} · moves{_t41} · makes W
                  let _t43 = call shw$own0 _t42  ; Δ{_t42} · moves{_t42} · makes String
                  let _t44 = call mk  ; Δ{_t43} · makes W
                  let _t45 = call a5 1 _t44  ; Δ{_t43 _t44} · moves{_t44} · makes W
                  let _t46 = call shw$own0 _t45  ; Δ{_t43 _t45} · moves{_t45} · makes String
                  let _t47 = rtcall axion_strcat " " _t46  ; Δ{_t43 _t46} · makes String
                  let _t48 = rtcall axion_strcat _t43 _t47  ; Δ{_t43 _t47} · makes String
                  let _t49 = putStrLn _t48  ; Δ{_t48}
                  ret case _t49 of
                _ ->
                drop h : H skip{0}
                drop h : H skip{0}
                drop s : String
                let $updfield5 = field hq h  ; Δ{h r s}
                let $updfield5c0 = call axion_copy_List$Int $updfield5  ; Δ{h r s} · makes List$Int
                let $updfield6 = field hq h  ; Δ{h r s}
                let $updfield6c0 = call axion_copy_List$Int $updfield6  ; Δ{h r s} · makes List$Int
                let $updfield7 = field hs h  ; Δ{$updfield6c0 h r s}
                let $updfield7c1 = rtcall axion_strcat $updfield7 ""  ; Δ{$updfield6c0 h r s} · makes String
                let _t7 = update h { hp = ps hs = "zero" hq = $updfield5c0}  ; Δ{$updfield5c0 h r s} · moves{$updfield5c0} · makes heap
                let _t8 = update h { hp = ps hs = $updfield7c1 hq = $updfield6c0}  ; Δ{$updfield6c0 $updfield7c1 h r s} · moves{$updfield6c0 $updfield7c1} · makes heap
                let _t9 = rtcall axion_strcat s "!"  ; Δ{_t8 h r s} · makes String
                ret con W _t7 s  ; Δ{_t7 h r s} · moves{_t7 s} · makes W
                ret con W _t8 _t9  ; Δ{_t8 _t9 h r} · moves{_t8 _t9} · makes W
              0 ->
              _ ->
              drop _t29 : String
              drop _t32 : String
              drop _t35 : String
              drop _t36 : String
              drop _t37 : String
              drop _t38 : String
              drop _t39 : String
              drop h : H skip{0}
              drop h : H skip{0}
              drop h : H skip{0}
              drop h : H skip{0}
              drop h : H skip{0}
              drop s : String
              let $updfield1 = field hq h  ; Δ{h r s}
              let $updfield1 = field hq h  ; Δ{h r s}
              let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s} · makes List$Int
              let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s} · makes List$Int
              let $updfield2 = field hq h  ; Δ{h r s}
              let $updfield2 = field hs h  ; Δ{$updfield1c0 h r s}
              let $updfield2c0 = call axion_copy_List$Int $updfield2  ; Δ{h r s} · makes List$Int
              let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 h r s} · makes String
              let $updfield3 = field hq h  ; Δ{h r s}
              let $updfield3 = field hs h  ; Δ{$updfield2c0 h r s}
              let $updfield3c0 = call axion_copy_List$Int $updfield3  ; Δ{h r s} · makes List$Int
              let $updfield3c1 = rtcall axion_strcat $updfield3 ""  ; Δ{$updfield2c0 h r s} · makes String
              let $updfield4 = field hs h  ; Δ{$updfield3c0 h r s}
              let $updfield4c1 = rtcall axion_strcat $updfield4 ""  ; Δ{$updfield3c0 h r s} · makes String
              let _t2 = update h { hp = ps hs = "zero" hq = $updfield1c0}  ; Δ{$updfield1c0 h r s} · moves{$updfield1c0} · makes heap
              let _t27 = call mk  ; Δ{} · makes W
              let _t28 = call a4 9 _t27  ; Δ{_t27} · moves{_t27} · makes W
              let _t29 = call shw$own0 _t28  ; Δ{_t28} · moves{_t28} · makes String
              let _t3 = con Nil  ; Δ{h r s} · makes List$Int
              let _t30 = call mk  ; Δ{_t29} · makes W
              let _t31 = call a4 0 _t30  ; Δ{_t29 _t30} · moves{_t30} · makes W
              let _t32 = call shw$own0 _t31  ; Δ{_t29 _t31} · moves{_t31} · makes String
              let _t33 = call mk  ; Δ{_t29 _t32} · makes W
              let _t34 = call a4 2 _t33  ; Δ{_t29 _t32 _t33} · moves{_t33} · makes W
              let _t35 = call shw$own0 _t34  ; Δ{_t29 _t32 _t34} · moves{_t34} · makes String
              let _t36 = rtcall axion_strcat " " _t35  ; Δ{_t29 _t32 _t35} · makes String
              let _t37 = rtcall axion_strcat _t32 _t36  ; Δ{_t29 _t32 _t36} · makes String
              let _t38 = rtcall axion_strcat " " _t37  ; Δ{_t29 _t37} · makes String
              let _t39 = rtcall axion_strcat _t29 _t38  ; Δ{_t29 _t38} · makes String
              let _t4 = con Cons 9 _t3  ; Δ{_t3 h r s} · moves{_t3} · makes List$Int
              let _t40 = putStrLn _t39  ; Δ{_t39}
              let _t5 = con Cons 9 _t4  ; Δ{_t4 h r s} · moves{_t4} · makes List$Int
              let _t5 = update h { hp = ps hs = $updfield2c1 hq = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 h r s} · moves{$updfield1c0 $updfield2c1} · makes heap
              let _t6 = con H ps _t5 "one" 1  ; Δ{_t5 h r s} · moves{_t5} · makes H
              let _t6 = update h { hp = ps hn = 1 hs = $updfield4c1 hq = $updfield3c0}  ; Δ{$updfield3c0 $updfield4c1 h r s} · moves{$updfield3c0 $updfield4c1} · makes heap
              let _t7 = rtcall axion_strcat s "1"  ; Δ{_t6 h r s} · makes String
              let _t8 = update h { hp = ps hs = $updfield3c1 hq = $updfield2c0}  ; Δ{$updfield2c0 $updfield3c1 h r s} · moves{$updfield2c0 $updfield3c1} · makes heap
              ret case _t40 of
              ret con W _t2 s  ; Δ{_t2 h r s} · moves{_t2 s} · makes W
              ret con W _t5 s  ; Δ{_t5 h r s} · moves{_t5 s} · makes W
              ret con W _t6 _t7  ; Δ{_t6 _t7 h r} · moves{_t6 _t7} · makes W
              ret con W _t6 s  ; Δ{_t6 h r s} · moves{_t6 s} · makes W
              ret con W _t8 s  ; Δ{_t8 h r s} · moves{_t8 s} · makes W
            0 ->
            1 ->
            _ ->
            _ ->
            drop _t3
            drop _t4 : List$Int
            drop _t5 : String
            drop _t6 : String
            drop h : H skip{0}
            drop h : H skip{0}
            drop h : H skip{0}
            drop h : H skip{0}
            drop h2 : H skip{0}
            drop s : String
            drop s : String
            drop s2 : String
            drop t : String
            else
            let $updfield1 = field hq h  ; Δ{h r s t}
            let $updfield1 = field hq h  ; Δ{h r s}
            let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s t} · makes List$Int
            let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s} · makes List$Int
            let $updfield2 = field hq h  ; Δ{h r s t}
            let $updfield2 = field hs h  ; Δ{$updfield1c0 h r s}
            let $updfield2c0 = call axion_copy_List$Int $updfield2  ; Δ{h r s t} · makes List$Int
            let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 h r s} · makes String
            let $updfield3 = field hq h  ; Δ{h r s}
            let $updfield3 = field hs h  ; Δ{$updfield2c0 h r s t}
            let $updfield3c0 = call axion_copy_List$Int $updfield3  ; Δ{h r s} · makes List$Int
            let $updfield3c1 = rtcall axion_strcat $updfield3 ""  ; Δ{$updfield2c0 h r s t} · makes String
            let $updfield4 = field hs h  ; Δ{$updfield3c0 h r s}
            let $updfield4c1 = rtcall axion_strcat $updfield4 ""  ; Δ{$updfield3c0 h r s} · makes String
            let _d1000000 = rtcall axion_strcat s2 _t6  ; Δ{_t6 h h2 r s2} · makes String
            let _rcl2000000 = con W _t3 _t6  ; Δ{_t3 _t6 h r s} · moves{_t3 _t6} · makes W
            let _t3 = field hn h  ; Δ{h r s}
            let _t3 = update h { hp = ps hs = "x" hq = $updfield1c0}  ; Δ{$updfield1c0 h r s t} · moves{$updfield1c0} · makes heap
            let _t3 = update h { hp = ps hs = $updfield2c1 hq = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 h r s} · moves{$updfield1c0 $updfield2c1} · makes heap
            let _t4 = > _t3 0  ; Δ{h r s}
            let _t4 = call length q  ; Δ{_t3 h r s}
            let _t4 = field hp h2  ; Δ{h h2 r s2}
            let _t4 = update h { hp = ps hs = $updfield3c1 hq = $updfield2c0}  ; Δ{$updfield2c0 $updfield3c1 h r s t} · moves{$updfield2c0 $updfield3c1} · makes heap
            let _t5 = call length _t4  ; Δ{h h2 r s2}
            let _t5 = showInt _t4  ; Δ{_t3 h r s} · makes String
            let _t6 = rtcall axion_strcat s _t5  ; Δ{_t3 _t5 h r s} · makes String
            let _t6 = showInt _t5  ; Δ{h h2 r s2} · makes String
            let _t7 = update h { hp = ps hs = $updfield4c1 hq = $updfield3c0}  ; Δ{$updfield3c0 $updfield4c1 h r s} · moves{$updfield3c0 $updfield4c1} · makes heap
            ret _d1000000  ; Δ{_d1000000 h h2 r} · moves{_d1000000}
            ret _rcl2000000  ; Δ{_rcl2000000 h r} · moves{_rcl2000000}
            ret case n of
            ret con W _t3 t  ; Δ{_t3 h r t} · moves{_t3 t} · makes W
            ret con W _t4 s  ; Δ{_t4 h r s} · moves{_t4 s} · makes W
            ret con W _t7 s  ; Δ{_t7 h r s} · moves{_t7 s} · makes W
            ret if _t4 then
          W h2 s2 ->
          drop _t20 : String
          drop _t23 : String
          drop _t24 : String
          drop _t25 : String
          drop h : H skip{0}
          else
          else
          else
          let $updfield1 = field hq h  ; Δ{h r s}
          let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s} · makes List$Int
          let $updfield2 = field hs h  ; Δ{$updfield1c0 h r s}
          let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 h r s} · makes String
          let _t18 = call mk  ; Δ{} · makes W
          let _t19 = call a3 9 _t18  ; Δ{_t18} · moves{_t18} · makes W
          let _t2 = > n 5  ; Δ{h r s t}
          let _t2 = > n 5  ; Δ{h r s}
          let _t2 = > n 5  ; Δ{h r s}
          let _t2 = update h { hp = ps hs = $updfield2c1 hq = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 h r s} · moves{$updfield1c0 $updfield2c1} · makes heap
          let _t20 = call shw$own0 _t19  ; Δ{_t19} · moves{_t19} · makes String
          let _t21 = call mk  ; Δ{_t20} · makes W
          let _t22 = call a3 1 _t21  ; Δ{_t20 _t21} · moves{_t21} · makes W
          let _t23 = call shw$own0 _t22  ; Δ{_t20 _t22} · moves{_t22} · makes String
          let _t24 = rtcall axion_strcat " " _t23  ; Δ{_t20 _t23} · makes String
          let _t25 = rtcall axion_strcat _t20 _t24  ; Δ{_t20 _t24} · makes String
          let _t26 = putStrLn _t25  ; Δ{_t25}
          ret case _t26 of
          ret case n of
          ret con W _t2 s  ; Δ{_t2 h r s} · moves{_t2 s} · makes W
          ret if _t2 then
          ret if _t2 then
          ret if _t2 then
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t8 : String
        drop h : H skip{0}
        drop h : H skip{0}
        drop h : H skip{0}
        drop h : H skip{0}
        drop h : H skip{0}
        drop h : H skip{0}
        drop h : H skip{0}
        drop h : H skip{0}
        drop ps : List$Int
        drop s : String
        drop t : String
        let $updfield1 = field hq h  ; Δ{h r s t}
        let $updfield1 = field hq h  ; Δ{h r s}
        let $updfield1 = field hq h  ; Δ{h r s}
        let $updfield1 = field hq h  ; Δ{h r s}
        let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s t} · makes List$Int
        let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s} · makes List$Int
        let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s} · makes List$Int
        let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{h r s} · makes List$Int
        let $updfield2 = field hs h  ; Δ{$updfield1c0 h r s t}
        let $updfield2 = field hs h  ; Δ{$updfield1c0 h r s}
        let $updfield2 = field hs h  ; Δ{$updfield1c0 h r s}
        let $updfield2 = field hs h  ; Δ{_t4 h r s}
        let $updfield2c0 = rtcall axion_strcat $updfield2 ""  ; Δ{_t4 h r s} · makes String
        let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 h r s t} · makes String
        let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 h r s} · makes String
        let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 h r s} · makes String
        let _d1000001 = rtcall axion_strcat "d" _t8  ; Δ{_t8 h r s} · makes String
        let _t2 = update h { hp = ps hs = "big" hq = $updfield1c0}  ; Δ{$updfield1c0 h r s} · moves{$updfield1c0} · makes heap
        let _t2 = update h { hp = ps hs = $updfield2c1 hq = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 h r s t} · moves{$updfield1c0 $updfield2c1} · makes heap
        let _t2 = update h { hp = ps hs = $updfield2c1 hq = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 h r s} · moves{$updfield1c0 $updfield2c1} · makes heap
        let _t2 = update h { hp = ps hs = $updfield2c1 hq = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 h r s} · moves{$updfield1c0 $updfield2c1} · makes heap
        let _t3 = con Nil  ; Δ{h r s t} · makes List$Int
        let _t3 = con Nil  ; Δ{h r s} · makes List$Int
        let _t3 = con Nil  ; Δ{h r s} · makes List$Int
        let _t3 = con W _t2 s  ; Δ{_t2 h r s} · moves{_t2 s} · makes W
        let _t4 = con Cons 7 _t3  ; Δ{_t3 h r s} · moves{_t3} · makes List$Int
        let _t4 = con H ps _t3 "fresh" 0  ; Δ{_t3 h r s} · moves{_t3} · makes H
        let _t4 = con H ps _t3 t 0  ; Δ{_t3 h r s t} · moves{_t3 t} · makes H
        let _t5 = update h { hp = ps hq = _t4 hs = $updfield2c0}  ; Δ{$updfield2c0 _t4 h r s} · moves{$updfield2c0 _t4} · makes heap
        let _t7 = call length ps  ; Δ{h r s}
        let _t8 = showInt _t7  ; Δ{h r s} · makes String
        ret _d1000001  ; Δ{_d1000001 h r} · moves{_d1000001}
        ret case _t3 of
        ret con W _t2 s  ; Δ{_t2 h r s} · moves{_t2 s} · makes W
        ret con W _t2 s  ; Δ{_t2 h r s} · moves{_t2 s} · makes W
        ret con W _t2 s  ; Δ{_t2 h r s} · moves{_t2 s} · makes W
        ret con W _t4 s  ; Δ{_t4 h r s} · moves{_t4 s} · makes W
        ret con W _t4 s  ; Δ{_t4 h r s} · moves{_t4 s} · makes W
        ret con W _t5 s  ; Δ{_t5 h r s} · moves{_t5 s} · makes W
      drop _t10 : String
      drop _t10 : String
      drop _t11 : String
      drop _t11 : String
      drop _t11 : String
      drop _t12 : String
      drop _t12 : String
      drop _t13 : String
      drop _t13 : String
      drop _t14 : String
      drop _t14 : String
      drop _t14 : String
      drop _t15 : String
      drop _t15 : String
      drop _t15 : String
      drop _t16 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t5 : String
      drop _t5 : String
      drop _t8 : String
      drop _t8 : String
      drop _t9 : String
      drop _t9 : String
      drop h : H
      drop h : H skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop r : R skip{0}
      drop s : String
      drop s : String
      drop w
      drop w
      drop w
      drop w
      drop w
      drop w
      drop w
      drop w
      drop w
      drop w
      drop w
      else
      else
      else
      else
      let $embedfield0 = field hs h  ; Δ{h s}
      let $embedfield0 = field hs h  ; Δ{h s}
      let $updfield1 = field hq h  ; Δ{_t0 h s}
      let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t0 h s} · makes List$Int
      let $updfield2 = field hs h  ; Δ{$updfield1c0 _t0 h s}
      let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t0 h s} · makes String
      let _d1000000 = rtcall axion_strcat _t2 _t15  ; Δ{_t15 _t2 h} · makes String
      let _d1000000 = rtcall axion_strcat _t2 _t15  ; Δ{_t15 _t2} · makes String
      let _rcl2000001 = con W _t1 _t4  ; Δ{_t1 _t4 h} · moves{_t1 _t4} · makes W
      let _t0 = call length ys  ; Δ{}
      let _t0 = con Cons n t  ; Δ{h s} · makes List$Int
      let _t0 = field hp h  ; Δ{h s t}
      let _t0 = field hp h  ; Δ{h s t}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{h s}
      let _t0 = field hp h  ; Δ{}
      let _t1 = > n 5  ; Δ{h r s t}
      let _t1 = > n 5  ; Δ{h r s}
      let _t1 = > n 5  ; Δ{h r s}
      let _t1 = > n 5  ; Δ{h r s}
      let _t1 = call length _t0  ; Δ{h s}
      let _t1 = call length _t0  ; Δ{}
      let _t1 = putStr ""  ; Δ{h r s t}
      let _t1 = putStr ""  ; Δ{h r s}
      let _t1 = putStr ""  ; Δ{h r s}
      let _t1 = putStr ""  ; Δ{h r s}
      let _t1 = putStr ""  ; Δ{h r s}
      let _t1 = update h { hp = _t0 hs = $updfield2c1 hq = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t0 h s} · moves{$updfield1c0 $updfield2c1 _t0} · makes heap
      let _t10 = call a2 9 _t9  ; Δ{_t9} · moves{_t9} · makes W
      let _t10 = rtcall axion_strcat _t8 _t9  ; Δ{_t2 _t5 _t8 _t9 h} · makes String
      let _t10 = rtcall axion_strcat _t8 _t9  ; Δ{_t2 _t5 _t8 _t9} · makes String
      let _t11 = call shw$own0 _t10  ; Δ{_t10} · moves{_t10} · makes String
      let _t11 = rtcall axion_strcat "/" _t10  ; Δ{_t10 _t2 _t5 h} · makes String
      let _t11 = rtcall axion_strcat "/" _t10  ; Δ{_t10 _t2 _t5} · makes String
      let _t12 = call mk  ; Δ{_t11} · makes W
      let _t12 = rtcall axion_strcat _t6 _t11  ; Δ{_t11 _t2 _t5 h} · makes String
      let _t12 = rtcall axion_strcat _t6 _t11  ; Δ{_t11 _t2 _t5} · makes String
      let _t13 = call a2 1 _t12  ; Δ{_t11 _t12} · moves{_t12} · makes W
      let _t13 = rtcall axion_strcat "/" _t12  ; Δ{_t12 _t2 _t5 h} · makes String
      let _t13 = rtcall axion_strcat "/" _t12  ; Δ{_t12 _t2 _t5} · makes String
      let _t14 = call shw$own0 _t13  ; Δ{_t11 _t13} · moves{_t13} · makes String
      let _t14 = rtcall axion_strcat _t5 _t13  ; Δ{_t13 _t2 _t5 h} · makes String
      let _t14 = rtcall axion_strcat _t5 _t13  ; Δ{_t13 _t2 _t5} · makes String
      let _t15 = rtcall axion_strcat " " _t14  ; Δ{_t11 _t14} · makes String
      let _t15 = rtcall axion_strcat "/" _t14  ; Δ{_t14 _t2 h} · makes String
      let _t15 = rtcall axion_strcat "/" _t14  ; Δ{_t14 _t2} · makes String
      let _t16 = rtcall axion_strcat _t11 _t15  ; Δ{_t11 _t15} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16}
      let _t2 = call length q  ; Δ{_t1 h s}
      let _t2 = showInt _t1  ; Δ{h s} · makes String
      let _t2 = showInt _t1  ; Δ{} · makes String
      let _t3 = field hq h  ; Δ{_t2 h s}
      let _t3 = field hq h  ; Δ{_t2}
      let _t3 = showInt _t2  ; Δ{_t1 h s} · makes String
      let _t4 = call length _t3  ; Δ{_t2 h s}
      let _t4 = call length _t3  ; Δ{_t2}
      let _t4 = rtcall axion_strcat s _t3  ; Δ{_t1 _t3 h s} · makes String
      let _t5 = showInt _t4  ; Δ{_t2 h s} · makes String
      let _t5 = showInt _t4  ; Δ{_t2} · makes String
      let _t6 = field hs h  ; Δ{_t2 _t5 h s}
      let _t6 = field hs h  ; Δ{_t2 _t5}
      let _t7 = field hn h  ; Δ{_t2 _t5 h s}
      let _t7 = field hn h  ; Δ{_t2 _t5}
      let _t8 = showInt _t7  ; Δ{_t2 _t5 h s} · makes String
      let _t8 = showInt _t7  ; Δ{_t2 _t5} · makes String
      let _t9 = call mk  ; Δ{} · makes W
      let _t9 = rtcall axion_strcat "/" s  ; Δ{_t2 _t5 _t8 h s} · makes String
      let _t9 = rtcall axion_strcat "/" s  ; Δ{_t2 _t5 _t8} · makes String
      let ps = field rp r  ; Δ{h r s t}
      let ps = field rp r  ; Δ{h r s t}
      let ps = field rp r  ; Δ{h r s}
      let ps = field rp r  ; Δ{h r s}
      let ps = field rp r  ; Δ{h r s}
      let ps = field rp r  ; Δ{h r s}
      let ps = field rp r  ; Δ{h r s}
      let ps = field rp r  ; Δ{h r s}
      let ps = field rp r  ; Δ{h r s}
      let q = field hq h  ; Δ{h s}
      let q = field hq h  ; Δ{h s}
      let r = call pass n _t0  ; Δ{h s t} · makes R
      let r = call pass n _t0  ; Δ{h s t} · makes R
      let r = call pass n _t0  ; Δ{h s} · makes R
      let r = call pass n _t0  ; Δ{h s} · makes R
      let r = call pass n _t0  ; Δ{h s} · makes R
      let r = call pass n _t0  ; Δ{h s} · makes R
      let r = call pass n _t0  ; Δ{h s} · makes R
      let r = call pass n _t0  ; Δ{h s} · makes R
      let r = call pass n _t0  ; Δ{h s} · makes R
      let t = field hp h  ; Δ{h s}
      let t = rtcall axion_strcat $embedfield0 ""  ; Δ{h s} · makes String
      let t = rtcall axion_strcat $embedfield0 ""  ; Δ{h s} · makes String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _rcl2000001  ; Δ{_rcl2000001 h} · moves{_rcl2000001}
      ret case _t1 of
      ret case _t1 of
      ret case _t1 of
      ret case _t1 of
      ret case _t1 of
      ret case _t17 of
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
    Cons y ys ->
    Nil ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    W h s ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Cons n ps  ; Δ{} · makes List$Int
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret con R _t1  ; Δ{_t1} · moves{_t1} · makes R
    ret con R ps  ; Δ{} · makes R
  ; Δ{_t3 h r}
  ; Δ{h r s t}
  ; Δ{h r s t}
  ; Δ{h r s t}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
  ; Δ{h r s}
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
  drop _t2 : String
  drop _t5 : String
  drop _t6 : String
  drop _t7 : String
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > n 0  ; Δ{}
  let _t0 = call mk  ; Δ{} · makes W
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = call a1 1 _t0  ; Δ{_t0} · moves{_t0} · makes W
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t2 = call shw$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = call mk  ; Δ{_t2} · makes W
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t4 = call a1 0 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes W
  let _t4 = con Cons 3 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t5 = call shw$own0 _t4  ; Δ{_t2 _t4} · moves{_t4} · makes String
  let _t5 = con H _t2 _t4 "s" 0  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes H
  let _t6 = rtcall axion_strcat " " _t5  ; Δ{_t2 _t5} · makes String
  let _t7 = rtcall axion_strcat _t2 _t6  ; Δ{_t2 _t6} · makes String
  let _t8 = putStrLn _t7  ; Δ{_t7}
  ret call axion_drop_H _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret case _t8 of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case w of
  ret case xs of
  ret con W _t5 "w"  ; Δ{_t5} · moves{_t5} · makes W
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
a1 n w  =
a2 n w  =
a3 n w  =
a4 n w  =
a5 n w  =
a6 n w  =
axion_drop_Array _p  =
axion_drop_H _p  =
axion_drop_H_skip_0 _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_R _p  =
axion_drop_W _p  =
d2 n w  =
d3 n w  =
d4 n w  =
length xs  =
main  =
mk  =
pass n ps  =
shw w  =
shw$own0 w  =
st n w  =

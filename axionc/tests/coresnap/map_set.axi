














































































































                                                                  drop _t100 : String
                                                                  drop _t98 : Set$Int
                                                                  drop _t99 : List$Int
                                                                  let _d1000000 = putStrLn _t100  ; Δ{_t100}
                                                                  let _t100 = call show$List$Int _t99  ; Δ{_t99} · makes String
                                                                  let _t92 = con Nil  ; Δ{} · makes List$Int
                                                                  let _t93 = con Cons 1 _t92  ; Δ{_t92} · moves{_t92} · makes List$Int
                                                                  let _t94 = con Cons 3 _t93  ; Δ{_t93} · moves{_t93} · makes List$Int
                                                                  let _t95 = con Cons 9 _t94  ; Δ{_t94} · moves{_t94} · makes List$Int
                                                                  let _t96 = con Cons 3 _t95  ; Δ{_t95} · moves{_t95} · makes List$Int
                                                                  let _t97 = con Cons 5 _t96  ; Δ{_t96} · moves{_t96} · makes List$Int
                                                                  let _t98 = call setFromList$Int _t97  ; Δ{_t97} · moves{_t97} · makes Set$Int
                                                                  let _t99 = call setToList$Int _t98  ; Δ{_t98} · makes List$Int
                                                                  ret _d1000000  ; Δ{}
                                                                _ ->
                                                              drop _t89 : List$String
                                                              drop _t90 : String
                                                              drop s2 : Set$String
                                                              let _t88 = call setInsert$String "plum" s  ; Δ{s} · moves{s} · makes Set$String
                                                              let _t89 = call setToList$String s2  ; Δ{s2} · makes List$String
                                                              let _t90 = rtcall axion_str_join "," _t89  ; Δ{_t89} · makes String
                                                              let _t91 = putStrLn _t90  ; Δ{_t90}
                                                              let s2 = call setDelete$String "apple" _t88  ; Δ{_t88} · moves{_t88} · makes Set$String
                                                              ret case _t91 of
                                                            _ ->
                                                          drop _t86 : String
                                                          let _t85 = call setMember$String "apple" s  ; Δ{s}
                                                          let _t86 = call show$Bool _t85  ; Δ{s} · makes String
                                                          let _t87 = putStrLn _t86  ; Δ{_t86 s}
                                                          ret case _t87 of
                                                        _ ->
                                                      drop _t83 : String
                                                      let _t75 = rtcall axion_strcat "kiwi" ""  ; Δ{} · makes String
                                                      let _t76 = rtcall axion_strcat "fig" ""  ; Δ{_t75} · makes String
                                                      let _t77 = con Nil  ; Δ{_t75 _t76} · makes List$String
                                                      let _t78 = con Cons _t76 _t77  ; Δ{_t75 _t76 _t77} · moves{_t76 _t77} · makes List$String
                                                      let _t79 = con Cons "kiwi" _t78  ; Δ{_t75 _t78} · moves{_t78} · makes List$String
                                                      let _t80 = con Cons "apple" _t79  ; Δ{_t75 _t79} · moves{_t79} · makes List$String
                                                      let _t81 = con Cons _t75 _t80  ; Δ{_t75 _t80} · moves{_t75 _t80} · makes List$String
                                                      let _t82 = call setSize s  ; Δ{s}
                                                      let _t83 = call show$Int _t82  ; Δ{s} · makes String
                                                      let _t84 = putStrLn _t83  ; Δ{_t83 s}
                                                      let s = call setFromList$String _t81  ; Δ{_t81} · moves{_t81} · makes Set$String
                                                      ret case _t84 of
                                                    _ ->
                                                  drop _t72 : List$String
                                                  drop _t73 : String
                                                  drop f : Map$String$String
                                                  let _t72 = call mapElems$String f  ; Δ{f} · makes List$String
                                                  let _t73 = rtcall axion_str_join "," _t72  ; Δ{_t72} · makes String
                                                  let _t74 = putStrLn _t73  ; Δ{_t73}
                                                  ret case _t74 of
                                                _ ->
                                              drop _t69 : Maybe$String
                                              drop _t70 : String
                                              let _t59 = rtcall axion_strcat "P" ""  ; Δ{} · makes String
                                              let _t60 = tuple "pear" _t59  ; Δ{_t59} · moves{_t59} · makes heap
                                              let _t61 = rtcall axion_strcat "F" ""  ; Δ{_t60} · makes String
                                              let _t62 = tuple "fig" _t61  ; Δ{_t60 _t61} · moves{_t61} · makes heap
                                              let _t63 = rtcall axion_strcat "Q" ""  ; Δ{_t60 _t62} · makes String
                                              let _t64 = tuple "pear" _t63  ; Δ{_t60 _t62 _t63} · moves{_t63} · makes heap
                                              let _t65 = con Nil  ; Δ{_t60 _t62 _t64} · makes List$tuple2$String$String
                                              let _t66 = con Cons _t64 _t65  ; Δ{_t60 _t62 _t64 _t65} · moves{_t64 _t65} · makes List$tuple2$String$String
                                              let _t67 = con Cons _t62 _t66  ; Δ{_t60 _t62 _t66} · moves{_t62 _t66} · makes List$tuple2$String$String
                                              let _t68 = con Cons _t60 _t67  ; Δ{_t60 _t67} · moves{_t60 _t67} · makes List$tuple2$String$String
                                              let _t69 = call mapLookup$String$String "pear" f  ; Δ{f} · makes Maybe$String
                                              let _t70 = call showMS _t69  ; Δ{_t69 f} · makes String
                                              let _t71 = putStrLn _t70  ; Δ{_t70 f}
                                              let f = call mapFromList$String$String _t68  ; Δ{_t68} · moves{_t68} · makes Map$String$String
                                              ret case _t71 of
                                            _ ->
                                          drop _t55 : Map$Int$String
                                          drop _t56 : List$Int
                                          drop _t57 : String
                                          let _t45 = tuple 3 "c"  ; Δ{} · makes heap
                                          let _t46 = tuple 1 "a"  ; Δ{_t45} · makes heap
                                          let _t47 = tuple 0 "z"  ; Δ{_t45 _t46} · makes heap
                                          let _t48 = tuple 2 "b"  ; Δ{_t45 _t46 _t47} · makes heap
                                          let _t49 = con Nil  ; Δ{_t45 _t46 _t47 _t48} · makes List$tuple2$Int$String
                                          let _t50 = con Cons _t48 _t49  ; Δ{_t45 _t46 _t47 _t48 _t49} · moves{_t48 _t49} · makes List$tuple2$Int$String
                                          let _t51 = con Cons _t47 _t50  ; Δ{_t45 _t46 _t47 _t50} · moves{_t47 _t50} · makes List$tuple2$Int$String
                                          let _t52 = con Cons _t46 _t51  ; Δ{_t45 _t46 _t51} · moves{_t46 _t51} · makes List$tuple2$Int$String
                                          let _t53 = con Cons _t45 _t52  ; Δ{_t45 _t52} · moves{_t45 _t52} · makes List$tuple2$Int$String
                                          let _t54 = call mapFromList$Int$String _t53  ; Δ{_t53} · moves{_t53} · makes Map$Int$String
                                          let _t55 = call mapDelete$Int$String 0 _t54  ; Δ{_t54} · moves{_t54} · makes Map$Int$String
                                          let _t56 = call mapKeys$Int _t55  ; Δ{_t55} · makes List$Int
                                          let _t57 = call show$List$Int _t56  ; Δ{_t56} · makes String
                                          let _t58 = putStrLn _t57  ; Δ{_t57}
                                          ret case _t58 of
                                        _ ->
                                      drop _t42 : Maybe$String
                                      drop _t43 : String
                                      drop t2 : Map$Int$String
                                      let _t42 = call mapLookup$Int$String 7 t2  ; Δ{t2} · makes Maybe$String
                                      let _t43 = call showMS _t42  ; Δ{_t42} · makes String
                                      let _t44 = putStrLn _t43  ; Δ{_t43}
                                      ret case _t44 of
                                    _ ->
                                  drop _t39 : Maybe$String
                                  drop _t40 : String
                                  let _t39 = call mapLookup$Int$String 5 t2  ; Δ{t2} · makes Maybe$String
                                  let _t40 = call showMS _t39  ; Δ{_t39 t2} · makes String
                                  let _t41 = putStrLn _t40  ; Δ{_t40 t2}
                                  ret case _t41 of
                                _ ->
                              drop _t37 : String
                              let _t34 = call mapDelete$Int$String 999 t  ; Δ{t} · moves{t} · makes Map$Int$String
                              let _t35 = call mapDelete$Int$String 6 _t34  ; Δ{_t34} · moves{_t34} · makes Map$Int$String
                              let _t36 = call mapSize t2  ; Δ{t2}
                              let _t37 = call show$Int _t36  ; Δ{t2} · makes String
                              let _t38 = putStrLn _t37  ; Δ{_t37 t2}
                              let t2 = call mapDelete$Int$String 5 _t35  ; Δ{_t35} · moves{_t35} · makes Map$Int$String
                              ret case _t38 of
                            _ ->
                          drop _t32 : String
                          let _t31 = call mapMember$Int 100 t  ; Δ{t}
                          let _t32 = call show$Bool _t31  ; Δ{t} · makes String
                          let _t33 = putStrLn _t32  ; Δ{_t32 t}
                          ret case _t33 of
                        _ ->
                      drop _t28 : Maybe$String
                      drop _t29 : String
                      let _t28 = call mapLookup$Int$String 5 t  ; Δ{t} · makes Maybe$String
                      let _t29 = call showMS _t28  ; Δ{_t28 t} · makes String
                      let _t30 = putStrLn _t29  ; Δ{_t29 t}
                      ret case _t30 of
                    _ ->
                  drop _t26 : String
                  drop t : tuple3$Int$String$Map$Int$String skip{1 2}
                  drop t : tuple3$String$Int$Map$String$Int skip{0 2}
                  let _t24 = call mapEmpty  ; Δ{} · makes Map
                  let _t25 = call mapSize t  ; Δ{t}
                  let _t26 = call show$Int _t25  ; Δ{t} · makes String
                  let _t27 = putStrLn _t26  ; Δ{_t26 t}
                  let _t4 = call mapBalance$Int$String k v l2 r  ; Δ{k r t v} · moves{k r v} · makes Map$Int$String
                  let _t4 = call mapBalance$String$Int k v l2 r  ; Δ{k r t v} · moves{k r v} · makes Map$String$Int
                  let _t5 = tuple mk mv _t4  ; Δ{_t4 t} · moves{_t4} · makes heap
                  let _t5 = tuple mk mv _t4  ; Δ{_t4 t} · moves{_t4} · makes heap
                  let t = call build 0 _t24  ; Δ{_t24} · moves{_t24} · makes Map$Int$String
                  ret case _t27 of
                  ret con Just _t5  ; Δ{_t5 t} · moves{_t5} · makes Maybe$tuple3$Int$String$Map$Int$String
                  ret con Just _t5  ; Δ{_t5 t} · moves{_t5} · makes Maybe$tuple3$String$Int$Map$String$Int
                (mk, mv, l2) ->
                (mk, mv, l2) ->
                _ ->
              drop _t2
              drop _t2
              drop _t2
              drop _t2
              drop _t20 : List$tuple2$String$Int
              drop _t21 : List$String
              drop _t22 : String
              let _t20 = call mapToList$String$Int c  ; Δ{c} · moves{c} · makes List$tuple2$String$Int
              let _t21 = call map$$pairText _t20  ; Δ{_t20} · makes List$String
              let _t22 = rtcall axion_str_join " " _t21  ; Δ{_t21} · makes String
              let _t23 = putStrLn _t22  ; Δ{_t22}
              let _t3 = tuple k v r  ; Δ{k r v} · moves{k r v} · makes heap
              let _t3 = tuple k v r  ; Δ{k r v} · moves{k r v} · makes heap
              ret case _t23 of
              ret case t of
              ret case t of
              ret con Just _t3  ; Δ{_t3} · moves{_t3} · makes Maybe$tuple3$Int$String$Map$Int$String
              ret con Just _t3  ; Δ{_t3} · moves{_t3} · makes Maybe$tuple3$String$Int$Map$String$Int
            Just t ->
            Just t ->
            Nothing ->
            Nothing ->
            _ ->
          drop _t0
          drop _t0
          drop _t17 : Maybe$Int
          drop _t18 : String
          drop k2 : String
          drop k2 : String
          drop k2 : String
          drop l
          drop l
          drop l
          drop l
          drop l : Map$Int$String
          drop l : Map$Int$String
          drop p : tuple2$Int$String skip{1}
          drop p : tuple2$String$String skip{0 1}
          drop r : Map$Int$String
          drop t : tuple3$Int$String$Map$Int$String skip{1 2}
          drop t : tuple3$String$Int$Map$String$Int skip{0 2}
          drop v : String
          drop v : String
          drop v : String
          drop v2 : String
          drop v2 : String
          let $borrowcopy0 = rtcall axion_strcat v ""  ; Δ{k2 l r v} · makes String
          let $borrowcopy0 = rtcall axion_strcat v ""  ; Δ{} · makes String
          let $borrowcopy0 = rtcall axion_strcat v ""  ; Δ{} · makes String
          let _t0 = call mapInsert$Int$String k v m  ; Δ{p rest} · makes Map$Int$String
          let _t0 = call mapInsert$String$String k v m  ; Δ{p rest} · makes Map$String$String
          let _t0 = tuple k v r  ; Δ{k r v} · moves{k r v} · makes heap
          let _t0 = tuple k v r  ; Δ{k r v} · moves{k r v} · makes heap
          let _t1 = call mapInsert$String$Int w 1 m  ; Δ{rest w} · moves{w} · makes Map$String$Int
          let _t1 = con MapBin lh lk lv ll lr  ; Δ{k lk ll lr lv r v} · moves{lk ll lr lv} · makes Map$Int$String
          let _t1 = con MapBin lh lk lv ll lr  ; Δ{k lk ll lr lv r v} · moves{lk ll lr lv} · makes Map$String$Int
          let _t17 = call mapLookup$String "is" c  ; Δ{c} · makes Maybe$Int
          let _t18 = call showMI _t17  ; Δ{_t17 c} · makes String
          let _t19 = putStrLn _t18  ; Δ{_t18 c}
          let _t2 = + n 1  ; Δ{n rest w}
          let _t2 = call mapDeleteMin$Int$String _t1  ; Δ{_t1 k r v} · moves{_t1} · makes Maybe$tuple3$Int$String$Map$Int$String
          let _t2 = call mapDeleteMin$String$Int _t1  ; Δ{_t1 k r v} · moves{_t1} · makes Maybe$tuple3$String$Int$Map$String$Int
          let _t3 = call mapDelete$Int$String k r  ; Δ{k2 l r v} · moves{r} · makes Map$Int$String
          let _t3 = call mapInsert$String$Int w _t2 m  ; Δ{n rest w} · moves{w} · makes Map$String$Int
          let _t5 = call mapDelete$String$Int k r  ; Δ{k2 l r v} · moves{r} · makes Map$String$Int
          let _t5 = call mapInsert$Int$Int k v r  ; Δ{k2 l r v2} · moves{r} · makes Map$Int$Int
          let _t5 = call mapInsert$Int$String k v r  ; Δ{k2 l r v2} · moves{r} · makes Map$Int$String
          let _t7 = call mapInsert$String$Int k v r  ; Δ{k2 l r v2} · moves{r} · makes Map$String$Int
          let _t7 = call mapInsert$String$String k v r  ; Δ{k2 l r v2} · moves{r} · makes Map$String$String
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret call countWords rest _t1  ; Δ{_t1 rest} · moves{_t1 rest} · makes Map$String$Int
          ret call countWords rest _t3  ; Δ{_t3 n rest} · moves{_t3 rest} · makes Map$String$Int
          ret call mapBalance$Int$Int k2 v2 l _t5  ; Δ{_t5 k2 l v2} · moves{_t5 k2 l v2} · makes Map$Int$Int
          ret call mapBalance$Int$String k v l r2  ; Δ{t} · makes Map$Int$String
          ret call mapBalance$Int$String k2 v l _t3  ; Δ{_t3 k2 l v} · moves{_t3 k2 l v} · makes Map$Int$String
          ret call mapBalance$Int$String k2 v2 l _t5  ; Δ{_t5 k2 l v2} · moves{_t5 k2 l v2} · makes Map$Int$String
          ret call mapBalance$String$Int k v l r2  ; Δ{t} · makes Map$String$Int
          ret call mapBalance$String$Int k2 v l _t5  ; Δ{_t5 k2 l v} · moves{_t5 k2 l v} · makes Map$String$Int
          ret call mapBalance$String$Int k2 v2 l _t7  ; Δ{_t7 k2 l v2} · moves{_t7 k2 l v2} · makes Map$String$Int
          ret call mapBalance$String$String k2 v2 l _t7  ; Δ{_t7 k2 l v2} · moves{_t7 k2 l v2} · makes Map$String$String
          ret call mapFromListAcc$Int$String rest _t0  ; Δ{_t0 p rest} · moves{_t0 rest} · makes Map$Int$String
          ret call mapFromListAcc$String$String rest _t0  ; Δ{_t0 p rest} · moves{_t0 rest} · makes Map$String$String
          ret call mapGlue$Int$String l r  ; Δ{k2 l r} · moves{l r} · makes Map$Int$String
          ret call mapGlue$String$Int l r  ; Δ{l r v} · moves{l r} · makes Map$String$Int
          ret call mapLookup$Int$String k r  ; Δ{} · makes Maybe$String
          ret call mapLookup$Int$String$own1 k r  ; Δ{k2 r} · moves{r} · makes Maybe$String
          ret call mapLookup$String k r  ; Δ{} · makes Maybe
          ret call mapLookup$String$String k r  ; Δ{} · makes Maybe$String
          ret call mapMember$Int k r  ; Δ{}
          ret call mapMember$String k r  ; Δ{}
          ret case _t19 of
          ret case _t2 of
          ret case _t2 of
          ret con Just $borrowcopy0  ; Δ{$borrowcopy0 k2} · moves{$borrowcopy0}
          ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
          ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple3$Int$String$Map$Int$String
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple3$String$Int$Map$String$Int
          ret con Just v  ; Δ{}
          ret con MapBin h k v l r  ; Δ{k2 l r v2} · moves{l r}
          ret con MapBin h k v l r  ; Δ{k2 l r} · moves{l r}
          ret con MapBin h k v l r  ; Δ{l r v2} · moves{l r}
          ret con MapBin h k v l r  ; Δ{l r} · moves{l r}
        (k, v) ->
        (k, v) ->
        (k, v, r2) ->
        (k, v, r2) ->
        Just n ->
        MapBin lh lk lv ll lr ->
        MapBin lh lk lv ll lr ->
        MapTip ->
        MapTip ->
        Nothing ->
        _ ->
        drop r : Map$Int$String
        drop v : String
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
        let _t1 = < k2 k  ; Δ{k2 l r v}
        let _t1 = < k2 k  ; Δ{}
        let _t1 = < k2 k  ; Δ{}
        let _t1 = call mapDelete$Int$String k l  ; Δ{k2 l r v} · moves{l} · makes Map$Int$String
        let _t2 = < k2 k  ; Δ{k2 l r v}
        let _t2 = call mapDelete$String$Int k l  ; Δ{k2 l r v} · moves{l} · makes Map$String$Int
        let _t2 = rtcall axion_str_cmp k2 k  ; Δ{}
        let _t2 = rtcall axion_str_cmp k2 k  ; Δ{}
        let _t2 = rtcall axion_str_cmp k2 k  ; Δ{}
        let _t3 = < _t2 0  ; Δ{}
        let _t3 = < _t2 0  ; Δ{}
        let _t3 = < _t2 0  ; Δ{}
        let _t3 = call mapInsert$Int$Int k v l  ; Δ{k2 l r v2} · moves{l} · makes Map$Int$Int
        let _t3 = call mapInsert$Int$String k v l  ; Δ{k2 l r v2} · moves{l} · makes Map$Int$String
        let _t3 = rtcall axion_str_cmp k2 k  ; Δ{k2 l r v}
        let _t4 = < _t3 0  ; Δ{k2 l r v}
        let _t4 = < k2 k  ; Δ{k2 l r v2}
        let _t4 = < k2 k  ; Δ{k2 l r v2}
        let _t4 = call mapInsert$String$Int k v l  ; Δ{k2 l r v2} · moves{l} · makes Map$String$Int
        let _t4 = call mapInsert$String$String k v l  ; Δ{k2 l r v2} · moves{l} · makes Map$String$String
        let _t4 = call mapNode$Int$Int k v l rl  ; Δ{rk rl rr rv} · moves{rl} · makes Map$Int$Int
        let _t4 = call mapNode$Int$Int k v lr r  ; Δ{lk ll lr lv} · moves{lr} · makes Map$Int$Int
        let _t4 = call mapNode$Int$String k v l rl  ; Δ{rk rl rr rv} · moves{rl} · makes Map$Int$String
        let _t4 = call mapNode$Int$String k v lr r  ; Δ{lk ll lr lv} · moves{lr} · makes Map$Int$String
        let _t4 = call mapNode$String$Int k v l rl  ; Δ{rk rl rr rv} · moves{rl} · makes Map$String$Int
        let _t4 = call mapNode$String$Int k v lr r  ; Δ{lk ll lr lv} · moves{lr} · makes Map$String$Int
        let _t4 = call mapNode$String$String k v l rl  ; Δ{rk rl rr rv} · moves{rl} · makes Map$String$String
        let _t4 = call mapNode$String$String k v lr r  ; Δ{lk ll lr lv} · moves{lr} · makes Map$String$String
        let _t5 = rtcall axion_str_cmp k2 k  ; Δ{k2 l r v2}
        let _t5 = rtcall axion_str_cmp k2 k  ; Δ{k2 l r v2}
        let _t6 = < _t5 0  ; Δ{k2 l r v2}
        let _t6 = < _t5 0  ; Δ{k2 l r v2}
        ret call mapBalance$Int$Int k2 v2 _t3 r  ; Δ{_t3 k2 r v2} · moves{_t3 k2 r v2} · makes Map$Int$Int
        ret call mapBalance$Int$String k2 v _t1 r  ; Δ{_t1 k2 r v} · moves{_t1 k2 r v} · makes Map$Int$String
        ret call mapBalance$Int$String k2 v2 _t3 r  ; Δ{_t3 k2 r v2} · moves{_t3 k2 r v2} · makes Map$Int$String
        ret call mapBalance$String$Int k2 v _t2 r  ; Δ{_t2 k2 r v} · moves{_t2 k2 r v} · makes Map$String$Int
        ret call mapBalance$String$Int k2 v2 _t4 r  ; Δ{_t4 k2 r v2} · moves{_t4 k2 r v2} · makes Map$String$Int
        ret call mapBalance$String$String k2 v2 _t4 r  ; Δ{_t4 k2 r v2} · moves{_t4 k2 r v2} · makes Map$String$String
        ret call mapLookup$Int$String k l  ; Δ{} · makes Maybe$String
        ret call mapLookup$Int$String$own1 k l  ; Δ{k2 l} · moves{l} · makes Maybe$String
        ret call mapLookup$String k l  ; Δ{} · makes Maybe
        ret call mapLookup$String$String k l  ; Δ{} · makes Maybe$String
        ret call mapMember$Int k l  ; Δ{}
        ret call mapMember$String k l  ; Δ{}
        ret call mapNode$Int$Int lk lv ll _t4  ; Δ{_t4 lk ll lv} · moves{_t4 lk ll lv} · makes Map$Int$Int
        ret call mapNode$Int$Int rk rv _t4 rr  ; Δ{_t4 rk rr rv} · moves{_t4 rk rr rv} · makes Map$Int$Int
        ret call mapNode$Int$String lk lv ll _t4  ; Δ{_t4 lk ll lv} · moves{_t4 lk ll lv} · makes Map$Int$String
        ret call mapNode$Int$String rk rv _t4 rr  ; Δ{_t4 rk rr rv} · moves{_t4 rk rr rv} · makes Map$Int$String
        ret call mapNode$String$Int lk lv ll _t4  ; Δ{_t4 lk ll lv} · moves{_t4 lk ll lv} · makes Map$String$Int
        ret call mapNode$String$Int rk rv _t4 rr  ; Δ{_t4 rk rr rv} · moves{_t4 rk rr rv} · makes Map$String$Int
        ret call mapNode$String$String lk lv ll _t4  ; Δ{_t4 lk ll lv} · moves{_t4 lk ll lv} · makes Map$String$String
        ret call mapNode$String$String rk rv _t4 rr  ; Δ{_t4 rk rr rv} · moves{_t4 rk rr rv} · makes Map$String$String
        ret call mapRotLR$Int$Int k v rk rv l rl rr  ; Δ{rk rl rr rv} · moves{rk rl rr rv} · makes Map$Int$Int
        ret call mapRotLR$Int$String k v rk rv l rl rr  ; Δ{rk rl rr rv} · moves{rk rl rr rv} · makes Map$Int$String
        ret call mapRotLR$String$Int k v rk rv l rl rr  ; Δ{rk rl rr rv} · moves{rk rl rr rv} · makes Map$String$Int
        ret call mapRotLR$String$String k v rk rv l rl rr  ; Δ{rk rl rr rv} · moves{rk rl rr rv} · makes Map$String$String
        ret call mapRotRL$Int$Int k v lk lv ll lr r  ; Δ{lk ll lr lv} · moves{lk ll lr lv} · makes Map$Int$Int
        ret call mapRotRL$Int$String k v lk lv ll lr r  ; Δ{lk ll lr lv} · moves{lk ll lr lv} · makes Map$Int$String
        ret call mapRotRL$String$Int k v lk lv ll lr r  ; Δ{lk ll lr lv} · moves{lk ll lr lv} · makes Map$String$Int
        ret call mapRotRL$String$String k v lk lv ll lr r  ; Δ{lk ll lr lv} · moves{lk ll lr lv} · makes Map$String$String
        ret if _t1 then
        ret if _t1 then
        ret if _t1 then
        ret if _t2 then
        ret if _t3 then
        ret if _t3 then
        ret if _t3 then
        ret if _t4 then
        ret if _t4 then
        ret if _t4 then
        ret if _t6 then
        ret if _t6 then
      drop _t0
      drop _t0
      drop _t0
      drop _t0
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t14 : Maybe$Int
      drop _t15 : String
      drop k : String
      drop l
      drop l
      drop l
      drop l
      drop l
      drop l
      drop l
      drop l
      drop lr
      drop lr
      drop lr
      drop lr
      drop lr
      drop lr
      drop lr
      drop lr
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m : Map
      drop m : Map
      drop m : Map$Int$Int
      drop m : Map$Int$String
      drop m : Map$Int$String
      drop m : Map$Int$String
      drop m : Map$String$Int
      drop m : Map$String$Int
      drop m : Map$String$String
      drop p : tuple2$String$Int skip{0}
      drop r
      drop r
      drop r
      drop r
      drop r
      drop r
      drop r
      drop r
      drop rl
      drop rl
      drop rl
      drop rl
      drop rl
      drop rl
      drop rl
      drop rl
      drop s
      drop s
      drop s
      drop s
      drop s
      drop s : String
      drop ws
      drop ws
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
      else
      else
      else
      else
      else
      let $borrowcopy0 = rtcall axion_strcat k ""  ; Δ{_t0} · makes String
      let $borrowcopy0 = rtcall axion_strcat v ""  ; Δ{_t0} · makes String
      let $fieldcopy0 = rtcall axion_strcat s ""  ; Δ{s} · makes String
      let $fieldcopy0 = rtcall axion_strcat s ""  ; Δ{} · makes String
      let _d1000000 = call mapKeys$Int m  ; Δ{m} · makes List$Int
      let _d1000000 = call mapKeys$String m  ; Δ{m} · makes List$String
      let _d1000000 = rtcall axion_strcat k _t1  ; Δ{_t1 p} · makes String
      let _d1000000 = rtcall axion_strcat k _t1  ; Δ{_t1} · makes String
      let _t0 = < k k2  ; Δ{k2 l r v}
      let _t0 = < k k2  ; Δ{k2 l r v}
      let _t0 = < k k2  ; Δ{}
      let _t0 = < k k2  ; Δ{}
      let _t0 = call mapDelete$String$Int x m  ; Δ{m} · moves{m} · makes Map$String$Int
      let _t0 = call mapElemsAcc$String r acc  ; Δ{} · makes List$String
      let _t0 = call mapInsert$Int$Int x 0 m  ; Δ{m} · moves{m} · makes Map$Int$Int
      let _t0 = call mapInsert$String$Int x 0 m  ; Δ{m} · moves{m} · makes Map$String$Int
      let _t0 = call mapKeysAcc$Int r acc  ; Δ{} · makes List$Int
      let _t0 = call mapKeysAcc$String r acc  ; Δ{} · makes List$String
      let _t0 = call mapLookup$String w m  ; Δ{rest w} · makes Maybe$Int
      let _t0 = call mapSize l  ; Δ{}
      let _t0 = call pairText y  ; Δ{} · makes String
      let _t0 = call pairText$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call setInsert$Int x s  ; Δ{rest x} · moves{x} · makes Set$Int
      let _t0 = call setInsert$String x s  ; Δ{rest x} · moves{x} · makes Set$String
      let _t0 = call show$Int n  ; Δ{p} · makes String
      let _t0 = call show$Int n  ; Δ{} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = con MapTip  ; Δ{m}
      let _t0 = con MapTip  ; Δ{m}
      let _t0 = con MapTip  ; Δ{m}
      let _t0 = con MapTip  ; Δ{m}
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$String
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$String
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$String
      let _t0 = con MapTip  ; Δ{} · makes Map$Int$String
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$String$String
      let _t0 = con MapTip  ; Δ{} · makes Map$String$String
      let _t0 = con MapTip  ; Δ{} · makes Map$String$String
      let _t0 = con MapTip  ; Δ{} · makes Map$String$String
      let _t0 = rtcall axion_str_cmp k k2  ; Δ{k2 l r v}
      let _t0 = rtcall axion_str_cmp k k2  ; Δ{}
      let _t0 = rtcall axion_str_cmp k k2  ; Δ{}
      let _t0 = rtcall axion_str_cmp k k2  ; Δ{}
      let _t0 = tuple k v  ; Δ{k l r v} · moves{k v} · makes heap
      let _t1 = + _t0 1  ; Δ{}
      let _t1 = < _t0 0  ; Δ{k2 l r v}
      let _t1 = < _t0 0  ; Δ{}
      let _t1 = < _t0 0  ; Δ{}
      let _t1 = < _t0 0  ; Δ{}
      let _t1 = call map$$pairText ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$pairText$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call mapHeight ll  ; Δ{lk ll lr lv}
      let _t1 = call mapHeight ll  ; Δ{lk ll lr lv}
      let _t1 = call mapHeight ll  ; Δ{lk ll lr lv}
      let _t1 = call mapHeight ll  ; Δ{lk ll lr lv}
      let _t1 = call mapHeight rr  ; Δ{rk rl rr rv}
      let _t1 = call mapHeight rr  ; Δ{rk rl rr rv}
      let _t1 = call mapHeight rr  ; Δ{rk rl rr rv}
      let _t1 = call mapHeight rr  ; Δ{rk rl rr rv}
      let _t1 = call mapNode$Int$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$Int$Int
      let _t1 = call mapNode$Int$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$Int$Int
      let _t1 = call mapNode$Int$String k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$Int$String
      let _t1 = call mapNode$Int$String k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$Int$String
      let _t1 = call mapNode$String$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      let _t1 = call mapNode$String$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      let _t1 = call mapNode$String$String k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$String$String
      let _t1 = call mapNode$String$String k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$String$String
      let _t1 = call mapToListAcc$String$Int r acc  ; Δ{_t0 l r} · moves{r} · makes List$tuple2$String$Int
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$String
      let _t1 = con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$String
      let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
      let _t1 = con MapTip  ; Δ{m}
      let _t1 = con MapTip  ; Δ{m}
      let _t1 = con MapTip  ; Δ{m}
      let _t1 = con MapTip  ; Δ{m}
      let _t1 = rtcall axion_strcat "=" _t0  ; Δ{_t0 p} · makes String
      let _t1 = rtcall axion_strcat "=" _t0  ; Δ{_t0} · makes String
      let _t14 = call mapLookup$String "or" c  ; Δ{c} · makes Maybe$Int
      let _t15 = call showMI _t14  ; Δ{_t14 c} · makes String
      let _t16 = putStrLn _t15  ; Δ{_t15 c}
      let _t2 = < k k2  ; Δ{k2 l r v2}
      let _t2 = < k k2  ; Δ{k2 l r v2}
      let _t2 = call mapHeight lr  ; Δ{lk ll lr lv}
      let _t2 = call mapHeight lr  ; Δ{lk ll lr lv}
      let _t2 = call mapHeight lr  ; Δ{lk ll lr lv}
      let _t2 = call mapHeight lr  ; Δ{lk ll lr lv}
      let _t2 = call mapHeight rl  ; Δ{rk rl rr rv}
      let _t2 = call mapHeight rl  ; Δ{rk rl rr rv}
      let _t2 = call mapHeight rl  ; Δ{rk rl rr rv}
      let _t2 = call mapHeight rl  ; Δ{rk rl rr rv}
      let _t2 = call mapNode$Int$Int k v l ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$Int$Int
      let _t2 = call mapNode$Int$Int lk lv ll ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$Int$Int
      let _t2 = call mapNode$Int$String k v l ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$Int$String
      let _t2 = call mapNode$Int$String lk lv ll ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$Int$String
      let _t2 = call mapNode$String$Int k v l ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$String$Int
      let _t2 = call mapNode$String$Int lk lv ll ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$String$Int
      let _t2 = call mapNode$String$String k v l ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$String$String
      let _t2 = call mapNode$String$String lk lv ll ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$String$String
      let _t2 = call mapSize r  ; Δ{}
      let _t2 = con Cons _t0 _t1  ; Δ{_t0 _t1 l} · moves{_t0 _t1} · makes List$tuple2$String$Int
      let _t2 = rtcall axion_str_cmp k k2  ; Δ{k2 l r v2}
      let _t2 = rtcall axion_str_cmp k k2  ; Δ{k2 l r v2}
      let _t3 = < _t1 _t2  ; Δ{lk ll lr lv}
      let _t3 = < _t1 _t2  ; Δ{lk ll lr lv}
      let _t3 = < _t1 _t2  ; Δ{lk ll lr lv}
      let _t3 = < _t1 _t2  ; Δ{lk ll lr lv}
      let _t3 = < _t1 _t2  ; Δ{rk rl rr rv}
      let _t3 = < _t1 _t2  ; Δ{rk rl rr rv}
      let _t3 = < _t1 _t2  ; Δ{rk rl rr rv}
      let _t3 = < _t1 _t2  ; Δ{rk rl rr rv}
      let _t3 = < _t2 0  ; Δ{k2 l r v2}
      let _t3 = < _t2 0  ; Δ{k2 l r v2}
      let _t3 = call mapNode$Int$Int k v mr r  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$Int$Int
      let _t3 = call mapNode$Int$Int rk rv mr rr  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$Int$Int
      let _t3 = call mapNode$Int$String k v mr r  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$Int$String
      let _t3 = call mapNode$Int$String rk rv mr rr  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$Int$String
      let _t3 = call mapNode$String$Int k v mr r  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$String$Int
      let _t3 = call mapNode$String$Int rk rv mr rr  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$String$Int
      let _t3 = call mapNode$String$String k v mr r  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$String$String
      let _t3 = call mapNode$String$String rk rv mr rr  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$String$String
      ret "none"  ; Δ{}
      ret "none"  ; Δ{}
      ret "none"  ; Δ{}
      ret "none"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret + _t1 _t2  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret call mapElemsAcc$String l _t1  ; Δ{_t1} · moves{_t1} · makes List$String
      ret call mapKeys$Int m  ; Δ{} · makes List$Int
      ret call mapKeys$String m  ; Δ{} · makes List$String
      ret call mapKeysAcc$Int l _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret call mapKeysAcc$String l _t1  ; Δ{_t1} · moves{_t1} · makes List$String
      ret call mapMember$String x m  ; Δ{}
      ret call mapNode$Int$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$Int$Int
      ret call mapNode$Int$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$Int$Int
      ret call mapNode$Int$Int k v l r  ; Δ{} · makes Map$Int$Int
      ret call mapNode$Int$Int lk lv ll _t1  ; Δ{_t1} · moves{_t1} · makes Map$Int$Int
      ret call mapNode$Int$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$Int$Int
      ret call mapNode$Int$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$Int$Int
      ret call mapNode$Int$Int rk rv _t1 rr  ; Δ{_t1} · moves{_t1} · makes Map$Int$Int
      ret call mapNode$Int$String k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$Int$String
      ret call mapNode$Int$String k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$Int$String
      ret call mapNode$Int$String k v l r  ; Δ{} · makes Map$Int$String
      ret call mapNode$Int$String lk lv ll _t1  ; Δ{_t1} · moves{_t1} · makes Map$Int$String
      ret call mapNode$Int$String mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$Int$String
      ret call mapNode$Int$String mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$Int$String
      ret call mapNode$Int$String rk rv _t1 rr  ; Δ{_t1} · moves{_t1} · makes Map$Int$String
      ret call mapNode$String$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      ret call mapNode$String$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      ret call mapNode$String$Int k v l r  ; Δ{} · makes Map$String$Int
      ret call mapNode$String$Int lk lv ll _t1  ; Δ{_t1} · moves{_t1} · makes Map$String$Int
      ret call mapNode$String$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$String$Int
      ret call mapNode$String$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$String$Int
      ret call mapNode$String$Int rk rv _t1 rr  ; Δ{_t1} · moves{_t1} · makes Map$String$Int
      ret call mapNode$String$String k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$String$String
      ret call mapNode$String$String k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$String$String
      ret call mapNode$String$String k v l r  ; Δ{} · makes Map$String$String
      ret call mapNode$String$String lk lv ll _t1  ; Δ{_t1} · moves{_t1} · makes Map$String$String
      ret call mapNode$String$String mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$String$String
      ret call mapNode$String$String mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$String$String
      ret call mapNode$String$String rk rv _t1 rr  ; Δ{_t1} · moves{_t1} · makes Map$String$String
      ret call mapRotL$Int$Int k v l r  ; Δ{} · makes Map$Int$Int
      ret call mapRotL$Int$String k v l r  ; Δ{} · makes Map$Int$String
      ret call mapRotL$String$Int k v l r  ; Δ{} · makes Map$String$Int
      ret call mapRotL$String$String k v l r  ; Δ{} · makes Map$String$String
      ret call mapSize m  ; Δ{}
      ret call mapToListAcc$String$Int l _t2  ; Δ{_t2 l} · moves{_t2 l} · makes List$tuple2$String$Int
      ret call setFromListAcc$Int rest _t0  ; Δ{_t0 rest} · moves{_t0 rest} · makes Set$Int
      ret call setFromListAcc$String rest _t0  ; Δ{_t0 rest} · moves{_t0 rest} · makes Set$String
      ret call show$Int n  ; Δ{n} · moves{n} · makes String
      ret call show$Int n  ; Δ{} · makes String
      ret case _t0 of
      ret case _t16 of
      ret case l of
      ret case l of
      ret case p of
      ret case p of
      ret case t of
      ret case t of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con MapBin 1 k v _t0 _t1  ; Δ{}
      ret con MapBin 1 k v _t0 _t1  ; Δ{}
      ret con MapBin 1 k v _t0 _t1  ; Δ{}
      ret con MapBin 1 k v _t0 _t1  ; Δ{}
      ret con MapTip  ; Δ{}
      ret con MapTip  ; Δ{}
      ret con MkSet _t0  ; Δ{_t0} · moves{_t0}
      ret con MkSet _t0  ; Δ{_t0} · moves{_t0}
      ret con MkSet _t0  ; Δ{_t0} · moves{_t0}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{} · makes Maybe$tuple3$Int$String$Map$Int$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple3$String$Int$Map$String$Int
      ret h  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t2 then
      ret if _t2 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret l  ; Δ{}
      ret l  ; Δ{}
      ret m  ; Δ{}
      ret m  ; Δ{}
      ret m  ; Δ{}
      ret s  ; Δ{}
      ret s  ; Δ{}
    (k, n) ->
    (k, n) ->
    Cons p rest ->
    Cons p rest ->
    Cons w rest ->
    Cons x rest ->
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just n ->
    Just n ->
    Just s ->
    Just s ->
    Just t ->
    Just t ->
    MapBin _ _ _ l r ->
    MapBin _ _ v l r ->
    MapBin _ k _ l r ->
    MapBin _ k _ l r ->
    MapBin _ k v l r ->
    MapBin _ k v l r ->
    MapBin _ k v l r ->
    MapBin _ k2 _ l r ->
    MapBin _ k2 _ l r ->
    MapBin _ k2 v l r ->
    MapBin _ k2 v l r ->
    MapBin _ k2 v l r ->
    MapBin _ k2 v l r ->
    MapBin _ k2 v l r ->
    MapBin _ k2 v l r ->
    MapBin _ lk lv ll lr ->
    MapBin _ lk lv ll lr ->
    MapBin _ lk lv ll lr ->
    MapBin _ lk lv ll lr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ rk rv rl rr ->
    MapBin _ rk rv rl rr ->
    MapBin _ rk rv rl rr ->
    MapBin _ rk rv rl rr ->
    MapBin h _ _ _ _ ->
    MapBin h k2 v2 l r ->
    MapBin h k2 v2 l r ->
    MapBin h k2 v2 l r ->
    MapBin h k2 v2 l r ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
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
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    else
    else
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+16  ; Δ{}
    let _dd0 = loadraw _p+24  ; Δ{}
    let _dd0 = loadraw _p+24  ; Δ{}
    let _dd0 = loadraw _p+24  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+16  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+32  ; Δ{}
    let _dd1 = loadraw _p+32  ; Δ{}
    let _dd1 = loadraw _p+32  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_Map _dd0  ; Δ{}
    let _dd2 = call axion_drop_Map _dd0  ; Δ{}
    let _dd2 = call axion_drop_Map$Int$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
    let _dd2 = loadraw _p+24  ; Δ{}
    let _dd2 = loadraw _p+32  ; Δ{}
    let _dd2 = loadraw _p+32  ; Δ{}
    let _dd2 = loadraw _p+32  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd3 = call axion_drop_Map _dd1  ; Δ{}
    let _dd3 = call axion_drop_Map$Int$String _dd1  ; Δ{}
    let _dd3 = call axion_drop_Map$String$Int _dd1  ; Δ{}
    let _dd3 = loadraw _p+32  ; Δ{}
    let _dd4 = call axion_drop_Map$String$String _dd2  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd5 = rtcall axion_str_drop _dd1  ; Δ{}
    let _dd6 = rtcall axion_str_drop _dd0  ; Δ{}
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
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + i 1  ; Δ{}
    let _t2 = * i 37  ; Δ{}
    let _t2 = + hl 1  ; Δ{}
    let _t2 = + hl 1  ; Δ{}
    let _t2 = + hl 1  ; Δ{}
    let _t2 = + hl 1  ; Δ{}
    let _t3 = < _t2 hr  ; Δ{}
    let _t3 = < _t2 hr  ; Δ{}
    let _t3 = < _t2 hr  ; Δ{}
    let _t3 = < _t2 hr  ; Δ{}
    let _t3 = mod _t2 101  ; Δ{}
    let _t4 = call show$Int i  ; Δ{} · makes String
    let _t5 = call mapInsert$Int$String _t3 _t4 m  ; Δ{_t4} · moves{_t4} · makes Map$Int$String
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
    ret call axion_drop_List$tuple2$Int$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$String _dd1  ; Δ{}
    ret call axion_drop_Map _dd1  ; Δ{}
    ret call axion_drop_Map _dd1  ; Δ{}
    ret call axion_drop_Map _dd2  ; Δ{}
    ret call axion_drop_Map$Int$Int _dd1  ; Δ{}
    ret call axion_drop_Map$Int$String _dd2  ; Δ{}
    ret call axion_drop_Map$String$Int _dd2  ; Δ{}
    ret call axion_drop_Map$String$String _dd3  ; Δ{}
    ret call axion_drop_tuple3$Int$String$Map$Int$String _dd0  ; Δ{}
    ret call axion_drop_tuple3$String$Int$Map$String$Int _dd0  ; Δ{}
    ret call build _t1 _t5  ; Δ{_t5} · moves{_t5} · makes Map$Int$String
    ret call mapRotR$Int$Int k v l r  ; Δ{} · makes Map$Int$Int
    ret call mapRotR$Int$String k v l r  ; Δ{} · makes Map$Int$String
    ret call mapRotR$String$Int k v l r  ; Δ{} · makes Map$String$Int
    ret call mapRotR$String$String k v l r  ; Δ{} · makes Map$String$String
    ret hl  ; Δ{}
    ret hl  ; Δ{}
    ret hl  ; Δ{}
    ret hl  ; Δ{}
    ret hr  ; Δ{}
    ret hr  ; Δ{}
    ret hr  ; Δ{}
    ret hr  ; Δ{}
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret m  ; Δ{}
  ; Δ{_t0 rest w}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t2 k r v}
  ; Δ{_t2 k r v}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{f}
  ; Δ{k l r v}
  ; Δ{k l r v}
  ; Δ{k r t v}
  ; Δ{k r t v}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v}
  ; Δ{k2 l r v}
  ; Δ{k2 l r v}
  ; Δ{k2 l r v}
  ; Δ{k2 l r v}
  ; Δ{k2 l r v}
  ; Δ{lk ll lr lv}
  ; Δ{lk ll lr lv}
  ; Δ{lk ll lr lv}
  ; Δ{lk ll lr lv}
  ; Δ{p rest}
  ; Δ{p rest}
  ; Δ{rk rl rr rv}
  ; Δ{rk rl rr rv}
  ; Δ{rk rl rr rv}
  ; Δ{rk rl rr rv}
  ; Δ{s}
  ; Δ{s}
  ; Δ{t2}
  ; Δ{t2}
  ; Δ{t}
  ; Δ{t}
  ; Δ{t}
  ; Δ{t}
  ; Δ{t}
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
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t11 : Maybe$Int
  drop _t12 : String
  drop _t2 : String
  drop _t2 : String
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
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_Map$Int$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_Map$String$Int _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+8  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dd7 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + hr 1  ; Δ{}
  let _t0 = + hr 1  ; Δ{}
  let _t0 = + hr 1  ; Δ{}
  let _t0 = + hr 1  ; Δ{}
  let _t0 = < hl hr  ; Δ{}
  let _t0 = < hl hr  ; Δ{}
  let _t0 = < hl hr  ; Δ{}
  let _t0 = < hl hr  ; Δ{}
  let _t0 = > i 200  ; Δ{}
  let _t0 = call mapDeleteMin$Int$String r  ; Δ{} · makes Maybe$tuple3$Int$String$Map$Int$String
  let _t0 = call mapDeleteMin$String$Int r  ; Δ{} · makes Maybe$tuple3$String$Int$Map$String$Int
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con MapTip  ; Δ{}
  let _t0 = con MapTip  ; Δ{}
  let _t0 = con MapTip  ; Δ{}
  let _t0 = con MapTip  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$tuple2$String$Int
  let _t0 = rtcall axion_strcat "to" ""  ; Δ{} · makes String
  let _t1 = < _t0 hl  ; Δ{}
  let _t1 = < _t0 hl  ; Δ{}
  let _t1 = < _t0 hl  ; Δ{}
  let _t1 = < _t0 hl  ; Δ{}
  let _t1 = con MkSet _t0  ; Δ{}
  let _t1 = con MkSet _t0  ; Δ{}
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "be" ""  ; Δ{_t0} · makes String
  let _t10 = call mapEmpty  ; Δ{_t9} · makes Map
  let _t11 = call mapLookup$String "to" c  ; Δ{c} · makes Maybe$Int
  let _t12 = call showMI _t11  ; Δ{_t11 c} · makes String
  let _t13 = putStrLn _t12  ; Δ{_t12 c}
  let _t2 = + 1 _t1  ; Δ{}
  let _t2 = + 1 _t1  ; Δ{}
  let _t2 = + 1 _t1  ; Δ{}
  let _t2 = + 1 _t1  ; Δ{}
  let _t2 = rtcall axion_strcat "be" ""  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Nil  ; Δ{_t0 _t1 _t2} · makes List$String
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t1 _t2 _t3} · moves{_t2 _t3} · makes List$String
  let _t5 = con Cons "to" _t4  ; Δ{_t0 _t1 _t4} · moves{_t4} · makes List$String
  let _t6 = con Cons "not" _t5  ; Δ{_t0 _t1 _t5} · moves{_t5} · makes List$String
  let _t7 = con Cons "or" _t6  ; Δ{_t0 _t1 _t6} · moves{_t6} · makes List$String
  let _t8 = con Cons _t1 _t7  ; Δ{_t0 _t1 _t7} · moves{_t1 _t7} · makes List$String
  let _t9 = con Cons _t0 _t8  ; Δ{_t0 _t8} · moves{_t0 _t8} · makes List$String
  let c = call countWords _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9} · makes Map$String$Int
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_Map _dd0  ; Δ{}
  ret call axion_drop_Map$Int$Int _dd0  ; Δ{}
  ret call axion_drop_Map$String$Int _dd0  ; Δ{}
  ret call mapElemsAcc$String m _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call mapFromListAcc$Int$String xs _t0  ; Δ{} · makes Map$Int$String
  ret call mapFromListAcc$String$String xs _t0  ; Δ{} · makes Map$String$String
  ret call mapKeysAcc$Int m _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret call mapKeysAcc$String m _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call mapToListAcc$String$Int m _t0  ; Δ{_t0} · moves{_t0} · makes List$tuple2$String$Int
  ret call setFromListAcc$Int xs _t1  ; Δ{} · makes Set$Int
  ret call setFromListAcc$String xs _t1  ; Δ{} · makes Set$String
  ret case _t0 of
  ret case _t0 of
  ret case _t13 of
  ret case l of
  ret case l of
  ret case l of
  ret case l of
  ret case lr of
  ret case lr of
  ret case lr of
  ret case lr of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case p of
  ret case p of
  ret case r of
  ret case r of
  ret case r of
  ret case r of
  ret case rl of
  ret case rl of
  ret case rl of
  ret case rl of
  ret case s of
  ret case s of
  ret case s of
  ret case s of
  ret case s of
  ret case s of
  ret case s of
  ret case s of
  ret case s of
  ret case ws of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con MapBin _t2 k v l r  ; Δ{} · makes Map$Int$Int
  ret con MapBin _t2 k v l r  ; Δ{} · makes Map$Int$String
  ret con MapBin _t2 k v l r  ; Δ{} · makes Map$String$Int
  ret con MapBin _t2 k v l r  ; Δ{} · makes Map$String$String
  ret con MapTip  ; Δ{}
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd5 then
  ret if _dd5 then
  ret if _dd5 then
  ret if _dd7 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$Int$String _p  =
axion_drop_List$tuple2$String$Int _p  =
axion_drop_List$tuple2$String$String _p  =
axion_drop_Map _p  =
axion_drop_Map$Int _p  =
axion_drop_Map$Int$Int _p  =
axion_drop_Map$Int$String _p  =
axion_drop_Map$String _p  =
axion_drop_Map$String$Int _p  =
axion_drop_Map$String$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_Maybe$tuple3$Int$String$Map$Int$String _p  =
axion_drop_Maybe$tuple3$String$Int$Map$String$Int _p  =
axion_drop_Set _p  =
axion_drop_Set$Int _p  =
axion_drop_Set$String _p  =
axion_drop_tuple2$Int$String _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple3$Int$String$Map$Int$String _p  =
axion_drop_tuple3$String$Int$Map$String$Int _p  =
build i m  =
countWords ws m  =
main  =
map$$pairText xs  =
map$$pairText$own0 xs  =
mapBalance$Int$Int k v l r  =
mapBalance$Int$String k v l r  =
mapBalance$String$Int k v l r  =
mapBalance$String$String k v l r  =
mapDelete$Int$String k m  =
mapDelete$String$Int k m  =
mapDeleteMin$Int$String m  =
mapDeleteMin$String$Int m  =
mapElems$String m  =
mapElemsAcc$String m acc  =
mapEmpty  =
mapFromList$Int$String xs  =
mapFromList$String$String xs  =
mapFromListAcc$Int$String xs m  =
mapFromListAcc$String$String xs m  =
mapGlue$Int$String l r  =
mapGlue$String$Int l r  =
mapHeight m  =
mapInsert$Int$Int k v m  =
mapInsert$Int$String k v m  =
mapInsert$String$Int k v m  =
mapInsert$String$String k v m  =
mapKeys$Int m  =
mapKeys$String m  =
mapKeysAcc$Int m acc  =
mapKeysAcc$String m acc  =
mapLookup$Int$String k m  =
mapLookup$Int$String$own1 k m  =
mapLookup$String k m  =
mapLookup$String$String k m  =
mapMember$Int k m  =
mapMember$String k m  =
mapNode$Int$Int k v l r  =
mapNode$Int$String k v l r  =
mapNode$String$Int k v l r  =
mapNode$String$String k v l r  =
mapRotL$Int$Int k v l r  =
mapRotL$Int$String k v l r  =
mapRotL$String$Int k v l r  =
mapRotL$String$String k v l r  =
mapRotLR$Int$Int k v rk rv l rl rr  =
mapRotLR$Int$String k v rk rv l rl rr  =
mapRotLR$String$Int k v rk rv l rl rr  =
mapRotLR$String$String k v rk rv l rl rr  =
mapRotR$Int$Int k v l r  =
mapRotR$Int$String k v l r  =
mapRotR$String$Int k v l r  =
mapRotR$String$String k v l r  =
mapRotRL$Int$Int k v lk lv ll lr r  =
mapRotRL$Int$String k v lk lv ll lr r  =
mapRotRL$String$Int k v lk lv ll lr r  =
mapRotRL$String$String k v lk lv ll lr r  =
mapSize m  =
mapToList$String$Int m  =
mapToListAcc$String$Int m acc  =
pairText p  =
pairText$own0 p  =
setDelete$String x s  =
setFromList$Int xs  =
setFromList$String xs  =
setFromListAcc$Int xs s  =
setFromListAcc$String xs s  =
setInsert$Int x s  =
setInsert$String x s  =
setMember$String x s  =
setSize s  =
setToList$Int s  =
setToList$Int$own0 s  =
setToList$String s  =
setToList$String$own0 s  =
show$Bool x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
showMI m  =
showMI$own0 m  =
showMS m  =
showMS$own0 m  =

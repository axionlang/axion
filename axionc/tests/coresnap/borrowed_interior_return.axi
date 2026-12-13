


































                                      drop _t54 : Maybe$String
                                      drop _t55 : String
                                      drop t : Tree$String$String
                                      let _d1000000 = putStrLn _t55  ; Δ{_t55}
                                      let _t54 = call findT$String$String "q" t  ; Δ{t} · makes Maybe$String
                                      let _t55 = call orNone _t54  ; Δ{_t54} · makes String
                                      ret _d1000000  ; Δ{}
                                    _ ->
                                  drop _t51 : Maybe$String
                                  drop _t52 : String
                                  let _t51 = call findT$String$String "c" t  ; Δ{t} · makes Maybe$String
                                  let _t52 = call orNone _t51  ; Δ{_t51 t} · makes String
                                  let _t53 = putStrLn _t52  ; Δ{_t52 t}
                                  ret case _t53 of
                                _ ->
                              drop _t48 : Maybe$String
                              drop _t49 : String
                              let _t42 = rtcall axion_strcat "B" ""  ; Δ{} · makes String
                              let _t43 = rtcall axion_strcat "A" ""  ; Δ{_t42} · makes String
                              let _t44 = rtcall axion_strcat "C" ""  ; Δ{_t42 _t43} · makes String
                              let _t45 = con Leaf  ; Δ{_t42 _t43 _t44} · makes Tree$String$String
                              let _t46 = call insertT$String$String "c" _t44 _t45  ; Δ{_t42 _t43 _t44 _t45} · moves{_t44 _t45} · makes Tree$String$String
                              let _t47 = call insertT$String$String "a" _t43 _t46  ; Δ{_t42 _t43 _t46} · moves{_t43 _t46} · makes Tree$String$String
                              let _t48 = call findT$String$String "a" t  ; Δ{t} · makes Maybe$String
                              let _t49 = call orNone _t48  ; Δ{_t48 t} · makes String
                              let _t50 = putStrLn _t49  ; Δ{_t49 t}
                              let t = call insertT$String$String "b" _t42 _t47  ; Δ{_t42 _t47} · moves{_t42 _t47} · makes Tree$String$String
                              ret case _t50 of
                            _ ->
                          drop _t39 : Maybe$String
                          drop _t40 : String
                          drop ws : List$String
                          let _t39 = call grabHead$String ws  ; Δ{ws} · makes Maybe$String
                          let _t40 = call orNone _t39  ; Δ{_t39} · makes String
                          let _t41 = putStrLn _t40  ; Δ{_t40}
                          ret case _t41 of
                        _ ->
                      drop _t29
                      drop _t29 : Maybe$Int
                      drop _t30 : String
                      drop _t36 : Maybe$String
                      drop _t37 : String
                      let _d1000001 = putStrLn _t30  ; Δ{_t30}
                      let _t30 = call show$Int n  ; Δ{n} · moves{n} · makes String
                      let _t32 = rtcall axion_strcat "x" "1"  ; Δ{} · makes String
                      let _t33 = rtcall axion_strcat "y" "2"  ; Δ{_t32} · makes String
                      let _t34 = con Nil  ; Δ{_t32 _t33} · makes List$String
                      let _t35 = con Cons _t33 _t34  ; Δ{_t32 _t33 _t34} · moves{_t33 _t34} · makes List$String
                      let _t36 = call firstOf$String ws  ; Δ{ws} · makes Maybe$String
                      let _t37 = call orNone _t36  ; Δ{_t36 ws} · makes String
                      let _t38 = putStrLn _t37  ; Δ{_t37 ws}
                      let ws = con Cons _t32 _t35  ; Δ{_t32 _t35} · moves{_t32 _t35} · makes List$String
                      ret _d1000001  ; Δ{}
                      ret case _t38 of
                      ret putStrLn "no"  ; Δ{}
                    Just n ->
                    Nothing ->
                    _ ->
                  drop _t28 : List$tuple2$Int$Int
                  let _t24 = tuple 1 10  ; Δ{} · makes heap
                  let _t25 = tuple 2 20  ; Δ{_t24} · makes heap
                  let _t26 = con Nil  ; Δ{_t24 _t25} · makes List$tuple2$Int$Int
                  let _t27 = con Cons _t25 _t26  ; Δ{_t24 _t25 _t26} · moves{_t25 _t26} · makes List$tuple2$Int$Int
                  let _t28 = con Cons _t24 _t27  ; Δ{_t24 _t27} · moves{_t24 _t27} · makes List$tuple2$Int$Int
                  let _t29 = call lookupE$Int 2 _t28  ; Δ{_t28} · makes Maybe$Int
                  let _t31 = case _t29 of
                  ret case _t31 of
                _ ->
              drop _t21 : Maybe$String
              drop _t22 : String
              drop named : List$tuple2$String$String
              let _t21 = call lookupE$String$String "zz" named  ; Δ{named} · makes Maybe$String
              let _t22 = call orNone _t21  ; Δ{_t21} · makes String
              let _t23 = putStrLn _t22  ; Δ{_t22}
              ret case _t23 of
            _ ->
            drop b : String
            drop b : String
            drop b : String
            drop b : String
            drop rest : List$tuple2$Int$String
            drop rest : List$tuple2$String$String
            let $borrowcopy0 = rtcall axion_strcat b ""  ; Δ{p rest} · makes String
            let $borrowcopy0 = rtcall axion_strcat b ""  ; Δ{p rest} · makes String
            let $borrowcopy0 = rtcall axion_strcat b ""  ; Δ{} · makes String
            let $borrowcopy0 = rtcall axion_strcat b ""  ; Δ{} · makes String
            ret call lookupE k rest  ; Δ{} · makes Maybe
            ret call lookupE$Int k rest  ; Δ{} · makes Maybe
            ret call lookupE$String$String k rest  ; Δ{} · makes Maybe$String
            ret call lookupE$String$String$own1 k rest  ; Δ{p rest} · moves{rest} · makes Maybe$String
            ret call lookupI k rest  ; Δ{} · makes Maybe
            ret call lookupI$String k rest  ; Δ{} · makes Maybe$String
            ret call lookupI$String$own1 k rest  ; Δ{p rest} · moves{rest} · makes Maybe$String
            ret con Just $borrowcopy0  ; Δ{$borrowcopy0 p} · moves{$borrowcopy0}
            ret con Just $borrowcopy0  ; Δ{$borrowcopy0 p} · moves{$borrowcopy0} · makes Maybe$String
            ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
            ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
            ret con Just b  ; Δ{}
            ret con Just b  ; Δ{}
            ret con Just b  ; Δ{}
          drop _t18 : Maybe$String
          drop _t19 : String
          drop a : String
          drop k2 : String
          drop l : Tree$String$String
          drop l : Tree$String$String
          drop p : tuple2$Int$String skip{1}
          drop p : tuple2$String$String skip{0 1}
          drop r : Tree$String$String
          drop v : String
          drop v : String
          drop v2 : String
          else
          else
          else
          else
          else
          else
          else
          let $borrowcopy0 = rtcall axion_strcat v ""  ; Δ{l r v} · makes String
          let $borrowcopy0 = rtcall axion_strcat v ""  ; Δ{} · makes String
          let _t0 = == a k  ; Δ{p rest}
          let _t0 = == a k  ; Δ{}
          let _t0 = == a k  ; Δ{}
          let _t0 = == a k  ; Δ{}
          let _t0 = == a k  ; Δ{}
          let _t0 = rtcall axion_str_cmp a k  ; Δ{p rest}
          let _t0 = rtcall axion_str_cmp a k  ; Δ{}
          let _t1 = == _t0 0  ; Δ{p rest}
          let _t1 = == _t0 0  ; Δ{}
          let _t12 = rtcall axion_strcat "v" "1"  ; Δ{} · makes String
          let _t13 = tuple "k1" _t12  ; Δ{_t12} · moves{_t12} · makes heap
          let _t14 = rtcall axion_strcat "v" "2"  ; Δ{_t13} · makes String
          let _t15 = tuple "k2" _t14  ; Δ{_t13 _t14} · moves{_t14} · makes heap
          let _t16 = con Nil  ; Δ{_t13 _t15} · makes List$tuple2$String$String
          let _t17 = con Cons _t15 _t16  ; Δ{_t13 _t15 _t16} · moves{_t15 _t16} · makes List$tuple2$String$String
          let _t18 = call lookupE$String$String "k1" named  ; Δ{named} · makes Maybe$String
          let _t19 = call orNone _t18  ; Δ{_t18 named} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19 named}
          let _t5 = call insertT k v r  ; Δ{k2 l r v2} · moves{r} · makes Tree
          let _t7 = call insertT$String$String k v r  ; Δ{k2 l r v2} · moves{r} · makes Tree$String$String
          let named = con Cons _t13 _t17  ; Δ{_t13 _t17} · moves{_t13 _t17} · makes List$tuple2$String$String
          ret call findT k r  ; Δ{} · makes Maybe
          ret call findT$String$String k r  ; Δ{} · makes Maybe$String
          ret call findT$String$String$own1 k r  ; Δ{r} · moves{r} · makes Maybe$String
          ret case _t20 of
          ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
          ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
          ret con Just v  ; Δ{}
          ret con Node l k v r  ; Δ{k2 l r v2} · moves{l r}
          ret con Node l k v r  ; Δ{l r} · moves{l r}
          ret con Node l k2 v2 _t5  ; Δ{_t5 k2 l v2} · moves{_t5 k2 l v2}
          ret con Node l k2 v2 _t7  ; Δ{_t7 k2 l v2} · moves{_t7 k2 l v2}
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t1 then
          ret if _t1 then
        (a, b) ->
        (a, b) ->
        (a, b) ->
        (a, b) ->
        (a, b) ->
        (a, b) ->
        (a, b) ->
        _ ->
        drop k2 : String
        drop k2 : String
        drop r : Tree$String$String
        drop v : String
        else
        else
        else
        else
        else
        let _t1 = < k2 k  ; Δ{}
        let _t2 = rtcall axion_str_cmp k2 k  ; Δ{k2 l r v}
        let _t2 = rtcall axion_str_cmp k2 k  ; Δ{}
        let _t3 = < _t2 0  ; Δ{l r v}
        let _t3 = < _t2 0  ; Δ{}
        let _t3 = call insertT k v l  ; Δ{k2 l r v2} · moves{l} · makes Tree
        let _t4 = < k2 k  ; Δ{k2 l r v2}
        let _t4 = call insertT$String$String k v l  ; Δ{k2 l r v2} · moves{l} · makes Tree$String$String
        let _t5 = rtcall axion_str_cmp k2 k  ; Δ{k2 l r v2}
        let _t6 = < _t5 0  ; Δ{k2 l r v2}
        ret call findT k l  ; Δ{} · makes Maybe
        ret call findT$String$String k l  ; Δ{} · makes Maybe$String
        ret call findT$String$String$own1 k l  ; Δ{l} · moves{l} · makes Maybe$String
        ret con Node _t3 k2 v2 r  ; Δ{_t3 k2 r v2} · moves{_t3 k2 r v2}
        ret con Node _t4 k2 v2 r  ; Δ{_t4 k2 r v2} · moves{_t4 k2 r v2}
        ret if _t1 then
        ret if _t3 then
        ret if _t3 then
        ret if _t4 then
        ret if _t6 then
      drop _t10 : String
      drop _t9 : Maybe$String
      drop m
      drop m
      drop s : String
      drop t
      drop t
      drop t
      drop t
      drop t : Tree$String$String
      drop t : Tree$String$String
      drop tbl : List$tuple2$Int$String
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$tuple2$String$String
      drop y : String
      drop ys : List$String
      else
      else
      else
      else
      else
      let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{y} · makes String
      let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
      let $fieldcopy0 = rtcall axion_strcat s ""  ; Δ{s} · makes String
      let $fieldcopy0 = rtcall axion_strcat s ""  ; Δ{} · makes String
      let _t0 = < k k2  ; Δ{}
      let _t0 = con Leaf  ; Δ{t}
      let _t0 = con Leaf  ; Δ{t}
      let _t0 = rtcall axion_str_cmp k k2  ; Δ{k2 l r v}
      let _t0 = rtcall axion_str_cmp k k2  ; Δ{}
      let _t1 = < _t0 0  ; Δ{k2 l r v}
      let _t1 = < _t0 0  ; Δ{}
      let _t1 = con Leaf  ; Δ{t}
      let _t1 = con Leaf  ; Δ{t}
      let _t10 = call orNone _t9  ; Δ{_t9} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10}
      let _t2 = < k k2  ; Δ{k2 l r v2}
      let _t2 = rtcall axion_str_cmp k k2  ; Δ{k2 l r v2}
      let _t3 = < _t2 0  ; Δ{k2 l r v2}
      let _t9 = call lookupI$String 3 tbl  ; Δ{tbl} · makes Maybe$String
      ret "none"  ; Δ{}
      ret "none"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret case _t11 of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
      ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
      ret con Just y  ; Δ{}
      ret con Node _t0 k v _t1  ; Δ{}
      ret con Node _t0 k v _t1  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret if _t0 then
      ret if _t1 then
      ret if _t1 then
      ret if _t2 then
      ret if _t3 then
    Cons p rest ->
    Cons p rest ->
    Cons p rest ->
    Cons p rest ->
    Cons p rest ->
    Cons p rest ->
    Cons p rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just s ->
    Just s ->
    Leaf ->
    Leaf ->
    Leaf ->
    Leaf ->
    Leaf ->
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
    Node l k2 v r ->
    Node l k2 v r ->
    Node l k2 v r ->
    Node l k2 v2 r ->
    Node l k2 v2 r ->
    Nothing ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_Tree _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
    let _dd2 = loadraw _p+16  ; Δ{}
    let _dd2 = loadraw _p+24  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd3 = loadraw _p+24  ; Δ{}
    let _dd3 = rtcall axion_str_drop _dd1  ; Δ{}
    let _dd4 = call axion_drop_Tree _dd0  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd2  ; Δ{}
    let _dd5 = rtcall axion_str_drop _dd1  ; Δ{}
    let _dd6 = call axion_drop_Tree$String$String _dd0  ; Δ{}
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
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$String _dd1  ; Δ{}
    ret call axion_drop_Tree _dd1  ; Δ{}
    ret call axion_drop_Tree _dd2  ; Δ{}
    ret call axion_drop_Tree$String$String _dd3  ; Δ{}
  ; Δ{_t29}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v}
  ; Δ{l r v}
  ; Δ{named}
  ; Δ{p rest}
  ; Δ{p rest}
  ; Δ{p rest}
  ; Δ{p rest}
  ; Δ{tbl}
  ; Δ{t}
  ; Δ{t}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t6 : Maybe$String
  drop _t7 : String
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
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dd7 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = rtcall axion_strcat "one" "!"  ; Δ{} · makes String
  let _t1 = tuple 1 _t0  ; Δ{_t0} · moves{_t0} · makes heap
  let _t2 = rtcall axion_strcat "two" "!"  ; Δ{_t1} · makes String
  let _t3 = tuple 2 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes heap
  let _t4 = con Nil  ; Δ{_t1 _t3} · makes List$tuple2$Int$String
  let _t5 = con Cons _t3 _t4  ; Δ{_t1 _t3 _t4} · moves{_t3 _t4} · makes List$tuple2$Int$String
  let _t6 = call lookupI$String 2 tbl  ; Δ{tbl} · makes Maybe$String
  let _t7 = call orNone _t6  ; Δ{_t6 tbl} · makes String
  let _t8 = putStrLn _t7  ; Δ{_t7 tbl}
  let tbl = con Cons _t1 _t5  ; Δ{_t1 _t5} · moves{_t1 _t5} · makes List$tuple2$Int$String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret call grabHead xs  ; Δ{} · makes Maybe
  ret call grabHead$String xs  ; Δ{} · makes Maybe$String
  ret case _t8 of
  ret case m of
  ret case m of
  ret case t of
  ret case t of
  ret case t of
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
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd5 then
  ret if _dd7 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_List$tuple2$Int$String _p  =
axion_drop_List$tuple2$String$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_Tree _p  =
axion_drop_Tree$String _p  =
axion_drop_Tree$String$String _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$Int$String _p  =
axion_drop_tuple2$String$String _p  =
findT k t  =
findT$String$String k t  =
findT$String$String$own1 k t  =
firstOf xs  =
firstOf$String xs  =
grabHead xs  =
grabHead$String xs  =
grabHead$String$own0 xs  =
insertT k v t  =
insertT$String$String k v t  =
lookupE k xs  =
lookupE$Int k xs  =
lookupE$String$String k xs  =
lookupE$String$String$own1 k xs  =
lookupI k xs  =
lookupI$String k xs  =
lookupI$String$own1 k xs  =
main  =
orNone m  =
orNone$own0 m  =
show$Int x  =

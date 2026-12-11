





































































                                          drop _t61 : List$tuple2$String$String
                                          drop _t86 : String
                                          drop d : Doc
                                          drop v : List$String
                                          let _d1000000 = putStrLn _t86  ; Δ{_t86 e}
                                          let _t77 = call capture 10 v  ; Δ{d e v}
                                          let _t78 = call partial v  ; Δ{d e v}
                                          let _t79 = + _t77 _t78  ; Δ{d e v}
                                          let _t80 = call selfCap v  ; Δ{d e v}
                                          let _t81 = + _t79 _t80  ; Δ{d e}
                                          let _t82 = call docCap 5 d  ; Δ{d e}
                                          let _t83 = + _t81 _t82  ; Δ{d e}
                                          let _t84 = call docCap 5 d  ; Δ{d e}
                                          let _t85 = + _t83 _t84  ; Δ{e}
                                          let _t86 = showInt _t85  ; Δ{e} · makes String
                                          ret _d1000000  ; Δ{e}
                                        _ ->
                                      drop _t75 : String
                                      let _t65 = con Nil  ; Δ{e v} · makes List$String
                                      let _t66 = con Cons "de" _t65  ; Δ{_t65 e v} · moves{_t65} · makes List$String
                                      let _t67 = con Cons "abc" _t66  ; Δ{_t66 e v} · moves{_t66} · makes List$String
                                      let _t68 = call lens d  ; Δ{d e v}
                                      let _t69 = call lens d  ; Δ{d e v}
                                      let _t70 = + _t68 _t69  ; Δ{d e v}
                                      let _t71 = call sumWith$$hoflam14 v  ; Δ{d e v}
                                      let _t72 = + _t70 _t71  ; Δ{d e v}
                                      let _t73 = call sumWith$$hoflam16 v  ; Δ{d e v}
                                      let _t74 = + _t72 _t73  ; Δ{d e v}
                                      let _t75 = showInt _t74  ; Δ{d e v} · makes String
                                      let _t76 = putStrLn _t75  ; Δ{_t75 d e v}
                                      let d = con Doc _t67 1  ; Δ{_t67 e v} · moves{_t67} · makes Doc
                                      ret case _t76 of
                                    _ ->
                                  drop _t62 : List$String
                                  drop _t63 : String
                                  drop e : Env skip{0}
                                  let _t61 = field names e  ; Δ{e v}
                                  let _t62 = call map$$binding _t61  ; Δ{e v} · makes List$String
                                  let _t63 = rtcall axion_str_join "" _t62  ; Δ{_t62 e v} · makes String
                                  let _t64 = putStrLn _t63  ; Δ{_t63 e v}
                                  ret case _t64 of
                                _ ->
                              drop _t56 : List$Int
                              drop _t59 : String
                              let _t50 = con Nil  ; Δ{e} · makes List$String
                              let _t51 = con Cons "c" _t50  ; Δ{_t50 e} · moves{_t50} · makes List$String
                              let _t52 = call sumWith$$strLen2 v  ; Δ{e v}
                              let _t53 = call twice v  ; Δ{e v}
                              let _t54 = + _t52 _t53  ; Δ{e v}
                              let _t56 = call map$$strLen2 v  ; Δ{e v} · makes List$Int
                              let _t57 = call length _t56  ; Δ{_t56 e v}
                              let _t58 = + _t54 _t57  ; Δ{e v}
                              let _t59 = showInt _t58  ; Δ{e v} · makes String
                              let _t60 = putStrLn _t59  ; Δ{_t59 e v}
                              let v = con Cons "ab" _t51  ; Δ{_t51 e} · moves{_t51} · makes List$String
                              ret case _t60 of
                            _ ->
                          drop _t47 : List$String
                          drop _t48 : String
                          let _t47 = call consumeds b  ; Δ{b e} · moves{b} · makes List$String
                          let _t48 = rtcall axion_str_join "," _t47  ; Δ{_t47 e} · makes String
                          let _t49 = putStrLn _t48  ; Δ{_t48 e}
                          ret case _t49 of
                        _ ->
                      drop _t45 : String
                      let _t38 = con Nil  ; Δ{e} · makes List$String
                      let _t39 = con Cons "" _t38  ; Δ{_t38 e} · moves{_t38} · makes List$String
                      let _t40 = con Cons "cde" _t39  ; Δ{_t39 e} · moves{_t39} · makes List$String
                      let _t41 = con Cons "ab" _t40  ; Δ{_t40 e} · moves{_t40} · makes List$String
                      let _t42 = call weigh b  ; Δ{b e}
                      let _t43 = call weigh b  ; Δ{b e}
                      let _t44 = + _t42 _t43  ; Δ{b e}
                      let _t45 = showInt _t44  ; Δ{b e} · makes String
                      let _t46 = putStrLn _t45  ; Δ{_t45 b e}
                      let b = con Bag _t41 4  ; Δ{_t41 e} · moves{_t41} · makes Bag
                      ret case _t46 of
                    _ ->
                  drop _t36 : String
                  let _t36 = call showEnv e  ; Δ{e} · makes String
                  let _t37 = putStrLn _t36  ; Δ{_t36 e}
                  ret case _t37 of
                _ ->
              drop _t34 : String
              let _t29 = tuple "x" "1"  ; Δ{} · makes heap
              let _t30 = tuple "y" "22"  ; Δ{_t29} · makes heap
              let _t31 = con Nil  ; Δ{_t29 _t30} · makes List$tuple2$String$String
              let _t32 = con Cons _t30 _t31  ; Δ{_t29 _t30 _t31} · moves{_t30 _t31} · makes List$tuple2$String$String
              let _t33 = con Cons _t29 _t32  ; Δ{_t29 _t32} · moves{_t29 _t32} · makes List$tuple2$String$String
              let _t34 = call showEnv e  ; Δ{e} · makes String
              let _t35 = putStrLn _t34  ; Δ{_t34 e}
              let e = con Env _t33 3  ; Δ{_t33} · moves{_t33} · makes Env
              ret case _t35 of
            _ ->
          drop _t27 : String
          drop j : Json
          let _t24 = call size j  ; Δ{j}
          let _t25 = call size j  ; Δ{j}
          let _t26 = + _t24 _t25  ; Δ{}
          let _t27 = showInt _t26  ; Δ{} · makes String
          let _t28 = putStrLn _t27  ; Δ{_t27}
          ret case _t28 of
        _ ->
        let _dd0 = loadraw _p+8  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        ret 0  ; Δ{}
        ret call axion_drop_List$Json _dd0  ; Δ{}
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : List$String
      drop _t1 : String
      drop _t2 : String
      drop _t22 : String
      drop _t3 : String
      drop _t4 : List$String
      drop _t5 : String
      drop _t6 : String
      drop b
      drop d
      drop j
      drop j
      drop j
      drop j : Json
      drop p : tuple2$String$Json skip{1}
      drop s : String
      drop x : String
      drop x : String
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
      else
      let _d1000000 = rtcall axion_str_len s  ; Δ{s}
      let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
      let _d1000000 = rtcall axion_strcat k _t0  ; Δ{_t0} · makes String
      let _d1000000 = rtcall axion_strcat k _t1  ; Δ{_t1} · makes String
      let _d1000001 = rtcall axion_strcat "{" _t3  ; Δ{_t3} · makes String
      let _d1000002 = rtcall axion_strcat "[" _t6  ; Δ{_t6} · makes String
      let _dd1 = == _tag 3  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t0 = call addMember z y  ; Δ{}
      let _t0 = call addMember$own1 z y  ; Δ{y ys} · moves{y}
      let _t0 = call big _cap0 x  ; Δ{}
      let _t0 = call binding y  ; Δ{} · makes String
      let _t0 = call foldr$$addLen 0 ss  ; Δ{}
      let _t0 = call foldr$$addLen z ys  ; Δ{}
      let _t0 = call foldr$$cons2 z ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call hoflam12 x  ; Δ{}
      let _t0 = call hoflam14 x  ; Δ{}
      let _t0 = call hoflam16 x  ; Δ{}
      let _t0 = call hoflamcap0 _cap0 x  ; Δ{}
      let _t0 = call hoflamcap1 _cap0 x  ; Δ{}
      let _t0 = call hoflamcap2 _cap0 x  ; Δ{}
      let _t0 = call hoflamcap3 _cap0 x  ; Δ{rest x}
      let _t0 = call hoflamcap3 _cap0 x  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call map$$size xs  ; Δ{} · makes List$Int
      let _t0 = call map$$size$own0 xs  ; Δ{xs} · moves{xs} · makes List$Int
      let _t0 = call member y  ; Δ{} · makes String
      let _t0 = call render v  ; Δ{} · makes String
      let _t0 = call render y  ; Δ{} · makes String
      let _t0 = call size y  ; Δ{}
      let _t0 = call size$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = call strLen2 x  ; Δ{rest x}
      let _t0 = call strLen2 x  ; Δ{}
      let _t0 = call strLen2 y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = call sumWith$$hoflamcap3 k ws  ; Δ{}
      let _t0 = call sumWith$$hoflamcap3$own1 k ws  ; Δ{ws} · moves{ws}
      let _t0 = con Nil  ; Δ{ss} · makes List$String
      let _t0 = rtcall axion_str_len k  ; Δ{p}
      let _t0 = rtcall axion_str_len k  ; Δ{}
      let _t0 = rtcall axion_strcat "=" v  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
      let _t1 = + acc _t0  ; Δ{p}
      let _t1 = + acc _t0  ; Δ{}
      let _t1 = call map$$binding ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflam10 ws  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$member ms  ; Δ{} · makes List$String
      let _t1 = call map$$member ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$render ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$size ys  ; Δ{} · makes List$Int
      let _t1 = call map$$size$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$strLen2 ys  ; Δ{} · makes List$Int
      let _t1 = call sum$own0 _t0  ; Δ{_t0} · moves{_t0}
      let _t1 = call sum$own0 _t0  ; Δ{_t0} · moves{_t0}
      let _t1 = call sumWith$$big _cap0 rest  ; Δ{}
      let _t1 = call sumWith$$hoflam12 rest  ; Δ{}
      let _t1 = call sumWith$$hoflam14 rest  ; Δ{}
      let _t1 = call sumWith$$hoflam16 rest  ; Δ{}
      let _t1 = call sumWith$$hoflamcap0 _cap0 rest  ; Δ{}
      let _t1 = call sumWith$$hoflamcap1 _cap0 rest  ; Δ{}
      let _t1 = call sumWith$$hoflamcap2 _cap0 rest  ; Δ{}
      let _t1 = call sumWith$$hoflamcap3 _cap0 rest  ; Δ{}
      let _t1 = call sumWith$$hoflamcap3$own1 _cap0 rest  ; Δ{rest} · moves{rest}
      let _t1 = call sumWith$$strLen2 rest  ; Δ{}
      let _t1 = call sumWith$$strLen2$own0 rest  ; Δ{rest} · moves{rest}
      let _t1 = rtcall axion_strcat ":" _t0  ; Δ{_t0} · makes String
      let _t2 = call size v  ; Δ{}
      let _t2 = call size$own0 v  ; Δ{p}
      let _t2 = call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
      let _t2 = rtcall axion_str_join "," _t1  ; Δ{_t1} · makes String
      let _t22 = call render j  ; Δ{j} · makes String
      let _t23 = putStrLn _t22  ; Δ{_t22 j}
      let _t3 = + n _t2  ; Δ{}
      let _t3 = rtcall axion_strcat _t2 "}"  ; Δ{_t2} · makes String
      let _t4 = call map$$render xs  ; Δ{} · makes List$String
      let _t4 = call sumWith$$hoflam12 ws  ; Δ{}
      let _t5 = rtcall axion_str_join "," _t4  ; Δ{_t4} · makes String
      let _t6 = rtcall axion_strcat _t5 "]"  ; Δ{_t5} · makes String
      ret + 1 _t0  ; Δ{}
      ret + 1 _t1  ; Δ{}
      ret + 1 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 n  ; Δ{}
      ret + _t0 n  ; Δ{}
      ret + _t1 _t2  ; Δ{p}
      ret + _t1 _t2  ; Δ{}
      ret + _t3 _t4  ; Δ{}
      ret + n _t0  ; Δ{}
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
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000002  ; Δ{_d1000002} · moves{_d1000002}
      ret call addLen y _t0  ; Δ{}
      ret call axion_drop_List$tuple2$String$Json _dd2  ; Δ{}
      ret call cons2 y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$String
      ret call foldl$$addMember 1 ms  ; Δ{}
      ret call foldl$$addMember _t0 ys  ; Δ{}
      ret call foldl$$addMember$own1 1 ms  ; Δ{ms} · moves{ms}
      ret call foldl$$addMember$own1 _t0 ys  ; Δ{ys} · moves{ys}
      ret call foldr$$cons2 _t0 ss  ; Δ{_t0 ss} · moves{_t0 ss} · makes List$String
      ret case _t23 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _dd1 then
      ret rtcall axion_str_len s  ; Δ{}
      ret showInt n  ; Δ{} · makes String
      ret z  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
    (k, v) ->
    (k, v) ->
    (k, v) ->
    (k, v) ->
    Bag ss n ->
    Bag ss n ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
    Cons x rest ->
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
    Doc ws n ->
    Doc ws n ->
    Doc ws n ->
    JArr xs ->
    JArr xs ->
    JArr xs ->
    JNum n ->
    JNum n ->
    JNum n ->
    JObj ms ->
    JObj ms ->
    JObj ms ->
    JStr s ->
    JStr s ->
    JStr s ->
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
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    else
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
    let _dd2 = call axion_drop_Json _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Json _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd3 = == _tag 2  ; Δ{}
    let _dd4 = loadraw _p+8  ; Δ{}
    let _dd5 = rtcall axion_str_drop _dd4  ; Δ{}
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
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Json _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$Json _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$String _dd1  ; Δ{}
    ret if _dd3 then
   --> axionc/tests/fixtures/hof_borrowed_field.axi:65:16
   |
   |                ^ this is `foldr` with a function of the element and the rest's result
  ; Δ{b e}
  ; Δ{d e v}
  ; Δ{e v}
  ; Δ{e v}
  ; Δ{e}
  ; Δ{e}
  ; Δ{e}
  ; Δ{j}
  ; Δ{j}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t1 : List$String
  drop _t2 : String
  drop _t20 : String
  drop _t4 : String
  drop _t5 : String
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = rtcall axion_strcat _t2 _t5  ; Δ{_t2 _t5} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_Json _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd6 = == _tag 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call sumWith$$big 1 v  ; Δ{}
  let _t0 = call sumWith$$hoflamcap0 n v  ; Δ{}
  let _t0 = call sumWith$$hoflamcap2 v v  ; Δ{}
  let _t0 = call sumWith$$hoflamcap2 v v  ; Δ{}
  let _t0 = call sumWith$$strLen2 v  ; Δ{}
  let _t0 = con JNum 1  ; Δ{} · makes Json
  let _t0 = field names e  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len w  ; Δ{}
  let _t0 = rtcall axion_str_len w  ; Δ{}
  let _t1 = call length v  ; Δ{}
  let _t1 = call map$$binding _t0  ; Δ{} · makes List$String
  let _t1 = call sumWith$$big 2 v  ; Δ{}
  let _t1 = call sumWith$$hoflamcap1 n v  ; Δ{}
  let _t1 = call sumWith$$strLen2 v  ; Δ{}
  let _t1 = call sumWith$$strLen2 v  ; Δ{}
  let _t1 = call sumWith$$strLen2$own0 v  ; Δ{}
  let _t1 = tuple "a" _t0  ; Δ{_t0} · moves{_t0} · makes heap
  let _t10 = con Cons _t2 _t9  ; Δ{_t1 _t2 _t9} · moves{_t2 _t9} · makes List$Json
  let _t11 = con JArr _t10  ; Δ{_t1 _t10} · moves{_t10} · makes Json
  let _t12 = tuple "b" _t11  ; Δ{_t1 _t11} · moves{_t11} · makes heap
  let _t13 = con Nil  ; Δ{_t1 _t12} · makes List$tuple2$String$Json
  let _t14 = con JObj _t13  ; Δ{_t1 _t12 _t13} · moves{_t13} · makes Json
  let _t15 = tuple "d" _t14  ; Δ{_t1 _t12 _t14} · moves{_t14} · makes heap
  let _t16 = con Nil  ; Δ{_t1 _t12 _t15} · makes List$tuple2$String$Json
  let _t17 = con Cons _t15 _t16  ; Δ{_t1 _t12 _t15 _t16} · moves{_t15 _t16} · makes List$tuple2$String$Json
  let _t18 = con Cons _t12 _t17  ; Δ{_t1 _t12 _t17} · moves{_t12 _t17} · makes List$tuple2$String$Json
  let _t19 = con Cons _t1 _t18  ; Δ{_t1 _t18} · moves{_t1 _t18} · makes List$tuple2$String$Json
  let _t2 = con JStr "x"  ; Δ{_t1} · makes Json
  let _t2 = rtcall axion_str_join ";" _t1  ; Δ{_t1} · makes String
  let _t20 = call render j  ; Δ{j} · makes String
  let _t21 = putStrLn _t20  ; Δ{_t20 j}
  let _t3 = con JNum 2  ; Δ{_t1 _t2} · makes Json
  let _t3 = field depth e  ; Δ{_t2}
  let _t4 = showInt _t3  ; Δ{_t2} · makes String
  let _t4 = tuple "c" _t3  ; Δ{_t1 _t2 _t3} · moves{_t3} · makes heap
  let _t5 = con Nil  ; Δ{_t1 _t2 _t4} · makes List$tuple2$String$Json
  let _t5 = rtcall axion_strcat "@" _t4  ; Δ{_t2 _t4} · makes String
  let _t6 = con Cons _t4 _t5  ; Δ{_t1 _t2 _t4 _t5} · moves{_t4 _t5} · makes List$tuple2$String$Json
  let _t7 = con JObj _t6  ; Δ{_t1 _t2 _t6} · moves{_t6} · makes Json
  let _t8 = con Nil  ; Δ{_t1 _t2 _t7} · makes List$Json
  let _t9 = con Cons _t7 _t8  ; Δ{_t1 _t2 _t7 _t8} · moves{_t7 _t8} · makes List$Json
  let _tag = loadraw _p+0  ; Δ{}
  let j = con JObj _t19  ; Δ{_t19} · moves{_t19} · makes Json
  ret * _t0 10  ; Δ{}
  ret * _t0 2  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 acc  ; Δ{}
  ret + _t0 k  ; Δ{}
  ret + _t0 n  ; Δ{}
  ret + _t0 n  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 1  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$String _dd0  ; Δ{}
  ret call axion_drop_List$String _dd0  ; Δ{}
  ret call axion_drop_List$tuple2$String$String _dd0  ; Δ{}
  ret case _t21 of
  ret case b of
  ret case b of
  ret case d of
  ret case d of
  ret case d of
  ret case j of
  ret case j of
  ret case j of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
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
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons x acc  ; Δ{} · makes List$String
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd6 then
  ret n  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_len w  ; Δ{}
  ret rtcall axion_str_len w  ; Δ{}
65 | sumWith f xs = case xs of
addLen s acc  =
addMember acc p  =
addMember$own1 acc p  =
axion_drop_Array _p  =
axion_drop_Bag _p  =
axion_drop_Doc _p  =
axion_drop_Env _p  =
axion_drop_Json _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$Json _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$String$Json _p  =
axion_drop_List$tuple2$String$String _p  =
axion_drop_tuple2$String$Json _p  =
axion_drop_tuple2$String$Json_skip_1 _p  =
axion_drop_tuple2$String$String _p  =
big n s  =
binding p  =
capture n v  =
cons2 x acc  =
consumeds b  =
docCap k d  =
docCap$own1 k d  =
foldl$$addMember z xs  =
foldl$$addMember$own1 z xs  =
foldr$$addLen z xs  =
foldr$$cons2 z xs  =
hint[AX0927]: `sumWith` walks its list as the prelude's `foldr` does
hoflam10 w  =
hoflam12 _p0  =
hoflam14 w  =
hoflam16 w  =
hoflamcap0 n s  =
hoflamcap1 n s  =
hoflamcap2 v s  =
hoflamcap3 k w  =
length xs  =
lens d  =
main  =
map$$binding xs  =
map$$hoflam10 xs  =
map$$member xs  =
map$$render xs  =
map$$size xs  =
map$$size$own0 xs  =
map$$strLen2 xs  =
member p  =
partial v  =
render j  =
selfCap v  =
selfCap$own0 v  =
showEnv e  =
size j  =
size$own0 j  =
strLen2 s  =
sum xs  =
sum$own0 xs  =
sumWith$$big _cap0 xs  =
sumWith$$hoflam12 xs  =
sumWith$$hoflam14 xs  =
sumWith$$hoflam16 xs  =
sumWith$$hoflamcap0 _cap0 xs  =
sumWith$$hoflamcap1 _cap0 xs  =
sumWith$$hoflamcap2 _cap0 xs  =
sumWith$$hoflamcap3 _cap0 xs  =
sumWith$$hoflamcap3$own1 _cap0 xs  =
sumWith$$strLen2 xs  =
sumWith$$strLen2$own0 xs  =
twice v  =
weigh b  =



















                              drop _t65 : String
                              drop _t68 : String
                              drop _t71 : String
                              drop _t72 : String
                              drop _t73 : String
                              drop _t74 : String
                              drop _t75 : String
                              let _d1000000 = putStrLn _t75  ; Δ{_t75}
                              let _t63 = call mk 0  ; Δ{} · makes S
                              let _t64 = call cased _t63  ; Δ{_t63} · moves{_t63} · makes S
                              let _t65 = call showS$own0 _t64  ; Δ{_t64} · moves{_t64} · makes String
                              let _t66 = call mk 2  ; Δ{_t65} · makes S
                              let _t67 = call cased _t66  ; Δ{_t65 _t66} · moves{_t66} · makes S
                              let _t68 = call showS$own0 _t67  ; Δ{_t65 _t67} · moves{_t67} · makes String
                              let _t69 = call mk 5  ; Δ{_t65 _t68} · makes S
                              let _t70 = call cased _t69  ; Δ{_t65 _t68 _t69} · moves{_t69} · makes S
                              let _t71 = call showS$own0 _t70  ; Δ{_t65 _t68 _t70} · moves{_t70} · makes String
                              let _t72 = rtcall axion_strcat " | " _t71  ; Δ{_t65 _t68 _t71} · makes String
                              let _t73 = rtcall axion_strcat _t68 _t72  ; Δ{_t65 _t68 _t72} · makes String
                              let _t74 = rtcall axion_strcat " | " _t73  ; Δ{_t65 _t73} · makes String
                              let _t75 = rtcall axion_strcat _t65 _t74  ; Δ{_t65 _t74} · makes String
                              ret _d1000000  ; Δ{}
                            _ ->
                          drop _t56 : String
                          drop _t59 : String
                          drop _t60 : String
                          drop _t61 : String
                          let _t54 = call mk 2  ; Δ{} · makes S
                          let _t55 = call chained _t54  ; Δ{_t54} · moves{_t54} · makes S
                          let _t56 = call showS$own0 _t55  ; Δ{_t55} · moves{_t55} · makes String
                          let _t57 = call mk 0  ; Δ{_t56} · makes S
                          let _t58 = call chained _t57  ; Δ{_t56 _t57} · moves{_t57} · makes S
                          let _t59 = call showS$own0 _t58  ; Δ{_t56 _t58} · moves{_t58} · makes String
                          let _t60 = rtcall axion_strcat " | " _t59  ; Δ{_t56 _t59} · makes String
                          let _t61 = rtcall axion_strcat _t56 _t60  ; Δ{_t56 _t60} · makes String
                          let _t62 = putStrLn _t61  ; Δ{_t61}
                          ret case _t62 of
                        _ ->
                      drop _t47 : String
                      drop _t50 : String
                      drop _t51 : String
                      drop _t52 : String
                      let _t45 = call mk 2  ; Δ{} · makes S
                      let _t46 = call either2 _t45  ; Δ{_t45} · moves{_t45} · makes S
                      let _t47 = call showS$own0 _t46  ; Δ{_t46} · moves{_t46} · makes String
                      let _t48 = call mk 0  ; Δ{_t47} · makes S
                      let _t49 = call either2 _t48  ; Δ{_t47 _t48} · moves{_t48} · makes S
                      let _t50 = call showS$own0 _t49  ; Δ{_t47 _t49} · moves{_t49} · makes String
                      let _t51 = rtcall axion_strcat " | " _t50  ; Δ{_t47 _t50} · makes String
                      let _t52 = rtcall axion_strcat _t47 _t51  ; Δ{_t47 _t51} · makes String
                      let _t53 = putStrLn _t52  ; Δ{_t52}
                      ret case _t53 of
                    _ ->
                  drop _t38 : String
                  drop _t41 : String
                  drop _t42 : String
                  drop _t43 : String
                  let _t36 = call mk 2  ; Δ{} · makes S
                  let _t37 = call moved _t36  ; Δ{_t36} · moves{_t36} · makes S
                  let _t38 = call showS$own0 _t37  ; Δ{_t37} · moves{_t37} · makes String
                  let _t39 = call mk 0  ; Δ{_t38} · makes S
                  let _t40 = call moved _t39  ; Δ{_t38 _t39} · moves{_t39} · makes S
                  let _t41 = call showS$own0 _t40  ; Δ{_t38 _t40} · moves{_t40} · makes String
                  let _t42 = rtcall axion_strcat " | " _t41  ; Δ{_t38 _t41} · makes String
                  let _t43 = rtcall axion_strcat _t38 _t42  ; Δ{_t38 _t42} · makes String
                  let _t44 = putStrLn _t43  ; Δ{_t43}
                  ret case _t44 of
                _ ->
              drop _t29 : String
              drop _t32 : String
              drop _t33 : String
              drop _t34 : String
              let _t27 = call mk 2  ; Δ{} · makes S
              let _t28 = call summed _t27  ; Δ{_t27} · moves{_t27}
              let _t29 = showInt _t28  ; Δ{} · makes String
              let _t30 = call mk 0  ; Δ{_t29} · makes S
              let _t31 = call summed _t30  ; Δ{_t29 _t30} · moves{_t30}
              let _t32 = showInt _t31  ; Δ{_t29} · makes String
              let _t33 = rtcall axion_strcat " | " _t32  ; Δ{_t29 _t32} · makes String
              let _t34 = rtcall axion_strcat _t29 _t33  ; Δ{_t29 _t33} · makes String
              let _t35 = putStrLn _t34  ; Δ{_t34}
              ret case _t35 of
            _ ->
          drop _t20 : String
          drop _t23 : String
          drop _t24 : String
          drop _t25 : String
          let _t18 = call mk 2  ; Δ{} · makes S
          let _t19 = call recopied _t18  ; Δ{_t18} · moves{_t18} · makes S
          let _t20 = call showS$own0 _t19  ; Δ{_t19} · moves{_t19} · makes String
          let _t21 = call mk 0  ; Δ{_t20} · makes S
          let _t22 = call recopied _t21  ; Δ{_t20 _t21} · moves{_t21} · makes S
          let _t23 = call showS$own0 _t22  ; Δ{_t20 _t22} · moves{_t22} · makes String
          let _t24 = rtcall axion_strcat " | " _t23  ; Δ{_t20 _t23} · makes String
          let _t25 = rtcall axion_strcat _t20 _t24  ; Δ{_t20 _t24} · makes String
          let _t26 = putStrLn _t25  ; Δ{_t25}
          ret case _t26 of
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t11 : String
      drop _t14 : String
      drop _t15 : String
      drop _t16 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t5 : String
      drop _t5 : String
      drop _t6 : String
      drop _t6 : String
      drop _t7 : String
      drop _t7 : String
      drop _t8 : String
      drop _t8 : String
      drop n : String
      drop p : P skip{2}
      drop r
      drop s : S skip{2}
      drop s : S skip{2}
      let _d1000000 = rtcall axion_strcat _t0 _t8  ; Δ{_t0 _t8 p} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t8  ; Δ{_t0 _t8} · makes String
      let _rcl2000001 = update s { sq = _t1}  ; Δ{_t1} · moves{_t1} · makes heap
      let _t0 = showInt x  ; Δ{n p} · makes String
      let _t0 = showInt x  ; Δ{} · makes String
      let _t1 = field pa p  ; Δ{_t0 n p}
      let _t1 = field pa p  ; Δ{_t0}
      let _t1 = update p { pn = "two"}  ; Δ{} · makes heap
      let _t10 = call fresh _t9  ; Δ{_t9} · moves{_t9} · makes S
      let _t11 = call showS$own0 _t10  ; Δ{_t10} · moves{_t10} · makes String
      let _t12 = call mk 0  ; Δ{_t11} · makes S
      let _t13 = call fresh _t12  ; Δ{_t11 _t12} · moves{_t12} · makes S
      let _t14 = call showS$own0 _t13  ; Δ{_t11 _t13} · moves{_t13} · makes String
      let _t15 = rtcall axion_strcat " | " _t14  ; Δ{_t11 _t14} · makes String
      let _t16 = rtcall axion_strcat _t11 _t15  ; Δ{_t11 _t15} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16}
      let _t2 = field pb p  ; Δ{}
      let _t2 = showInt _t1  ; Δ{_t0 n p} · makes String
      let _t2 = showInt _t1  ; Δ{_t0} · makes String
      let _t3 = con P 1 1 "x"  ; Δ{} · makes P
      let _t3 = field pn p  ; Δ{_t0 _t2 n p}
      let _t3 = field pn p  ; Δ{_t0 _t2}
      let _t4 = field sn s  ; Δ{_t3}
      let _t4 = rtcall axion_strcat " " n  ; Δ{_t0 _t2 n p} · makes String
      let _t4 = rtcall axion_strcat " " n  ; Δ{_t0 _t2} · makes String
      let _t5 = rtcall axion_strcat _t3 _t4  ; Δ{_t0 _t2 _t4 p} · makes String
      let _t5 = rtcall axion_strcat _t3 _t4  ; Δ{_t0 _t2 _t4} · makes String
      let _t6 = rtcall axion_strcat " " _t5  ; Δ{_t0 _t2 _t5 p} · makes String
      let _t6 = rtcall axion_strcat " " _t5  ; Δ{_t0 _t2 _t5} · makes String
      let _t7 = rtcall axion_strcat _t2 _t6  ; Δ{_t0 _t2 _t6 p} · makes String
      let _t7 = rtcall axion_strcat _t2 _t6  ; Δ{_t0 _t2 _t6} · makes String
      let _t8 = rtcall axion_strcat " " _t7  ; Δ{_t0 _t7 p} · makes String
      let _t8 = rtcall axion_strcat " " _t7  ; Δ{_t0 _t7} · makes String
      let _t9 = call mk 2  ; Δ{} · makes S
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _rcl2000001  ; Δ{_rcl2000001 s} · moves{_rcl2000001}
      ret case _t17 of
      ret con S _t2 _t3 _t4  ; Δ{_t3 s} · moves{_t3} · makes S
      ret s  ; Δ{}
    0 ->
    2 ->
    S x p n ->
    S x p n ->
    _ ->
    _ ->
    drop s : S
    drop s : S
    drop s : S
    drop s : S
    drop s : S skip{1}
    drop s : S skip{2}
    drop s : S skip{2}
    drop t : S skip{1}
    drop t : S skip{2}
    let _d1000000 = update s { sn = "new"}  ; Δ{} · makes heap
    let _d1000000 = update t { sq = _t3}  ; Δ{_t3 s t} · moves{_t3} · makes heap
    let _d1000001 = update s { sq = _t3}  ; Δ{_t3} · moves{_t3} · makes heap
    let _d1000001 = update t { sn = "c"}  ; Δ{s t} · makes heap
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = update s { sq = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
    let _t2 = field pa p  ; Δ{}
    let _t2 = update p { pa = 1 pn = "c"}  ; Δ{} · makes heap
    let _t2 = update p { pn = "d"}  ; Δ{} · makes heap
    let _t3 = con P 0 0 "z"  ; Δ{} · makes P
    let _t3 = con P 7 7 "q"  ; Δ{s t} · makes P
    let _t3 = con P 9 9 "q"  ; Δ{} · makes P
    let _t3 = field pb p  ; Δ{}
    ret + _t2 _t3  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000 s t} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000 s} · moves{_d1000000}
    ret _d1000001  ; Δ{_d1000001 s t} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001 s} · moves{_d1000001}
    ret _rcl2000000  ; Δ{_rcl2000000 s} · moves{_rcl2000000}
    ret call axion_drop_List _dd0  ; Δ{}
    ret con S 0 _t2 "e"  ; Δ{_t2} · moves{_t2} · makes S
    ret con S 0 _t3 "z"  ; Δ{_t3} · moves{_t3} · makes S
    ret s  ; Δ{}
    ret s  ; Δ{}
    ret s  ; Δ{}
    ret update! s { sx = 7}  ; Δ{} · makes heap
    ret update! s { sx = 7}  ; Δ{} · makes heap
  ; Δ{s t}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop s : S skip{1}
  else
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call mk 2  ; Δ{} · makes S
  let _t0 = con P k 3 "p"  ; Δ{} · makes P
  let _t0 = field pa p  ; Δ{}
  let _t0 = field pa p  ; Δ{}
  let _t0 = field pa p  ; Δ{}
  let _t0 = field sq s  ; Δ{}
  let _t0 = field sq s  ; Δ{}
  let _t0 = field sq s  ; Δ{}
  let _t0 = field sq t  ; Δ{s t}
  let _t0 = field sx s  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 1  ; Δ{}
  let _t1 = call bumped _t0  ; Δ{_t0} · moves{_t0} · makes S
  let _t1 = field pa _t0  ; Δ{s t}
  let _t1 = field pa _t0  ; Δ{}
  let _t1 = field pa _t0  ; Δ{}
  let _t1 = field pa _t0  ; Δ{}
  let _t2 = > _t1 0  ; Δ{}
  let _t2 = > _t1 0  ; Δ{}
  let _t2 = > _t1 0  ; Δ{}
  let _t2 = > _t1 1  ; Δ{s t}
  let _t2 = call showS$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  let _t3 = call mk 0  ; Δ{_t2} · makes S
  let _t4 = call bumped _t3  ; Δ{_t2 _t3} · moves{_t3} · makes S
  let _t5 = call showS$own0 _t4  ; Δ{_t2 _t4} · moves{_t4} · makes String
  let _t6 = rtcall axion_strcat " | " _t5  ; Δ{_t2 _t5} · makes String
  let _t7 = rtcall axion_strcat _t2 _t6  ; Δ{_t2 _t6} · makes String
  let _t8 = putStrLn _t7  ; Δ{_t7}
  let p = field sq s  ; Δ{}
  let p = field sq s  ; Δ{}
  let p = field sq s  ; Δ{}
  let p = field sq s  ; Δ{}
  let t = update s { sn = "a"}  ; Δ{} · makes heap
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_drop_P _dd0  ; Δ{}
  ret call axion_drop_P _dd0  ; Δ{}
  ret case _t0 of
  ret case _t8 of
  ret case r of
  ret case r of
  ret con S k _t0 "s"  ; Δ{_t0} · moves{_t0} · makes S
  ret if _dd1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_P _p  =
axion_drop_S _p  =
axion_drop_S_skip_1 _p  =
axion_drop_S_skip_2 _p  =
bumped s  =
cased s  =
chained s  =
either2 s  =
fresh s  =
main  =
mk k  =
moved s  =
recopied s  =
showS r  =
showS$own0 r  =
summed s  =

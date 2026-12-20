


























                      drop _t100 : String
                      drop _t101 : String
                      drop _t102 : String
                      drop _t103 : String
                      drop _t41 : St
                      drop _t45 : List$tuple2$Int$Int
                      drop _t48 : St
                      drop _t90 : St2
                      drop _t92 : String
                      drop _t95 : String
                      drop _t96 : List$B
                      drop _t98 : String
                      drop _t99 : String
                      drop c : Out2 skip{0}
                      drop k0 : St2 skip{1}
                      drop xs : List$Int
                      let $updfield1 = field items _t90  ; Δ{c o p q}
                      let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{c o p q} · makes List$Int
                      let $updfield2 = field bs _t90  ; Δ{$updfield1c0 c o p q}
                      let $updfield2c1 = call axion_copy_List$B $updfield2  ; Δ{$updfield1c0 c o p q} · makes List$B
                      let $updfield3 = field ks _t90  ; Δ{$updfield1c0 $updfield2c1 c o p q}
                      let $updfield3c2 = call axion_copy_List$Int $updfield3  ; Δ{$updfield1c0 $updfield2c1 c o p q} · makes List$Int
                      let _d1000000 = putStrLn _t103  ; Δ{_t103 c k0 o p q}
                      let _t100 = rtcall axion_strcat _t95 _t99  ; Δ{_t92 _t95 _t99 c k0 o p q} · makes String
                      let _t101 = rtcall axion_strcat " " _t100  ; Δ{_t100 _t92 c k0 o p q} · makes String
                      let _t102 = rtcall axion_strcat _t92 _t101  ; Δ{_t101 _t92 c k0 o p q} · makes String
                      let _t103 = rtcall axion_strcat "k0 " _t102  ; Δ{_t102 c k0 o p q} · makes String
                      let _t90 = field st2 c  ; Δ{c o p q}
                      let _t91 = field n k0  ; Δ{c k0 o p q}
                      let _t92 = showInt _t91  ; Δ{c k0 o p q} · makes String
                      let _t93 = field items k0  ; Δ{_t92 c k0 o p q}
                      let _t94 = call length _t93  ; Δ{_t92 c k0 o p q}
                      let _t95 = showInt _t94  ; Δ{_t92 c k0 o p q} · makes String
                      let _t96 = field bs k0  ; Δ{_t92 _t95 c k0 o p q}
                      let _t97 = call length _t96  ; Δ{_t92 _t95 c k0 o p q}
                      let _t98 = showInt _t97  ; Δ{_t92 _t95 c k0 o p q} · makes String
                      let _t99 = rtcall axion_strcat " " _t98  ; Δ{_t92 _t95 _t98 c k0 o p q} · makes String
                      let k0 = update _t90 { n = 100 ks = $updfield3c2 bs = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 $updfield3c2 c o p q} · moves{$updfield1c0 $updfield2c1 $updfield3c2} · makes heap
                      ret _d1000000  ; Δ{c k0 o p q}
                    _ ->
                  drop _t82 : String
                  drop _t86 : String
                  drop _t87 : String
                  drop _t88 : String
                  let _t80 = field ev2 c  ; Δ{c o p q}
                  let _t81 = call length _t80  ; Δ{c o p q}
                  let _t82 = showInt _t81  ; Δ{c o p q} · makes String
                  let _t83 = field st2 c  ; Δ{_t82 c o p q}
                  let _t84 = field items _t83  ; Δ{_t82 c o p q}
                  let _t85 = call length _t84  ; Δ{_t82 c o p q}
                  let _t86 = showInt _t85  ; Δ{_t82 c o p q} · makes String
                  let _t87 = rtcall axion_strcat " " _t86  ; Δ{_t82 _t86 c o p q} · makes String
                  let _t88 = rtcall axion_strcat _t82 _t87  ; Δ{_t82 _t87 c o p q} · makes String
                  let _t89 = putStrLn _t88  ; Δ{_t88 c o p q}
                  let c = call mk 7  ; Δ{o p q} · makes Out2
                  ret case _t89 of
                _ ->
                drop _t68 : List$Int
                let _d1000001 = rtcall ax_net_poll _t68 0  ; Δ{_t68 o p q} · makes List
                let _t67 = con Nil  ; Δ{o p q} · makes List$Int
                let _t68 = con Cons 0 _t67  ; Δ{_t67 o p q} · moves{_t67} · makes List$Int
                let _t69 = con Nil  ; Δ{o p q} · makes List$Int
                ret _d1000001  ; Δ{_d1000001 o p q} · moves{_d1000001}
                ret con Cons 7 _t69  ; Δ{_t69 o p q} · moves{_t69} · makes List$Int
              drop _t64 : List$Int
              drop _t70 : String
              drop _t73 : List$Int
              drop _t76 : String
              drop _t77 : String
              drop _t78 : String
              else
              let _t63 = 0  ; Δ{o p q}
              let _t64 = call ready _t63  ; Δ{o p q} · makes List$Int
              let _t65 = call length _t64  ; Δ{_t64 o p q}
              let _t66 = > _t65 9  ; Δ{o p q}
              let _t70 = showInt sizes  ; Δ{o p q} · makes String
              let _t71 = call length xs  ; Δ{_t70 o p q}
              let _t72 = 0  ; Δ{_t70 o p q}
              let _t73 = call ready _t72  ; Δ{_t70 o p q} · makes List$Int
              let _t74 = call length _t73  ; Δ{_t70 _t73 o p q}
              let _t75 = + _t71 _t74  ; Δ{_t70 o p q}
              let _t76 = showInt _t75  ; Δ{_t70 o p q} · makes String
              let _t77 = rtcall axion_strcat " " _t76  ; Δ{_t70 _t76 o p q} · makes String
              let _t78 = rtcall axion_strcat _t70 _t77  ; Δ{_t70 _t77 o p q} · makes String
              let _t79 = putStrLn _t78  ; Δ{_t78 o p q}
              let xs = if _t66 then
              ret case _t79 of
            _ ->
          let _t58 = 1  ; Δ{o p q}
          let _t59 = call size sk _t58  ; Δ{o p q}
          let _t60 = 0  ; Δ{o p q}
          let _t61 = call size sk _t60  ; Δ{o p q}
          let _t62 = rtcall ax_net_close sk  ; Δ{o p q}
          let sizes = + _t59 _t61  ; Δ{o p q}
          let sk = rtcall ax_unix_connect ""  ; Δ{o p q}
          ret case _t62 of
        _ ->
        drop y : List$Int
        drop y : tuple2$Int$Int
        let _t1 = - n 1  ; Δ{y ys}
        let _t1 = - n 1  ; Δ{y ys}
        ret call drop$(Int,Int) _t1 ys  ; Δ{ys} · moves{ys} · makes List$tuple2$Int$Int
        ret call drop$List$Int _t1 ys  ; Δ{ys} · moves{ys} · makes List$List$Int
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$List$Int
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$tuple2$Int$Int
      drop _t40 : String
      drop _t43 : String
      drop _t44 : St skip{0}
      drop _t47 : String
      drop _t50 : String
      drop _t51 : String
      drop _t52 : String
      drop _t53 : String
      drop _t54 : String
      drop _t55 : String
      drop _t56 : String
      drop o : Out skip{0}
      drop p : Out skip{0}
      drop q : Out skip{0}
      drop rest : List$tuple2$Int$Int
      drop rest : List$tuple2$Int$Int
      drop xs
      drop xs
      drop xs
      drop xs
      else
      else
      let _t0 = < n 1  ; Δ{y ys}
      let _t0 = < n 1  ; Δ{y ys}
      let _t0 = call length ys  ; Δ{}
      let _t23 = tuple 1 1  ; Δ{} · makes heap
      let _t24 = tuple 2 2  ; Δ{_t23} · makes heap
      let _t25 = con Nil  ; Δ{_t23 _t24} · makes List$tuple2$Int$Int
      let _t26 = con Cons _t24 _t25  ; Δ{_t23 _t24 _t25} · moves{_t24 _t25} · makes List$tuple2$Int$Int
      let _t27 = con Cons _t23 _t26  ; Δ{_t23 _t26} · moves{_t23 _t26} · makes List$tuple2$Int$Int
      let _t28 = con St _t27 0  ; Δ{_t27} · moves{_t27} · makes St
      let _t29 = tuple 1 1  ; Δ{o} · makes heap
      let _t30 = con Nil  ; Δ{_t29 o} · makes List$tuple2$Int$Int
      let _t31 = con Cons _t29 _t30  ; Δ{_t29 _t30 o} · moves{_t29 _t30} · makes List$tuple2$Int$Int
      let _t32 = con St _t31 0  ; Δ{_t31 o} · moves{_t31} · makes St
      let _t33 = tuple 1 1  ; Δ{o p} · makes heap
      let _t34 = con Nil  ; Δ{_t33 o p} · makes List$tuple2$Int$Int
      let _t35 = con Cons _t33 _t34  ; Δ{_t33 _t34 o p} · moves{_t33 _t34} · makes List$tuple2$Int$Int
      let _t36 = con St _t35 9  ; Δ{_t35 o p} · moves{_t35} · makes St
      let _t37 = field st o  ; Δ{o p q}
      let _t38 = field objs _t37  ; Δ{o p q}
      let _t39 = call length _t38  ; Δ{o p q}
      let _t4 = call length rest  ; Δ{rest}
      let _t40 = showInt _t39  ; Δ{o p q} · makes String
      let _t41 = field st o  ; Δ{_t40 o p q}
      let _t42 = field v _t41  ; Δ{_t40 o p q}
      let _t43 = showInt _t42  ; Δ{_t40 o p q} · makes String
      let _t44 = field st p  ; Δ{_t40 _t43 o p q}
      let _t45 = field objs _t44  ; Δ{_t40 _t43 o p q}
      let _t46 = call length _t45  ; Δ{_t40 _t43 o p q}
      let _t47 = showInt _t46  ; Δ{_t40 _t43 o p q} · makes String
      let _t48 = field st q  ; Δ{_t40 _t43 _t47 o p q}
      let _t49 = field v _t48  ; Δ{_t40 _t43 _t47 o p q}
      let _t50 = showInt _t49  ; Δ{_t40 _t43 _t47 o p q} · makes String
      let _t51 = rtcall axion_strcat " " _t50  ; Δ{_t40 _t43 _t47 _t50 o p q} · makes String
      let _t52 = rtcall axion_strcat _t47 _t51  ; Δ{_t40 _t43 _t47 _t51 o p q} · makes String
      let _t53 = rtcall axion_strcat " " _t52  ; Δ{_t40 _t43 _t52 o p q} · makes String
      let _t54 = rtcall axion_strcat _t43 _t53  ; Δ{_t40 _t43 _t53 o p q} · makes String
      let _t55 = rtcall axion_strcat " " _t54  ; Δ{_t40 _t54 o p q} · makes String
      let _t56 = rtcall axion_strcat _t40 _t55  ; Δ{_t40 _t55 o p q} · makes String
      let _t57 = putStrLn _t56  ; Δ{_t56 o p q}
      let o = call h _t28 3  ; Δ{_t28} · moves{_t28} · makes Out
      let p = call h _t32 4  ; Δ{_t32 o} · moves{_t32} · makes Out
      let q = call h _t36 0  ; Δ{_t36 o p} · moves{_t36} · makes Out
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t57 of
      ret con Nil  ; Δ{} · makes List$List$Int
      ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
      ret if _t0 then
      ret if _t0 then
      ret s  ; Δ{}
      ret update! s { v = _t4}  ; Δ{} · makes heap
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop _t1 : List$Int
    drop s2 : St
    drop steps2 : List$List$Int
    drop steps2 : List$List$Int
    else
    let $embedfield0 = field objs s  ; Δ{}
    let _d1000000 = rtcall ax_net_poll _t1 0  ; Δ{_t1} · makes List
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000002 = call length steps2  ; Δ{}
    let _rcl2000005 = steps  ; Δ{}
    let _rcl2000006 = call length steps2  ; Δ{}
    let _t0 = con Nil  ; Δ{} · makes List$Int
    let _t1 = call copy~$List$List$Int steps  ; Δ{} · makes List$List$Int
    let _t1 = call copy~$List$List$Int$own0 steps  ; Δ{} · makes List$List$Int
    let _t1 = con Cons 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
    let _t1 = con Nil  ; Δ{} · makes List$Int
    let _t2 = call axion_copy_List$tuple2$Int$Int $embedfield0  ; Δ{} · makes List$tuple2$Int$Int
    let _t2 = con Nil  ; Δ{} · makes List$Int
    let _t3 = + k 1  ; Δ{}
    let _t3 = + k 1  ; Δ{}
    let _t3 = == c 3  ; Δ{rest}
    let _t3 = con Cons 6 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    let _t5 = call added c s2  ; Δ{} · makes St
    let _t6 = con Nil  ; Δ{_t5} · makes List$Int
    let _t7 = con Cons c _t6  ; Δ{_t5 _t6} · moves{_t6} · makes List$Int
    let rest = call drop$(Int,Int) 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$tuple2$Int$Int
    let s2 = if _t3 then
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _rcl2000002  ; Δ{}
    ret _rcl2000005  ; Δ{}
    ret _rcl2000006  ; Δ{}
    ret call axion_copy_List$List$Int steps  ; Δ{} · makes List$List$Int
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$B _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
    ret call drop$List$Int 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$List$Int
    ret call drop$List$Int 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$List$Int
    ret call go$own1 _t3 steps2  ; Δ{}
    ret call go$own1 _t3 steps2  ; Δ{}
    ret con Cons 5 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Out _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes Out
    ret con Out s _t1  ; Δ{_t1} · moves{_t1} · makes Out
    ret rtcall ax_net_recv_buf s 64  ; Δ{} · makes Buffer
    ret rtcall axion_buf_new 3  ; Δ{} · makes Buffer
  ; Δ{c o p q}
  ; Δ{o p q}
  ; Δ{o p q}
  ; Δ{o p q}
  ; Δ{o p q}
  ; Δ{rest}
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
  drop _t21 : String
  drop b : Buffer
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
  let $aliascopy0 = call axion_copy_List$List$Int x  ; Δ{} · makes List$List$Int
  let $aliascopy0 = x  ; Δ{}
  let $embedfield0 = field objs s  ; Δ{_t0}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_St _dd0  ; Δ{}
  let _dd2 = call axion_drop_St2 _dd0  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$B _dd1  ; Δ{}
  let _dd4 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == c 0  ; Δ{}
  let _t0 = > k 0  ; Δ{}
  let _t0 = > k 0  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = rtcall axion_buf_len b  ; Δ{}
  let _t0 = tuple o 1  ; Δ{} · makes heap
  let _t1 = call axion_copy_List$tuple2$Int$Int $embedfield0  ; Δ{_t0} · makes List$tuple2$Int$Int
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = con Cons 6 _t9  ; Δ{_t1 _t4 _t6 _t8 _t9} · moves{_t9} · makes List$Int
  let _t10 = con Cons k _t9  ; Δ{_t8 _t9} · moves{_t9} · makes List$Int
  let _t11 = con Nil  ; Δ{_t1 _t10 _t4 _t6 _t8} · makes List$Int
  let _t12 = con Cons 7 _t11  ; Δ{_t1 _t10 _t11 _t4 _t6 _t8} · moves{_t11} · makes List$Int
  let _t13 = con Nil  ; Δ{_t1 _t10 _t12 _t4 _t6 _t8} · makes List$List$Int
  let _t14 = con Cons _t12 _t13  ; Δ{_t1 _t10 _t12 _t13 _t4 _t6 _t8} · moves{_t12 _t13} · makes List$List$Int
  let _t15 = con Cons _t10 _t14  ; Δ{_t1 _t10 _t14 _t4 _t6 _t8} · moves{_t10 _t14} · makes List$List$Int
  let _t16 = con Cons _t8 _t15  ; Δ{_t1 _t15 _t4 _t6 _t8} · moves{_t15 _t8} · makes List$List$Int
  let _t17 = con Cons _t6 _t16  ; Δ{_t1 _t16 _t4 _t6} · moves{_t16 _t6} · makes List$List$Int
  let _t18 = con Cons _t4 _t17  ; Δ{_t1 _t17 _t4} · moves{_t17 _t4} · makes List$List$Int
  let _t19 = con Cons _t1 _t18  ; Δ{_t1 _t18} · moves{_t1 _t18} · makes List$List$Int
  let _t2 = > k 3  ; Δ{}
  let _t2 = > k 3  ; Δ{}
  let _t2 = con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$Int
  let _t2 = con Cons k _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{_t1} · makes List$Int
  let _t20 = call go$own1 0 _t19  ; Δ{_t19} · moves{_t19}
  let _t21 = showInt _t20  ; Δ{} · makes String
  let _t22 = putStrLn _t21  ; Δ{_t21}
  let _t3 = con B 1 2  ; Δ{_t2} · makes B
  let _t3 = con Cons 3 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons 2 _t3  ; Δ{_t1 _t3} · moves{_t3} · makes List$Int
  let _t4 = con Nil  ; Δ{_t2 _t3} · makes List$B
  let _t5 = con Cons _t3 _t4  ; Δ{_t2 _t3 _t4} · moves{_t3 _t4} · makes List$B
  let _t5 = con Nil  ; Δ{_t1 _t4} · makes List$Int
  let _t6 = con Cons 4 _t5  ; Δ{_t1 _t4 _t5} · moves{_t5} · makes List$Int
  let _t6 = con Nil  ; Δ{_t2 _t5} · makes List$Int
  let _t7 = con Cons 3 _t6  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes List$Int
  let _t7 = con Nil  ; Δ{_t1 _t4 _t6} · makes List$Int
  let _t8 = con Cons 5 _t7  ; Δ{_t1 _t4 _t6 _t7} · moves{_t7} · makes List$Int
  let _t8 = con St2 _t2 _t5 0 _t7  ; Δ{_t2 _t5 _t7} · moves{_t2 _t5 _t7} · makes St2
  let _t9 = con Nil  ; Δ{_t1 _t4 _t6 _t8} · makes List$Int
  let _t9 = con Nil  ; Δ{_t8} · makes List$Int
  let b = if c then
  let steps2 = if _t0 then
  let steps2 = if _t0 then
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{}
  ret + _t0 1  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd2  ; Δ{}
  ret call axion_drop_List$tuple2$Int$Int _dd0  ; Δ{}
  ret case _t22 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Out2 _t8 _t10  ; Δ{_t10 _t8} · moves{_t10 _t8} · makes Out2
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t2 then
  ret if _t2 then
  ret if c then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update s { objs = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
added o s  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$B _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_Out _p  =
axion_drop_Out2 _p  =
axion_drop_Out2_skip_0 _p  =
axion_drop_Out_skip_0 _p  =
axion_drop_St _p  =
axion_drop_St2 _p  =
axion_drop_St2_skip_1 _p  =
axion_drop_tuple2$Int$Int _p  =
copy~$List$List$Int x  =
copy~$List$List$Int$own0 x  =
drop$(Int,Int) n xs  =
drop$List$Int n xs  =
go k steps  =
go$own1 k steps  =
h s c  =
length xs  =
main  =
mk k  =
ready c  =
size s c  =

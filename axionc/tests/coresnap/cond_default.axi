


























              drop _t35 : List$Int
              drop _t41 : List$Int
              drop _t63 : String
              drop _t64 : List$Int
              drop _t66 : String
              drop _t69 : String
              drop _t70 : List$Int
              drop _t72 : String
              drop _t73 : String
              drop _t74 : String
              drop _t75 : String
              drop _t76 : String
              drop _t77 : String
              drop _t78 : String
              drop f : W skip{1}
              drop g : W skip{1}
              let _d1000000 = putStrLn _t78  ; Δ{_t78 f g v w}
              let _t49 = con Nil  ; Δ{v w} · makes List$Int
              let _t50 = con Nil  ; Δ{_t49 v w} · makes List$Int
              let _t51 = con Cons 3 _t50  ; Δ{_t49 _t50 v w} · moves{_t50} · makes List$Int
              let _t52 = con Cons 2 _t51  ; Δ{_t49 _t51 v w} · moves{_t51} · makes List$Int
              let _t53 = record W { xs = _t49 ys = _t52 n = 6}  ; Δ{_t49 _t52 v w} · moves{_t49 _t52} · makes W
              let _t54 = con Nil  ; Δ{_t53 v w} · makes List$Int
              let _t55 = con Cons 2 _t54  ; Δ{_t53 _t54 v w} · moves{_t54} · makes List$Int
              let _t56 = con Cons 1 _t55  ; Δ{_t53 _t55 v w} · moves{_t55} · makes List$Int
              let _t57 = con Nil  ; Δ{f v w} · makes List$Int
              let _t58 = con Nil  ; Δ{_t57 f v w} · makes List$Int
              let _t59 = record W { xs = _t57 ys = _t58 n = 6}  ; Δ{_t57 _t58 f v w} · moves{_t57 _t58} · makes W
              let _t60 = con Nil  ; Δ{_t59 f v w} · makes List$Int
              let _t61 = field xs f  ; Δ{f g v w}
              let _t62 = call sumL _t61  ; Δ{f g v w}
              let _t63 = showInt _t62  ; Δ{f g v w} · makes String
              let _t64 = field ys f  ; Δ{_t63 f g v w}
              let _t65 = call sumL _t64  ; Δ{_t63 f g v w}
              let _t66 = showInt _t65  ; Δ{_t63 f g v w} · makes String
              let _t67 = field xs g  ; Δ{_t63 _t66 f g v w}
              let _t68 = call sumL _t67  ; Δ{_t63 _t66 f g v w}
              let _t69 = showInt _t68  ; Δ{_t63 _t66 f g v w} · makes String
              let _t70 = field ys g  ; Δ{_t63 _t66 _t69 f g v w}
              let _t71 = call sumL _t70  ; Δ{_t63 _t66 _t69 f g v w}
              let _t72 = showInt _t71  ; Δ{_t63 _t66 _t69 f g v w} · makes String
              let _t73 = rtcall axion_strcat " " _t72  ; Δ{_t63 _t66 _t69 _t72 f g v w} · makes String
              let _t74 = rtcall axion_strcat _t69 _t73  ; Δ{_t63 _t66 _t69 _t73 f g v w} · makes String
              let _t75 = rtcall axion_strcat " " _t74  ; Δ{_t63 _t66 _t74 f g v w} · makes String
              let _t76 = rtcall axion_strcat _t66 _t75  ; Δ{_t63 _t66 _t75 f g v w} · makes String
              let _t77 = rtcall axion_strcat " " _t76  ; Δ{_t63 _t76 f g v w} · makes String
              let _t78 = rtcall axion_strcat _t63 _t77  ; Δ{_t63 _t77 f g v w} · makes String
              let f = call build$own0_1 _t53 _t56  ; Δ{_t53 _t56 v w} · moves{_t53 _t56} · makes W
              let g = call build$own0_1 _t59 _t60  ; Δ{_t59 _t60 f v w} · moves{_t59 _t60} · makes W
              ret _d1000000  ; Δ{f g v w}
            _ ->
          drop _t37 : String
          drop _t40 : String
          drop _t43 : String
          drop _t44 : String
          drop _t45 : String
          drop _t46 : String
          drop _t47 : String
          drop v : W skip{1}
          drop w : W skip{0}
          let _t26 = con Nil  ; Δ{} · makes List$Int
          let _t27 = con Cons 2 _t26  ; Δ{_t26} · moves{_t26} · makes List$Int
          let _t28 = con Cons 1 _t27  ; Δ{_t27} · moves{_t27} · makes List$Int
          let _t29 = con Nil  ; Δ{_t28} · makes List$Int
          let _t30 = record W { xs = _t28 ys = _t29 n = 5}  ; Δ{_t28 _t29} · moves{_t28 _t29} · makes W
          let _t31 = con Nil  ; Δ{w} · makes List$Int
          let _t32 = con Nil  ; Δ{_t31 w} · makes List$Int
          let _t33 = con Cons 7 _t32  ; Δ{_t31 _t32 w} · moves{_t32} · makes List$Int
          let _t34 = record W { xs = _t31 ys = _t33 n = 5}  ; Δ{_t31 _t33 w} · moves{_t31 _t33} · makes W
          let _t35 = field xs w  ; Δ{v w}
          let _t36 = call sumL _t35  ; Δ{v w}
          let _t37 = showInt _t36  ; Δ{v w} · makes String
          let _t38 = field xs v  ; Δ{_t37 v w}
          let _t39 = call sumL _t38  ; Δ{_t37 v w}
          let _t40 = showInt _t39  ; Δ{_t37 v w} · makes String
          let _t41 = field ys v  ; Δ{_t37 _t40 v w}
          let _t42 = call sumL _t41  ; Δ{_t37 _t40 v w}
          let _t43 = showInt _t42  ; Δ{_t37 _t40 v w} · makes String
          let _t44 = rtcall axion_strcat " " _t43  ; Δ{_t37 _t40 _t43 v w} · makes String
          let _t45 = rtcall axion_strcat _t40 _t44  ; Δ{_t37 _t40 _t44 v w} · makes String
          let _t46 = rtcall axion_strcat " " _t45  ; Δ{_t37 _t45 v w} · makes String
          let _t47 = rtcall axion_strcat _t37 _t46  ; Δ{_t37 _t46 v w} · makes String
          let _t48 = putStrLn _t47  ; Δ{_t47 v w}
          let v = call inRecord$own0 _t34  ; Δ{_t34 w} · moves{_t34} · makes W
          let w = call inRecord$own0 _t30  ; Δ{_t30} · moves{_t30} · makes W
          ret case _t48 of
        _ ->
      drop _t18 : String
      drop _t2 : W skip{2}
      drop _t2 : W skip{2}
      drop _t2 : W skip{2}
      drop _t2 : W skip{2}
      drop _t22 : String
      drop _t23 : String
      drop _t24 : String
      drop l
      drop l
      drop l
      drop l
      drop l
      drop l : List$Int
      drop w : W
      drop w : W
      drop xs
      drop xs
      let $embedfield0 = field xs w  ; Δ{h t}
      let $embedfield0 = field xs w  ; Δ{h t}
      let $embedfield0 = field xs w  ; Δ{}
      let $embedfield0 = field xs w  ; Δ{}
      let $updfield1 = field ys w  ; Δ{_t1 t}
      let $updfield1 = field ys w  ; Δ{_t1 t}
      let $updfield1 = field ys w  ; Δ{_t1}
      let $updfield1 = field ys w  ; Δ{_t1}
      let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1 t} · makes List$Int
      let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1 t} · makes List$Int
      let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1} · makes List$Int
      let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1} · makes List$Int
      let _d1000000 = call build _t2 t  ; Δ{_t2} · makes W
      let _d1000000 = call build _t2 t  ; Δ{_t2} · makes W
      let _d1000000 = call build$own1 _t2 t  ; Δ{_t2 t} · moves{t} · makes W
      let _d1000000 = call build$own1 _t2 t  ; Δ{_t2 t} · moves{t} · makes W
      let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{h t} · makes List$Int
      let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{h t} · makes List$Int
      let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
      let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sumL t  ; Δ{}
      let _t0 = call sumL$own0 t  ; Δ{h t} · moves{t}
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$Int
      let _t1 = * 10 _t0  ; Δ{h}
      let _t1 = * 10 _t0  ; Δ{}
      let _t1 = con Cons h _t0  ; Δ{_t0 h t} · moves{_t0 h} · makes List$Int
      let _t1 = con Cons h _t0  ; Δ{_t0 h t} · moves{_t0 h} · makes List$Int
      let _t1 = con Cons h _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
      let _t1 = con Cons h _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
      let _t13 = con Nil  ; Δ{} · makes List$Int
      let _t14 = con Cons 4 _t13  ; Δ{_t13} · moves{_t13} · makes List$Int
      let _t15 = con Cons 3 _t14  ; Δ{_t14} · moves{_t14} · makes List$Int
      let _t16 = call consed$own0 _t15  ; Δ{_t15} · moves{_t15} · makes List$Int
      let _t17 = call sumL$own0 _t16  ; Δ{_t16} · moves{_t16}
      let _t18 = showInt _t17  ; Δ{} · makes String
      let _t19 = con Nil  ; Δ{_t18} · makes List$Int
      let _t2 = update w { xs = _t1 ys = $updfield1c0}  ; Δ{$updfield1c0 _t1 t} · moves{$updfield1c0 _t1} · makes heap
      let _t2 = update w { xs = _t1 ys = $updfield1c0}  ; Δ{$updfield1c0 _t1 t} · moves{$updfield1c0 _t1} · makes heap
      let _t2 = update w { xs = _t1 ys = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
      let _t2 = update w { xs = _t1 ys = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
      let _t20 = call consed$own0 _t19  ; Δ{_t18 _t19} · moves{_t19} · makes List$Int
      let _t21 = call sumL$own0 _t20  ; Δ{_t18 _t20} · moves{_t20}
      let _t22 = showInt _t21  ; Δ{_t18} · makes String
      let _t23 = rtcall axion_strcat " " _t22  ; Δ{_t18 _t22} · makes String
      let _t24 = rtcall axion_strcat _t18 _t23  ; Δ{_t18 _t23} · makes String
      let _t25 = putStrLn _t24  ; Δ{_t24}
      ret + 1 _t0  ; Δ{}
      ret + h _t1  ; Δ{h}
      ret + h _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 _t2} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 _t2} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 _t2} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 _t2} · moves{_d1000000}
      ret acc  ; Δ{}
      ret call finish w  ; Δ{} · makes W
      ret call finish w  ; Δ{} · makes W
      ret call finish$own0 w  ; Δ{} · makes W
      ret call finish$own0 w  ; Δ{} · makes W
      ret call reverseOnto$Int ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$Int
      ret case _t25 of
    Cons h t ->
    Cons h t ->
    Cons h t ->
    Cons h t ->
    Cons h t ->
    Cons h t ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop a : List$Int
    drop a : List$Int
    drop b : List$Int
    drop b : List$Int
    drop ks : List$Int
    drop ks : List$Int
    drop ks : List$Int
    drop ks : List$Int
    drop ks : List$Int
    drop ks : List$Int
    let _d1000000 = b  ; Δ{b} · moves{b}
    let _d1000000 = ks  ; Δ{ks} · moves{ks}
    let _d1000000 = ks  ; Δ{ks} · moves{ks}
    let _d1000000 = ks  ; Δ{ks} · moves{ks}
    let _d1000000 = ks  ; Δ{ks} · moves{ks}
    let _d1000000 = ks  ; Δ{ks} · moves{ks}
    let _d1000001 = a  ; Δ{a b} · moves{a}
    let _d1000001 = b  ; Δ{b} · moves{b}
    let _d1000001 = ks  ; Δ{ks} · moves{ks}
    let _d1000002 = a  ; Δ{a b} · moves{a}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t10 = + _t9 1  ; Δ{}
    let _t10 = + _t9 1  ; Δ{}
    let _t11 = con Nil  ; Δ{} · makes List$Int
    let _t11 = con Nil  ; Δ{} · makes List$Int
    let _t3 = con Nil  ; Δ{} · makes List$Int
    let _t3 = con Nil  ; Δ{} · makes List$Int
    let _t3 = con Nil  ; Δ{} · makes List$Int
    let _t3 = con Nil  ; Δ{} · makes List$Int
    let _t3 = con Nil  ; Δ{} · makes List$Int
    let _t3 = con Nil  ; Δ{} · makes List$Int
    let _t4 = field n w  ; Δ{b}
    let _t4 = field n w  ; Δ{b}
    let _t5 = con Nil  ; Δ{b} · makes List$Int
    let _t5 = con Nil  ; Δ{b} · makes List$Int
    let _t9 = field n w  ; Δ{}
    let _t9 = field n w  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000001  ; Δ{b}
    ret _d1000001  ; Δ{}
    ret _d1000001  ; Δ{}
    ret _d1000002  ; Δ{b}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret con Cons 9 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Cons 9 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Cons 9 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Cons 9 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Cons 9 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Cons 9 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Cons _t10 _t11  ; Δ{_t11} · moves{_t11} · makes List$Int
    ret con Cons _t10 _t11  ; Δ{_t11} · moves{_t11} · makes List$Int
    ret con Cons _t4 _t5  ; Δ{_t5 b} · moves{_t5} · makes List$Int
    ret con Cons _t4 _t5  ; Δ{_t5 b} · moves{_t5} · makes List$Int
  ; Δ{a b}
  ; Δ{a b}
  ; Δ{b}
  ; Δ{b}
  ; Δ{ks}
  ; Δ{ks}
  ; Δ{ks}
  ; Δ{ks}
  ; Δ{ks}
  ; Δ{ks}
  ; Δ{v w}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t10 : String
  drop _t11 : String
  drop _t5 : String
  drop _t9 : String
  drop w : W skip{2}
  drop w : W skip{2}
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
  let $aliascopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $aliascopy0 = x  ; Δ{}
  let $embedfield0 = field xs w  ; Δ{}
  let $embedfield0 = field xs w  ; Δ{}
  let $embedfield0 = field ys w  ; Δ{a}
  let $embedfield0 = field ys w  ; Δ{a}
  let $embedfield1 = field xs w  ; Δ{}
  let $embedfield1 = field xs w  ; Δ{}
  let $updfield1 = field ys w  ; Δ{}
  let $updfield1 = field ys w  ; Δ{}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let _d1000000 = update w { xs = _t4 ys = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  let _d1000000 = update w { xs = _t6 ys = _t12}  ; Δ{} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$Int l  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$Int l  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$Int$own0 l  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$Int$own0 l  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{a} · makes List$Int
  let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{a} · makes List$Int
  let _t1 = call length ks  ; Δ{ks}
  let _t1 = call length ks  ; Δ{ks}
  let _t1 = call length ks  ; Δ{ks}
  let _t1 = call length ks  ; Δ{ks}
  let _t1 = call length ks  ; Δ{ks}
  let _t1 = call length ks  ; Δ{ks}
  let _t1 = con Cons 4 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = rtcall axion_strcat " " _t9  ; Δ{_t5 _t9} · makes String
  let _t11 = rtcall axion_strcat _t5 _t10  ; Δ{_t10 _t5} · makes String
  let _t12 = if _t8 then
  let _t12 = if _t8 then
  let _t12 = putStrLn _t11  ; Δ{_t11}
  let _t2 = == _t1 0  ; Δ{ks}
  let _t2 = == _t1 0  ; Δ{ks}
  let _t2 = == _t1 0  ; Δ{ks}
  let _t2 = == _t1 0  ; Δ{ks}
  let _t2 = == _t1 0  ; Δ{ks}
  let _t2 = == _t1 0  ; Δ{ks}
  let _t2 = call length a  ; Δ{a b}
  let _t2 = call length a  ; Δ{a b}
  let _t2 = con Cons 3 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = == _t2 0  ; Δ{a b}
  let _t3 = == _t2 0  ; Δ{a b}
  let _t3 = call orDefault$own0 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = call sumL$own0 _t3  ; Δ{_t3} · moves{_t3}
  let _t4 = if _t2 then
  let _t4 = if _t2 then
  let _t4 = if _t2 then
  let _t4 = if _t2 then
  let _t5 = showInt _t4  ; Δ{} · makes String
  let _t6 = con Nil  ; Δ{_t5} · makes List$Int
  let _t6 = if _t3 then
  let _t6 = if _t3 then
  let _t7 = call length b  ; Δ{b}
  let _t7 = call length b  ; Δ{b}
  let _t7 = call orDefault$own0 _t6  ; Δ{_t5 _t6} · moves{_t6} · makes List$Int
  let _t8 = == _t7 0  ; Δ{b}
  let _t8 = == _t7 0  ; Δ{b}
  let _t8 = call sumL$own0 _t7  ; Δ{_t5 _t7} · moves{_t7}
  let _t9 = showInt _t8  ; Δ{_t5} · makes String
  let a = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let a = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let b = call reverse$Int _t1  ; Δ{_t1 a} · moves{_t1} · makes List$Int
  let b = call reverse$Int _t1  ; Δ{_t1 a} · moves{_t1} · makes List$Int
  let ks = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let ks = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let ks = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let ks = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let ks = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let ks = call reverse$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let y = if _t2 then
  let y = if _t2 then
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 w} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000 w} · moves{_d1000000}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call reverseOnto$Int xs _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret case _t12 of
  ret case l of
  ret case l of
  ret case l of
  ret case l of
  ret case l of
  ret case l of
  ret case xs of
  ret case xs of
  ret con Cons 1 _t4  ; Δ{} · makes List$Int
  ret con Cons 1 _t4  ; Δ{} · makes List$Int
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update w { xs = _t4 ys = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  ret update w { xs = _t6 ys = _t12}  ; Δ{} · makes heap
  ret y  ; Δ{}
  ret y  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_W _p  =
axion_drop_W_skip_0 _p  =
axion_drop_W_skip_1 _p  =
axion_drop_W_skip_2 _p  =
build w l  =
build$own0 w l  =
build$own0_1 w l  =
build$own1 w l  =
consed l  =
consed$own0 l  =
copy~$List$Int x  =
copy~$List$Int$own0 x  =
finish w  =
finish$own0 w  =
inRecord w  =
inRecord$own0 w  =
length xs  =
main  =
orDefault l  =
orDefault$own0 l  =
reverse$Int xs  =
reverseOnto$Int xs acc  =
sumL l  =
sumL$own0 l  =

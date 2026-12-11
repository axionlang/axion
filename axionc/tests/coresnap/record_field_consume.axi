


























                      drop _t15 : List$C
                      drop _t2 : List$C
                      drop _t43 : List$C
                      drop _t48 : List$C
                      drop _t56 : Act
                      drop _t58 : Act
                      drop _t61 : Act
                      drop _t64 : String
                      drop _t65 : List$Key
                      drop _t66 : Act
                      drop _t68 : String
                      drop _t69 : String
                      drop _t7 : List$C
                      drop _t70 : String
                      drop t : List$Key
                      let _d1000000 = putStrLn _t70  ; Δ{_t1 _t14 _t6 _t70 a w}
                      let _t56 = call keyAct 1 t  ; Δ{_t1 _t14 _t6 a t w} · makes Act
                      let _t57 = call score _t56  ; Δ{_t1 _t14 _t56 _t6 a t w}
                      let _t58 = call keyAct 2 t  ; Δ{_t1 _t14 _t6 a t w} · makes Act
                      let _t59 = call score _t58  ; Δ{_t1 _t14 _t58 _t6 a t w}
                      let _t60 = + _t57 _t59  ; Δ{_t1 _t14 _t6 a t w}
                      let _t61 = call keyAct 3 t  ; Δ{_t1 _t14 _t6 a t w} · makes Act
                      let _t62 = call score _t61  ; Δ{_t1 _t14 _t6 _t61 a w}
                      let _t63 = + _t60 _t62  ; Δ{_t1 _t14 _t6 a w}
                      let _t64 = showInt _t63  ; Δ{_t1 _t14 _t6 a w} · makes String
                      let _t65 = call table 5  ; Δ{_t1 _t14 _t6 _t64 a w} · makes List$Key
                      let _t66 = call keyAct 1 _t65  ; Δ{_t1 _t14 _t6 _t64 _t65 a w} · makes Act
                      let _t67 = call score _t66  ; Δ{_t1 _t14 _t6 _t64 _t66 a w}
                      let _t68 = showInt _t67  ; Δ{_t1 _t14 _t6 _t64 a w} · makes String
                      let _t69 = rtcall axion_strcat " " _t68  ; Δ{_t1 _t14 _t6 _t64 _t68 a w} · makes String
                      let _t70 = rtcall axion_strcat _t64 _t69  ; Δ{_t1 _t14 _t6 _t64 _t69 a w} · makes String
                      let t = call table 7  ; Δ{_t1 _t14 _t6 a w} · makes List$Key
                      ret _d1000000  ; Δ{_t1 _t14 _t6 a w}
                    _ ->
                  drop _t45 : String
                  drop _t47 : String
                  drop _t50 : String
                  drop _t51 : String
                  drop _t52 : String
                  drop _t53 : String
                  drop _t54 : String
                  drop a : W skip{0}
                  drop l : List$C
                  drop w : W skip{0}
                  let _t43 = field cs a  ; Δ{_t1 _t14 _t6 a l w}
                  let _t44 = call tot _t43  ; Δ{_t1 _t14 _t6 a l w}
                  let _t45 = showInt _t44  ; Δ{_t1 _t14 _t6 a l w} · makes String
                  let _t46 = call tot l  ; Δ{_t1 _t14 _t45 _t6 a l w}
                  let _t47 = showInt _t46  ; Δ{_t1 _t14 _t45 _t6 a w} · makes String
                  let _t48 = field cs w  ; Δ{_t1 _t14 _t45 _t47 _t6 a w}
                  let _t49 = call tot _t48  ; Δ{_t1 _t14 _t45 _t47 _t6 a w}
                  let _t50 = showInt _t49  ; Δ{_t1 _t14 _t45 _t47 _t6 a w} · makes String
                  let _t51 = rtcall axion_strcat " " _t50  ; Δ{_t1 _t14 _t45 _t47 _t50 _t6 a w} · makes String
                  let _t52 = rtcall axion_strcat _t47 _t51  ; Δ{_t1 _t14 _t45 _t47 _t51 _t6 a w} · makes String
                  let _t53 = rtcall axion_strcat " " _t52  ; Δ{_t1 _t14 _t45 _t52 _t6 a w} · makes String
                  let _t54 = rtcall axion_strcat _t45 _t53  ; Δ{_t1 _t14 _t45 _t53 _t6 a w} · makes String
                  let _t55 = putStrLn _t54  ; Δ{_t1 _t14 _t54 _t6 a w}
                  let a = call always w  ; Δ{_t1 _t14 _t6 w} · makes W
                  let l = call justList w  ; Δ{_t1 _t14 _t6 a w} · makes List$C
                  let w = call mk 2  ; Δ{_t1 _t14 _t6} · makes W
                  ret case _t55 of
                _ ->
              drop _t34 : W
              drop _t37 : String
              drop _t39 : String
              drop _t40 : String
              drop _t41 : String
              drop g : W
              let _t34 = call mk 2  ; Δ{_t1 _t14 _t6} · makes W
              let _t35 = field cs g  ; Δ{_t1 _t14 _t6 g}
              let _t36 = call tot _t35  ; Δ{_t1 _t14 _t6 g}
              let _t37 = showInt _t36  ; Δ{_t1 _t14 _t6 g} · makes String
              let _t38 = field f g  ; Δ{_t1 _t14 _t37 _t6 g}
              let _t39 = showInt _t38  ; Δ{_t1 _t14 _t37 _t6} · makes String
              let _t40 = rtcall axion_strcat " " _t39  ; Δ{_t1 _t14 _t37 _t39 _t6} · makes String
              let _t41 = rtcall axion_strcat _t37 _t40  ; Δ{_t1 _t14 _t37 _t40 _t6} · makes String
              let _t42 = putStrLn _t41  ; Δ{_t1 _t14 _t41 _t6}
              let g = call grab _t34 2  ; Δ{_t1 _t14 _t34 _t6} · makes W
              ret case _t42 of
            _ ->
          drop _t28 : String
          drop _t30 : String
          drop _t31 : String
          drop _t32 : String
          drop z : W
          let _t25 = call mk 3  ; Δ{_t1 _t14 _t6} · makes W
          let _t26 = field cs z  ; Δ{_t1 _t14 _t6 z}
          let _t27 = call tot _t26  ; Δ{_t1 _t14 _t6 z}
          let _t28 = showInt _t27  ; Δ{_t1 _t14 _t6 z} · makes String
          let _t29 = field f z  ; Δ{_t1 _t14 _t28 _t6 z}
          let _t30 = showInt _t29  ; Δ{_t1 _t14 _t28 _t6} · makes String
          let _t31 = rtcall axion_strcat " " _t30  ; Δ{_t1 _t14 _t28 _t30 _t6} · makes String
          let _t32 = rtcall axion_strcat _t28 _t31  ; Δ{_t1 _t14 _t28 _t31 _t6} · makes String
          let _t33 = putStrLn _t32  ; Δ{_t1 _t14 _t32 _t6}
          let z = call zoom _t25  ; Δ{_t1 _t14 _t25 _t6} · moves{_t25} · makes W
          ret case _t33 of
        _ ->
        drop $fieldget0 : Act
        drop c
        drop k : Key
        drop k : Key skip{1}
        drop rest : List$Key
        let $fieldcopy0 = call axion_copy_Act $fieldget0  ; Δ{k rest} · makes Act
        let $fieldcopy0 = call axion_copy_Act $fieldget0  ; Δ{} · makes Act
        let $fieldget0 = field kact k  ; Δ{k rest}
        let $fieldget0 = field kact k  ; Δ{}
        let _t1 = - i 1  ; Δ{k rest}
        let _t1 = - i 1  ; Δ{}
        let _t2 = call rebuild w rest  ; Δ{c rest} · moves{rest} · makes List$C
        let _t2 = field ct c  ; Δ{c rest}
        let _t3 = + _t2 9  ; Δ{c rest}
        let _t4 = update c { ct = _t3}  ; Δ{c rest} · makes heap
        let _t5 = call change w rest  ; Δ{c rest} · moves{rest} · makes List$C
        ret $fieldcopy0  ; Δ{$fieldcopy0 k} · moves{$fieldcopy0}
        ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
        ret call keyAct _t1 rest  ; Δ{} · makes Act
        ret call keyAct$own1 _t1 rest  ; Δ{rest} · moves{rest} · makes Act
        ret con Cons _t4 rest  ; Δ{_t4 rest} · moves{_t4 rest} · makes List$C
        ret con Cons c _t2  ; Δ{_t2 c} · moves{_t2 c} · makes List$C
        ret con Cons c _t5  ; Δ{_t5 c} · moves{_t5 c} · makes List$C
        ret con Cons c rest  ; Δ{c rest} · moves{c rest} · makes List$C
      drop _t13 : W
      drop _t14 : W skip{0}
      drop _t17 : String
      drop _t18 : W
      drop _t19 : List$C
      drop _t21 : String
      drop _t22 : String
      drop _t23 : String
      drop a
      drop a : Act
      drop a : Act
      drop c
      drop ks
      drop ks
      drop l
      drop l
      drop l
      drop l
      drop l
      drop l : List$C
      else
      else
      else
      else
      let _t0 = == i 1  ; Δ{k rest}
      let _t0 = == i 1  ; Δ{}
      let _t0 = field cid c  ; Δ{c rest}
      let _t0 = field cid c  ; Δ{c rest}
      let _t0 = field cid c  ; Δ{c r}
      let _t0 = field cid c  ; Δ{}
      let _t1 = * _t0 10  ; Δ{c r}
      let _t1 = * _t0 10  ; Δ{}
      let _t1 = == _t0 w  ; Δ{c rest}
      let _t1 = == _t0 w  ; Δ{c rest}
      let _t13 = call mk 3  ; Δ{_t1 _t6} · makes W
      let _t14 = call always _t13  ; Δ{_t1 _t13 _t6} · makes W
      let _t15 = field cs _t14  ; Δ{_t1 _t14 _t6}
      let _t16 = call tot _t15  ; Δ{_t1 _t14 _t6}
      let _t17 = showInt _t16  ; Δ{_t1 _t14 _t6} · makes String
      let _t18 = call mk 1  ; Δ{_t1 _t14 _t17 _t6} · makes W
      let _t19 = call justList _t18  ; Δ{_t1 _t14 _t17 _t18 _t6} · makes List$C
      let _t2 = field ct c  ; Δ{c r}
      let _t2 = field ct c  ; Δ{}
      let _t20 = call tot _t19  ; Δ{_t1 _t14 _t17 _t19 _t6}
      let _t21 = showInt _t20  ; Δ{_t1 _t14 _t17 _t6} · makes String
      let _t22 = rtcall axion_strcat " " _t21  ; Δ{_t1 _t14 _t17 _t21 _t6} · makes String
      let _t23 = rtcall axion_strcat _t17 _t22  ; Δ{_t1 _t14 _t17 _t22 _t6} · makes String
      let _t24 = putStrLn _t23  ; Δ{_t1 _t14 _t23 _t6}
      let _t3 = + _t1 _t2  ; Δ{r}
      let _t3 = + _t1 _t2  ; Δ{}
      let _t4 = call tot r  ; Δ{}
      let _t4 = call tot$own0 r  ; Δ{r} · moves{r}
      let _t5 = * _t4 100  ; Δ{}
      let _t5 = * _t4 100  ; Δ{}
      ret + _t3 _t5  ; Δ{}
      ret + _t3 _t5  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 100  ; Δ{}
      ret 100  ; Δ{}
      ret 1000  ; Δ{}
      ret 1000  ; Δ{}
      ret case _t24 of
      ret con Nil  ; Δ{} · makes List$C
      ret con Nil  ; Δ{} · makes List$C
      ret con None  ; Δ{} · makes Act
      ret con None  ; Δ{} · makes Act
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
      ret if _t1 then
      ret n  ; Δ{}
      ret n  ; Δ{}
    Cons c r ->
    Cons c r ->
    Cons c rest ->
    Cons c rest ->
    Cons k rest ->
    Cons k rest ->
    Go n ->
    Go n ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    None ->
    None ->
    Stop ->
    Stop ->
    _ ->
    drop w : W
    drop w : W skip{0}
    drop w : W skip{0}
    let $updfield1 = field cs w  ; Δ{}
    let $updfield1c0 = call axion_copy_List$C $updfield1  ; Δ{} · makes List$C
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Key _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = update w { cs = _t4}  ; Δ{_t4} · moves{_t4} · makes heap
    let _rcl2000001 = update w { f = k cs = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
    let _t1 = field cs w  ; Δ{}
    let _t2 = call rebuild t _t1  ; Δ{} · makes List$C
    let _t2 = field f w  ; Δ{}
    let _t3 = field cs w  ; Δ{}
    let _t3 = update w { cs = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
    let _t4 = + t 1  ; Δ{_t3}
    let _t4 = call change _t2 _t3  ; Δ{} · makes List$C
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 7  ; Δ{l}
    ret 7  ; Δ{l}
    ret 8  ; Δ{l}
    ret 8  ; Δ{l}
    ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
    ret _rcl2000001  ; Δ{_rcl2000001} · moves{_rcl2000001}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$C _dd1  ; Δ{}
    ret call axion_drop_List$Key _dd1  ; Δ{}
    ret call setF _t3 _t4  ; Δ{_t3} · moves{_t3} · makes W
    ret w  ; Δ{}
    ret w  ; Δ{}
    ret w  ; Δ{}
   --> axionc/tests/fixtures/record_field_consume.axi:27:37
   |
   |                                     ^^^^^^^^^^^ write `l`
  ; Δ{_t1 _t14 _t6 a w}
  ; Δ{_t1 _t14 _t6}
  ; Δ{_t1 _t14 _t6}
  ; Δ{_t1 _t14 _t6}
  ; Δ{_t1 _t6}
  ; Δ{c rest}
  ; Δ{c rest}
  ; Δ{k rest}
  ; Δ{l}
  ; Δ{l}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: the scrutinee is the same value; building it again allocates a copy
  drop _t1 : W skip{0}
  drop _t10 : String
  drop _t11 : String
  drop _t4 : String
  drop _t6 : W skip{0}
  drop _t9 : String
  drop w : W
  drop w : W
  drop w : W skip{1}
  else
  else
  else
  else
  else
  else
  else
  else
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let _d1000000 = update w { cs = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_free _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == t 0  ; Δ{}
  let _t0 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t0 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t0 = call mk 2  ; Δ{} · makes W
  let _t0 = con Go m  ; Δ{} · makes Act
  let _t0 = field f w  ; Δ{}
  let _t0 = field f w  ; Δ{}
  let _t0 = field f w  ; Δ{}
  let _t0 = field f w  ; Δ{}
  let _t0 = field f w  ; Δ{}
  let _t0 = field f w  ; Δ{}
  let _t0 = record C { cid = 1 ct = 0}  ; Δ{} · makes C
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == k _t0  ; Δ{}
  let _t1 = > k 1  ; Δ{l}
  let _t1 = > k 1  ; Δ{l}
  let _t1 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t1 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t1 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t1 = call axion_copy_List$C $embedfield0  ; Δ{} · makes List$C
  let _t1 = call onePath _t0  ; Δ{_t0} · moves{_t0} · makes W
  let _t1 = record C { cid = 2 ct = 0}  ; Δ{_t0} · makes C
  let _t1 = record Key { ksym = 1 kact = _t0}  ; Δ{_t0} · moves{_t0} · makes Key
  let _t10 = rtcall axion_strcat " " _t9  ; Δ{_t1 _t4 _t6 _t9} · makes String
  let _t11 = rtcall axion_strcat _t4 _t10  ; Δ{_t1 _t10 _t4 _t6} · makes String
  let _t12 = putStrLn _t11  ; Δ{_t1 _t11 _t6}
  let _t2 = call change _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$C
  let _t2 = call change _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$C
  let _t2 = con Stop  ; Δ{_t1} · makes Act
  let _t2 = field cs _t1  ; Δ{_t1}
  let _t2 = record C { cid = 3 ct = 0}  ; Δ{_t0 _t1} · makes C
  let _t2 = update w { cs = l f = g}  ; Δ{l} · moves{l} · makes heap
  let _t2 = update w { cs = l f = g}  ; Δ{l} · moves{l} · makes heap
  let _t3 = + g 1  ; Δ{_t2}
  let _t3 = + g 1  ; Δ{_t2}
  let _t3 = call tot _t2  ; Δ{_t1}
  let _t3 = con Nil  ; Δ{_t0 _t1 _t2} · makes List$C
  let _t3 = record Key { ksym = 2 kact = _t2}  ; Δ{_t1 _t2} · moves{_t2} · makes Key
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t1 _t2 _t3} · moves{_t2 _t3} · makes List$C
  let _t4 = con Nil  ; Δ{_t1 _t3} · makes List$Key
  let _t4 = showInt _t3  ; Δ{_t1} · makes String
  let _t5 = call mk 0  ; Δ{_t1 _t4} · makes W
  let _t5 = con Cons _t1 _t4  ; Δ{_t0 _t1 _t4} · moves{_t1 _t4} · makes List$C
  let _t5 = con Cons _t3 _t4  ; Δ{_t1 _t3 _t4} · moves{_t3 _t4} · makes List$Key
  let _t6 = call onePath _t5  ; Δ{_t1 _t4 _t5} · moves{_t5} · makes W
  let _t6 = con Cons _t0 _t5  ; Δ{_t0 _t5} · moves{_t0 _t5} · makes List$C
  let _t7 = field cs _t6  ; Δ{_t1 _t4 _t6}
  let _t8 = call tot _t7  ; Δ{_t1 _t4 _t6}
  let _t9 = showInt _t8  ; Δ{_t1 _t4 _t6} · makes String
  let g = if _t1 then
  let g = if _t1 then
  let l = call rebuild k _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  let l = call rebuild k _t0  ; Δ{_t0} · moves{_t0} · makes List$C
  let t = field f w  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 w} · moves{_d1000000}
  ret call axion_drop_List$C _dd0  ; Δ{}
  ret call axion_drop_List$C _dd0  ; Δ{}
  ret call change _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$C
  ret call change _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$C
  ret call setF _t2 _t3  ; Δ{_t2} · moves{_t2} · makes W
  ret call setF _t2 _t3  ; Δ{_t2} · moves{_t2} · makes W
  ret case _t12 of
  ret case a of
  ret case a of
  ret case ks of
  ret case ks of
  ret case l of
  ret case l of
  ret case l of
  ret case l of
  ret con Cons _t1 _t5  ; Δ{_t1 _t5} · moves{_t1 _t5} · makes List$Key
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret record W { cs = _t6 f = k}  ; Δ{_t6} · moves{_t6} · makes W
  ret rtcall axion_array_free _p  ; Δ{}
  ret update w { cs = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
27 |   Cons c rest -> if cid c == w then Cons c rest else Cons c (rebuild w rest)
always w  =
always$own0 w  =
axion_drop_Array _p  =
axion_drop_Key _p  =
axion_drop_List _p  =
axion_drop_List$C _p  =
axion_drop_List$Key _p  =
axion_drop_W _p  =
axion_drop_W_skip_1 _p  =
change w l  =
grab w k  =
grab$own0 w k  =
hint[AX0928]: this builds again the `Cons` it matched: it is `l`
justList w  =
justList$own0 w  =
keyAct i ks  =
keyAct$own1 i ks  =
main  =
mk k  =
onePath w  =
rebuild w l  =
score a  =
score$own0 a  =
setF w k  =
table m  =
tot l  =
tot$own0 l  =
zoom w  =

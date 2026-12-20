


















































              drop _t54 : List$String
              drop _t58 : String
              drop qs : List$tuple2$Int$Activ
              let _d1000000 = putStrLn _t58  ; Δ{_t58}
              let _t52 = con Nil  ; Δ{qs} · makes List$String
              let _t53 = con Cons "x" _t52  ; Δ{_t52 qs} · moves{_t52} · makes List$String
              let _t54 = con Cons "hij" _t53  ; Δ{_t53 qs} · moves{_t53} · makes List$String
              let _t55 = call asked _t54 qs  ; Δ{_t54 qs}
              let _t56 = call length qs  ; Δ{qs}
              let _t57 = + _t55 _t56  ; Δ{}
              let _t58 = showInt _t57  ; Δ{} · makes String
              ret _d1000000  ; Δ{}
            _ ->
            ret $tup4  ; Δ{}
          ($tup4, _) ->
          drop _t46 : List$Int
          drop _t50 : String
          drop used : List$String
          drop used : List$String
          drop w : tuple3$Int$Int$String
          drop w : tuple3$Int$Int$String
          drop y : tuple3$Int$Int$String
          drop ys
          drop ys
          let _t0 = con Cons z zs  ; Δ{y z zs} · moves{z zs} · makes List$tuple3$Int$Int$String
          let _t3 = + i sf  ; Δ{used w}
          let _t3 = + i sf  ; Δ{used w}
          let _t37 = rtcall axion_strcat "h" "ij"  ; Δ{} · makes String
          let _t38 = con Activate _t37 5  ; Δ{_t37} · moves{_t37} · makes Activ
          let _t39 = tuple 1 _t38  ; Δ{_t38} · moves{_t38} · makes heap
          let _t4 = call length used  ; Δ{used w}
          let _t4 = call length used  ; Δ{used w}
          let _t40 = con TokenAsked 6  ; Δ{_t39} · makes Activ
          let _t41 = tuple 2 _t40  ; Δ{_t39 _t40} · moves{_t40} · makes heap
          let _t42 = con Nil  ; Δ{_t39 _t41} · makes List$tuple2$Int$Activ
          let _t43 = con Cons _t41 _t42  ; Δ{_t39 _t41 _t42} · moves{_t41 _t42} · makes List$tuple2$Int$Activ
          let _t45 = call map$$sndTaken qs  ; Δ{qs} · makes List$Maybe$String
          let _t46 = call map$$hoflam14 _t45  ; Δ{_t45 qs} · moves{_t45} · makes List$Int
          let _t47 = call sum _t46  ; Δ{_t46 qs}
          let _t48 = call length qs  ; Δ{qs}
          let _t49 = + _t47 _t48  ; Δ{qs}
          let _t50 = showInt _t49  ; Δ{qs} · makes String
          let _t51 = putStrLn _t50  ; Δ{_t50 qs}
          let qs = con Cons _t39 _t43  ; Δ{_t39 _t43} · moves{_t39 _t43} · makes List$tuple2$Int$Activ
          ret + _t3 _t4  ; Δ{}
          ret + _t3 _t4  ; Δ{}
          ret call last$(Int,Int,String) _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple3$Int$Int$String
          ret case _t51 of
          ret con Just y  ; Δ{y} · moves{y} · makes Maybe$tuple3$Int$Int$String
        (i, sf, _) ->
        (i, sf, _) ->
        Cons z zs ->
        Nil ->
        _ ->
        let $borrowcopy0 = rtcall axion_strcat tok ""  ; Δ{} · makes String
        let _t2 = case p of
        let _t3 = tuple _t2 sf $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
        let _t4 = con Nil  ; Δ{_t3} · makes List$tuple3$Int$Int$String
        ret $tup0  ; Δ{}
        ret $tup1  ; Δ{}
        ret 1  ; Δ{}
        ret call any$$hoflamcap0 _cap0 ys  ; Δ{}
        ret con Cons _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes List$tuple3$Int$Int$String
        ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$String
      ($tup0, _) ->
      (_, $tup1) ->
      drop _cap0 : List$String
      drop _t2
      drop _t2
      drop _t2 : Maybe$tuple3$Int$Int$String
      drop _t2 : Maybe$tuple3$Int$Int$String
      drop _t26 : List$tuple2$Int$String
      drop _t30 : List$tuple2$Int$String
      drop _t35 : String
      drop d : String
      drop m
      drop m
      drop ps : List$tuple2$Activ$Activ
      drop used : List$String
      drop used : List$String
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
      else
      else
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let $borrowcopy0 = rtcall axion_strcat tok ""  ; Δ{} · makes String
      let $borrowcopy0 = rtcall axion_strcat tok ""  ; Δ{} · makes String
      let $borrowcopy0 = rtcall axion_strcat tok ""  ; Δ{} · makes String
      let _d1000000 = call length used  ; Δ{_t2 used}
      let _d1000000 = call length used  ; Δ{_t2 used}
      let _t0 = call append$(Int,Int,String) zs ys  ; Δ{z zs} · moves{zs} · makes List$tuple3$Int$Int$String
      let _t0 = call boxed y  ; Δ{} · makes tuple2$Int$String
      let _t0 = call concat$(Int,Int,String) ys  ; Δ{y ys} · moves{ys} · makes List$tuple3$Int$Int$String
      let _t0 = call eitherHalf _cap0 y  ; Δ{} · makes tuple2$Int$String
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call hoflam12 y  ; Δ{}
      let _t0 = call hoflam14 y  ; Δ{y ys} · moves{y}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call hoflamcap1 _cap0 y  ; Δ{} · makes List$tuple3$Int$Int$String
      let _t0 = call hoflamcap1 _cap0 y  ; Δ{} · makes List$tuple3$Int$Int$String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sndTaken y  ; Δ{} · makes Maybe$String
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t1 = call any$$hoflamcap0 tok known  ; Δ{}
      let _t1 = call map$$boxed ys  ; Δ{_t0} · makes List$tuple2$Int$String
      let _t1 = call map$$eitherHalf _cap0 ys  ; Δ{_t0} · makes List$tuple2$Int$String
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$String
      let _t1 = call map$$hoflam12 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam14 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflamcap1 _cap0 ys  ; Δ{_t0} · makes List$List$tuple3$Int$Int$String
      let _t1 = call map$$hoflamcap1$own0 _cap0 ys  ; Δ{_t0} · makes List$List$tuple3$Int$Int$String
      let _t1 = call map$$sndTaken ys  ; Δ{_t0} · makes List$Maybe$String
      let _t14 = rtcall axion_strcat "c" "d"  ; Δ{} · makes String
      let _t15 = con Activate _t14 1  ; Δ{_t14} · moves{_t14} · makes Activ
      let _t16 = con TokenAsked 2  ; Δ{_t15} · makes Activ
      let _t17 = tuple _t15 _t16  ; Δ{_t15 _t16} · moves{_t15 _t16} · makes heap
      let _t18 = con TokenAsked 3  ; Δ{_t17} · makes Activ
      let _t19 = rtcall axion_strcat "e" "fg"  ; Δ{_t17 _t18} · makes String
      let _t20 = con Activate _t19 4  ; Δ{_t17 _t18 _t19} · moves{_t19} · makes Activ
      let _t21 = tuple _t18 _t20  ; Δ{_t17 _t18 _t20} · moves{_t18 _t20} · makes heap
      let _t22 = con Nil  ; Δ{_t17 _t21} · makes List$tuple2$Activ$Activ
      let _t23 = con Cons _t21 _t22  ; Δ{_t17 _t21 _t22} · moves{_t21 _t22} · makes List$tuple2$Activ$Activ
      let _t24 = 1  ; Δ{ps}
      let _t26 = call map$$eitherHalf _t24 ps  ; Δ{ps} · makes List$tuple2$Int$String
      let _t27 = call lens _t26  ; Δ{_t26 ps}
      let _t28 = 0  ; Δ{ps}
      let _t30 = call map$$eitherHalf _t28 ps  ; Δ{ps} · makes List$tuple2$Int$String
      let _t31 = call lens _t30  ; Δ{_t30 ps}
      let _t32 = + _t27 _t31  ; Δ{ps}
      let _t33 = call length ps  ; Δ{ps}
      let _t34 = + _t32 _t33  ; Δ{}
      let _t35 = showInt _t34  ; Δ{} · makes String
      let _t36 = putStrLn _t35  ; Δ{_t35}
      let ps = con Cons _t17 _t23  ; Δ{_t17 _t23} · moves{_t17 _t23} · makes List$tuple2$Activ$Activ
      ret $tup2  ; Δ{}
      ret $tup3  ; Δ{}
      ret $tup5  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call append$(Int,Int,String) y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$tuple3$Int$Int$String
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t36 of
      ret case w of
      ret case w of
      ret case ys of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$tuple3$Int$Int$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$tuple3$Int$Int$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Maybe$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$tuple3$Int$Int$String
      ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$List$tuple3$Int$Int$String
      ret con Nil  ; Δ{} · makes List$List$tuple3$Int$Int$String
      ret con Nil  ; Δ{} · makes List$Maybe$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$tuple2$Int$String
      ret con Nil  ; Δ{} · makes List$tuple2$Int$String
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$String
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$String
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple3$Int$Int$String
      ret d  ; Δ{}
      ret if _t0 then
      ret if _t1 then
      ret tok  ; Δ{}
      ret tuple 0 ""  ; Δ{} · makes heap
      ret tuple 0 ""  ; Δ{} · makes heap
      ret tuple sf $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
      ret tuple sf $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
      ret x  ; Δ{}
      ret ys  ; Δ{}
    (_, $tup2) ->
    (_, $tup3) ->
    (_, $tup5) ->
    (_, _, tok) ->
    Activate tok _ ->
    Activate tok sf ->
    Activate tok sf ->
    Activate tok sf ->
    Box _ x ->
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
    Cons z zs ->
    Just w ->
    Just w ->
    Just x ->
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
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_Box _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$tuple3$Int$Int$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_Maybe$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Activ$Activ _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Activ _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple3$Int$Int$String _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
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
    ret call axion_drop_List$Box _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$tuple3$Int$Int$String _dd1  ; Δ{}
    ret call axion_drop_List$Maybe$String _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Activ$Activ _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Activ _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple3$Int$Int$String _dd1  ; Δ{}
    ret call axion_drop_tuple3$Int$Int$String _dd0  ; Δ{}
    ret case p of
    ret case p of
  ; Δ{_t2 used}
  ; Δ{_t2 used}
  ; Δ{qs}
  ; Δ{used w}
  ; Δ{used w}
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
  drop _t0
  drop _t0 : String
  drop _t12 : String
  drop _t8 : List$tuple2$Int$String
  drop bs : List$Box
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
  let _d1000000 = call maybe$String$String d _t0 m  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_str_len _t0  ; Δ{_t0}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_Activ _dd0  ; Δ{}
  let _dd1 = call axion_drop_Activ _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = == _tag 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_Activ _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call fromMaybe$String "" m  ; Δ{} · makes String
  let _t0 = call map$$hoflamcap1 _cap0 xs  ; Δ{} · makes List$List$tuple3$Int$Int$String
  let _t0 = call map$$hoflamcap1$own0 _cap0 xs  ; Δ{} · makes List$List$tuple3$Int$Int$String
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = case w of
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = rtcall axion_str_cmp t tok  ; Δ{}
  let _t0 = rtcall axion_strcat "a" "b"  ; Δ{} · makes String
  let _t1 = call map$$hoflam12 ws  ; Δ{} · makes List$Int
  let _t1 = con Activate _t0 5  ; Δ{_t0} · moves{_t0} · makes Activ
  let _t10 = call length bs  ; Δ{bs}
  let _t11 = + _t9 _t10  ; Δ{}
  let _t12 = showInt _t11  ; Δ{} · makes String
  let _t13 = putStrLn _t12  ; Δ{_t12}
  let _t2 = call last$(Int,Int,String) wanted  ; Δ{used wanted} · moves{wanted} · makes Maybe$tuple3$Int$Int$String
  let _t2 = call last$(Int,Int,String) wanted  ; Δ{used wanted} · moves{wanted} · makes Maybe$tuple3$Int$Int$String
  let _t2 = con Box 1 _t1  ; Δ{_t1} · moves{_t1} · makes Box
  let _t3 = con TokenAsked 3  ; Δ{_t2} · makes Activ
  let _t4 = con Box 2 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes Box
  let _t5 = con Nil  ; Δ{_t2 _t4} · makes List$Box
  let _t6 = con Cons _t4 _t5  ; Δ{_t2 _t4 _t5} · moves{_t4 _t5} · makes List$Box
  let _t8 = call map$$boxed bs  ; Δ{bs} · makes List$tuple2$Int$String
  let _t9 = call lens _t8  ; Δ{_t8 bs}
  let _tag = loadraw _p+0  ; Δ{}
  let a = case p of
  let a = if b then
  let bs = con Cons _t2 _t6  ; Δ{_t2 _t6} · moves{_t2 _t6} · makes List$Box
  let used = call map$$hoflam10 wanted  ; Δ{wanted} · makes List$String
  let used = call map$$hoflam10 wanted  ; Δ{wanted} · makes List$String
  let wanted = call concatMap$$hoflamcap1 known reqs  ; Δ{} · makes List$tuple3$Int$Int$String
  let wanted = call concatMap$$hoflamcap1$own0 known reqs  ; Δ{} · makes List$tuple3$Int$Int$String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret call axion_drop_Activ _dd0  ; Δ{}
  ret call concat$(Int,Int,String) _t0  ; Δ{_t0} · moves{_t0} · makes List$tuple3$Int$Int$String
  ret call concat$(Int,Int,String) _t0  ; Δ{_t0} · moves{_t0} · makes List$tuple3$Int$Int$String
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret case _t0 of
  ret case _t0 of
  ret case _t13 of
  ret case _t2 of
  ret case _t2 of
  ret case a of
  ret case a of
  ret case m of
  ret case w of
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
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_len _t0  ; Δ{}
  ret x  ; Δ{}
any$$hoflamcap0 _cap0 xs  =
append$(Int,Int,String) xs ys  =
asked known reqs  =
asked$own0 known reqs  =
axion_drop_Activ _p  =
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$tuple3$Int$Int$String _p  =
axion_drop_List$Maybe$String _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$Activ$Activ _p  =
axion_drop_List$tuple2$Int$Activ _p  =
axion_drop_List$tuple2$Int$String _p  =
axion_drop_List$tuple3$Int$Int$String _p  =
axion_drop_Maybe$String _p  =
axion_drop_Maybe$tuple3$Int$Int$String _p  =
axion_drop_tuple2$Activ$Activ _p  =
axion_drop_tuple2$Int$Activ _p  =
axion_drop_tuple2$Int$String _p  =
axion_drop_tuple3$Int$Int$String _p  =
boxed p  =
concat$(Int,Int,String) xs  =
concatMap$$hoflamcap1 _cap0 xs  =
concatMap$$hoflamcap1$own0 _cap0 xs  =
eitherHalf b p  =
fromMaybe$String d m  =
hoflam10 w  =
hoflam12 w  =
hoflam14 m  =
hoflamcap0 tok t  =
hoflamcap1 known p  =
lam$0 [env ]x  =
last$(Int,Int,String) xs  =
length xs  =
lens ws  =
main  =
map$$boxed xs  =
map$$eitherHalf _cap0 xs  =
map$$hoflam10 xs  =
map$$hoflam12 xs  =
map$$hoflam14 xs  =
map$$hoflamcap1 _cap0 xs  =
map$$hoflamcap1$own0 _cap0 xs  =
map$$sndTaken xs  =
maybe$String$String d f m  =
sndTaken p  =
sum xs  =
sum$own0 xs  =

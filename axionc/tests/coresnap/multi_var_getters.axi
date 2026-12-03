




























                      drop _t13 : String
                      drop _t17 : String
                      drop _t21 : String
                      drop _t34 : String
                      drop _t35 : String
                      drop _t48 : String
                      drop k : String
                      drop names : List$String
                      drop p$6 : tuple2$String$List$Int skip{0 1}
                      drop v : List$Int
                      let _d1000000 = putStrLn _t48  ; Δ{_t48}
                      let _d1000001 = rtcall axion_strcat k _t34  ; Δ{_t34 names nums p$6 table} · makes String
                      let _t34 = call show$List$Int v  ; Δ{names nums p$6 table} · makes String
                      let _t48 = rtcall axion_str_join "," names  ; Δ{names} · makes String
                      ret _d1000000  ; Δ{}
                      ret _d1000001  ; Δ{_d1000001 names nums p$6 table} · moves{_d1000001}
                    (k, v) ->
                    _ ->
                  drop _t20 : String
                  drop _t33
                  drop _t33
                  drop _t38 : String
                  drop _t40 : String
                  drop _t42 : String
                  drop _t43 : String
                  drop _t44 : String
                  drop _t45 : String
                  drop _t46 : String
                  drop b
                  drop nums : List$List$Int
                  drop table : List$tuple2$String$List$Int
                  drop x$4 : String
                  drop y$5 : String
                  let _d1000002 = rtcall axion_strcat x$4 _t20  ; Δ{_t20 names nums x$4} · makes String
                  let _t20 = rtcall axion_strcat "/" y$5  ; Δ{names nums x$4 y$5} · makes String
                  let _t37 = call length names  ; Δ{names nums table}
                  let _t38 = call show$Int _t37  ; Δ{names nums table} · makes String
                  let _t39 = call length nums  ; Δ{_t38 names nums table}
                  let _t40 = call show$Int _t39  ; Δ{_t38 names table} · makes String
                  let _t41 = call length table  ; Δ{_t38 _t40 names table}
                  let _t42 = call show$Int _t41  ; Δ{_t38 _t40 names} · makes String
                  let _t43 = rtcall axion_strcat " " _t42  ; Δ{_t38 _t40 _t42 names} · makes String
                  let _t44 = rtcall axion_strcat _t40 _t43  ; Δ{_t38 _t40 _t43 names} · makes String
                  let _t45 = rtcall axion_strcat " " _t44  ; Δ{_t38 _t44 names} · makes String
                  let _t46 = rtcall axion_strcat _t38 _t45  ; Δ{_t38 _t45 names} · makes String
                  let _t47 = putStrLn _t46  ; Δ{_t46 names}
                  ret _d1000002  ; Δ{_d1000002 names nums} · moves{_d1000002}
                  ret case _t47 of
                  ret case p$6 of
                  ret rtcall axion_strcat "-" ""  ; Δ{names nums table} · makes String
                Both x$4 y$5 ->
                Just p$6 ->
                Nothing ->
                _ ->
              drop _t16 : String
              drop _t19
              drop _t19
              drop p$1 : tuple2$List$Int$String skip{0 1}
              drop x$2 : List$Int
              drop y$3 : String
              let _d1000003 = rtcall axion_strcat _t16 y$3  ; Δ{_t16 names nums p$1} · makes String
              let _t16 = call show$List$Int x$2  ; Δ{names nums p$1} · makes String
              let _t23 = rtcall axion_strcat "a" ""  ; Δ{names nums} · makes String
              let _t24 = con Nil  ; Δ{_t23 names nums} · makes List$Int
              let _t25 = con Cons 7 _t24  ; Δ{_t23 _t24 names nums} · moves{_t24} · makes List$Int
              let _t26 = tuple _t23 _t25  ; Δ{_t23 _t25 names nums} · moves{_t23 _t25} · makes heap
              let _t27 = rtcall axion_strcat "b" ""  ; Δ{_t26 names nums} · makes String
              let _t28 = con Nil  ; Δ{_t26 _t27 names nums} · makes List$Int
              let _t29 = con Cons 8 _t28  ; Δ{_t26 _t27 _t28 names nums} · moves{_t28} · makes List$Int
              let _t30 = tuple _t27 _t29  ; Δ{_t26 _t27 _t29 names nums} · moves{_t27 _t29} · makes heap
              let _t31 = con Nil  ; Δ{_t26 _t30 names nums} · makes List$tuple2$String$List$Int
              let _t32 = con Cons _t30 _t31  ; Δ{_t26 _t30 _t31 names nums} · moves{_t30 _t31} · makes List$tuple2$String$List$Int
              let _t33 = call entry$String$List$Int table  ; Δ{names nums table} · makes Maybe$tuple2$String$List$Int
              let _t35 = case _t33 of
              let _t36 = putStrLn _t35  ; Δ{names nums table}
              let table = con Cons _t26 _t32  ; Δ{_t26 _t32 names nums} · moves{_t26 _t32} · makes List$tuple2$String$List$Int
              ret _d1000003  ; Δ{_d1000003 names nums p$1} · moves{_d1000003}
              ret case _t36 of
              ret case b of
              ret rtcall axion_strcat "-" ""  ; Δ{names nums} · makes String
            (x$2, y$3) ->
            Just b ->
            Nothing ->
            _ ->
          drop _t12 : String
          drop _t15
          drop _t15
          drop p : tuple2$String$List$Int skip{0 1}
          drop x : String
          drop y : List$Int
          let $borrowcopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
          let $borrowcopy0 = rtcall axion_strcat k ""  ; Δ{} · makes String
          let $borrowcopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
          let $borrowcopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
          let $borrowcopy1 = call axion_copy_List$Int v  ; Δ{$borrowcopy0} · makes List$Int
          let $borrowcopy1 = call axion_copy_List$Int y  ; Δ{$borrowcopy0} · makes List$Int
          let $borrowcopy1 = rtcall axion_strcat y ""  ; Δ{$borrowcopy0} · makes String
          let $borrowcopy1 = rtcall axion_strcat y ""  ; Δ{$borrowcopy0} · makes String
          let _d1000004 = rtcall axion_strcat x _t12  ; Δ{_t12 names nums p} · makes String
          let _t0 = con Both $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1}
          let _t0 = con Both x y  ; Δ{}
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes heap
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes heap
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes heap
          let _t0 = tuple k v  ; Δ{} · makes heap
          let _t0 = tuple x y  ; Δ{} · makes heap
          let _t12 = call show$List$Int y  ; Δ{names nums p} · makes String
          let _t19 = call bothOf$String$String names names  ; Δ{names nums} · makes Maybe$Both$String$String
          let _t21 = case _t19 of
          let _t22 = putStrLn _t21  ; Δ{names nums}
          ret _d1000004  ; Δ{_d1000004 names nums p} · moves{_d1000004}
          ret case _t22 of
          ret case p$1 of
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{}
          ret con Just _t0  ; Δ{}
          ret con Nothing  ; Δ{}
          ret con Nothing  ; Δ{}
          ret con Nothing  ; Δ{}
          ret con Nothing  ; Δ{}
          ret con Nothing  ; Δ{}
          ret rtcall axion_strcat "-" ""  ; Δ{names nums} · makes String
        (k, v) ->
        (k, v) ->
        (x, y) ->
        Cons y _ ->
        Cons y _ ->
        Cons y _ ->
        Cons y _ ->
        Cons y _ ->
        Just p$1 ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nothing ->
        _ ->
      drop _t11
      drop _t11
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = call axion_drop_Both$String$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$tuple2$String$List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_tuple2$List$Int$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_tuple2$String$List$Int _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
      let _dd3 = call axion_drop_tuple2$String$List$Int _dd2  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t15 = call firstPair$List$Int$String nums names  ; Δ{names nums} · makes Maybe$tuple2$List$Int$String
      let _t17 = case _t15 of
      let _t18 = putStrLn _t17  ; Δ{names nums}
      ret + 1 _t0  ; Δ{}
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
      ret case _t18 of
      ret case p of
      ret case p of
      ret case p of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret rtcall axion_strcat "-" ""  ; Δ{names nums} · makes String
    Cons p _ ->
    Cons p _ ->
    Cons x _ ->
    Cons x _ ->
    Cons x _ ->
    Cons x _ ->
    Cons x _ ->
    Cons y ys ->
    Cons y ys ->
    Just p ->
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
    _ ->
    else
    else
    else
    else
    else
    else
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dd5 = if _dd4 then
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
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
  ; Δ{_t11 names nums}
  ; Δ{_t15 names nums}
  ; Δ{_t19 names nums}
  ; Δ{_t33 names nums table}
  ; Δ{b names nums}
  ; Δ{names nums p$1}
  ; Δ{names nums p$6 table}
  ; Δ{names nums p}
  ; Δ{names nums table}
  ; Δ{names nums}
  ; Δ{names nums}
  ; Δ{names nums}
  ; Δ{names}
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
  drop _t1 : String
  drop _t2 : String
  else
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = rtcall axion_strcat "ana" ""  ; Δ{} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "bo" ""  ; Δ{_t0} · makes String
  let _t10 = con Cons _t8 _t9  ; Δ{_t6 _t8 _t9 names} · moves{_t8 _t9} · makes List$List$Int
  let _t11 = call pairOf$String$List$Int names nums  ; Δ{names nums} · makes Maybe$tuple2$String$List$Int
  let _t13 = case _t11 of
  let _t14 = putStrLn _t13  ; Δ{names nums}
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$String
  let _t4 = con Nil  ; Δ{names} · makes List$Int
  let _t5 = con Cons 2 _t4  ; Δ{_t4 names} · moves{_t4} · makes List$Int
  let _t6 = con Cons 1 _t5  ; Δ{_t5 names} · moves{_t5} · makes List$Int
  let _t7 = con Nil  ; Δ{_t6 names} · makes List$Int
  let _t8 = con Cons 3 _t7  ; Δ{_t6 _t7 names} · moves{_t7} · makes List$Int
  let _t9 = con Nil  ; Δ{_t6 _t8 names} · makes List$List$Int
  let names = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$String
  let nums = con Cons _t6 _t10  ; Δ{_t10 _t6 names} · moves{_t10 _t6} · makes List$List$Int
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
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call firstPair$List$Int$String$go xs ys  ; Δ{} · makes Maybe$tuple2$List$Int$String
  ret call firstPair$go xs ys  ; Δ{}
  ret call pairOf p q  ; Δ{} · makes Maybe
  ret call pairOf$List$Int$String p q  ; Δ{} · makes Maybe$tuple2$List$Int$String
  ret case _t14 of
  ret case ps of
  ret case ps of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Both$String _p  =
axion_drop_Both$String$String _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$String$List$Int _p  =
axion_drop_Maybe$Both$String$String _p  =
axion_drop_Maybe$tuple2$List$Int$String _p  =
axion_drop_Maybe$tuple2$String$List$Int _p  =
axion_drop_tuple2$List$Int$String _p  =
axion_drop_tuple2$String$List$Int _p  =
bothOf xs ys  =
bothOf$String$String xs ys  =
entry ps  =
entry$String$List$Int ps  =
firstPair xs ys  =
firstPair$List$Int$String xs ys  =
firstPair$List$Int$String$go p q  =
firstPair$go p q  =
length xs  =
main  =
pairOf xs ys  =
pairOf$List$Int$String xs ys  =
pairOf$String$List$Int xs ys  =
show$Int x  =
show$List$Int xs  =
showListItems$Int xs  =

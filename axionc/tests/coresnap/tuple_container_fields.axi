




























                              drop n : tuple2$tuple2$String$Int$tuple2$String$Int skip{1}
                              let _d1000001 = $tup11  ; Δ{_t55 m n r t u v}
                              ret _d1000001  ; Δ{_t55 m n r t u v}
                              ret call axion_copy_tuple2$String$Int $tup10  ; Δ{m n r t u v} · makes tuple2$String$Int
                            ($tup10, _) ->
                            (_, $tup11) ->
                          drop _t16 : String
                          drop _t18 : String
                          drop _t55 : String
                          drop _t57 : String
                          drop _t58 : String
                          drop m : tuple2$Maybe$String$Maybe$String skip{1}
                          drop x : B
                          drop y : List$String
                          let _d1000000 = putStrLn _t58  ; Δ{_t58 m n r t u v}
                          let _d1000002 = $tup9  ; Δ{_t45 m r t u v}
                          let _t50 = rtcall axion_strcat "o" "p"  ; Δ{m r t u v} · makes String
                          let _t51 = tuple _t50 1  ; Δ{_t50 m r t u v} · moves{_t50} · makes heap
                          let _t52 = rtcall axion_strcat "q" "r"  ; Δ{_t51 m r t u v} · makes String
                          let _t53 = tuple _t52 2  ; Δ{_t51 _t52 m r t u v} · moves{_t52} · makes heap
                          let _t54 = case n of
                          let _t55 = call fst$String$Int _t54  ; Δ{m n r t u v} · makes String
                          let _t56 = case n of
                          let _t57 = call fst$String$Int _t56  ; Δ{_t55 m n r t u v} · makes String
                          let _t58 = rtcall axion_strcat _t55 _t57  ; Δ{_t55 _t57 m n r t u v} · makes String
                          let n = tuple _t51 _t53  ; Δ{_t51 _t53 m r t u v} · moves{_t51 _t53} · makes heap
                          ret _d1000000  ; Δ{m n r t u v}
                          ret _d1000002  ; Δ{_t45 m r t u v}
                          ret call axion_copy_Maybe$String $tup8  ; Δ{m r t u v} · makes Maybe$String
                        ($tup8, _) ->
                        (_, $tup9) ->
                        _ ->
                      drop _t45 : String
                      drop _t47 : String
                      drop _t48 : String
                      drop v : tuple2$List$String$List$String skip{1}
                      let _d1000003 = $tup7  ; Δ{r t u v}
                      let _t40 = rtcall axion_strcat "k" "l"  ; Δ{r t u v} · makes String
                      let _t41 = con Just _t40  ; Δ{_t40 r t u v} · moves{_t40} · makes Maybe$String
                      let _t42 = rtcall axion_strcat "m" "n"  ; Δ{_t41 r t u v} · makes String
                      let _t43 = con Just _t42  ; Δ{_t41 _t42 r t u v} · moves{_t42} · makes Maybe$String
                      let _t44 = case m of
                      let _t45 = call fromMaybe$String "" _t44  ; Δ{m r t u v} · makes String
                      let _t46 = case m of
                      let _t47 = call fromMaybe$String "" _t46  ; Δ{_t45 m r t u v} · makes String
                      let _t48 = rtcall axion_strcat _t45 _t47  ; Δ{_t45 _t47 m r t u v} · makes String
                      let _t49 = putStrLn _t48  ; Δ{_t48 m r t u v}
                      let m = tuple _t41 _t43  ; Δ{_t41 _t43 r t u v} · moves{_t41 _t43} · makes heap
                      ret _d1000003  ; Δ{r t u v}
                      ret call axion_copy_List$String $tup6  ; Δ{r t u v} · makes List$String
                      ret case _t49 of
                    ($tup6, _) ->
                    (_, $tup7) ->
                    _ ->
                  drop _t38 : String
                  let _t29 = rtcall axion_strcat "g" "h"  ; Δ{r t u} · makes String
                  let _t30 = con Nil  ; Δ{_t29 r t u} · makes List$String
                  let _t31 = con Cons _t29 _t30  ; Δ{_t29 _t30 r t u} · moves{_t29 _t30} · makes List$String
                  let _t32 = rtcall axion_strcat "i" "j"  ; Δ{_t31 r t u} · makes String
                  let _t33 = con Nil  ; Δ{_t31 _t32 r t u} · makes List$String
                  let _t34 = con Cons _t32 _t33  ; Δ{_t31 _t32 _t33 r t u} · moves{_t32 _t33} · makes List$String
                  let _t35 = case v of
                  let _t36 = case v of
                  let _t37 = call append _t35 _t36  ; Δ{r t u v} · makes List$String
                  let _t38 = call strConcat$own0 _t37  ; Δ{_t37 r t u v} · moves{_t37} · makes String
                  let _t39 = putStrLn _t38  ; Δ{_t38 r t u v}
                  let v = tuple _t31 _t34  ; Δ{_t31 _t34 r t u} · moves{_t31 _t34} · makes heap
                  ret case _t39 of
                  ret putStrLn "e"  ; Δ{r t u}
                  ret putStrLn s  ; Δ{r t u}
                B s ->
                E ->
                _ ->
              drop u : tuple2$B$List$String skip{1}
              let _d1000004 = $tup5  ; Δ{r t u}
              let _t28 = case x of
              ret _d1000004  ; Δ{r t u}
              ret call axion_copy_B $tup4  ; Δ{r t u} · makes B
              ret case _t28 of
            ($tup4, _) ->
            (_, $tup5) ->
            _ ->
          drop _t26 : String
          drop r : tuple2$R$R skip{1}
          let _d1000005 = $tup3  ; Δ{r t}
          let _t21 = rtcall axion_strcat "e" "f"  ; Δ{r t} · makes String
          let _t22 = con B _t21  ; Δ{_t21 r t} · moves{_t21} · makes B
          let _t23 = rtcall axion_strcat "x" "y"  ; Δ{_t22 r t} · makes String
          let _t24 = con Nil  ; Δ{_t22 _t23 r t} · makes List$String
          let _t25 = con Cons _t23 _t24  ; Δ{_t22 _t23 _t24 r t} · moves{_t23 _t24} · makes List$String
          let _t26 = call strConcat y  ; Δ{r t u} · makes String
          let _t27 = putStrLn _t26  ; Δ{_t26 r t u}
          let u = tuple _t22 _t25  ; Δ{_t22 _t25 r t} · moves{_t22 _t25} · makes heap
          let x = case u of
          let y = case u of
          ret _d1000005  ; Δ{r t}
          ret call axion_copy_R $tup2  ; Δ{r t} · makes R
          ret case _t27 of
        ($tup2, _) ->
        (_, $tup3) ->
        _ ->
      drop _t15 : R skip{0}
      drop _t17 : R skip{0}
      drop _t19 : String
      drop d : String
      drop m
      drop m
      drop p : tuple2$String$Int skip{0}
      drop t : tuple2$List$Int$List$Int skip{1}
      drop xs
      drop xs
      let _d1000006 = $tup1  ; Δ{t}
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call length ys  ; Δ{}
      let _t11 = rtcall axion_strcat "a" "b"  ; Δ{t} · makes String
      let _t12 = record R { nm = _t11 k = 1}  ; Δ{_t11 t} · moves{_t11} · makes R
      let _t13 = rtcall axion_strcat "c" "d"  ; Δ{_t12 t} · makes String
      let _t14 = record R { nm = _t13 k = 2}  ; Δ{_t12 _t13 t} · moves{_t13} · makes R
      let _t15 = case r of
      let _t16 = field nm _t15  ; Δ{r t}
      let _t17 = case r of
      let _t18 = field nm _t17  ; Δ{r t}
      let _t19 = rtcall axion_strcat _t16 _t18  ; Δ{r t} · makes String
      let _t20 = putStrLn _t19  ; Δ{_t19 r t}
      let r = tuple _t12 _t14  ; Δ{_t12 _t14 t} · moves{_t12 _t14} · makes heap
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000006  ; Δ{t}
      ret a  ; Δ{p}
      ret call axion_copy_List$Int $tup0  ; Δ{t} · makes List$Int
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t20 of
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret d  ; Δ{}
      ret ys  ; Δ{}
    ($tup0, _) ->
    (_, $tup1) ->
    (a, b) ->
    Cons y ys ->
    Cons z zs ->
    Just x ->
    Nil ->
    Nil ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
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
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{_t45 m r t u v}
  ; Δ{_t55 m n r t u v}
  ; Δ{m n r t u v}
  ; Δ{m r t u v}
  ; Δ{m r t u v}
  ; Δ{r t u v}
  ; Δ{r t u v}
  ; Δ{r t u v}
  ; Δ{r t u}
  ; Δ{r t u}
  ; Δ{r t u}
  ; Δ{r t u}
  ; Δ{r t u}
  ; Δ{r t}
  ; Δ{r t}
  ; Δ{r t}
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
  drop _t0
  drop _t7 : List$Int
  drop _t9 : String
  drop xs : List$String
  else
  else
  else
  else
  else
  let _d1000000 = call maybe$String$String d _t0 m  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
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
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_B _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_Maybe$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_Maybe$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_R _dd0  ; Δ{}
  let _dd1 = call axion_drop_R _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_B _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$String _dd2  ; Δ{}
  let _dd3 = call axion_drop_Maybe$String _dd2  ; Δ{}
  let _dd3 = call axion_drop_R _dd2  ; Δ{}
  let _dd3 = call axion_drop_tuple2$String$Int _dd2  ; Δ{}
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
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = putStrLn _t9  ; Δ{_t9 t}
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t4 = con Cons 3 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t5 = case t of
  let _t6 = case t of
  let _t7 = call append _t5 _t6  ; Δ{t} · makes List$Int
  let _t8 = call length _t7  ; Δ{_t7 t}
  let _t9 = showInt _t8  ; Δ{t} · makes String
  let t = tuple _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes heap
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
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t10 of
  ret case m of
  ret case p of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret x  ; Δ{}
append xs ys  =
axion_drop_Array _p  =
axion_drop_B _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$String _p  =
axion_drop_R _p  =
axion_drop_tuple2$B$List$String _p  =
axion_drop_tuple2$B$List$String_skip_1 _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
axion_drop_tuple2$List$Int$List$Int_skip_1 _p  =
axion_drop_tuple2$List$String$List$String _p  =
axion_drop_tuple2$List$String$List$String_skip_1 _p  =
axion_drop_tuple2$Maybe$String$Maybe$String _p  =
axion_drop_tuple2$Maybe$String$Maybe$String_skip_1 _p  =
axion_drop_tuple2$R$R _p  =
axion_drop_tuple2$R$R_skip_1 _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$tuple2$String$Int$tuple2$String$Int _p  =
axion_drop_tuple2$tuple2$String$Int$tuple2$String$Int_skip_1 _p  =
fromMaybe$String d m  =
fst$String$Int p  =
lam$0 [env ]x  =
length xs  =
main  =
maybe$String$String d f m  =
strConcat xs  =
strConcat$own0 xs  =

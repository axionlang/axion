










































                              drop _t12 : String
                              drop _t28 : String
                              drop _t36
                              drop _t36
                              drop _t37 : String
                              drop _t40 : String
                              drop ns : List$Int
                              let _d1000000 = putStrLn _t40  ; Δ{_t40}
                              let _t39 = call length ns  ; Δ{ns}
                              let _t40 = call show$Int _t39  ; Δ{} · makes String
                              ret _d1000000  ; Δ{}
                              ret call show$Int n  ; Δ{n ns} · moves{n} · makes String
                              ret rtcall axion_strcat "-" ""  ; Δ{ns} · makes String
                            Just n ->
                            Nothing ->
                            _ ->
                          drop _t27 : String
                          drop m : String
                          drop p : tuple2$List$Int$String skip{0 1}
                          let _d1000001 = rtcall axion_strcat _t27 m  ; Δ{_t27 ls ms ns p} · makes String
                          let _t27 = call show$List$Int$own0 l  ; Δ{ls ms ns p} · makes String
                          let _t36 = call viaWhere$Int ns  ; Δ{ns} · makes Maybe$Int
                          let _t37 = case _t36 of
                          let _t38 = putStrLn _t37  ; Δ{ns}
                          ret _d1000001  ; Δ{_d1000001 ls ms ns p} · moves{_d1000001}
                          ret case _t38 of
                        (l, m) ->
                        _ ->
                      drop _t26
                      drop _t26
                      drop _t31 : String
                      drop _t33 : String
                      drop _t34 : String
                      drop ls : List$List$Int
                      drop ms : List$String
                      let _t30 = call length ls  ; Δ{ls ms ns}
                      let _t31 = call show$Int _t30  ; Δ{ms ns} · makes String
                      let _t32 = call length ms  ; Δ{_t31 ms ns}
                      let _t33 = call show$Int _t32  ; Δ{_t31 ns} · makes String
                      let _t34 = rtcall axion_strcat _t31 _t33  ; Δ{_t31 _t33 ns} · makes String
                      let _t35 = putStrLn _t34  ; Δ{_t34 ns}
                      ret case _t35 of
                      ret case p of
                      ret rtcall axion_strcat "-" ""  ; Δ{ls ms ns} · makes String
                    Just p ->
                    Nothing ->
                    _ ->
                  let _t17 = con Nil  ; Δ{ns} · makes List$Int
                  let _t18 = con Cons 2 _t17  ; Δ{_t17 ns} · moves{_t17} · makes List$Int
                  let _t19 = con Cons 1 _t18  ; Δ{_t18 ns} · moves{_t18} · makes List$Int
                  let _t20 = con Nil  ; Δ{_t19 ns} · makes List$Int
                  let _t21 = con Cons 11 _t20  ; Δ{_t19 _t20 ns} · moves{_t20} · makes List$Int
                  let _t22 = con Cons 10 _t21  ; Δ{_t19 _t21 ns} · moves{_t21} · makes List$Int
                  let _t23 = con Nil  ; Δ{_t19 _t22 ns} · makes List$List$Int
                  let _t24 = con Cons _t22 _t23  ; Δ{_t19 _t22 _t23 ns} · moves{_t22 _t23} · makes List$List$Int
                  let _t25 = con Nil  ; Δ{ls ns} · makes List$String
                  let _t26 = call viaWhere2$List$Int$String ls ms  ; Δ{ls ms ns} · makes Maybe$tuple2$List$Int$String
                  let _t28 = case _t26 of
                  let _t29 = putStrLn _t28  ; Δ{ls ms ns}
                  let ls = con Cons _t19 _t24  ; Δ{_t19 _t24 ns} · moves{_t19 _t24} · makes List$List$Int
                  let ms = con Cons "x" _t25  ; Δ{_t25 ls ns} · moves{_t25} · makes List$String
                  ret case _t29 of
                _ ->
              drop _t11
              drop _t11
              drop _t15 : String
              drop ws : List$String
              let _d1000002 = w  ; Δ{ns w ws} · moves{w}
              let _t14 = call length ws  ; Δ{ns ws}
              let _t15 = call show$Int _t14  ; Δ{ns} · makes String
              let _t16 = putStrLn _t15  ; Δ{_t15 ns}
              ret _d1000002  ; Δ{ns ws}
              ret case _t16 of
              ret rtcall axion_strcat "-" ""  ; Δ{ns ws} · makes String
            Just w ->
            Nothing ->
            _ ->
          drop _d1000000 : List$String
          drop _d1000000 : List$String
          drop x : List$Int
          drop x : List$Int
          drop ys
          drop ys
          drop ys
          drop ys
          let $borrowcopy0 = call axion_copy_List$Int x  ; Δ{y} · makes List$Int
          let $borrowcopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
          let $borrowcopy0 = x  ; Δ{x y} · moves{x}
          let $borrowcopy0 = x  ; Δ{x} · moves{x}
          let $borrowcopy1 = rtcall axion_strcat y ""  ; Δ{$borrowcopy0} · makes String
          let $borrowcopy1 = rtcall axion_strcat y ""  ; Δ{} · makes String
          let $borrowcopy1 = y  ; Δ{$borrowcopy0 y} · moves{y}
          let $borrowcopy1 = y  ; Δ{y} · moves{y}
          let _d1000000 = loadraw ys+8  ; Δ{x y ys}
          let _d1000000 = loadraw ys+8  ; Δ{y ys}
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes heap
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy1} · moves{$borrowcopy1} · makes heap
          let _t0 = tuple $borrowcopy0 $borrowcopy1  ; Δ{} · makes heap
          let _t0 = tuple x y  ; Δ{} · makes heap
          let _t10 = con Cons "two" _t9  ; Δ{_t9 ns} · moves{_t9} · makes List$String
          let _t11 = call viaWhere$String ws  ; Δ{ns ws} · makes Maybe$String
          let _t12 = case _t11 of
          let _t13 = putStrLn _t12  ; Δ{ns ws}
          let _t9 = con Nil  ; Δ{ns} · makes List$String
          let ws = con Cons "one" _t10  ; Δ{_t10 ns} · moves{_t10} · makes List$String
          ret case _t13 of
          ret con Just _t0  ; Δ{_t0} · moves{_t0}
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$List$Int$String
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$List$Int$String
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$List$Int$String
          ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$List$Int$String
          ret con Nothing  ; Δ{}
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
          ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
        Cons y _ ->
        Cons y _ ->
        Cons y _ ->
        Cons y _ ->
        Cons y _ ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        _ ->
      drop _d1000000 : List$List$Int
      drop _d1000000 : List$String
      drop _d1000001 : List$List$Int
      drop _t7 : String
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
      drop ys : List$String
      drop ys : List$String
      let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
      let $borrowcopy0 = y  ; Δ{y} · moves{y}
      let _d1000000 = loadraw xs+8  ; Δ{x xs}
      let _d1000000 = loadraw xs+8  ; Δ{xs y}
      let _d1000001 = loadraw xs+8  ; Δ{x xs}
      let _t0 = call hoflam11 z y  ; Δ{y ys}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t6 = call length ns  ; Δ{ns}
      let _t7 = call show$Int _t6  ; Δ{ns} · makes String
      let _t8 = putStrLn _t7  ; Δ{_t7 ns}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret case _t8 of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
      ret con Just $borrowcopy0  ; Δ{} · makes Maybe$String
      ret con Just y  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$List$Int$String
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons x _ ->
    Cons x _ ->
    Cons x _ ->
    Cons x _ ->
    Cons x _ ->
    Cons y _ ->
    Cons y _ ->
    Cons y _ ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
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
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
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
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_tuple2$List$Int$String _dd0  ; Δ{}
  ; Δ{_t11 ns ws}
  ; Δ{_t26 ls ms ns}
  ; Δ{_t36 ns}
  ; Δ{ls ms ns p}
  ; Δ{ls ms ns}
  ; Δ{ns ws}
  ; Δ{ns}
  ; Δ{ns}
  ; Δ{ns}
  ; Δ{ns}
  ; Δ{ns}
  ; Δ{x}
  ; Δ{x}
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
  drop _t0
  drop _t0
  drop _t0
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t4 : String
  drop z : List$Int
  else
  else
  else
  else
  else
  else
  else
  let $clargcopy0 = call axion_copy_List$Int ns  ; Δ{_t0} · makes List$Int
  let $clargcopy1 = call axion_copy_List$Int xs  ; Δ{_t0} · makes List$Int
  let $clargcopy2 = call axion_copy_List$String xs  ; Δ{_t0} · makes List$String
  let $clargcopy3 = call axion_copy_List$List$Int xs  ; Δ{_t0} · makes List$List$Int
  let $clargcopy4 = call axion_copy_List$String ys  ; Δ{$clargcopy3 _t0} · makes List$String
  let _d1000000 = call firstOf z  ; Δ{} · makes Maybe
  let _d1000000 = callclo _t0 $clargcopy0  ; Δ{$clargcopy0 _t0} · moves{$clargcopy0}
  let _d1000000 = callclo _t0 $clargcopy1  ; Δ{$clargcopy1 _t0} · moves{$clargcopy1}
  let _d1000000 = callclo _t0 $clargcopy2  ; Δ{$clargcopy2 _t0} · moves{$clargcopy2}
  let _d1000000 = callclo _t0 $clargcopy3 $clargcopy4  ; Δ{$clargcopy3 $clargcopy4 _t0} · moves{$clargcopy3 $clargcopy4}
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sumLam ns  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$1  ; Δ{} · makes Closure
  let _t0 = closure lam$2  ; Δ{} · makes Closure
  let _t0 = closure lam$3  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 5 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Cons 4 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = call total ns  ; Δ{ns}
  let _t4 = call show$Int _t3  ; Δ{ns} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4 ns}
  let ns = con Cons 3 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  ret + _t0 1  ; Δ{}
  ret + a b  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call firstOf$String$own0 z  ; Δ{} · makes Maybe$String
  ret call foldl$$hoflam11$own1 0 m  ; Δ{}
  ret call pairOf$List$Int$String$own0_1 z w  ; Δ{} · makes Maybe$tuple2$List$Int$String
  ret call total$go ns  ; Δ{}
  ret call viaLam$Int xs  ; Δ{} · makes Maybe$Int
  ret call viaLam$String xs  ; Δ{} · makes Maybe$String
  ret call viaLam2$List$Int$String xs ys  ; Δ{} · makes Maybe$tuple2$List$Int$String
  ret call viaWhere$Int$go xs  ; Δ{} · makes Maybe$Int
  ret call viaWhere$String$go xs  ; Δ{} · makes Maybe$String
  ret call viaWhere2$List$Int$String$go xs ys  ; Δ{} · makes Maybe$tuple2$List$Int$String
  ret case _t5 of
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
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_Maybe$tuple2$List$Int$String _p  =
axion_drop_tuple2$List$Int$String _p  =
firstOf xs  =
firstOf$String xs  =
firstOf$String$own0 xs  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
hoflam11 a b  =
lam$0 [env ]m  =
lam$1 [env ]z  =
lam$2 [env ]z  =
lam$3 [env ]z w  =
length xs  =
main  =
pairOf xs ys  =
pairOf$List$Int$String xs ys  =
pairOf$List$Int$String$own0 xs ys  =
pairOf$List$Int$String$own0_1 xs ys  =
pairOf$List$Int$String$own1 xs ys  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
sumLam ns  =
total ns  =
total$go ns  =
viaLam$Int xs  =
viaLam$String xs  =
viaLam2$List$Int$String xs ys  =
viaWhere$Int xs  =
viaWhere$Int$go xs  =
viaWhere$String xs  =
viaWhere$String$go xs  =
viaWhere2$List$Int$String xs ys  =
viaWhere2$List$Int$String$go xs ys  =

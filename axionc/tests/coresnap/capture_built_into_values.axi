














































                      drop s : String
                      let _d1000000 = putStrLn s  ; Δ{s}
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t27 : List$tuple2$List$Int$Int
                  drop _t29 : String
                  let _t20 = con Nil  ; Δ{s} · makes List$Int
                  let _t21 = con Cons 2 _t20  ; Δ{_t20 s} · moves{_t20} · makes List$Int
                  let _t22 = con Cons 1 _t21  ; Δ{_t21 s} · moves{_t21} · makes List$Int
                  let _t23 = con Nil  ; Δ{_t22 s} · makes List$Int
                  let _t24 = con Cons 3 _t23  ; Δ{_t22 _t23 s} · moves{_t23} · makes List$Int
                  let _t25 = con Cons 2 _t24  ; Δ{_t22 _t24 s} · moves{_t24} · makes List$Int
                  let _t26 = con Cons 1 _t25  ; Δ{_t22 _t25 s} · moves{_t25} · makes List$Int
                  let _t27 = call pairs$List$Int$own0_1 _t22 _t26  ; Δ{_t22 _t26 s} · moves{_t22 _t26} · makes List$tuple2$List$Int$Int
                  let _t28 = call length _t27  ; Δ{_t27 s}
                  let _t29 = call show$Int _t28  ; Δ{s} · makes String
                  let _t30 = putStrLn _t29  ; Δ{_t29 s}
                  ret case _t30 of
                _ ->
              drop _t17 : List$String
              drop _t18 : String
              let _t16 = call recs s  ; Δ{s} · makes List$P
              let _t17 = call map$$hoflam10$own0 _t16  ; Δ{_t16 s} · moves{_t16} · makes List$String
              let _t18 = rtcall axion_str_join "," _t17  ; Δ{_t17 s} · makes String
              let _t19 = putStrLn _t18  ; Δ{_t18 s}
              ret case _t19 of
            _ ->
          drop _t12 : List$List$String
          drop _t14 : String
          let _t10 = con Cons "z" _t9  ; Δ{_t8 _t9 s} · moves{_t9} · makes List$String
          let _t11 = con Cons _t8 _t10  ; Δ{_t10 _t8 s} · moves{_t10 _t8} · makes List$String
          let _t12 = call prepend _t11  ; Δ{_t11 s} · moves{_t11} · makes List$List$String
          let _t13 = call length _t12  ; Δ{_t12 s}
          let _t14 = call show$Int _t13  ; Δ{s} · makes String
          let _t15 = putStrLn _t14  ; Δ{_t14 s}
          let _t8 = call copy~$String s  ; Δ{s} · makes String
          let _t9 = con Nil  ; Δ{_t8 s} · makes List$String
          ret case _t15 of
        _ ->
      drop _t5 : List$String
      drop _t6 : String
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
      drop xs : List$Int
      drop xs : List$String
      drop y : Box
      drop y : P
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1 y} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1 y} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call foldr$Int f z ys  ; Δ{y ys} · moves{ys}
      let _t0 = call hoflam10 y  ; Δ{y ys}
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call unb y  ; Δ{y ys}
      let _t0 = call unb y  ; Δ{}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$String
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t1 = call map$$unb ys  ; Δ{} · makes List$String
      let _t1 = call map$$unb$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t1 = call map$Int f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = call map$String f ys  ; Δ{ys} · moves{ys} · makes List
      let _t4 = call folded s  ; Δ{s} · makes List$Box
      let _t5 = call map$$unb$own0 _t4  ; Δ{_t4 s} · moves{_t4} · makes List$String
      let _t6 = rtcall axion_str_join "," _t5  ; Δ{_t5 s} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6 s}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret callclo f y _t0  ; Δ{y} · moves{y}
      ret case _t7 of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret t  ; Δ{}
      ret ys  ; Δ{}
      ret z  ; Δ{}
    Box t ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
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
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Box _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$List$Int$Int _dd0  ; Δ{}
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
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Box _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$String _dd1  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$List$Int$Int _dd1  ; Δ{}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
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
  drop $capcopy4 : String
  drop $capcopy5 : String
  drop $capcopy7 : String
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t1 : List$String
  drop _t2 : String
  drop s : List$Int
  drop s : List$Int
  drop x : List$Int
  drop ys : List$String
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $aliascopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $aliascopy1 = rtcall axion_strcat x ""  ; Δ{} · makes String
  let $capcopy0 = rtcall axion_strcat s ""  ; Δ{} · makes String
  let $capcopy1 = rtcall axion_strcat s ""  ; Δ{} · makes String
  let $capcopy2 = call axion_copy_List$String ys  ; Δ{} · makes List$String
  let $capcopy2 = call axion_copy_List$String ys  ; Δ{} · makes List$String
  let $capcopy3 = rtcall axion_strcat s ""  ; Δ{} · makes String
  let $capcopy4 = rtcall axion_strcat s ""  ; Δ{} · makes String
  let $capcopy5 = rtcall axion_strcat s ""  ; Δ{} · makes String
  let $capcopy6 = call axion_copy_List$String ys  ; Δ{} · makes List$String
  let $capcopy7 = rtcall axion_strcat s ""  ; Δ{} · makes String
  let $capcopy8 = call axion_copy_List$Int s  ; Δ{} · makes List$Int
  let _d1000000 = call foldr$Int _t0 _t1 _t4  ; Δ{_t0 _t1 _t4} · moves{_t1 _t4} · makes List$Box
  let _d1000000 = call hoflamcap0 $capcopy4 eta$1  ; Δ{$capcopy4} · makes Box
  let _d1000000 = call hoflamcap1 $capcopy5 eta$3 eta$4  ; Δ{$capcopy5} · makes List$Box
  let _d1000000 = call hoflamcap3 $capcopy7 eta$8  ; Δ{$capcopy7} · makes P
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Box
  let _d1000000 = call map$Int _t0 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$P
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call boxes s  ; Δ{s} · makes List$Box
  let _t0 = closure lam$0 s  ; Δ{} · makes Closure
  let _t0 = closure lam$1 s  ; Δ{} · makes Closure
  let _t0 = closure lam$2 ys  ; Δ{} · makes Closure
  let _t0 = closure lam$3 s  ; Δ{} · makes Closure
  let _t0 = closure lam$4 s  ; Δ{} · makes Closure
  let _t0 = closure lam$5 s  ; Δ{} · makes Closure
  let _t0 = closure lam$5 s  ; Δ{} · makes Closure
  let _t0 = closure lam$5 s  ; Δ{} · makes Closure
  let _t0 = closure lam$5 s  ; Δ{} · makes Closure
  let _t0 = con Box $capcopy1  ; Δ{$capcopy1} · moves{$capcopy1} · makes Box
  let _t1 = call copy~$List$Int ns  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int ns  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int ns  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int$own0 ns  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int$own0 ns  ; Δ{_t0} · makes List$Int
  let _t1 = call map$$unb$own0 _t0  ; Δ{_t0 s} · moves{_t0} · makes List$String
  let _t1 = con Nil  ; Δ{_t0} · makes List$Box
  let _t1 = con Nil  ; Δ{_t0} · makes List$Int
  let _t1 = con Nil  ; Δ{_t0} · makes List$Int
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t2 = con Cons "b" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t2 = con Cons 2 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons 2 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$Int
  let _t2 = rtcall axion_str_join "," _t1  ; Δ{_t1 s} · makes String
  let _t3 = con Cons "a" _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$String
  let _t3 = con Cons 1 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons 1 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons 2 _t2  ; Δ{_t0 _t1 _t2} · moves{_t2} · makes List$Int
  let _t3 = putStrLn _t2  ; Δ{_t2 s}
  let _t4 = call map$String _t0 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$List$String
  let _t4 = con Cons 1 _t3  ; Δ{_t0 _t1 _t3} · moves{_t3} · makes List$Int
  let _t5 = con Nil  ; Δ{_t4} · makes List$List$String
  let _t6 = con Cons ys _t5  ; Δ{_t4 _t5} · moves{_t5} · makes List$List$String
  let s = rtcall axion_strcat "x" "y"  ; Δ{} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call append _t4 _t6  ; Δ{_t4 _t6} · moves{_t4 _t6} · makes List
  ret call hoflamcap2$own0 $capcopy6 eta$6  ; Δ{$capcopy6} · moves{$capcopy6} · makes List$String
  ret case _t3 of
  ret case b of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Box $capcopy0  ; Δ{$capcopy0} · moves{$capcopy0} · makes Box
  ret con Cons _t0 acc  ; Δ{_t0} · moves{_t0} · makes List$Box
  ret con Cons x $capcopy2  ; Δ{$capcopy2} · moves{$capcopy2} · makes List$String
  ret con Cons x $capcopy2  ; Δ{$capcopy2} · moves{$capcopy2} · makes List$String
  ret field nm eta$1  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret record P { nm = $capcopy3 k = i}  ; Δ{$capcopy3} · moves{$capcopy3} · makes P
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret tuple $capcopy8 n  ; Δ{$capcopy8} · moves{$capcopy8} · makes heap
  ret tuple s n  ; Δ{} · makes heap
append xs ys  =
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$String _p  =
axion_drop_List$P _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$List$Int$Int _p  =
axion_drop_P _p  =
axion_drop_tuple2$List$Int$Int _p  =
boxes s  =
copy~$List$Int x  =
copy~$List$Int$own0 x  =
copy~$String x  =
folded s  =
foldr$Int f z xs  =
hoflam10 eta$1  =
hoflamcap0 s _p1  =
hoflamcap1 s n acc  =
hoflamcap2 ys x  =
hoflamcap2$own0 ys x  =
hoflamcap3 s i  =
lam$0 [env s]eta$1  =
lam$1 [env s]eta$3 eta$4  =
lam$2 [env ys]eta$6  =
lam$3 [env s]eta$8  =
lam$4 [env s]n  =
lam$5 [env s]n  =
length xs  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$$unb xs  =
map$$unb$own0 xs  =
map$Int f xs  =
map$String f xs  =
pairs s ns  =
pairs$List$Int s ns  =
pairs$List$Int$own0 s ns  =
pairs$List$Int$own0_1 s ns  =
pairs$List$Int$own1 s ns  =
prepend ys  =
recs s  =
show$Int x  =
unb b  =






















































                      drop _t22 : String
                      let _d1000000 = putStrLn _t22  ; Δ{_t22}
                      let _t21 = call replicate$String 0 "z"  ; Δ{} · makes List$String
                      let _t22 = call show$List$String$own0 _t21  ; Δ{_t21} · moves{_t21} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t19 : String
                  let _t17 = call replicate 4 5  ; Δ{} · makes List$Int
                  let _t18 = call sum$own0 _t17  ; Δ{_t17} · moves{_t17}
                  let _t19 = showInt _t18  ; Δ{} · makes String
                  let _t20 = putStrLn _t19  ; Δ{_t19}
                  ret case _t20 of
                _ ->
              drop _t15 : String
              let _t13 = con Just "s"  ; Δ{} · makes Maybe$String
              let _t14 = call replicate$Maybe$String$own1 2 _t13  ; Δ{_t13} · moves{_t13} · makes List$Maybe$String
              let _t15 = call show$List$Maybe$String$own0 _t14  ; Δ{_t14} · moves{_t14} · makes String
              let _t16 = putStrLn _t15  ; Δ{_t15}
              ret case _t16 of
            _ ->
          drop _t11 : String
          let _t10 = call map$$unbox$own0 _t9  ; Δ{_t9} · moves{_t9} · makes List$String
          let _t11 = call strConcat$own0 _t10  ; Δ{_t10} · moves{_t10} · makes String
          let _t12 = putStrLn _t11  ; Δ{_t11}
          let _t8 = con Box "q"  ; Δ{} · makes Box
          let _t9 = call replicate$Box$own1 2 _t8  ; Δ{_t8} · moves{_t8} · makes List$Box
          ret case _t12 of
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t4 : String
      drop _t6 : String
      drop a0 : String
      drop x
      drop x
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
      drop xs
      drop xs : List$Int
      drop y : Box
      drop y : String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1 y} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Maybe$String y  ; Δ{} · makes String
      let _t0 = call show$Maybe$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$String y  ; Δ{y ys} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = call unbox y  ; Δ{y ys}
      let _t0 = call unbox y  ; Δ{}
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t1 = call map$$unbox ys  ; Δ{} · makes List$String
      let _t1 = call map$$unbox$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t1 = call showArg$String a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Maybe$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Maybe$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t4 = showInt 42  ; Δ{} · makes String
      let _t5 = call replicate$String 3 _t4  ; Δ{_t4} · makes List$String
      let _t6 = call unwords$own0 _t5  ; Δ{_t5} · moves{_t5} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t7 of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret s  ; Δ{}
    Box s ->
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
    Just a0 ->
    Just a0 ->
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
    _ ->
    drop x : Box
    drop x : List$Int
    drop x : Maybe$String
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
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_Box _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_Maybe$String _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call replicateElemCopy x  ; Δ{}
    let _t1 = call replicateElemCopy$Box x  ; Δ{} · makes Box
    let _t1 = call replicateElemCopy$Box x  ; Δ{} · makes Box
    let _t1 = call replicateElemCopy$List$Int x  ; Δ{} · makes List$Int
    let _t1 = call replicateElemCopy$List$Int x  ; Δ{} · makes List$Int
    let _t1 = call replicateElemCopy$Maybe$String x  ; Δ{} · makes Maybe$String
    let _t1 = call replicateElemCopy$Maybe$String x  ; Δ{} · makes Maybe$String
    let _t1 = call replicateElemCopy$String x  ; Δ{} · makes String
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{}
    let _t3 = call replicate _t2 x  ; Δ{} · makes List
    let _t3 = call replicate$Box _t2 x  ; Δ{_t1} · makes List$Box
    let _t3 = call replicate$Box$own1 _t2 x  ; Δ{_t1} · makes List$Box
    let _t3 = call replicate$List$Int _t2 x  ; Δ{_t1} · makes List$List$Int
    let _t3 = call replicate$List$Int$own1 _t2 x  ; Δ{_t1} · makes List$List$Int
    let _t3 = call replicate$Maybe$String _t2 x  ; Δ{_t1} · makes List$Maybe$String
    let _t3 = call replicate$Maybe$String$own1 _t2 x  ; Δ{_t1} · makes List$Maybe$String
    let _t3 = call replicate$String _t2 x  ; Δ{_t1} · makes List$String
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
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$Maybe$String _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$Box
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$Box
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$List$Int
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$List$Int
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$Maybe$String
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$Maybe$String
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
    ret con Cons _t1 _t3  ; Δ{_t3} · moves{_t3}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{} · makes List$Box
    ret con Nil  ; Δ{} · makes List$Box
    ret con Nil  ; Δ{} · makes List$List$Int
    ret con Nil  ; Δ{} · makes List$List$Int
    ret con Nil  ; Δ{} · makes List$Maybe$String
    ret con Nil  ; Δ{} · makes List$Maybe$String
    ret con Nil  ; Δ{} · makes List$String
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
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : String
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop xs : List$String
  drop xs : List$String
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
  else
  let $aliascopy0 = call axion_copy_Box x  ; Δ{} · makes Box
  let $aliascopy1 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $aliascopy2 = call axion_copy_Maybe$String x  ; Δ{} · makes Maybe$String
  let $aliascopy3 = rtcall axion_strcat x ""  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join " " xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = call replicate 3 1  ; Δ{} · makes List$Int
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = call replicate$List$Int$own1 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = call show$List$List$Int$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret $aliascopy2  ; Δ{$aliascopy2} · moves{$aliascopy2}
  ret $aliascopy3  ; Δ{$aliascopy3} · moves{$aliascopy3}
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
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t3 of
  ret case b of
  ret case x of
  ret case x of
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
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join " " xs  ; Δ{} · makes String
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret x  ; Δ{}
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$Maybe$String _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$String _p  =
main  =
map$$unbox xs  =
map$$unbox$own0 xs  =
replicate n x  =
replicate$Box n x  =
replicate$Box$own1 n x  =
replicate$List$Int n x  =
replicate$List$Int$own1 n x  =
replicate$Maybe$String n x  =
replicate$Maybe$String$own1 n x  =
replicate$String n x  =
replicateElemCopy x  =
replicateElemCopy$Box x  =
replicateElemCopy$List$Int x  =
replicateElemCopy$Maybe$String x  =
replicateElemCopy$String x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$List$List$Int xs  =
show$List$List$Int$own0 xs  =
show$List$Maybe$String xs  =
show$List$Maybe$String$own0 xs  =
show$List$String xs  =
show$List$String$own0 xs  =
show$Maybe$String x  =
show$Maybe$String$own0 x  =
show$String s  =
showArg$String s  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
showListItems$List$Int xs  =
showListItems$List$Int$own0 xs  =
showListItems$Maybe$String xs  =
showListItems$Maybe$String$own0 xs  =
showListItems$String xs  =
showListItems$String$own0 xs  =
strConcat xs  =
strConcat$own0 xs  =
sum xs  =
sum$own0 xs  =
unbox b  =
unwords xs  =
unwords$own0 xs  =

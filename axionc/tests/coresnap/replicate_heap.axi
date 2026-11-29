




































                      drop _t21 : List$String
                      drop _t22 : String
                      let _d1000000 = putStrLn _t22  ; Δ{_t22}
                      let _t21 = call replicate$String 0 "z"  ; Δ{} · makes List$String
                      let _t22 = call show$List$String _t21  ; Δ{_t21} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t17 : List$Int
                  drop _t19 : String
                  let _t17 = call replicate 4 5  ; Δ{} · makes List$Int
                  let _t18 = call sum _t17  ; Δ{_t17}
                  let _t19 = showInt _t18  ; Δ{} · makes String
                  let _t20 = putStrLn _t19  ; Δ{_t19}
                  ret case _t20 of
                _ ->
              drop _t13 : Maybe$String
              drop _t14 : List$Maybe$String
              drop _t15 : String
              let _t13 = con Just "s"  ; Δ{} · makes Maybe$String
              let _t14 = call replicate$Maybe$String 2 _t13  ; Δ{_t13} · makes List$Maybe$String
              let _t15 = call show$List$Maybe$String _t14  ; Δ{_t14} · makes String
              let _t16 = putStrLn _t15  ; Δ{_t15}
              ret case _t16 of
            _ ->
          drop _t10 : List$String
          drop _t11 : String
          drop _t8 : Box
          drop _t9 : List$Box
          let _t10 = call map$$unbox _t9  ; Δ{_t9} · makes List$String
          let _t11 = call strConcat _t10  ; Δ{_t10} · makes String
          let _t12 = putStrLn _t11  ; Δ{_t11}
          let _t8 = con Box "q"  ; Δ{} · makes Box
          let _t9 = call replicate$Box 2 _t8  ; Δ{_t8} · makes List$Box
          ret case _t12 of
        _ ->
      drop _t0 : String
      drop _t1 : String
      drop _t4 : String
      drop _t5 : List$String
      drop _t6 : String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Box _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Maybe$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = call axion_drop_Box _dd2  ; Δ{}
      let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
      let _dd3 = call axion_drop_Maybe$String _dd2  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int y  ; Δ{} · makes String
      let _t0 = call show$Maybe$String y  ; Δ{} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call unbox y  ; Δ{}
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t1 = call map$$unbox ys  ; Δ{} · makes List$String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Maybe$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t4 = showInt 42  ; Δ{} · makes String
      let _t5 = call replicate$String 3 _t4  ; Δ{_t4} · makes List$String
      let _t6 = call unwords _t5  ; Δ{_t5} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret "Nothing"  ; Δ{}
      ret + y _t0  ; Δ{}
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
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t7 of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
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
    Just a0 ->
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
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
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
    let _t1 = call replicateElemCopy x  ; Δ{}
    let _t1 = call replicateElemCopy$Box x  ; Δ{} · makes Box
    let _t1 = call replicateElemCopy$List$Int x  ; Δ{} · makes List$Int
    let _t1 = call replicateElemCopy$Maybe$String x  ; Δ{} · makes Maybe$String
    let _t1 = call replicateElemCopy$String x  ; Δ{} · makes String
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{}
    let _t3 = call replicate _t2 x  ; Δ{} · makes List
    let _t3 = call replicate$Box _t2 x  ; Δ{_t1} · makes List$Box
    let _t3 = call replicate$List$Int _t2 x  ; Δ{_t1} · makes List$List$Int
    let _t3 = call replicate$Maybe$String _t2 x  ; Δ{_t1} · makes List$Maybe$String
    let _t3 = call replicate$String _t2 x  ; Δ{_t1} · makes List$String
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
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3}
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3}
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3}
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3}
    ret con Cons _t1 _t3  ; Δ{_t3} · moves{_t3}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{}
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
  drop _t0 : List$Int
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : String
  drop _t0 : String
  drop _t1 : List$List$Int
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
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
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = call replicate 3 1  ; Δ{} · makes List$Int
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = call replicate$List$Int 2 _t0  ; Δ{_t0} · makes List$List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = call show$List$List$Int _t1  ; Δ{_t1} · makes String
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
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t3 of
  ret case b of
  ret case x of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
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
replicate n x  =
replicate$Box n x  =
replicate$List$Int n x  =
replicate$Maybe$String n x  =
replicate$String n x  =
replicateElemCopy x  =
replicateElemCopy$Box x  =
replicateElemCopy$List$Int x  =
replicateElemCopy$Maybe$String x  =
replicateElemCopy$String x  =
show$Int x  =
show$List$Int xs  =
show$List$List$Int xs  =
show$List$Maybe$String xs  =
show$List$String xs  =
show$Maybe$String x  =
show$String s  =
showArg$String s  =
showListItems$Int xs  =
showListItems$List$Int xs  =
showListItems$Maybe$String xs  =
showListItems$String xs  =
strConcat xs  =
sum xs  =
unbox b  =
unwords xs  =

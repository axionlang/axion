




















              drop v
              ret call done rest  ; Δ{rest} · moves{rest}
              ret putStrLn "ok"  ; Δ{}
            _ ->
            _ ->
          let _t0 = rtcall ax_map_unmap m  ; Δ{rest v}
          let _t15 = call done vs  ; Δ{vs} · moves{vs}
          ret case _t0 of
          ret case _t15 of
        Win _ _ m ->
        _ ->
      drop _t13 : String
      drop vs
      drop vs : List$Win
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      let _t0 = call append$Int zs ys  ; Δ{z zs} · moves{zs} · makes List$Int
      let _t0 = call concat$Int ys  ; Δ{y ys} · moves{ys} · makes List$Int
      let _t0 = call hoflam10 y  ; Δ{} · makes List$Int
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t1 = call map$$hoflam10 ys  ; Δ{_t0} · makes List$List$Int
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t11 = call winRects vs  ; Δ{vs} · makes List$Int
      let _t12 = call sum$own0 _t11  ; Δ{_t11 vs} · moves{_t11}
      let _t13 = showInt _t12  ; Δ{vs} · makes String
      let _t14 = putStrLn _t13  ; Δ{_t13 vs}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call append$Int y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$Int
      ret case _t14 of
      ret case v of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$Int
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret ys  ; Δ{}
    Cons v rest ->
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
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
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
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$Win _dd1  ; Δ{}
  ; Δ{rest v}
  ; Δ{rest v}
  ; Δ{vs}
  ; Δ{vs}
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
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t9 : String
  else
  else
  else
  else
  else
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = call map$$hoflam10 xs  ; Δ{} · makes List$List$Int
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = field wx v  ; Δ{}
  let _t0 = rtcall ax_fd_memfd 64  ; Δ{}
  let _t1 = field wy v  ; Δ{}
  let _t1 = rtcall ax_map_fd _t0 64  ; Δ{}
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = putStrLn _t9  ; Δ{_t9 vs}
  let _t2 = con Nil  ; Δ{} · makes List$Int
  let _t2 = con Win 1 2 _t1  ; Δ{} · makes Win
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Cons _t1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = rtcall ax_fd_memfd 64  ; Δ{_t2}
  let _t4 = rtcall ax_map_fd _t3 64  ; Δ{_t2}
  let _t5 = con Win 3 4 _t4  ; Δ{_t2} · makes Win
  let _t6 = con Nil  ; Δ{_t2 _t5} · makes List$Win
  let _t7 = con Cons _t5 _t6  ; Δ{_t2 _t5 _t6} · moves{_t5 _t6} · makes List$Win
  let _t8 = call winRects vs  ; Δ{vs} · makes List$Int
  let _t9 = call show$List$Int$own0 _t8  ; Δ{_t8 vs} · moves{_t8} · makes String
  let vs = con Cons _t2 _t7  ; Δ{_t2 _t7} · moves{_t2 _t7} · makes List$Win
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call concat$Int _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret call concatMap$$hoflam10 vs  ; Δ{} · makes List$Int
  ret case _t10 of
  ret case vs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons _t0 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
append$Int xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$Win _p  =
concat$Int xs  =
concatMap$$hoflam10 xs  =
done vs  =
hoflam10 v  =
main  =
map$$hoflam10 xs  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
sum xs  =
sum$own0 xs  =
winRects vs  =

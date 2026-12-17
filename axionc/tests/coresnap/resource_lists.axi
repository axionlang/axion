



















                  drop _t31 : String
                  let _d1000000 = putStrLn _t31  ; Δ{_t31}
                  let _t28 = rtcall ax_fd_memfd 2  ; Δ{}
                  let _t29 = tuple 7 _t28  ; Δ{} · makes heap
                  let _t30 = call closePair _t29  ; Δ{_t29} · moves{_t29}
                  let _t31 = showInt _t30  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t26 : String
              drop p
              let _t1 = + i n  ; Δ{p rest}
              let _t2 = call unmapAll rest  ; Δ{p rest} · moves{rest}
              let _t21 = call maybeFd 3  ; Δ{} · makes Maybe$Fd
              let _t22 = call closeMaybe _t21  ; Δ{_t21} · moves{_t21}
              let _t23 = call maybeFd 0  ; Δ{} · makes Maybe$Fd
              let _t24 = call closeMaybe _t23  ; Δ{_t23} · moves{_t23}
              let _t25 = + _t22 _t24  ; Δ{}
              let _t26 = showInt _t25  ; Δ{} · makes String
              let _t27 = putStrLn _t26  ; Δ{_t26}
              ret + _t1 _t2  ; Δ{}
              ret case _t27 of
            _ ->
            _ ->
          drop _t19 : String
          drop m : Maybe$Fd
          let _t0 = rtcall ax_map_unmap m  ; Δ{p rest}
          let _t1 = call closeAll rest  ; Δ{f rest} · moves{rest}
          let _t18 = call unmapAll ps  ; Δ{ps} · moves{ps}
          let _t19 = showInt _t18  ; Δ{} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19}
          let n = rtcall ax_map_len m  ; Δ{p rest}
          ret + 1 _t1  ; Δ{f}
          ret 1  ; Δ{}
          ret case _t0 of
          ret case _t20 of
          ret n  ; Δ{}
        Pool i m ->
        _ ->
        _ ->
        _ ->
        _ ->
      drop _t16 : String
      drop fs
      drop fs : List$Fd
      drop m : Maybe$Fd
      drop ps
      drop ps : List$Pool
      drop t : tuple2$Int$Fd
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = rtcall ax_fd_close f  ; Δ{f m}
      let _t0 = rtcall ax_fd_close f  ; Δ{f rest}
      let _t0 = rtcall ax_fd_close f  ; Δ{}
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$Int
      let _t10 = rtcall ax_fd_memfd 32  ; Δ{_t9}
      let _t11 = rtcall ax_map_fd _t10 32  ; Δ{_t9}
      let _t12 = con Pool 2 _t11  ; Δ{_t9} · makes Pool
      let _t13 = con Nil  ; Δ{_t12 _t9} · makes List$Pool
      let _t14 = con Cons _t12 _t13  ; Δ{_t12 _t13 _t9} · moves{_t12 _t13} · makes List$Pool
      let _t15 = call total ps  ; Δ{ps}
      let _t16 = showInt _t15  ; Δ{ps} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16 ps}
      let _t7 = rtcall ax_fd_memfd 16  ; Δ{}
      let _t8 = rtcall ax_map_fd _t7 16  ; Δ{}
      let _t9 = con Pool 1 _t8  ; Δ{} · makes Pool
      let ps = con Cons _t9 _t14  ; Δ{_t14 _t9} · moves{_t14 _t9} · makes List$Pool
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t17 of
      ret case p of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nil  ; Δ{} · makes List$Int
      ret ys  ; Δ{}
    (n, f) ->
    Cons f rest ->
    Cons p rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Just f ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = rtcall ax_fd_memfd k  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Fd _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Pool _dd1  ; Δ{}
    ret con Just _t1  ; Δ{} · makes Maybe$Fd
    ret con Nothing  ; Δ{} · makes Maybe$Fd
  ; Δ{f m}
  ; Δ{f rest}
  ; Δ{p rest}
  ; Δ{p rest}
  ; Δ{ps}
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
  drop _t5 : String
  else
  else
  else
  else
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > k 0  ; Δ{}
  let _t0 = call mkFds 4  ; Δ{} · makes List$Fd
  let _t0 = field mem p  ; Δ{}
  let _t0 = rtcall ax_fd_memfd k  ; Δ{}
  let _t1 = + k 1  ; Δ{}
  let _t1 = call map$$hoflam10 ps  ; Δ{} · makes List$Int
  let _t1 = rtcall ax_fd_memfd 8  ; Δ{_t0}
  let _t2 = con Nil  ; Δ{_t0} · makes List$Fd
  let _t2 = rtcall ax_fd_memfd _t1  ; Δ{}
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Fd
  let _t3 = con Nil  ; Δ{} · makes List$Fd
  let _t4 = call closeAll fs  ; Δ{fs} · moves{fs}
  let _t4 = con Cons _t2 _t3  ; Δ{_t3} · moves{_t3} · makes List$Fd
  let _t5 = showInt _t4  ; Δ{} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5}
  let fs = call append _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$Fd
  ret 0  ; Δ{}
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret case _t6 of
  ret case fs of
  ret case m of
  ret case ps of
  ret case t of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons _t0 _t4  ; Δ{_t4} · moves{_t4} · makes List$Fd
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret rtcall ax_map_len _t0  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
append xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Fd _p  =
axion_drop_List$Int _p  =
axion_drop_List$Pool _p  =
axion_drop_Maybe$Fd _p  =
axion_drop_tuple2$Int$Fd _p  =
closeAll fs  =
closeMaybe m  =
closePair t  =
hoflam10 p  =
main  =
map$$hoflam10 xs  =
maybeFd k  =
mkFds k  =
sum xs  =
sum$own0 xs  =
total ps  =
unmapAll ps  =

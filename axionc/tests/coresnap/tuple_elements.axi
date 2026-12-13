






























                      drop _t15 : String
                      drop _t27 : String
                      drop _t37 : String
                      drop p$1 : tuple2$Int$Int
                      let _d1000000 = putStrLn _t37  ; Δ{_t37}
                      let _t26 = + x y  ; Δ{ns ps}
                      let _t37 = call render$own0 ps  ; Δ{ps} · moves{ps} · makes String
                      ret _d1000000  ; Δ{}
                      ret call show$Int _t26  ; Δ{ns ps} · makes String
                    (x, y) ->
                    _ ->
                  drop _t25
                  drop _t25
                  drop _t29 : List$tuple2$Int$Int
                  drop _t31 : String
                  drop _t33 : String
                  drop _t34 : String
                  drop _t35 : String
                  drop ns : List$tuple2$Int$Int
                  let _t29 = call swapAll$Int$Int ns  ; Δ{ns ps} · makes List$tuple2$Int$Int
                  let _t30 = call length _t29  ; Δ{_t29 ns ps}
                  let _t31 = call show$Int _t30  ; Δ{ns ps} · makes String
                  let _t32 = call length ns  ; Δ{_t31 ns ps}
                  let _t33 = call show$Int _t32  ; Δ{_t31 ps} · makes String
                  let _t34 = rtcall axion_strcat " " _t33  ; Δ{_t31 _t33 ps} · makes String
                  let _t35 = rtcall axion_strcat _t31 _t34  ; Δ{_t31 _t34 ps} · makes String
                  let _t36 = putStrLn _t35  ; Δ{_t35 ps}
                  ret case _t36 of
                  ret case p$1 of
                  ret rtcall axion_strcat "-" ""  ; Δ{ns ps} · makes String
                Just p$1 ->
                Nothing ->
                _ ->
              drop _t13 : String
              drop _t14 : String
              drop k : String
              drop p : tuple2$String$Int skip{0}
              let _d1000001 = rtcall axion_strcat k _t14  ; Δ{_t14 p ps} · makes String
              let _t13 = call show$Int v  ; Δ{p ps} · makes String
              let _t14 = rtcall axion_strcat "=" _t13  ; Δ{_t13 p ps} · makes String
              let _t21 = tuple 1 10  ; Δ{ps} · makes heap
              let _t22 = tuple 2 20  ; Δ{_t21 ps} · makes heap
              let _t23 = con Nil  ; Δ{_t21 _t22 ps} · makes List$tuple2$Int$Int
              let _t24 = con Cons _t22 _t23  ; Δ{_t21 _t22 _t23 ps} · moves{_t22 _t23} · makes List$tuple2$Int$Int
              let _t25 = call firstEl$Int$Int ns  ; Δ{ns ps} · makes Maybe$tuple2$Int$Int
              let _t27 = case _t25 of
              let _t28 = putStrLn _t27  ; Δ{ns ps}
              let ns = con Cons _t21 _t24  ; Δ{_t21 _t24 ps} · moves{_t21 _t24} · makes List$tuple2$Int$Int
              ret _d1000001  ; Δ{_d1000001 p ps} · moves{_d1000001}
              ret case _t28 of
            (k, v) ->
            _ ->
            let $borrowcopy0 = rtcall axion_strcat k ""  ; Δ{} · makes String
            let _t1 = tuple $borrowcopy0 v  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
            let _t2 = call keepBig rest  ; Δ{_t1} · makes List$tuple2$String$Int
            ret call keepBig rest  ; Δ{} · makes List$tuple2$String$Int
            ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$tuple2$String$Int
          drop _t12
          drop _t12
          drop _t18 : List$String
          drop _t19 : String
          else
          let $borrowcopy0 = rtcall axion_strcat k ""  ; Δ{} · makes String
          let _t0 = > v 1  ; Δ{}
          let _t0 = tuple v $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes heap
          let _t0 = tuple v k  ; Δ{} · makes heap
          let _t0 = tuple v k  ; Δ{} · makes heap
          let _t1 = call swapAll rest  ; Δ{_t0} · makes List
          let _t1 = call swapAll$Int$Int rest  ; Δ{_t0} · makes List$tuple2$Int$Int
          let _t1 = call swapAll$String$Int rest  ; Δ{_t0} · makes List$tuple2$Int$String
          let _t17 = call swapAll$String$Int ps  ; Δ{ps} · makes List$tuple2$Int$String
          let _t18 = call map$$hoflam12$own0 _t17  ; Δ{_t17 ps} · moves{_t17} · makes List$String
          let _t19 = rtcall axion_str_join "," _t18  ; Δ{_t18 ps} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19 ps}
          ret case _t20 of
          ret case p of
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$Int
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$String
          ret if _t0 then
          ret rtcall axion_strcat "-" ""  ; Δ{ps} · makes String
        (k, v) ->
        (k, v) ->
        (k, v) ->
        (k, v) ->
        Just p ->
        Nothing ->
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop k : String
      drop k : String
      drop p : tuple2$Int$String skip{1}
      drop p : tuple2$String$Int skip{0}
      drop xs
      drop xs
      drop xs
      drop xs
      let $borrowcopy0 = call axion_copy_tuple2$Int$Int p  ; Δ{} · makes tuple2$Int$Int
      let $borrowcopy0 = call axion_copy_tuple2$String$Int p  ; Δ{} · makes tuple2$String$Int
      let _d1000000 = rtcall axion_strcat _t0 k  ; Δ{_t0 p} · makes String
      let _d1000000 = rtcall axion_strcat _t0 k  ; Δ{_t0} · makes String
      let _d1000000 = rtcall axion_strcat k _t1  ; Δ{_t1 p} · makes String
      let _d1000000 = rtcall axion_strcat k _t1  ; Δ{_t1} · makes String
      let _t0 = call hoflam10 y  ; Δ{} · makes String
      let _t0 = call hoflam10$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call hoflam12 y  ; Δ{} · makes String
      let _t0 = call hoflam12$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call show$Int v  ; Δ{p} · makes String
      let _t0 = call show$Int v  ; Δ{p} · makes String
      let _t0 = call show$Int v  ; Δ{} · makes String
      let _t0 = call show$Int v  ; Δ{} · makes String
      let _t1 = call map$$hoflam10 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$hoflam12 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflam12$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = rtcall axion_strcat ":" _t0  ; Δ{_t0 p} · makes String
      let _t1 = rtcall axion_strcat ":" _t0  ; Δ{_t0} · makes String
      let _t12 = call firstEl$String$Int ps  ; Δ{ps} · makes Maybe$tuple2$String$Int
      let _t15 = case _t12 of
      let _t16 = putStrLn _t15  ; Δ{ps}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t16 of
      ret case p of
      ret case p of
      ret case p of
      ret case p of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$tuple2$Int$Int
      ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$tuple2$String$Int
      ret con Just p  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple2$Int$String
      ret con Nil  ; Δ{} · makes List$tuple2$String$Int
      ret con Nothing  ; Δ{}
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$Int$Int
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$String$Int
    (k, v) ->
    (k, v) ->
    (v, k) ->
    (v, k) ->
    Cons p _ ->
    Cons p _ ->
    Cons p _ ->
    Cons p rest ->
    Cons p rest ->
    Cons p rest ->
    Cons p rest ->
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
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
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
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$Int _dd1  ; Δ{}
    ret call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    ret call axion_drop_tuple2$String$Int _dd0  ; Δ{}
  ; Δ{_t12 ps}
  ; Δ{_t25 ns ps}
  ; Δ{ns p$1 ps}
  ; Δ{ns ps}
  ; Δ{p ps}
  ; Δ{ps}
  ; Δ{ps}
  ; Δ{ps}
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
  drop _t1 : List$String
  drop _t1 : List$String
  drop _t10 : String
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = rtcall axion_str_join "," _t1  ; Δ{_t1} · makes String
  let _d1000000 = rtcall axion_str_join "," _t1  ; Δ{_t1} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = rtcall axion_strcat "a" ""  ; Δ{} · makes String
  let _t1 = call map$$hoflam10 ps  ; Δ{} · makes List$String
  let _t1 = call map$$hoflam10$own0 ps  ; Δ{} · makes List$String
  let _t1 = tuple _t0 1  ; Δ{_t0} · moves{_t0} · makes heap
  let _t10 = call render$own0 _t9  ; Δ{_t9 ps} · moves{_t9} · makes String
  let _t11 = putStrLn _t10  ; Δ{_t10 ps}
  let _t2 = rtcall axion_strcat "b" ""  ; Δ{_t1} · makes String
  let _t3 = tuple _t2 2  ; Δ{_t1 _t2} · moves{_t2} · makes heap
  let _t4 = rtcall axion_strcat "c" ""  ; Δ{_t1 _t3} · makes String
  let _t5 = tuple _t4 3  ; Δ{_t1 _t3 _t4} · moves{_t4} · makes heap
  let _t6 = con Nil  ; Δ{_t1 _t3 _t5} · makes List$tuple2$String$Int
  let _t7 = con Cons _t5 _t6  ; Δ{_t1 _t3 _t5 _t6} · moves{_t5 _t6} · makes List$tuple2$String$Int
  let _t8 = con Cons _t3 _t7  ; Δ{_t1 _t3 _t7} · moves{_t3 _t7} · makes List$tuple2$String$Int
  let _t9 = call keepBig ps  ; Δ{ps} · makes List$tuple2$String$Int
  let ps = con Cons _t1 _t8  ; Δ{_t1 _t8} · moves{_t1 _t8} · makes List$tuple2$String$Int
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t11 of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case ps of
  ret case ps of
  ret case ps of
  ret case ps of
  ret case ps of
  ret case ps of
  ret case ps of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_List$tuple2$Int$String _p  =
axion_drop_List$tuple2$String$Int _p  =
axion_drop_Maybe$tuple2$Int$Int _p  =
axion_drop_Maybe$tuple2$String$Int _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$Int$String _p  =
axion_drop_tuple2$String$Int _p  =
firstEl ps  =
firstEl$Int$Int ps  =
firstEl$String$Int ps  =
hoflam10 p  =
hoflam10$own0 p  =
hoflam12 p  =
hoflam12$own0 p  =
keepBig ps  =
length xs  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$$hoflam12 xs  =
map$$hoflam12$own0 xs  =
render ps  =
render$own0 ps  =
show$Int x  =
swapAll ps  =
swapAll$Int$Int ps  =
swapAll$String$Int ps  =
















































                      drop _t16 : String
                      let _d1000000 = putStrLn _t16  ; Δ{_t16}
                      let _t15 = call tupField  ; Δ{} · makes Pair$tuple2$Int$Int$Bool
                      let _t16 = call show$Pair$(Int,Int)$Bool$own0 _t15  ; Δ{_t15} · moves{_t15} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t13 : String
                  let _t12 = call nested  ; Δ{} · makes Pair$Either$Int$Bool$Maybe$Int
                  let _t13 = call show$Pair$Either$Int$Bool$Maybe$Int$own0 _t12  ; Δ{_t12} · moves{_t12} · makes String
                  let _t14 = putStrLn _t13  ; Δ{_t13}
                  ret case _t14 of
                _ ->
              drop _t10 : String
              let _t10 = call show$These$Int$Bool$own0 _t9  ; Δ{_t9} · moves{_t9} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10}
              let _t9 = call both  ; Δ{} · makes These$Int$Bool
              ret case _t11 of
            _ ->
          drop _t7 : String
          let _t6 = call tri  ; Δ{} · makes Tri$Int$Bool$Int
          let _t7 = call show$Tri$Int$Bool$Int$own0 _t6  ; Δ{_t6} · moves{_t6} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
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
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t6 : String
      drop _t6 : String
      drop _t6 : String
      drop _t6 : String
      drop _t6 : String
      drop _t6 : String
      drop _t7 : String
      drop _t7 : String
      drop _t7 : String
      drop _t7 : String
      drop _t7 : String
      drop _t7 : String
      drop _t8 : String
      drop _t8 : String
      drop p : tuple2$Int$Int
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop xs
      drop xs
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4 a1} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _d1000000 = rtcall axion_strcat _t6 _t7  ; Δ{_t6 _t7 a1} · makes String
      let _d1000000 = rtcall axion_strcat _t6 _t7  ; Δ{_t6 _t7} · makes String
      let _d1000001 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3 a0$1} · makes String
      let _d1000001 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3 a0$1} · makes String
      let _d1000001 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3} · makes String
      let _d1000001 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3} · makes String
      let _d1000001 = rtcall axion_strcat _t7 ")"  ; Δ{_t7 a0$1} · makes String
      let _d1000001 = rtcall axion_strcat _t7 ")"  ; Δ{_t7} · makes String
      let _d1000002 = rtcall axion_strcat _t7 _t8  ; Δ{_t7 _t8 a1} · makes String
      let _d1000002 = rtcall axion_strcat _t7 _t8  ; Δ{_t7 _t8} · makes String
      let _t0 = call show$Either$Int$Bool y  ; Δ{} · makes String
      let _t0 = call show$Either$Int$Bool$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Left" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Left" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Left" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Left" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Pair" " "  ; Δ{a0 a1} · makes String
      let _t0 = rtcall axion_strcat "Pair" " "  ; Δ{a0 a1} · makes String
      let _t0 = rtcall axion_strcat "Pair" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Pair" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "This" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "This" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Tri" " "  ; Δ{a0 a1 a2} · makes String
      let _t0 = rtcall axion_strcat "Tri" " "  ; Δ{} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call showArg$(Int,Int) a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$(Int,Int)$own0 a0  ; Δ{_t0 a0 a1} · moves{a0} · makes String
      let _t1 = call showArg$Either$Int$Bool a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Either$Int$Bool$own0 a0  ; Δ{_t0 a0 a1} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0 a1 a2} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Either$Int$Bool ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Either$Int$Bool$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t2 = rtcall axion_strcat "Right" " "  ; Δ{a0$1} · makes String
      let _t2 = rtcall axion_strcat "Right" " "  ; Δ{} · makes String
      let _t2 = rtcall axion_strcat "That" " "  ; Δ{a0$1} · makes String
      let _t2 = rtcall axion_strcat "That" " "  ; Δ{} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1 a1 a2} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1 a1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1 a1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t3 = call inList  ; Δ{} · makes List$Either$Int$Bool
      let _t3 = call showArg$Bool a0$1  ; Δ{_t2 a0$1} · makes String
      let _t3 = call showArg$Bool a0$1  ; Δ{_t2 a0$1} · makes String
      let _t3 = call showArg$Bool a0$1  ; Δ{_t2} · makes String
      let _t3 = call showArg$Bool a0$1  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2 a1 a2} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2 a1} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2 a1} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2} · makes String
      let _t4 = call show$List$Either$Int$Bool$own0 _t3  ; Δ{_t3} · moves{_t3} · makes String
      let _t4 = call showArg$Bool a1  ; Δ{_t3 a1 a2} · makes String
      let _t4 = call showArg$Bool a1  ; Δ{_t3 a1} · makes String
      let _t4 = call showArg$Bool a1  ; Δ{_t3} · makes String
      let _t4 = call showArg$Bool a1  ; Δ{_t3} · makes String
      let _t4 = call showArg$Maybe$Int a1  ; Δ{_t3} · makes String
      let _t4 = call showArg$Maybe$Int$own0 a1  ; Δ{_t3 a1} · moves{a1} · makes String
      let _t4 = rtcall axion_strcat "Both" " "  ; Δ{a0$2 a1} · makes String
      let _t4 = rtcall axion_strcat "Both" " "  ; Δ{} · makes String
      let _t4 = rtcall axion_strcat "Right" " "  ; Δ{a0$1} · makes String
      let _t4 = rtcall axion_strcat "Right" " "  ; Δ{} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t5 = call showArg$Bool a0$1  ; Δ{_t4 a0$1} · makes String
      let _t5 = call showArg$Bool a0$1  ; Δ{_t4} · makes String
      let _t5 = call showArg$Int a0$2  ; Δ{_t4 a0$2 a1} · moves{a0$2} · makes String
      let _t5 = call showArg$Int a0$2  ; Δ{_t4} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      let _t5 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4 a1 a2} · makes String
      let _t5 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t4 _t5 a0$1} · makes String
      let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t4 _t5 a1} · makes String
      let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t4 _t5} · makes String
      let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t4 _t5} · makes String
      let _t6 = rtcall axion_strcat _t5 " "  ; Δ{_t5 a1 a2} · makes String
      let _t6 = rtcall axion_strcat _t5 " "  ; Δ{_t5} · makes String
      let _t7 = call showArg$Int a2  ; Δ{_t6 a1 a2} · moves{a2} · makes String
      let _t7 = call showArg$Int a2  ; Δ{_t6} · makes String
      let _t7 = rtcall axion_strcat "(" _t6  ; Δ{_t6 a0$1} · makes String
      let _t7 = rtcall axion_strcat "(" _t6  ; Δ{_t6} · makes String
      let _t7 = rtcall axion_strcat _t6 " "  ; Δ{_t6 a1} · makes String
      let _t7 = rtcall axion_strcat _t6 " "  ; Δ{_t6} · makes String
      let _t8 = call showArg$Bool a1  ; Δ{_t7 a1} · makes String
      let _t8 = call showArg$Bool a1  ; Δ{_t7} · makes String
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 a1} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 a1} · moves{_d1000000}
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
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000001  ; Δ{_d1000001 a0$1} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001 a0$1} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001 a0$1} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000002  ; Δ{_d1000002 a1} · moves{_d1000002}
      ret _d1000002  ; Δ{_d1000002} · moves{_d1000002}
      ret case _t5 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    (c0, c1) ->
    (c0, c1) ->
    Both a0$2 a1 ->
    Both a0$2 a1 ->
    Cons y ys ->
    Cons y ys ->
    Just a0 ->
    Just a0 ->
    Left a0 ->
    Left a0 ->
    Left a0 ->
    Left a0 ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Right a0$1 ->
    Right a0$1 ->
    Right a0$1 ->
    Right a0$1 ->
    That a0$1 ->
    That a0$1 ->
    This a0 ->
    This a0 ->
    Tri a0 a1 a2 ->
    Tri a0 a1 a2 ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Either$Int$Bool _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Either$Int$Bool _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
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
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  else
  else
  else
  else
  else
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_Either$Int$Bool _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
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
  let _t0 = 0  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = call rgt  ; Δ{} · makes Either$Int$Bool
  let _t0 = call showListItems$Either$Int$Bool xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Either$Int$Bool$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Left 1  ; Δ{} · makes Either$Int$Bool
  let _t0 = tuple 1 2  ; Δ{} · makes heap
  let _t1 = 0  ; Δ{_t0}
  let _t1 = 1  ; Δ{_t0}
  let _t1 = call show$Either$Int$Bool$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = con Right _t0  ; Δ{} · makes Either$Int$Bool
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Just 4  ; Δ{_t1} · makes Maybe$Int
  let _t2 = con Right _t1  ; Δ{_t0} · makes Either$Int$Bool
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Nil  ; Δ{_t0 _t2} · makes List$Either$Int$Bool
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t2 _t3} · moves{_t2 _t3} · makes List$Either$Int$Bool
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
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_Either$Int$Bool _dd0  ; Δ{}
  ret call axion_drop_Maybe$Int _dd1  ; Δ{}
  ret call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  ret call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  ret case _t2 of
  ret case p of
  ret case p of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case xs of
  ret case xs of
  ret con Both 9 _t0  ; Δ{} · makes These$Int$Bool
  ret con Cons _t0 _t4  ; Δ{_t0 _t4} · moves{_t0 _t4} · makes List$Either$Int$Bool
  ret con Pair _t0 _t1  ; Δ{_t0} · moves{_t0} · makes Pair$tuple2$Int$Int$Bool
  ret con Pair _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes Pair$Either$Int$Bool$Maybe$Int
  ret con Right _t0  ; Δ{} · makes Either$Int$Bool
  ret con Tri 1 _t0 2  ; Δ{} · makes Tri$Int$Bool$Int
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Either$Int _p  =
axion_drop_Either$Int$Bool _p  =
axion_drop_List _p  =
axion_drop_List$Either$Int$Bool _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Pair$Either$Int$Bool _p  =
axion_drop_Pair$Either$Int$Bool$Maybe$Int _p  =
axion_drop_Pair$tuple2$Int$Int _p  =
axion_drop_Pair$tuple2$Int$Int$Bool _p  =
axion_drop_These$Int _p  =
axion_drop_These$Int$Bool _p  =
axion_drop_Tri$Int _p  =
axion_drop_Tri$Int$Bool _p  =
axion_drop_Tri$Int$Bool$Int _p  =
axion_drop_tuple2$Int$Int _p  =
both  =
inList  =
main  =
nested  =
rgt  =
show$Either$Int$Bool x  =
show$Either$Int$Bool$own0 x  =
show$Int x  =
show$List$Either$Int$Bool xs  =
show$List$Either$Int$Bool$own0 xs  =
show$Pair$(Int,Int)$Bool x  =
show$Pair$(Int,Int)$Bool$own0 x  =
show$Pair$Either$Int$Bool$Maybe$Int x  =
show$Pair$Either$Int$Bool$Maybe$Int$own0 x  =
show$These$Int$Bool x  =
show$These$Int$Bool$own0 x  =
show$Tri$Int$Bool$Int x  =
show$Tri$Int$Bool$Int$own0 x  =
showArg$(Int,Int) p  =
showArg$(Int,Int)$own0 p  =
showArg$Bool x  =
showArg$Either$Int$Bool x  =
showArg$Either$Int$Bool$own0 x  =
showArg$Int x  =
showArg$Maybe$Int x  =
showArg$Maybe$Int$own0 x  =
showListItems$Either$Int$Bool xs  =
showListItems$Either$Int$Bool$own0 xs  =
tri  =
tupField  =

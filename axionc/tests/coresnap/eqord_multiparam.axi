







































                  drop _t23 : String
                  let _d1000000 = putStrLn _t23  ; Δ{_t23}
                  let _t20 = call nested1  ; Δ{} · makes Pair$Eit$Int$Bool$Int
                  let _t21 = call nested2  ; Δ{_t20} · makes Pair$Eit$Int$Bool$Int
                  let _t22 = call eq$Pair$Eit$Int$Bool$Int$own0_1 _t20 _t21  ; Δ{_t20 _t21} · moves{_t20 _t21}
                  let _t23 = call show$Bool _t22  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t18 : String
              let _t15 = call e2  ; Δ{} · makes Eit$Int$Bool
              let _t16 = call e1  ; Δ{_t15} · makes Eit$Int$Bool
              let _t17 = call le$Eit$Int$Bool$own0_1 _t15 _t16  ; Δ{_t15 _t16} · moves{_t15 _t16}
              let _t18 = call show$Bool _t17  ; Δ{} · makes String
              let _t19 = putStrLn _t18  ; Δ{_t18}
              ret 1  ; Δ{a0 a1 b0 b1}
              ret 1  ; Δ{a0 a1}
              ret 1  ; Δ{b0 b1}
              ret 1  ; Δ{}
              ret call le$Bool a1 b1  ; Δ{a0 a1 b0 b1} · moves{b1}
              ret call le$Bool a1 b1  ; Δ{a0 a1}
              ret call le$Bool a1 b1  ; Δ{b0 b1} · moves{b1}
              ret call le$Bool a1 b1  ; Δ{}
              ret case _t19 of
            _ ->
            else
            else
            else
            else
            let _t1 = call le$Int b0 a0  ; Δ{a0 a1 b0 b1}
            let _t1 = call le$Int b0 a0  ; Δ{a0 a1}
            let _t1 = call le$Int b0 a0  ; Δ{b0 b1}
            let _t1 = call le$Int b0 a0  ; Δ{}
            ret 0  ; Δ{a0 a1 b0 b1}
            ret 0  ; Δ{a0 a1 b0 b1}
            ret 0  ; Δ{a0 a1}
            ret 0  ; Δ{a0 a1}
            ret 0  ; Δ{a1 b1}
            ret 0  ; Δ{a1}
            ret 0  ; Δ{b0 b1}
            ret 0  ; Δ{b0 b1}
            ret 0  ; Δ{b1}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret call eq$Bool a1 b1  ; Δ{a0 a1 b0 b1} · moves{b1}
            ret call eq$Bool a1 b1  ; Δ{a0 a1}
            ret call eq$Bool a1 b1  ; Δ{b0 b1} · moves{b1}
            ret call eq$Bool a1 b1  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{a1 b1}
            ret call eq$Int a1 b1  ; Δ{a1}
            ret call eq$Int a1 b1  ; Δ{b1}
            ret call eq$Int a1 b1  ; Δ{}
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
          drop _t13 : String
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Eit$Int$Bool
          drop y : Pair$Int$Bool
          drop y : Pair$Int$Bool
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
          let _t0 = call eq$Eit$Int$Bool a0 b0  ; Δ{}
          let _t0 = call eq$Eit$Int$Bool$own0 a0 b0  ; Δ{a0 a1} · moves{a0}
          let _t0 = call eq$Eit$Int$Bool$own0_1 a0 b0  ; Δ{a0 a1 b0 b1} · moves{a0 b0}
          let _t0 = call eq$Eit$Int$Bool$own1 a0 b0  ; Δ{b0 b1} · moves{b0}
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1}
          let _t0 = call eq$Int a0 b0  ; Δ{b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t0 = call le$Int a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call le$Int a0 b0  ; Δ{a0 a1}
          let _t0 = call le$Int a0 b0  ; Δ{b0 b1}
          let _t0 = call le$Int a0 b0  ; Δ{}
          let _t10 = call e1  ; Δ{} · makes Eit$Int$Bool
          let _t11 = call e2  ; Δ{_t10} · makes Eit$Int$Bool
          let _t12 = call eq$Eit$Int$Bool$own0_1 _t10 _t11  ; Δ{_t10 _t11} · moves{_t10 _t11}
          let _t13 = call show$Bool _t12  ; Δ{} · makes String
          let _t14 = putStrLn _t13  ; Δ{_t13}
          ret 0  ; Δ{a0$1}
          ret 0  ; Δ{a0$1}
          ret 0  ; Δ{a0$1}
          ret 0  ; Δ{a0$1}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{a0 a1}
          ret 1  ; Δ{a0 a1}
          ret 1  ; Δ{a0$1}
          ret 1  ; Δ{a0$1}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret call eq$Bool a0$1 b0$2  ; Δ{a0$1 b0$2} · moves{b0$2}
          ret call eq$Bool a0$1 b0$2  ; Δ{a0$1}
          ret call eq$Bool a0$1 b0$2  ; Δ{b0$2} · moves{b0$2}
          ret call eq$Bool a0$1 b0$2  ; Δ{}
          ret call eq$Int a0 b0  ; Δ{a0 b0}
          ret call eq$Int a0 b0  ; Δ{a0}
          ret call eq$Int a0 b0  ; Δ{b0}
          ret call eq$Int a0 b0  ; Δ{}
          ret call le$Bool a0$1 b0$2  ; Δ{a0$1 b0$2} · moves{b0$2}
          ret call le$Bool a0$1 b0$2  ; Δ{a0$1}
          ret call le$Bool a0$1 b0$2  ; Δ{b0$2} · moves{b0$2}
          ret call le$Bool a0$1 b0$2  ; Δ{}
          ret call le$Int a0 b0  ; Δ{a0 b0}
          ret call le$Int a0 b0  ; Δ{a0}
          ret call le$Int a0 b0  ; Δ{b0}
          ret call le$Int a0 b0  ; Δ{}
          ret case _t14 of
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
        Lft _ ->
        Lft _ ->
        Lft _ ->
        Lft _ ->
        Lft b0 ->
        Lft b0 ->
        Lft b0 ->
        Lft b0 ->
        Lft b0 ->
        Lft b0 ->
        Lft b0 ->
        Lft b0 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Pair b0 b1 ->
        Rgt b0$2 ->
        Rgt b0$2 ->
        Rgt b0$2 ->
        Rgt b0$2 ->
        Rgt b0$2 ->
        Rgt b0$2 ->
        Rgt b0$2 ->
        Rgt b0$2 ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
      drop _t8 : String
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
      drop x
      drop x
      let _t5 = call p2  ; Δ{} · makes Pair$Int$Bool
      let _t6 = call p1  ; Δ{_t5} · makes Pair$Int$Bool
      let _t7 = call le$Pair$Int$Bool$own0_1 _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6}
      let _t8 = call show$Bool _t7  ; Δ{} · makes String
      let _t9 = putStrLn _t8  ; Δ{_t8}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret case _t9 of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
    Lft a0 ->
    Lft a0 ->
    Lft a0 ->
    Lft a0 ->
    Lft a0 ->
    Lft a0 ->
    Lft a0 ->
    Lft a0 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Pair a0 a1 ->
    Rgt a0$1 ->
    Rgt a0$1 ->
    Rgt a0$1 ->
    Rgt a0$1 ->
    Rgt a0$1 ->
    Rgt a0$1 ->
    Rgt a0$1 ->
    Rgt a0$1 ->
    _ ->
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret if y then
    ret y  ; Δ{}
    ret y  ; Δ{}
  ; Δ{a0 a1 b0 b1}
  ; Δ{a0 a1 b0 b1}
  ; Δ{a0 a1 b0 b1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0$1}
  ; Δ{a0$1}
  ; Δ{a0$1}
  ; Δ{a0$1}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a1 b1}
  ; Δ{a1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b1}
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
  drop _t3 : String
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call p1  ; Δ{} · makes Pair$Int$Bool
  let _t1 = call p2  ; Δ{_t0} · makes Pair$Int$Bool
  let _t1 = con Rgt _t0  ; Δ{} · makes Eit$Int$Bool
  let _t1 = con Rgt _t0  ; Δ{} · makes Eit$Int$Bool
  let _t2 = call eq$Pair$Int$Bool$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  let _t3 = call show$Bool _t2  ; Δ{} · makes String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == x y  ; Δ{}
  ret call axion_drop_Eit$Int$Bool _dd0  ; Δ{}
  ret call axion_drop_Eit$Int$Bool _dd0  ; Δ{}
  ret case _t4 of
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
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret con Lft 9  ; Δ{} · makes Eit$Int$Bool
  ret con Pair 3 _t0  ; Δ{} · makes Pair$Int$Bool
  ret con Pair 3 _t0  ; Δ{} · makes Pair$Int$Bool
  ret con Pair _t1 5  ; Δ{_t1} · moves{_t1} · makes Pair$Eit$Int$Bool$Int
  ret con Pair _t1 5  ; Δ{_t1} · moves{_t1} · makes Pair$Eit$Int$Bool$Int
  ret con Rgt _t0  ; Δ{} · makes Eit$Int$Bool
  ret if _dd1 then
  ret if _t0 then
  ret if x then
  ret if x then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Eit$Int _p  =
axion_drop_Eit$Int$Bool _p  =
axion_drop_List _p  =
axion_drop_Pair$Eit$Int$Bool _p  =
axion_drop_Pair$Eit$Int$Bool$Int _p  =
axion_drop_Pair$Int _p  =
axion_drop_Pair$Int$Bool _p  =
e1  =
e2  =
eq$Bool x y  =
eq$Eit$Int$Bool x y  =
eq$Eit$Int$Bool$own0 x y  =
eq$Eit$Int$Bool$own0_1 x y  =
eq$Eit$Int$Bool$own1 x y  =
eq$Int x y  =
eq$Pair$Eit$Int$Bool$Int x y  =
eq$Pair$Eit$Int$Bool$Int$own0 x y  =
eq$Pair$Eit$Int$Bool$Int$own0_1 x y  =
eq$Pair$Eit$Int$Bool$Int$own1 x y  =
eq$Pair$Int$Bool x y  =
eq$Pair$Int$Bool$own0 x y  =
eq$Pair$Int$Bool$own0_1 x y  =
eq$Pair$Int$Bool$own1 x y  =
le$Bool x y  =
le$Eit$Int$Bool x y  =
le$Eit$Int$Bool$own0 x y  =
le$Eit$Int$Bool$own0_1 x y  =
le$Eit$Int$Bool$own1 x y  =
le$Int x y  =
le$Pair$Int$Bool x y  =
le$Pair$Int$Bool$own0 x y  =
le$Pair$Int$Bool$own0_1 x y  =
le$Pair$Int$Bool$own1 x y  =
main  =
nested1  =
nested2  =
p1  =
p2  =
show$Bool x  =

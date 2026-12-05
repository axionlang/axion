













          drop x : Option$Int
          drop x : Option$Int
          drop x : Option$Int
          drop x : Option$Int
          drop x : Option$Int
          drop x : Option$Int
          drop x : Option$Int
          drop x : Option$Int
          drop y
          drop y
          drop y
          drop y
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          drop y : Option$Int
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret call eq$Int a0 b0  ; Δ{a0 b0}
          ret call eq$Int a0 b0  ; Δ{a0}
          ret call eq$Int a0 b0  ; Δ{b0}
          ret call eq$Int a0 b0  ; Δ{}
          ret call le$Int a0 b0  ; Δ{a0 b0}
          ret call le$Int a0 b0  ; Δ{a0}
          ret call le$Int a0 b0  ; Δ{b0}
          ret call le$Int a0 b0  ; Δ{}
        None ->
        None ->
        None ->
        None ->
        None ->
        None ->
        None ->
        None ->
        None ->
        None ->
        None ->
        None ->
        Some b0 ->
        Some b0 ->
        Some b0 ->
        Some b0 ->
        Some b0 ->
        Some b0 ->
        Some b0 ->
        Some b0 ->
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
      drop x
      drop x
      drop x
      drop x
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
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    None ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    Some a0 ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t3 = con Some 5  ; Δ{} · makes Option$Int
    let _t4 = con Some 5  ; Δ{_t3} · makes Option$Int
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call eq$Option$Int$own0_1 _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{x}
  ; Δ{x}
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
  else
  else
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = con None  ; Δ{} · makes Option$Int
  let _t1 = con Some 3  ; Δ{_t0} · makes Option$Int
  let _t2 = call le$Option$Int$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  ret == x y  ; Δ{}
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret if _dd0 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Option$Int _p  =
eq$Int x y  =
eq$Option$Int x y  =
eq$Option$Int$own0 x y  =
eq$Option$Int$own0_1 x y  =
eq$Option$Int$own1 x y  =
le$Int x y  =
le$Option$Int x y  =
le$Option$Int$own0 x y  =
le$Option$Int$own0_1 x y  =
le$Option$Int$own1 x y  =
main  =

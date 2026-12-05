







            drop x : Shape
            drop x : Shape
            drop x : Shape
            drop x : Shape
            drop y : Shape
            drop y : Shape
            drop y : Shape
            drop y : Shape
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
          drop x : Shape
          drop x : Shape
          drop x : Shape
          drop x : Shape
          drop x : Shape
          drop x : Shape
          drop y : Shape
          drop y : Shape
          drop y : Shape
          drop y : Shape
          drop y : Shape
          drop y : Shape
          else
          else
          else
          else
          let _t0 = call eq$Int a0$1 b0$2  ; Δ{x y}
          let _t0 = call eq$Int a0$1 b0$2  ; Δ{x}
          let _t0 = call eq$Int a0$1 b0$2  ; Δ{y}
          let _t0 = call eq$Int a0$1 b0$2  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret call eq$Int a0 b0  ; Δ{}
          ret call eq$Int a0 b0  ; Δ{}
          ret call eq$Int a0 b0  ; Δ{}
          ret call eq$Int a0 b0  ; Δ{}
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
        Circle b0 ->
        Circle b0 ->
        Circle b0 ->
        Circle b0 ->
        Rect b0$2 b1 ->
        Rect b0$2 b1 ->
        Rect b0$2 b1 ->
        Rect b0$2 b1 ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
    Circle a0 ->
    Circle a0 ->
    Circle a0 ->
    Circle a0 ->
    Rect a0$1 a1 ->
    Rect a0$1 a1 ->
    Rect a0$1 a1 ->
    Rect a0$1 a1 ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t3 = con Circle 1  ; Δ{} · makes Shape
    let _t4 = con Rect 0 0  ; Δ{_t3} · makes Shape
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call eq$Shape$own0_1 _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4}
  ; Δ{x y}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{y}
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
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Rect 2 3  ; Δ{} · makes Shape
  let _t1 = con Rect 2 3  ; Δ{_t0} · makes Shape
  let _t2 = call eq$Shape$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  ret == x y  ; Δ{}
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret if _dd1 then
  ret if _t2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
eq$Int x y  =
eq$Shape x y  =
eq$Shape$own0 x y  =
eq$Shape$own0_1 x y  =
eq$Shape$own1 x y  =
main  =

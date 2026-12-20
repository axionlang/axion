












      drop xs
      drop xs
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret ys  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t7 : String
  drop ins : List$Int
  drop r : Read skip{1}
  else
  else
  let _d1000000 = putStrLn _t7  ; Δ{_t7 r}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_Out _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd1  ; Δ{}
  let _dd4 = call axion_drop_Out _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + k 1  ; Δ{}
  let _t0 = call sum xs  ; Δ{}
  let _t0 = field rio r  ; Δ{r}
  let _t1 = call length ins  ; Δ{}
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = field acts _t0  ; Δ{r}
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{r} · makes List$Int
  let _t3 = con Cons 1 _t2  ; Δ{_t2 r} · moves{_t2} · makes List$Int
  let _t3 = con Cons k _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = con Out _t3 k  ; Δ{_t3} · moves{_t3} · makes Out
  let _t4 = field rdead r  ; Δ{_t3 r}
  let _t5 = * k 2  ; Δ{_t4}
  let _t5 = call closeDead _t3 _t4  ; Δ{_t3 r} · moves{_t3} · makes List$Int
  let _t6 = call go _t1 _t5  ; Δ{_t5 r} · moves{_t5}
  let _t6 = con Nil  ; Δ{_t4} · makes List$Int
  let _t7 = con Cons _t5 _t6  ; Δ{_t4 _t6} · moves{_t6} · makes List$Int
  let _t7 = showInt _t6  ; Δ{r} · makes String
  let _t8 = con Nil  ; Δ{_t4 _t7} · makes List$Int
  let _t9 = con Cons k _t8  ; Δ{_t4 _t7 _t8} · moves{_t8} · makes List$Int
  let r = call mkRead 3  ; Δ{} · makes Read
  ret + _t0 _t1  ; Δ{}
  ret _d1000000  ; Δ{r}
  ret call append ins dead  ; Δ{} · makes List$Int
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd2  ; Δ{}
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Read _t4 _t7 _t9  ; Δ{_t4 _t7 _t9} · moves{_t4 _t7 _t9} · makes Read
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
append xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_Out _p  =
axion_drop_Read _p  =
axion_drop_Read_skip_1 _p  =
closeDead ins dead  =
go xs ins  =
length xs  =
main  =
mkRead k  =
sum xs  =

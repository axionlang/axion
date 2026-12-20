
















              drop _t10 : String
              let _d1000000 = putStrLn _t10  ; Δ{_t10}
              let _t10 = showInt _t9  ; Δ{} · makes String
              let _t9 = call flat 5  ; Δ{}
              ret _d1000000  ; Δ{}
            _ ->
          drop _t7 : String
          let _t6 = call flat 1  ; Δ{}
          let _t7 = showInt _t6  ; Δ{} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _t4 : String
      drop xs
      drop xs : List$Int
      let _t0 = call eatL rest  ; Δ{rest x} · moves{rest}
      let _t0 = call length ys  ; Δ{}
      let _t1 = * 2 _t0  ; Δ{x}
      let _t3 = call nested 5  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + 1 _t0  ; Δ{}
      ret + x _t1  ; Δ{x}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t5 of
    Cons x rest ->
    Cons y ys ->
    Nil ->
    Nil ->
    _ ->
    drop _t1 : M skip{1}
    drop _t2 : List$Int
    drop _t3 : M skip{0}
    drop _t4 : List$P
    drop r : O skip{0}
    drop r : O skip{0}
    drop r : O skip{1}
    drop r : O skip{1}
    let _d1000000 = call length _t2  ; Δ{r}
    let _d1000000 = call length _t4  ; Δ{r}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = field od r  ; Δ{r}
    let _t1 = field om r  ; Δ{r}
    let _t2 = field ml _t1  ; Δ{r}
    let _t2 = field od r  ; Δ{r}
    let _t3 = field om r  ; Δ{r}
    let _t4 = field ps _t3  ; Δ{r}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{r}
    ret _d1000000  ; Δ{r}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call eatL _t1  ; Δ{r}
    ret call eatL _t2  ; Δ{r}
  ; Δ{r}
  ; Δ{r}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$P _dd0  ; Δ{}
  let _dd2 = call axion_drop_M _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > x 2  ; Δ{r}
  let _t0 = > x 2  ; Δ{r}
  let _t0 = call nested 1  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t10 = con Nil  ; Δ{_t9} · makes List$Int
  let _t11 = con Cons 4 _t10  ; Δ{_t10 _t9} · moves{_t10} · makes List$Int
  let _t12 = con Cons k _t11  ; Δ{_t11 _t9} · moves{_t11} · makes List$Int
  let _t2 = con P k _t1  ; Δ{_t1} · moves{_t1} · makes P
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t3 = con Nil  ; Δ{_t2} · makes List$P
  let _t4 = con Cons _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes List$P
  let _t5 = con Nil  ; Δ{_t4} · makes List$Int
  let _t6 = con Cons 2 _t5  ; Δ{_t4 _t5} · moves{_t5} · makes List$Int
  let _t7 = con Cons 1 _t6  ; Δ{_t4 _t6} · moves{_t6} · makes List$Int
  let _t8 = con Cons k _t7  ; Δ{_t4 _t7} · moves{_t7} · makes List$Int
  let _t9 = con M _t4 _t8  ; Δ{_t4 _t8} · moves{_t4 _t8} · makes M
  let n = if _t0 then
  let n = if _t0 then
  let r = call mkO x  ; Δ{} · makes O
  let r = call mkO x  ; Δ{} · makes O
  ret + n 100  ; Δ{r}
  ret + n 200  ; Δ{r}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$P _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret con O _t9 _t12  ; Δ{_t12 _t9} · moves{_t12 _t9} · makes O
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_M _p  =
axion_drop_M_skip_0 _p  =
axion_drop_M_skip_1 _p  =
axion_drop_O _p  =
axion_drop_O_skip_0 _p  =
axion_drop_O_skip_1 _p  =
axion_drop_P _p  =
eatL xs  =
flat x  =
length xs  =
main  =
mkO k  =
nested x  =

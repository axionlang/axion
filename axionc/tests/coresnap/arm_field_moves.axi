





















                      drop _t16 : String
                      let _d1000000 = putStrLn _t16  ; Δ{_t16}
                      let _t15 = call nestedArm 0  ; Δ{}
                      let _t16 = showInt _t15  ; Δ{} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t13 : String
                  let _t12 = call nestedArm 3  ; Δ{}
                  let _t13 = showInt _t12  ; Δ{} · makes String
                  let _t14 = putStrLn _t13  ; Δ{_t13}
                  ret case _t14 of
                _ ->
              drop _t10 : String
              let _t10 = showInt _t9  ; Δ{} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10}
              let _t9 = call evenArm 0  ; Δ{}
              ret case _t11 of
            _ ->
          drop _t7 : String
          let _t6 = call evenArm 3  ; Δ{}
          let _t7 = showInt _t6  ; Δ{} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _t4 : String
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call eatL rest  ; Δ{rest x} · moves{rest}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t1 = * 2 _t0  ; Δ{x}
      let _t3 = call pathArm 1  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + 1 _t0  ; Δ{}
      ret + x _t1  ; Δ{x}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret case _t5 of
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret ys  ; Δ{}
      ret z  ; Δ{}
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop $armf1 : String
    drop _t6 : M skip{0}
    drop _t7 : List$Int
    drop r : O skip{0}
    drop r : O skip{1}
    let $armf1 = field ot r  ; Δ{r}
    let $embedfield0 = field ms _t2  ; Δ{r}
    let _d1000000 = call length _t7  ; Δ{r}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = con Nil  ; Δ{r} · makes List$Int
    let _t2 = field om r  ; Δ{r}
    let _t2 = field ot r  ; Δ{r}
    let _t3 = con Cons x _t2  ; Δ{_t2 r} · moves{_t2} · makes List$Int
    let _t3 = rtcall axion_strcat $embedfield0 ""  ; Δ{r} · makes String
    let _t4 = field od r  ; Δ{_t3 r}
    let _t5 = call keepL _t3 _t4  ; Δ{_t3 r} · moves{_t3} · makes List$Int
    let _t6 = field om r  ; Δ{r}
    let _t7 = field ml _t6  ; Δ{r}
    ret 0  ; Δ{r}
    ret 0  ; Δ{r}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{r}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call eatL _t5  ; Δ{_t5 r} · moves{_t5}
    ret call eatS _t2  ; Δ{r}
    ret call eatS _t3  ; Δ{_t3 r} · moves{_t3}
  ; Δ{r}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  drop _t7 : List$Int
  drop r : O skip{1}
  drop r : O skip{2}
  drop s : String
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
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = call axion_drop_M _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_M _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + x 1  ; Δ{}
  let _t0 = + x 2  ; Δ{}
  let _t0 = + x 2  ; Δ{}
  let _t0 = call pathArm 7  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = > x 1  ; Δ{r}
  let _t1 = > x 1  ; Δ{r}
  let _t1 = > x 6  ; Δ{r}
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = con Cons k _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t3 = con M _t2 "mm"  ; Δ{_t2} · moves{_t2} · makes M
  let _t3 = field om r  ; Δ{r}
  let _t4 = call sumL a  ; Δ{r}
  let _t4 = con Nil  ; Δ{_t3} · makes List$Int
  let _t4 = field om r  ; Δ{r}
  let _t5 = call sumL a  ; Δ{r}
  let _t5 = con Cons 4 _t4  ; Δ{_t3 _t4} · moves{_t4} · makes List$Int
  let _t6 = + n _t5  ; Δ{r}
  let _t6 = con Cons 3 _t5  ; Δ{_t3 _t5} · moves{_t5} · makes List$Int
  let _t7 = con Cons k _t6  ; Δ{_t3 _t6} · moves{_t6} · makes List$Int
  let _t7 = field od r  ; Δ{r}
  let _t8 = call length _t7  ; Δ{r}
  let a = field ml _t3  ; Δ{r}
  let a = field ml _t4  ; Δ{r}
  let n = if _t1 then
  let n = if _t1 then
  let n = if _t1 then
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  ret * 11 _t0  ; Δ{}
  ret + _t6 _t8  ; Δ{r}
  ret + a x  ; Δ{}
  ret + n _t4  ; Δ{r}
  ret 0  ; Δ{}
  ret call append a b  ; Δ{} · makes List$Int
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con O _t3 _t7 "tt"  ; Δ{_t3 _t7} · moves{_t3 _t7} · makes O
  ret if _dd1 then
  ret if _dd1 then
  ret n  ; Δ{r}
  ret rtcall axion_array_free _p  ; Δ{}
append xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_M _p  =
axion_drop_M_skip_0 _p  =
axion_drop_O _p  =
axion_drop_O_skip_0 _p  =
axion_drop_O_skip_1 _p  =
axion_drop_O_skip_2 _p  =
eatL xs  =
eatS s  =
evenArm x  =
foldl$$hoflam11 z xs  =
hoflam11 a x  =
keepL a b  =
length xs  =
main  =
mkO k  =
nestedArm x  =
pathArm x  =
sumL xs  =

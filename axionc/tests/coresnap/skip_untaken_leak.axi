






















        let $borrowcopy0 = call axion_copy_P y  ; Δ{} · makes P
        ret call find$$hoflamcap0 _cap0 ys  ; Δ{} · makes Maybe$P
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$P
      drop _t2
      drop _t2
      drop _t2 : Maybe$P
      drop _t2 : Maybe$P
      drop _t8 : String
      drop m : M
      drop p : P skip{1}
      drop p : P skip{1}
      drop r : O
      drop r : O
      drop r : O skip{1}
      drop r : O skip{1}
      drop xs
      drop xs
      else
      let _d1000000 = putStrLn _t8  ; Δ{_t8}
      let _t0 = call hoflam11 z y  ; Δ{y ys}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t3 = call wP p  ; Δ{p}
      let _t3 = call wP p  ; Δ{p}
      let _t4 = field pl p  ; Δ{p}
      let _t4 = field pl p  ; Δ{p}
      let _t5 = call sumL$own0 _t4  ; Δ{p}
      let _t5 = call sumL$own0 _t4  ; Δ{p}
      let _t6 = field od r  ; Δ{_t2 r}
      let _t6 = field od r  ; Δ{_t2 r}
      let _t7 = call f1 m 0  ; Δ{m}
      let _t8 = showInt _t7  ; Δ{} · makes String
      ret + 1 _t0  ; Δ{}
      ret + _t3 _t5  ; Δ{p}
      ret + _t3 _t5  ; Δ{p}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret call sumL$own0 _t6  ; Δ{r}
      ret call sumL$own0 _t6  ; Δ{r}
      ret con Nothing  ; Δ{} · makes Maybe$P
      ret if _t0 then
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just p ->
    Just p ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_P _dd0  ; Δ{}
  ; Δ{_t2 r}
  ; Δ{_t2 r}
  ; Δ{m}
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
  drop m : M
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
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
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$P
  let _t0 = field om r  ; Δ{r}
  let _t0 = field om r  ; Δ{r}
  let _t0 = field pid p  ; Δ{}
  let _t0 = field pid p  ; Δ{}
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Nil  ; Δ{_t0} · makes List$Int
  let _t1 = field pl p  ; Δ{}
  let _t1 = field ps _t0  ; Δ{r}
  let _t1 = field ps _t0  ; Δ{r}
  let _t10 = con Cons _t2 _t9  ; Δ{_t2 _t9} · moves{_t2 _t9} · makes List$P
  let _t11 = con Nil  ; Δ{_t10} · makes List$Int
  let _t12 = con Cons 1 _t11  ; Δ{_t10 _t11} · moves{_t11} · makes List$Int
  let _t13 = con Cons k _t12  ; Δ{_t10 _t12} · moves{_t12} · makes List$Int
  let _t14 = con M _t10 _t13  ; Δ{_t10 _t13} · moves{_t10 _t13} · makes M
  let _t15 = con Nil  ; Δ{_t14} · makes List$Int
  let _t16 = con Cons 4 _t15  ; Δ{_t14 _t15} · moves{_t15} · makes List$Int
  let _t17 = con Cons 3 _t16  ; Δ{_t14 _t16} · moves{_t16} · makes List$Int
  let _t18 = con Cons k _t17  ; Δ{_t14 _t17} · moves{_t17} · makes List$Int
  let _t2 = call findP x _t1  ; Δ{r} · makes Maybe$P
  let _t2 = call findP x _t1  ; Δ{r} · makes Maybe$P
  let _t2 = call length _t1  ; Δ{}
  let _t2 = con Cons 2 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
  let _t2 = con P k _t1  ; Δ{_t1} · moves{_t1} · makes P
  let _t3 = + k 1  ; Δ{_t2}
  let _t3 = con Cons 1 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t4 = call f1 m 3  ; Δ{m}
  let _t4 = con Nil  ; Δ{_t2} · makes List$Int
  let _t5 = con Cons 2 _t4  ; Δ{_t2 _t4} · moves{_t4} · makes List$Int
  let _t5 = showInt _t4  ; Δ{m} · makes String
  let _t6 = con Cons k _t5  ; Δ{_t2 _t5} · moves{_t5} · makes List$Int
  let _t6 = putStrLn _t5  ; Δ{_t5 m}
  let _t7 = con P _t3 _t6  ; Δ{_t2 _t6} · moves{_t6} · makes P
  let _t7 = field ml m  ; Δ{p}
  let _t7 = field ml m  ; Δ{p}
  let _t8 = call length _t7  ; Δ{p}
  let _t8 = call length _t7  ; Δ{p}
  let _t8 = con Nil  ; Δ{_t2 _t7} · makes List$P
  let _t9 = con Cons _t7 _t8  ; Δ{_t2 _t7 _t8} · moves{_t7 _t8} · makes List$P
  let m = con M _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes M
  let n = case _t2 of
  let n = case _t2 of
  let r = call mkO x  ; Δ{} · makes O
  let r = call mkO x  ; Δ{} · makes O
  ret + _t0 _t2  ; Δ{}
  ret + a x  ; Δ{}
  ret + n _t8  ; Δ{p}
  ret + n _t8  ; Δ{p}
  ret == _t0 i  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call find$$hoflamcap0 i xs  ; Δ{} · makes Maybe$P
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret call foldl$$hoflam11$own1 0 xs  ; Δ{}
  ret case _t6 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con O _t14 _t18  ; Δ{_t14 _t18} · moves{_t14 _t18} · makes O
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_M _p  =
axion_drop_Maybe$P _p  =
axion_drop_O _p  =
axion_drop_O_skip_1 _p  =
axion_drop_P _p  =
f1 m x  =
f1$own0 m x  =
find$$hoflamcap0 _cap0 xs  =
findP i xs  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
hoflam11 a x  =
hoflamcap0 i p  =
length xs  =
main  =
mkO k  =
sumL xs  =
sumL$own0 xs  =
wP p  =

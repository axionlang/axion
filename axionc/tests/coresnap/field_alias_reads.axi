




























      drop _t4 : String
      drop xs
      drop xs
      drop xs
      drop xs
      let _d1000000 = putStrLn _t4  ; Δ{_t4}
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call hoflam11 z y  ; Δ{y ys}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call wP y  ; Δ{}
      let _t1 = call map$$wP ys  ; Δ{} · makes List$Int
      let _t3 = call aliased 1  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nil  ; Δ{} · makes List$Int
      ret ys  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : String
  drop _t1 : String
  drop _t10 : String
  drop _t6 : String
  drop _t8 : M skip{0}
  drop a3 : List$P
  drop ins : List$Int
  drop ins : List$Int
  drop r : O skip{0 1}
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_List$P _dd0  ; Δ{}
  let _dd4 = call axion_drop_M _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + x 7  ; Δ{}
  let _t0 = call aliased 8  ; Δ{}
  let _t0 = call mkM k  ; Δ{} · makes M
  let _t0 = call mkP k  ; Δ{} · makes P
  let _t0 = call sumL xs  ; Δ{}
  let _t0 = call sumL xs  ; Δ{}
  let _t0 = call sumL$own0 xs  ; Δ{}
  let _t0 = call sumL$own0 xs  ; Δ{}
  let _t0 = field pid p  ; Δ{}
  let _t0 = showInt k  ; Δ{} · makes String
  let _t1 = * 2 k  ; Δ{_t0}
  let _t1 = + k 1  ; Δ{_t0}
  let _t1 = call length ins  ; Δ{}
  let _t1 = call length ins  ; Δ{}
  let _t1 = call length ins  ; Δ{}
  let _t1 = call length ins  ; Δ{}
  let _t1 = field om r  ; Δ{r}
  let _t1 = field pw p  ; Δ{}
  let _t1 = rtcall axion_strcat "p" _t0  ; Δ{_t0} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t10 = call sumL$own0 _t9  ; Δ{_t9 r} · moves{_t9}
  let _t10 = showInt k  ; Δ{_t5 _t9} · makes String
  let _t11 = + n2 _t10  ; Δ{r}
  let _t11 = rtcall axion_strcat "m" _t10  ; Δ{_t10 _t5 _t9} · makes String
  let _t12 = rtcall axion_str_len a1  ; Δ{r}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * k 3  ; Δ{_t1}
  let _t2 = call mkP _t1  ; Δ{_t0} · makes P
  let _t2 = con Nil  ; Δ{_t0} · makes List$Int
  let _t2 = con Nil  ; Δ{r} · makes List$Int
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t3 = + _t0 _t2  ; Δ{}
  let _t3 = con Cons 7 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons x _t2  ; Δ{_t2 r} · moves{_t2} · makes List$Int
  let _t3 = con Nil  ; Δ{_t0 _t2} · makes List$P
  let _t3 = con Nil  ; Δ{_t1} · makes List$Int
  let _t4 = con Cons _t1 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t2 _t3} · moves{_t2 _t3} · makes List$P
  let _t4 = con Cons _t2 _t3  ; Δ{_t1 _t3} · moves{_t3} · makes List$Int
  let _t4 = con Nil  ; Δ{_t3 r} · makes List$Int
  let _t4 = field pl p  ; Δ{}
  let _t5 = call sumL _t4  ; Δ{}
  let _t5 = con Cons 1 _t4  ; Δ{_t3 _t4 r} · moves{_t4} · makes List$Int
  let _t5 = con Cons _t0 _t4  ; Δ{_t0 _t4} · moves{_t0 _t4} · makes List$P
  let _t5 = con Cons k _t4  ; Δ{_t0 _t4} · moves{_t4} · makes List$Int
  let _t5 = con Cons k _t4  ; Δ{_t1 _t4} · moves{_t4} · makes List$Int
  let _t6 = + k 2  ; Δ{_t5}
  let _t6 = field od r  ; Δ{_t3 _t5 r}
  let _t6 = showInt k  ; Δ{_t0 _t5} · makes String
  let _t7 = call keepL _t5 _t6  ; Δ{_t3 _t5 r} · moves{_t5} · makes List$Int
  let _t7 = con Nil  ; Δ{_t5} · makes List$Int
  let _t7 = rtcall axion_strcat "o" _t6  ; Δ{_t0 _t5 _t6} · makes String
  let _t8 = con Cons k _t7  ; Δ{_t5 _t7} · moves{_t7} · makes List$Int
  let _t8 = field om r  ; Δ{r}
  let _t9 = call map$$wP a3  ; Δ{r} · makes List$Int
  let _t9 = con Cons _t6 _t8  ; Δ{_t5 _t8} · moves{_t8} · makes List$Int
  let a1 = field ms _t1  ; Δ{r}
  let a3 = field ps _t8  ; Δ{r}
  let n2 = call go$own0_1 _t3 _t7  ; Δ{_t3 _t7 r} · moves{_t3 _t7}
  let r = call mkO _t0  ; Δ{} · makes O
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t11 _t12  ; Δ{r}
  ret + _t3 _t5  ; Δ{}
  ret + a x  ; Δ{}
  ret 0  ; Δ{}
  ret call append a b  ; Δ{} · makes List$Int
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret call foldl$$hoflam11$own1 0 xs  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con M _t5 k _t9 _t11  ; Δ{_t11 _t5 _t9} · moves{_t11 _t5 _t9} · makes M
  ret con O _t0 _t5 _t7 k  ; Δ{_t0 _t5 _t7} · moves{_t0 _t5 _t7} · makes O
  ret con P k _t1 _t5  ; Δ{_t1 _t5} · moves{_t1 _t5} · makes P
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
aliased x  =
append xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_M _p  =
axion_drop_M_skip_0 _p  =
axion_drop_O _p  =
axion_drop_O_skip_0_1 _p  =
axion_drop_O_skip_1 _p  =
axion_drop_P _p  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
go xs ins  =
go$own0 xs ins  =
go$own0_1 xs ins  =
go$own1 xs ins  =
hoflam11 a x  =
keepL a b  =
length xs  =
main  =
map$$wP xs  =
mkM k  =
mkO k  =
mkP k  =
sumL xs  =
sumL$own0 xs  =
wP p  =



















              drop _t22 : String
              let _d1000000 = putStrLn _t22  ; Δ{_t22}
              let _t21 = call made 0  ; Δ{}
              let _t22 = showInt _t21  ; Δ{} · makes String
              ret _d1000000  ; Δ{}
            _ ->
          drop _t19 : String
          let _t18 = call made 3  ; Δ{}
          let _t19 = showInt _t18  ; Δ{} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19}
          ret case _t20 of
        _ ->
        let $borrowcopy0 = call axion_copy_P y  ; Δ{} · makes P
        ret call find$$hoflamcap0 _cap0 ys  ; Δ{} · makes Maybe$P
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$P
      drop _t0
      drop _t0 : Maybe$P
      drop _t1
      drop _t1
      drop _t1 : Maybe$P
      drop _t1 : Maybe$P
      drop _t16 : String
      drop _t3 : List$Int
      drop _t3 : List$Int
      drop m : M
      drop m : M
      drop m : M
      drop p : P skip{1}
      drop p : P skip{1}
      else
      let _d1000000 = call length _t5  ; Δ{_t1}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t1 = field pl p  ; Δ{p}
      let _t15 = call found m 9  ; Δ{m}
      let _t16 = showInt _t15  ; Δ{} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16}
      let _t2 = call length _t1  ; Δ{p}
      let _t2 = call wP p  ; Δ{p}
      let _t2 = call wP p  ; Δ{p}
      let _t3 = call wP$own0 p  ; Δ{p} · moves{p}
      let _t3 = field pl p  ; Δ{p}
      let _t3 = field pl p  ; Δ{p}
      let _t4 = call length _t3  ; Δ{p}
      let _t4 = call length _t3  ; Δ{p}
      let _t5 = field ml m  ; Δ{_t1}
      let _t5 = field ml m  ; Δ{_t1}
      ret + 1 _t0  ; Δ{}
      ret + _t2 _t3  ; Δ{}
      ret + _t2 _t4  ; Δ{p}
      ret + _t2 _t4  ; Δ{p}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call length _t5  ; Δ{}
      ret case _t17 of
      ret con Nothing  ; Δ{} · makes Maybe$P
      ret if _t0 then
    Cons y ys ->
    Cons y ys ->
    Just p ->
    Just p ->
    Just p ->
    Nil ->
    Nil ->
    Nothing ->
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
    let _t1 = con Nil  ; Δ{} · makes List$Int
    let _t2 = con Cons i _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
    let _t3 = con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    let _t4 = con P i _t3  ; Δ{_t3} · moves{_t3} · makes P
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_P _dd0  ; Δ{}
    ret con Just _t4  ; Δ{_t4} · moves{_t4} · makes Maybe$P
    ret con Nothing  ; Δ{} · makes Maybe$P
  ; Δ{_t0}
  ; Δ{_t1}
  ; Δ{_t1}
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
  ; Δ{}
  drop _t13 : String
  drop p : P
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$P _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > i 0  ; Δ{}
  let _t0 = call mkP x  ; Δ{} · makes Maybe$P
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field pid p  ; Δ{}
  let _t0 = field pid p  ; Δ{}
  let _t0 = field pid p  ; Δ{}
  let _t0 = field ps m  ; Δ{}
  let _t0 = field ps m  ; Δ{}
  let _t1 = call findP x _t0  ; Δ{} · makes Maybe$P
  let _t1 = call findP x _t0  ; Δ{} · makes Maybe$P
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = field pl p  ; Δ{}
  let _t1 = field pl p  ; Δ{}
  let _t10 = con Nil  ; Δ{_t9} · makes List$Int
  let _t11 = con Cons 5 _t10  ; Δ{_t10 _t9} · moves{_t10} · makes List$Int
  let _t12 = call found m 2  ; Δ{m}
  let _t13 = showInt _t12  ; Δ{m} · makes String
  let _t14 = putStrLn _t13  ; Δ{_t13 m}
  let _t2 = call length _t1  ; Δ{}
  let _t2 = call length _t1  ; Δ{}
  let _t2 = con P 1 _t1  ; Δ{_t1} · moves{_t1} · makes P
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t4 = con Cons 4 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t5 = con Cons 3 _t4  ; Δ{_t2 _t4} · moves{_t4} · makes List$Int
  let _t6 = con P 2 _t5  ; Δ{_t2 _t5} · moves{_t5} · makes P
  let _t7 = con Nil  ; Δ{_t2 _t6} · makes List$P
  let _t8 = con Cons _t6 _t7  ; Δ{_t2 _t6 _t7} · moves{_t6 _t7} · makes List$P
  let _t9 = con Cons _t2 _t8  ; Δ{_t2 _t8} · moves{_t2 _t8} · makes List$P
  let m = con M _t9 _t11  ; Δ{_t11 _t9} · moves{_t11 _t9} · makes M
  let n = case _t0 of
  let n = case _t1 of
  let n = case _t1 of
  ret * n 10  ; Δ{p}
  ret * n 10  ; Δ{p}
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + n 1  ; Δ{}
  ret == _t0 i  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call find$$hoflamcap0 i xs  ; Δ{} · makes Maybe$P
  ret case _t14 of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_M _p  =
axion_drop_Maybe$P _p  =
axion_drop_P _p  =
find$$hoflamcap0 _cap0 xs  =
findP i xs  =
found m x  =
found$own0 m x  =
hoflamcap0 i p  =
length xs  =
made x  =
main  =
mkP i  =
wP p  =
wP$own0 p  =

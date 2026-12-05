

















      drop p
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      let _t0 = call foldr$$add z ys  ; Δ{}
      let _t0 = call foldr$$add$own1 z ys  ; Δ{y ys} · moves{ys}
      let _t0 = call getA y  ; Δ{}
      let _t0 = call getA$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = call mkP y  ; Δ{y ys} · moves{y} · makes P
      let _t0 = call mkP y  ; Δ{} · makes P
      let _t1 = call map$$getA ys  ; Δ{} · makes List$Int
      let _t1 = call map$$getA$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$mkP ys  ; Δ{_t0} · makes List$P
      let _t1 = call map$$mkP$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$P
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret call add y _t0  ; Δ{y}
      ret call add y _t0  ; Δ{}
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$P
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$P
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$P
      ret con Nil  ; Δ{} · makes List$P
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    P a ->
    P a ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t2 = + acc lo  ; Δ{}
    let _t2 = call range _t1 hi  ; Δ{} · makes List$Int
    let _t2 = callclo c lo n  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret n  ; Δ{}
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
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = call range 1 5  ; Δ{} · makes List$Int
  let _t1 = call map$$mkP$own0 _t0  ; Δ{_t0} · moves{_t0} · makes List$P
  let _t2 = call map$$getA$own0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  ret + a b  ; Δ{}
  ret call foldr$$add$own1 0 _t2  ; Δ{_t2} · moves{_t2}
  ret case p of
  ret case p of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con P n  ; Δ{} · makes P
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
add a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
foldr$$add z xs  =
foldr$$add$own1 z xs  =
getA p  =
getA$own0 p  =
main  =
map$$getA xs  =
map$$getA$own0 xs  =
map$$mkP xs  =
map$$mkP$own0 xs  =
mkP n  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =

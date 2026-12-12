







      drop xs : List$Int
      drop xs : List$Int
      drop xs : List$P
      drop xs : List$P
      let _t0 = con Nil  ; Δ{xs} · makes List$Int
      let _t1 = call probe$Int _t0  ; Δ{_t0 xs} · moves{_t0}
      ret + 1 _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 2  ; Δ{}
    Cons _ _ ->
    Cons _ _ ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = record P { a = n}  ; Δ{} · makes P
    let _t3 = - n 1  ; Δ{_t2}
    let _t4 = call build _t3  ; Δ{_t2} · makes List$P
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$P
    ret con Nil  ; Δ{} · makes List$P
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
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call build 3  ; Δ{} · makes List$P
  ret call wipe$P _t0  ; Δ{_t0} · moves{_t0}
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
build n  =
main  =
probe$Int xs  =
wipe$P xs  =

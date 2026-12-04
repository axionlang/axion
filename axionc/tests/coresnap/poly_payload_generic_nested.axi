






      drop xs : List$Maybe$P
      drop xs : List$Maybe$P
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = loadraw _p+16  ; Δ{}
      let _dd1 = rtcall axion_free _dd0  ; Δ{}
      let _dd2 = call axion_drop_Maybe$P _dd0  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret call axion_drop_List$Maybe$P _dd1  ; Δ{}
    Cons _ _ ->
    Nil ->
    else
    else
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = == _tag 1  ; Δ{}
    let _t1 = record P { a = n}  ; Δ{} · makes P
    let _t2 = con Just _t1  ; Δ{_t1} · moves{_t1} · makes Maybe$P
    let _t3 = - n 1  ; Δ{_t2}
    let _t4 = call build _t3  ; Δ{_t2} · makes List$Maybe$P
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$Maybe$P
    ret con Nil  ; Δ{} · makes List$Maybe$P
    ret if _dd1 then
    ret if _dd2 then
    ret if _dd3 then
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
  let _dd2 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call build 3  ; Δ{} · makes List$Maybe$P
  ret call head1$Maybe$P _t0  ; Δ{_t0} · moves{_t0}
  ret case xs of
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd4 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Maybe$P _p  =
axion_drop_Maybe$P _p  =
build n  =
head1$Maybe$P xs  =
main  =

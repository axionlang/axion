




        ret x  ; Δ{}
      Just x ->
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    Just _ ->
    _ ->
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret case _p0 of
    ret if _dd1 then
    ret rtcall axion_contract_fail "axion: no clause of 'fromJust' matched the arguments"  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Maybe$Int
  else
  else
  else
  let _d1000000 = call fromJust _t0  ; Δ{_t0}
  let _dd0 = band _p 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = case _p0 of
  let _t0 = con Just 5  ; Δ{} · makes Maybe$Int
  ret _d1000000  ; Δ{}
  ret if _dd0 then
  ret if _dd2 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Maybe$Int _p  =
fromJust _p0  =
main  =

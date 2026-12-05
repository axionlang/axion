





          drop _p0
          ret x  ; Δ{x} · moves{x}
          ret x  ; Δ{}
        Just x ->
        Just x ->
        ret 0  ; Δ{_p0}
        ret 0  ; Δ{}
        ret 1  ; Δ{_p0}
        ret 1  ; Δ{}
      Just _ ->
      Just _ ->
      _ ->
      _ ->
      drop _p0 : Maybe$Int
      ret 0  ; Δ{_p0}
      ret 0  ; Δ{}
      ret 1  ; Δ{_p0}
      ret 1  ; Δ{}
      ret case _p0 of
      ret case _p0 of
      ret rtcall axion_contract_fail "axion: no clause of 'fj' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'fj' matched the arguments"  ; Δ{}
    Nothing ->
    Nothing ->
    _ ->
    _ ->
    drop _p0 : Maybe$Int
    else
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = case _p0 of
    let _t1 = case _p0 of
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret if _t1 then
    ret if _t1 then
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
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
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = con Just 5  ; Δ{} · makes Maybe$Int
  ret call fj$own0 _t0  ; Δ{_t0} · moves{_t0}
  ret if _dd0 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Maybe$Int _p  =
fj _p0  =
fj$own0 _p0  =
main  =

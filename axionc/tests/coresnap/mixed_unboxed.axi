





      drop o
      drop o
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret x  ; Δ{x} · moves{x}
      ret x  ; Δ{}
    None ->
    None ->
    Some x ->
    Some x ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con None  ; Δ{} · makes Opt$Int
  let _t1 = call unwrap$own1 5 _t0  ; Δ{_t0} · moves{_t0}
  let _t2 = con None  ; Δ{} · makes Opt$Int
  let _t3 = call unwrap$own1 0 _t2  ; Δ{_t2} · moves{_t2}
  ret + _t1 _t3  ; Δ{}
  ret case o of
  ret case o of
  ret if _dd0 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Opt$Int _p  =
main  =
unwrap d o  =
unwrap$own1 d o  =

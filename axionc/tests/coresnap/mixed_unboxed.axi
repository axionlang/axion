




      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret d  ; Δ{}
      ret x  ; Δ{}
    None ->
    Some x ->
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Opt$Int
  drop _t2 : Opt$Int
  else
  else
  let _d1000000 = + _t1 _t3  ; Δ{_t0 _t2}
  let _dd0 = band _p 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = con None  ; Δ{} · makes Opt$Int
  let _t1 = call unwrap 5 _t0  ; Δ{_t0}
  let _t2 = con None  ; Δ{_t0} · makes Opt$Int
  let _t3 = call unwrap 0 _t2  ; Δ{_t0 _t2}
  ret _d1000000  ; Δ{}
  ret case o of
  ret if _dd0 then
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Opt$Int _p  =
main  =
unwrap d o  =

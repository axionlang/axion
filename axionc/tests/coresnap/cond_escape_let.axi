



      drop _t2 : String
      let _d1000000 = putStrLn _t2  ; Δ{_t2}
      let _t2 = call pick 0  ; Δ{} · makes String
      ret _d1000000  ; Δ{}
    _ ->
    drop s : String
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "short"  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret s  ; Δ{s} · moves{s}
  ; Δ{s}
  ; Δ{}
  ; Δ{}
  drop _t0 : String
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call pick 1000000  ; Δ{} · makes String
  let _t0 = rtcall axion_str_len s  ; Δ{s}
  let _t1 = > _t0 n  ; Δ{s}
  let _t1 = putStrLn _t0  ; Δ{_t0}
  let s = rtcall axion_getenv "COND_VAR"  ; Δ{} · makes String
  ret case _t1 of
  ret if _dd1 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
pick n  =

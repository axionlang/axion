




      drop _t1 : Config
      let _d1000000 = field level _t1  ; Δ{_t1}
      let _t1 = callclo join a b  ; Δ{} · makes Config
      ret _d1000000  ; Δ{}
    (a, b) ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t2 : String
  drop cfg : Config
  else
  let _d1000000 = putStrLn _t2  ; Δ{_t2}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = <unsupported: fractional ownership (`split` into %0.5 halves)>  ; Δ{}
  let _t0 = record Config { level = 7}  ; Δ{} · makes Config
  let _t1 = call splitJoin _t0  ; Δ{_t0} · moves{_t0}
  let _t2 = call show$Int _t1  ; Δ{} · makes String
  ret _d1000000  ; Δ{}
  ret case _t0 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
show$Int x  =
splitJoin cfg  =













          drop _t9 : String
          let _d1000000 = putStrLn _t9  ; Δ{_t9}
          let _t7 = tuple 7 10  ; Δ{} · makes heap
          let _t8 = call swap$own0 _t7  ; Δ{_t7} · moves{_t7}
          let _t9 = call show$Int _t8  ; Δ{} · makes String
          ret _d1000000  ; Δ{}
        _ ->
      drop _p0
      drop _p0
      drop _p0 : tuple2$Int$Int
      drop _t5 : String
      drop s : String
      drop s : String
      let _d1000000 = rtcall axion_strcat s "!"  ; Δ{s} · makes String
      let _t3 = con Named "bob" 42  ; Δ{} · makes Named
      let _t4 = call age$own0 _t3  ; Δ{_t3} · moves{_t3}
      let _t5 = call show$Int _t4  ; Δ{} · makes String
      let _t6 = putStrLn _t5  ; Δ{_t5}
      ret + a b  ; Δ{}
      ret + a b  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t6 of
      ret k  ; Δ{}
      ret k  ; Δ{}
      ret rtcall axion_strcat s "!"  ; Δ{} · makes String
    (a, b) ->
    (a, b) ->
    Named s k ->
    Named s k ->
    Named s k ->
    Named s k ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Named "hi" 3  ; Δ{} · makes Named
  let _t1 = call label$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret case _p0 of
  ret case _p0 of
  ret case _p0 of
  ret case _p0 of
  ret case _p0 of
  ret case _p0 of
  ret case _t2 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
age _p0  =
age$own0 _p0  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Named _p  =
axion_drop_tuple2$Int$Int _p  =
label _p0  =
label$own0 _p0  =
main  =
show$Int x  =
swap _p0  =
swap$own0 _p0  =

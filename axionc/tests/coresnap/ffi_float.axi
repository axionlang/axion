


          drop _t7 : String
          let _d1000000 = putStrLn _t7  ; Δ{_t7}
          let _t6 = ffi pow 2f 10f [f,f->f]  ; Δ{}
          let _t7 = rtcall axion_show_float _t6  ; Δ{} · makes String
          ret _d1000000  ; Δ{}
        _ ->
      drop _t4 : String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t3 = ffi sqrt 4f [f->f]  ; Δ{}
      let _t4 = rtcall axion_show_float _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret case _t5 of
    _ ->
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = ffi cos 0f [f->f]  ; Δ{}
  let _t1 = rtcall axion_show_float _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret case _t2 of
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

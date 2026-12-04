


          drop _t7 : String
          let _d1000000 = putStrLn _t7  ; Δ{_t7}
          let _t6 = ffi pow 2f 10f [f,f->f]  ; Δ{}
          let _t7 = rtcall axion_show_float _t6  ; Δ{} · makes String
          ret _d1000000  ; Δ{}
        _ ->
      drop _t4 : String
      let _t3 = ffi sqrt 4f [f->f]  ; Δ{}
      let _t4 = rtcall axion_show_float _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret case _t5 of
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = ffi cos 0f [f->f]  ; Δ{}
  let _t1 = rtcall axion_show_float _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret case _t2 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =





                  drop _t11 : String
                  let _d1000000 = putStrLn _t11  ; Δ{_t11}
                  let _t10 = call lens 1000 0  ; Δ{}
                  let _t11 = showInt _t10  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t8 : String
              drop s : String
              let _t8 = ffi strchr s 122 [-,i32->cstr]  ; Δ{s} · makes String
              let _t9 = putStrLn _t8  ; Δ{_t8}
              ret case _t9 of
            _ ->
          drop _t6 : String
          let _t6 = ffi strchr s 108 [-,i32->cstr]  ; Δ{s} · makes String
          let _t7 = putStrLn _t6  ; Δ{_t6 s}
          let s = rtcall axion_strcat "hel" "lo"  ; Δ{} · makes String
          ret case _t7 of
        _ ->
      drop _t4 : String
      let _t4 = ffi strerror 2 [i32->cstr]  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret case _t5 of
    _ ->
    drop _t2 : String
    drop _t3 : String
    drop _t4 : String
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t2 = showInt n  ; Δ{} · makes String
    let _t3 = rtcall axion_strcat "he" _t2  ; Δ{_t2} · makes String
    let _t4 = ffi strchr _t3 101 [-,i32->cstr]  ; Δ{_t3} · makes String
    let _t5 = rtcall axion_str_len _t4  ; Δ{_t4}
    let _t6 = + acc _t5  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call lens _t1 _t6  ; Δ{}
  ; Δ{s}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : String
  drop _t1 : String
  drop _t2 : String
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = ffi getenv "AXION_FFI_STRING_RESULT_UNSET" [-->cstr]  ; Δ{} · makes String
  let _t1 = rtcall axion_strcat _t0 "]"  ; Δ{_t0} · makes String
  let _t2 = rtcall axion_strcat "[" _t1  ; Δ{_t1} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2}
  ret case _t3 of
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
lens n acc  =
main  =

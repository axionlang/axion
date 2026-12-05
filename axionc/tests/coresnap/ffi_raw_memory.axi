


              drop _t37 : String
              drop _t39 : String
              drop _t40 : String
              drop _t41 : String
              drop b : Buffer
              let _d1000000 = putStrLn _t41  ; Δ{_t41}
              let _t36 = rtcall axion_peek_u64 b 0  ; Δ{b}
              let _t37 = showInt _t36  ; Δ{b} · makes String
              let _t38 = rtcall axion_peek_u8 b 15  ; Δ{_t37 b}
              let _t39 = showInt _t38  ; Δ{_t37} · makes String
              let _t40 = rtcall axion_strcat " " _t39  ; Δ{_t37 _t39} · makes String
              let _t41 = rtcall axion_strcat _t37 _t40  ; Δ{_t37 _t40} · makes String
              ret _d1000000  ; Δ{}
            _ ->
          drop _t22 : String
          drop _t24 : String
          drop _t26 : String
          drop _t28 : String
          drop _t29 : String
          drop _t30 : String
          drop _t31 : String
          drop _t32 : String
          drop _t33 : String
          drop _t34 : String
          let _t21 = rtcall axion_peek_addr_u32 p 9  ; Δ{b}
          let _t22 = showInt _t21  ; Δ{b} · makes String
          let _t23 = rtcall axion_peek_addr_i32 p 9  ; Δ{_t22 b}
          let _t24 = showInt _t23  ; Δ{_t22 b} · makes String
          let _t25 = rtcall axion_peek_addr_u16 p 13  ; Δ{_t22 _t24 b}
          let _t26 = showInt _t25  ; Δ{_t22 _t24 b} · makes String
          let _t27 = rtcall axion_peek_addr_u8 p 15  ; Δ{_t22 _t24 _t26 b}
          let _t28 = showInt _t27  ; Δ{_t22 _t24 _t26 b} · makes String
          let _t29 = rtcall axion_strcat " " _t28  ; Δ{_t22 _t24 _t26 _t28 b} · makes String
          let _t30 = rtcall axion_strcat _t26 _t29  ; Δ{_t22 _t24 _t26 _t29 b} · makes String
          let _t31 = rtcall axion_strcat " " _t30  ; Δ{_t22 _t24 _t30 b} · makes String
          let _t32 = rtcall axion_strcat _t24 _t31  ; Δ{_t22 _t24 _t31 b} · makes String
          let _t33 = rtcall axion_strcat " " _t32  ; Δ{_t22 _t32 b} · makes String
          let _t34 = rtcall axion_strcat _t22 _t33  ; Δ{_t22 _t33 b} · makes String
          let _t35 = putStrLn _t34  ; Δ{_t34 b}
          ret case _t35 of
        _ ->
      drop _t11 : String
      drop _t13 : String
      drop _t15 : String
      drop _t16 : String
      drop _t17 : String
      drop _t18 : String
      drop _t19 : String
      let _t10 = rtcall axion_peek_addr_u8 p 0  ; Δ{b}
      let _t11 = showInt _t10  ; Δ{b} · makes String
      let _t12 = rtcall axion_peek_addr_u16 p 1  ; Δ{_t11 b}
      let _t13 = showInt _t12  ; Δ{_t11 b} · makes String
      let _t14 = rtcall axion_peek_addr_u32 p 3  ; Δ{_t11 _t13 b}
      let _t15 = showInt _t14  ; Δ{_t11 _t13 b} · makes String
      let _t16 = rtcall axion_strcat " " _t15  ; Δ{_t11 _t13 _t15 b} · makes String
      let _t17 = rtcall axion_strcat _t13 _t16  ; Δ{_t11 _t13 _t16 b} · makes String
      let _t18 = rtcall axion_strcat " " _t17  ; Δ{_t11 _t17 b} · makes String
      let _t19 = rtcall axion_strcat _t11 _t18  ; Δ{_t11 _t18 b} · makes String
      let _t20 = putStrLn _t19  ; Δ{_t19 b}
      ret case _t20 of
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{b}
  ; Δ{b}
  ; Δ{b}
  ; Δ{}
  drop _t8 : String
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = rtcall axion_poke_addr_u64 p 0 81985529216486895  ; Δ{b}
  let _t1 = rtcall axion_poke_addr_u32 p 9 4294967295  ; Δ{b}
  let _t2 = + _t0 _t1  ; Δ{b}
  let _t3 = rtcall axion_poke_addr_u16 p 13 4660  ; Δ{b}
  let _t4 = + _t2 _t3  ; Δ{b}
  let _t5 = rtcall axion_poke_addr_u8 p 15 513  ; Δ{b}
  let _t6 = * w 0  ; Δ{b}
  let _t7 = rtcall axion_peek_addr_u64 p _t6  ; Δ{b}
  let _t8 = showInt _t7  ; Δ{b} · makes String
  let _t9 = putStrLn _t8  ; Δ{_t8 b}
  let b = rtcall axion_buf_new 16  ; Δ{} · makes Buffer
  let p = rtcall axion_buf_ptr_n b 16  ; Δ{b}
  let w = + _t4 _t5  ; Δ{b}
  ret case _t9 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

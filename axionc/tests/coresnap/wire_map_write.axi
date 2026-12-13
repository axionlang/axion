


                                          ret rtcall ax_map_unmap m  ; Δ{}
                                        _ ->
                                      let _t30 = rtcall ax_map_unmap n  ; Δ{}
                                      ret case _t30 of
                                    _ ->
                                  let _t29 = rtcall ax_map_unmap ro  ; Δ{}
                                  ret case _t29 of
                                _ ->
                              drop _t23 : String
                              drop _t25 : String
                              drop _t26 : String
                              drop _t27 : String
                              let _t22 = rtcall ax_map_read_u32 n 0  ; Δ{}
                              let _t23 = showInt _t22  ; Δ{} · makes String
                              let _t24 = rtcall ax_map_len ro  ; Δ{_t23}
                              let _t25 = showInt _t24  ; Δ{_t23} · makes String
                              let _t26 = rtcall axion_strcat " " _t25  ; Δ{_t23 _t25} · makes String
                              let _t27 = rtcall axion_strcat _t23 _t26  ; Δ{_t23 _t26} · makes String
                              let _t28 = putStrLn _t27  ; Δ{_t27}
                              ret case _t28 of
                            _ ->
                          let _t21 = rtcall ax_map_copy m 0 ro 0 8  ; Δ{}
                          ret case _t21 of
                        _ ->
                      let _t19 = rtcall ax_fd_from_buffer b  ; Δ{b}
                      let _t20 = rtcall axion_buf_free b  ; Δ{b} · moves{b}
                      let ro = rtcall ax_map_fd _t19 8  ; Δ{b}
                      ret case _t20 of
                    _ ->
                  let _t18 = rtcall axion_poke_u32 b 0 99  ; Δ{b}
                  let b = rtcall axion_buf_new 8  ; Δ{} · makes Buffer
                  ret case _t18 of
                _ ->
              drop _t10 : String
              drop _t11 : String
              drop _t12 : String
              drop _t13 : String
              drop _t14 : String
              drop _t15 : String
              drop _t16 : String
              drop _t4 : String
              drop _t6 : String
              drop _t8 : String
              let _t10 = showInt _t9  ; Δ{_t4 _t6 _t8} · makes String
              let _t11 = rtcall axion_strcat " " _t10  ; Δ{_t10 _t4 _t6 _t8} · makes String
              let _t12 = rtcall axion_strcat _t8 _t11  ; Δ{_t11 _t4 _t6 _t8} · makes String
              let _t13 = rtcall axion_strcat " " _t12  ; Δ{_t12 _t4 _t6} · makes String
              let _t14 = rtcall axion_strcat _t6 _t13  ; Δ{_t13 _t4 _t6} · makes String
              let _t15 = rtcall axion_strcat " " _t14  ; Δ{_t14 _t4} · makes String
              let _t16 = rtcall axion_strcat _t4 _t15  ; Δ{_t15 _t4} · makes String
              let _t17 = putStrLn _t16  ; Δ{_t16}
              let _t3 = rtcall ax_map_read_u32 n 0  ; Δ{}
              let _t4 = showInt _t3  ; Δ{} · makes String
              let _t5 = rtcall ax_map_read_u32 n 4  ; Δ{_t4}
              let _t6 = showInt _t5  ; Δ{_t4} · makes String
              let _t7 = rtcall ax_map_read_u32 n 36  ; Δ{_t4 _t6}
              let _t8 = showInt _t7  ; Δ{_t4 _t6} · makes String
              let _t9 = rtcall ax_map_read_u32 n 60  ; Δ{_t4 _t6 _t8}
              ret case _t17 of
            _ ->
          let _t2 = rtcall ax_map_copy m 32 m 0 8  ; Δ{}
          ret case _t2 of
        _ ->
      let _t1 = rtcall ax_map_write_u32 m 4 305419896  ; Δ{}
      ret case _t1 of
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{b}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = rtcall ax_map_fill32 m 0 16 7  ; Δ{}
  let f = rtcall ax_fd_memfd 64  ; Δ{}
  let g = rtcall ax_fd_dup f  ; Δ{}
  let m = rtcall ax_map_fd f 64  ; Δ{}
  let n = rtcall ax_map_fd g 64  ; Δ{}
  ret case _t0 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

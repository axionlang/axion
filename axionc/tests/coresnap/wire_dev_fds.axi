




                                                  ret rtcall ax_fd_close f  ; Δ{}
                                                _ ->
                                              let _t25 = rtcall ax_map_unmap w  ; Δ{}
                                              ret case _t25 of
                                            _ ->
                                          let _t24 = rtcall ax_map_unmap at  ; Δ{}
                                          ret case _t24 of
                                        _ ->
                                      let _t23 = rtcall ax_fd_close again  ; Δ{}
                                      ret case _t23 of
                                    _ ->
                                  drop _t18 : String
                                  drop _t19 : String
                                  drop _t21 : String
                                  drop first : Buffer
                                  let _t17 = rtcall ax_fd_num f  ; Δ{}
                                  let _t18 = showInt _t17  ; Δ{} · makes String
                                  let _t19 = rtcall axion_strcat "/proc/self/fd/" _t18  ; Δ{_t18} · makes String
                                  let _t20 = rtcall axion_buf_len first  ; Δ{first}
                                  let _t21 = call show$Int _t20  ; Δ{} · makes String
                                  let _t22 = putStrLn _t21  ; Δ{_t21}
                                  let again = rtcall ax_fd_open _t19  ; Δ{_t19}
                                  let first = rtcall ax_fd_read again 4  ; Δ{} · makes Buffer
                                  ret case _t22 of
                                _ ->
                              drop _t15 : String
                              let _t14 = rtcall ax_map_read_u32 at 0  ; Δ{}
                              let _t15 = call show$Int _t14  ; Δ{} · makes String
                              let _t16 = putStrLn _t15  ; Δ{_t15}
                              ret case _t16 of
                            _ ->
                          drop _t12 : String
                          let _t11 = rtcall ax_map_len at  ; Δ{}
                          let _t12 = call show$Int _t11  ; Δ{} · makes String
                          let _t13 = putStrLn _t12  ; Δ{_t12}
                          let at = rtcall ax_map_fd_at f 4096 4096  ; Δ{}
                          ret case _t13 of
                        _ ->
                      let _t10 = rtcall ax_map_write_u32 w 4100 65  ; Δ{}
                      ret case _t10 of
                    _ ->
                  let _t8 = rtcall ax_fd_dup f  ; Δ{}
                  let _t9 = rtcall ax_map_write_u32 w 4096 305419896  ; Δ{}
                  let f = rtcall ax_fd_memfd 8192  ; Δ{}
                  let w = rtcall ax_map_fd _t8 8192  ; Δ{}
                  ret case _t9 of
                _ ->
              let _t7 = rtcall ax_fd_close null  ; Δ{}
              ret case _t7 of
            _ ->
          drop _t5 : String
          drop none : Buffer
          let _t4 = rtcall axion_buf_len none  ; Δ{none}
          let _t5 = call show$Int _t4  ; Δ{} · makes String
          let _t6 = putStrLn _t5  ; Δ{_t5}
          let none = rtcall ax_fd_read null 64  ; Δ{} · makes Buffer
          let null = rtcall ax_fd_open "/dev/null"  ; Δ{}
          ret case _t6 of
        _ ->
      let _t3 = rtcall ax_fd_close missing  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret case _t3 of
    Cons y ys ->
    Nil ->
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = rtcall ax_fd_num missing  ; Δ{}
  let _t1 = call show$Int _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let missing = rtcall ax_fd_open "/nonexistent/card"  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
null xs  =
show$Int x  =

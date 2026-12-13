


      ret rtcall ax_map_unmap ro  ; Δ{}
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Buffer
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = rtcall axion_buf_new 8  ; Δ{} · makes Buffer
  let _t1 = rtcall ax_fd_from_buffer _t0  ; Δ{_t0}
  let _t2 = rtcall ax_map_write_u32 ro 0 1  ; Δ{}
  let ro = rtcall ax_map_fd _t1 8  ; Δ{}
  ret case _t2 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

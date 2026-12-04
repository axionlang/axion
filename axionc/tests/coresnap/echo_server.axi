



          ret call echoLoop sock  ; Δ{}
        _ ->
      let _t3 = ffi ax_net_close _t0  ; Δ{}
      ret call echoLoop _t0  ; Δ{}
      ret case _t3 of
    _ ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = ffi ax_net_accept sock  ; Δ{}
  let _t0 = ffi ax_net_listen 8080  ; Δ{}
  let _t1 = ffi ax_net_recv _t0  ; Δ{}
  let _t1 = putStrLn "listening on :8080"  ; Δ{}
  let _t2 = ffi ax_net_send _t0 _t1  ; Δ{}
  ret case _t1 of
  ret case _t2 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
echoLoop sock  =
main  =

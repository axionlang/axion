



          ret call echoLoop sock  ; Δ{}
        _ ->
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t3 = ffi ax_net_close _t0  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret call echoLoop _t0  ; Δ{}
      ret case _t3 of
    _ ->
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
  ; Δ{}
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = ffi ax_net_accept sock  ; Δ{}
  let _t0 = ffi ax_net_listen 8080  ; Δ{}
  let _t1 = ffi ax_net_recv _t0  ; Δ{}
  let _t1 = putStrLn "listening on :8080"  ; Δ{}
  let _t2 = ffi ax_net_send _t0 _t1  ; Δ{}
  ret case _t1 of
  ret case _t2 of
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
echoLoop sock  =
main  =







      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  drop _t0
  else
  let _d1000000 = rtcall axion_fold_bytes _t0 0 buf  ; Δ{_t0}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = call encrypt buf  ; Δ{} · makes Buffer
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let sig = call checksum buf  ; Δ{}
  ret + _op0 _op1  ; Δ{}
  ret _d1000000  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_buf_xor buf 90  ; Δ{} · makes Buffer
  ret tuple sig _t0  ; Δ{_t0} · moves{_t0} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
checksum buf  =
encrypt buf  =
lam$0 [env ]_op0 _op1  =
process buf  =

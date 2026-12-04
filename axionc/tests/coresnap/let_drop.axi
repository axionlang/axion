



    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop b2 : Buf
  else
  let _dd1 = band _p 1  ; Δ{}
  let b2 = call derive b  ; Δ{} · makes Buf
  ret 0  ; Δ{}
  ret b  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
derive b  =
f b  =

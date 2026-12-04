



    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret con Green  ; Δ{}
    ret con Red  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let c = call colorOf 1  ; Δ{}
  ret 42  ; Δ{}
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
colorOf n  =
main  =





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop p : Pair
  else
  let _dd1 = band _p 1  ; Δ{}
  let p = call mkPair 7 8  ; Δ{} · makes Pair
  ret 15  ; Δ{}
  ret if _dd1 then
  ret record Pair { x = a y = b}  ; Δ{} · makes Pair
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
mkPair a b  =





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let done = arena_release mark  ; Δ{}
  let mark = arena_mark arena  ; Δ{}
  let n = call useCell tmp  ; Δ{}
  let tmp = allocateCell arena  ; Δ{}
  ret 0  ; Δ{}
  ret if _dd1 then
  ret n  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
okMark arena  =
useCell c  =

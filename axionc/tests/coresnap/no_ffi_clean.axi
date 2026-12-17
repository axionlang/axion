



    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop _t1 : String
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call sq 7  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  ret * peekAddrU8 peekAddrU8  ; Δ{}
  ret _d1000000  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
sq peekAddrU8  =

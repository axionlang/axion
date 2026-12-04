



    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop c1 : Cell
  else
  let _dd1 = band _p 1  ; Δ{}
  let c0 = record Cell { val = 1}  ; Δ{} · makes Cell
  let c1 = call bump c0  ; Δ{c0} · moves{c0} · makes Cell
  let r = field val c1  ; Δ{c1}
  ret if _dd1 then
  ret r  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
  ret update! c { val = 99}  ; Δ{} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
bump c  =
main  =

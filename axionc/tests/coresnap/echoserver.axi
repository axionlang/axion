


    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let sess$fa = &main$step  ; Δ{}
  let sess$res = rtcall axion_sess_run_par sess$sched sess$fa sess$root  ; Δ{}
  let sess$root = rtcall axion_sess_alloc sess$sched 24  ; Δ{}
  let sess$sched = rtcall axion_sess_new  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret sess$res  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

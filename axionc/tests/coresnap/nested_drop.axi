





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop x : Box
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_free _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = field inner x  ; Δ{}
  let _t0 = field inner x  ; Δ{}
  let _t0 = record P { a = 3 b = 4}  ; Δ{} · makes P
  let _t1 = field a _t0  ; Δ{}
  let _t1 = field a _t0  ; Δ{}
  let _t1 = record Box { inner = _t0 tag = 5}  ; Δ{_t0} · moves{_t0} · makes Box
  let _t2 = field inner x  ; Δ{}
  let _t2 = field inner x  ; Δ{}
  let _t3 = field b _t2  ; Δ{}
  let _t3 = field b _t2  ; Δ{}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t5 = field tag x  ; Δ{}
  let _t5 = field tag x  ; Δ{}
  ret + _t4 _t5  ; Δ{}
  ret + _t4 _t5  ; Δ{}
  ret 0  ; Δ{}
  ret call boxSum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_List _p  =
boxSum x  =
boxSum$own0 x  =
main  =

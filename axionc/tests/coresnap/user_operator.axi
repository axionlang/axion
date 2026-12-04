







    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = + a a  ; Δ{}
  let _t0 = call <+> 3 4  ; Δ{}
  let s = call <+> _t0 5  ; Δ{}
  let t = call |>$$double 10  ; Δ{}
  ret * n 2  ; Δ{}
  ret + _t0 b  ; Δ{}
  ret call <+> _op0 _op1  ; Δ{}
  ret call applyOp$$hoflam11 s t  ; Δ{}
  ret call double x  ; Δ{}
  ret call hoflam11 a b  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
<+> a b  =
applyOp$$hoflam11 a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
double n  =
hoflam11 _op0 _op1  =
main  =
|>$$double x  =

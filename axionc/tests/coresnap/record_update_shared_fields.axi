












      drop m
      drop m
      drop r : Rec
      let $updfield1 = field name r  ; Δ{r}
      let $updfield1 = field name r  ; Δ{}
      let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{r} · makes String
      let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{} · makes String
      let $updfield2 = field items r  ; Δ{$updfield1c0 r}
      let $updfield2 = field items r  ; Δ{$updfield1c0}
      let $updfield2c1 = call axion_copy_List$String $updfield2  ; Δ{$updfield1c0 r} · makes List$String
      let $updfield2c1 = call axion_copy_List$String $updfield2  ; Δ{$updfield1c0} · makes List$String
      let _rcl2000000 = update r { note = "first" items = $updfield2c1 name = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 r} · moves{$updfield1c0 $updfield2c1} · makes heap
      let _t0 = call length ys  ; Δ{}
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
      ret record Rec { name = "" items = _t0 note = ""}  ; Δ{_t0} · moves{_t0} · makes Rec
      ret record Rec { name = "" items = _t0 note = ""}  ; Δ{_t0} · moves{_t0} · makes Rec
      ret update r { note = "first" items = $updfield2c1 name = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
    Cons y ys ->
    Just r ->
    Just r ->
    Nil ->
    Nothing ->
    Nothing ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_Rec _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop r : Rec
  drop r : Rec
  else
  else
  else
  let $updfield1 = field items r  ; Δ{}
  let $updfield1 = field items r  ; Δ{}
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{} · makes List$String
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{} · makes List$String
  let $updfield2 = field note r  ; Δ{$updfield1c0}
  let $updfield2 = field note r  ; Δ{$updfield1c0}
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
  let _d1000000 = update r { name = n note = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = field name r  ; Δ{}
  let _t0 = field name r  ; Δ{}
  let _t0 = showInt 917  ; Δ{} · makes String
  let _t1 = rtcall axion_str_len _t0  ; Δ{}
  let _t1 = rtcall axion_str_len _t0  ; Δ{}
  let _t1 = rtcall axion_strcat "a" "b"  ; Δ{_t0} · makes String
  let _t10 = call rename v0 ""  ; Δ{m v0} · makes Rec
  let _t11 = call recLen$own0 _t10  ; Δ{_t10 m v0} · moves{_t10}
  let _t12 = call rename v0 "x"  ; Δ{m v0} · makes Rec
  let _t13 = call rename$own0 _t12 "yz"  ; Δ{_t12 m v0} · moves{_t12} · makes Rec
  let _t14 = call recLen$own0 _t13  ; Δ{_t13 m v0} · moves{_t13}
  let _t15 = + _t11 _t14  ; Δ{m v0}
  let _t16 = call recLen$own0 v0  ; Δ{m v0} · moves{v0}
  let _t17 = + _t15 _t16  ; Δ{m}
  let _t18 = call renameFirst$own0 m  ; Δ{m} · moves{m} · makes Rec
  let _t19 = call recLen$own0 _t18  ; Δ{_t18} · moves{_t18}
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$String
  let _t2 = field items r  ; Δ{}
  let _t2 = field items r  ; Δ{}
  let _t3 = call length _t2  ; Δ{}
  let _t3 = call length _t2  ; Δ{}
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$String
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = con Cons "s0" _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$String
  let _t5 = field note r  ; Δ{}
  let _t5 = field note r  ; Δ{}
  let _t5 = showInt 4  ; Δ{_t0 _t4} · makes String
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = showInt 7  ; Δ{v0} · makes String
  let _t7 = con Nil  ; Δ{_t6 v0} · makes List$String
  let _t8 = con Cons _t6 _t7  ; Δ{_t6 _t7 v0} · moves{_t6 _t7} · makes List$String
  let _t9 = record Rec { name = "m" items = _t8 note = ""}  ; Δ{_t8 v0} · moves{_t8} · makes Rec
  let m = con Just _t9  ; Δ{_t9 v0} · moves{_t9} · makes Maybe$Rec
  let v0 = record Rec { name = _t0 items = _t4 note = _t5}  ; Δ{_t0 _t4 _t5} · moves{_t0 _t4 _t5} · makes Rec
  ret + _t17 _t19  ; Δ{}
  ret + _t4 _t6  ; Δ{}
  ret + _t4 _t6  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$String _dd1  ; Δ{}
  ret case m of
  ret case m of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update r { name = n note = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Rec _p  =
axion_drop_Rec _p  =
length xs  =
main  =
recLen r  =
recLen$own0 r  =
rename r n  =
rename$own0 r n  =
renameFirst m  =
renameFirst$own0 m  =

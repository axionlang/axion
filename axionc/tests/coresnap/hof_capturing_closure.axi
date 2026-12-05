










        drop y : Integer
        let _t1 = call filter$$hoflamcap0 _cap0 ys  ; Δ{y ys} · moves{ys} · makes List$Integer
        ret call filter$$hoflamcap0 _cap0 ys  ; Δ{ys} · moves{ys} · makes List$Integer
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$Integer
      drop xs
      drop xs
      else
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{y ys}
      let _t0 = call length ys  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Integer
      ret if _t0 then
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_bignum_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Integer _dd1  ; Δ{}
  ; Δ{y ys}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Integer
  drop _t1 : List$Integer
  drop _t1 : List$Integer
  drop x : List$Integer
  else
  else
  let $aliascopy0 = call axion_copy_List$Integer x  ; Δ{} · makes List$Integer
  let $aliascopy0 = call axion_copy_List$Integer x  ; Δ{} · makes List$Integer
  let _d1000000 = call keepAbove$own1 _t0 _t7  ; Δ{_t0 _t7} · moves{_t7}
  let _d1000000 = call length _t1  ; Δ{_t1}
  let _d1000000 = call length _t1  ; Δ{_t1}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = call copy~$List$Integer xs  ; Δ{} · makes List$Integer
  let _t0 = call copy~$List$Integer$own0 xs  ; Δ{} · makes List$Integer
  let _t0 = rtcall axion_bignum_from_i64 2  ; Δ{} · makes Integer
  let _t1 = call filter$$hoflamcap0 n _t0  ; Δ{_t0} · moves{_t0} · makes List$Integer
  let _t1 = call filter$$hoflamcap0 n _t0  ; Δ{_t0} · moves{_t0} · makes List$Integer
  let _t1 = rtcall axion_bignum_from_i64 1  ; Δ{_t0} · makes Integer
  let _t2 = rtcall axion_bignum_from_i64 5  ; Δ{_t0 _t1} · makes Integer
  let _t3 = rtcall axion_bignum_from_i64 9  ; Δ{_t0 _t1 _t2} · makes Integer
  let _t4 = con Nil  ; Δ{_t0 _t1 _t2 _t3} · makes List$Integer
  let _t5 = con Cons _t3 _t4  ; Δ{_t0 _t1 _t2 _t3 _t4} · moves{_t3 _t4} · makes List$Integer
  let _t6 = con Cons _t2 _t5  ; Δ{_t0 _t1 _t2 _t5} · moves{_t2 _t5} · makes List$Integer
  let _t7 = con Cons _t1 _t6  ; Δ{_t0 _t1 _t6} · moves{_t1 _t6} · makes List$Integer
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_gt x n  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Integer _p  =
copy~$List$Integer x  =
copy~$List$Integer$own0 x  =
filter$$hoflamcap0 _cap0 xs  =
hoflamcap0 n x  =
keepAbove n xs  =
keepAbove$own1 n xs  =
length xs  =
main  =

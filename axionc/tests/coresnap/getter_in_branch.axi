

















                      drop r : R
                      let _d1000000 = putStrLn _t40  ; Δ{r}
                      let _t40 = call getName r  ; Δ{r}
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t33 : Integer
                  drop _t34 : String
                  drop _t36 : Integer
                  drop _t37 : String
                  drop _t38 : String
                  drop n : Holder
                  let _t30 = con Box "n"  ; Δ{r} · makes Box
                  let _t31 = rtcall axion_bignum_from_i64 42  ; Δ{_t30 r} · makes Integer
                  let _t32 = 1  ; Δ{n r}
                  let _t33 = call numOr _t32 n  ; Δ{n r} · makes Integer
                  let _t34 = rtcall axion_bignum_to_string _t33  ; Δ{_t33 n r} · makes String
                  let _t35 = 0  ; Δ{_t34 n r}
                  let _t36 = call numOr _t35 n  ; Δ{_t34 n r} · makes Integer
                  let _t37 = rtcall axion_bignum_to_string _t36  ; Δ{_t34 _t36 r} · makes String
                  let _t38 = rtcall axion_strcat _t34 _t37  ; Δ{_t34 _t37 r} · makes String
                  let _t39 = putStrLn _t38  ; Δ{_t38 r}
                  let n = con Holder _t30 _t31  ; Δ{_t30 _t31 r} · moves{_t30 _t31} · makes Holder
                  ret case _t39 of
                _ ->
              drop _t23 : Box
              drop _t26 : Box
              drop _t28 : String
              drop h : Holder
              drop h2 : Holder
              let _t22 = 1  ; Δ{h h2 r}
              let _t23 = call boxOr _t22 h  ; Δ{h h2 r} · makes Box
              let _t24 = call unbox _t23  ; Δ{_t23 h2 r}
              let _t25 = 0  ; Δ{_t23 h2 r}
              let _t26 = call boxOr _t25 h2  ; Δ{_t23 h2 r} · makes Box
              let _t27 = call unbox _t26  ; Δ{_t23 _t26 r}
              let _t28 = rtcall axion_strcat _t24 _t27  ; Δ{_t23 _t26 r} · makes String
              let _t29 = putStrLn _t28  ; Δ{_t28 r}
              ret case _t29 of
            _ ->
          drop _t16 : String
          drop _t17 : String
          drop _t18 : String
          drop _t19 : String
          drop _t20 : String
          let _t16 = call caseName 0 r  ; Δ{h h2 r} · makes String
          let _t17 = call caseName 1 r  ; Δ{_t16 h h2 r} · makes String
          let _t18 = call caseName 2 r  ; Δ{_t16 _t17 h h2 r} · makes String
          let _t19 = rtcall axion_strcat _t17 _t18  ; Δ{_t16 _t17 _t18 h h2 r} · makes String
          let _t20 = rtcall axion_strcat _t16 _t19  ; Δ{_t16 _t19 h h2 r} · makes String
          let _t21 = putStrLn _t20  ; Δ{_t20 h h2 r}
          ret case _t21 of
        _ ->
      drop _t11 : String
      drop _t13 : String
      drop _t14 : String
      let $fieldcopy0 = rtcall axion_strcat $fieldget0 ""  ; Δ{} · makes String
      let $fieldget0 = call getName r  ; Δ{}
      let _t0 = call getName r  ; Δ{}
      let _t10 = 1  ; Δ{h h2 r}
      let _t11 = call pickVia _t10 r  ; Δ{h h2 r} · makes String
      let _t12 = 0  ; Δ{_t11 h h2 r}
      let _t13 = call pickVia _t12 r  ; Δ{_t11 h h2 r} · makes String
      let _t14 = rtcall axion_strcat _t11 _t13  ; Δ{_t11 _t13 h h2 r} · makes String
      let _t15 = putStrLn _t14  ; Δ{_t14 h h2 r}
      ret "one"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret a  ; Δ{}
      ret b  ; Δ{}
      ret case _t15 of
      ret n  ; Δ{}
      ret rtcall axion_strcat _t0 "!"  ; Δ{} · makes String
      ret s  ; Δ{}
    0 ->
    1 ->
    Box s ->
    Holder _ n ->
    Holder b _ ->
    R a _ ->
    _ ->
    _ ->
    drop h : Holder
    drop h : Holder
    drop h : Holder
    drop h : Holder
    let $fieldcopy0 = call axion_copy_Box $fieldget0  ; Δ{} · makes Box
    let $fieldcopy0 = call axion_copy_Box $fieldget0  ; Δ{} · makes Box
    let $fieldcopy0 = rtcall axion_bignum_copy $fieldget0  ; Δ{} · makes Integer
    let $fieldcopy0 = rtcall axion_bignum_copy $fieldget0  ; Δ{} · makes Integer
    let $fieldcopy0 = rtcall axion_strcat $fieldget0 ""  ; Δ{} · makes String
    let $fieldcopy0 = rtcall axion_strcat $fieldget0 ""  ; Δ{} · makes String
    let $fieldget0 = call boxOf h  ; Δ{}
    let $fieldget0 = call boxOf h  ; Δ{}
    let $fieldget0 = call getName r  ; Δ{}
    let $fieldget0 = call nm r  ; Δ{}
    let $fieldget0 = call numOf h  ; Δ{}
    let $fieldget0 = call numOf h  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "x"  ; Δ{}
    ret "y"  ; Δ{}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret con Box "fresh"  ; Δ{} · makes Box
    ret con Box "fresh"  ; Δ{} · makes Box
    ret rtcall axion_bignum_from_i64 7  ; Δ{} · makes Integer
    ret rtcall axion_bignum_from_i64 7  ; Δ{} · makes Integer
  ; Δ{h h2 r}
  ; Δ{h h2 r}
  ; Δ{h h2 r}
  ; Δ{r}
  ; Δ{r}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t5 : String
  drop _t7 : String
  drop _t8 : String
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = rtcall axion_bignum_free _dd1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Box "inner"  ; Δ{r} · makes Box
  let _t1 = rtcall axion_bignum_from_i64 42  ; Δ{_t0 r} · makes Integer
  let _t2 = con Box "other"  ; Δ{h r} · makes Box
  let _t3 = rtcall axion_bignum_from_i64 5  ; Δ{_t2 h r} · makes Integer
  let _t4 = 1  ; Δ{h h2 r}
  let _t5 = call pick _t4 r  ; Δ{h h2 r} · makes String
  let _t6 = 0  ; Δ{_t5 h h2 r}
  let _t7 = call pick _t6 r  ; Δ{_t5 h h2 r} · makes String
  let _t8 = rtcall axion_strcat _t5 _t7  ; Δ{_t5 _t7 h h2 r} · makes String
  let _t9 = putStrLn _t8  ; Δ{_t8 h h2 r}
  let h = con Holder _t0 _t1  ; Δ{_t0 _t1 r} · moves{_t0 _t1} · makes Holder
  let h2 = con Holder _t2 _t3  ; Δ{_t2 _t3 h r} · moves{_t2 _t3} · makes Holder
  let r = con R "abc" 1  ; Δ{} · makes R
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_drop_Box _dd0  ; Δ{}
  ret call getName r  ; Δ{}
  ret case _t9 of
  ret case b of
  ret case h of
  ret case h of
  ret case k of
  ret case r of
  ret if _dd1 then
  ret if b then
  ret if b then
  ret if b then
  ret if b then
  ret if b then
  ret if b then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_Holder _p  =
axion_drop_List _p  =
axion_drop_R _p  =
boxOf h  =
boxOr b h  =
boxOr$own1 b h  =
caseName k r  =
getName r  =
main  =
nm r  =
numOf h  =
numOr b h  =
numOr$own1 b h  =
pick b r  =
pickVia b r  =
unbox b  =

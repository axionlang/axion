

















              drop _t14 : String
              let _d1000000 = putStrLn _t14  ; Δ{_t14}
              let _t11 = call handed 3  ; Δ{}
              let _t12 = call handed 0  ; Δ{}
              let _t13 = + _t11 _t12  ; Δ{}
              let _t14 = call show$Int _t13  ; Δ{} · makes String
              ret _d1000000  ; Δ{}
            _ ->
          drop _t4 : List$Int
          drop _t4 : List$Int
          drop _t9 : String
          drop _t9 : String
          drop g : Got skip{1 2}
          drop g : Got skip{1 2}
          let _d1000000 = rtcall axion_strcat _t9 "!"  ; Δ{g g2} · makes String
          let _d1000001 = field name g  ; Δ{g g2}
          let _t10 = putStrLn _t9  ; Δ{_t9}
          let _t4 = call counted 3  ; Δ{}
          let _t5 = call counted 1  ; Δ{}
          let _t6 = + _t4 _t5  ; Δ{}
          let _t7 = call counted 0  ; Δ{}
          let _t8 = + _t6 _t7  ; Δ{}
          let _t9 = call show$Int _t8  ; Δ{} · makes String
          let _t9 = field name g  ; Δ{g g2}
          ret _d1000000  ; Δ{_d1000000 g g2} · moves{_d1000000}
          ret _d1000001  ; Δ{g g2}
          ret case _t10 of
        Just _ ->
        Nothing ->
        _ ->
        drop g : Got
        let _t5 = call sink g  ; Δ{g} · moves{g} · makes Got
        ret call keep$own0 _t5  ; Δ{_t5} · moves{_t5}
        ret k  ; Δ{}
      drop _t2 : String
      drop _t6 : String
      drop g : Got
      drop g : Got skip{2}
      else
      let _rcl2000001 = rtcall axion_str_len _t6  ; Δ{g}
      let _t0 = call length ys  ; Δ{}
      let _t2 = call tagged 0  ; Δ{} · makes String
      let _t3 = putStrLn _t2  ; Δ{_t2}
      let _t4 = > k 2  ; Δ{g}
      let _t4 = call sink g  ; Δ{g} · moves{g} · makes Got
      let _t6 = field name g  ; Δ{g}
      let _t8 = field found g  ; Δ{g g2}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _rcl2000001  ; Δ{g}
      ret call keep$own0 _t4  ; Δ{_t4} · moves{_t4}
      ret case _t3 of
      ret case _t8 of
      ret if _t4 then
    Cons y ys ->
    Just _ ->
    Just k ->
    Nil ->
    Nothing ->
    Nothing ->
    _ ->
    _ ->
    drop pend : List$Int
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nothing  ; Δ{} · makes Maybe$Int
    let _t2 = con Just n  ; Δ{} · makes Maybe$Int
    let _t3 = con Nil  ; Δ{_t2} · makes List$Int
    let _t4 = con Cons n _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
    let _t5 = rtcall axion_strcat "n" "x"  ; Δ{_t2 _t4} · makes String
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret con Got _t1 pend "e"  ; Δ{_t1} · moves{_t1} · makes Got
    ret con Got _t2 _t4 _t5  ; Δ{_t2 _t4 _t5} · moves{_t2 _t4 _t5} · makes Got
  ; Δ{g g2}
  ; Δ{g g2}
  ; Δ{g}
  ; Δ{g}
  ; Δ{g}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : String
  drop _t6 : String
  drop g : Got
  drop g2 : Got skip{1}
  else
  else
  else
  else
  let _d1000000 = call length _t0  ; Δ{}
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_Maybe$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_Maybe$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call tagged 3  ; Δ{} · makes String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field left g  ; Δ{}
  let _t0 = field left g  ; Δ{}
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = putStrLn _t0  ; Δ{_t0}
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = field found g  ; Δ{g}
  let _t3 = field found g  ; Δ{g}
  let _t3 = field left g  ; Δ{g}
  let _t4 = field left g2  ; Δ{g g2}
  let _t5 = call length _t4  ; Δ{g g2}
  let _t6 = call show$Int _t5  ; Δ{g g2} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6 g g2}
  let g = call got _t2 n  ; Δ{_t2} · moves{_t2} · makes Got
  let g = call got _t2 n  ; Δ{_t2} · moves{_t2} · makes Got
  let g = call got _t2 n  ; Δ{_t2} · moves{_t2} · makes Got
  let g2 = call got _t3 0  ; Δ{g} · makes Got
  ret _d1000000  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_Maybe$Int _dd0  ; Δ{}
  ret call axion_drop_Maybe$Int _dd0  ; Δ{}
  ret call length _t0  ; Δ{}
  ret case _t1 of
  ret case _t3 of
  ret case _t3 of
  ret case _t7 of
  ret case xs of
  ret g  ; Δ{}
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Got _p  =
axion_drop_Got_skip_1 _p  =
axion_drop_Got_skip_1_2 _p  =
axion_drop_Got_skip_2 _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_Maybe$Int _p  =
counted n  =
got pend n  =
handed n  =
keep g  =
keep$own0 g  =
length xs  =
main  =
show$Int x  =
sink g  =
tagged n  =

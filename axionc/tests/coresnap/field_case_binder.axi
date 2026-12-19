














                  drop _t14 : String
                  drop _t15 : List$Int
                  drop _t21 : Clip
                  drop _t23 : String
                  drop _t24 : String
                  drop _t25 : String
                  drop _t3 : String
                  drop _t31 : String
                  drop _t33 : String
                  drop _t34 : String
                  drop _t35 : String
                  drop _t36 : String
                  drop _t37 : String
                  drop f : D
                  drop q : Req
                  let _d1000000 = putStrLn _t37  ; Δ{_t37 d e p}
                  let _d1000001 = putStrLn _t25  ; Δ{_t25 d e p q}
                  let _t22 = call length ys  ; Δ{d e p q}
                  let _t23 = showInt _t22  ; Δ{d e p q} · makes String
                  let _t24 = rtcall axion_strcat " " _t23  ; Δ{_t23 d e p q} · makes String
                  let _t25 = rtcall axion_strcat s$1 _t24  ; Δ{_t24 d e p q} · makes String
                  let _t27 = con Nil  ; Δ{d e p q} · makes List$Int
                  let _t28 = con D "x" 0 _t27  ; Δ{_t27 d e p q} · moves{_t27} · makes D
                  let _t29 = field tm f  ; Δ{d e f p q}
                  let _t30 = field n f  ; Δ{d e f p q}
                  let _t31 = showInt _t30  ; Δ{d e f p q} · makes String
                  let _t32 = field who q  ; Δ{_t31 d e f p q}
                  let _t33 = showInt _t32  ; Δ{_t31 d e f p} · makes String
                  let _t34 = rtcall axion_strcat " " _t33  ; Δ{_t31 _t33 d e f p} · makes String
                  let _t35 = rtcall axion_strcat _t31 _t34  ; Δ{_t31 _t34 d e f p} · makes String
                  let _t36 = rtcall axion_strcat " " _t35  ; Δ{_t35 d e f p} · makes String
                  let _t37 = rtcall axion_strcat _t29 _t36  ; Δ{_t36 d e f p} · makes String
                  let f = call step2 q _t28  ; Δ{_t28 d e p q} · moves{_t28} · makes D
                  ret _d1000000  ; Δ{d e p}
                  ret _d1000001  ; Δ{d e p q}
                  ret putStrLn "-"  ; Δ{d e p q}
                Pair s$1 ys ->
                _ ->
                _ ->
              drop p : Req skip{1}
              let _t21 = field clip p  ; Δ{d e p q}
              let _t26 = case _t21 of
              ret case _t26 of
            _ ->
          drop _t17 : String
          drop _t18 : String
          drop _t19 : String
          drop e : D skip{0 2}
          let _t10 = con Pair "pair" _t9  ; Δ{_t9 d q} · moves{_t9} · makes Clip
          let _t11 = con Nil  ; Δ{d p q} · makes List$Int
          let _t12 = con Cons 1 _t11  ; Δ{_t11 d p q} · moves{_t11} · makes List$Int
          let _t13 = con D "" 2 _t12  ; Δ{_t12 d p q} · moves{_t12} · makes D
          let _t14 = field tm e  ; Δ{d e p q}
          let _t15 = field xs e  ; Δ{d e p q}
          let _t16 = call sum _t15  ; Δ{d e p q}
          let _t17 = showInt _t16  ; Δ{d e p q} · makes String
          let _t18 = rtcall axion_strcat " " _t17  ; Δ{_t17 d e p q} · makes String
          let _t19 = rtcall axion_strcat _t14 _t18  ; Δ{_t18 d e p q} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19 d e p q}
          let _t7 = con Nil  ; Δ{d q} · makes List$Int
          let _t8 = con Cons 5 _t7  ; Δ{_t7 d q} · moves{_t7} · makes List$Int
          let _t9 = con Cons 4 _t8  ; Δ{_t8 d q} · moves{_t8} · makes List$Int
          let e = call step p _t13  ; Δ{_t13 d p q} · moves{_t13} · makes D
          let p = con Req 2 _t10  ; Δ{_t10 d q} · moves{_t10} · makes Req
          ret case _t20 of
          ret putStrLn "-"  ; Δ{d q}
          ret putStrLn s  ; Δ{d q}
        Accept s ->
        _ ->
        _ ->
        let _dd0 = loadraw _p+8  ; Δ{}
        let _dd1 = loadraw _p+16  ; Δ{}
        let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        ret 0  ; Δ{}
        ret call axion_drop_List$Int _dd1  ; Δ{}
      drop d : D
      drop d : D
      else
      let $borrowcopy0 = rtcall axion_strcat mime ""  ; Δ{_t1} · makes String
      let $borrowcopy0 = rtcall axion_strcat mime ""  ; Δ{} · makes String
      let $borrowcopy1 = rtcall axion_strcat s ""  ; Δ{} · makes String
      let $borrowcopy2 = call axion_copy_List$Int ys  ; Δ{$borrowcopy1} · makes List$Int
      let _dd3 = == _tag 2  ; Δ{}
      let _dd4 = loadraw _p+8  ; Δ{}
      let _dd5 = rtcall axion_str_drop _dd4  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _rcl2000002 = update d { tm = $borrowcopy1 xs = $borrowcopy2}  ; Δ{$borrowcopy1 $borrowcopy2} · moves{$borrowcopy1 $borrowcopy2} · makes heap
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = field who q  ; Δ{}
      let _t1 = con Nil  ; Δ{} · makes List$Int
      let _t5 = field clip q  ; Δ{d q}
      let _t6 = case _t5 of
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _rcl2000002  ; Δ{_rcl2000002} · moves{_rcl2000002}
      ret call accepted$own1 $borrowcopy0 d  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes D
      ret case _t6 of
      ret con D $borrowcopy0 _t0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes D
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret if _dd3 then
    Accept mime ->
    Accept mime ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Other ->
    Pair s ys ->
    _ ->
    _ ->
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd6 = == _tag 0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret if _dd6 then
  ; Δ{d e p q}
  ; Δ{d e p q}
  ; Δ{d e p q}
  ; Δ{d q}
  ; Δ{d q}
  ; Δ{d q}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop d : D skip{0}
  drop d : D skip{1}
  else
  else
  else
  let $updfield1 = field xs d  ; Δ{}
  let $updfield1 = field xs d  ; Δ{}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let _d1000000 = update d { tm = s xs = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd7 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Accept "text/plain"  ; Δ{} · makes Clip
  let _t0 = field clip q  ; Δ{}
  let _t1 = con Nil  ; Δ{q} · makes List$Int
  let _t2 = con D "" 1 _t1  ; Δ{_t1 q} · moves{_t1} · makes D
  let _t3 = field tm d  ; Δ{d q}
  let _t4 = putStrLn _t3  ; Δ{d q}
  let c = field clip q  ; Δ{}
  let d = call step q _t2  ; Δ{_t2 q} · moves{_t2} · makes D
  let q = con Req 1 _t0  ; Δ{_t0} · moves{_t0} · makes Req
  ret _d1000000  ; Δ{_d1000000 d} · moves{_d1000000}
  ret call axion_drop_Clip _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret case _t0 of
  ret case _t4 of
  ret case c of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd7 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update d { tm = s xs = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
accepted s d  =
accepted$own1 s d  =
axion_drop_Array _p  =
axion_drop_Clip _p  =
axion_drop_D _p  =
axion_drop_D_skip_0 _p  =
axion_drop_D_skip_1 _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_Req _p  =
length xs  =
main  =
step q d  =
step2 q d  =
sum xs  =

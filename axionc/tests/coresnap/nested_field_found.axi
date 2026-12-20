



















































                  ret call closeAll rest  ; Δ{rest} · moves{rest}
                  ret putStrLn "ok"  ; Δ{}
                _ ->
                _ ->
              drop _t10
              drop _t10
              drop c : C
              drop c : C skip{4}
              drop p
              let _t1 = call dropPools ps  ; Δ{ps rest} · moves{ps}
              let _t11 = con Nil  ; Δ{c} · makes List$Int
              let _t12 = field pools c  ; Δ{c f}
              let _t35 = call closeAll cs  ; Δ{cs} · moves{cs}
              ret call dropPools rest  ; Δ{rest} · moves{rest}
              ret call frameFrom$own1_2 i f _t12 vs  ; Δ{c f} · moves{f} · makes D
              ret case _t1 of
              ret case _t35 of
              ret con D vs _t11 0  ; Δ{_t11} · moves{_t11} · makes D
            Just f ->
            Nothing ->
            _ ->
            _ ->
            _ ->
          drop _d1000000 : List$Int
          drop _d1000001 : St
          drop _t33 : String
          drop _t5
          drop _t5
          drop c
          drop c : C
          drop x : Surf
          let _d1000000 = loadraw c+24  ; Δ{c ps rest}
          let _d1000001 = loadraw c+16  ; Δ{c ps rest}
          let _t0 = rtcall ax_map_unmap m  ; Δ{p rest}
          let _t0 = rtcall ax_net_close s  ; Δ{ps rest}
          let _t10 = call bufOf _t7 _t9  ; Δ{c} · makes Maybe$Buf
          let _t30 = con Nil  ; Δ{cs} · makes List$Int
          let _t31 = con Cons 0 _t30  ; Δ{_t30 cs} · moves{_t30} · makes List$Int
          let _t32 = call made2 1 cs _t31  ; Δ{_t31 cs} · moves{_t31} · makes List$Int
          let _t33 = call show$List$Int$own0 _t32  ; Δ{_t32 cs} · moves{_t32} · makes String
          let _t34 = putStrLn _t33  ; Δ{_t33 cs}
          let _t6 = con Nil  ; Δ{c} · makes List$Int
          let _t7 = field current x  ; Δ{c x}
          let _t8 = field cst c  ; Δ{c}
          let _t9 = field bufs _t8  ; Δ{c}
          ret case _t0 of
          ret case _t0 of
          ret case _t10 of
          ret case _t34 of
          ret con D vs _t6 0  ; Δ{_t6} · moves{_t6} · makes D
        C s _ _ _ ps ->
        Just x ->
        Nothing ->
        Pool _ m ->
        _ ->
        let $borrowcopy0 = call axion_copy_Buf y  ; Δ{} · makes Buf
        let $borrowcopy0 = call axion_copy_C y  ; Δ{} · makes C
        let $borrowcopy0 = call axion_copy_C y  ; Δ{} · makes C
        let $borrowcopy0 = call axion_copy_Surf y  ; Δ{} · makes Surf
        ret call find$$hoflamcap0 _cap0 ys  ; Δ{} · makes Maybe$Surf
        ret call find$$hoflamcap1 _cap0 ys  ; Δ{} · makes Maybe$Buf
        ret call find$$hoflamcap2 _cap0 ys  ; Δ{} · makes Maybe$C
        ret call find$$hoflamcap3 _cap0 ys  ; Δ{} · makes Maybe$C
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$Buf
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$C
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$C
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$Surf
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t26 : D
      drop _t28 : String
      drop _t6 : St skip{1}
      drop _t7 : List$Buf
      drop c : C skip{2}
      drop cs
      drop cs : List$C
      drop ps
      drop ps : List$Pool
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      else
      else
      else
      else
      let $embedfield0 = field pending c  ; Δ{c}
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call hoflam10$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = call hoflam12 y  ; Δ{}
      let _t0 = call hoflam14 y  ; Δ{}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call hoflamcap1 _cap0 y  ; Δ{}
      let _t0 = call hoflamcap2 _cap0 y  ; Δ{}
      let _t0 = call hoflamcap3 _cap0 y  ; Δ{}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflam12 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam14 ys  ; Δ{} · makes List$Int
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = call append _t2 _t9  ; Δ{_t2 _t9 c} · moves{_t2 _t9} · makes List$Int
      let _t2 = call axion_copy_List$Int $embedfield0  ; Δ{c} · makes List$Int
      let _t2 = con Nil  ; Δ{} · makes List$Int
      let _t24 = con Nil  ; Δ{cs} · makes List$Int
      let _t25 = con Cons 0 _t24  ; Δ{_t24 cs} · moves{_t24} · makes List$Int
      let _t26 = call made 2 3 cs _t25  ; Δ{_t25 cs} · moves{_t25} · makes D
      let _t27 = call shown _t26  ; Δ{_t26 cs}
      let _t28 = call show$List$Int _t27  ; Δ{_t26 cs} · makes String
      let _t29 = putStrLn _t28  ; Δ{_t28 cs}
      let _t3 = field cst c  ; Δ{_t2 c}
      let _t3 = field cst c  ; Δ{c}
      let _t4 = field surfs _t3  ; Δ{_t2 c}
      let _t4 = field surfs _t3  ; Δ{c}
      let _t5 = call map$$hoflam12 _t4  ; Δ{_t2 c} · makes List$Int
      let _t5 = call surfOf sf _t4  ; Δ{c} · makes Maybe$Surf
      let _t6 = field cst c  ; Δ{_t2 _t5 c}
      let _t7 = field bufs _t6  ; Δ{_t2 _t5 c}
      let _t8 = call map$$hoflam14 _t7  ; Δ{_t2 _t5 c} · makes List$Int
      let _t9 = call append _t5 _t8  ; Δ{_t2 _t5 _t8 c} · moves{_t5 _t8} · makes List$Int
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret a  ; Δ{}
      ret call append vs _t10  ; Δ{_t10 c} · moves{_t10} · makes List$Int
      ret case _t29 of
      ret case _t5 of
      ret case c of
      ret case p of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con D vs _t2 0  ; Δ{_t2} · moves{_t2} · makes D
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$Buf
      ret con Nothing  ; Δ{} · makes Maybe$C
      ret con Nothing  ; Δ{} · makes Maybe$C
      ret con Nothing  ; Δ{} · makes Maybe$Surf
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret vs  ; Δ{}
      ret ys  ; Δ{}
    Cons c rest ->
    Cons p rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    D a _ _ ->
    Just c ->
    Just c ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = call axion_drop_C _dd0  ; Δ{}
    let _dd2 = call axion_drop_Surf _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_C _dd0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Buf _dd1  ; Δ{}
    ret call axion_drop_List$C _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Pool _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$Surf _dd1  ; Δ{}
    ret call axion_drop_Surf _dd0  ; Δ{}
  ; Δ{_t10 c}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t5 c}
  ; Δ{c rest}
  ; Δ{cs}
  ; Δ{cs}
  ; Δ{cs}
  ; Δ{p rest}
  ; Δ{p rest}
  ; Δ{ps rest}
  ; Δ{rest}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t20 : D
  drop _t22 : String
  drop eta$1 : Pool
  drop f : Buf
  drop f : Buf
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = field poolId eta$1  ; Δ{}
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+24  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+32  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Surf _dd0  ; Δ{}
  let _dd2 = call axion_drop_St _dd0  ; Δ{}
  let _dd2 = loadraw _p+32  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd1  ; Δ{}
  let _dd4 = call axion_drop_St _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field bid b  ; Δ{}
  let _t0 = field bw f  ; Δ{}
  let _t0 = field bw f  ; Δ{}
  let _t0 = field bw f  ; Δ{}
  let _t0 = field bw f  ; Δ{}
  let _t0 = field cid c  ; Δ{}
  let _t0 = field cid c  ; Δ{}
  let _t0 = field sid s  ; Δ{}
  let _t1 = call find$$hoflamcap2 i cs  ; Δ{} · makes Maybe$C
  let _t1 = call find$$hoflamcap3 i cs  ; Δ{} · makes Maybe$C
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = con Cons 2 _t9  ; Δ{_t9 st} · moves{_t9} · makes List$Int
  let _t11 = rtcall ax_fd_memfd 64  ; Δ{_t10 st}
  let _t12 = rtcall ax_map_fd _t11 64  ; Δ{_t10 st}
  let _t13 = con Pool 7 _t12  ; Δ{_t10 st} · makes Pool
  let _t14 = con Nil  ; Δ{_t10 _t13 st} · makes List$Pool
  let _t15 = con Cons _t13 _t14  ; Δ{_t10 _t13 _t14 st} · moves{_t13 _t14} · makes List$Pool
  let _t16 = con C _t8 1 st _t10 _t15  ; Δ{_t10 _t15 st} · moves{_t10 _t15 st} · makes C
  let _t17 = con Nil  ; Δ{_t16} · makes List$C
  let _t18 = con Nil  ; Δ{cs} · makes List$Int
  let _t19 = con Cons 0 _t18  ; Δ{_t18 cs} · moves{_t18} · makes List$Int
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Surf 3 9 _t1  ; Δ{_t1} · moves{_t1} · makes Surf
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t20 = call made 1 3 cs _t19  ; Δ{_t19 cs} · moves{_t19} · makes D
  let _t21 = call shown _t20  ; Δ{_t20 cs}
  let _t22 = call show$List$Int _t21  ; Δ{_t20 cs} · makes String
  let _t23 = putStrLn _t22  ; Δ{_t22 cs}
  let _t3 = con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = con Nil  ; Δ{_t2} · makes List$Surf
  let _t4 = con Cons _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes List$Surf
  let _t5 = call map$$hoflam10 ps  ; Δ{_t3} · makes List$Int
  let _t5 = call map$$hoflam10 ps  ; Δ{_t3} · makes List$Int
  let _t5 = call map$$hoflam10$own0 ps  ; Δ{_t3} · makes List$Int
  let _t5 = call map$$hoflam10$own0 ps  ; Δ{_t3} · makes List$Int
  let _t5 = con Buf 9 640  ; Δ{_t4} · makes Buf
  let _t6 = call append _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$Int
  let _t6 = call append _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$Int
  let _t6 = call append _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$Int
  let _t6 = call append _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$Int
  let _t6 = con Nil  ; Δ{_t4 _t5} · makes List$Buf
  let _t7 = call append vs _t6  ; Δ{_t6} · moves{_t6} · makes List$Int
  let _t7 = call append vs _t6  ; Δ{_t6} · moves{_t6} · makes List$Int
  let _t7 = call append vs _t6  ; Δ{_t6} · moves{_t6} · makes List$Int
  let _t7 = call append vs _t6  ; Δ{_t6} · moves{_t6} · makes List$Int
  let _t7 = con Cons _t5 _t6  ; Δ{_t4 _t5 _t6} · moves{_t5 _t6} · makes List$Buf
  let _t8 = con Nil  ; Δ{_t7} · makes List$Int
  let _t8 = con Nil  ; Δ{_t7} · makes List$Int
  let _t8 = con Nil  ; Δ{_t7} · makes List$Int
  let _t8 = con Nil  ; Δ{_t7} · makes List$Int
  let _t8 = rtcall ax_unix_connect "/nonexistent"  ; Δ{st}
  let _t9 = con Nil  ; Δ{st} · makes List$Int
  let cs = con Cons _t16 _t17  ; Δ{_t16 _t17} · moves{_t16 _t17} · makes List$C
  let st = con St _t4 _t7 0  ; Δ{_t4 _t7} · moves{_t4 _t7} · makes St
  ret == _t0 i  ; Δ{}
  ret == _t0 i  ; Δ{}
  ret == _t0 i  ; Δ{}
  ret == _t0 i  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret call axion_drop_List$Buf _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Pool _dd1  ; Δ{}
  ret call axion_drop_List$Pool _dd2  ; Δ{}
  ret call axion_drop_List$Surf _dd0  ; Δ{}
  ret call find$$hoflamcap0 i ss  ; Δ{} · makes Maybe$Surf
  ret call find$$hoflamcap1 i bs  ; Δ{} · makes Maybe$Buf
  ret case _t1 of
  ret case _t1 of
  ret case _t23 of
  ret case cs of
  ret case d of
  ret case ps of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con D _t7 _t8 1  ; Δ{_t7 _t8} · moves{_t7 _t8} · makes D
  ret con D _t7 _t8 1  ; Δ{_t7 _t8} · moves{_t7 _t8} · makes D
  ret con D _t7 _t8 1  ; Δ{_t7 _t8} · moves{_t7 _t8} · makes D
  ret con D _t7 _t8 1  ; Δ{_t7 _t8} · moves{_t7 _t8} · makes D
  ret field bid eta$11  ; Δ{}
  ret field poolId eta$1  ; Δ{}
  ret field sid eta$6  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
append xs ys  =
axion_drop_Array _p  =
axion_drop_C _p  =
axion_drop_C_skip_2 _p  =
axion_drop_C_skip_4 _p  =
axion_drop_D _p  =
axion_drop_List _p  =
axion_drop_List$Buf _p  =
axion_drop_List$C _p  =
axion_drop_List$Int _p  =
axion_drop_List$Pool _p  =
axion_drop_List$String _p  =
axion_drop_List$Surf _p  =
axion_drop_Maybe$Buf _p  =
axion_drop_Maybe$C _p  =
axion_drop_Maybe$Surf _p  =
axion_drop_St _p  =
axion_drop_St_skip_1 _p  =
axion_drop_Surf _p  =
bufOf i bs  =
closeAll cs  =
dropPools ps  =
find$$hoflamcap0 _cap0 xs  =
find$$hoflamcap1 _cap0 xs  =
find$$hoflamcap2 _cap0 xs  =
find$$hoflamcap3 _cap0 xs  =
frameFrom i f ps vs  =
frameFrom$own1 i f ps vs  =
frameFrom$own1_2 i f ps vs  =
frameFrom$own2 i f ps vs  =
hoflam10 eta$1  =
hoflam10$own0 eta$1  =
hoflam12 eta$6  =
hoflam14 eta$11  =
hoflamcap0 i s  =
hoflamcap1 i b  =
hoflamcap2 i c  =
hoflamcap3 i c  =
made i sf cs vs  =
made2 i cs vs  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$$hoflam12 xs  =
map$$hoflam14 xs  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
shown d  =
surfOf i ss  =

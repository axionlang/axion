



































              drop _t12 : String
              drop r1 : Bin$Int
              drop r1 : Bin$Int
              drop r2$3 : Bin$Int
              drop r2$3 : Bin$Int
              let _d1000000 = putStrLn _t12  ; Δ{_t12}
              let _t11 = call rose  ; Δ{} · makes Rose$Int
              let _t12 = call show$Rose$Int$own0 _t11  ; Δ{_t11} · moves{_t11} · makes String
              ret 0  ; Δ{v1 v2$2}
              ret 0  ; Δ{v1}
              ret 0  ; Δ{v2$2}
              ret 0  ; Δ{}
              ret _d1000000  ; Δ{}
              ret call eq$Bin$Int r1 r2$3  ; Δ{}
              ret call eq$Bin$Int$own0 r1 r2$3  ; Δ{r1 v1} · moves{r1}
              ret call eq$Bin$Int$own0_1 r1 r2$3  ; Δ{r1 r2$3 v1 v2$2} · moves{r1 r2$3}
              ret call eq$Bin$Int$own1 r1 r2$3  ; Δ{r2$3 v2$2} · moves{r2$3}
            _ ->
            drop l1 : Bin$Int
            drop l1 : Bin$Int
            drop l2$1 : Bin$Int
            drop l2$1 : Bin$Int
            drop r1 : Bin$Int
            drop r1 : Bin$Int
            drop r2$3 : Bin$Int
            drop r2$3 : Bin$Int
            else
            else
            else
            else
            let _t1 = call eq$Bin$Int l1 l2$1  ; Δ{}
            let _t1 = call eq$Bin$Int$own0 l1 l2$1  ; Δ{l1 r1 v1} · moves{l1}
            let _t1 = call eq$Bin$Int$own0_1 l1 l2$1  ; Δ{l1 l2$1 r1 r2$3 v1 v2$2} · moves{l1 l2$1}
            let _t1 = call eq$Bin$Int$own1 l1 l2$1  ; Δ{l2$1 r2$3 v2$2} · moves{l2$1}
            ret 0  ; Δ{v1 v2$2}
            ret 0  ; Δ{v1}
            ret 0  ; Δ{v2$2}
            ret 0  ; Δ{}
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
          drop _t9 : String
          drop l1 : Bin$Int
          drop l1 : Bin$Int
          drop r1 : Bin$Int
          drop r1 : Bin$Int
          drop s : Bin$Int
          drop s : Bin$Int
          drop s : Bin$Int
          drop s : Bin$Int
          drop t
          drop t
          drop t : Bin$Int
          drop t : Bin$Int
          drop t : Bin$Int
          drop t : Bin$Int
          drop t : Bin$Int
          drop t : Bin$Int
          else
          else
          else
          else
          let _t0 = call eq$Int v1 v2$2  ; Δ{l1 l2$1 r1 r2$3 v1 v2$2}
          let _t0 = call eq$Int v1 v2$2  ; Δ{l1 r1 v1}
          let _t0 = call eq$Int v1 v2$2  ; Δ{l2$1 r2$3 v2$2}
          let _t0 = call eq$Int v1 v2$2  ; Δ{}
          let _t10 = putStrLn _t9  ; Δ{_t9}
          let _t8 = call two  ; Δ{} · makes Two$Int$Bool
          let _t9 = call show$Two$Int$Bool$own0 _t8  ; Δ{_t8} · moves{_t8} · makes String
          ret 0  ; Δ{v1}
          ret 0  ; Δ{v1}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret case _t10 of
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
        Node l2 v2 r2 ->
        Node l2 v2 r2 ->
        Node l2 v2 r2 ->
        Node l2 v2 r2 ->
        Node l2$1 v2$2 r2$3 ->
        Node l2$1 v2$2 r2$3 ->
        Node l2$1 v2$2 r2$3 ->
        Node l2$1 v2$2 r2$3 ->
        Tip ->
        Tip ->
        Tip ->
        Tip ->
        Tip ->
        Tip ->
        Tip ->
        Tip ->
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t6 : String
      drop r
      drop s
      drop s
      drop t
      drop t
      drop t
      drop t
      drop xs
      drop xs
      let _d1000000 = rtcall axion_strcat "L" _t0  ; Δ{_t0} · makes String
      let _d1000000 = rtcall axion_strcat "L" _t0  ; Δ{_t0} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t5 ")"  ; Δ{_t5} · makes String
      let _d1000000 = rtcall axion_strcat _t5 ")"  ; Δ{_t5} · makes String
      let _d1000001 = rtcall axion_strcat _t1 _t5  ; Δ{_t1 _t5 v} · makes String
      let _d1000001 = rtcall axion_strcat _t1 _t5  ; Δ{_t1 _t5} · makes String
      let _t0 = call show$Bin$Int l  ; Δ{} · makes String
      let _t0 = call show$Bin$Int$own0 l  ; Δ{l r v} · moves{l} · makes String
      let _t0 = call show$Rose$Int y  ; Δ{} · makes String
      let _t0 = call show$Rose$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call showArg$Int x  ; Δ{kids x} · moves{x} · makes String
      let _t0 = call showArg$Int x  ; Δ{x} · moves{x} · makes String
      let _t0 = call showArg$Int x  ; Δ{} · makes String
      let _t0 = call showArg$Int x  ; Δ{} · makes String
      let _t1 = call show$List$Rose$Int kids  ; Δ{_t0} · makes String
      let _t1 = call show$List$Rose$Int$own0 kids  ; Δ{_t0 kids} · moves{kids} · makes String
      let _t1 = call showArg$Two$Int$Bool l  ; Δ{} · makes String
      let _t1 = call showArg$Two$Int$Bool$own0 l  ; Δ{l r v} · moves{l} · makes String
      let _t1 = call showListItems$Rose$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Rose$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = rtcall axion_strcat "(" _t0  ; Δ{_t0 r v} · makes String
      let _t1 = rtcall axion_strcat "(" _t0  ; Δ{_t0} · makes String
      let _t2 = call showArg$Bool v  ; Δ{_t1 r v} · makes String
      let _t2 = call showArg$Bool v  ; Δ{_t1} · makes String
      let _t2 = call showArg$Int v  ; Δ{_t1 r v} · moves{v} · makes String
      let _t2 = call showArg$Int v  ; Δ{_t1} · makes String
      let _t3 = call bin  ; Δ{} · makes Bin$Int
      let _t3 = call show$Bin$Int r  ; Δ{_t1 _t2} · makes String
      let _t3 = call show$Bin$Int$own0 r  ; Δ{_t1 _t2 r} · moves{r} · makes String
      let _t3 = rtcall axion_strcat "-" _t2  ; Δ{_t1 _t2 r v} · makes String
      let _t3 = rtcall axion_strcat "-" _t2  ; Δ{_t1 _t2} · makes String
      let _t4 = call binEq  ; Δ{_t3} · makes Bin$Int
      let _t4 = call showArg$Two$Int$Bool r  ; Δ{_t1 _t3} · makes String
      let _t4 = call showArg$Two$Int$Bool$own0 r  ; Δ{_t1 _t3 r v} · moves{r} · makes String
      let _t4 = rtcall axion_strcat _t2 _t3  ; Δ{_t1 _t2 _t3} · makes String
      let _t4 = rtcall axion_strcat _t2 _t3  ; Δ{_t1 _t2 _t3} · makes String
      let _t5 = call eq$Bin$Int$own0_1 _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4}
      let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
      let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
      let _t5 = rtcall axion_strcat _t3 _t4  ; Δ{_t1 _t3 _t4 v} · makes String
      let _t5 = rtcall axion_strcat _t3 _t4  ; Δ{_t1 _t3 _t4} · makes String
      let _t6 = call show$Bool _t5  ; Δ{} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret "."  ; Δ{}
      ret "."  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000001  ; Δ{_d1000001 v} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret case _t7 of
      ret case t of
      ret case t of
      ret case t of
      ret case t of
      ret case t of
      ret case t of
      ret case t of
      ret case t of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    Cons y ys ->
    Cons y ys ->
    Fork l v r ->
    Fork l v r ->
    Leaf x ->
    Leaf x ->
    Nil ->
    Nil ->
    Node l v r ->
    Node l v r ->
    Node l1 v1 r1 ->
    Node l1 v1 r1 ->
    Node l1 v1 r1 ->
    Node l1 v1 r1 ->
    Rose x kids ->
    Rose x kids ->
    Tip ->
    Tip ->
    Tip ->
    Tip ->
    Tip ->
    Tip ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+16  ; Δ{}
    let _dd1 = loadraw _p+16  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Bin _dd0  ; Δ{}
    let _dd2 = call axion_drop_Bin$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_Rose$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_Two _dd0  ; Δ{}
    let _dd2 = call axion_drop_Two _dd0  ; Δ{}
    let _dd2 = call axion_drop_Two$Int$Bool _dd0  ; Δ{}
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
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "false"  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret "true"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_Bin _dd1  ; Δ{}
    ret call axion_drop_Bin$Int _dd1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Rose$Int _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_Two _dd1  ; Δ{}
    ret call axion_drop_Two _dd1  ; Δ{}
    ret call axion_drop_Two$Int$Bool _dd1  ; Δ{}
  ; Δ{l1 l2$1 r1 r2$3 v1 v2$2}
  ; Δ{l1 r1 v1}
  ; Δ{l1 r1 v1}
  ; Δ{l1 r1 v1}
  ; Δ{l2$1 r2$3 v2$2}
  ; Δ{r1 r2$3 v1 v2$2}
  ; Δ{r1 v1}
  ; Δ{r2$3 v2$2}
  ; Δ{s}
  ; Δ{s}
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
  ; Δ{}
  ; Δ{}
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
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
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = == _tag 1  ; Δ{}
  let _dd3 = == _tag 1  ; Δ{}
  let _dd3 = == _tag 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call bin  ; Δ{} · makes Bin$Int
  let _t0 = call showListItems$Rose$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Rose$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Leaf 1  ; Δ{} · makes Two$Int$Bool
  let _t0 = con Nil  ; Δ{} · makes List$Rose$Int
  let _t0 = con Tip  ; Δ{} · makes Bin$Int
  let _t0 = con Tip  ; Δ{} · makes Bin$Int
  let _t1 = 1  ; Δ{_t0}
  let _t1 = call show$Bin$Int$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = con Rose 2 _t0  ; Δ{_t0} · moves{_t0} · makes Rose$Int
  let _t1 = con Tip  ; Δ{_t0} · makes Bin$Int
  let _t1 = con Tip  ; Δ{_t0} · makes Bin$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Leaf 2  ; Δ{_t0} · makes Two$Int$Bool
  let _t2 = con Nil  ; Δ{_t1} · makes List$Rose$Int
  let _t2 = con Node _t0 1 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Bin$Int
  let _t2 = con Node _t0 1 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Bin$Int
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Rose 4 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes Rose$Int
  let _t3 = con Tip  ; Δ{_t2} · makes Bin$Int
  let _t3 = con Tip  ; Δ{_t2} · makes Bin$Int
  let _t4 = con Nil  ; Δ{_t1 _t3} · makes List$Rose$Int
  let _t4 = con Tip  ; Δ{_t2 _t3} · makes Bin$Int
  let _t4 = con Tip  ; Δ{_t2 _t3} · makes Bin$Int
  let _t5 = con Cons _t3 _t4  ; Δ{_t1 _t3 _t4} · moves{_t3 _t4} · makes List$Rose$Int
  let _t5 = con Node _t3 3 _t4  ; Δ{_t2 _t3 _t4} · moves{_t3 _t4} · makes Bin$Int
  let _t5 = con Node _t3 3 _t4  ; Δ{_t2 _t3 _t4} · moves{_t3 _t4} · makes Bin$Int
  let _t6 = con Rose 3 _t5  ; Δ{_t1 _t5} · moves{_t5} · makes Rose$Int
  let _t7 = con Nil  ; Δ{_t1 _t6} · makes List$Rose$Int
  let _t8 = con Cons _t6 _t7  ; Δ{_t1 _t6 _t7} · moves{_t6 _t7} · makes List$Rose$Int
  let _t9 = con Cons _t1 _t8  ; Δ{_t1 _t8} · moves{_t1 _t8} · makes List$Rose$Int
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List _dd0  ; Δ{}
  ret call axion_drop_List$Rose$Int _dd0  ; Δ{}
  ret call show$Two$Int$Bool t  ; Δ{} · makes String
  ret call show$Two$Int$Bool$own0 t  ; Δ{} · makes String
  ret case _t2 of
  ret case r of
  ret case r of
  ret case s of
  ret case s of
  ret case s of
  ret case s of
  ret case t of
  ret case t of
  ret case t of
  ret case t of
  ret case xs of
  ret case xs of
  ret con Fork _t0 _t1 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes Two$Int$Bool
  ret con Node _t2 2 _t5  ; Δ{_t2 _t5} · moves{_t2 _t5} · makes Bin$Int
  ret con Node _t2 2 _t5  ; Δ{_t2 _t5} · moves{_t2 _t5} · makes Bin$Int
  ret con Rose 1 _t9  ; Δ{_t9} · moves{_t9} · makes Rose$Int
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if x then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Bin _p  =
axion_drop_Bin$Int _p  =
axion_drop_List _p  =
axion_drop_List$Rose$Int _p  =
axion_drop_List$String _p  =
axion_drop_Rose _p  =
axion_drop_Rose$Int _p  =
axion_drop_Two _p  =
axion_drop_Two$Int _p  =
axion_drop_Two$Int$Bool _p  =
bin  =
binEq  =
eq$Bin$Int s t  =
eq$Bin$Int$own0 s t  =
eq$Bin$Int$own0_1 s t  =
eq$Bin$Int$own1 s t  =
eq$Int x y  =
main  =
rose  =
show$Bin$Int t  =
show$Bin$Int$own0 t  =
show$Bool x  =
show$List$Rose$Int xs  =
show$List$Rose$Int$own0 xs  =
show$Rose$Int r  =
show$Rose$Int$own0 r  =
show$Two$Int$Bool t  =
show$Two$Int$Bool$own0 t  =
showArg$Bool x  =
showArg$Int x  =
showArg$Two$Int$Bool t  =
showArg$Two$Int$Bool$own0 t  =
showListItems$Rose$Int xs  =
showListItems$Rose$Int$own0 xs  =
two  =

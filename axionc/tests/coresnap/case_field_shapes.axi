




















                    ret " free"  ; Δ{_t33 n r3}
                    ret " free"  ; Δ{n$1 r3}
                    ret " held"  ; Δ{_t33 n r3}
                    ret " held"  ; Δ{n$1 r3}
                  drop _t33 : String
                  drop _t37 : String
                  drop n$1 : String
                  drop sc
                  drop w2
                  else
                  else
                  let _d1000000 = rtcall axion_strcat n$1 _t46  ; Δ{n$1 r3} · makes String
                  let _d1000002 = rtcall axion_strcat " " _t37  ; Δ{_t37 n r3} · makes String
                  let _t33 = call show$Int k  ; Δ{g n r3} · makes String
                  let _t34 = con Sc k g  ; Δ{_t33 g n r3} · moves{g} · makes Sc
                  let _t35 = call held$own0 _t34  ; Δ{_t33 _t34 n r3} · moves{_t34}
                  let _t36 = if _t35 then
                  let _t37 = rtcall axion_strcat _t33 _t36  ; Δ{_t33 n r3} · makes String
                  let _t45 = call held$own0 sc$2  ; Δ{n$1 r3 sc$2} · moves{sc$2}
                  let _t46 = if _t45 then
                  ret _d1000000  ; Δ{_d1000000 r3} · moves{_d1000000}
                  ret _d1000002  ; Δ{_d1000002 n r3} · moves{_d1000002}
                Sc k g ->
                Wd n$1 sc$2 ->
              drop $nf2
              drop $nf2 : List$Int
              drop _d1000000 : List$Int
              drop _t13 : List$Act
              drop _t26 : String
              drop _t38 : String
              drop _t39 : String
              drop _t47 : String
              drop n : String
              drop w
              let _d1000000 = loadraw $nf2+8  ; Δ{$nf2 b c}
              let _d1000001 = rtcall axion_strcat n _t38  ; Δ{n r3} · makes String
              let _rcl2000006 = putStrLn _t47  ; Δ{r3}
              let _t38 = case sc of
              let _t41 = rtcall axion_strcat "w" "2"  ; Δ{r3} · makes String
              let _t42 = con Grab 2 "x"  ; Δ{_t41 r3} · makes Grab
              let _t43 = con Sc 5 _t42  ; Δ{_t41 _t42 r3} · moves{_t42} · makes Sc
              let _t44 = con Wd _t41 _t43  ; Δ{_t41 _t43 r3} · moves{_t41 _t43} · makes Wd
              let _t47 = case w2 of
              let w2 = call release 1 _t44  ; Δ{_t44 r3} · moves{_t44} · makes Wd
              ret _d1000001  ; Δ{_d1000001 r3} · moves{_d1000001}
              ret _rcl2000006  ; Δ{r3}
              ret con G b c c  ; Δ{b c} · moves{b c} · makes G
              ret con NoG  ; Δ{b} · makes G
            Cons c _ ->
            Wd n sc ->
            _ ->
            _ ->
            drop _rclw2000004 : Grab
            drop n : String
            drop sc
            let $borrowcopy0 = rtcall axion_strcat n ""  ; Δ{_t4} · makes String
            let _t3 = con NoGrab  ; Δ{} · makes Grab
            let _t4 = con Sc k _t3  ; Δ{_t3} · moves{_t3} · makes Sc
            ret con Wd $borrowcopy0 _t4  ; Δ{$borrowcopy0 _t4} · moves{$borrowcopy0 _t4} · makes Wd
          Sc k _rclw2000004 ->
          drop $nf1
          drop $nf1 : List$Int
          drop _t23
          drop _t23
          drop g : Grab
          drop g : Grab
          let _t24 = + b c  ; Δ{r3}
          let _t25 = + _t24 d  ; Δ{r3}
          let _t28 = rtcall axion_strcat "w" "1"  ; Δ{r3} · makes String
          let _t29 = rtcall axion_strcat "g" "rab"  ; Δ{_t28 r3} · makes String
          let _t30 = con Grab 1 _t29  ; Δ{_t28 _t29 r3} · moves{_t29} · makes Grab
          let _t31 = con Sc 4 _t30  ; Δ{_t28 _t30 r3} · moves{_t30} · makes Sc
          let _t32 = con Wd _t28 _t31  ; Δ{_t28 _t31 r3} · moves{_t28 _t31} · makes Wd
          let _t39 = case w of
          let _t40 = putStrLn _t39  ; Δ{r3}
          let w = call release 0 _t32  ; Δ{_t32 r3} · moves{_t32} · makes Wd
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret call show$Int _t25  ; Δ{r3} · makes String
          ret case $nf2 of
          ret case _t40 of
          ret con NoG  ; Δ{} · makes G
          ret rtcall axion_strcat "-" ""  ; Δ{r3} · makes String
        Cons b $nf2 ->
        G b c d ->
        NoG ->
        NoGrab ->
        NoGrab ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop w
        ret case sc of
      Wd n sc ->
      drop _t0
      drop _t0 : List$Int
      drop a
      drop r1 : tuple2$Int$List$Act
      drop r2 : tuple2$Int$List$Act
      drop r3 : tuple2$Int$List$Act skip{1}
      drop s
      let $fieldcopy0 = rtcall axion_strcat s ""  ; Δ{} · makes String
      let _d1000003 = $tup5  ; Δ{_t10 _t12 _t8 r3}
      let _rcl2000001 = tuple d _t1  ; Δ{_t1} · moves{_t1} · makes heap
      let _rcl2000002 = tuple d$1 _t2  ; Δ{_t2} · moves{_t2} · makes heap
      let _t0 = + x y  ; Δ{}
      let _t0 = call label y  ; Δ{} · makes String
      let _t1 = call map$$label ys  ; Δ{_t0} · makes List$String
      let _t1 = con Cons a l  ; Δ{a} · moves{a} · makes List$Act
      let _t2 = con Cons a l  ; Δ{a} · moves{a} · makes List$Act
      let _t23 = call pick 5  ; Δ{r3} · makes G
      let _t26 = case _t23 of
      let _t27 = putStrLn _t26  ; Δ{r3}
      ret "mods"  ; Δ{}
      ret "move"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret $tup2  ; Δ{r2 r3}
      ret $tup3  ; Δ{_t8 r3}
      ret $tup4  ; Δ{_t10 _t8 r3}
      ret _d1000003  ; Δ{_t10 _t12 _t8 r3}
      ret _rcl2000001  ; Δ{_rcl2000001} · moves{_rcl2000001}
      ret _rcl2000002  ; Δ{_rcl2000002} · moves{_rcl2000002}
      ret call axion_copy_List$Act $tup0  ; Δ{_t3 r1} · makes List$Act
      ret call axion_copy_List$Act $tup1  ; Δ{_t5 r1 r2} · makes List$Act
      ret case $nf1 of
      ret case _t27 of
      ret case g of
      ret case g of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con NoG  ; Δ{} · makes G
      ret s  ; Δ{}
      ret tuple _t0 l  ; Δ{} · makes heap
    ($tup2, _) ->
    ($tup3, _) ->
    ($tup4, _) ->
    (_, $tup0) ->
    (_, $tup1) ->
    (_, $tup5) ->
    Cons _ $nf1 ->
    Cons y ys ->
    Key _ s ->
    Key d$1 _ ->
    Mods _ _ ->
    Mods d _ ->
    Move _ _ ->
    Move x y ->
    Nil ->
    Sc _ g ->
    Sc _ g ->
    Wd _ s ->
    _ ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+16  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_Act _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call wsc w  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Act _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call held _t1  ; Δ{}
    ret case w of
    ret w  ; Δ{}
  ; Δ{$nf1}
  ; Δ{$nf2 b}
  ; Δ{_t0}
  ; Δ{_t10 _t12 _t8 r3}
  ; Δ{_t10 _t8 r3}
  ; Δ{_t23 r3}
  ; Δ{_t3 r1}
  ; Δ{_t33 n r3}
  ; Δ{_t5 r1 r2}
  ; Δ{_t8 r2 r3}
  ; Δ{g}
  ; Δ{n r3 sc}
  ; Δ{n$1 r3}
  ; Δ{r1 r2 r3}
  ; Δ{r3 w2}
  ; Δ{r3 w}
  ; Δ{r3}
  ; Δ{r3}
  ; Δ{r3}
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
  drop _t10 : String
  drop _t12 : String
  drop _t14 : List$String
  drop _t15 : String
  drop _t16 : String
  drop _t17 : String
  drop _t18 : String
  drop _t19 : String
  drop _t20 : String
  drop _t21 : String
  drop _t8 : String
  else
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Act _dd0  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == b 0  ; Δ{}
  let _t0 = call look x  ; Δ{} · makes List$Int
  let _t0 = con Move 2 3  ; Δ{} · makes Act
  let _t1 = + x 1  ; Δ{}
  let _t1 = con Nil  ; Δ{_t0} · makes List$Act
  let _t10 = call show$Int _t9  ; Δ{_t8 r3} · makes String
  let _t11 = case r3 of
  let _t12 = call show$Int _t11  ; Δ{_t10 _t8 r3} · makes String
  let _t13 = case r3 of
  let _t14 = call map$$label _t13  ; Δ{_t10 _t12 _t8 r3} · makes List$String
  let _t15 = rtcall axion_str_join "," _t14  ; Δ{_t10 _t12 _t14 _t8 r3} · makes String
  let _t16 = rtcall axion_strcat " " _t15  ; Δ{_t10 _t12 _t15 _t8 r3} · makes String
  let _t17 = rtcall axion_strcat _t12 _t16  ; Δ{_t10 _t12 _t16 _t8 r3} · makes String
  let _t18 = rtcall axion_strcat " " _t17  ; Δ{_t10 _t17 _t8 r3} · makes String
  let _t19 = rtcall axion_strcat _t10 _t18  ; Δ{_t10 _t18 _t8 r3} · makes String
  let _t2 = + x 2  ; Δ{}
  let _t2 = if _t0 then
  let _t2 = rtcall axion_strcat "k" "ey"  ; Δ{r1} · makes String
  let _t20 = rtcall axion_strcat " " _t19  ; Δ{_t19 _t8 r3} · makes String
  let _t21 = rtcall axion_strcat _t8 _t20  ; Δ{_t20 _t8 r3} · makes String
  let _t22 = putStrLn _t21  ; Δ{_t21 r3}
  let _t3 = con Key 7 _t2  ; Δ{_t2 r1} · moves{_t2} · makes Act
  let _t3 = con Nil  ; Δ{} · makes List$Int
  let _t4 = case r1 of
  let _t4 = con Cons _t2 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  let _t5 = con Cons _t1 _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
  let _t5 = con Mods 8 0  ; Δ{r1 r2} · makes Act
  let _t6 = case r2 of
  let _t7 = case r1 of
  let _t8 = call show$Int _t7  ; Δ{r2 r3} · makes String
  let _t9 = case r2 of
  let _tag = loadraw _p+0  ; Δ{}
  let r1 = call keep _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes tuple2$Int$List$Act
  let r2 = call keep _t3 _t4  ; Δ{_t3 r1} · moves{_t3} · makes tuple2$Int$List$Act
  let r3 = call keep _t5 _t6  ; Δ{_t5 r1 r2} · moves{_t5} · makes tuple2$Int$List$Act
  ret 0  ; Δ{}
  ret call axion_drop_Grab _dd0  ; Δ{}
  ret call axion_drop_Sc _dd1  ; Δ{}
  ret case _t0 of
  ret case _t22 of
  ret case a of
  ret case a of
  ret case s of
  ret case s of
  ret case w of
  ret case xs of
  ret con Cons x _t5  ; Δ{_t5} · moves{_t5} · makes List$Int
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t2 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Act _p  =
axion_drop_Array _p  =
axion_drop_Grab _p  =
axion_drop_List _p  =
axion_drop_List$Act _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Sc _p  =
axion_drop_Wd _p  =
axion_drop_tuple2$Int$List$Act _p  =
held s  =
held$own0 s  =
keep a l  =
label a  =
look x  =
main  =
map$$label xs  =
pick x  =
release b w  =
show$Int x  =
wsc w  =

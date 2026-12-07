





























                  drop _t51 : String
                  let _d1000000 = putStrLn _t51  ; Δ{_t51}
                  let _t45 = tuple 1 2  ; Δ{} · makes heap
                  let _t46 = tuple 3 4  ; Δ{_t45} · makes heap
                  let _t47 = con Nil  ; Δ{_t45 _t46} · makes List$tuple2$Int$Int
                  let _t48 = con Cons _t46 _t47  ; Δ{_t45 _t46 _t47} · moves{_t46 _t47} · makes List$tuple2$Int$Int
                  let _t49 = con Cons _t45 _t48  ; Δ{_t45 _t48} · moves{_t45 _t48} · makes List$tuple2$Int$Int
                  let _t50 = call pairSum$own0 _t49  ; Δ{_t49} · moves{_t49}
                  let _t51 = showInt _t50  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
                drop _p1
                drop _p1
                let _t2 = call zipLen xs ys  ; Δ{}
                let _t2 = call zipLen$own0 xs ys  ; Δ{xs} · moves{xs}
                let _t2 = call zipLen$own0_1 xs ys  ; Δ{xs ys} · moves{xs ys}
                let _t2 = call zipLen$own1 xs ys  ; Δ{ys} · moves{ys}
                ret + 1 _t2  ; Δ{}
                ret + 1 _t2  ; Δ{}
                ret + 1 _t2  ; Δ{}
                ret + 1 _t2  ; Δ{}
              LCons _t3 ys ->
              LCons _t3 ys ->
              LCons _t3 ys ->
              LCons _t3 ys ->
              drop _t0 : tuple2$Bool$Bool
              drop _t0 : tuple2$Bool$Bool
              drop _t0 : tuple2$Bool$Bool
              drop _t0 : tuple2$Bool$Bool
              drop _t43 : String
              let _t29 = 1  ; Δ{}
              let _t30 = 0  ; Δ{}
              let _t31 = call both _t29 _t30  ; Δ{}
              let _t32 = 0  ; Δ{}
              let _t33 = 1  ; Δ{}
              let _t34 = call both _t32 _t33  ; Δ{}
              let _t35 = + _t31 _t34  ; Δ{}
              let _t36 = con Dot  ; Δ{} · makes Shape
              let _t37 = con Circle 5  ; Δ{_t36} · makes Shape
              let _t38 = call sizeOf$own0_1 _t36 _t37  ; Δ{_t36 _t37} · moves{_t36 _t37}
              let _t39 = + _t35 _t38  ; Δ{}
              let _t40 = con Nothing  ; Δ{} · makes Maybe$Int
              let _t41 = call orElse$own0 _t40 9  ; Δ{_t40} · moves{_t40}
              let _t42 = + _t39 _t41  ; Δ{}
              let _t43 = showInt _t42  ; Δ{} · makes String
              let _t44 = putStrLn _t43  ; Δ{_t43}
              ret 0  ; Δ{_p0 _p1}
              ret 0  ; Δ{_p0}
              ret 0  ; Δ{_p1}
              ret 0  ; Δ{}
              ret 0  ; Δ{}
              ret 1  ; Δ{_p0 _p1}
              ret 1  ; Δ{_p0}
              ret 1  ; Δ{_p1}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 2  ; Δ{}
              ret 3  ; Δ{}
              ret case _t44 of
            1 ->
            1 ->
            LCons _ _ ->
            LCons _ _ ->
            LCons _ _ ->
            LCons _ _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            drop _p0
            drop _p0
            ret case _p1 of
            ret case _p1 of
            ret case _p1 of
            ret case _p1 of
          LCons _t4 xs ->
          LCons _t4 xs ->
          LCons _t4 xs ->
          LCons _t4 xs ->
          drop $nf1
          drop $nf1
          drop _d1000000 : Lst
          drop _p1
          drop _p1
          drop _t23 : String
          drop _t24 : String
          drop _t25 : String
          drop _t26 : String
          drop _t27 : String
          let _d1000000 = loadraw $nf1+8  ; Δ{$nf1}
          let _t23 = call describe 0  ; Δ{} · makes String
          let _t24 = call describe 1  ; Δ{_t23} · makes String
          let _t25 = call describe 7  ; Δ{_t23 _t24} · makes String
          let _t26 = rtcall axion_strcat _t24 _t25  ; Δ{_t23 _t24 _t25} · makes String
          let _t27 = rtcall axion_strcat _t23 _t26  ; Δ{_t23 _t26} · makes String
          let _t28 = putStrLn _t27  ; Δ{_t27}
          ret 0  ; Δ{_p0 _p1}
          ret 0  ; Δ{_p0}
          ret 0  ; Δ{_p1}
          ret 0  ; Δ{}
          ret case $nf2 of
          ret case $nf2 of
          ret case _p1 of
          ret case _p1 of
          ret case _p1 of
          ret case _p1 of
          ret case _t28 of
          ret r  ; Δ{}
          ret r  ; Δ{}
          ret r  ; Δ{}
          ret r  ; Δ{}
          ret x  ; Δ{}
          ret x  ; Δ{}
          ret y  ; Δ{}
          ret y  ; Δ{}
        1 ->
        Circle r ->
        Circle r ->
        Circle r ->
        Circle r ->
        LCons _ _ ->
        LCons _ _ ->
        LCons _ _ ->
        LCons _ _ ->
        LCons y _ ->
        LCons y _ ->
        LNil ->
        LNil ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _p0 : Lst
        drop _p0 : Lst
        drop _p0 : Shape
        drop _p0 : Shape
        drop _p1 : Lst
        drop _p1 : Lst
        ret * w h  ; Δ{}
        ret * w h  ; Δ{}
        ret * w h  ; Δ{}
        ret * w h  ; Δ{}
        ret 0  ; Δ{_p0 _p1}
        ret 0  ; Δ{_p0}
        ret 0  ; Δ{_p1}
        ret 0  ; Δ{_p1}
        ret 0  ; Δ{_p1}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 1  ; Δ{_p0 _p1}
        ret 1  ; Δ{_p0}
        ret 1  ; Δ{_p1}
        ret 1  ; Δ{_p1}
        ret 1  ; Δ{_p1}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret case _p0 of
        ret case _p0 of
        ret case _p0 of
        ret case _p0 of
        ret rtcall axion_contract_fail "axion: no clause of 'zipLen' matched the arguments"  ; Δ{}
        ret rtcall axion_contract_fail "axion: no clause of 'zipLen' matched the arguments"  ; Δ{}
        ret rtcall axion_contract_fail "axion: no clause of 'zipLen' matched the arguments"  ; Δ{}
        ret rtcall axion_contract_fail "axion: no clause of 'zipLen' matched the arguments"  ; Δ{}
      Circle _ ->
      Circle _ ->
      Circle _ ->
      Circle _ ->
      LNil ->
      LNil ->
      LNil ->
      LNil ->
      Rect w h ->
      Rect w h ->
      Rect w h ->
      Rect w h ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      drop _p0 : Lst
      drop _p0 : Lst
      drop _p1 : Lst
      drop _p1 : Lst
      drop _p1 : Shape
      drop _p1 : Shape
      drop _p1 : tuple2$Int$Int
      drop _t21 : String
      drop l
      drop l : Lst
      drop m
      drop m
      drop s
      drop s : Shape
      drop s : Shape
      drop xs
      drop xs
      else
      else
      else
      else
      let _t0 = + acc a  ; Δ{_p1}
      let _t0 = + acc a  ; Δ{}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call hoflam11$own1 z y  ; Δ{y ys} · moves{y}
      let _t13 = con Rect 2 3  ; Δ{} · makes Shape
      let _t14 = call classify$own0 _t13  ; Δ{_t13} · moves{_t13}
      let _t15 = con Circle 4  ; Δ{} · makes Shape
      let _t16 = call classify$own0 _t15  ; Δ{_t15} · moves{_t15}
      let _t17 = + _t14 _t16  ; Δ{}
      let _t18 = con Dot  ; Δ{} · makes Shape
      let _t19 = call classify$own0 _t18  ; Δ{_t18} · moves{_t18}
      let _t20 = + _t17 _t19  ; Δ{}
      let _t21 = showInt _t20  ; Δ{} · makes String
      let _t22 = putStrLn _t21  ; Δ{_t21}
      let _t5 = case _p0 of
      let _t5 = case _p0 of
      let _t5 = case _p0 of
      let _t5 = case _p0 of
      ret "many"  ; Δ{}
      ret "one"  ; Δ{}
      ret "zero"  ; Δ{}
      ret * w h  ; Δ{}
      ret * w h  ; Δ{}
      ret + _t0 b  ; Δ{}
      ret + _t0 b  ; Δ{}
      ret 0  ; Δ{_p0}
      ret 0  ; Δ{_p0}
      ret 0  ; Δ{_p0}
      ret 0  ; Δ{_p0}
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
      ret 0  ; Δ{}
      ret 1  ; Δ{_p0}
      ret 1  ; Δ{_p0}
      ret 1  ; Δ{_p0}
      ret 1  ; Δ{_p0}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{ys} · moves{ys}
      ret case $nf1 of
      ret case $nf1 of
      ret case $nf1 of
      ret case _p1 of
      ret case _p1 of
      ret case _p1 of
      ret case _p1 of
      ret case _t22 of
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret r  ; Δ{}
      ret r  ; Δ{}
      ret x  ; Δ{x} · moves{x}
      ret x  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
    ($nf1, $nf2) ->
    (a, b) ->
    (a, b) ->
    0 ->
    1 ->
    Circle r ->
    Circle r ->
    Cons y ys ->
    Cons y ys ->
    Dot ->
    Dot ->
    Just x ->
    Just x ->
    LCons x $nf1 ->
    LCons x $nf1 ->
    LNil ->
    LNil ->
    LNil ->
    LNil ->
    LNil ->
    LNil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Rect _ _ ->
    Rect _ _ ->
    Rect _ _ ->
    Rect _ _ ->
    Rect w h ->
    Rect w h ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    drop _p0 : Lst
    drop _p0 : Lst
    drop _p0 : Shape
    drop _p0 : Shape
    drop _p1 : Lst
    drop _p1 : Lst
    drop _p1 : Shape
    drop _p1 : Shape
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
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = case _p1 of
    let _t1 = case _p1 of
    let _t1 = case _p1 of
    let _t1 = case _p1 of
    let _t1 = case _p1 of
    let _t1 = case _p1 of
    let _t1 = case _p1 of
    let _t1 = case _p1 of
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
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
    ret call axion_drop_Lst _dd0  ; Δ{}
    ret case _p0 of
    ret case _p0 of
    ret case _p0 of
    ret case _p0 of
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
  ; Δ{$nf1}
  ; Δ{_p0 _p1}
  ; Δ{_p0 _p1}
  ; Δ{_p0 _p1}
  ; Δ{_p0 _p1}
  ; Δ{_p0 _p1}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p0}
  ; Δ{_p1 xs}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{xs}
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
  drop _t11 : String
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
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = con LNil  ; Δ{} · makes Lst
  let _t0 = tuple a b  ; Δ{} · makes heap
  let _t1 = con LCons 2 _t0  ; Δ{_t0} · moves{_t0} · makes Lst
  let _t10 = + _t3 _t9  ; Δ{}
  let _t11 = showInt _t10  ; Δ{} · makes String
  let _t12 = putStrLn _t11  ; Δ{_t11}
  let _t2 = con LCons 1 _t1  ; Δ{_t1} · moves{_t1} · makes Lst
  let _t3 = call firstTwo$own0 _t2  ; Δ{_t2} · moves{_t2}
  let _t4 = con LNil  ; Δ{} · makes Lst
  let _t5 = con LCons 1 _t4  ; Δ{_t4} · moves{_t4} · makes Lst
  let _t6 = con LNil  ; Δ{_t5} · makes Lst
  let _t7 = con LCons 3 _t6  ; Δ{_t5 _t6} · moves{_t6} · makes Lst
  let _t8 = con LCons 2 _t7  ; Δ{_t5 _t7} · moves{_t7} · makes Lst
  let _t9 = call zipLen$own0_1 _t5 _t8  ; Δ{_t5 _t8} · moves{_t5 _t8}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret call foldl$$hoflam11 0 ps  ; Δ{}
  ret call foldl$$hoflam11$own1 0 ps  ; Δ{}
  ret case _p1 of
  ret case _p1 of
  ret case _t0 of
  ret case _t12 of
  ret case l of
  ret case l of
  ret case m of
  ret case m of
  ret case n of
  ret case s of
  ret case s of
  ret case xs of
  ret case xs of
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_Lst _p  =
axion_drop_Maybe$Int _p  =
axion_drop_tuple2$Bool$Bool _p  =
axion_drop_tuple2$Int$Int _p  =
both a b  =
classify s  =
classify$own0 s  =
describe n  =
firstTwo l  =
firstTwo$own0 l  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
hoflam11 acc _p1  =
hoflam11$own1 acc _p1  =
main  =
orElse m d  =
orElse$own0 m d  =
pairSum ps  =
pairSum$own0 ps  =
sizeOf _p0 _p1  =
sizeOf$own0 _p0 _p1  =
sizeOf$own0_1 _p0 _p1  =
sizeOf$own1 _p0 _p1  =
zipLen _p0 _p1  =
zipLen$own0 _p0 _p1  =
zipLen$own0_1 _p0 _p1  =
zipLen$own1 _p0 _p1  =

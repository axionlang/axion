
































                              drop _t41 : String
                              let _d1000000 = putStrLn _t41  ; Δ{_t41}
                              let _t41 = call tempPart 9  ; Δ{} · makes String
                              ret _d1000000  ; Δ{}
                            _ ->
                          drop _t37 : tuple2$Int$Int
                          drop _t39 : String
                          let _t37 = tuple 4 2  ; Δ{} · makes heap
                          let _t38 = call local _t37  ; Δ{_t37}
                          let _t39 = showInt _t38  ; Δ{} · makes String
                          let _t40 = putStrLn _t39  ; Δ{_t39}
                          ret case _t40 of
                        _ ->
                      drop _t31 : String
                      drop _t34 : String
                      drop _t35 : String
                      let _t30 = call pairK 7  ; Δ{} · makes tuple2$String$Int
                      let _t31 = call fst$String$Int _t30  ; Δ{_t30} · moves{_t30} · makes String
                      let _t32 = rtcall axion_strcat "v" "w"  ; Δ{_t31} · makes String
                      let _t33 = tuple "u" _t32  ; Δ{_t31 _t32} · moves{_t32} · makes heap
                      let _t34 = call snd$String$String _t33  ; Δ{_t31 _t33} · moves{_t33} · makes String
                      let _t35 = rtcall axion_strcat _t31 _t34  ; Δ{_t31 _t34} · makes String
                      let _t36 = putStrLn _t35  ; Δ{_t35}
                      ret case _t36 of
                    _ ->
                  drop _t21 : List$tuple2$String$Int
                  drop _t25 : List$tuple2$String$Int
                  drop _t28 : String
                  let _t19 = rtcall axion_strcat "q" ""  ; Δ{} · makes String
                  let _t20 = tuple _t19 2  ; Δ{_t19} · moves{_t19} · makes heap
                  let _t21 = call keepIf _t20  ; Δ{_t20} · moves{_t20} · makes List$tuple2$String$Int
                  let _t22 = call length _t21  ; Δ{_t21}
                  let _t23 = rtcall axion_strcat "r" ""  ; Δ{} · makes String
                  let _t24 = tuple _t23 0  ; Δ{_t23} · moves{_t23} · makes heap
                  let _t25 = call keepIf _t24  ; Δ{_t24} · moves{_t24} · makes List$tuple2$String$Int
                  let _t26 = call length _t25  ; Δ{_t25}
                  let _t27 = + _t22 _t26  ; Δ{}
                  let _t28 = showInt _t27  ; Δ{} · makes String
                  let _t29 = putStrLn _t28  ; Δ{_t28}
                  ret case _t29 of
                _ ->
              drop _t16 : tuple2$String$Int
              drop _t17 : String
              let _t15 = rtcall axion_strcat "x" "y"  ; Δ{} · makes String
              let _t16 = tuple _t15 4  ; Δ{_t15} · moves{_t15} · makes heap
              let _t17 = call again _t16  ; Δ{_t16} · makes String
              let _t18 = putStrLn _t17  ; Δ{_t17}
              ret case _t18 of
            _ ->
          drop _t13 : String
          drop _t9 : List$String
          drop ps : List$tuple2$String$Int
          let _t10 = call length _t9  ; Δ{_t9 ps}
          let _t11 = call length ps  ; Δ{ps}
          let _t12 = + _t10 _t11  ; Δ{}
          let _t13 = showInt _t12  ; Δ{} · makes String
          let _t14 = putStrLn _t13  ; Δ{_t13}
          let _t9 = call firsts ps  ; Δ{ps} · makes List$String
          ret $tup5  ; Δ{}
          ret case _t14 of
        ($tup5, _) ->
        _ ->
        drop y : tuple2$String$Int
        let _t1 = call filter$$hoflam10 ys  ; Δ{y ys} · moves{ys} · makes List$tuple2$String$Int
        ret call filter$$hoflam10 ys  ; Δ{ys} · moves{ys} · makes List$tuple2$String$Int
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$tuple2$String$Int
      drop _t0 : String
      drop _t0 : String
      drop _t0 : tuple2$String$Int skip{0}
      drop _t1 : String
      drop _t1 : String
      drop _t6 : List$String
      drop _t7 : String
      drop a : String
      drop p : tuple2$Int$Int
      drop p : tuple2$String$Int skip{0}
      drop p : tuple2$String$String skip{1}
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      else
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _d1000000 = a  ; Δ{_t0}
      let _d1000000 = rtcall axion_strcat a _t1  ; Δ{_t1 a} · makes String
      let _d1000000 = rtcall axion_strcat a _t1  ; Δ{_t1} · makes String
      let _t0 = * a 10  ; Δ{p}
      let _t0 = * a 10  ; Δ{}
      let _t0 = call catL rest  ; Δ{} · makes String
      let _t0 = call catL$own0 rest  ; Δ{a rest} · moves{rest} · makes String
      let _t0 = call fst$String$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call hoflam10 y  ; Δ{y ys}
      let _t0 = call hoflam12 y  ; Δ{} · makes String
      let _t0 = call length ys  ; Δ{}
      let _t0 = case y of
      let _t1 = call firsts ys  ; Δ{} · makes List$String
      let _t1 = call map$$fst$String$Int ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$hoflam12 ys  ; Δ{_t0} · makes List$String
      let _t1 = rtcall axion_strcat "," _t0  ; Δ{_t0 a} · makes String
      let _t1 = rtcall axion_strcat "," _t0  ; Δ{_t0} · makes String
      let _t6 = call map$$hoflam12 ps  ; Δ{ps} · makes List$String
      let _t7 = call catL _t6  ; Δ{_t6 ps} · makes String
      let _t8 = putStrLn _t7  ; Δ{_t7 ps}
      let ps = call mkPs 0  ; Δ{} · makes List$tuple2$String$Int
      ret "."  ; Δ{}
      ret "."  ; Δ{}
      ret $tup0  ; Δ{}
      ret $tup1  ; Δ{}
      ret $tup2  ; Δ{}
      ret $tup3  ; Δ{_t2}
      ret $tup4  ; Δ{y}
      ret $tup6  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + _t0 b  ; Δ{}
      ret + _t0 b  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_t0}
      ret a  ; Δ{p}
      ret b  ; Δ{p}
      ret case _t8 of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$tuple2$String$Int
      ret if _t0 then
    ($tup1, _) ->
    ($tup3, _) ->
    ($tup6, _) ->
    (_, $tup0) ->
    (_, $tup2) ->
    (_, $tup4) ->
    (a, _) ->
    (a, b) ->
    (a, b) ->
    (a, b) ->
    (a, b) ->
    Cons a rest ->
    Cons a rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop y : tuple2$String$Int
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = con Nil  ; Δ{y} · makes List$tuple2$String$Int
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$Int _dd1  ; Δ{}
    ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$tuple2$String$Int
    ret con Nil  ; Δ{} · makes List$tuple2$String$Int
   --> axionc/tests/fixtures/tuple_accessors_borrow.axi:18:13
   --> axionc/tests/fixtures/tuple_accessors_borrow.axi:41:18
   |
   |
   |                  ^^^^^^^^^^^^^^^^^^^^^ each level copies everything the deeper calls built
   |             ^ this is `map` with a function of the element
  ; Δ{_t0}
  ; Δ{_t2}
  ; Δ{ps}
  ; Δ{y ys}
  ; Δ{y}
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
  = help: `map (\y -> …) xs` reads (or consumes) the list the same way, natively too
  = help: collect the pieces in a `List String` and join them once with `strConcat` (or `strJoin sep`): a list `++` copies only its left list's cells
  drop _t0 : List$tuple2$String$Int
  drop _t2 : List$String
  drop _t2 : String
  drop _t3 : String
  drop _t4 : String
  drop _t5 : String
  drop s : String
  drop x : List$tuple2$String$Int
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$tuple2$String$Int x  ; Δ{} · makes List$tuple2$String$Int
  let $aliascopy0 = call axion_copy_List$tuple2$String$Int x  ; Δ{} · makes List$tuple2$String$Int
  let _d1000000 = rtcall axion_strcat _t0 _t5  ; Δ{_t5} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _rcl2000000 = rtcall axion_strcat s "!"  ; Δ{_t0} · makes String
  let _t0 = call copy~$List$(String,Int) ps  ; Δ{} · makes List$tuple2$String$Int
  let _t0 = call copy~$List$(String,Int)$own0 ps  ; Δ{} · makes List$tuple2$String$Int
  let _t0 = call mkPs 0  ; Δ{} · makes List$tuple2$String$Int
  let _t0 = call pairK n  ; Δ{} · makes tuple2$String$Int
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = case y of
  let _t0 = rtcall axion_strcat "a" ""  ; Δ{} · makes String
  let _t0 = showInt n  ; Δ{} · makes String
  let _t1 = + k 1  ; Δ{_t0}
  let _t1 = > _t0 0  ; Δ{y}
  let _t1 = call big _t0  ; Δ{_t0} · makes List$tuple2$String$Int
  let _t1 = case p of
  let _t10 = con Cons _t8 _t9  ; Δ{_t2 _t5 _t8 _t9} · moves{_t8 _t9} · makes List$tuple2$String$Int
  let _t11 = con Cons _t5 _t10  ; Δ{_t10 _t2 _t5} · moves{_t10 _t5} · makes List$tuple2$String$Int
  let _t2 = call map$$fst$String$Int _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t2 = tuple _t0 _t1  ; Δ{_t0} · moves{_t0} · makes heap
  let _t3 = call catL _t2  ; Δ{_t2} · makes String
  let _t3 = case p of
  let _t3 = rtcall axion_strcat "bb" ""  ; Δ{_t2} · makes String
  let _t4 = + k 2  ; Δ{_t2 _t3}
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let _t4 = rtcall axion_strcat _t2 _t3  ; Δ{_t2} · makes String
  let _t5 = rtcall axion_strcat ":" _t4  ; Δ{_t4} · makes String
  let _t5 = tuple _t3 _t4  ; Δ{_t2 _t3} · moves{_t3} · makes heap
  let _t6 = rtcall axion_strcat "ccc" ""  ; Δ{_t2 _t5} · makes String
  let _t7 = + k 3  ; Δ{_t2 _t5 _t6}
  let _t8 = tuple _t6 _t7  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
  let _t9 = con Nil  ; Δ{_t2 _t5 _t8} · makes List$tuple2$String$Int
  let s = case _t0 of
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret > _t0 1  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _rcl2000000  ; Δ{_rcl2000000 _t0} · moves{_rcl2000000}
  ret call filter$$hoflam10 _t0  ; Δ{_t0} · moves{_t0} · makes List$tuple2$String$Int
  ret call filter$$hoflam10 _t0  ; Δ{_t0} · moves{_t0} · makes List$tuple2$String$Int
  ret call local$local$fst$let0 q  ; Δ{}
  ret call local$local$fst$let0$own0 q  ; Δ{}
  ret case _t4 of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons _t2 _t11  ; Δ{_t11 _t2} · moves{_t11 _t2} · makes List$tuple2$String$Int
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_strcat _t0 "!"  ; Δ{} · makes String
  ret tuple _t0 n  ; Δ{_t0} · moves{_t0} · makes heap
18 | firsts xs = case xs of
41 |   Cons a rest -> a ++ "," ++ catL rest
again p  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$String$Int _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple2$String$String_skip_1 _p  =
big ps  =
big$own0 ps  =
catL xs  =
catL$own0 xs  =
copy~$List$(String,Int) x  =
copy~$List$(String,Int)$own0 x  =
filter$$hoflam10 xs  =
firsts xs  =
fst$String$Int p  =
hint[AX0927]: `firsts` walks its list as the prelude's `map` does
hoflam10 p  =
hoflam12 p  =
keepIf y  =
length xs  =
local q  =
local$local$fst$let0 p  =
local$local$fst$let0$own0 p  =
local$own0 q  =
main  =
map$$fst$String$Int xs  =
map$$hoflam12 xs  =
mkPs k  =
pairK n  =
snd$String$String p  =
tempPart n  =
warning[AX0921]: `catL` builds a String one step at a time: it returns `++` around a call to itself, so its time grows with the square of the result's length

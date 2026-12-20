







































































                          ret putStrLn "end"  ; Δ{}
                        _ ->
                      drop _t31 : List$tuple2$tuple2$Int$Int$String
                      let _t31 = call given$own1 0 ts  ; Δ{ts} · moves{ts} · makes List$tuple2$tuple2$Int$Int$String
                      let _t32 = call mapM_$$hoflam26 _t31  ; Δ{_t31}
                      ret case _t32 of
                    _ ->
                  drop _t29 : String
                  drop ss : List$String
                  let _t24 = call pairUp$String$(Int,Int) ss ts  ; Δ{ss ts}
                  let _t25 = call length ss  ; Δ{ss ts}
                  let _t26 = + _t24 _t25  ; Δ{ts}
                  let _t27 = call length ts  ; Δ{ts}
                  let _t28 = + _t26 _t27  ; Δ{ts}
                  let _t29 = showInt _t28  ; Δ{ts} · makes String
                  let _t30 = putStrLn _t29  ; Δ{_t29 ts}
                  ret case _t30 of
                _ ->
                ret "any"  ; Δ{ss ts}
                ret "none"  ; Δ{ss ts}
              else
              let _t21 = call anyOf$String ss  ; Δ{ss ts}
              let _t22 = if _t21 then
              let _t23 = putStrLn _t22  ; Δ{ss ts}
              ret case _t23 of
            _ ->
          drop _t0
          drop _t0
          drop _t0
          drop _t0
          drop _t11
          drop _t13 : List$tuple2$tuple2$Int$Int$String
          drop _t16 : List$Int
          drop _t19 : String
          drop a : tuple2$Int$Int
          drop a : tuple2$Int$Int
          drop as_ : List$tuple2$Int$Int
          drop as_ : List$tuple2$Int$Int
          drop m : List$tuple2$String$Int
          drop ys
          drop ys
          drop ys
          drop ys
          let $borrowcopy0 = a  ; Δ{a as_ b bs} · moves{a}
          let $borrowcopy0 = a  ; Δ{a as_} · moves{a}
          let $borrowcopy0 = call axion_copy_tuple2$Int$Int a  ; Δ{b bs} · makes tuple2$Int$Int
          let $borrowcopy0 = call axion_copy_tuple2$Int$Int a  ; Δ{} · makes tuple2$Int$Int
          let $borrowcopy0 = rtcall axion_strcat a ""  ; Δ{} · makes String
          let $borrowcopy0 = rtcall axion_strcat a ""  ; Δ{} · makes String
          let $borrowcopy1 = b  ; Δ{$borrowcopy0 b bs} · moves{b}
          let $borrowcopy1 = b  ; Δ{as_ b bs} · moves{b}
          let $borrowcopy1 = call axion_copy_tuple2$Int$Int b  ; Δ{$borrowcopy0} · makes tuple2$Int$Int
          let $borrowcopy1 = rtcall axion_strcat b ""  ; Δ{$borrowcopy0} · makes String
          let $borrowcopy1 = rtcall axion_strcat b ""  ; Δ{$borrowcopy0} · makes String
          let $borrowcopy1 = rtcall axion_strcat b ""  ; Δ{as_} · makes String
          let _t0 = callclo f $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes tuple2$String$String
          let _t0 = callclo f $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes tuple2$String$tuple2$Int$Int
          let _t0 = callclo f $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 $borrowcopy1} · moves{$borrowcopy0 $borrowcopy1} · makes tuple2$tuple2$Int$Int$String
          let _t0 = callclo f $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy0 bs} · moves{$borrowcopy0} · makes tuple2$tuple2$Int$Int$String
          let _t0 = callclo f $borrowcopy0 $borrowcopy1  ; Δ{$borrowcopy1 as_} · moves{$borrowcopy1} · makes tuple2$tuple2$Int$Int$String
          let _t0 = callclo f $borrowcopy0 $borrowcopy1  ; Δ{as_ bs} · makes tuple2$tuple2$Int$Int$String
          let _t0 = callclo f a b  ; Δ{}
          let _t1 = call mapMaybe f ys  ; Δ{} · makes List
          let _t1 = call mapMaybe$String$(String,Int) f ys  ; Δ{z} · makes List$tuple2$String$Int
          let _t1 = call mapMaybe$String$Int f ys  ; Δ{z} · makes List$Int
          let _t1 = call zipWith f as_ bs  ; Δ{} · makes List
          let _t1 = call zipWith$(Int,Int)$String$((Int,Int),String) f as_ bs  ; Δ{_t0} · makes List$tuple2$tuple2$Int$Int$String
          let _t1 = call zipWith$(Int,Int)$String$((Int,Int),String)$own1 f as_ bs  ; Δ{_t0 as_} · moves{as_} · makes List$tuple2$tuple2$Int$Int$String
          let _t1 = call zipWith$(Int,Int)$String$((Int,Int),String)$own1_2 f as_ bs  ; Δ{_t0 as_ bs} · moves{as_ bs} · makes List$tuple2$tuple2$Int$Int$String
          let _t1 = call zipWith$(Int,Int)$String$((Int,Int),String)$own2 f as_ bs  ; Δ{_t0 bs} · moves{bs} · makes List$tuple2$tuple2$Int$Int$String
          let _t1 = call zipWith$String$(Int,Int)$(String,(Int,Int)) f as_ bs  ; Δ{_t0} · makes List$tuple2$String$tuple2$Int$Int
          let _t1 = call zipWith$String$String$(String,String) f as_ bs  ; Δ{_t0} · makes List$tuple2$String$String
          let _t11 = closure lam$5  ; Δ{ss ts} · makes Closure
          let _t12 = call length m  ; Δ{m ss ts}
          let _t13 = call pairs$(Int,Int)$String ts ss  ; Δ{ss ts} · makes List$tuple2$tuple2$Int$Int$String
          let _t14 = call length _t13  ; Δ{_t13 ss ts}
          let _t15 = + _t12 _t14  ; Δ{ss ts}
          let _t16 = call sizes$String ss  ; Δ{ss ts} · makes List$Int
          let _t17 = call length _t16  ; Δ{_t16 ss ts}
          let _t18 = + _t15 _t17  ; Δ{ss ts}
          let _t19 = showInt _t18  ; Δ{ss ts} · makes String
          let _t20 = putStrLn _t19  ; Δ{_t19 ss ts}
          let m = call mapMaybe$String$(String,Int) _t11 ss  ; Δ{_t11 ss ts} · makes List$tuple2$String$Int
          ret call mapM_$$hoflam17 ys  ; Δ{}
          ret call mapM_$$hoflam22 ys  ; Δ{}
          ret call mapM_$$hoflam26 ys  ; Δ{}
          ret call mapMaybe f ys  ; Δ{} · makes List
          ret call mapMaybe$String$(String,Int) f ys  ; Δ{} · makes List$tuple2$String$Int
          ret call mapMaybe$String$Int f ys  ; Δ{} · makes List$Int
          ret case _t20 of
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$String$String
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$String$tuple2$Int$Int
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$tuple2$Int$Int$String
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$tuple2$Int$Int$String
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$tuple2$Int$Int$String
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$tuple2$Int$Int$String
          ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
          ret con Cons z _t1  ; Δ{_t1 z} · moves{_t1 z} · makes List$Int
          ret con Cons z _t1  ; Δ{_t1 z} · moves{_t1 z} · makes List$tuple2$String$Int
          ret con Cons z _t1  ; Δ{_t1} · moves{_t1}
          ret con Nil  ; Δ{}
          ret con Nil  ; Δ{} · makes List$tuple2$String$String
          ret con Nil  ; Δ{} · makes List$tuple2$String$tuple2$Int$Int
          ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
          ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
          ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
          ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Just z ->
        Just z ->
        Just z ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nothing ->
        Nothing ->
        Nothing ->
        _ ->
        _ ->
        _ ->
        _ ->
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret call any p ys  ; Δ{}
        ret call any$String p ys  ; Δ{}
      drop _t9
      drop p : tuple2$Int$Int
      drop p : tuple2$Int$Int
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop ys : List$String
      drop ys : List$String
      drop z2 : List$tuple2$String$String
      else
      else
      let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
      let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
      let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
      let _t0 = call hoflam17 y  ; Δ{}
      let _t0 = call hoflam22 y  ; Δ{}
      let _t0 = call hoflam26 y  ; Δ{}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{y ys} · makes String
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{} · makes String
      let _t0 = call length ys  ; Δ{}
      let _t0 = callclo f $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$Int
      let _t0 = callclo f $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$tuple2$String$Int
      let _t0 = callclo f y  ; Δ{}
      let _t0 = callclo p $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
      let _t0 = callclo p y  ; Δ{}
      let _t1 = call map$$hoflamcap0 _cap0 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflamcap0$own1 _cap0 ys  ; Δ{_t0 y ys} · moves{ys} · makes List$String
      let _t10 = call mapM_$$hoflam22 z2  ; Δ{ss ts z2}
      let _t9 = closure lam$4  ; Δ{ss ts} · makes Closure
      let z2 = call zipWith$String$String$(String,String) _t9 ss ss  ; Δ{_t9 ss ts} · makes List$tuple2$String$String
      ret $tup0  ; Δ{}
      ret $tup1  ; Δ{_t2}
      ret $tup2  ; Δ{}
      ret $tup3  ; Δ{}
      ret $tup4  ; Δ{}
      ret $tup5  ; Δ{_t2}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret a  ; Δ{}
      ret b  ; Δ{}
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t10 of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1 y} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$tuple2$String$Int
      ret con Nil  ; Δ{} · makes List$tuple2$String$String
      ret con Nil  ; Δ{} · makes List$tuple2$String$tuple2$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
      ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
      ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
      ret con Nil  ; Δ{} · makes List$tuple2$tuple2$Int$Int$String
      ret if _t0 then
      ret if _t0 then
      ret putStr ""  ; Δ{}
      ret putStr ""  ; Δ{}
      ret putStr ""  ; Δ{}
    ($tup0, _) ->
    ($tup2, _) ->
    ($tup4, _) ->
    (_, $tup1) ->
    (_, $tup3) ->
    (_, $tup5) ->
    (a, b) ->
    (a, b) ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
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
    Cons y ys ->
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
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop s : String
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
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$tuple2$Int$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$tuple2$Int$Int$String _dd0  ; Δ{}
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
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t2 = + acc lo  ; Δ{}
    let _t2 = call range _t1 hi  ; Δ{} · makes List$Int
    let _t2 = callclo c lo n  ; Δ{}
    let _t2 = tuple s 1  ; Δ{} · makes heap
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
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$tuple2$Int$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$tuple2$Int$Int$String _dd1  ; Δ{}
    ret call axion_drop_tuple2$String$Int _dd0  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Just _t2  ; Δ{_t2} · moves{_t2} · makes Maybe$tuple2$String$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret con Nothing  ; Δ{} · makes Maybe$tuple2$String$Int
    ret n  ; Δ{}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{ss ts}
  ; Δ{ss ts}
  ; Δ{ss ts}
  ; Δ{ss ts}
  ; Δ{ss ts}
  ; Δ{ts}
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
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0 : List
  drop _t0 : List$tuple2$String$tuple2$Int$Int
  drop _t1 : List$String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t4 : String
  drop _t4 : String
  drop _t5 : String
  drop _t5 : String
  drop s : String
  drop z1 : List$tuple2$tuple2$Int$Int$String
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
  else
  else
  let $borrowcopy0 = call axion_copy_tuple2$Int$Int _t0  ; Δ{} · makes tuple2$Int$Int
  let $borrowcopy0 = call axion_copy_tuple2$Int$Int _t0  ; Δ{} · makes tuple2$Int$Int
  let _d1000000 = call any _t0 xs  ; Δ{_t0}
  let _d1000000 = call any$String _t0 xs  ; Δ{_t0}
  let _d1000000 = call length _t0  ; Δ{_t0}
  let _d1000000 = call length _t0  ; Δ{_t0}
  let _d1000000 = call mapMaybe _t0 xs  ; Δ{_t0} · makes List$Int
  let _d1000000 = call mapMaybe$String$Int _t0 xs  ; Δ{_t0} · makes List$Int
  let _d1000000 = call zipWith _t0 xs ys  ; Δ{_t0} · makes List
  let _d1000000 = call zipWith _t0 xs ys  ; Δ{_t0} · makes List
  let _d1000000 = call zipWith$(Int,Int)$String$((Int,Int),String) _t0 xs ys  ; Δ{_t0} · makes List$tuple2$tuple2$Int$Int$String
  let _d1000000 = call zipWith$(Int,Int)$String$((Int,Int),String) _t0 xs ys  ; Δ{_t0} · makes List$tuple2$tuple2$Int$Int$String
  let _d1000000 = call zipWith$(Int,Int)$String$((Int,Int),String)$own1_2 _t0 xs ys  ; Δ{_t0} · makes List$tuple2$tuple2$Int$Int$String
  let _d1000000 = call zipWith$(Int,Int)$String$((Int,Int),String)$own2 _t0 xs ys  ; Δ{_t0} · makes List$tuple2$tuple2$Int$Int$String
  let _d1000000 = call zipWith$String$(Int,Int)$(String,(Int,Int)) _t0 xs ys  ; Δ{_t0} · makes List$tuple2$String$tuple2$Int$Int
  let _d1000000 = putStrLn _t2  ; Δ{_t2}
  let _d1000000 = putStrLn _t5  ; Δ{_t5}
  let _d1000000 = putStrLn _t5  ; Δ{_t5}
  let _d1000000 = rtcall axion_strcat "t-" _t1  ; Δ{_t1} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_tuple2$Int$Int _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + n k  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = call length asked  ; Δ{}
  let _t0 = call length asked  ; Δ{}
  let _t0 = call zip xs ys  ; Δ{} · makes List
  let _t0 = call zip$String$(Int,Int) xs ys  ; Δ{} · makes List$tuple2$String$tuple2$Int$Int
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = case p of
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$1  ; Δ{} · makes Closure
  let _t0 = closure lam$10  ; Δ{} · makes Closure
  let _t0 = closure lam$2  ; Δ{} · makes Closure
  let _t0 = closure lam$3  ; Δ{} · makes Closure
  let _t0 = closure lam$6  ; Δ{} · makes Closure
  let _t0 = closure lam$7  ; Δ{} · makes Closure
  let _t0 = closure lam$8  ; Δ{} · makes Closure
  let _t0 = closure lam$9  ; Δ{} · makes Closure
  let _t0 = closure lam$9  ; Δ{} · makes Closure
  let _t0 = closure lam$9  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_strcat "a" "x"  ; Δ{} · makes String
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = > _t0 1  ; Δ{}
  let _t1 = call fst$Int$Int $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
  let _t1 = call snd$Int$Int $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0}
  let _t1 = case p of
  let _t1 = con Cons s _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = con Cons s _t0  ; Δ{}
  let _t1 = rtcall axion_strcat "b" "y"  ; Δ{_t0} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = call length _t1  ; Δ{_t1}
  let _t2 = call length _t1  ; Δ{}
  let _t2 = call range 0 _t1  ; Δ{} · makes List$Int
  let _t2 = call range 0 _t1  ; Δ{} · makes List$Int
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$String
  let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{} · makes String
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t3 = case p of
  let _t3 = case p of
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$String
  let _t4 = rtcall axion_strcat " " _t3  ; Δ{_t2} · makes String
  let _t4 = rtcall axion_strcat " " _t3  ; Δ{_t2} · makes String
  let _t4 = tuple 1 20  ; Δ{ss} · makes heap
  let _t5 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
  let _t5 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
  let _t5 = tuple 2 21  ; Δ{_t4 ss} · makes heap
  let _t6 = con Nil  ; Δ{_t4 _t5 ss} · makes List$tuple2$Int$Int
  let _t7 = con Cons _t5 _t6  ; Δ{_t4 _t5 _t6 ss} · moves{_t5 _t6} · makes List$tuple2$Int$Int
  let _t8 = call mapM_$$hoflam17 z1  ; Δ{ss ts z1}
  let ss = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$String
  let toks = call map$$hoflamcap0$own1 n _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let toks = call map$$hoflamcap0$own1 n _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let ts = con Cons _t4 _t7  ; Δ{_t4 _t7 ss} · moves{_t4 _t7} · makes List$tuple2$Int$Int
  let z1 = call zip$(Int,Int)$String ts ss  ; Δ{ss ts} · makes List$tuple2$tuple2$Int$Int$String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret > _t2 5  ; Δ{}
  ret > _t2 5  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call hoflam20 eta$1 eta$2  ; Δ{} · makes tuple2$String$String
  ret call hoflam24 eta$4  ; Δ{} · makes Maybe$tuple2$String$Int
  ret call zip$(Int,Int)$String$own0_1 asked toks  ; Δ{toks} · moves{toks} · makes List$tuple2$tuple2$Int$Int$String
  ret call zip$(Int,Int)$String$own1 asked toks  ; Δ{toks} · moves{toks} · makes List$tuple2$tuple2$Int$Int$String
  ret case _t8 of
  ret case p of
  ret case p of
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
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Just 1  ; Δ{} · makes Maybe$Int
  ret con Just 1  ; Δ{} · makes Maybe$Int
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret tuple a b  ; Δ{} · makes heap
  ret tuple a b  ; Δ{} · makes heap
  ret tuple a b  ; Δ{} · makes heap
  ret tuple a b  ; Δ{} · makes heap
  ret tuple a b  ; Δ{} · makes heap
  ret tuple a b  ; Δ{} · makes heap
any p xs  =
any$String p xs  =
anyOf xs  =
anyOf$String xs  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_List$tuple2$String$Int _p  =
axion_drop_List$tuple2$String$String _p  =
axion_drop_List$tuple2$String$tuple2$Int$Int _p  =
axion_drop_List$tuple2$tuple2$Int$Int$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$tuple2$String$Int _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple2$String$tuple2$Int$Int _p  =
axion_drop_tuple2$tuple2$Int$Int$String _p  =
fst$Int$Int p  =
given n asked  =
given$own1 n asked  =
hoflam17 p  =
hoflam20 a b  =
hoflam22 p  =
hoflam24 s  =
hoflam26 p  =
hoflamcap0 n k  =
lam$0 [env ]a b  =
lam$1 [env ]a b  =
lam$10 [env ]a b  =
lam$2 [env ]s  =
lam$3 [env ]s  =
lam$4 [env ]eta$1 eta$2  =
lam$5 [env ]eta$4  =
lam$6 [env ]s  =
lam$7 [env ]a b  =
lam$8 [env ]s  =
lam$9 [env ]a b  =
length xs  =
main  =
map$$hoflamcap0 _cap0 xs  =
map$$hoflamcap0$own1 _cap0 xs  =
mapM_$$hoflam17 xs  =
mapM_$$hoflam22 xs  =
mapM_$$hoflam26 xs  =
mapMaybe f xs  =
mapMaybe$String$(String,Int) f xs  =
mapMaybe$String$Int f xs  =
pairUp xs ys  =
pairUp$String$(Int,Int) xs ys  =
pairs xs ys  =
pairs$(Int,Int)$String xs ys  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =
sizes xs  =
sizes$String xs  =
snd$Int$Int p  =
zip xs ys  =
zip$(Int,Int)$String xs ys  =
zip$(Int,Int)$String$own0_1 xs ys  =
zip$(Int,Int)$String$own1 xs ys  =
zip$String$(Int,Int) xs ys  =
zipWith f xs ys  =
zipWith$(Int,Int)$String$((Int,Int),String) f xs ys  =
zipWith$(Int,Int)$String$((Int,Int),String)$own1 f xs ys  =
zipWith$(Int,Int)$String$((Int,Int),String)$own1_2 f xs ys  =
zipWith$(Int,Int)$String$((Int,Int),String)$own2 f xs ys  =
zipWith$String$(Int,Int)$(String,(Int,Int)) f xs ys  =
zipWith$String$String$(String,String) f xs ys  =

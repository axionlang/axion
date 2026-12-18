










































                      drop _t46 : List$String
                      drop _t47 : String
                      let _d1000000 = putStrLn _t47  ; Δ{_t47}
                      let _t39 = rtcall axion_strcat "x" ""  ; Δ{} · makes String
                      let _t40 = rtcall axion_strcat "y" ""  ; Δ{_t39} · makes String
                      let _t41 = rtcall axion_strcat "x" ""  ; Δ{_t39 _t40} · makes String
                      let _t42 = con Nil  ; Δ{_t39 _t40 _t41} · makes List$String
                      let _t43 = con Cons _t41 _t42  ; Δ{_t39 _t40 _t41 _t42} · moves{_t41 _t42} · makes List$String
                      let _t44 = con Cons _t40 _t43  ; Δ{_t39 _t40 _t43} · moves{_t40 _t43} · makes List$String
                      let _t45 = con Cons _t39 _t44  ; Δ{_t39 _t44} · moves{_t39 _t44} · makes List$String
                      let _t46 = call setToList$String$own0 s  ; Δ{s} · moves{s} · makes List$String
                      let _t47 = rtcall axion_str_join "," _t46  ; Δ{_t46} · makes String
                      let s = call setFromList$String _t45  ; Δ{_t45} · moves{_t45} · makes Set$String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t37 : String
                  let _t31 = con Nil  ; Δ{} · makes List$Int
                  let _t32 = con Cons 3 _t31  ; Δ{_t31} · moves{_t31} · makes List$Int
                  let _t33 = con Cons 2 _t32  ; Δ{_t32} · moves{_t32} · makes List$Int
                  let _t34 = con Cons 1 _t33  ; Δ{_t33} · moves{_t33} · makes List$Int
                  let _t35 = con MkBag _t34  ; Δ{_t34} · moves{_t34} · makes Bag$Int
                  let _t36 = call bagLen$Int _t35  ; Δ{_t35} · moves{_t35}
                  let _t37 = call show$Int _t36  ; Δ{} · makes String
                  let _t38 = putStrLn _t37  ; Δ{_t37}
                  ret case _t38 of
                _ ->
              drop _t28 : List$String
              drop _t29 : String
              let _t22 = rtcall axion_strcat "k" "2"  ; Δ{} · makes String
              let _t23 = rtcall axion_strcat "k" "1"  ; Δ{_t22} · makes String
              let _t24 = call mapEmpty  ; Δ{_t22 _t23} · makes Map
              let _t25 = call mapInsert$String$Int _t23 1 _t24  ; Δ{_t22 _t23 _t24} · moves{_t23 _t24} · makes Map$String$Int
              let _t26 = call mapInsert$String$Int _t22 2 _t25  ; Δ{_t22 _t25} · moves{_t22 _t25} · makes Map$String$Int
              let _t27 = con MkTally _t26 0  ; Δ{_t26} · moves{_t26} · makes Tally$String
              let _t28 = call tallyKeys$String _t27  ; Δ{_t27} · moves{_t27} · makes List$String
              let _t29 = rtcall axion_str_join "," _t28  ; Δ{_t28} · makes String
              let _t30 = putStrLn _t29  ; Δ{_t29}
              ret case _t30 of
            _ ->
          drop _t20 : String
          drop k2 : String
          drop l : List$Int
          drop l : List$String
          drop m
          drop m
          drop m : Maybe$List$Int
          drop m : Maybe$List$String
          let _d1000000 = call length l  ; Δ{l}
          let _d1000000 = call length l  ; Δ{l}
          let _t17 = con Nothing  ; Δ{} · makes Maybe$List$Int
          let _t18 = con MkOpt _t17  ; Δ{_t17} · moves{_t17} · makes Opt$Int
          let _t19 = call optLen$Int _t18  ; Δ{_t18} · moves{_t18}
          let _t20 = call show$Int _t19  ; Δ{} · makes String
          let _t21 = putStrLn _t20  ; Δ{_t20}
          let _t7 = call mapInsert$String$Int k v r  ; Δ{k2 l r v2} · moves{r} · makes Map$String$Int
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret call mapBalance$String$Int k2 v2 l _t7  ; Δ{_t7 k2 l v2} · moves{_t7 k2 l v2} · makes Map$String$Int
          ret case _t21 of
          ret con MapBin h k v l r  ; Δ{l r v2} · moves{l r}
        Just l ->
        Just l ->
        Nothing ->
        Nothing ->
        _ ->
        else
        let _t4 = call mapInsert$String$Int k v l  ; Δ{k2 l r v2} · moves{l} · makes Map$String$Int
        let _t4 = call mapNode$String$Int k v l rl  ; Δ{rk rl rr rv} · moves{rl} · makes Map$String$Int
        let _t4 = call mapNode$String$Int k v lr r  ; Δ{lk ll lr lv} · moves{lr} · makes Map$String$Int
        let _t5 = rtcall axion_str_cmp k2 k  ; Δ{k2 l r v2}
        let _t6 = < _t5 0  ; Δ{k2 l r v2}
        ret call mapBalance$String$Int k2 v2 _t4 r  ; Δ{_t4 k2 r v2} · moves{_t4 k2 r v2} · makes Map$String$Int
        ret call mapNode$String$Int lk lv ll _t4  ; Δ{_t4 lk ll lv} · moves{_t4 lk ll lv} · makes Map$String$Int
        ret call mapNode$String$Int rk rv _t4 rr  ; Δ{_t4 rk rr rv} · moves{_t4 rk rr rv} · makes Map$String$Int
        ret call mapRotLR$String$Int k v rk rv l rl rr  ; Δ{rk rl rr rv} · moves{rk rl rr rv} · makes Map$String$Int
        ret call mapRotRL$String$Int k v lk lv ll lr r  ; Δ{lk ll lr lv} · moves{lk ll lr lv} · makes Map$String$Int
        ret if _t6 then
      drop _t15 : String
      drop b
      drop b
      drop l
      drop l
      drop lr
      drop lr
      drop m
      drop m : List$Int
      drop m : List$String
      drop m : Map$String$Int
      drop m : Map$String$Int
      drop m : Map$String$Int
      drop o
      drop o
      drop r
      drop r
      drop rl
      drop rl
      drop s
      drop s
      drop t
      drop xs
      drop xs
      else
      else
      else
      let $borrowcopy0 = rtcall axion_strcat k ""  ; Δ{_t0} · makes String
      let _d1000000 = call length m  ; Δ{m}
      let _d1000000 = call length m  ; Δ{m}
      let _d1000000 = call mapKeys$String m  ; Δ{m} · makes List$String
      let _d1000000 = call mapKeys$String m  ; Δ{m} · makes List$String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call mapInsert$String$Int x 0 m  ; Δ{m} · moves{m} · makes Map$String$Int
      let _t0 = call mapKeysAcc$String r acc  ; Δ{} · makes List$String
      let _t0 = call setInsert$String x s  ; Δ{rest x} · moves{x} · makes Set$String
      let _t0 = con MapTip  ; Δ{m}
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$String$Int
      let _t1 = call mapHeight ll  ; Δ{lk ll lr lv}
      let _t1 = call mapHeight rr  ; Δ{rk rl rr rv}
      let _t1 = call mapNode$String$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      let _t1 = call mapNode$String$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      let _t1 = con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$String
      let _t1 = con MapTip  ; Δ{m}
      let _t10 = con Nil  ; Δ{_t9} · makes List$String
      let _t11 = con Cons _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9} · makes List$String
      let _t12 = con Just _t11  ; Δ{_t11} · moves{_t11} · makes Maybe$List$String
      let _t13 = con MkOpt _t12  ; Δ{_t12} · moves{_t12} · makes Opt$String
      let _t14 = call optLen$String _t13  ; Δ{_t13} · moves{_t13}
      let _t15 = call show$Int _t14  ; Δ{} · makes String
      let _t16 = putStrLn _t15  ; Δ{_t15}
      let _t2 = call mapHeight lr  ; Δ{lk ll lr lv}
      let _t2 = call mapHeight rl  ; Δ{rk rl rr rv}
      let _t2 = call mapNode$String$Int k v l ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$String$Int
      let _t2 = call mapNode$String$Int lk lv ll ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$String$Int
      let _t2 = rtcall axion_str_cmp k k2  ; Δ{k2 l r v2}
      let _t3 = < _t1 _t2  ; Δ{lk ll lr lv}
      let _t3 = < _t1 _t2  ; Δ{rk rl rr rv}
      let _t3 = < _t2 0  ; Δ{k2 l r v2}
      let _t3 = call mapNode$String$Int k v mr r  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$String$Int
      let _t3 = call mapNode$String$Int rk rv mr rr  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$String$Int
      let _t9 = rtcall axion_strcat "c" ""  ; Δ{} · makes String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret acc  ; Δ{}
      ret call mapKeys$String m  ; Δ{} · makes List$String
      ret call mapKeysAcc$String l _t1  ; Δ{_t1} · moves{_t1} · makes List$String
      ret call mapNode$String$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      ret call mapNode$String$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$String$Int
      ret call mapNode$String$Int k v l r  ; Δ{} · makes Map$String$Int
      ret call mapNode$String$Int lk lv ll _t1  ; Δ{_t1} · moves{_t1} · makes Map$String$Int
      ret call mapNode$String$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$String$Int
      ret call mapNode$String$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$String$Int
      ret call mapNode$String$Int rk rv _t1 rr  ; Δ{_t1} · moves{_t1} · makes Map$String$Int
      ret call mapRotL$String$Int k v l r  ; Δ{} · makes Map$String$Int
      ret call setFromListAcc$String rest _t0  ; Δ{_t0 rest} · moves{_t0 rest} · makes Set$String
      ret case _t16 of
      ret case m of
      ret case m of
      ret con MapBin 1 k v _t0 _t1  ; Δ{}
      ret con MkSet _t0  ; Δ{_t0} · moves{_t0}
      ret h  ; Δ{}
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret s  ; Δ{}
    Cons x rest ->
    Cons y ys ->
    MapBin _ k _ l r ->
    MapBin _ lk lv ll lr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ rk rv rl rr ->
    MapBin h _ _ _ _ ->
    MapBin h k2 v2 l r ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MkBag m ->
    MkBag m ->
    MkOpt m ->
    MkOpt m ->
    MkSet m ->
    MkSet m ->
    MkSet m ->
    MkTally m _ ->
    Nil ->
    Nil ->
    _ ->
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+24  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+32  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Map _dd0  ; Δ{}
    let _dd2 = loadraw _p+32  ; Δ{}
    let _dd2 = loadraw _p+32  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd3 = call axion_drop_Map _dd1  ; Δ{}
    let _dd3 = call axion_drop_Map$String$Int _dd1  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = + hl 1  ; Δ{}
    let _t3 = < _t2 hr  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_Map _dd1  ; Δ{}
    ret call axion_drop_Map _dd2  ; Δ{}
    ret call axion_drop_Map$String$Int _dd2  ; Δ{}
    ret call mapRotR$String$Int k v l r  ; Δ{} · makes Map$String$Int
    ret hl  ; Δ{}
    ret hr  ; Δ{}
    ret if _t3 then
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{lk ll lr lv}
  ; Δ{m}
  ; Δ{m}
  ; Δ{rk rl rr rv}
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
  drop _t7 : String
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
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_free _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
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
  let _t0 = + hr 1  ; Δ{}
  let _t0 = < hl hr  ; Δ{}
  let _t0 = con MapTip  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_strcat "a" "1"  ; Δ{} · makes String
  let _t1 = < _t0 hl  ; Δ{}
  let _t1 = con MkSet _t0  ; Δ{}
  let _t1 = if _t0 then
  let _t1 = rtcall axion_strcat "b" "2"  ; Δ{_t0} · makes String
  let _t2 = + 1 _t1  ; Δ{}
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$String
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$String
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$String
  let _t5 = con MkBag _t4  ; Δ{_t4} · moves{_t4} · makes Bag$String
  let _t6 = call bagLen$String _t5  ; Δ{_t5} · moves{_t5}
  let _t7 = call show$Int _t6  ; Δ{} · makes String
  let _t8 = putStrLn _t7  ; Δ{_t7}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_drop_List _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$String _dd0  ; Δ{}
  ret call axion_drop_Map _dd0  ; Δ{}
  ret call axion_drop_Map _dd0  ; Δ{}
  ret call axion_drop_Map$String$Int _dd0  ; Δ{}
  ret call axion_drop_Map$String$Int _dd0  ; Δ{}
  ret call axion_drop_Maybe$List$Int _dd0  ; Δ{}
  ret call axion_drop_Maybe$List$String _dd0  ; Δ{}
  ret call mapKeysAcc$String m _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call setFromListAcc$String xs _t1  ; Δ{} · makes Set$String
  ret case _t8 of
  ret case b of
  ret case b of
  ret case l of
  ret case lr of
  ret case m of
  ret case m of
  ret case m of
  ret case o of
  ret case o of
  ret case r of
  ret case rl of
  ret case s of
  ret case s of
  ret case s of
  ret case t of
  ret case xs of
  ret case xs of
  ret con MapBin _t2 k v l r  ; Δ{} · makes Map$String$Int
  ret con MapTip  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd5 then
  ret if _dd5 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Bag _p  =
axion_drop_Bag$Int _p  =
axion_drop_Bag$String _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Map _p  =
axion_drop_Map$String _p  =
axion_drop_Map$String$Int _p  =
axion_drop_Maybe$List$Int _p  =
axion_drop_Maybe$List$String _p  =
axion_drop_Opt _p  =
axion_drop_Opt$Int _p  =
axion_drop_Opt$String _p  =
axion_drop_Set _p  =
axion_drop_Set$String _p  =
axion_drop_Tally _p  =
axion_drop_Tally$String _p  =
bagLen$Int b  =
bagLen$String b  =
length xs  =
main  =
mapBalance$String$Int k v l r  =
mapEmpty  =
mapHeight m  =
mapInsert$String$Int k v m  =
mapKeys$String m  =
mapKeysAcc$String m acc  =
mapNode$String$Int k v l r  =
mapRotL$String$Int k v l r  =
mapRotLR$String$Int k v rk rv l rl rr  =
mapRotR$String$Int k v l r  =
mapRotRL$String$Int k v lk lv ll lr r  =
optLen$Int o  =
optLen$String o  =
setFromList$String xs  =
setFromListAcc$String xs s  =
setInsert$String x s  =
setToList$String s  =
setToList$String$own0 s  =
show$Int x  =
tallyKeys$String t  =

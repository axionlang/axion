
























            drop rest : List$tuple2$String$Value
            drop rest : List$tuple2$String$Value
            drop val : Value
            drop val : Value
            let _t3 = call copyValue val  ; Δ{kv rest} · makes Value
            let _t3 = call readValue val  ; Δ{} · makes Value
            let _t3 = call readValue$own0 val  ; Δ{kv rest} · makes Value
            ret call lookupLent k rest  ; Δ{} · makes Either$String$Value
            ret call lookupLent$own1 k rest  ; Δ{kv rest} · moves{rest} · makes Either$String$Value
            ret call lookupOwn k rest  ; Δ{kv rest} · moves{rest} · makes Either$String$Value
            ret con Right _t3  ; Δ{_t3 kv} · moves{_t3} · makes Either$String$Value
            ret con Right _t3  ; Δ{_t3 kv} · moves{_t3} · makes Either$String$Value
            ret con Right _t3  ; Δ{_t3} · moves{_t3} · makes Either$String$Value
            ret x  ; Δ{}
            ret y  ; Δ{}
          drop key : String
          drop key : String
          drop kv : tuple2$String$Value skip{0 1}
          drop kv : tuple2$String$Value skip{0 1}
          drop p : tuple2$Int$Int
          drop p : tuple2$String$String skip{0 1}
          drop v
          drop v : Value
          drop x : String
          drop y : String
          else
          else
          else
          else
          let _d1000000 = rtcall axion_strcat x y  ; Δ{p} · makes String
          let _t0 = < x y  ; Δ{}
          let _t1 = rtcall axion_str_cmp key k  ; Δ{kv rest}
          let _t1 = rtcall axion_str_cmp key k  ; Δ{kv rest}
          let _t1 = rtcall axion_str_cmp key k  ; Δ{}
          let _t2 = == _t1 0  ; Δ{kv rest}
          let _t2 = == _t1 0  ; Δ{kv rest}
          let _t2 = == _t1 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
          ret if _t0 then
          ret if _t2 then
          ret if _t2 then
          ret if _t2 then
          ret n  ; Δ{}
          ret n  ; Δ{}
        (key, val) ->
        (key, val) ->
        (key, val) ->
        (x, y) ->
        (x, y) ->
        IntV n ->
        IntV n ->
        StrV s ->
        StrV s ->
      drop b
      drop b
      drop env
      drop env
      drop env
      drop env
      drop r
      drop r : Either$String$Value
      drop s : String
      drop s : String
      drop v
      drop v
      drop v
      drop v
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t0 = rtcall axion_strcat "unbound: " k  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "unbound: " k  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "unbound: " k  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat s ""  ; Δ{s} · makes String
      let _t0 = rtcall axion_strcat s ""  ; Δ{s} · makes String
      let _t0 = rtcall axion_strcat s ""  ; Δ{} · makes String
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_Value _dd0  ; Δ{}
      ret case kv of
      ret case kv of
      ret case kv of
      ret case p of
      ret case p of
      ret case v of
      ret case v of
      ret con IntV n  ; Δ{} · makes Value
      ret con IntV n  ; Δ{} · makes Value
      ret con IntV n  ; Δ{} · makes Value
      ret con Left _t0  ; Δ{_t0} · moves{_t0} · makes Either$String$Value
      ret con Left _t0  ; Δ{_t0} · moves{_t0} · makes Either$String$Value
      ret con Left _t0  ; Δ{_t0} · moves{_t0} · makes Either$String$Value
      ret con StrV _t0  ; Δ{_t0} · moves{_t0} · makes Value
      ret con StrV _t0  ; Δ{_t0} · moves{_t0} · makes Value
      ret con StrV _t0  ; Δ{_t0} · moves{_t0} · makes Value
    Both p ->
    Both p ->
    Cons kv rest ->
    Cons kv rest ->
    Cons kv rest ->
    IntV n ->
    IntV n ->
    IntV n ->
    Left e ->
    Left e ->
    Nil ->
    Nil ->
    Nil ->
    Right v ->
    Right v ->
    StrV s ->
    StrV s ->
    StrV s ->
    drop _t9 : String
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = == _tag 1  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Value _dd0  ; Δ{}
    let _dd2 = loadraw _p+8  ; Δ{}
    let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call env i  ; Δ{} · makes List$tuple2$String$Value
    let _t10 = - i 1  ; Δ{}
    let _t11 = + acc a  ; Δ{}
    let _t12 = + _t11 b  ; Δ{}
    let _t13 = + _t12 c  ; Δ{}
    let _t14 = tuple i 1  ; Δ{} · makes heap
    let _t15 = con Both _t14  ; Δ{_t14} · moves{_t14} · makes Both$Int
    let _t16 = call larger _t15  ; Δ{_t15} · moves{_t15}
    let _t17 = + _t13 _t16  ; Δ{}
    let _t2 = call lookupOwn "c" _t1  ; Δ{_t1} · moves{_t1} · makes Either$String$Value
    let _t3 = call env i  ; Δ{} · makes List$tuple2$String$Value
    let _t4 = call lookupLent$own1 "c" _t3  ; Δ{_t3} · moves{_t3} · makes Either$String$Value
    let _t5 = rtcall axion_strcat "p" ""  ; Δ{} · makes String
    let _t6 = rtcall axion_strcat "q" ""  ; Δ{_t5} · makes String
    let _t7 = tuple _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes heap
    let _t8 = con Both _t7  ; Δ{_t7} · moves{_t7} · makes Both$String
    let _t9 = call joinBoth _t8  ; Δ{_t8} · moves{_t8} · makes String
    let a = call found$own0 _t2  ; Δ{_t2} · moves{_t2}
    let b = call found$own0 _t4  ; Δ{_t4} · moves{_t4}
    let c = rtcall axion_str_len _t9  ; Δ{_t9}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$tuple2$String$Value _dd1  ; Δ{}
    ret call rounds _t10 _t17  ; Δ{}
    ret if _dd1 then
  ; Δ{kv rest}
  ; Δ{kv rest}
  ; Δ{kv rest}
  ; Δ{kv rest}
  ; Δ{p}
  ; Δ{p}
  ; Δ{v}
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
  drop _t1 : String
  else
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t1  ; Δ{_t1}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_Value _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = == _tag 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = == _tag 0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == i 0  ; Δ{}
  let _t0 = call rounds 100 0  ; Δ{}
  let _t0 = rtcall axion_strcat "a" ""  ; Δ{} · makes String
  let _t1 = call show$Int _t0  ; Δ{} · makes String
  let _t1 = rtcall axion_strcat "x" ""  ; Δ{_t0} · makes String
  let _t10 = tuple _t8 _t9  ; Δ{_t3 _t7 _t8 _t9} · moves{_t8 _t9} · makes heap
  let _t11 = con Nil  ; Δ{_t10 _t3 _t7} · makes List$tuple2$String$Value
  let _t12 = con Cons _t10 _t11  ; Δ{_t10 _t11 _t3 _t7} · moves{_t10 _t11} · makes List$tuple2$String$Value
  let _t13 = con Cons _t7 _t12  ; Δ{_t12 _t3 _t7} · moves{_t12 _t7} · makes List$tuple2$String$Value
  let _t2 = con StrV _t1  ; Δ{_t0 _t1} · moves{_t1} · makes Value
  let _t3 = tuple _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes heap
  let _t4 = rtcall axion_strcat "b" ""  ; Δ{_t3} · makes String
  let _t5 = rtcall axion_strcat "y" ""  ; Δ{_t3 _t4} · makes String
  let _t6 = con StrV _t5  ; Δ{_t3 _t4 _t5} · moves{_t5} · makes Value
  let _t7 = tuple _t4 _t6  ; Δ{_t3 _t4 _t6} · moves{_t4 _t6} · makes heap
  let _t8 = rtcall axion_strcat "c" ""  ; Δ{_t3 _t7} · makes String
  let _t9 = con IntV n  ; Δ{_t3 _t7 _t8} · makes Value
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  ret call axion_drop_tuple2$String$String _dd0  ; Δ{}
  ret case b of
  ret case b of
  ret case env of
  ret case env of
  ret case env of
  ret case r of
  ret case r of
  ret case v of
  ret case v of
  ret case v of
  ret con Cons _t3 _t13  ; Δ{_t13 _t3} · moves{_t13 _t3} · makes List$tuple2$String$Value
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd4 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Both$Int _p  =
axion_drop_Both$String _p  =
axion_drop_Either$String _p  =
axion_drop_Either$String$Value _p  =
axion_drop_List _p  =
axion_drop_List$tuple2$String$Value _p  =
axion_drop_Value _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$String$String _p  =
axion_drop_tuple2$String$Value _p  =
copyValue v  =
env n  =
found r  =
found$own0 r  =
joinBoth b  =
larger b  =
lookupLent k env  =
lookupLent$own1 k env  =
lookupOwn k env  =
main  =
readValue v  =
readValue$own0 v  =
rounds i acc  =
show$Int x  =

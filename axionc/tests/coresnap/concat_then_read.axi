


















                  drop _t39 : String
                  let _d1000000 = putStrLn _t39  ; Δ{_t39}
                  let _t39 = call greet "hi"  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t31 : String
              drop _t35 : String
              drop _t36 : String
              drop _t37 : String
              let _t28 = 1  ; Δ{}
              let _t29 = call mk 2  ; Δ{} · makes List$Int
              let _t30 = call pick$own1 _t28 _t29  ; Δ{_t29} · moves{_t29}
              let _t31 = showInt _t30  ; Δ{} · makes String
              let _t32 = 0  ; Δ{_t31}
              let _t33 = call mk 2  ; Δ{_t31} · makes List$Int
              let _t34 = call pick$own1 _t32 _t33  ; Δ{_t31 _t33} · moves{_t33}
              let _t35 = showInt _t34  ; Δ{_t31} · makes String
              let _t36 = rtcall axion_strcat " " _t35  ; Δ{_t31 _t35} · makes String
              let _t37 = rtcall axion_strcat _t31 _t36  ; Δ{_t31 _t36} · makes String
              let _t38 = putStrLn _t37  ; Δ{_t37}
              ret case _t38 of
            _ ->
          drop _t22 : String
          drop _t24 : String
          drop _t25 : String
          drop _t26 : String
          drop a : List$Int
          let _t20 = call mk 1  ; Δ{a} · makes List$Int
          let _t21 = call joinThenSum$own1 a _t20  ; Δ{_t20 a} · moves{_t20}
          let _t22 = showInt _t21  ; Δ{a} · makes String
          let _t23 = call length a  ; Δ{_t22 a}
          let _t24 = showInt _t23  ; Δ{_t22} · makes String
          let _t25 = rtcall axion_strcat " " _t24  ; Δ{_t22 _t24} · makes String
          let _t26 = rtcall axion_strcat _t22 _t25  ; Δ{_t22 _t25} · makes String
          let _t27 = putStrLn _t26  ; Δ{_t26}
          let a = call mk 4  ; Δ{} · makes List$Int
          ret case _t27 of
        _ ->
        ret 1  ; Δ{}
        ret call any$$hoflam10 ys  ; Δ{}
      drop _t10 : String
      drop _t14 : String
      drop _t15 : String
      drop _t16 : String
      drop _t17 : String
      drop _t18 : String
      drop _t8 : String
      drop evs : List$Int
      drop tail : List$Int
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      else
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t10 = showInt _t9  ; Δ{_t8 first more} · makes String
      let _t11 = call sum$own0 first  ; Δ{_t10 _t8 first more} · moves{first}
      let _t12 = call sum$own0 more  ; Δ{_t10 _t8 more} · moves{more}
      let _t13 = + _t11 _t12  ; Δ{_t10 _t8}
      let _t14 = showInt _t13  ; Δ{_t10 _t8} · makes String
      let _t15 = rtcall axion_strcat " " _t14  ; Δ{_t10 _t14 _t8} · makes String
      let _t16 = rtcall axion_strcat _t10 _t15  ; Δ{_t10 _t15 _t8} · makes String
      let _t17 = rtcall axion_strcat " " _t16  ; Δ{_t16 _t8} · makes String
      let _t18 = rtcall axion_strcat _t8 _t17  ; Δ{_t17 _t8} · makes String
      let _t19 = putStrLn _t18  ; Δ{_t18}
      let _t5 = call copy~$List$Int more  ; Δ{evs first more} · makes List$Int
      let _t6 = call copy~$List$Int first  ; Δ{_t5 evs first more} · makes List$Int
      let _t7 = call length evs  ; Δ{evs first more tail}
      let _t8 = showInt _t7  ; Δ{first more tail} · makes String
      let _t9 = call length tail  ; Δ{_t8 first more tail}
      let more = call mk 2  ; Δ{evs first} · makes List$Int
      let tail = call append _t5 _t6  ; Δ{_t5 _t6 evs first more} · moves{_t5 _t6} · makes List$Int
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t19 of
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret if _t0 then
      ret ys  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop _t3 : List$Int
    drop _t3 : List$Int
    drop xs : List$Int
    drop xs : List$Int
    let _d1000000 = call length xs  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t0 = call copy~$List$Int xs  ; Δ{} · makes List$Int
    let _t0 = call copy~$List$Int xs  ; Δ{} · makes List$Int
    let _t1 = con Nil  ; Δ{_t0} · makes List$Int
    let _t1 = con Nil  ; Δ{_t0} · makes List$Int
    let _t2 = - n 1  ; Δ{}
    let _t2 = con Cons 9 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
    let _t2 = con Cons 9 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
    let _t3 = call append _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$Int
    let _t3 = call append _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$Int
    let _t3 = call mk _t2  ; Δ{} · makes List$Int
    let _t4 = call length _t3  ; Δ{_t3}
    let _t4 = call length _t3  ; Δ{_t3}
    let _t5 = call length xs  ; Δ{}
    let _t5 = call length xs  ; Δ{}
    ret "left read"  ; Δ{evs first}
    ret "no"  ; Δ{evs first}
    ret + _t4 _t5  ; Δ{}
    ret + _t4 _t5  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret _d1000000  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call length xs  ; Δ{}
    ret con Cons n _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
  ; Δ{evs first}
  ; Δ{evs first}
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
  drop _t0 : String
  drop both : List$Int
  drop both : List$Int
  drop t : String
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let _d1000000 = rtcall axion_strcat t _t0  ; Δ{_t0 t} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call <=$Int n 0  ; Δ{}
  let _t0 = call copy~$List$Int first  ; Δ{first} · makes List$Int
  let _t0 = call copy~$List$Int xs  ; Δ{} · makes List$Int
  let _t0 = call copy~$List$Int xs  ; Δ{} · makes List$Int
  let _t0 = rtcall axion_strcat " " s  ; Δ{t} · makes String
  let _t1 = call copy~$List$Int ys  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int ys  ; Δ{_t0} · makes List$Int
  let _t1 = call mk 2  ; Δ{_t0 first} · makes List$Int
  let _t2 = call any$$hoflam10 first  ; Δ{evs first}
  let _t2 = call length both  ; Δ{both}
  let _t2 = call length both  ; Δ{both}
  let _t3 = * _t2 100  ; Δ{}
  let _t3 = * _t2 100  ; Δ{}
  let _t3 = if _t2 then
  let _t4 = call sum xs  ; Δ{}
  let _t4 = call sum xs  ; Δ{}
  let _t4 = putStrLn _t3  ; Δ{evs first}
  let _t5 = + _t3 _t4  ; Δ{}
  let _t5 = + _t3 _t4  ; Δ{}
  let _t6 = call sum ys  ; Δ{}
  let _t6 = call sum$own0 ys  ; Δ{}
  let both = call append _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Int
  let both = call append _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Int
  let evs = call append _t0 _t1  ; Δ{_t0 _t1 first} · moves{_t0 _t1} · makes List$Int
  let first = call mk 3  ; Δ{} · makes List$Int
  let t = rtcall axion_strcat s "!"  ; Δ{} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret + _t5 _t6  ; Δ{}
  ret + _t5 _t6  ; Δ{}
  ret == m 2  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call le$Int x y  ; Δ{}
  ret case _t4 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if c then
  ret if c then
  ret rtcall axion_array_free _p  ; Δ{}
<=$Int x y  =
any$$hoflam10 xs  =
append xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
copy~$List$Int x  =
greet s  =
hoflam10 m  =
joinThenSum xs ys  =
joinThenSum$own1 xs ys  =
le$Int x y  =
length xs  =
main  =
mk n  =
pick c xs  =
pick$own1 c xs  =
sum xs  =
sum$own0 xs  =

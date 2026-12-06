





                ret "bad pid"  ; Δ{}
                ret "pid ok"  ; Δ{}
              else
              let _t15 = ffi getpid [->i32]  ; Δ{}
              let _t16 = > _t15 0  ; Δ{}
              let _t17 = if _t16 then
              ret putStrLn _t17  ; Δ{}
            _ ->
            let _t10 = ffi rand [->i32]  ; Δ{}
            let _t11 = ffi rand [->i32]  ; Δ{}
            ret "each mention calls"  ; Δ{}
            ret "same"  ; Δ{}
            ret 1  ; Δ{}
            ret call /=$Int _t10 _t11  ; Δ{}
          else
          else
          let _t12 = if _t9 then
          let _t13 = if _t12 then
          let _t14 = putStrLn _t13  ; Δ{}
          let _t7 = ffi rand [->i32]  ; Δ{}
          let _t8 = ffi rand [->i32]  ; Δ{}
          let _t9 = call /=$Int _t7 _t8  ; Δ{}
          ret case _t14 of
        _ ->
        ret "a let keeps one result"  ; Δ{}
        ret "differ"  ; Δ{}
      else
      let _t4 = == c c  ; Δ{}
      let _t5 = if _t4 then
      let _t6 = putStrLn _t5  ; Δ{}
      ret case _t6 of
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "differ"  ; Δ{}
    ret "same seed, same number"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
   --> axionc/tests/fixtures/ffi_nullary.axi:10:7
   |
   |       ^^^^^^^^^^^^ write the call as a statement of a `do` block (`x <- e` for a result you use)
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
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = ffi rand [->i32]  ; Δ{}
  let _t0 = ffi rand [->i32]  ; Δ{}
  let _t1 = == a b  ; Δ{}
  let _t2 = if _t1 then
  let _t3 = putStrLn _t2  ; Δ{}
  let a = call firstAfter 5  ; Δ{}
  let b = call firstAfter 5  ; Δ{}
  let c = _t0  ; Δ{}
  let u = ffi srand s [u32->void]  ; Δ{}
  ret == x y  ; Δ{}
  ret _t0  ; Δ{}
  ret case _t3 of
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
/=$Int x y  =
10 |   let u = srand s in
axion_drop_Array _p  =
axion_drop_List _p  =
eq$Int x y  =
firstAfter s  =
hint[AX0922]: `u` is never used: it only orders an effect
main  =

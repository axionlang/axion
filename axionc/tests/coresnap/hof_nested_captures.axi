


























      drop _t4 : String
      let _d1000000 = putStrLn _t4  ; Δ{_t4}
      let _t3 = call digits$$hoflam10 5  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      ret _d1000000  ; Δ{}
    _ ->
    drop _t1
    drop _t1
    drop _t1
    drop _t1
    drop _t2
    drop _t2
    drop _t2
    drop _t2
    let _d1000000 = call hoflamcap0 _t1 _cap1 0  ; Δ{_t1}
    let _d1000000 = call hoflamcap0 _t1 _cap1_2 0  ; Δ{_t1}
    let _d1000000 = call hoflamcap1 _t1 _cap1 0  ; Δ{_t1}
    let _d1000000 = call hoflamcap1 _t1 _cap1_2 0  ; Δ{_t1}
    let _d1000001 = call digits$$hoflamcap1 _t2 n _t3  ; Δ{_t2}
    let _d1000001 = call digits$$hoflamcap1 _t2 n _t3  ; Δ{_t2}
    let _d1000001 = call sumK$$hoflamcap0 _t2 n _t3  ; Δ{_t2}
    let _d1000001 = call sumK$$hoflamcap0 _t2 n _t3  ; Δ{_t2}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t1 = closure lam$0  ; Δ{} · makes Closure
    let _t1 = closure lam$3 _cap0 _cap1  ; Δ{} · makes Closure
    let _t1 = closure lam$6  ; Δ{} · makes Closure
    let _t1 = closure lam$9 _cap0 _cap1  ; Δ{} · makes Closure
    let _t2 = closure lam$1 _cap1  ; Δ{} · makes Closure
    let _t2 = closure lam$10 _cap0 _cap1 _cap1_2  ; Δ{} · makes Closure
    let _t2 = closure lam$4 _cap0 _cap1 _cap1_2  ; Δ{} · makes Closure
    let _t2 = closure lam$7 _cap1  ; Δ{} · makes Closure
    let _t3 = - n 1  ; Δ{_t2}
    let _t3 = - n 1  ; Δ{_t2}
    let _t3 = - n 1  ; Δ{_t2}
    let _t3 = - n 1  ; Δ{_t2}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000001  ; Δ{}
    ret _d1000001  ; Δ{}
    ret _d1000001  ; Δ{}
    ret _d1000001  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call digits$$hoflamcap1$$hoflam10 n _t1  ; Δ{}
    ret call digits$$hoflamcap1$$hoflamcap1 _cap0 _cap1 n _t1  ; Δ{}
    ret call hoflam10 0  ; Δ{}
    ret call hoflam9 0  ; Δ{}
    ret call hoflamcap0 _cap0 _cap1 0  ; Δ{}
    ret call hoflamcap1 _cap0 _cap1 0  ; Δ{}
    ret call sumK$$hoflamcap0$$hoflam9 n _t1  ; Δ{}
    ret call sumK$$hoflamcap0$$hoflamcap0 _cap0 _cap1 n _t1  ; Δ{}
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
  drop _t1 : String
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = call hoflamcap0 _t0 _cap1 eta$17  ; Δ{_t0}
  let _d1000000 = call hoflamcap0 _t0 _cap1_2 eta$23  ; Δ{_t0}
  let _d1000000 = call hoflamcap1 _t0 _cap1 eta$5  ; Δ{_t0}
  let _d1000000 = call hoflamcap1 _t0 _cap1_2 eta$11  ; Δ{_t0}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = * r 10  ; Δ{}
  let _t0 = + r n  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call sumK$$hoflam9 10  ; Δ{}
  let _t0 = closure lam$11 _cap0 _cap1  ; Δ{} · makes Closure
  let _t0 = closure lam$2  ; Δ{} · makes Closure
  let _t0 = closure lam$5 _cap0 _cap1  ; Δ{} · makes Closure
  let _t0 = closure lam$8  ; Δ{} · makes Closure
  let _t1 = + _t0 n  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call hoflam10 eta$1  ; Δ{}
  ret call hoflam10 eta$3  ; Δ{}
  ret call hoflam9 eta$13  ; Δ{}
  ret call hoflam9 eta$15  ; Δ{}
  ret call hoflamcap0 _cap0 _cap1 eta$19  ; Δ{}
  ret call hoflamcap0 _cap0 _cap1 eta$21  ; Δ{}
  ret call hoflamcap1 _cap0 _cap1 eta$7  ; Δ{}
  ret call hoflamcap1 _cap0 _cap1 eta$9  ; Δ{}
  ret callclo k _t0  ; Δ{}
  ret callclo k _t1  ; Δ{}
  ret case _t2 of
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret r  ; Δ{}
  ret r  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
digits$$hoflam10 n  =
digits$$hoflamcap1 _cap0 _cap1 n  =
digits$$hoflamcap1$$hoflam10 _cap1 n  =
digits$$hoflamcap1$$hoflamcap1 _cap0 _cap1 _cap1_2 n  =
hoflam10 r  =
hoflam9 r  =
hoflamcap0 k n r  =
hoflamcap1 k n r  =
lam$0 [env ]eta$1  =
lam$1 [env _cap1]eta$5  =
lam$10 [env _cap0 _cap1 _cap1_2]eta$23  =
lam$11 [env _cap0 _cap1]eta$21  =
lam$2 [env ]eta$3  =
lam$3 [env _cap0 _cap1]eta$7  =
lam$4 [env _cap0 _cap1 _cap1_2]eta$11  =
lam$5 [env _cap0 _cap1]eta$9  =
lam$6 [env ]eta$13  =
lam$7 [env _cap1]eta$17  =
lam$8 [env ]eta$15  =
lam$9 [env _cap0 _cap1]eta$19  =
main  =
sumK$$hoflam9 n  =
sumK$$hoflamcap0 _cap0 _cap1 n  =
sumK$$hoflamcap0$$hoflam9 _cap1 n  =
sumK$$hoflamcap0$$hoflamcap0 _cap0 _cap1 _cap1_2 n  =

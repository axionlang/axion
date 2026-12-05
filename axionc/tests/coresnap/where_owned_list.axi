










      drop e
      drop e
      drop ys
      drop ys : List$Expr
      let _t0 = call eval a  ; Δ{}
      let _t0 = call eval e  ; Δ{}
      let _t0 = call eval$own0 a  ; Δ{a b} · moves{a}
      let _t0 = call eval$own0 e  ; Δ{e rest} · moves{e}
      let _t1 = + acc _t0  ; Δ{rest}
      let _t1 = + acc _t0  ; Δ{}
      let _t1 = call eval b  ; Δ{}
      let _t1 = call eval$own0 b  ; Δ{b} · moves{b}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + acc base  ; Δ{}
      ret + acc base  ; Δ{}
      ret call sumEval$go base rest _t1  ; Δ{}
      ret call sumEval$go$own1 base rest _t1  ; Δ{rest} · moves{rest}
      ret n  ; Δ{}
      ret n  ; Δ{}
    Add a b ->
    Add a b ->
    Cons e rest ->
    Cons e rest ->
    Lit n ->
    Lit n ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+16  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Expr _dd0  ; Δ{}
    let _dd2 = call axion_drop_Expr _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Lit n  ; Δ{} · makes Expr
    let _t2 = con Lit n  ; Δ{_t1} · makes Expr
    let _t3 = con Add _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes Expr
    let _t4 = - n 1  ; Δ{_t3}
    let _t5 = call build _t4  ; Δ{_t3} · makes List$Expr
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_Expr _dd1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Expr _dd1  ; Δ{}
    ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$Expr
    ret con Nil  ; Δ{} · makes List$Expr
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
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = == _tag 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call build 3  ; Δ{} · makes List$Expr
  let _tag = loadraw _p+0  ; Δ{}
  ret call sumEval 100 _t0  ; Δ{_t0} · moves{_t0}
  ret call sumEval$go$own1 base xs 0  ; Δ{}
  ret case e of
  ret case e of
  ret case ys of
  ret case ys of
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Expr _p  =
axion_drop_List _p  =
axion_drop_List$Expr _p  =
build n  =
eval e  =
eval$own0 e  =
main  =
sumEval base xs  =
sumEval$go base ys acc  =
sumEval$go$own1 base ys acc  =

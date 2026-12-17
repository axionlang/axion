
















































































































                          drop _t12 : String
                          let _d1000000 = putStrLn _t12  ; Δ{_t12}
                          let _t12 = call run "(1 + 2"  ; Δ{} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t10 : String
                      let _dd0 = loadraw _p+8  ; Δ{}
                      let _dd1 = loadraw _p+16  ; Δ{}
                      let _dd2 = loadraw _p+24  ; Δ{}
                      let _dd3 = call axion_drop_Expr _dd1  ; Δ{}
                      let _dd4 = call axion_drop_Expr _dd0  ; Δ{}
                      let _dfree = rtcall axion_free _p  ; Δ{}
                      let _dfree = rtcall axion_free _p  ; Δ{}
                      let _t10 = call run "nope + 1"  ; Δ{} · makes String
                      let _t11 = putStrLn _t10  ; Δ{_t10}
                      ret 0  ; Δ{}
                      ret call axion_drop_Expr _dd2  ; Δ{}
                      ret case _t11 of
                    _ ->
                    else
                    let _dd10 = rtcall axion_str_drop _dd6  ; Δ{}
                    let _dd5 = == _tag 10  ; Δ{}
                    let _dd6 = loadraw _p+8  ; Δ{}
                    let _dd7 = loadraw _p+16  ; Δ{}
                    let _dd8 = loadraw _p+24  ; Δ{}
                    let _dd9 = call axion_drop_Expr _dd7  ; Δ{}
                    let _dfree = rtcall axion_free _p  ; Δ{}
                    ret call axion_drop_Expr _dd8  ; Δ{}
                    ret if _dd5 then
                  drop _t3
                  drop _t3
                  drop _t8 : String
                  else
                  let _dd11 = == _tag 9  ; Δ{}
                  let _dd12 = loadraw _p+8  ; Δ{}
                  let _dd13 = loadraw _p+16  ; Δ{}
                  let _dd14 = call axion_drop_Expr _dd12  ; Δ{}
                  let _dfree = rtcall axion_free _p  ; Δ{}
                  let _t4 = call applyOp op na nb  ; Δ{na nb}
                  let _t5 = con IntV _t4  ; Δ{na nb} · makes Value
                  let _t8 = call run "let x = 5 in x * x"  ; Δ{} · makes String
                  let _t9 = putStrLn _t8  ; Δ{_t8}
                  ret call axion_drop_Expr _dd13  ; Δ{}
                  ret case _t9 of
                  ret con Left $bindErr  ; Δ{$bindErr na} · moves{$bindErr} · makes Either$String$Value
                  ret con Right _t5  ; Δ{_t5 na nb} · moves{_t5} · makes Either$String$Value
                  ret if _dd11 then
                Left $bindErr ->
                Right nb ->
                _ ->
                else
                let _dd15 = == _tag 8  ; Δ{}
                let _dd16 = loadraw _p+8  ; Δ{}
                let _dd17 = loadraw _p+16  ; Δ{}
                let _dd18 = rtcall axion_str_drop _dd16  ; Δ{}
                let _dfree = rtcall axion_free _p  ; Δ{}
                ret call axion_drop_Expr _dd17  ; Δ{}
                ret if _dd15 then
              drop _t2
              drop _t2
              drop _t6 : String
              else
              let _dd19 = == _tag 7  ; Δ{}
              let _dd20 = loadraw _p+8  ; Δ{}
              let _dd21 = loadraw _p+16  ; Δ{}
              let _dd22 = call axion_drop_Expr _dd20  ; Δ{}
              let _dfree = rtcall axion_free _p  ; Δ{}
              let _t3 = call asInt$own0 vb  ; Δ{na vb} · moves{vb} · makes Either$String$Int
              let _t6 = call run "if 1 < 2 then 10 else 20"  ; Δ{} · makes String
              let _t7 = putStrLn _t6  ; Δ{_t6}
              ret call axion_drop_Expr _dd21  ; Δ{}
              ret case _t3 of
              ret case _t7 of
              ret con Left $bindErr$1  ; Δ{$bindErr$1 na} · moves{$bindErr$1} · makes Either$String$Value
              ret if _dd19 then
            Left $bindErr$1 ->
            Right vb ->
            _ ->
            drop e : Expr
            drop e : Expr
            drop rest : List$tuple2$String$Value
            drop val : Value
            else
            let _dd23 = == _tag 6  ; Δ{}
            let _dd24 = loadraw _p+8  ; Δ{}
            let _dd25 = loadraw _p+16  ; Δ{}
            let _dd26 = call axion_drop_Expr _dd24  ; Δ{}
            let _dfree = rtcall axion_free _p  ; Δ{}
            let _t3 = call copyValue val  ; Δ{} · makes Value
            let _t3 = call copyValue$own0 val  ; Δ{kv rest} · makes Value
            ret call axion_drop_Expr _dd25  ; Δ{}
            ret call envLookup k rest  ; Δ{} · makes Either$String$Value
            ret call envLookup$own1 k rest  ; Δ{kv rest} · moves{rest} · makes Either$String$Value
            ret call eval env el  ; Δ{nc} · makes Either$String$Value
            ret call eval env t  ; Δ{nc} · makes Either$String$Value
            ret con Left "trailing tokens after expression"  ; Δ{$bind14606} · makes Either$String$Expr
            ret con Left "trailing tokens after expression"  ; Δ{$bind14606} · makes Either$String$Expr
            ret con Right _t3  ; Δ{_t3 kv} · moves{_t3} · makes Either$String$Value
            ret con Right _t3  ; Δ{_t3} · moves{_t3} · makes Either$String$Value
            ret con Right e  ; Δ{$bind14606} · makes Either$String$Expr
            ret con Right e  ; Δ{$bind14606} · makes Either$String$Expr
            ret if _dd23 then
          drop $bind10061 : tuple2$Expr$Int skip{0}
          drop $bind10352 : tuple2$Expr$Int skip{0}
          drop $bind11750 : tuple2$Expr$Int skip{0}
          drop $bind12627 : tuple2$Expr$Int skip{0}
          drop $bind13207 : tuple2$Expr$Int skip{0}
          drop $bind13568 : tuple2$Expr$Int skip{0}
          drop $bind13758 : tuple2$Expr$Int skip{0}
          drop $bind14077 : tuple2$Expr$Int skip{0}
          drop $bind14425 : tuple2$Expr$Int skip{0}
          drop $bind14606 : tuple2$Expr$Int skip{0}
          drop $bind14606 : tuple2$Expr$Int skip{0}
          drop $bind8325 : tuple2$Expr$Int skip{0}
          drop $bind8709 : tuple2$Expr$Int skip{0}
          drop $bind9019 : tuple2$Expr$Int skip{0}
          drop $bind9399 : tuple2$Expr$Int skip{0}
          drop $bind9561 : tuple2$Expr$Int skip{0}
          drop $bind9876 : tuple2$Expr$Int skip{0}
          drop _t0
          drop _t0
          drop _t1
          drop _t1
          drop _t1
          drop _t1
          drop _t2 : List$tuple2$String$Value
          drop _t4 : String
          drop body : Expr
          drop body : Expr
          drop cenv : List$tuple2$String$Value
          drop k : String
          drop key : String
          drop kv : tuple2$String$Value skip{0 1}
          drop kv : tuple2$String$Value skip{0 1}
          drop p : String
          else
          else
          else
          else
          else
          else
          let _d1000000 = call eval _t2 body  ; Δ{_t2 body} · makes Either$String$Value
          let _dd27 = == _tag 5  ; Δ{}
          let _dd28 = loadraw _p+8  ; Δ{}
          let _dd29 = loadraw _p+16  ; Δ{}
          let _dd30 = call axion_drop_Expr _dd28  ; Δ{}
          let _dfree = rtcall axion_free _p  ; Δ{}
          let _t0 = call copyStr k  ; Δ{kv rest} · makes String
          let _t0 = call copyStr k  ; Δ{} · makes String
          let _t1 = call copyValue val  ; Δ{_t0} · makes Value
          let _t1 = call copyValue$own0 val  ; Δ{_t0 kv rest} · makes Value
          let _t1 = call kindAt toks p  ; Δ{$bind14606}
          let _t1 = call kindAt$own0 toks p  ; Δ{$bind14606}
          let _t1 = con App l r  ; Δ{$bind10352} · makes Expr
          let _t1 = con If c tb eb  ; Δ{$bind14425} · makes Expr
          let _t1 = con Lam nm body  ; Δ{$bind12627} · makes Expr
          let _t1 = con Let nm rhs body  ; Δ{$bind13568} · makes Expr
          let _t1 = rtcall axion_str_cmp key k  ; Δ{kv rest}
          let _t1 = rtcall axion_str_cmp key k  ; Δ{}
          let _t1 = tuple p arg  ; Δ{arg body cenv p} · moves{arg p} · makes heap
          let _t11 = - j$1 i  ; Δ{}
          let _t12 = rtcall axion_substr i _t11 s  ; Δ{} · makes String
          let _t13 = con TName _t12  ; Δ{_t12} · moves{_t12} · makes Tok
          let _t14 = con Cons _t13 acc  ; Δ{_t13} · moves{_t13} · makes List$Tok
          let _t2 = == _t1 0  ; Δ{kv rest}
          let _t2 = == _t1 0  ; Δ{}
          let _t2 = == _t1 3  ; Δ{$bind14606}
          let _t2 = == _t1 3  ; Δ{$bind14606}
          let _t2 = == nc 0  ; Δ{nc}
          let _t2 = call eval env b  ; Δ{na} · makes Either$String$Value
          let _t2 = call mkBin op l r  ; Δ{$bind8709} · makes Expr
          let _t2 = call mkBin op l r  ; Δ{$bind9399} · makes Expr
          let _t2 = con Cons _t1 cenv  ; Δ{_t1 body cenv} · moves{_t1 cenv} · makes List$tuple2$String$Value
          let _t2 = con Mul l r  ; Δ{$bind9876} · makes Expr
          let _t2 = tuple _t0 _t1  ; Δ{_t0 _t1 kv rest} · moves{_t0 _t1} · makes heap
          let _t2 = tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
          let _t2 = tuple _t1 p1  ; Δ{$bind12627 _t1} · moves{_t1} · makes heap
          let _t2 = tuple _t1 p1  ; Δ{$bind13568 _t1} · moves{_t1} · makes heap
          let _t2 = tuple _t1 p1  ; Δ{$bind14425 _t1} · moves{_t1} · makes heap
          let _t3 = call copyEnv rest  ; Δ{_t2} · makes List$tuple2$String$Value
          let _t3 = call copyEnv$own0 rest  ; Δ{_t2 kv rest} · moves{rest} · makes List$tuple2$String$Value
          let _t3 = tuple _t2 p2  ; Δ{$bind8709 _t2} · moves{_t2} · makes heap
          let _t4 = call run "let twice = \\f -> \\x -> f (f x) in twice (\\n -> n * n) 3"  ; Δ{} · makes String
          let _t5 = putStrLn _t4  ; Δ{_t4}
          let _t8 = rtcall axion_str_cmp x "else"  ; Δ{}
          let j$1 = call scanWhile s i 1  ; Δ{}
          ret 1  ; Δ{}
          ret == _t8 0  ; Δ{}
          ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
          ret call axion_drop_Expr _dd29  ; Δ{}
          ret call expectWord toks ")" e p1  ; Δ{$bind11750} · makes Either$String$tuple2$Expr$Int
          ret call pAddLoop toks _t2 p2  ; Δ{$bind9399 _t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
          ret call pAddLoop toks l p1  ; Δ{$bind9019} · makes Either$String$tuple2$Expr$Int
          ret call pAppLoop toks _t1 p2  ; Δ{$bind10352 _t1} · moves{_t1} · makes Either$String$tuple2$Expr$Int
          ret call pAppLoop toks l p1  ; Δ{$bind10061} · makes Either$String$tuple2$Expr$Int
          ret call pCmpAfter toks l p1  ; Δ{$bind8325} · makes Either$String$tuple2$Expr$Int
          ret call pIfElse toks c tb p1  ; Δ{$bind14077} · makes Either$String$tuple2$Expr$Int
          ret call pIfThen toks c p1  ; Δ{$bind13758} · makes Either$String$tuple2$Expr$Int
          ret call pLetIn toks nm rhs p1  ; Δ{$bind13207} · makes Either$String$tuple2$Expr$Int
          ret call pMulLoop toks _t2 p2  ; Δ{$bind9876 _t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
          ret call pMulLoop toks l p1  ; Δ{$bind9561} · makes Either$String$tuple2$Expr$Int
          ret call tokLoop s j$1 _t14  ; Δ{_t14} · moves{_t14} · makes List$Tok
          ret call tokSym s i c acc  ; Δ{} · makes List$Tok
          ret case _t2 of
          ret case _t5 of
          ret con Cons _t2 _t3  ; Δ{_t2 _t3 kv} · moves{_t2 _t3} · makes List$tuple2$String$Value
          ret con Cons _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes List$tuple2$String$Value
          ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$Value
          ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$Value
          ret con Left $bindErr$2  ; Δ{$bindErr$2} · moves{$bindErr$2} · makes Either$String$Value
          ret con Right _t2  ; Δ{$bind12627 _t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
          ret con Right _t2  ; Δ{$bind13568 _t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
          ret con Right _t2  ; Δ{$bind14425 _t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
          ret con Right _t3  ; Δ{$bind8709 _t3} · moves{_t3} · makes Either$String$tuple2$Expr$Int
          ret if _dd27 then
          ret if _t2 then
          ret if _t2 then
          ret if _t2 then
          ret if _t2 then
          ret if _t2 then
        (body, p1) ->
        (body, p1) ->
        (c, p1) ->
        (e, p) ->
        (e, p) ->
        (e, p1) ->
        (eb, p1) ->
        (k, val) ->
        (k, val) ->
        (key, val) ->
        (key, val) ->
        (l, p1) ->
        (l, p1) ->
        (l, p1) ->
        (l, p1) ->
        (r, p2) ->
        (r, p2) ->
        (r, p2) ->
        (r, p2) ->
        (rhs, p1) ->
        (tb, p1) ->
        Left $bindErr ->
        Left $bindErr ->
        Left $bindErr$2 ->
        Right arg ->
        Right na ->
        Right nc ->
        _ ->
        drop _t6 : String
        drop rest : List$Tok
        drop t : Tok
        else
        else
        else
        let _dd31 = == _tag 4  ; Δ{}
        let _dd32 = loadraw _p+8  ; Δ{}
        let _dd33 = loadraw _p+16  ; Δ{}
        let _dd34 = call axion_drop_Expr _dd32  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        let _t1 = - i 1  ; Δ{rest t}
        let _t1 = - i 1  ; Δ{}
        let _t1 = - i 1  ; Δ{}
        let _t1 = - i 1  ; Δ{}
        let _t10 = * acc 10  ; Δ{}
        let _t10 = call isAlphaCh c  ; Δ{}
        let _t11 = rtcall axion_str_at i s  ; Δ{}
        let _t12 = - _t11 48  ; Δ{}
        let _t13 = + _t10 _t12  ; Δ{}
        let _t15 = + i 1  ; Δ{}
        let _t16 = rtcall axion_str_at _t15 s  ; Δ{}
        let _t5 = - j i  ; Δ{}
        let _t6 = rtcall axion_str_cmp x "then"  ; Δ{}
        let _t6 = rtcall axion_substr i _t5 s  ; Δ{} · makes String
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = call readIntOr _t6  ; Δ{_t6}
        let _t8 = con TNum _t7  ; Δ{} · makes Tok
        let _t9 = + i 1  ; Δ{}
        let _t9 = con Cons _t8 acc  ; Δ{_t8} · moves{_t8} · makes List$Tok
        let j = call scanWhile s i 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret == _t16 61  ; Δ{}
        ret == c 13  ; Δ{}
        ret call axion_drop_Expr _dd33  ; Δ{}
        ret call kindAt rest _t1  ; Δ{}
        ret call kindAt$own0 rest _t1  ; Δ{rest} · moves{rest}
        ret call numAt rest _t1  ; Δ{}
        ret call readIntGo s _t9 _t13  ; Δ{} · makes Maybe$Int
        ret call tokKind t  ; Δ{}
        ret call tokKind$own0 t  ; Δ{t} · moves{t}
        ret call tokLoop s j _t9  ; Δ{_t9} · moves{_t9} · makes List$Tok
        ret call tokNum t  ; Δ{}
        ret call tokWord t  ; Δ{} · makes String
        ret call wordAt rest _t1  ; Δ{} · makes String
        ret con Nothing  ; Δ{} · makes Maybe$Int
        ret if _dd31 then
        ret if _t10 then
        ret if _t7 then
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
      drop _t0
      drop _t0
      drop _t0
      drop _t0
      drop _t0
      drop _t0 : String
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t2 : String
      drop _t2 : String
      drop _t4 : List$tuple2$String$Value
      drop _t8 : String
      drop b : Expr
      drop b : Expr
      drop c : Expr
      drop c : Expr
      drop e
      drop e
      drop e
      drop e
      drop e
      drop e
      drop e
      drop e
      drop e
      drop e
      drop e
      drop e : Expr
      drop env
      drop env
      drop env
      drop env
      drop env : List$tuple2$String$Value
      drop env : List$tuple2$String$Value
      drop fv
      drop fv
      drop l : Expr
      drop l : Expr
      drop l : Expr
      drop l : Expr
      drop m
      drop m
      drop msg : String
      drop msg : String
      drop nm : String
      drop nm : String
      drop nm : String
      drop p : String
      drop p : String
      drop p : String
      drop rhs : Expr
      drop t : Tok
      drop t : Tok
      drop t : Tok
      drop tb : Expr
      drop toks
      drop toks : List$Tok
      drop toks : List$Tok
      drop v
      drop v
      drop v
      drop v
      drop v
      drop v
      drop v : Value
      drop x : String
      drop x$12 : String
      drop x$9 : String
      drop xs
      drop xs
      drop z : List$Tok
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
      let $clargcopy0 = call axion_copy_List$Tok z  ; Δ{y ys} · makes List$Tok
      let _d1000000 = call eval _t4 body  ; Δ{_t4} · makes Either$String$Value
      let _d1000000 = rtcall axion_strcat "eval error: " msg  ; Δ{msg} · makes String
      let _d1000000 = rtcall axion_strcat "parse error: " msg  ; Δ{msg} · makes String
      let _d1000001 = call runEval e  ; Δ{e} · makes String
      let _d1000001 = call showValue v  ; Δ{v} · makes String
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
      let _dd35 = == _tag 3  ; Δ{}
      let _dd36 = loadraw _p+8  ; Δ{}
      let _dd37 = loadraw _p+16  ; Δ{}
      let _dd38 = call axion_drop_Expr _dd36  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t0 = == i 0  ; Δ{rest t}
      let _t0 = == i 0  ; Δ{}
      let _t0 = == i 0  ; Δ{}
      let _t0 = == i 0  ; Δ{}
      let _t0 = == x y  ; Δ{}
      let _t0 = call copyStr p  ; Δ{b env p} · makes String
      let _t0 = call copyStr p  ; Δ{} · makes String
      let _t0 = call copyStr x  ; Δ{x} · makes String
      let _t0 = call copyStr x  ; Δ{} · makes String
      let _t0 = call eval env a  ; Δ{body cenv p} · makes Either$String$Value
      let _t0 = call numAt toks p  ; Δ{}
      let _t0 = call wordAt toks p  ; Δ{} · makes String
      let _t0 = callclo f $clargcopy0 y  ; Δ{$clargcopy0 y ys} · moves{$clargcopy0 y} · makes List$Tok
      let _t0 = con IntV n  ; Δ{} · makes Value
      let _t0 = rtcall axion_strcat "unbound variable: " k  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "unbound variable: " k  ; Δ{} · makes String
      let _t1 = < x y  ; Δ{}
      let _t1 = call asInt$own0 va  ; Δ{va} · moves{va} · makes Either$String$Int
      let _t1 = call asInt$own0 vc  ; Δ{vc} · moves{vc} · makes Either$String$Int
      let _t1 = call copyExpr a  ; Δ{} · makes Expr
      let _t1 = call copyExpr b  ; Δ{_t0} · makes Expr
      let _t1 = call copyExpr$own0 a  ; Δ{a b} · moves{a} · makes Expr
      let _t1 = call copyExpr$own0 b  ; Δ{_t0 b env} · moves{b} · makes Expr
      let _t1 = call copyStr p  ; Δ{} · makes String
      let _t1 = call copyStr x  ; Δ{v} · makes String
      let _t1 = call isKeyword _t0  ; Δ{_t0}
      let _t1 = con Num _t0  ; Δ{} · makes Expr
      let _t10 = + p 1  ; Δ{_t9}
      let _t10 = call copyExpr b$8  ; Δ{_t9} · makes Expr
      let _t10 = call copyExpr$own0 b$8  ; Δ{_t9 b$8} · moves{b$8} · makes Expr
      let _t11 = call copyStr x$9  ; Δ{b$10 x$9} · makes String
      let _t11 = call copyStr x$9  ; Δ{} · makes String
      let _t11 = tuple _t9 _t10  ; Δ{_t9} · moves{_t9} · makes heap
      let _t12 = + i 1  ; Δ{}
      let _t12 = call copyExpr b$10  ; Δ{_t11} · makes Expr
      let _t12 = call copyExpr$own0 b$10  ; Δ{_t11 b$10} · moves{b$10} · makes Expr
      let _t13 = call copyExpr f  ; Δ{} · makes Expr
      let _t13 = call copyExpr$own0 f  ; Δ{a$11 f} · moves{f} · makes Expr
      let _t13 = rtcall axion_str_len s  ; Δ{}
      let _t14 = < _t12 _t13  ; Δ{}
      let _t14 = call copyExpr a$11  ; Δ{_t13} · makes Expr
      let _t14 = call copyExpr$own0 a$11  ; Δ{_t13 a$11} · moves{a$11} · makes Expr
      let _t15 = call copyStr x$12  ; Δ{a$13 b$14 x$12} · makes String
      let _t15 = call copyStr x$12  ; Δ{} · makes String
      let _t16 = call copyExpr a$13  ; Δ{_t15} · makes Expr
      let _t16 = call copyExpr$own0 a$13  ; Δ{_t15 a$13 b$14} · moves{a$13} · makes Expr
      let _t17 = call copyExpr b$14  ; Δ{_t15 _t16} · makes Expr
      let _t17 = call copyExpr$own0 b$14  ; Δ{_t15 _t16 b$14} · moves{b$14} · makes Expr
      let _t18 = + i 2  ; Δ{}
      let _t18 = call copyExpr c  ; Δ{} · makes Expr
      let _t18 = call copyExpr$own0 c  ; Δ{c el t} · moves{c} · makes Expr
      let _t19 = call copyExpr t  ; Δ{_t18} · makes Expr
      let _t19 = call copyExpr$own0 t  ; Δ{_t18 el t} · moves{t} · makes Expr
      let _t19 = rtcall axion_strcat "=" "="  ; Δ{} · makes String
      let _t2 = + p 1  ; Δ{_t1}
      let _t2 = == c 10  ; Δ{}
      let _t2 = call copyEnv env  ; Δ{_t0 _t1} · makes List$tuple2$String$Value
      let _t2 = call copyEnv$own0 env  ; Δ{_t0 _t1 env} · moves{env} · makes List$tuple2$String$Value
      let _t2 = call copyExpr b  ; Δ{_t1} · makes Expr
      let _t2 = call copyExpr body  ; Δ{_t1} · makes Expr
      let _t2 = call copyExpr$own0 b  ; Δ{_t1 b} · moves{b} · makes Expr
      let _t2 = call run "let add = \\x -> \\y -> x + y in add 3 4"  ; Δ{} · makes String
      let _t2 = call wordAt toks p  ; Δ{} · makes String
      let _t2 = tuple _t1 v  ; Δ{_t1 v} · moves{_t1 v} · makes heap
      let _t20 = call copyExpr el  ; Δ{_t18 _t19} · makes Expr
      let _t20 = call copyExpr$own0 el  ; Δ{_t18 _t19 el} · moves{el} · makes Expr
      let _t20 = con TSym _t19  ; Δ{_t19} · moves{_t19} · makes Tok
      let _t21 = con Cons _t20 acc  ; Δ{_t20} · moves{_t20} · makes List$Tok
      let _t22 = + i 1  ; Δ{}
      let _t23 = rtcall axion_chr c  ; Δ{} · makes String
      let _t24 = con TSym _t23  ; Δ{_t23} · moves{_t23} · makes Tok
      let _t25 = con Cons _t24 acc  ; Δ{_t24} · moves{_t24} · makes List$Tok
      let _t3 = + i 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = call copyEnv env  ; Δ{_t1 _t2} · makes List$tuple2$String$Value
      let _t3 = call copyEnv env  ; Δ{_t2} · makes List$tuple2$String$Value
      let _t3 = call copyExpr a$1  ; Δ{} · makes Expr
      let _t3 = call copyExpr$own0 a$1  ; Δ{a$1 b$2} · moves{a$1} · makes Expr
      let _t3 = putStrLn _t2  ; Δ{_t2}
      let _t3 = rtcall axion_str_cmp _t2 "("  ; Δ{_t2}
      let _t3 = tuple _t1 _t2  ; Δ{_t1} · moves{_t1} · makes heap
      let _t4 = + i 1  ; Δ{}
      let _t4 = call copyExpr b$2  ; Δ{_t3} · makes Expr
      let _t4 = call copyExpr$own0 b$2  ; Δ{_t3 b$2} · moves{b$2} · makes Expr
      let _t4 = call isDigitCh c  ; Δ{}
      let _t4 = con CloV _t1 _t2 _t3  ; Δ{_t1 _t2 _t3} · moves{_t1 _t2 _t3} · makes Value
      let _t4 = con Cons _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes List$tuple2$String$Value
      let _t4 = rtcall axion_str_at i s  ; Δ{}
      let _t4 = rtcall axion_str_cmp x "if"  ; Δ{}
      let _t4 = tuple l p  ; Δ{} · makes heap
      let _t4 = tuple l p  ; Δ{} · makes heap
      let _t5 = - _t4 48  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = call copyExpr a$3  ; Δ{} · makes Expr
      let _t5 = call copyExpr$own0 a$3  ; Δ{a$3 b$4} · moves{a$3} · makes Expr
      let _t5 = rtcall axion_str_at _t4 s  ; Δ{}
      let _t6 = - 9223372036854775807 _t5  ; Δ{}
      let _t6 = call copyExpr b$4  ; Δ{_t5} · makes Expr
      let _t6 = call copyExpr$own0 b$4  ; Δ{_t5 b$4} · moves{b$4} · makes Expr
      let _t7 = + p 1  ; Δ{}
      let _t7 = + p 1  ; Δ{}
      let _t7 = call copyExpr a$5  ; Δ{} · makes Expr
      let _t7 = call copyExpr$own0 a$5  ; Δ{a$5 b$6} · moves{a$5} · makes Expr
      let _t7 = div _t6 10  ; Δ{}
      let _t8 = > acc _t7  ; Δ{}
      let _t8 = call copyExpr b$6  ; Δ{_t7} · makes Expr
      let _t8 = call copyExpr$own0 b$6  ; Δ{_t7 b$6} · moves{b$6} · makes Expr
      let _t8 = call wordAt toks p  ; Δ{} · makes String
      let _t8 = call wordAt toks p  ; Δ{} · makes String
      let _t9 = call copyExpr a$7  ; Δ{} · makes Expr
      let _t9 = call copyExpr$own0 a$7  ; Δ{a$7 b$8} · moves{a$7} · makes Expr
      let _t9 = con Var _t8  ; Δ{_t8} · moves{_t8} · makes Expr
      let _t9 = rtcall axion_strcat "unexpected symbol: " _t8  ; Δ{_t8} · makes String
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret "<closure>"  ; Δ{}
      ret "<closure>"  ; Δ{}
      ret * x y  ; Δ{}
      ret + x y  ; Δ{}
      ret - x y  ; Δ{}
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
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 2  ; Δ{}
      ret 2  ; Δ{}
      ret 3  ; Δ{}
      ret 3  ; Δ{}
      ret == _t3 0  ; Δ{}
      ret == _t5 62  ; Δ{}
      ret == c 95  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret call <=$Int c 90  ; Δ{}
      ret call applyClo fv env a  ; Δ{fv} · moves{fv} · makes Either$String$Value
      ret call axion_drop_Expr _dd0  ; Δ{}
      ret call axion_drop_Expr _dd37  ; Δ{}
      ret call axion_drop_Value _dd0  ; Δ{}
      ret call axion_drop_tuple2$Expr$Int _dd0  ; Δ{}
      ret call copyStr x  ; Δ{} · makes String
      ret call copyStr x$1  ; Δ{} · makes String
      ret call envLookup x env  ; Δ{} · makes Either$String$Value
      ret call evalApp env f a$9  ; Δ{} · makes Either$String$Value
      ret call evalArith env a b 0  ; Δ{} · makes Either$String$Value
      ret call evalArith env a$1 b$2 1  ; Δ{} · makes Either$String$Value
      ret call evalArith env a$3 b$4 2  ; Δ{} · makes Either$String$Value
      ret call evalArith env a$5 b$6 3  ; Δ{} · makes Either$String$Value
      ret call evalArith env a$7 b$8 4  ; Δ{} · makes Either$String$Value
      ret call evalIf env c t el  ; Δ{} · makes Either$String$Value
      ret call evalLet env x$10 rhs body$11  ; Δ{} · makes Either$String$Value
      ret call foldl$Tok$List$Tok f _t0 ys  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$Tok
      ret call isAlnumCh c  ; Δ{}
      ret call isDigitCh c  ; Δ{}
      ret call not _t1  ; Δ{}
      ret call pAddStep toks 1 l p  ; Δ{} · makes Either$String$tuple2$Expr$Int
      ret call pAtomName toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
      ret call pAtomSym toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
      ret call pCmpTail toks 4 l p  ; Δ{} · makes Either$String$tuple2$Expr$Int
      ret call pIf toks _t7  ; Δ{} · makes Either$String$tuple2$Expr$Int
      ret call pLam toks _t7  ; Δ{} · makes Either$String$tuple2$Expr$Int
      ret call scanWhile s _t3 kind  ; Δ{}
      ret call tokLoop s _t18 _t21  ; Δ{_t21} · moves{_t21} · makes List$Tok
      ret call tokLoop s _t22 _t25  ; Δ{_t25} · moves{_t25} · makes List$Tok
      ret call tokLoop s _t3 acc  ; Δ{} · makes List$Tok
      ret callclo f x  ; Δ{x} · moves{x}
      ret case $bind10061 of
      ret case $bind10352 of
      ret case $bind11750 of
      ret case $bind12627 of
      ret case $bind13207 of
      ret case $bind13568 of
      ret case $bind13758 of
      ret case $bind14077 of
      ret case $bind14425 of
      ret case $bind14606 of
      ret case $bind14606 of
      ret case $bind8325 of
      ret case $bind8709 of
      ret case $bind9019 of
      ret case $bind9399 of
      ret case $bind9561 of
      ret case $bind9876 of
      ret case _t0 of
      ret case _t1 of
      ret case _t1 of
      ret case _t3 of
      ret case kv of
      ret case kv of
      ret case kv of
      ret case kv of
      ret con Add _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes Expr
      ret con Add _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes Expr
      ret con Add l r  ; Δ{} · makes Expr
      ret con App _t13 _t14  ; Δ{_t13 _t14} · moves{_t13 _t14} · makes Expr
      ret con App _t13 _t14  ; Δ{_t13 _t14} · moves{_t13 _t14} · makes Expr
      ret con CloV _t0 _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t0 _t1 _t2} · makes Value
      ret con CloV _t0 _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t0 _t1 _t2} · makes Value
      ret con Eq _t7 _t8  ; Δ{_t7 _t8} · moves{_t7 _t8} · makes Expr
      ret con Eq _t7 _t8  ; Δ{_t7 _t8} · moves{_t7 _t8} · makes Expr
      ret con Eq l r  ; Δ{} · makes Expr
      ret con If _t18 _t19 _t20  ; Δ{_t18 _t19 _t20} · moves{_t18 _t19 _t20} · makes Expr
      ret con If _t18 _t19 _t20  ; Δ{_t18 _t19 _t20} · moves{_t18 _t19 _t20} · makes Expr
      ret con IntV n  ; Δ{} · makes Value
      ret con IntV n  ; Δ{} · makes Value
      ret con Lam _t11 _t12  ; Δ{_t11 _t12} · moves{_t11 _t12} · makes Expr
      ret con Lam _t11 _t12  ; Δ{_t11 _t12} · moves{_t11 _t12} · makes Expr
      ret con Left "cannot apply a number as a function"  ; Δ{} · makes Either$String$Value
      ret con Left "expected a number, got a function"  ; Δ{} · makes Either$String$Int
      ret con Left "expected a number, got a function"  ; Δ{} · makes Either$String$Int
      ret con Left "unexpected end of input"  ; Δ{} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$Expr
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$Expr
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$Value
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$Value
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr  ; Δ{$bindErr} · moves{$bindErr} · makes Either$String$tuple2$Expr$Int
      ret con Left $bindErr$1  ; Δ{$bindErr$1} · moves{$bindErr$1} · makes Either$String$Value
      ret con Left $bindErr$3  ; Δ{$bindErr$3} · moves{$bindErr$3} · makes Either$String$Value
      ret con Left _t0  ; Δ{_t0} · moves{_t0} · makes Either$String$Value
      ret con Left _t0  ; Δ{_t0} · moves{_t0} · makes Either$String$Value
      ret con Left _t9  ; Δ{_t9} · moves{_t9} · makes Either$String$tuple2$Expr$Int
      ret con Let _t15 _t16 _t17  ; Δ{_t15 _t16 _t17} · moves{_t15 _t16 _t17} · makes Expr
      ret con Let _t15 _t16 _t17  ; Δ{_t15 _t16 _t17} · moves{_t15 _t16 _t17} · makes Expr
      ret con Lt _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9} · makes Expr
      ret con Lt _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9} · makes Expr
      ret con Lt l r  ; Δ{} · makes Expr
      ret con Mul _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes Expr
      ret con Mul _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes Expr
      ret con Mul l r  ; Δ{} · makes Expr
      ret con Nil  ; Δ{} · makes List$tuple2$String$Value
      ret con Nil  ; Δ{} · makes List$tuple2$String$Value
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret con Num n  ; Δ{} · makes Expr
      ret con Num n  ; Δ{} · makes Expr
      ret con Right _t0  ; Δ{_t0} · moves{_t0} · makes Either$String$Value
      ret con Right _t11  ; Δ{_t11} · moves{_t11} · makes Either$String$tuple2$Expr$Int
      ret con Right _t3  ; Δ{_t3} · moves{_t3} · makes Either$String$tuple2$Expr$Int
      ret con Right _t4  ; Δ{_t4} · moves{_t4} · makes Either$String$Value
      ret con Right _t4  ; Δ{_t4} · moves{_t4} · makes Either$String$tuple2$Expr$Int
      ret con Right _t4  ; Δ{_t4} · moves{_t4} · makes Either$String$tuple2$Expr$Int
      ret con Right n  ; Δ{} · makes Either$String$Int
      ret con Right n  ; Δ{} · makes Either$String$Int
      ret con Sub _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes Expr
      ret con Sub _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes Expr
      ret con Sub l r  ; Δ{} · makes Expr
      ret con Var _t0  ; Δ{_t0} · moves{_t0} · makes Expr
      ret con Var _t0  ; Δ{_t0} · moves{_t0} · makes Expr
      ret d  ; Δ{}
      ret i  ; Δ{}
      ret if _dd35 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
      ret if _t14 then
      ret if _t2 then
      ret if _t4 then
      ret if _t5 then
      ret if _t8 then
      ret n  ; Δ{}
      ret showInt n  ; Δ{} · makes String
      ret showInt n  ; Δ{} · makes String
      ret z  ; Δ{}
    0 ->
    0 ->
    0 ->
    0 ->
    1 ->
    1 ->
    1 ->
    1 ->
    2 ->
    2 ->
    2 ->
    2 ->
    3 ->
    3 ->
    Add a b ->
    Add a b ->
    Add a b ->
    App f a$11 ->
    App f a$11 ->
    App f a$9 ->
    CloV p b env ->
    CloV p b env ->
    CloV p b env ->
    CloV p b env ->
    CloV p b env ->
    CloV p b env ->
    CloV p body cenv ->
    Cons kv rest ->
    Cons kv rest ->
    Cons kv rest ->
    Cons kv rest ->
    Cons t rest ->
    Cons t rest ->
    Cons t rest ->
    Cons t rest ->
    Cons y ys ->
    Eq a$5 b$6 ->
    Eq a$5 b$6 ->
    Eq a$5 b$6 ->
    If c t el ->
    If c t el ->
    If c t el ->
    IntV n ->
    IntV n ->
    IntV n ->
    IntV n ->
    IntV n ->
    IntV n ->
    IntV n ->
    Just x ->
    Lam p body ->
    Lam x$9 b$10 ->
    Lam x$9 b$10 ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr ->
    Left $bindErr$1 ->
    Left $bindErr$3 ->
    Left msg ->
    Left msg ->
    Let x$10 rhs body$11 ->
    Let x$12 a$13 b$14 ->
    Let x$12 a$13 b$14 ->
    Lt a$7 b$8 ->
    Lt a$7 b$8 ->
    Lt a$7 b$8 ->
    Mul a$3 b$4 ->
    Mul a$3 b$4 ->
    Mul a$3 b$4 ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Num n ->
    Num n ->
    Num n ->
    Right $bind10061 ->
    Right $bind10352 ->
    Right $bind11750 ->
    Right $bind12627 ->
    Right $bind13207 ->
    Right $bind13568 ->
    Right $bind13758 ->
    Right $bind14077 ->
    Right $bind14425 ->
    Right $bind14606 ->
    Right $bind14606 ->
    Right $bind8325 ->
    Right $bind8709 ->
    Right $bind9019 ->
    Right $bind9399 ->
    Right $bind9561 ->
    Right $bind9876 ->
    Right e ->
    Right fv ->
    Right v ->
    Right v ->
    Right va ->
    Right vc ->
    Sub a$1 b$2 ->
    Sub a$1 b$2 ->
    Sub a$1 b$2 ->
    TName x ->
    TName x ->
    TName x ->
    TName x ->
    TNum n ->
    TNum n ->
    TNum n ->
    TNum n ->
    TSym x$1 ->
    TSym x$1 ->
    TSym x$1 ->
    TSym x$1 ->
    Var x ->
    Var x ->
    Var x ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    drop _t3 : String
    drop _t4 : String
    drop _t4 : String
    drop c : Expr
    drop c : Expr
    drop e : Expr
    drop nm : String
    drop nm : String
    drop nm : String
    drop rhs : Expr
    drop s : String
    drop s : String
    drop s : String
    drop s : String
    drop tb : Expr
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
    else
    else
    else
    else
    else
    else
    let _d1000000 = putStrLn _t3  ; Δ{_t3}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = == _tag 1  ; Δ{}
    let _dd1 = == _tag 1  ; Δ{}
    let _dd1 = == _tag 1  ; Δ{}
    let _dd1 = loadraw _p+16  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = == _tag 2  ; Δ{}
    let _dd2 = call axion_drop_Tok _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Value _dd0  ; Δ{}
    let _dd2 = loadraw _p+24  ; Δ{}
    let _dd2 = loadraw _p+8  ; Δ{}
    let _dd2 = loadraw _p+8  ; Δ{}
    let _dd2 = loadraw _p+8  ; Δ{}
    let _dd3 = call axion_drop_Expr _dd1  ; Δ{}
    let _dd3 = loadraw _p+8  ; Δ{}
    let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
    let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
    let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
    let _dd39 = == _tag 2  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd3  ; Δ{}
    let _dd40 = loadraw _p+8  ; Δ{}
    let _dd41 = rtcall axion_str_drop _dd40  ; Δ{}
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
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + i 1  ; Δ{}
    let _t1 = == c 9  ; Δ{}
    let _t1 = tuple l p  ; Δ{} · makes heap
    let _t10 = con Cons _t9 acc  ; Δ{_t9} · moves{_t9} · makes List$Tok
    let _t11 = == c 61  ; Δ{}
    let _t17 = if _t11 then
    let _t2 = == kind 0  ; Δ{}
    let _t2 = call >=$Int c 65  ; Δ{}
    let _t2 = call demo  ; Δ{}
    let _t2 = call isSpaceCh c  ; Δ{}
    let _t2 = call wordAt toks p  ; Δ{} · makes String
    let _t2 = call wordAt toks p  ; Δ{} · makes String
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_cmp s "-"  ; Δ{s}
    let _t2 = rtcall axion_str_cmp s "<"  ; Δ{s}
    let _t2 = rtcall axion_str_cmp x "in"  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t2 = tuple l p  ; Δ{} · makes heap
    let _t3 = + p 1  ; Δ{_t2}
    let _t3 = + p 1  ; Δ{_t2}
    let _t3 = + p 1  ; Δ{}
    let _t3 = + p 1  ; Δ{}
    let _t3 = + p 1  ; Δ{}
    let _t3 = + p 1  ; Δ{}
    let _t3 = + p 1  ; Δ{}
    let _t3 = + p 1  ; Δ{}
    let _t3 = + p 1  ; Δ{}
    let _t3 = + p 1  ; Δ{}
    let _t3 = < _t1 _t2  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = call isDigit _t2  ; Δ{}
    let _t3 = call run arg  ; Δ{} · makes String
    let _t3 = if _t2 then
    let _t4 = call wordAt toks p  ; Δ{} · makes String
    let _t4 = call wordAt toks p  ; Δ{} · makes String
    let _t4 = tuple e _t3  ; Δ{} · makes heap
    let _t5 = rtcall axion_str_cmp _t4 "\\"  ; Δ{_t4}
    let _t5 = rtcall axion_str_cmp _t4 "if"  ; Δ{_t4}
    let _t5 = rtcall axion_strcat "expected " want  ; Δ{} · makes String
    let _t6 = == _t5 0  ; Δ{}
    let _t6 = == _t5 0  ; Δ{}
    let _t7 = + i 2  ; Δ{}
    let _t8 = rtcall axion_strcat "-" ">"  ; Δ{} · makes String
    let _t9 = con TSym _t8  ; Δ{_t8} · moves{_t8} · makes Tok
    let c = rtcall axion_str_at i s  ; Δ{}
    let c = rtcall axion_str_at i s  ; Δ{}
    let ok = if _t2 then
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
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _t2  ; Δ{}
    ret call <=$Int c 122  ; Δ{}
    ret call <=$Int c 57  ; Δ{}
    ret call <=$Int c 57  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Tok _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$Value _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$Value _dd2  ; Δ{}
    ret call isDigitCh c  ; Δ{}
    ret call pAddStep toks 0 l p  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pAppStep toks l p  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pCmpTail toks 3 l p  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pIfElseB toks c tb _t3  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pIfThenB toks c _t3  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pLamBody toks _t2 _t3  ; Δ{_t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
    ret call pLamFinish toks nm _t3  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pLet toks _t3  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pLetBody toks nm rhs _t3  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pLetEq toks _t2 _t3  ; Δ{_t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
    ret call pLetRhs toks nm _t3  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pMulStep toks l p  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call pParen toks _t3  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret call readIntGo s 0 0  ; Δ{} · makes Maybe$Int
    ret call reverseToks$own0 acc  ; Δ{} · makes List$Tok
    ret call tokLoop s _t7 _t10  ; Δ{_t10} · moves{_t10} · makes List$Tok
    ret con Just acc  ; Δ{} · makes Maybe$Int
    ret con Left "expected '->' in lambda"  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret con Left "expected '=' in let"  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret con Left "expected 'else'"  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret con Left "expected 'in' in let"  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret con Left "expected 'then'"  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret con Left "expected a name after 'let'"  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret con Left "expected a parameter name after '\\'"  ; Δ{} · makes Either$String$tuple2$Expr$Int
    ret con Left _t5  ; Δ{_t5} · moves{_t5} · makes Either$String$tuple2$Expr$Int
    ret con Nothing  ; Δ{} · makes Maybe$Int
    ret con Right _t1  ; Δ{_t1} · moves{_t1} · makes Either$String$tuple2$Expr$Int
    ret con Right _t2  ; Δ{_t2} · moves{_t2} · makes Either$String$tuple2$Expr$Int
    ret con Right _t4  ; Δ{_t4} · moves{_t4} · makes Either$String$tuple2$Expr$Int
    ret i  ; Δ{}
    ret if _dd1 then
    ret if _dd1 then
    ret if _dd1 then
    ret if _dd2 then
    ret if _dd39 then
    ret if _t1 then
    ret if _t17 then
    ret if _t2 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t6 then
    ret if _t6 then
    ret if ok then
  ; Δ{$bind10061}
  ; Δ{$bind10352}
  ; Δ{$bind11750}
  ; Δ{$bind12627}
  ; Δ{$bind13207}
  ; Δ{$bind13568}
  ; Δ{$bind13758}
  ; Δ{$bind14077}
  ; Δ{$bind14425}
  ; Δ{$bind14606}
  ; Δ{$bind14606}
  ; Δ{$bind14606}
  ; Δ{$bind14606}
  ; Δ{$bind8325}
  ; Δ{$bind8709}
  ; Δ{$bind9019}
  ; Δ{$bind9399}
  ; Δ{$bind9561}
  ; Δ{$bind9876}
  ; Δ{_t0 body cenv p}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2 na}
  ; Δ{_t3 na}
  ; Δ{kv rest}
  ; Δ{kv rest}
  ; Δ{kv rest}
  ; Δ{nc}
  ; Δ{rest t}
  ; Δ{s}
  ; Δ{s}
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
  drop _t0 : List$Tok
  drop _t0 : List$tuple2$String$Value
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop s : String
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
  let $aliascopy0 = call axion_copy_List$Tok x  ; Δ{} · makes List$Tok
  let $aliascopy0 = x  ; Δ{}
  let _d1000000 = call dispatch _t0  ; Δ{_t0}
  let _d1000000 = call foldl$Tok$List$Tok _t0 acc _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Tok
  let _d1000000 = call foldl$Tok$List$Tok _t0 acc _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Tok
  let _d1000000 = call maybe$Int$Int d _t0 m  ; Δ{_t0}
  let _d1000000 = call runToks _t0  ; Δ{_t0} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_Expr _dd0  ; Δ{}
  let _dd1 = call axion_drop_Value _dd0  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = == _tag 0  ; Δ{}
  let _dd4 = == _tag 0  ; Δ{}
  let _dd4 = == _tag 0  ; Δ{}
  let _dd42 = == _tag 1  ; Δ{}
  let _dd5 = == _tag 1  ; Δ{}
  let _dd5 = == _tag 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + p 1  ; Δ{}
  let _t0 = + p 1  ; Δ{}
  let _t0 = + p 1  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = == c 32  ; Δ{}
  let _t0 = == c 45  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call >=$Int c 97  ; Δ{}
  let _t0 = call eval env a  ; Δ{} · makes Either$String$Value
  let _t0 = call eval env c  ; Δ{} · makes Either$String$Value
  let _t0 = call eval env f  ; Δ{} · makes Either$String$Value
  let _t0 = call eval env rhs  ; Δ{} · makes Either$String$Value
  let _t0 = call isAlphaCh c  ; Δ{}
  let _t0 = call kindAt toks p  ; Δ{}
  let _t0 = call kindAt toks p  ; Δ{}
  let _t0 = call pAdd toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pApp toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pAtom toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pAtom toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks 0  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks 0  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pExpr toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call pMul toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t0 = call parseAt toks  ; Δ{} · makes Either$String$Expr
  let _t0 = call readInt s  ; Δ{} · makes Maybe$Int
  let _t0 = call run "1 + 2 * 3"  ; Δ{} · makes String
  let _t0 = call startsAtomAt toks p  ; Δ{}
  let _t0 = call tokenize src  ; Δ{} · makes List$Tok
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = call wordAt toks p  ; Δ{} · makes String
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$1  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Tok
  let _t0 = con Nil  ; Δ{} · makes List$Tok
  let _t0 = con Nil  ; Δ{} · makes List$Tok
  let _t0 = con Nil  ; Δ{} · makes List$tuple2$String$Value
  let _t0 = rtcall axion_getarg 0  ; Δ{} · makes String
  let _t0 = rtcall axion_str_cmp s "*"  ; Δ{s}
  let _t0 = rtcall axion_str_cmp s "+"  ; Δ{s}
  let _t0 = rtcall axion_str_cmp s "=="  ; Δ{s}
  let _t0 = rtcall axion_str_cmp x "let"  ; Δ{}
  let _t0 = rtcall axion_str_len arg  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = == _t0 0  ; Δ{s}
  let _t1 = == _t0 0  ; Δ{s}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 1  ; Δ{}
  let _t1 = == _t0 1  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call copy~$List$Tok ts  ; Δ{_t0} · makes List$Tok
  let _t1 = call copy~$List$Tok$own0 ts  ; Δ{_t0} · makes List$Tok
  let _t1 = call eval _t0 e  ; Δ{_t0} · makes Either$String$Value
  let _t1 = call pAdd toks _t0  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t1 = call pApp toks _t0  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t1 = call pMul toks _t0  ; Δ{} · makes Either$String$tuple2$Expr$Int
  let _t1 = if _t0 then
  let _t1 = putStrLn _t0  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "("  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "->"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "="  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "else"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "in"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "let"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "then"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 want  ; Δ{_t0}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t6 = if _t0 then
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let k = call kindAt toks p  ; Δ{}
  let k = call kindAt toks p  ; Δ{}
  let s = call wordAt toks p  ; Δ{} · makes String
  let s = call wordAt toks p  ; Δ{} · makes String
  let s = call wordAt toks p  ; Δ{} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call fromMaybe$Int 0 _t0  ; Δ{_t0} · moves{_t0}
  ret call hoflam11 eta$1 eta$2  ; Δ{} · makes List$Tok
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call pCmp toks p  ; Δ{} · makes Either$String$tuple2$Expr$Int
  ret call revToksGo ts _t0  ; Δ{_t0} · moves{_t0} · makes List$Tok
  ret call revToksGo$own0 ts _t0  ; Δ{_t0} · moves{_t0} · makes List$Tok
  ret call tokLoop s 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$Tok
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t0 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case e of
  ret case e of
  ret case e of
  ret case env of
  ret case env of
  ret case env of
  ret case env of
  ret case fv of
  ret case k of
  ret case k of
  ret case m of
  ret case op of
  ret case op of
  ret case t of
  ret case t of
  ret case t of
  ret case t of
  ret case toks of
  ret case toks of
  ret case toks of
  ret case toks of
  ret case v of
  ret case v of
  ret case v of
  ret case v of
  ret case v of
  ret case v of
  ret case xs of
  ret con Cons t a  ; Δ{} · makes List$Tok
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd4 then
  ret if _dd4 then
  ret if _dd4 then
  ret if _dd42 then
  ret if _dd5 then
  ret if _dd5 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t6 then
  ret if b then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_strcat s ""  ; Δ{} · makes String
  ret x  ; Δ{}
<=$Int x y  =
>=$Int x y  =
applyClo fv env a  =
applyOp op x y  =
asInt v  =
asInt$own0 v  =
axion_drop_Array _p  =
axion_drop_Either$String _p  =
axion_drop_Either$String$Expr _p  =
axion_drop_Either$String$Int _p  =
axion_drop_Either$String$Value _p  =
axion_drop_Either$String$tuple2$Expr$Int _p  =
axion_drop_Expr _p  =
axion_drop_List _p  =
axion_drop_List$Tok _p  =
axion_drop_List$tuple2$String$Value _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Tok _p  =
axion_drop_Value _p  =
axion_drop_tuple2$Expr$Int _p  =
axion_drop_tuple2$String$Value _p  =
copyEnv env  =
copyEnv$own0 env  =
copyExpr e  =
copyExpr$own0 e  =
copyStr s  =
copyValue v  =
copyValue$own0 v  =
copy~$List$Tok x  =
copy~$List$Tok$own0 x  =
demo  =
dispatch arg  =
envLookup k env  =
envLookup$own1 k env  =
eval env e  =
evalApp env f a  =
evalArith env a b op  =
evalIf env c t el  =
evalLet env x rhs body  =
expectWord toks want e p  =
foldl$Tok$List$Tok f z xs  =
fromMaybe$Int d m  =
hoflam11 a t  =
isAlnumCh c  =
isAlphaCh c  =
isDigit c  =
isDigitCh c  =
isKeyword x  =
isSpaceCh c  =
kindAt toks i  =
kindAt$own0 toks i  =
lam$0 [env ]eta$1 eta$2  =
lam$1 [env ]x  =
le$Int x y  =
main  =
maybe$Int$Int d f m  =
mkBin op l r  =
not b  =
numAt toks i  =
pAdd toks p  =
pAddLoop toks l p  =
pAddStep toks op l p  =
pApp toks p  =
pAppLoop toks l p  =
pAppStep toks l p  =
pAtom toks p  =
pAtomName toks p  =
pAtomSym toks p  =
pCmp toks p  =
pCmpAfter toks l p  =
pCmpTail toks op l p  =
pExpr toks p  =
pIf toks p  =
pIfElse toks c tb p  =
pIfElseB toks c tb p  =
pIfThen toks c p  =
pIfThenB toks c p  =
pLam toks p  =
pLamBody toks nm p  =
pLamFinish toks nm p  =
pLet toks p  =
pLetBody toks nm rhs p  =
pLetEq toks nm p  =
pLetIn toks nm rhs p  =
pLetRhs toks nm p  =
pMul toks p  =
pMulLoop toks l p  =
pMulStep toks l p  =
pParen toks p  =
parseAt toks  =
parseAt$own0 toks  =
readInt s  =
readIntGo s i acc  =
readIntOr s  =
revToksGo ts acc  =
revToksGo$own0 ts acc  =
reverseToks ts  =
reverseToks$own0 ts  =
run src  =
runEval e  =
runToks toks  =
scanWhile s i kind  =
showValue v  =
showValue$own0 v  =
startsAtomAt toks p  =
tokKind t  =
tokKind$own0 t  =
tokLoop s i acc  =
tokNum t  =
tokSym s i c acc  =
tokWord t  =
tokenize s  =
wordAt toks i  =

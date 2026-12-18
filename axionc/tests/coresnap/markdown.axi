











































































































































































































































                                          ret 1  ; Δ{}
                                          ret == c 35  ; Δ{}
                                        else
                                        let _t19 = == c 37  ; Δ{}
                                        ret 1  ; Δ{}
                                        ret if _t19 then
                                      else
                                      let _t18 = == c 44  ; Δ{}
                                      ret 1  ; Δ{}
                                      ret if _t18 then
                                    else
                                    let _t17 = == c 36  ; Δ{}
                                    ret 1  ; Δ{}
                                    ret if _t17 then
                                  else
                                  let _t16 = == c 43  ; Δ{}
                                  ret 1  ; Δ{}
                                  ret if _t16 then
                                else
                                let _t15 = == c 61  ; Δ{}
                                ret 1  ; Δ{}
                                ret if _t15 then
                              else
                              let _t14 = == c 64  ; Δ{}
                              ret 1  ; Δ{}
                              ret if _t14 then
                            else
                            let _t13 = == c 58  ; Δ{}
                            ret 1  ; Δ{}
                            ret if _t13 then
                          else
                          let _t12 = == c 63  ; Δ{}
                          ret 1  ; Δ{}
                          ret if _t12 then
                        else
                        let _t11 = == c 47  ; Δ{}
                        ret 1  ; Δ{}
                        ret if _t11 then
                      else
                      let _t10 = == c 59  ; Δ{}
                      ret 1  ; Δ{}
                      ret if _t10 then
                    else
                    let _t23 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
                    let _t24 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
                    let _t9 = == c 41  ; Δ{}
                    ret 1  ; Δ{}
                    ret call list _t23  ; Δ{_t23} · moves{_t23} · makes List$Block
                    ret call paragraph _t24  ; Δ{_t24} · moves{_t24} · makes List$Block
                    ret if _t9 then
                  drop t : String
                  drop t : String
                  drop t : String
                  drop t : String
                  else
                  else
                  let _d1000000 = call from off t  ; Δ{after body l t} · makes String
                  let _rcl2000009 = after  ; Δ{after blocks l} · moves{after}
                  let _t20 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
                  let _t21 = call listMarker t  ; Δ{l rest t} · makes Marker
                  let _t22 = call isMarker$own0 _t21  ; Δ{_t21 l rest} · moves{_t21}
                  let _t8 = == c 40  ; Δ{}
                  ret 0  ; Δ{blocks l}
                  ret 1  ; Δ{after blocks l}
                  ret 1  ; Δ{}
                  ret _d1000000  ; Δ{_d1000000 after body l} · moves{_d1000000}
                  ret _rcl2000009  ; Δ{blocks l}
                  ret call dropWhile$$isBlank after  ; Δ{after blocks l} · moves{after} · makes List$String
                  ret call not loose  ; Δ{blocks l}
                  ret call quote _t20  ; Δ{_t20} · moves{_t20} · makes List$Block
                  ret gap  ; Δ{after blocks l}
                  ret if _t22 then
                  ret if _t8 then
                  ret rtcall axion_strcat "" ""  ; Δ{after body l} · makes String
                drop _t2
                drop _t2
                drop _t25
                drop _t7
                drop _t8 : String
                drop l : String
                drop l : String
                drop l : String
                drop t : String
                else
                else
                else
                else
                else
                else
                let _dd0 = loadraw _p+8  ; Δ{}
                let _dfree = rtcall axion_free _p  ; Δ{}
                let _dfree = rtcall axion_free _p  ; Δ{}
                let _t10 = con Cons first body  ; Δ{after body l} · moves{body} · makes List$String
                let _t11 = call itemLoose blocks  ; Δ{after blocks l}
                let _t12 = if tight then
                let _t13 = con Cons blocks acc  ; Δ{blocks l} · moves{blocks} · makes List$List$Block
                let _t16 = con BRule  ; Δ{l rest} · makes Block
                let _t17 = call parseBlocks rest  ; Δ{_t16 l rest} · moves{rest} · makes List$Block
                let _t18 = rtcall axion_str_at 0 t  ; Δ{l rest t}
                let _t19 = == _t18 62  ; Δ{l rest t}
                let _t26 = call indentOf l  ; Δ{after$4 body$3 l}
                let _t27 = call from _t26 l  ; Δ{after$4 body$3 l} · makes String
                let _t28 = con Cons _t27 body$3  ; Δ{_t27 after$4 body$3 l} · moves{_t27 body$3} · makes List$String
                let _t3 = 1  ; Δ{back rest}
                let _t3 = call ruleOf3 op cl orig cOpen corig  ; Δ{rest}
                let _t4 = con TDelim c n op cl orig _t3  ; Δ{back rest} · makes Tok
                let _t5 = con Cons _t4 back  ; Δ{_t4 back rest} · moves{_t4 back} · makes List$Tok
                let _t6 = con Nil  ; Δ{m rest} · makes List$Tok
                let _t7 = == c 39  ; Δ{}
                let _t7 = call matchAt m n op cl orig rest  ; Δ{_t6 m rest} · moves{m rest} · makes List$Tok
                let _t8 = call from w t  ; Δ{after body l t} · makes String
                let _t9 = call isBlank _t8  ; Δ{_t8 after body l t}
                let blocks = call parseBlocks _t10  ; Δ{_t10 after l} · moves{_t10} · makes List$Block
                let first = if _t9 then
                let gap = call blankThenItem kind after  ; Δ{after blocks l}
                let loose = if _t11 then
                let next = if gap then
                ret 0  ; Δ{rest}
                ret 0  ; Δ{}
                ret 1  ; Δ{}
                ret 1  ; Δ{}
                ret == c 96  ; Δ{}
                ret call axion_drop_List$Ref _dd0  ; Δ{}
                ret call listGo kind start _t12 _t13 next  ; Δ{_t13} · moves{_t13} · makes List$Block
                ret call not _t3  ; Δ{rest}
                ret call resolve _t5 rest  ; Δ{_t5 rest} · moves{_t5 rest} · makes List$Tok
                ret call resolve _t6 _t7  ; Δ{_t6 _t7} · moves{_t6 _t7} · makes List$Tok
                ret con Cons _t16 _t17  ; Δ{_t16 _t17} · moves{_t16 _t17} · makes List$Block
                ret con Split _t28 after$4  ; Δ{_t28 after$4} · moves{_t28 after$4} · makes Split
                ret if _t19 then
                ret if _t7 then
              Found m ->
              NotFound back ->
              Split body after ->
              Split body$3 after$4 ->
              drop _t0 : Marker
              drop _t0 : Marker
              drop _t14
              drop _t20 : String
              drop _t21
              drop _t7
              drop l : String
              drop l : String
              drop l : String
              drop t : String
              else
              else
              else
              else
              else
              let _dd1 = == _tag 7  ; Δ{}
              let _dd2 = loadraw _p+32  ; Δ{}
              let _dfree = rtcall axion_free _p  ; Δ{}
              let _t10 = call atxLevel t  ; Δ{l rest t}
              let _t11 = call atxLevel t  ; Δ{l rest t}
              let _t12 = call atxText _t11 t  ; Δ{l rest t} · makes String
              let _t13 = con BHead _t10 _t12  ; Δ{_t12 l rest} · moves{_t12} · makes Block
              let _t14 = call parseBlocks rest  ; Δ{_t13 l rest} · moves{rest} · makes List$Block
              let _t15 = call from col l  ; Δ{after$2 body$1 l} · makes String
              let _t15 = call isRule t  ; Δ{l rest t}
              let _t16 = con Cons _t15 body$1  ; Δ{_t15 after$2 body$1 l} · moves{_t15 body$1} · makes List$String
              let _t19 = call indentOf l  ; Δ{l rest}
              let _t2 = > n 0  ; Δ{rest}
              let _t20 = call from _t19 l  ; Δ{l rest} · makes String
              let _t21 = call listMarker _t20  ; Δ{_t20 l rest} · makes Marker
              let _t22 = call isMarker$own0 _t21  ; Δ{_t21 l rest} · moves{_t21}
              let _t22 = con Cons l body$1  ; Δ{after$2 body$1 l} · moves{body$1 l} · makes List$String
              let _t6 = == c 42  ; Δ{}
              let _t6 = == c 62  ; Δ{}
              let _t8 = con Cons "" body  ; Δ{after body l} · moves{body} · makes List$String
              ret ""  ; Δ{b rest s}
              ret ""  ; Δ{}
              ret "\n"  ; Δ{b rest s}
              ret "\n"  ; Δ{}
              ret 0  ; Δ{l rest}
              ret 0  ; Δ{l rest}
              ret 0  ; Δ{rest}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret == num 1  ; Δ{}
              ret call axion_drop_List$List$Block _dd2  ; Δ{}
              ret call not _t22  ; Δ{l rest}
              ret call not inPara  ; Δ{l rest}
              ret con Cons _t13 _t14  ; Δ{_t13 _t14} · moves{_t13 _t14} · makes List$Block
              ret con Split _t16 after$2  ; Δ{_t16 after$2} · moves{_t16 after$2} · makes Split
              ret con Split _t22 after$2  ; Δ{_t22 after$2} · moves{_t22 after$2} · makes Split
              ret con Split _t8 after  ; Δ{_t8 after} · moves{_t8 after} · makes Split
              ret if _dd1 then
              ret if _t15 then
              ret if _t2 then
              ret if _t6 then
              ret if _t6 then
            Split body after ->
            Split body$1 after$2 ->
            Split body$1 after$2 ->
            drop _t0 : Marker
            drop _t11
            drop _t11
            drop _t16
            drop _t3
            drop _t5
            drop b : Block
            drop kept : List$String
            drop l : String
            drop l : String
            drop l : String
            drop l : String
            drop m
            drop m
            drop t : String
            drop t : String
            drop t : String
            drop t : String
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
            let _d1000000 = call fenced$own2 ind t rest  ; Δ{l rest t} · moves{rest} · makes List$Block
            let _d1000000 = call startsList t  ; Δ{t}
            let _dd3 = == _tag 4  ; Δ{}
            let _dd4 = loadraw _p+8  ; Δ{}
            let _dfree = rtcall axion_free _p  ; Δ{}
            let _t0 = 1  ; Δ{}
            let _t0 = call inline refs s  ; Δ{b rest s} · makes String
            let _t0 = call inline refs s  ; Δ{} · makes String
            let _t1 = 0  ; Δ{_t0 b rest s}
            let _t1 = 0  ; Δ{_t0}
            let _t1 = 0  ; Δ{}
            let _t1 = con Nil  ; Δ{rest} · makes List$Tok
            let _t12 = + i 1  ; Δ{}
            let _t12 = call dedent ind l  ; Δ{after body l} · makes String
            let _t12 = call dedent ind l  ; Δ{after body} · makes String
            let _t13 = - depth 1  ; Δ{}
            let _t13 = call indentOf inner  ; Δ{l rest}
            let _t13 = con Cons _t12 body  ; Δ{_t12 after body} · moves{_t12 body} · makes List$String
            let _t13 = con Cons _t12 body  ; Δ{_t12 after body} · moves{_t12 body} · makes List$String
            let _t14 = call >=$Int _t13 4  ; Δ{l rest}
            let _t15 = if _t14 then
            let _t17 = call interrupts l  ; Δ{l rest}
            let _t17 = con Cons inner body  ; Δ{after body l} · moves{body} · makes List$String
            let _t18 = call not _t17  ; Δ{l rest}
            let _t2 = call findOpener c orig op _t1 before  ; Δ{_t1 rest} · moves{_t1} · makes Found
            let _t2 = call itemBody refs tight _t1 rest  ; Δ{_t0} · makes List$String
            let _t2 = call itemBody$own3 refs tight _t1 rest  ; Δ{_t0 b rest s} · moves{rest} · makes List$String
            let _t2 = rtcall axion_strcat l ""  ; Δ{} · makes String
            let _t24 = 1  ; Δ{l rest}
            let _t25 = call itemGo col _t24 rest  ; Δ{l rest} · moves{rest} · makes Split
            let _t29 = con Nil  ; Δ{l rest} · makes List$String
            let _t3 = if nl then
            let _t3 = if nl then
            let _t3 = rtcall axion_strcat d ""  ; Δ{_t2} · makes String
            let _t30 = con Cons l rest  ; Δ{_t29 l rest} · moves{l rest} · makes List$String
            let _t4 = call blockHtml refs b  ; Δ{} · makes List$String
            let _t4 = call blockHtml$own1 refs b  ; Δ{b rest s} · moves{b} · makes List$String
            let _t4 = con Cons l defs  ; Δ{body defs l} · moves{defs l} · makes List$String
            let _t4 = rtcall axion_strcat t ""  ; Δ{_t2 _t3} · makes String
            let _t5 = 1  ; Δ{_t4 rest s}
            let _t5 = 1  ; Δ{_t4}
            let _t5 = == c 126  ; Δ{}
            let _t5 = == c 60  ; Δ{}
            let _t5 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
            let _t5 = con Match inner d n op cl orig done rest  ; Δ{rest} · moves{rest} · makes Match
            let _t5 = con Nil  ; Δ{blanks kept l} · makes List$String
            let _t5 = con Ref _t2 _t3 _t4  ; Δ{_t2 _t3 _t4} · moves{_t2 _t3 _t4} · makes Ref
            let _t6 = + ind off  ; Δ{l rest t}
            let _t6 = == k 42  ; Δ{_t0}
            let _t6 = call dedent 4 l  ; Δ{after body l} · makes String
            let _t6 = call itemBody refs tight _t5 rest  ; Δ{_t4} · makes List$String
            let _t6 = call itemBody$own3 refs tight _t5 rest  ; Δ{_t4 rest s} · moves{rest} · makes List$String
            let _t6 = con Cons l blanks  ; Δ{_t5 blanks kept l} · moves{blanks l} · makes List$String
            let _t6 = con TDelim d n op cl orig done  ; Δ{rest} · makes Tok
            let _t7 = call append _t4 _t6  ; Δ{_t4 _t6 s} · moves{_t4 _t6} · makes List$String
            let _t7 = call append _t4 _t6  ; Δ{_t4 _t6} · moves{_t4 _t6} · makes List$String
            let _t7 = call itemLines _t6 rest  ; Δ{l rest t} · moves{rest} · makes Split
            let _t7 = con Cons _t6 body  ; Δ{_t6 after body l} · moves{_t6 body} · makes List$String
            let _t7 = con Cons _t6 inner  ; Δ{_t6 rest} · moves{_t6} · makes List$Tok
            let _t7 = con Cons l kept  ; Δ{blanks kept l} · moves{kept l} · makes List$String
            let _t8 = call atxLevel t  ; Δ{l rest t}
            let _t8 = con TDelim c n op cl orig done  ; Δ{rest} · makes Tok
            let _t9 = > _t8 0  ; Δ{l rest t}
            let _t9 = con Cons _t8 before  ; Δ{_t8 rest} · moves{_t8} · makes List$Tok
            ret ""  ; Δ{b rest}
            ret ""  ; Δ{}
            ret "\n"  ; Δ{b rest}
            ret "\n"  ; Δ{}
            ret -1  ; Δ{}
            ret 0  ; Δ{blanks kept l}
            ret 0  ; Δ{l rest}
            ret 0  ; Δ{l rest}
            ret 0  ; Δ{rest}
            ret 0  ; Δ{rest}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret == c 45  ; Δ{}
            ret == c 58  ; Δ{}
            ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
            ret _d1000000  ; Δ{}
            ret call attrs s v  ; Δ{}
            ret call axion_drop_List$Block _dd4  ; Δ{}
            ret call bareEnd s _t12 _t13  ; Δ{}
            ret call findOpener c corig cOpen _t7 rest  ; Δ{_t7 rest} · moves{_t7 rest} · makes Found
            ret call findRef label rest  ; Δ{} · makes Maybe$Ref
            ret call finishList$own3 kind start tight acc _t5  ; Δ{_t5} · moves{_t5} · makes List$Block
            ret call isBlank l  ; Δ{blanks kept l}
            ret call looseGo _t0 _t1 rest  ; Δ{}
            ret call not _t15  ; Δ{l rest}
            ret call not done  ; Δ{rest}
            ret call resolve _t9 rest  ; Δ{_t9 rest} · moves{_t9 rest} · makes List$Tok
            ret case _t2 of
            ret case _t25 of
            ret case _t7 of
            ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
            ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
            ret con Cons _t3 _t7  ; Δ{_t7 s} · moves{_t7} · makes List$String
            ret con Cons _t3 _t7  ; Δ{_t7} · moves{_t7} · makes List$String
            ret con Found _t5  ; Δ{_t5} · moves{_t5} · makes Found
            ret con Just _t5  ; Δ{_t5} · moves{_t5} · makes Maybe$Ref
            ret con Split _t13 after  ; Δ{_t13 after} · moves{_t13 after} · makes Split
            ret con Split _t13 after  ; Δ{_t13 after} · moves{_t13 after} · makes Split
            ret con Split _t17 after  ; Δ{_t17 after} · moves{_t17 after} · makes Split
            ret con Split _t29 _t30  ; Δ{_t29 _t30} · moves{_t29 _t30} · makes Split
            ret con Split _t4 body  ; Δ{_t4 body} · moves{_t4 body} · makes Split
            ret con Split _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes Split
            ret con Split _t7 after  ; Δ{_t7 after} · moves{_t7 after} · makes Split
            ret con Split _t7 blanks  ; Δ{_t7 blanks} · moves{_t7 blanks} · makes Split
            ret i  ; Δ{}
            ret if _dd3 then
            ret if _t18 then
            ret if _t5 then
            ret if _t5 then
            ret if _t6 then
            ret if _t9 then
            ret if op then
          Marker k num w off ->
          NoMarker ->
          Split body after ->
          Split body after ->
          Split body after ->
          Split body after ->
          Split defs body ->
          drop _d1000000 : String
          drop _rclw2000014 : List$Ref
          drop _t0 : Marker
          drop _t1
          drop _t1
          drop _t1
          drop _t2
          drop _t27 : String
          drop _t27 : String
          drop _t28 : String
          drop _t28 : String
          drop _t4 : String
          drop _t8 : String
          drop _t8 : String
          drop b
          drop b
          drop d : String
          drop l : String
          drop label : String
          drop r
          drop t
          drop t
          drop t : String
          drop t : String
          drop t : String
          drop t : String
          drop t : String
          drop t : String
          drop t : String
          drop t : String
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
          let _d1000000 = call from 2 t  ; Δ{l rest t} · makes String
          let _d1000000 = call isBlank _t8  ; Δ{_t8 l rest}
          let _d1000000 = call isBlank _t8  ; Δ{_t8}
          let _d1000000 = loadraw r+0  ; Δ{d r t}
          let _d1000000 = rtcall axion_strcat "<ol start=\"" _t28  ; Δ{_t28 items} · makes String
          let _d1000000 = rtcall axion_strcat "<ol start=\"" _t28  ; Δ{_t28} · makes String
          let _d1000001 = call from 1 t  ; Δ{l rest t} · makes String
          let _dd5 = == _tag 3  ; Δ{}
          let _dd6 = loadraw _p+8  ; Δ{}
          let _dd7 = loadraw _p+16  ; Δ{}
          let _dd8 = rtcall axion_str_drop _dd7  ; Δ{}
          let _dd9 = rtcall axion_str_drop _dd6  ; Δ{}
          let _dfree = rtcall axion_free _p  ; Δ{}
          let _t0 = if cl then
          let _t0 = rtcall axion_str_cmp l label  ; Δ{}
          let _t1 = == _t0 0  ; Δ{}
          let _t1 = == d c  ; Δ{rest}
          let _t10 = + i 1  ; Δ{}
          let _t10 = - n 1  ; Δ{}
          let _t10 = 1  ; Δ{_t9 rest}
          let _t10 = 1  ; Δ{_t9}
          let _t10 = == _t9 62  ; Δ{t}
          let _t10 = con Cons l rest  ; Δ{_t9 l rest} · moves{l rest} · makes List$String
          let _t10 = con Cons t before  ; Δ{rest t} · moves{t} · makes List$Tok
          let _t11 = + k 1  ; Δ{}
          let _t11 = 0  ; Δ{}
          let _t11 = == depth 0  ; Δ{}
          let _t11 = call interrupts inner  ; Δ{l rest}
          let _t11 = call itemBody refs tight _t10 rest  ; Δ{_t9} · makes List$String
          let _t11 = call itemBody$own3 refs tight _t10 rest  ; Δ{_t9 rest} · moves{rest} · makes List$String
          let _t11 = call linkHtml refs img text d t  ; Δ{d t} · makes String
          let _t11 = rtcall axion_str_at _t10 s  ; Δ{}
          let _t12 = call append _t9 _t11  ; Δ{_t11 _t9} · moves{_t11 _t9} · makes List$String
          let _t12 = call append _t9 _t11  ; Δ{_t11 _t9} · moves{_t11 _t9} · makes List$String
          let _t12 = call not _t11  ; Δ{l rest}
          let _t12 = call skipWs s _t11  ; Δ{}
          let _t12 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
          let _t12 = con TRaw _t11  ; Δ{_t11} · moves{_t11} · makes Tok
          let _t12 = rtcall axion_chr c  ; Δ{} · makes String
          let _t13 = 1  ; Δ{l rest}
          let _t13 = < v 0  ; Δ{}
          let _t13 = call indentOf l  ; Δ{l rest}
          let _t13 = call tokens refs s next next  ; Δ{_t12} · makes List$Tok
          let _t13 = con Cons _t12 acc  ; Δ{_t12} · moves{_t12} · makes List$String
          let _t14 = + i 1  ; Δ{}
          let _t14 = call from _t13 l  ; Δ{l rest} · makes String
          let _t14 = call itemGo col _t13 rest  ; Δ{l rest} · moves{rest} · makes Split
          let _t14 = con Cons _t12 _t13  ; Δ{_t12 _t13} · moves{_t12 _t13} · makes List$Tok
          let _t15 = con Cons _t14 acc  ; Δ{_t14 l rest} · moves{_t14} · makes List$String
          let _t18 = call interrupts l  ; Δ{l rest}
          let _t2 = call codeText$own0 kept  ; Δ{blanks kept rest} · moves{kept} · makes String
          let _t2 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
          let _t20 = 1  ; Δ{l rest}
          let _t21 = call quoteLines _t20 rest  ; Δ{l rest} · moves{rest} · makes Split
          let _t23 = con Nil  ; Δ{l rest} · makes List$String
          let _t23 = if prevText then
          let _t24 = con Cons l rest  ; Δ{_t23 l rest} · moves{l rest} · makes List$String
          let _t27 = call show$Int start  ; Δ{items} · makes String
          let _t27 = call show$Int start  ; Δ{} · makes String
          let _t28 = rtcall axion_strcat _t27 "\">\n"  ; Δ{_t27 items} · makes String
          let _t28 = rtcall axion_strcat _t27 "\">\n"  ; Δ{_t27} · makes String
          let _t3 = 1  ; Δ{l rest}
          let _t3 = call indentOf m  ; Δ{}
          let _t3 = call markerKind m  ; Δ{l m rest t}
          let _t3 = call null kept  ; Δ{blanks kept l}
          let _t3 = con BCode "" _t2  ; Δ{_t2 blanks rest} · moves{_t2} · makes Block
          let _t4 = == c 33  ; Δ{}
          let _t4 = == c 61  ; Δ{}
          let _t4 = call append$String blanks rest  ; Δ{_t3 blanks rest} · moves{blanks rest} · makes List$String
          let _t4 = call from _t3 m  ; Δ{} · makes String
          let _t4 = con Nil  ; Δ{l rest} · makes List$List$Block
          let _t4 = if _t1 then
          let _t4 = if _t3 then
          let _t5 = == k 43  ; Δ{_t0}
          let _t5 = call listMarker _t4  ; Δ{_t4} · makes Marker
          let _t5 = call parseBlocks _t4  ; Δ{_t3 _t4} · moves{_t4} · makes List$Block
          let _t5 = con Cons l rest  ; Δ{_t4 l rest} · moves{l rest} · makes List$String
          let _t5 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
          let _t6 = 0  ; Δ{l rest}
          let _t6 = call fenceLen t  ; Δ{l rest t}
          let _t6 = call markerKind$own0 _t5  ; Δ{_t5} · moves{_t5}
          let _t7 = == c 46  ; Δ{}
          let _t7 = == c 95  ; Δ{}
          let _t7 = > _t6 0  ; Δ{l rest t}
          let _t7 = call itemGo col _t6 rest  ; Δ{l rest} · moves{rest} · makes Split
          let _t7 = call runLen t 0 c  ; Δ{l rest t}
          let _t7 = call runLen t 0 c  ; Δ{t}
          let _t8 = + i 1  ; Δ{}
          let _t8 = + w 1  ; Δ{}
          let _t8 = call from _t7 t  ; Δ{l rest t} · makes String
          let _t8 = call from _t7 t  ; Δ{t} · makes String
          let _t8 = con Cons t inner  ; Δ{rest t} · moves{t} · makes List$Tok
          let _t8 = if nl then
          let _t8 = if nl then
          let _t9 = + w n  ; Δ{}
          let _t9 = 1  ; Δ{}
          let _t9 = call blockHtml refs b  ; Δ{} · makes List$String
          let _t9 = call blockHtml$own1 refs b  ; Δ{b rest} · moves{b} · makes List$String
          let _t9 = con Nil  ; Δ{l rest} · makes List$String
          let _t9 = rtcall axion_str_at 0 t  ; Δ{t}
          let _t9 = rtcall axion_str_at d s  ; Δ{}
          let ind = call indentOf l  ; Δ{l rest}
          let t = call from ind l  ; Δ{l rest} · makes String
          let v = call attrValueEnd s _t12  ; Δ{}
          ret 0  ; Δ{l m rest t}
          ret 0  ; Δ{l rest}
          ret 0  ; Δ{l rest}
          ret 0  ; Δ{l rest}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{l rest}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret == _t11 41  ; Δ{}
          ret == _t3 kind  ; Δ{l m rest t}
          ret == _t6 kind  ; Δ{}
          ret == _t9 41  ; Δ{}
          ret == c -1  ; Δ{}
          ret == c 45  ; Δ{}
          ret _d1000000  ; Δ{_d1000000 items} · moves{_d1000000}
          ret _d1000000  ; Δ{_d1000000 l rest} · moves{_d1000000}
          ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
          ret _d1000000  ; Δ{l rest}
          ret _d1000000  ; Δ{}
          ret _d1000001  ; Δ{_d1000001 l rest} · moves{_d1000001}
          ret call <=$Int c 126  ; Δ{}
          ret call attrs s n  ; Δ{}
          ret call bareEnd s _t14 depth  ; Δ{}
          ret call codeBlock _t5  ; Δ{_t5} · moves{_t5} · makes List$Block
          ret call findOpener c corig cOpen _t8 rest  ; Δ{_t8 rest} · moves{_t8 rest} · makes Found
          ret call finishPara$own0 acc _t12  ; Δ{_t12} · moves{_t12} · makes List$Block
          ret call itemBody refs tight nl rest  ; Δ{} · makes List$String
          ret call itemBody refs tight nl rest  ; Δ{} · makes List$String
          ret call itemBody$own3 refs tight nl rest  ; Δ{rest} · moves{rest} · makes List$String
          ret call itemBody$own3 refs tight nl rest  ; Δ{rest} · moves{rest} · makes List$String
          ret call listGo kind num _t3 _t4 _t5  ; Δ{_t4 _t5} · moves{_t4 _t5} · makes List$Block
          ret call looseGo seen gap rest  ; Δ{}
          ret call looseGo seen seen rest  ; Δ{}
          ret call not _t18  ; Δ{l rest}
          ret call paraGo _t15 rest  ; Δ{_t15 rest} · moves{_t15 rest} · makes List$Block
          ret call paragraph _t2  ; Δ{_t2} · moves{_t2} · makes List$Block
          ret call resolve _t10 rest  ; Δ{_t10 rest} · moves{_t10 rest} · makes List$Tok
          ret call startsAt col rest  ; Δ{l rest}
          ret call stripGo s _t10 _t11 _t13  ; Δ{_t13} · moves{_t13} · makes List$String
          ret call stripGo s _t8 _t9 acc  ; Δ{} · makes List$String
          ret call textTok s st i _t14  ; Δ{_t14} · moves{_t14} · makes List$Tok
          ret case _t14 of
          ret case _t21 of
          ret case _t7 of
          ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$Block
          ret con Cons _t8 _t12  ; Δ{_t12} · moves{_t12} · makes List$String
          ret con Cons _t8 _t12  ; Δ{_t12} · moves{_t12} · makes List$String
          ret con Marker kind num w _t8  ; Δ{} · makes Marker
          ret con Marker kind num w _t9  ; Δ{} · makes Marker
          ret con Split _t23 _t24  ; Δ{_t23 _t24} · moves{_t23 _t24} · makes Split
          ret con Split _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9} · makes Split
          ret if _dd5 then
          ret if _t0 then
          ret if _t1 then
          ret if _t10 then
          ret if _t11 then
          ret if _t12 then
          ret if _t13 then
          ret if _t23 then
          ret if _t4 then
          ret if _t4 then
          ret if _t4 then
          ret if _t4 then
          ret if _t5 then
          ret if _t7 then
          ret if _t7 then
          ret if _t7 then
          ret if gap then
          ret if tight then
          ret if tight then
          ret rtcall axion_strcat "<ol>\n" ""  ; Δ{items} · makes String
          ret rtcall axion_strcat "<ol>\n" ""  ; Δ{} · makes String
        BBlank ->
        BBlank ->
        BBlank ->
        BPara s ->
        BPara s ->
        BRefs _ ->
        BRefs _ ->
        BRefs _rclw2000014 ->
        Marker kind num w off ->
        NoMarker ->
        Ref _ d t ->
        Ref l d t ->
        Split kept blanks ->
        Split kept blanks ->
        TDelim c n op cl orig done ->
        TDelim d n op cl orig done ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t0 : Marker
        drop _t10 : String
        drop _t14 : String
        drop _t15 : String
        drop _t3 : String
        drop _t4 : String
        drop _t5 : String
        drop _t5 : String
        drop _t7 : String
        drop body : List$String
        drop body : List$String
        drop l : String
        drop l : String
        drop l : String
        drop m : Marker
        drop t : String
        drop t : String
        drop t : String
        drop t : String
        drop t : String
        drop t : String
        drop t : String
        drop u : String
        drop u : String
        drop y : String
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
        let $borrowcopy0 = call axion_copy_List$String rest  ; Δ{_t10} · makes List$String
        let $borrowcopy0 = rest  ; Δ{_t10 rest} · moves{rest}
        let $borrowcopy1 = call axion_copy_List$String rest  ; Δ{} · makes List$String
        let $borrowcopy1 = rest  ; Δ{l rest} · moves{rest}
        let _dd10 = == _tag 2  ; Δ{}
        let _dd11 = loadraw _p+16  ; Δ{}
        let _dd12 = rtcall axion_str_drop _dd11  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        let _rcl2000011 = rest  ; Δ{outer wrapped}
        let _rcl2000012 = mid  ; Δ{mid outer} · moves{mid}
        let _t1 = call indentOf l  ; Δ{}
        let _t1 = call indentOf m  ; Δ{}
        let _t1 = con BBlank  ; Δ{l rest} · makes Block
        let _t10 = * acc 10  ; Δ{}
        let _t10 = == _t9 61  ; Δ{}
        let _t10 = == c 41  ; Δ{}
        let _t10 = call hexDigit _t9  ; Δ{} · makes String
        let _t10 = call not _t9  ; Δ{l rest}
        let _t10 = call parseBlocks rest  ; Δ{_t9 l rest} · moves{rest} · makes List$Block
        let _t10 = con Nil  ; Δ{rest} · makes List$String
        let _t10 = con Nil  ; Δ{} · makes List$String
        let _t11 = call fenceBody$own3 c n ind $borrowcopy1  ; Δ{$borrowcopy1} · moves{$borrowcopy1} · makes Split
        let _t11 = call fenceBody$own3 c n ind $borrowcopy1  ; Δ{l} · makes Split
        let _t11 = call indentOf l  ; Δ{l rest}
        let _t11 = call interrupts l  ; Δ{l rest}
        let _t11 = div c 16  ; Δ{_t10}
        let _t11 = rtcall axion_str_at i s  ; Δ{}
        let _t12 = * _t11 16  ; Δ{_t10}
        let _t12 = - _t11 48  ; Δ{}
        let _t12 = - cn use  ; Δ{outer wrapped}
        let _t12 = call >=$Int _t11 col  ; Δ{l rest}
        let _t13 = + _t10 _t12  ; Δ{}
        let _t13 = - c _t12  ; Δ{_t10}
        let _t13 = 0  ; Δ{outer wrapped}
        let _t13 = call hasChar 32 u  ; Δ{}
        let _t14 = call hexDigit _t13  ; Δ{_t10} · makes String
        let _t14 = con Cons l rest  ; Δ{l rest} · moves{l rest} · makes List$String
        let _t14 = con TDelim c _t12 cOpen cClose corig _t13  ; Δ{outer wrapped} · makes Tok
        let _t14 = rtcall axion_str_at t0 s  ; Δ{}
        let _t15 = rtcall axion_strcat _t10 _t14  ; Δ{_t10 _t14} · makes String
        let _t16 = call quoteLines para rest  ; Δ{l rest} · moves{rest} · makes Split
        let _t16 = rtcall axion_strcat "%" _t15  ; Δ{_t15} · makes String
        let _t17 = - on use  ; Δ{mid outer}
        let _t17 = con Cons _t16 acc  ; Δ{_t16} · moves{_t16} · makes List$String
        let _t18 = con TDelim c _t17 oOpen oClose oorig odone  ; Δ{mid outer} · makes Tok
        let _t19 = if inPara then
        let _t2 = < _t1 4  ; Δ{}
        let _t2 = call isMarker m  ; Δ{l m rest t}
        let _t2 = call parseBlocks rest  ; Δ{_t1 l rest} · moves{rest} · makes List$Block
        let _t26 = == start 1  ; Δ{items}
        let _t26 = == start 1  ; Δ{}
        let _t3 = + i m  ; Δ{}
        let _t3 = + i n  ; Δ{}
        let _t3 = == c 13  ; Δ{}
        let _t3 = == c 39  ; Δ{}
        let _t3 = == c 46  ; Δ{}
        let _t3 = == c 46  ; Δ{}
        let _t3 = call firstOr "" rest  ; Δ{l rest} · makes String
        let _t3 = call indentOf l  ; Δ{l rest}
        let _t3 = call indentOf l  ; Δ{l rest}
        let _t3 = call refDefs rest  ; Δ{l rest} · moves{rest} · makes Split
        let _t3 = con BRefs refs  ; Δ{body refs tail} · moves{refs} · makes Block
        let _t3 = con BRefs refs  ; Δ{body refs tail} · moves{refs} · makes Block
        let _t37 = con TRaw "<!-- raw HTML omitted -->"  ; Δ{} · makes Tok
        let _t38 = call tokens refs s h h  ; Δ{_t37} · makes List$Tok
        let _t39 = con Cons _t37 _t38  ; Δ{_t37 _t38} · moves{_t37 _t38} · makes List$Tok
        let _t4 = + e n  ; Δ{}
        let _t4 = + i 1  ; Δ{}
        let _t4 = + i 2  ; Δ{}
        let _t4 = + i 2  ; Δ{}
        let _t4 = 1  ; Δ{}
        let _t4 = == k 45  ; Δ{_t0}
        let _t4 = call >=$Int _t3 4  ; Δ{l rest}
        let _t4 = call from n s  ; Δ{} · makes String
        let _t4 = call isBlank _t3  ; Δ{_t3 l rest}
        let _t4 = call setextLevel t  ; Δ{l rest t}
        let _t4 = con BRefs refs  ; Δ{body refs tail} · moves{refs} · makes Block
        let _t4 = con BRefs refs  ; Δ{body refs tail} · moves{refs} · makes Block
        let _t40 = + i 1  ; Δ{}
        let _t5 = + i 1  ; Δ{}
        let _t5 = + i 1  ; Δ{}
        let _t5 = + i 1  ; Δ{}
        let _t5 = + i 1  ; Δ{}
        let _t5 = + i 1  ; Δ{}
        let _t5 = call codeLines rest  ; Δ{l rest} · moves{rest} · makes Split
        let _t5 = call hasChar 96 _t4  ; Δ{_t4}
        let _t5 = call joinLines$own0 body  ; Δ{_t4 body tail} · moves{body} · makes String
        let _t5 = call joinLines$own0 body  ; Δ{_t4 body tail} · moves{body} · makes String
        let _t5 = call runLen t 0 c  ; Δ{l rest t}
        let _t5 = call runLen t 0 c  ; Δ{t}
        let _t5 = con Nil  ; Δ{l rest} · makes List$String
        let _t5 = if _t4 then
        let _t5 = rtcall axion_str_at 0 t  ; Δ{l rest t}
        let _t6 = + e 2  ; Δ{}
        let _t6 = + i 1  ; Δ{}
        let _t6 = + w 1  ; Δ{}
        let _t6 = - n 1  ; Δ{}
        let _t6 = == c 43  ; Δ{}
        let _t6 = call >=$Int _t5 n  ; Δ{l rest t}
        let _t6 = call >=$Int _t5 n  ; Δ{t}
        let _t6 = call >=$Int c 123  ; Δ{}
        let _t6 = call isAlnum c  ; Δ{}
        let _t6 = call mod3 cOrig  ; Δ{}
        let _t6 = call rtrim _t5  ; Δ{_t4 _t5 tail} · makes String
        let _t6 = call rtrim _t5  ; Δ{_t4 _t5 tail} · makes String
        let _t6 = call setextLevel t  ; Δ{l rest t}
        let _t6 = con Cons l rest  ; Δ{_t5 l rest} · moves{l rest} · makes List$String
        let _t6 = rtcall axion_chr c  ; Δ{} · makes String
        let _t7 = 0  ; Δ{}
        let _t7 = call >=$Int n 5  ; Δ{}
        let _t7 = call from _t6 l  ; Δ{} · makes String
        let _t7 = call reverse$String acc  ; Δ{l rest} · makes List$String
        let _t7 = con BPara _t6  ; Δ{_t4 _t6 tail} · moves{_t6} · makes Block
        let _t7 = con BPara _t6  ; Δ{_t4 _t6 tail} · moves{_t6} · makes Block
        let _t7 = con Cons _t6 acc  ; Δ{_t6} · moves{_t6} · makes List$String
        let _t7 = rtcall axion_str_at 1 t  ; Δ{l rest t}
        let _t7 = rtcall axion_str_at _t6 s  ; Δ{}
        let _t7 = rtcall axion_str_at d s  ; Δ{}
        let _t8 = + i 1  ; Δ{}
        let _t8 = + i 1  ; Δ{}
        let _t8 = + i 1  ; Δ{}
        let _t8 = == _t7 32  ; Δ{l rest t}
        let _t8 = == _t7 46  ; Δ{}
        let _t8 = call isBlank _t7  ; Δ{_t7}
        let _t8 = call isRule t  ; Δ{t}
        let _t8 = call joinLines$own0 _t7  ; Δ{_t7 l rest} · moves{_t7} · makes String
        let _t8 = con Cons _t7 tail  ; Δ{_t4 _t7 tail} · moves{_t7 tail} · makes List$Block
        let _t8 = con Cons _t7 tail  ; Δ{_t4 _t7 tail} · moves{_t7 tail} · makes List$Block
        let _t8 = con Nil  ; Δ{l rest} · makes List$String
        let _t9 = + depth 1  ; Δ{}
        let _t9 = + i 1  ; Δ{}
        let _t9 = - depth 1  ; Δ{}
        let _t9 = == c 40  ; Δ{}
        let _t9 = call isBlank inner  ; Δ{l rest}
        let _t9 = call isBlank s  ; Δ{s}
        let _t9 = con BHead _t6 _t8  ; Δ{_t8 l rest} · moves{_t8} · makes Block
        let _t9 = con Cons l rest  ; Δ{_t8 l rest} · moves{l rest} · makes List$String
        let _t9 = div c 16  ; Δ{}
        let _t9 = rtcall axion_str_at k s  ; Δ{}
        let inner = if _t8 then
        let k = call skipWs s n  ; Δ{}
        let n = call attrNameEnd s j  ; Δ{}
        let para = if _t10 then
        ret "</ol>\n"  ; Δ{items}
        ret "</ol>\n"  ; Δ{}
        ret "</ul>\n"  ; Δ{items}
        ret "</ul>\n"  ; Δ{}
        ret "em"  ; Δ{inner outer}
        ret "strong"  ; Δ{inner outer}
        ret + i 1  ; Δ{}
        ret + j 1  ; Δ{}
        ret -1  ; Δ{}
        ret -1  ; Δ{}
        ret 0  ; Δ{inner outer}
        ret 0  ; Δ{l m rest t}
        ret 0  ; Δ{l rest t}
        ret 0  ; Δ{l rest t}
        ret 0  ; Δ{l rest}
        ret 0  ; Δ{s}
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
        ret 1  ; Δ{inner outer}
        ret 1  ; Δ{l rest}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 2  ; Δ{inner outer}
        ret == _t14 41  ; Δ{}
        ret == _t5 62  ; Δ{l rest t}
        ret == _t6 0  ; Δ{}
        ret == _t7 39  ; Δ{}
        ret == c 13  ; Δ{}
        ret > _t4 0  ; Δ{l rest t}
        ret _rcl2000011  ; Δ{outer wrapped}
        ret _rcl2000012  ; Δ{outer}
        ret b  ; Δ{}
        ret call <=$Int c 122  ; Δ{}
        ret call <=$Int c 96  ; Δ{}
        ret call >=$Int _t1 col  ; Δ{}
        ret call >=$Int _t3 4  ; Δ{l rest}
        ret call >=$Int cn 2  ; Δ{inner outer}
        ret call angleEnd s _t4  ; Δ{}
        ret call angleEnd s _t5  ; Δ{}
        ret call bareEnd s _t8 _t9  ; Δ{}
        ret call bracketEnd s _t3 depth  ; Δ{}
        ret call bracketEnd s _t4 depth  ; Δ{}
        ret call bracketEnd s _t8 _t9  ; Δ{}
        ret call closingTicks s _t3 n  ; Δ{}
        ret call dropWhile$$isBlank ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call escUrlFrom s _t5 _t7  ; Δ{_t7} · moves{_t7} · makes List$String
        ret call escUrlFrom s _t8 _t17  ; Δ{_t17} · moves{_t17} · makes List$String
        ret call finishList$own3 kind start tight acc _t14  ; Δ{_t14} · moves{_t14} · makes List$Block
        ret call isPunct after  ; Δ{}
        ret call isPunct after  ; Δ{}
        ret call isPunct before  ; Δ{}
        ret call isPunct before  ; Δ{}
        ret call itemNext kind rest  ; Δ{}
        ret call itemNext kind rest  ; Δ{}
        ret call labelEnd s _t4  ; Δ{}
        ret call labelEnd s _t5  ; Δ{}
        ret call link refs s st i _t4  ; Δ{} · makes List$Tok
        ret call not _t13  ; Δ{}
        ret call not _t5  ; Δ{}
        ret call not _t8  ; Δ{}
        ret call not _t9  ; Δ{s}
        ret call quoteEnd s _t4 q start  ; Δ{}
        ret call readIntGo s _t9 _t13  ; Δ{} · makes Maybe$Int
        ret call ruleCount s _t5 c n  ; Δ{}
        ret call startsAt col rest  ; Δ{}
        ret call stripGo s _t6 _t7 acc  ; Δ{} · makes List$String
        ret call textTok s st i _t39  ; Δ{_t39} · moves{_t39} · makes List$Tok
        ret call tokens refs s st _t40  ; Δ{} · makes List$Tok
        ret call tokens refs s st _t5  ; Δ{} · makes List$Tok
        ret case _t11 of
        ret case _t11 of
        ret case _t16 of
        ret case _t3 of
        ret case _t5 of
        ret case m of
        ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$Block
        ret con Cons _t14 rest  ; Δ{_t14 outer wrapped} · moves{_t14} · makes List$Tok
        ret con Cons _t18 mid  ; Δ{_t18 mid outer} · moves{_t18 mid} · makes List$Tok
        ret con Cons _t3 tail  ; Δ{_t3 tail} · moves{_t3 tail} · makes List$Block
        ret con Cons _t3 tail  ; Δ{_t3 tail} · moves{_t3 tail} · makes List$Block
        ret con Cons _t4 _t8  ; Δ{_t4 _t8} · moves{_t4 _t8} · makes List$Block
        ret con Cons _t4 _t8  ; Δ{_t4 _t8} · moves{_t4 _t8} · makes List$Block
        ret con Cons _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9} · makes List$Block
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$String
        ret con Marker kind num w _t6  ; Δ{} · makes Marker
        ret con Nothing  ; Δ{} · makes Maybe$Int
        ret con Split _t10 $borrowcopy0  ; Δ{$borrowcopy0 _t10} · moves{$borrowcopy0 _t10} · makes Split
        ret con Split _t10 $borrowcopy0  ; Δ{_t10} · moves{_t10} · makes Split
        ret con Split _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes Split
        ret con Split _t8 _t9  ; Δ{_t8 _t9} · moves{_t8 _t9} · makes Split
        ret e  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret if _dd10 then
        ret if _t10 then
        ret if _t10 then
        ret if _t11 then
        ret if _t12 then
        ret if _t19 then
        ret if _t2 then
        ret if _t2 then
        ret if _t26 then
        ret if _t26 then
        ret if _t3 then
        ret if _t3 then
        ret if _t3 then
        ret if _t3 then
        ret if _t4 then
        ret if _t4 then
        ret if _t5 then
        ret if _t6 then
        ret if _t6 then
        ret if _t6 then
        ret if _t6 then
        ret if _t6 then
        ret if _t7 then
        ret if _t8 then
        ret if _t8 then
        ret if _t9 then
        ret if inTag then
        ret inTag  ; Δ{}
        ret rtcall axion_strcat "<ul>\n" ""  ; Δ{items} · makes String
        ret rtcall axion_strcat "<ul>\n" ""  ; Δ{} · makes String
      drop _cap0 : List$Ref
      drop _cap0 : List$Ref
      drop _d1000001 : List$Ref
      drop _t0
      drop _t0 : Marker
      drop _t1
      drop _t1
      drop _t1
      drop _t1 : String
      drop _t10
      drop _t10
      drop _t12 : String
      drop _t14 : String
      drop _t14 : String
      drop _t15 : String
      drop _t15 : String
      drop _t2
      drop _t2
      drop _t25 : String
      drop _t26 : String
      drop _t27 : String
      drop _t28 : String
      drop _t29 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t6 : String
      drop _t7 : String
      drop _t8 : String
      drop _t8 : String
      drop _t8 : String
      drop _t9 : String
      drop _t9 : String
      drop b
      drop b
      drop b
      drop b
      drop b
      drop b
      drop b
      drop b
      drop before
      drop before
      drop body : String
      drop bs
      drop bs
      drop d : String
      drop info : String
      drop items
      drop items
      drop l : String
      drop label : String
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop ls
      drop m
      drop m
      drop m
      drop m
      drop m : Marker
      drop m : Marker
      drop m : Marker
      drop s : String
      drop s : String
      drop s$1 : String
      drop t
      drop t
      drop t
      drop t : String
      drop t : String
      drop text : String
      drop text : String
      drop ts
      drop ts
      drop u : String
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop y : String
      drop y : String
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
      let $fieldcopy0 = rtcall axion_strcat l ""  ; Δ{} · makes String
      let _d1000000 = call escape s  ; Δ{s} · makes String
      let _d1000000 = call inlineLink refs s st i img text close  ; Δ{text} · makes List$Tok
      let _d1000001 = call refLink refs s st i img text close  ; Δ{text} · makes List$Tok
      let _d1000001 = loadraw b+8  ; Δ{b}
      let _d1000001 = s$1  ; Δ{s$1} · moves{s$1}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
      let _dd13 = == _tag 1  ; Δ{}
      let _dd14 = loadraw _p+8  ; Δ{}
      let _dd15 = rtcall axion_str_drop _dd14  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t0 = + i 2  ; Δ{}
      let _t0 = 0  ; Δ{it rest}
      let _t0 = 0  ; Δ{}
      let _t0 = call >=$Int on 2  ; Δ{inner outer}
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call append$Ref zs ys  ; Δ{z zs} · moves{zs} · makes List$Ref
      let _t0 = call append$String zs ys  ; Δ{z zs} · moves{zs} · makes List$String
      let _t0 = call append$Tok zs ys  ; Δ{z zs} · moves{zs} · makes List$Tok
      let _t0 = call blockRefs b  ; Δ{} · makes List$Ref
      let _t0 = call collectRefs y  ; Δ{} · makes List$Ref
      let _t0 = call concat$Ref ys  ; Δ{y ys} · moves{ys} · makes List$Ref
      let _t0 = call concat$String ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t0 = call copyRef y  ; Δ{} · makes Ref
      let _t0 = call expandTabs y  ; Δ{y ys} · makes String
      let _t0 = call expandTabs y  ; Δ{} · makes String
      let _t0 = call hoflam10 y  ; Δ{} · makes String
      let _t0 = call hoflam10$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{} · makes List$String
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{} · makes List$String
      let _t0 = call hoflamcap0$own1 _cap0 y  ; Δ{y ys} · moves{y} · makes List$String
      let _t0 = call hoflamcap0$own1 _cap0 y  ; Δ{y ys} · moves{y} · makes List$String
      let _t0 = call indentOf l  ; Δ{l rest}
      let _t0 = call indentOf l  ; Δ{l rest}
      let _t0 = call inline refs s  ; Δ{s} · makes String
      let _t0 = call inline refs s  ; Δ{} · makes String
      let _t0 = call isBlank l  ; Δ{l rest}
      let _t0 = call isBlank l  ; Δ{}
      let _t0 = call isBlank l  ; Δ{}
      let _t0 = call isBlank m  ; Δ{}
      let _t0 = call isBlank y  ; Δ{y ys}
      let _t0 = call reverse$Tok inner  ; Δ{} · makes List$Tok
      let _t0 = call toRef y  ; Δ{y ys} · makes Ref
      let _t0 = call toRef y  ; Δ{} · makes Ref
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$List$Block
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$String
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$Tok
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$Tok
      let _t0 = rtcall axion_strcat l ""  ; Δ{} · makes String
      let _t1 = + i 1  ; Δ{}
      let _t1 = + i n  ; Δ{}
      let _t1 = < ind 4  ; Δ{l m rest t}
      let _t1 = call collectRefs rest  ; Δ{_t0} · makes List$Ref
      let _t1 = call from _t0 l  ; Δ{l rest} · makes String
      let _t1 = call from w t  ; Δ{_t0} · makes String
      let _t1 = call indentOf l  ; Δ{l rest}
      let _t1 = call itemBody refs tight _t0 it  ; Δ{} · makes List$String
      let _t1 = call itemBody$own3 refs tight _t0 it  ; Δ{it rest} · moves{it} · makes List$String
      let _t1 = call listMarker t  ; Δ{l rest t} · makes Marker
      let _t1 = call map$$collectRefs ys  ; Δ{_t0} · makes List$List$Ref
      let _t1 = call map$$copyRef ys  ; Δ{_t0} · makes List$Ref
      let _t1 = call map$$expandTabs ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$expandTabs$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$hoflam10 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$hoflamcap0 _cap0 ys  ; Δ{_t0} · makes List$List$String
      let _t1 = call map$$hoflamcap0$own0 _cap0 ys  ; Δ{_t0} · makes List$List$String
      let _t1 = call map$$hoflamcap0$own0_1 _cap0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$List$String
      let _t1 = call map$$hoflamcap0$own1 _cap0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$List$String
      let _t1 = call map$$toRef ys  ; Δ{_t0} · makes List$Ref
      let _t1 = call map$$toRef$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$Ref
      let _t1 = call splitTrail body  ; Δ{body rest} · moves{body} · makes Split
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$String
      let _t1 = if _t0 then
      let _t1 = rtcall axion_strcat d ""  ; Δ{_t0} · makes String
      let _t10 = + col 1  ; Δ{}
      let _t10 = + i 1  ; Δ{}
      let _t10 = + i 1  ; Δ{}
      let _t10 = + i 2  ; Δ{_t9}
      let _t10 = - cn use  ; Δ{outer wrapped}
      let _t10 = rtcall axion_strcat "</h" _t9  ; Δ{_t6 _t7 _t9} · makes String
      let _t10 = rtcall axion_strcat "</h" _t9  ; Δ{_t6 _t7 _t9} · makes String
      let _t11 = + i 2  ; Δ{_t9}
      let _t11 = > _t10 0  ; Δ{outer wrapped}
      let _t11 = call isWs after  ; Δ{}
      let _t11 = con Nil  ; Δ{_t10 _t6 _t7} · makes List$String
      let _t11 = con Nil  ; Δ{_t10 _t6 _t7} · makes List$String
      let _t11 = rtcall axion_chr c  ; Δ{} · makes String
      let _t11 = rtcall axion_chr c  ; Δ{} · makes String
      let _t11 = rtcall axion_str_at d s  ; Δ{}
      let _t12 = call hasChar 64 u  ; Δ{}
      let _t12 = call tokens refs s _t10 _t11  ; Δ{_t9} · makes List$Tok
      let _t12 = con Cons _t10 _t11  ; Δ{_t10 _t11 _t6 _t7} · moves{_t10 _t11} · makes List$String
      let _t12 = con Cons _t10 _t11  ; Δ{_t10 _t11 _t6 _t7} · moves{_t10 _t11} · makes List$String
      let _t12 = con Cons _t11 acc  ; Δ{_t11} · moves{_t11} · makes List$String
      let _t12 = con Cons _t11 acc  ; Δ{_t11} · moves{_t11} · makes List$String
      let _t12 = rtcall axion_substr 0 d s  ; Δ{} · makes String
      let _t13 = == t0 dEnd  ; Δ{}
      let _t13 = call not right  ; Δ{}
      let _t13 = call readInt _t12  ; Δ{_t12} · makes Maybe$Int
      let _t13 = con Cons _t7 _t12  ; Δ{_t12 _t6 _t7} · moves{_t12 _t7} · makes List$String
      let _t13 = con Cons _t7 _t12  ; Δ{_t12 _t6 _t7} · moves{_t12 _t7} · makes List$String
      let _t13 = con Cons _t9 _t12  ; Δ{_t12 _t9} · moves{_t12 _t9} · makes List$Tok
      let _t14 = + i 1  ; Δ{}
      let _t14 = call fromMaybe$Int 0 _t13  ; Δ{_t13} · moves{_t13}
      let _t14 = call langAttr info  ; Δ{body info} · makes String
      let _t14 = call langAttr info  ; Δ{} · makes String
      let _t15 = + d 1  ; Δ{}
      let _t15 = - on use  ; Δ{mid outer}
      let _t15 = call not left  ; Δ{}
      let _t15 = rtcall axion_strcat _t14 ">"  ; Δ{_t14 body} · makes String
      let _t15 = rtcall axion_strcat _t14 ">"  ; Δ{_t14} · makes String
      let _t16 = > _t15 0  ; Δ{mid outer}
      let _t16 = rtcall axion_strcat "<pre><code" _t15  ; Δ{_t15 body} · makes String
      let _t16 = rtcall axion_strcat "<pre><code" _t15  ; Δ{_t15} · makes String
      let _t17 = call escape body  ; Δ{_t16 body} · makes String
      let _t17 = call escape body  ; Δ{_t16} · makes String
      let _t18 = con Nil  ; Δ{_t16 _t17} · makes List$String
      let _t18 = con Nil  ; Δ{_t16 _t17} · makes List$String
      let _t19 = call reverse$Tok outer  ; Δ{outer} · moves{outer} · makes List$Tok
      let _t19 = con Cons "</code></pre>\n" _t18  ; Δ{_t16 _t17 _t18} · moves{_t18} · makes List$String
      let _t19 = con Cons "</code></pre>\n" _t18  ; Δ{_t16 _t17 _t18} · moves{_t18} · makes List$String
      let _t2 = + i 1  ; Δ{}
      let _t2 = + i 1  ; Δ{}
      let _t2 = + i 1  ; Δ{}
      let _t2 = + i 1  ; Δ{}
      let _t2 = + i 1  ; Δ{}
      let _t2 = + i 2  ; Δ{}
      let _t2 = + j 1  ; Δ{}
      let _t2 = - b 1  ; Δ{}
      let _t2 = - n 1  ; Δ{}
      let _t2 = < e 0  ; Δ{}
      let _t2 = == c 10  ; Δ{}
      let _t2 = == c 10  ; Δ{}
      let _t2 = == c 34  ; Δ{}
      let _t2 = == c 58  ; Δ{}
      let _t2 = == c 95  ; Δ{}
      let _t2 = == m n  ; Δ{}
      let _t2 = == use 2  ; Δ{inner outer}
      let _t2 = call indentOf l  ; Δ{l rest t}
      let _t2 = call indentOf l  ; Δ{l rest}
      let _t2 = call indentOf l  ; Δ{l rest}
      let _t2 = call indentOf l  ; Δ{}
      let _t2 = call isBlank _t1  ; Δ{_t0 _t1}
      let _t2 = call isBlank l  ; Δ{l rest}
      let _t2 = call isBlank l  ; Δ{l rest}
      let _t2 = call isDigit c  ; Δ{}
      let _t2 = call isRefDef l  ; Δ{l rest}
      let _t2 = call itemsHtml refs tight rest  ; Δ{_t1} · makes List$String
      let _t2 = call itemsHtml$own2 refs tight rest  ; Δ{_t1 rest} · moves{rest} · makes List$String
      let _t2 = call null body  ; Δ{body refs tail}
      let _t2 = call null body  ; Δ{body refs tail}
      let _t2 = call parseBlocks body  ; Δ{body rest} · moves{body} · makes List$Block
      let _t2 = call splitTrail rest  ; Δ{l rest} · moves{rest} · makes Split
      let _t2 = con Cons "</p>\n" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
      let _t2 = con Cons "</p>\n" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
      let _t2 = con Nil  ; Δ{_t1 rest} · makes List$String
      let _t2 = div col 4  ; Δ{}
      let _t2 = rtcall axion_str_at _t1 s  ; Δ{}
      let _t2 = rtcall axion_str_at n s  ; Δ{}
      let _t2 = rtcall axion_strcat t ""  ; Δ{_t0 _t1} · makes String
      let _t20 = con Cons _t17 _t19  ; Δ{_t16 _t17 _t19} · moves{_t17 _t19} · makes List$String
      let _t20 = con Cons _t17 _t19  ; Δ{_t16 _t17 _t19} · moves{_t17 _t19} · makes List$String
      let _t21 = call render refs inner  ; Δ{} · makes List$String
      let _t21 = call render$own1 refs inner  ; Δ{inner} · moves{inner} · makes List$String
      let _t22 = con Nil  ; Δ{_t21} · makes List$String
      let _t22 = con Nil  ; Δ{_t21} · makes List$String
      let _t23 = con Cons "</blockquote>\n" _t22  ; Δ{_t21 _t22} · moves{_t22} · makes List$String
      let _t23 = con Cons "</blockquote>\n" _t22  ; Δ{_t21 _t22} · moves{_t22} · makes List$String
      let _t24 = call append _t21 _t23  ; Δ{_t21 _t23} · moves{_t21 _t23} · makes List$String
      let _t24 = call append _t21 _t23  ; Δ{_t21 _t23} · moves{_t21 _t23} · makes List$String
      let _t25 = call escUrl u  ; Δ{} · makes String
      let _t25 = call not ordered  ; Δ{items}
      let _t25 = call not ordered  ; Δ{}
      let _t26 = call escape u  ; Δ{_t25} · makes String
      let _t27 = rtcall axion_strcat _t26 "</a>"  ; Δ{_t25 _t26} · makes String
      let _t28 = rtcall axion_strcat "\">" _t27  ; Δ{_t25 _t27} · makes String
      let _t29 = call itemsHtml refs tight items  ; Δ{} · makes List$String
      let _t29 = call itemsHtml$own2 refs tight items  ; Δ{items} · moves{items} · makes List$String
      let _t29 = rtcall axion_strcat _t25 _t28  ; Δ{_t25 _t28} · makes String
      let _t3 = * _t2 4  ; Δ{}
      let _t3 = + e 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = + n 1  ; Δ{}
      let _t3 = 1  ; Δ{}
      let _t3 = < _t2 4  ; Δ{l rest t}
      let _t3 = == _t2 91  ; Δ{}
      let _t3 = == c 126  ; Δ{}
      let _t3 = == c 92  ; Δ{}
      let _t3 = == c 92  ; Δ{}
      let _t3 = == c q  ; Δ{}
      let _t3 = call codeText$own0 body  ; Δ{after body info} · moves{body} · makes String
      let _t3 = call codeText$own0 body  ; Δ{after body info} · moves{body} · makes String
      let _t3 = call indentFrom s w  ; Δ{}
      let _t3 = call indentOf l  ; Δ{l rest t}
      let _t3 = call indentOf l  ; Δ{l rest t}
      let _t3 = call indentOf l  ; Δ{t}
      let _t3 = call not _t2  ; Δ{_t0}
      let _t3 = call renderToks$own0 inner  ; Δ{inner outer} · moves{inner} · makes String
      let _t3 = con BQuote _t2  ; Δ{_t2 rest} · moves{_t2} · makes Block
      let _t3 = con Cons "&amp;" acc  ; Δ{} · makes List$String
      let _t3 = con Cons "</li>\n" _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
      let _t3 = con Cons "</li>\n" _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
      let _t3 = con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
      let _t3 = con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
      let _t3 = con Cons _t1 _t2  ; Δ{_t1 _t2 rest} · moves{_t1 _t2} · makes List$String
      let _t3 = rtcall axion_str_at _t2 s  ; Δ{}
      let _t3 = rtcall axion_str_at _t2 s  ; Δ{}
      let _t3 = rtcall axion_str_at _t2 s  ; Δ{}
      let _t3 = rtcall axion_str_at _t2 t  ; Δ{}
      let _t30 = con Nil  ; Δ{_t29} · makes List$String
      let _t30 = con Nil  ; Δ{_t29} · makes List$String
      let _t30 = rtcall axion_strcat "<a href=\"mailto:" _t29  ; Δ{_t29} · makes String
      let _t31 = con Cons close _t30  ; Δ{_t29 _t30} · moves{_t30} · makes List$String
      let _t31 = con Cons close _t30  ; Δ{_t29 _t30} · moves{_t30} · makes List$String
      let _t31 = con TRaw _t30  ; Δ{_t30} · moves{_t30} · makes Tok
      let _t32 = + e 1  ; Δ{_t31}
      let _t32 = call append _t29 _t31  ; Δ{_t29 _t31} · moves{_t29 _t31} · makes List$String
      let _t32 = call append _t29 _t31  ; Δ{_t29 _t31} · moves{_t29 _t31} · makes List$String
      let _t33 = + e 1  ; Δ{_t31}
      let _t33 = con Nil  ; Δ{} · makes List$String
      let _t33 = con Nil  ; Δ{} · makes List$String
      let _t34 = call tokens refs s _t32 _t33  ; Δ{_t31} · makes List$Tok
      let _t35 = con Cons _t31 _t34  ; Δ{_t31 _t34} · moves{_t31 _t34} · makes List$Tok
      let _t36 = > h 0  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = - col _t3  ; Δ{}
      let _t4 = < _t3 4  ; Δ{l rest t}
      let _t4 = < _t3 4  ; Δ{l rest t}
      let _t4 = < _t3 4  ; Δ{t}
      let _t4 = == c 62  ; Δ{}
      let _t4 = call >=$Int c 91  ; Δ{}
      let _t4 = call >=$Int c 97  ; Δ{}
      let _t4 = call append _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
      let _t4 = call append _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
      let _t4 = call from w s  ; Δ{} · makes String
      let _t4 = call isSp _t3  ; Δ{}
      let _t4 = call isSp d  ; Δ{}
      let _t4 = call mod3 oOrig  ; Δ{}
      let _t4 = call parseBlocks rest  ; Δ{_t3 rest} · moves{rest} · makes List$Block
      let _t4 = call show$Int n  ; Δ{s$1} · makes String
      let _t4 = call show$Int n  ; Δ{} · makes String
      let _t4 = call urlSafe c  ; Δ{}
      let _t4 = con BCode info _t3  ; Δ{_t3 after info} · moves{_t3 info} · makes Block
      let _t4 = con BCode info _t3  ; Δ{_t3 after info} · moves{_t3 info} · makes Block
      let _t4 = if _t1 then
      let _t4 = if _t2 then
      let _t4 = rtcall axion_str_at _t3 l  ; Δ{}
      let _t4 = rtcall axion_str_at _t3 s  ; Δ{}
      let _t4 = rtcall axion_str_at i s  ; Δ{}
      let _t4 = rtcall axion_strcat tag ">"  ; Δ{_t3 outer} · makes String
      let _t5 = + i 1  ; Δ{}
      let _t5 = + i 1  ; Δ{}
      let _t5 = + i 2  ; Δ{}
      let _t5 = - _t4 48  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 58  ; Δ{}
      let _t5 = == c 39  ; Δ{}
      let _t5 = > j i  ; Δ{}
      let _t5 = call isAlnum c  ; Δ{}
      let _t5 = call isBlank _t4  ; Δ{_t4}
      let _t5 = call parseBlocks after  ; Δ{_t4 after} · moves{after} · makes List$Block
      let _t5 = call parseBlocks after  ; Δ{_t4 after} · moves{after} · makes List$Block
      let _t5 = if _t3 then
      let _t5 = if _t4 then
      let _t5 = if _t4 then
      let _t5 = rtcall axion_strcat "</" _t4  ; Δ{_t3 _t4 outer} · makes String
      let _t5 = rtcall axion_strcat _t4 ">"  ; Δ{_t4 s$1} · makes String
      let _t5 = rtcall axion_strcat _t4 ">"  ; Δ{_t4} · makes String
      let _t6 = + col w  ; Δ{}
      let _t6 = + depth 1  ; Δ{}
      let _t6 = + i 1  ; Δ{}
      let _t6 = + i 2  ; Δ{}
      let _t6 = - 9223372036854775807 _t5  ; Δ{}
      let _t6 = - n 1  ; Δ{s}
      let _t6 = 0  ; Δ{}
      let _t6 = call <=$Int d 9  ; Δ{}
      let _t6 = call atxLevel t  ; Δ{t}
      let _t6 = call isWs before  ; Δ{}
      let _t6 = if _t4 then
      let _t6 = rtcall axion_str_at j s  ; Δ{}
      let _t6 = rtcall axion_strcat "<h" _t5  ; Δ{_t5 s$1} · makes String
      let _t6 = rtcall axion_strcat "<h" _t5  ; Δ{_t5} · makes String
      let _t6 = rtcall axion_strcat _t3 _t5  ; Δ{_t3 _t5 outer} · makes String
      let _t7 = + i 1  ; Δ{}
      let _t7 = == _t6 62  ; Δ{}
      let _t7 = == c 40  ; Δ{}
      let _t7 = == depth 0  ; Δ{}
      let _t7 = > _t6 0  ; Δ{t}
      let _t7 = call inline refs s$1  ; Δ{_t6 s$1} · makes String
      let _t7 = call inline refs s$1  ; Δ{_t6} · makes String
      let _t7 = call spaces w  ; Δ{} · makes String
      let _t7 = div _t6 10  ; Δ{}
      let _t7 = if _t5 then
      let _t7 = rtcall axion_str_at _t6 s  ; Δ{s}
      let _t7 = rtcall axion_str_at _t6 s  ; Δ{}
      let _t7 = rtcall axion_strcat ">" _t6  ; Δ{_t6 outer} · makes String
      let _t8 = == _t7 32  ; Δ{s}
      let _t8 = > acc _t7  ; Δ{}
      let _t8 = call schemeLen u 0  ; Δ{}
      let _t8 = call show$Int n  ; Δ{_t6 _t7} · makes String
      let _t8 = call show$Int n  ; Δ{_t6 _t7} · makes String
      let _t8 = con Cons _t7 acc  ; Δ{_t7} · moves{_t7} · makes List$String
      let _t8 = if _t5 then
      let _t8 = if _t5 then
      let _t8 = rtcall axion_chr _t7  ; Δ{} · makes String
      let _t8 = rtcall axion_strcat tag _t7  ; Δ{_t7 outer} · makes String
      let _t9 = + i 1  ; Δ{}
      let _t9 = con Cons _t8 acc  ; Δ{_t8} · moves{_t8} · makes List$String
      let _t9 = con TRaw "<br />\n"  ; Δ{} · makes Tok
      let _t9 = if _t4 then
      let _t9 = if _t4 then
      let _t9 = rtcall axion_str_at _t8 u  ; Δ{}
      let _t9 = rtcall axion_strcat "<" _t8  ; Δ{_t8 outer} · makes String
      let _t9 = rtcall axion_strcat _t8 ">\n"  ; Δ{_t6 _t7 _t8} · makes String
      let _t9 = rtcall axion_strcat _t8 ">\n"  ; Δ{_t6 _t7 _t8} · makes String
      let after = if _t11 then
      let close = if ordered then
      let close = if ordered then
      let e = call closingTicks s _t1 n  ; Δ{}
      let ind = call indentOf l  ; Δ{l rest}
      let j = call skipWs s n  ; Δ{}
      let m = call listMarker t  ; Δ{l rest t} · makes Marker
      let m = call runLen s i 96  ; Δ{}
      let mid = con Cons wrapped after  ; Δ{outer wrapped} · moves{wrapped} · makes List$Tok
      let n = - _t3 w  ; Δ{}
      let n = call runLen s i 96  ; Δ{}
      let open = if _t25 then
      let open = if _t25 then
      let refs = call map$$toRef$own0 defs  ; Δ{body defs} · moves{defs} · makes List$Ref
      let refs = call map$$toRef$own0 defs  ; Δ{body defs} · moves{defs} · makes List$Ref
      let t = call from _t0 l  ; Δ{l rest} · makes String
      let t = call from _t1 l  ; Δ{l rest} · makes String
      let t = call from _t2 l  ; Δ{l rest} · makes String
      let t = call from _t2 l  ; Δ{l rest} · makes String
      let t = call from _t2 l  ; Δ{} · makes String
      let t = call from ind l  ; Δ{l rest} · makes String
      let tag = if _t2 then
      let tail = call parseBlocks rest  ; Δ{body refs} · makes List$Block
      let tail = call parseBlocks rest  ; Δ{body refs} · makes List$Block
      let use = if _t1 then
      let w = - 4 _t4  ; Δ{}
      let withOpen = if _t16 then
      let wrapped = con TRaw _t9  ; Δ{_t9 outer} · moves{_t9} · makes Tok
      ret "&amp;"  ; Δ{}
      ret "&gt;"  ; Δ{}
      ret "&lt;"  ; Δ{}
      ret "&quot;"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret + c 32  ; Δ{}
      ret + e 1  ; Δ{}
      ret + i 1  ; Δ{}
      ret + j 2  ; Δ{}
      ret -1  ; Δ{}
      ret -1  ; Δ{}
      ret -1  ; Δ{}
      ret -1  ; Δ{}
      ret -1  ; Δ{}
      ret 0  ; Δ{s}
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
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 2  ; Δ{}
      ret == _t3 34  ; Δ{}
      ret == _t3 62  ; Δ{}
      ret == _t9 58  ; Δ{}
      ret == c 40  ; Δ{}
      ret == c 42  ; Δ{}
      ret == c 95  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000001  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret c  ; Δ{}
      ret call <=$Int c 64  ; Δ{}
      ret call <=$Int c 90  ; Δ{}
      ret call append$Ref _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Ref
      ret call append$Ref y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$Ref
      ret call append$String y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$String
      ret call append$Tok _t19 withOpen  ; Δ{_t19} · moves{_t19} · makes List$Tok
      ret call attrs s n$1  ; Δ{}
      ret call autoEnd s _t4  ; Δ{}
      ret call autolink refs s st i  ; Δ{} · makes List$Tok
      ret call axion_drop_List$Tok _dd0  ; Δ{}
      ret call backslash refs s st i  ; Δ{} · makes List$Tok
      ret call bareEnd s _t6 depth  ; Δ{}
      ret call blankFrom s _t2  ; Δ{}
      ret call bracketEnd s _t0 depth  ; Δ{}
      ret call bracketEnd s _t10 depth  ; Δ{}
      ret call bracketEnd s _t5 _t6  ; Δ{}
      ret call closingTicks s _t4 n  ; Δ{}
      ret call codeSpan refs s st i  ; Δ{} · makes List$Tok
      ret call collectRefs inner  ; Δ{} · makes List$Ref
      ret call concatMap$$collectRefs items  ; Δ{} · makes List$Ref
      ret call delim refs s st i c  ; Δ{} · makes List$Tok
      ret call delim refs s st i c  ; Δ{} · makes List$Tok
      ret call escUrlFrom s _t2 _t3  ; Δ{_t3} · moves{_t3} · makes List$String
      ret call escape s  ; Δ{} · makes String
      ret call expandGo s _t5 _t6 _t8  ; Δ{_t8} · moves{_t8} · makes List$String
      ret call expandGo s _t9 _t10 _t12  ; Δ{_t12} · moves{_t12} · makes List$String
      ret call fallback refs s st i img  ; Δ{} · makes List$Tok
      ret call findChar c s _t3 n  ; Δ{}
      ret call finishList$own3 kind start tight acc _t0  ; Δ{_t0} · moves{_t0} · makes List$Block
      ret call finishPara$own0 acc _t0  ; Δ{_t0} · moves{_t0} · makes List$Block
      ret call isPunct _t3  ; Δ{}
      ret call isPunct _t4  ; Δ{}
      ret call isWs _t2  ; Δ{}
      ret call isWs c  ; Δ{}
      ret call lineBreak refs s st i  ; Δ{} · makes List$Tok
      ret call link refs s st i _t6  ; Δ{} · makes List$Tok
      ret call map$$copyRef rs  ; Δ{} · makes List$Ref
      ret call markerAt s _t11 _t14 _t15  ; Δ{} · makes Marker
      ret call not _t2  ; Δ{}
      ret call not _t7  ; Δ{}
      ret call paraGo _t3 rest  ; Δ{_t3 rest} · moves{_t3 rest} · makes List$Block
      ret call quoteEnd s _t2 q start  ; Δ{}
      ret call rep c n  ; Δ{} · makes String
      ret call rep c n  ; Δ{} · makes String
      ret call reverse$Tok before  ; Δ{} · makes List$Tok
      ret call reverseOnto$List$Block ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$List$Block
      ret call reverseOnto$String ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$String
      ret call reverseOnto$Tok ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$Tok
      ret call ruleCount s _t2 c _t3  ; Δ{}
      ret call stripGo s _t2 _t3 acc  ; Δ{} · makes List$String
      ret call textTok s st i _t0  ; Δ{_t0} · moves{_t0} · makes List$Tok
      ret call textTok s st i _t13  ; Δ{_t13} · moves{_t13} · makes List$Tok
      ret call textTok s st i _t35  ; Δ{_t35} · moves{_t35} · makes List$Tok
      ret call tokens refs s st _t14  ; Δ{} · makes List$Tok
      ret call tokens refs s st _t7  ; Δ{} · makes List$Tok
      ret call unescFrom s _t10 _t12  ; Δ{_t12} · moves{_t12} · makes List$String
      ret call unescFrom s _t5 _t9  ; Δ{_t9} · moves{_t9} · makes List$String
      ret call wordEnd s _t3 n  ; Δ{}
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t1 of
      ret case _t1 of
      ret case _t2 of
      ret case b of
      ret case b of
      ret case b of
      ret case r of
      ret case r of
      ret case t of
      ret case t of
      ret con Cons "<blockquote>\n" _t24  ; Δ{_t24} · moves{_t24} · makes List$String
      ret con Cons "<blockquote>\n" _t24  ; Δ{_t24} · moves{_t24} · makes List$String
      ret con Cons "<hr />\n" _t33  ; Δ{_t33} · moves{_t33} · makes List$String
      ret con Cons "<hr />\n" _t33  ; Δ{_t33} · moves{_t33} · makes List$String
      ret con Cons "<li>" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
      ret con Cons "<li>" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
      ret con Cons "<p>" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
      ret con Cons "<p>" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$Ref
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Ref
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Ref
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Ref
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t16 _t20  ; Δ{_t16 _t20} · moves{_t16 _t20} · makes List$String
      ret con Cons _t16 _t20  ; Δ{_t16 _t20} · moves{_t16 _t20} · makes List$String
      ret con Cons _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes List$Block
      ret con Cons _t4 _t5  ; Δ{_t4 _t5} · moves{_t4 _t5} · makes List$Block
      ret con Cons _t4 _t5  ; Δ{_t4 _t5} · moves{_t4 _t5} · makes List$Block
      ret con Cons _t6 _t13  ; Δ{_t13 _t6} · moves{_t13 _t6} · makes List$String
      ret con Cons _t6 _t13  ; Δ{_t13 _t6} · moves{_t13 _t6} · makes List$String
      ret con Cons open _t32  ; Δ{_t32} · moves{_t32} · makes List$String
      ret con Cons open _t32  ; Δ{_t32} · moves{_t32} · makes List$String
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$Ref
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$String
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$Tok
      ret con Nil  ; Δ{} · makes List$Block
      ret con Nil  ; Δ{} · makes List$Block
      ret con Nil  ; Δ{} · makes List$Block
      ret con Nil  ; Δ{} · makes List$List$Ref
      ret con Nil  ; Δ{} · makes List$List$String
      ret con Nil  ; Δ{} · makes List$List$String
      ret con Nil  ; Δ{} · makes List$List$String
      ret con Nil  ; Δ{} · makes List$List$String
      ret con Nil  ; Δ{} · makes List$Ref
      ret con Nil  ; Δ{} · makes List$Ref
      ret con Nil  ; Δ{} · makes List$Ref
      ret con Nil  ; Δ{} · makes List$Ref
      ret con Nil  ; Δ{} · makes List$Ref
      ret con Nil  ; Δ{} · makes List$Ref
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con NoMarker  ; Δ{} · makes Marker
      ret con NoMarker  ; Δ{} · makes Marker
      ret con NotFound _t0  ; Δ{_t0} · moves{_t0} · makes Found
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret con Nothing  ; Δ{} · makes Maybe$Ref
      ret con Ref _t0 _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t0 _t1 _t2} · makes Ref
      ret con Split _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Split
      ret con Split _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Split
      ret con Split _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Split
      ret con Split _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Split
      ret con Split _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Split
      ret con Split _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Split
      ret con Split _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes Split
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret e$1  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret if _dd13 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t11 then
      ret if _t12 then
      ret if _t13 then
      ret if _t13 then
      ret if _t15 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t2 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t3 then
      ret if _t36 then
      ret if _t4 then
      ret if _t4 then
      ret if _t4 then
      ret if _t4 then
      ret if _t4 then
      ret if _t4 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t6 then
      ret if _t6 then
      ret if _t6 then
      ret if _t7 then
      ret if _t7 then
      ret if _t7 then
      ret if _t7 then
      ret if _t8 then
      ret if _t8 then
      ret if _t8 then
      ret if _t8 then
      ret if _t9 then
      ret if _t9 then
      ret k  ; Δ{}
      ret k  ; Δ{}
      ret n  ; Δ{}
      ret rtcall axion_chr c  ; Δ{} · makes String
      ret rtcall axion_chr c  ; Δ{} · makes String
      ret rtcall axion_strcat " " ""  ; Δ{} · makes String
      ret rtcall axion_strcat s$1 ""  ; Δ{} · makes String
      ret ys  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    -1 ->
    -1 ->
    10 ->
    33 ->
    34 ->
    38 ->
    42 ->
    60 ->
    60 ->
    62 ->
    91 ->
    91 ->
    92 ->
    92 ->
    93 ->
    95 ->
    96 ->
    96 ->
    BBlank ->
    BBlank ->
    BCode info body ->
    BCode info body ->
    BHead n s$1 ->
    BHead n s$1 ->
    BList _ _ _ items ->
    BList ordered start tight items ->
    BList ordered start tight items ->
    BPara s ->
    BPara s ->
    BQuote inner ->
    BQuote inner ->
    BQuote inner ->
    BRefs _ ->
    BRefs _ ->
    BRefs rs ->
    BRule ->
    BRule ->
    Cons b rest ->
    Cons b rest ->
    Cons b rest ->
    Cons b rest ->
    Cons it rest ->
    Cons it rest ->
    Cons l _ ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons l rest ->
    Cons m rest ->
    Cons r rest ->
    Cons t rest ->
    Cons t rest ->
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
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Just r ->
    Just x ->
    Marker _ _ _ _ ->
    Marker _ _ _ _ ->
    Marker k _ _ _ ->
    Marker k _ _ _ ->
    Marker k num w off ->
    Match inner c on oOpen oClose oorig odone outer ->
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
    NoMarker ->
    NoMarker ->
    NoMarker ->
    NoMarker ->
    NoMarker ->
    Nothing ->
    Nothing ->
    Ref l d t ->
    Split body after ->
    Split body after ->
    Split body rest ->
    Split body rest ->
    Split defs body ->
    Split defs body ->
    TDelim c n _ _ _ _ ->
    TDelim c n _ _ _ _ ->
    TRaw s$1 ->
    TRaw s$1 ->
    TText s ->
    TText s ->
    _ ->
    _ ->
    _ ->
    _ ->
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t10 : String
    drop _t11 : String
    drop _t12 : String
    drop _t13 : String
    drop _t14 : String
    drop _t14 : String
    drop _t14 : String
    drop _t15 : String
    drop _t15 : String
    drop _t16 : String
    drop _t16 : String
    drop _t16 : String
    drop _t17 : String
    drop _t17 : String
    drop _t18 : String
    drop _t18 : String
    drop _t2 : String
    drop _t2 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t4 : String
    drop _t5 : String
    drop _t6 : String
    drop _t6 : String
    drop _t7 : String
    drop _t7 : String
    drop _t8 : String
    drop _t8 : String
    drop _t9 : String
    drop _t9 : String
    drop body : String
    drop dest : String
    drop dest : String
    drop path : String
    drop path : String
    drop s : String
    drop t : String
    drop t : String
    drop title : String
    drop title : String
    drop u : String
    drop xs : List$String
    drop xs : List$String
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
    let _d1000000 = call isBlank _t3  ; Δ{_t3}
    let _d1000000 = call titleText _t9  ; Δ{_t9} · makes String
    let _d1000000 = call unescape _t14  ; Δ{_t14} · makes String
    let _d1000000 = rtcall axion_strcat " class=\"language-" _t3  ; Δ{_t3} · makes String
    let _d1000000 = rtcall axion_strcat "<img src=\"" _t11  ; Δ{_t11} · makes String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _d1000001 = rtcall axion_read_file path  ; Δ{path} · makes String
    let _d1000001 = rtcall axion_strcat "<a href=\"" _t18  ; Δ{_t18} · makes String
    let _d1000002 = rtcall axion_strcat " title=\"" _t3  ; Δ{_t3} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = == _tag 1  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd16 = == _tag 0  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = call axion_drop_Block _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Block _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Ref _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_Ref _dd0  ; Δ{}
    let _dd2 = call axion_drop_Tok _dd0  ; Δ{}
    let _dd2 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd3 = loadraw _p+8  ; Δ{}
    let _dd4 = rtcall axion_str_drop _dd3  ; Δ{}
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
    let _rcl2000010 = rtcall axion_substr 1 _t11 s  ; Δ{s} · makes String
    let _t1 = + 48 d  ; Δ{}
    let _t1 = + i 1  ; Δ{}
    let _t1 = + i 1  ; Δ{}
    let _t1 = + oOrig cOrig  ; Δ{}
    let _t1 = + w 1  ; Δ{}
    let _t1 = - e 1  ; Δ{}
    let _t1 = - e 1  ; Δ{}
    let _t1 = - i st  ; Δ{}
    let _t1 = == b 0  ; Δ{}
    let _t1 = == c 34  ; Δ{}
    let _t1 = == c 38  ; Δ{}
    let _t1 = == c 42  ; Δ{}
    let _t1 = == c 43  ; Δ{}
    let _t1 = == c 45  ; Δ{}
    let _t1 = == c 47  ; Δ{}
    let _t1 = == c 60  ; Δ{}
    let _t1 = == c 60  ; Δ{}
    let _t1 = == c 9  ; Δ{}
    let _t1 = == c 9  ; Δ{}
    let _t1 = == c 9  ; Δ{}
    let _t1 = == c 92  ; Δ{}
    let _t1 = == c 92  ; Δ{}
    let _t1 = == c 95  ; Δ{}
    let _t1 = == c 96  ; Δ{}
    let _t1 = == d c  ; Δ{}
    let _t1 = call <=$Int c 90  ; Δ{}
    let _t1 = call <=$Int n 6  ; Δ{}
    let _t1 = call findChar 10 s i n  ; Δ{}
    let _t1 = call firstWord info  ; Δ{} · makes String
    let _t1 = call indentOf l  ; Δ{}
    let _t1 = call isAlnum c  ; Δ{}
    let _t1 = call isDigit c  ; Δ{}
    let _t1 = call isSp c  ; Δ{}
    let _t1 = call isWs c  ; Δ{}
    let _t1 = rtcall axion_chr c  ; Δ{} · makes String
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t10 = == n$1 _t9  ; Δ{}
    let _t10 = call not _t9  ; Δ{}
    let _t10 = con TRaw _t9  ; Δ{_t9} · moves{_t9} · makes Tok
    let _t10 = if _t5 then
    let _t10 = rtcall axion_strcat "\" alt=\"" _t9  ; Δ{_t4 _t9} · makes String
    let _t11 = + close n  ; Δ{_t10}
    let _t11 = - n 2  ; Δ{s}
    let _t11 = call not isUri  ; Δ{}
    let _t11 = rtcall axion_strcat _t4 _t10  ; Δ{_t10 _t4} · makes String
    let _t12 = + close n  ; Δ{_t10}
    let _t12 = > tEnd t0  ; Δ{}
    let _t12 = call escUrl dest  ; Δ{} · makes String
    let _t13 = - n 2  ; Δ{}
    let _t13 = call inline refs text  ; Δ{_t12} · makes String
    let _t13 = call tokens refs s _t11 _t12  ; Δ{_t10} · makes List$Tok
    let _t14 = call escUrl u  ; Δ{} · makes String
    let _t14 = con Cons _t10 _t13  ; Δ{_t10 _t13} · moves{_t10 _t13} · makes List$Tok
    let _t14 = rtcall axion_strcat _t13 "</a>"  ; Δ{_t12 _t13} · makes String
    let _t14 = rtcall axion_substr 1 _t13 s  ; Δ{} · makes String
    let _t15 = call escape u  ; Δ{_t14} · makes String
    let _t15 = rtcall axion_strcat ">" _t14  ; Δ{_t12 _t14} · makes String
    let _t16 = call unescape dest  ; Δ{} · makes String
    let _t16 = rtcall axion_strcat _t15 "</a>"  ; Δ{_t14 _t15} · makes String
    let _t16 = rtcall axion_strcat t _t15  ; Δ{_t12 _t15} · makes String
    let _t17 = call linkHtml refs img text _t16 title  ; Δ{_t16} · makes String
    let _t17 = rtcall axion_strcat "\"" _t16  ; Δ{_t12 _t16} · makes String
    let _t17 = rtcall axion_strcat "\">" _t16  ; Δ{_t14 _t16} · makes String
    let _t18 = con TRaw _t17  ; Δ{_t17} · moves{_t17} · makes Tok
    let _t18 = rtcall axion_strcat _t12 _t17  ; Δ{_t12 _t17} · makes String
    let _t18 = rtcall axion_strcat _t14 _t17  ; Δ{_t14 _t17} · makes String
    let _t19 = + e 1  ; Δ{_t18}
    let _t19 = rtcall axion_strcat "<a href=\"" _t18  ; Δ{_t18} · makes String
    let _t2 = + 55 d  ; Δ{}
    let _t2 = + close 2  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i n  ; Δ{}
    let _t2 = + o 1  ; Δ{}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = == _t1 c  ; Δ{}
    let _t2 = == c 10  ; Δ{}
    let _t2 = == c 39  ; Δ{}
    let _t2 = == c 62  ; Δ{}
    let _t2 = == c 92  ; Δ{}
    let _t2 = == c 93  ; Δ{}
    let _t2 = > e 1  ; Δ{}
    let _t2 = call /=$Int c 32  ; Δ{}
    let _t2 = call >=$Int c 58  ; Δ{}
    let _t2 = call >=$Int c 65  ; Δ{}
    let _t2 = call >=$Int n 3  ; Δ{}
    let _t2 = call escChar c  ; Δ{} · makes String
    let _t2 = call escape _t1  ; Δ{_t1} · makes String
    let _t2 = call escape title  ; Δ{} · makes String
    let _t2 = call isSpace _t1  ; Δ{}
    let _t2 = call lowerChar _t1  ; Δ{}
    let _t2 = call mod3 _t1  ; Δ{}
    let _t2 = call runLen s 0 c  ; Δ{}
    let _t2 = rtcall axion_chr d  ; Δ{} · makes String
    let _t2 = rtcall axion_str_at _t1 s  ; Δ{}
    let _t2 = rtcall axion_str_at _t1 t  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_substr st _t1 s  ; Δ{} · makes String
    let _t20 = + e 1  ; Δ{_t18}
    let _t20 = con TRaw _t19  ; Δ{_t19} · moves{_t19} · makes Tok
    let _t21 = + e 1  ; Δ{_t20}
    let _t21 = call tokens refs s _t19 _t20  ; Δ{_t18} · makes List$Tok
    let _t22 = + e 1  ; Δ{_t20}
    let _t22 = con Cons _t18 _t21  ; Δ{_t18 _t21} · moves{_t18 _t21} · makes List$Tok
    let _t23 = call tokens refs s _t21 _t22  ; Δ{_t20} · makes List$Tok
    let _t24 = con Cons _t20 _t23  ; Δ{_t20 _t23} · moves{_t20 _t23} · makes List$Tok
    let _t3 = + d0 1  ; Δ{}
    let _t3 = + i 1  ; Δ{}
    let _t3 = + i 2  ; Δ{}
    let _t3 = + i n  ; Δ{}
    let _t3 = + o 1  ; Δ{}
    let _t3 = - e i  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == c 62  ; Δ{}
    let _t3 = call digitRun s _t2  ; Δ{}
    let _t3 = call from _t2 s  ; Δ{} · makes String
    let _t3 = call indentOf l  ; Δ{}
    let _t3 = call isDigit _t2  ; Δ{}
    let _t3 = call repList c _t2  ; Δ{_t1} · makes List$String
    let _t3 = call ruleCount s 0 c 0  ; Δ{}
    let _t3 = call runLen s 0 48  ; Δ{}
    let _t3 = call runLen s _t2 c  ; Δ{}
    let _t3 = call wordEnd s i n  ; Δ{}
    let _t3 = con Cons _t2 acc  ; Δ{_t2} · moves{_t2} · makes List$String
    let _t3 = con TText _t2  ; Δ{_t2} · moves{_t2} · makes Tok
    let _t3 = con TText _t2  ; Δ{_t2} · moves{_t2} · makes Tok
    let _t3 = if _t2 then
    let _t3 = if _t2 then
    let _t3 = if _t2 then
    let _t3 = rtcall axion_chr _t2  ; Δ{} · makes String
    let _t3 = rtcall axion_str_len s  ; Δ{}
    let _t3 = rtcall axion_strcat _t2 "\""  ; Δ{_t2} · makes String
    let _t3 = rtcall axion_strcat _t2 "\""  ; Δ{_t2} · makes String
    let _t4 = + i 1  ; Δ{_t3}
    let _t4 = + i 1  ; Δ{}
    let _t4 = + i 1  ; Δ{}
    let _t4 = + i 2  ; Δ{_t3}
    let _t4 = + i 2  ; Δ{}
    let _t4 = - _t3 1  ; Δ{}
    let _t4 = - close i  ; Δ{}
    let _t4 = - close o  ; Δ{}
    let _t4 = - dEnd d0  ; Δ{}
    let _t4 = - e 1  ; Δ{}
    let _t4 = - e 1  ; Δ{}
    let _t4 = > i 0  ; Δ{}
    let _t4 = call digitRun s 0  ; Δ{}
    let _t4 = call escUrl dest  ; Δ{} · makes String
    let _t4 = call fenceLen t  ; Δ{t}
    let _t4 = call isPunct after  ; Δ{}
    let _t4 = con Cons _t3 acc  ; Δ{} · makes List$String
    let _t4 = if _t1 then
    let _t4 = if _t1 then
    let _t4 = if _t1 then
    let _t4 = rtcall axion_str_at 0 s  ; Δ{s}
    let _t4 = rtcall axion_str_len s  ; Δ{}
    let _t5 = + close 2  ; Δ{}
    let _t5 = + i 1  ; Δ{}
    let _t5 = + i 2  ; Δ{_t3}
    let _t5 = - _t4 1  ; Δ{}
    let _t5 = - _t4 2  ; Δ{}
    let _t5 = - _t4 n  ; Δ{}
    let _t5 = < e _t4  ; Δ{}
    let _t5 = == _t4 32  ; Δ{s}
    let _t5 = == c 61  ; Δ{}
    let _t5 = == n _t4  ; Δ{}
    let _t5 = > _t4 0  ; Δ{t}
    let _t5 = call >=$Int d 1  ; Δ{}
    let _t5 = call inline refs text  ; Δ{_t4} · makes String
    let _t5 = call not _t4  ; Δ{}
    let _t5 = call toLowerGo s _t4 n  ; Δ{_t3} · makes List$String
    let _t5 = if _t2 then
    let _t6 = + close 1  ; Δ{text}
    let _t6 = - dEnd 2  ; Δ{label r}
    let _t6 = - dEnd d0  ; Δ{}
    let _t6 = - lEnd close  ; Δ{}
    let _t6 = == e$1 i  ; Δ{}
    let _t6 = call schemeLen u 0  ; Δ{}
    let _t6 = call stripTags _t5  ; Δ{_t4 _t5} · makes String
    let _t6 = call tokens refs s _t4 _t5  ; Δ{_t3} · makes List$Tok
    let _t6 = if _t2 then
    let _t6 = rtcall axion_substr _t3 _t5 s  ; Δ{} · makes String
    let _t7 = - _t6 2  ; Δ{}
    let _t7 = call >=$Int _t6 2  ; Δ{}
    let _t7 = call escape body  ; Δ{body} · makes String
    let _t7 = con Cons _t3 _t6  ; Δ{_t3 _t6} · moves{_t3 _t6} · makes List$Tok
    let _t7 = rtcall axion_str_at _t6 s  ; Δ{text}
    let _t7 = rtcall axion_strcat t " />"  ; Δ{_t4 _t6} · makes String
    let _t8 = + i 1  ; Δ{}
    let _t8 = + i 1  ; Δ{}
    let _t8 = - tEnd t0  ; Δ{}
    let _t8 = == _t7 40  ; Δ{text}
    let _t8 = == d 10  ; Δ{}
    let _t8 = rtcall axion_strcat "\"" _t7  ; Δ{_t4 _t6 _t7} · makes String
    let _t8 = rtcall axion_strcat _t7 "</code>"  ; Δ{_t7} · makes String
    let _t9 = + i 1  ; Δ{}
    let _t9 = + i 1  ; Δ{}
    let _t9 = call isPunct before  ; Δ{}
    let _t9 = rtcall axion_strcat "<code>" _t8  ; Δ{_t8} · makes String
    let _t9 = rtcall axion_strcat _t6 _t8  ; Δ{_t4 _t6 _t8} · makes String
    let _t9 = rtcall axion_substr t0 _t8 s  ; Δ{} · makes String
    let _tag = loadraw _p+0  ; Δ{}
    let body = call codeNorm _t6  ; Δ{_t6} · makes String
    let d = + _t3 _t4  ; Δ{}
    let e = call findChar c s _t2 _t3  ; Δ{}
    let e$1 = call unquotedEnd s i  ; Δ{}
    let n = call runLen s 0 c  ; Δ{}
    let n = call tagName s _t3  ; Δ{}
    let n$1 = call tagName s _t8  ; Δ{}
    let t = call from _t3 l  ; Δ{} · makes String
    let text = rtcall axion_substr _t3 _t5 s  ; Δ{} · makes String
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret "<br />\n"  ; Δ{}
    ret "\n"  ; Δ{}
    ret + 1 _t3  ; Δ{}
    ret + 1 _t3  ; Δ{}
    ret + close 1  ; Δ{}
    ret + i 1  ; Δ{}
    ret + i 1  ; Δ{}
    ret + i 2  ; Δ{}
    ret + j 1  ; Δ{}
    ret + lEnd 1  ; Δ{}
    ret -1  ; Δ{}
    ret -1  ; Δ{}
    ret -1  ; Δ{}
    ret -1  ; Δ{}
    ret 0  ; Δ{s}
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
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 41  ; Δ{}
    ret == _t2 35  ; Δ{}
    ret == c 10  ; Δ{}
    ret == c 126  ; Δ{}
    ret == c 39  ; Δ{}
    ret == c 45  ; Δ{}
    ret == c 45  ; Δ{}
    ret == c 9  ; Δ{}
    ret == c 91  ; Δ{}
    ret == kind 41  ; Δ{}
    ret == kind 41  ; Δ{}
    ret == x y  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000002  ; Δ{_d1000002} · moves{_d1000002}
    ret _rcl2000010  ; Δ{_rcl2000010} · moves{_rcl2000010}
    ret a  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret b  ; Δ{}
    ret c  ; Δ{}
    ret c  ; Δ{}
    ret cOpen  ; Δ{}
    ret call /=$Int _t2 -1  ; Δ{}
    ret call <=$Int c 47  ; Δ{}
    ret call <=$Int c 57  ; Δ{}
    ret call <=$Int c 57  ; Δ{}
    ret call >=$Int _t1 4  ; Δ{}
    ret call >=$Int _t3 3  ; Δ{}
    ret call angleEnd s _t2  ; Δ{}
    ret call attrNameEnd s _t5  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Block _dd1  ; Δ{}
    ret call axion_drop_List$List$Block _dd1  ; Δ{}
    ret call axion_drop_List$List$Ref _dd1  ; Δ{}
    ret call axion_drop_List$List$String _dd1  ; Δ{}
    ret call axion_drop_List$Ref _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$Tok _dd1  ; Δ{}
    ret call axion_drop_Match _dd2  ; Δ{}
    ret call axion_drop_Ref _dd0  ; Δ{}
    ret call bareEnd s i 0  ; Δ{}
    ret call consLine s i n _t1  ; Δ{} · makes List$String
    ret call consWord s i n _t3  ; Δ{} · makes List$String
    ret call escFrom s _t1 _t3  ; Δ{_t3} · moves{_t3} · makes List$String
    ret call fallback refs s st i img  ; Δ{} · makes List$Tok
    ret call hashStart t _t4  ; Δ{}
    ret call indentFrom s _t2  ; Δ{}
    ret call isBlank l  ; Δ{}
    ret call isSp _t2  ; Δ{}
    ret call isWs c  ; Δ{}
    ret call labelEnd s _t2  ; Δ{}
    ret call markerAt s c 0 1  ; Δ{} · makes Marker
    ret call nlToSpace s _t1 _t4  ; Δ{_t4} · moves{_t4} · makes List$String
    ret call not _t1  ; Δ{}
    ret call quoteEnd s _t4 closer i  ; Δ{}
    ret call readIntGo s 0 0  ; Δ{} · makes Maybe$Int
    ret call rtrimEnd s _t4  ; Δ{}
    ret call schemeLen u _t9  ; Δ{}
    ret call skipWs s _t4  ; Δ{}
    ret call tagRest s _t2  ; Δ{}
    ret call tagRest s _t3  ; Δ{}
    ret call textTok s st i _t14  ; Δ{_t14} · moves{_t14} · makes List$Tok
    ret call textTok s st i _t22  ; Δ{_t22} · moves{_t22} · makes List$Tok
    ret call textTok s st i _t24  ; Δ{_t24} · moves{_t24} · makes List$Tok
    ret call textTok s st i _t7  ; Δ{_t7} · moves{_t7} · makes List$Tok
    ret call tokens refs s st _t2  ; Δ{} · makes List$Tok
    ret call tokens refs s st _t2  ; Δ{} · makes List$Tok
    ret call unquotedEnd s _t8  ; Δ{}
    ret call wordEndAt s _t2  ; Δ{}
    ret call wordsFrom s _t2 n  ; Δ{} · makes List$String
    ret call wordsStep s i n  ; Δ{} · makes List$String
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
    ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$String
    ret con Cons _t3 more  ; Δ{_t3} · moves{_t3} · makes List$Tok
    ret con Just acc  ; Δ{} · makes Maybe$Int
    ret con Marker kind num w _t1  ; Δ{} · makes Marker
    ret con Nil  ; Δ{} · makes List$String
    ret con Nil  ; Δ{} · makes List$String
    ret con Nil  ; Δ{} · makes List$String
    ret con Nil  ; Δ{} · makes List$String
    ret con Nothing  ; Δ{} · makes Maybe$Int
    ret e  ; Δ{}
    ret e  ; Δ{}
    ret e  ; Δ{}
    ret e  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret if _dd1 then
    ret if _dd16 then
    ret if _dd2 then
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
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t10 then
    ret if _t10 then
    ret if _t10 then
    ret if _t11 then
    ret if _t12 then
    ret if _t2 then
    ret if _t2 then
    ret if _t2 then
    ret if _t2 then
    ret if _t2 then
    ret if _t2 then
    ret if _t2 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t4 then
    ret if _t4 then
    ret if _t4 then
    ret if _t4 then
    ret if _t5 then
    ret if _t5 then
    ret if _t5 then
    ret if _t5 then
    ret if _t5 then
    ret if _t5 then
    ret if _t5 then
    ret if _t6 then
    ret if _t6 then
    ret if _t7 then
    ret if _t8 then
    ret if _t8 then
    ret if isMail then
    ret if left then
    ret if right then
    ret left  ; Δ{}
    ret more  ; Δ{}
    ret n  ; Δ{}
    ret n  ; Δ{}
    ret n  ; Δ{}
    ret right  ; Δ{}
    ret rtcall axion_chr _t1  ; Δ{} · makes String
    ret rtcall axion_chr _t2  ; Δ{} · makes String
    ret rtcall axion_read_file "/dev/stdin"  ; Δ{} · makes String
    ret rtcall axion_strcat "" ""  ; Δ{} · makes String
    ret rtcall axion_strcat "" ""  ; Δ{} · makes String
    ret rtcall axion_strcat "" ""  ; Δ{} · makes String
    ret rtcall axion_strcat text ""  ; Δ{} · makes String
    ret rtcall axion_substr 0 dEnd r  ; Δ{label r} · makes String
    ret rtcall axion_substr 1 _t6 r  ; Δ{label r} · makes String
    ret rtcall axion_substr _t2 _t4 s  ; Δ{} · makes String
    ret rtcall axion_substr _t3 _t5 s  ; Δ{} · makes String
    ret rtcall axion_substr _t5 _t7 s  ; Δ{} · makes String
    ret rtcall axion_substr d0 _t6 s  ; Δ{} · makes String
    ret s  ; Δ{s} · moves{s}
    ret st  ; Δ{}
    ret start  ; Δ{}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t1 l rest}
  ; Δ{_t1 rest}
  ; Δ{_t10}
  ; Δ{_t11 l}
  ; Δ{_t11}
  ; Δ{_t14 l}
  ; Δ{_t16 l}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2 info}
  ; Δ{_t2 info}
  ; Δ{_t2 l}
  ; Δ{_t2 rest}
  ; Δ{_t21 l}
  ; Δ{_t25 l}
  ; Δ{_t3 l}
  ; Δ{_t5 l}
  ; Δ{_t7 l t}
  ; Δ{_t7 l}
  ; Δ{after blocks l}
  ; Δ{after blocks l}
  ; Δ{after body l t}
  ; Δ{b rest s}
  ; Δ{b rest s}
  ; Δ{b rest}
  ; Δ{b rest}
  ; Δ{blanks kept l}
  ; Δ{blanks kept l}
  ; Δ{blocks l}
  ; Δ{body refs tail}
  ; Δ{body refs tail}
  ; Δ{inner outer}
  ; Δ{inner outer}
  ; Δ{inner outer}
  ; Δ{items}
  ; Δ{items}
  ; Δ{items}
  ; Δ{l m rest t}
  ; Δ{l m rest t}
  ; Δ{l m rest t}
  ; Δ{l m rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest t}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{l rest}
  ; Δ{label r}
  ; Δ{mid outer}
  ; Δ{outer wrapped}
  ; Δ{path}
  ; Δ{rest t}
  ; Δ{rest t}
  ; Δ{rest}
  ; Δ{rest}
  ; Δ{rest}
  ; Δ{rest}
  ; Δ{rest}
  ; Δ{rest}
  ; Δ{r}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{text}
  ; Δ{t}
  ; Δ{t}
  ; Δ{t}
  ; Δ{t}
  ; Δ{t}
  ; Δ{t}
  ; Δ{y ys}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t3 : String
  drop _t7 : String
  drop _t8 : String
  drop _t9 : String
  drop dest : String
  drop ls : List$String
  drop r : String
  drop src : String
  drop t : String
  drop xs : List$String
  drop xs : List$String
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
  let $aliascopy1 = call axion_copy_List$List$Block x  ; Δ{} · makes List$List$Block
  let $aliascopy1 = x  ; Δ{}
  let $aliascopy2 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let $aliascopy2 = x  ; Δ{}
  let _d1000000 = call maybe$Int$Int d _t0 m  ; Δ{_t0}
  let _d1000000 = call rtrim _t1  ; Δ{_t1} · makes String
  let _d1000000 = call strip _t2  ; Δ{_t2} · makes String
  let _d1000000 = call toLower _t1  ; Δ{_t1} · makes String
  let _d1000000 = putStr _t2  ; Δ{_t2}
  let _d1000000 = rtcall axion_str_join " " xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "\n" ls  ; Δ{} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+56  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd17 = band _p 1  ; Δ{}
  let _dd2 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Tok _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd3 = == _tag 0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd5 = == _tag 0  ; Δ{}
  let _dd5 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + close 1  ; Δ{}
  let _t0 = + close 2  ; Δ{}
  let _t0 = + i 1  ; Δ{}
  let _t0 = + i 1  ; Δ{}
  let _t0 = + i 1  ; Δ{}
  let _t0 = + i n  ; Δ{}
  let _t0 = + o 1  ; Δ{}
  let _t0 = - e 1  ; Δ{}
  let _t0 = - i 1  ; Δ{}
  let _t0 = - j i  ; Δ{}
  let _t0 = - j i  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = < a b  ; Δ{}
  let _t0 = < d 10  ; Δ{}
  let _t0 = < e st  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = == b e  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c -1  ; Δ{}
  let _t0 = == c 32  ; Δ{}
  let _t0 = == c 32  ; Δ{}
  let _t0 = == c 32  ; Δ{}
  let _t0 = == c 34  ; Δ{}
  let _t0 = == c 40  ; Δ{}
  let _t0 = == c 45  ; Δ{}
  let _t0 = == c 45  ; Δ{}
  let _t0 = == c 61  ; Δ{}
  let _t0 = == c 62  ; Δ{}
  let _t0 = == c 96  ; Δ{}
  let _t0 = == d -1  ; Δ{}
  let _t0 = == i 0  ; Δ{}
  let _t0 = == kind 46  ; Δ{}
  let _t0 = == kind 46  ; Δ{}
  let _t0 = > e 0  ; Δ{}
  let _t0 = > e 0  ; Δ{}
  let _t0 = > i st  ; Δ{}
  let _t0 = call <=$Int n 0  ; Δ{}
  let _t0 = call >=$Int c 33  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call >=$Int c 65  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int n 1  ; Δ{}
  let _t0 = call >=$Int n 2  ; Δ{}
  let _t0 = call codeLines ls  ; Δ{} · makes Split
  let _t0 = call copy~$List$String acc  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String$own0 acc  ; Δ{} · makes List$String
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = call from n s  ; Δ{} · makes String
  let _t0 = call from n t  ; Δ{} · makes String
  let _t0 = call from n t  ; Δ{} · makes String
  let _t0 = call indentFrom s 0  ; Δ{}
  let _t0 = call indentOf s  ; Δ{}
  let _t0 = call isAlnum c  ; Δ{}
  let _t0 = call isAlnum c  ; Δ{}
  let _t0 = call isAlnum c  ; Δ{}
  let _t0 = call isAlnum c  ; Δ{}
  let _t0 = call isBlank info  ; Δ{}
  let _t0 = call isBlank l  ; Δ{}
  let _t0 = call lines src  ; Δ{} · makes List$String
  let _t0 = call listMarker t  ; Δ{} · makes Marker
  let _t0 = call map$$collectRefs xs  ; Δ{} · makes List$List$Ref
  let _t0 = call map$$hoflamcap0 _cap0 xs  ; Δ{} · makes List$List$String
  let _t0 = call map$$hoflamcap0$own0 _cap0 xs  ; Δ{} · makes List$List$String
  let _t0 = call map$$hoflamcap0$own0_1 _cap0 xs  ; Δ{} · makes List$List$String
  let _t0 = call map$$hoflamcap0$own1 _cap0 xs  ; Δ{} · makes List$List$String
  let _t0 = call null xs  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call repList c n  ; Δ{} · makes List$String
  let _t0 = call tokPieces ts  ; Δ{} · makes List$String
  let _t0 = call tokPieces$own0 ts  ; Δ{} · makes List$String
  let _t0 = call wordEndAt s 0  ; Δ{}
  let _t0 = call words s  ; Δ{} · makes List$String
  let _t0 = callclo f x  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$List$Block
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Tok
  let _t0 = con Nil  ; Δ{} · makes List$Tok
  let _t0 = div x 3  ; Δ{}
  let _t0 = if img then
  let _t0 = if oClose then
  let _t0 = rtcall axion_str_at 0 l  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_len path  ; Δ{path}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len title  ; Δ{}
  let _t1 = * _t0 3  ; Δ{}
  let _t1 = + i n  ; Δ{}
  let _t1 = - _t0 i  ; Δ{}
  let _t1 = - i e  ; Δ{}
  let _t1 = 0  ; Δ{}
  let _t1 = < close 0  ; Δ{}
  let _t1 = < close 0  ; Δ{}
  let _t1 = < e 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{path}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 32  ; Δ{}
  let _t1 = == _t0 60  ; Δ{}
  let _t1 = == _t0 91  ; Δ{}
  let _t1 = == _t0 c  ; Δ{}
  let _t1 = == c 34  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call copy~$List$List$Block acc  ; Δ{} · makes List$List$Block
  let _t1 = call copy~$List$List$Block$own0 acc  ; Δ{} · makes List$List$Block
  let _t1 = call escFrom s 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call escUrlFrom s 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call expandGo s 0 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call findChar c s 0 _t0  ; Δ{}
  let _t1 = call from _t0 s  ; Δ{} · makes String
  let _t1 = call isDigit _t0  ; Δ{}
  let _t1 = call isPunct d  ; Δ{}
  let _t1 = call isSpace _t0  ; Δ{}
  let _t1 = call isWs _t0  ; Δ{}
  let _t1 = call isWs _t0  ; Δ{}
  let _t1 = call map$$expandTabs$own0 _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call min n _t0  ; Δ{}
  let _t1 = call nlToSpace raw 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call quoteLines _t0 ls  ; Δ{} · makes Split
  let _t1 = call refDefs ls  ; Δ{ls} · moves{ls} · makes Split
  let _t1 = call refDefs ls  ; Δ{ls} · moves{ls} · makes Split
  let _t1 = call rtrimEnd s _t0  ; Δ{}
  let _t1 = call strip _t0  ; Δ{_t0} · makes String
  let _t1 = call strip _t0  ; Δ{_t0} · makes String
  let _t1 = call toLowerGo s 0 _t0  ; Δ{} · makes List$String
  let _t1 = call tokens refs s 0 0  ; Δ{_t0} · makes List$Tok
  let _t1 = call unescFrom s 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call unwords$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = callclo f y  ; Δ{}
  let _t1 = con Nil  ; Δ{} · makes List$String
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = rtcall axion_str_at _t0 s  ; Δ{}
  let _t1 = rtcall axion_str_at _t0 s  ; Δ{}
  let _t1 = rtcall axion_str_at d0 s  ; Δ{}
  let _t1 = rtcall axion_str_len t  ; Δ{t}
  let _t1 = rtcall axion_substr 1 _t0 l  ; Δ{} · makes String
  let _t1 = rtcall axion_substr i _t0 s  ; Δ{} · makes String
  let _t1 = rtcall axion_substr i _t0 s  ; Δ{} · makes String
  let _t10 = call >=$Int e 0  ; Δ{}
  let _t10 = call findRef _t9 refs  ; Δ{_t9} · makes Maybe$Ref
  let _t10 = if _t3 then
  let _t10 = rtcall axion_str_at e s  ; Δ{}
  let _t11 = == _t10 41  ; Δ{}
  let _t12 = == c 42  ; Δ{}
  let _t12 = if _t0 then
  let _t14 = == c 42  ; Δ{}
  let _t15 = if _t11 then
  let _t16 = 0  ; Δ{}
  let _t17 = con TDelim c n open close n _t16  ; Δ{} · makes Tok
  let _t18 = + i n  ; Δ{_t17}
  let _t19 = + i n  ; Δ{_t17}
  let _t2 = + e 2  ; Δ{label}
  let _t2 = + j 1  ; Δ{_t1}
  let _t2 = == _t1 47  ; Δ{}
  let _t2 = == _t1 60  ; Δ{}
  let _t2 = call >=$Int _t1 2  ; Δ{}
  let _t2 = call fenceBody c n ind rest  ; Δ{info} · makes Split
  let _t2 = call fenceBody$own3 c n ind rest  ; Δ{info} · makes Split
  let _t2 = call isWs after  ; Δ{}
  let _t2 = call render$own0_1 refs blocks  ; Δ{blocks refs} · moves{blocks refs} · makes List$String
  let _t2 = call resolve _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Tok
  let _t2 = call reverse$List$Block _t1  ; Δ{_t1} · moves{_t1} · makes List$List$Block
  let _t2 = call reverse$List$Block _t1  ; Δ{_t1} · moves{_t1} · makes List$List$Block
  let _t2 = call reverse$String _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call reverse$String _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call reverse$String _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call reverse$String _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call reverse$String _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call stripGo s 0 _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call toHtml src  ; Δ{} · makes String
  let _t2 = call wordsFrom s j n  ; Δ{_t1} · makes List$String
  let _t2 = if _t0 then
  let _t2 = if _t0 then
  let _t2 = if _t0 then
  let _t2 = if _t0 then
  let _t2 = if _t0 then
  let _t2 = rtcall axion_str_len s  ; Δ{}
  let _t2 = rtcall axion_substr 0 e t  ; Δ{t} · makes String
  let _t20 = call tokens refs s _t18 _t19  ; Δ{_t17} · makes List$Tok
  let _t21 = con Cons _t17 _t20  ; Δ{_t17 _t20} · moves{_t17 _t20} · makes List$Tok
  let _t3 = + close 2  ; Δ{}
  let _t3 = + i 1  ; Δ{}
  let _t3 = call >=$Int n 2  ; Δ{s}
  let _t3 = call from _t2 l  ; Δ{label} · makes String
  let _t3 = call linesFrom s _t2 n  ; Δ{_t1} · makes List$String
  let _t3 = call not _t2  ; Δ{}
  let _t3 = call reverse$String _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = con BList ordered start tight _t2  ; Δ{_t2} · moves{_t2} · makes Block
  let _t3 = con BList ordered start tight _t2  ; Δ{_t2} · moves{_t2} · makes Block
  let _t3 = if _t0 then
  let _t3 = if _t0 then
  let _t3 = if _t0 then
  let _t3 = if _t0 then
  let _t3 = if _t1 then
  let _t3 = if _t1 then
  let _t4 = > lEnd _t3  ; Δ{}
  let _t4 = call parseBlocks rest  ; Δ{_t3} · makes List$Block
  let _t4 = call parseBlocks rest  ; Δ{_t3} · makes List$Block
  let _t4 = con TRaw brk  ; Δ{} · makes Tok
  let _t4 = if _t0 then
  let _t4 = if _t1 then
  let _t4 = rtcall axion_str_at 0 r  ; Δ{label r}
  let _t5 = == _t4 60  ; Δ{label r}
  let _t5 = call >=$Int e 0  ; Δ{}
  let _t5 = call tokens refs s j j  ; Δ{_t4} · makes List$Tok
  let _t6 = con Cons _t4 _t5  ; Δ{_t4 _t5} · moves{_t4 _t5} · makes List$Tok
  let _t7 = > tEnd t0  ; Δ{}
  let _t7 = call from dEnd r  ; Δ{label r} · makes String
  let _t7 = call isWs before  ; Δ{}
  let _t7 = if _t0 then
  let _t8 = call >=$Int lEnd 0  ; Δ{}
  let _t8 = call not _t7  ; Δ{}
  let _t8 = call strip _t7  ; Δ{_t7 label} · makes String
  let _t8 = if _t3 then
  let _t9 = call normLabel label  ; Δ{} · makes String
  let _t9 = call unescape dest  ; Δ{label title} · makes String
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let after = rtcall axion_str_at _t1 s  ; Δ{}
  let b = call hashStart t e  ; Δ{}
  let before = rtcall axion_str_at _t0 s  ; Δ{}
  let blocks = call parseBlocks _t1  ; Δ{_t1} · moves{_t1} · makes List$Block
  let brk = if _t2 then
  let c = rtcall axion_str_at 0 s  ; Δ{}
  let c = rtcall axion_str_at 0 s  ; Δ{}
  let c = rtcall axion_str_at 0 s  ; Δ{}
  let c = rtcall axion_str_at 0 s  ; Δ{}
  let c = rtcall axion_str_at 0 s  ; Δ{}
  let c = rtcall axion_str_at 0 t  ; Δ{}
  let c = rtcall axion_str_at 0 t  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i s  ; Δ{}
  let c = rtcall axion_str_at i u  ; Δ{}
  let c = rtcall axion_str_at j s  ; Δ{}
  let c = rtcall axion_str_at w s  ; Δ{}
  let close = call bracketEnd s _t0 0  ; Δ{}
  let close = call closingTicks s _t0 n  ; Δ{}
  let close = if _t14 then
  let closer = if _t0 then
  let d = rtcall axion_str_at _t0 s  ; Δ{}
  let d = rtcall axion_str_at i s  ; Δ{}
  let d0 = call skipWs s _t0  ; Δ{}
  let dEnd = call destEnd r 0  ; Δ{label r}
  let dEnd = call destEnd s d0  ; Δ{}
  let dest = if _t2 then
  let dest = if _t5 then
  let e = call autoEnd s _t0  ; Δ{}
  let e = call closingHashes t _t1  ; Δ{t}
  let e = call labelEnd l 1  ; Δ{}
  let e = call labelEnd l 1  ; Δ{}
  let e = call rtrimEnd s i  ; Δ{}
  let e = call skipWs s tEnd  ; Δ{}
  let e2 = if _t0 then
  let h = call tagEnd s i  ; Δ{}
  let hasLabel = == _t1 91  ; Δ{}
  let info = call unescape _t1  ; Δ{_t1} · makes String
  let info = call unescape _t1  ; Δ{_t1} · makes String
  let isMail = if _t10 then
  let isUri = if _t5 then
  let j = call indentFrom s _t3  ; Δ{}
  let j = call skipWs s i  ; Δ{}
  let lEnd = if hasLabel then
  let label = call normLabel _t1  ; Δ{_t1} · makes String
  let label = if _t4 then
  let left = if _t3 then
  let ls = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let ls = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let n = call runLen s 0 35  ; Δ{}
  let n = call runLen s i 96  ; Δ{}
  let n = call runLen s i c  ; Δ{}
  let n = call runLen t 0 c  ; Δ{}
  let n = call runLen t 0 c  ; Δ{}
  let n = rtcall axion_str_len s  ; Δ{s}
  let n = rtcall axion_str_len s  ; Δ{}
  let next = if _t8 then
  let o = if img then
  let open = if _t12 then
  let ordered = if _t0 then
  let ordered = if _t0 then
  let path = rtcall axion_getarg 0  ; Δ{} · makes String
  let r = call strip _t3  ; Δ{_t3 label} · makes String
  let refs = call collectRefs blocks  ; Δ{blocks} · makes List$Ref
  let right = if _t8 then
  let s = call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  let src = if _t1 then
  let t = call strip _t0  ; Δ{_t0} · makes String
  let t = if _t1 then
  let t0 = call skipWs s dEnd  ; Δ{}
  let tEnd = call titleEnd s t0  ; Δ{}
  let title = call titleText _t8  ; Δ{_t8 label} · makes String
  let title = if _t7 then
  let u = if _t1 then
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret $aliascopy1  ; Δ{}
  ret $aliascopy2  ; Δ{$aliascopy2} · moves{$aliascopy2}
  ret $aliascopy2  ; Δ{}
  ret - x _t1  ; Δ{}
  ret 0  ; Δ{}
  ret < _t1 _t2  ; Δ{}
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call axion_drop_List$String _dd1  ; Δ{}
  ret call axion_drop_List$Tok _dd1  ; Δ{}
  ret call blankFrom s 0  ; Δ{}
  ret call blockHtml refs b  ; Δ{} · makes List$String
  ret call blockHtml$own1 refs b  ; Δ{} · makes List$String
  ret call concat$Ref _t0  ; Δ{_t0} · moves{_t0} · makes List$Ref
  ret call concat$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call concat$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call concat$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call concat$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call concatMap$$hoflamcap0 refs bs  ; Δ{} · makes List$String
  ret call concatMap$$hoflamcap0$own0 refs bs  ; Δ{} · makes List$String
  ret call concatMap$$hoflamcap0$own0_1 refs bs  ; Δ{} · makes List$String
  ret call concatMap$$hoflamcap0$own1 refs bs  ; Δ{} · makes List$String
  ret call from _t1 s  ; Δ{} · makes String
  ret call indentFrom s 0  ; Δ{}
  ret call itemGo col _t0 ls  ; Δ{} · makes Split
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call linesFrom s 0 _t0  ; Δ{} · makes List$String
  ret call looseGo _t0 _t1 bs  ; Δ{}
  ret call map$$hoflam10 ts  ; Δ{} · makes List$String
  ret call map$$hoflam10$own0 ts  ; Δ{} · makes List$String
  ret call renderToks$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call rep 32 n  ; Δ{} · makes String
  ret call reverseOnto$List$Block xs _t0  ; Δ{_t0} · moves{_t0} · makes List$List$Block
  ret call reverseOnto$String xs _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call reverseOnto$Tok xs _t0  ; Δ{_t0} · moves{_t0} · makes List$Tok
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t3  ; Δ{_t3} · moves{_t3} · makes String
  ret call textTok s st e2 _t6  ; Δ{_t6} · moves{_t6} · makes List$Tok
  ret call textTok s st i _t21  ; Δ{_t21} · moves{_t21} · makes List$Tok
  ret call tokHtml t  ; Δ{} · makes String
  ret call tokHtml$own0 t  ; Δ{} · makes String
  ret call tokens refs s st _t0  ; Δ{} · makes List$Tok
  ret call unlines ls  ; Δ{} · makes String
  ret call unlines$own0 ls  ; Δ{} · makes String
  ret call wordsFrom s 0 _t0  ; Δ{} · makes List$String
  ret callclo g _t0 _t1  ; Δ{}
  ret case _t0 of
  ret case _t0 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t10 of
  ret case _t2 of
  ret case _t2 of
  ret case b of
  ret case b of
  ret case b of
  ret case before of
  ret case bs of
  ret case bs of
  ret case bs of
  ret case bs of
  ret case c of
  ret case c of
  ret case c of
  ret case items of
  ret case items of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case ls of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case r of
  ret case rs of
  ret case t of
  ret case t of
  ret case ts of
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
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$String
  ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
  ret con Cons _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes List$Block
  ret con Cons _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes List$Block
  ret con Ref label _t9 title  ; Δ{_t9 label title} · moves{_t9 label title} · makes Ref
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd17 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd5 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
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
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t10 then
  ret if _t12 then
  ret if _t15 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t4 then
  ret if _t4 then
  ret if _t7 then
  ret if _t8 then
  ret if b then
  ret if img then
  ret if isUri then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join " " xs  ; Δ{} · makes String
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret rtcall axion_str_join "\n" ls  ; Δ{} · makes String
  ret rtcall axion_substr 0 _t0 s  ; Δ{} · makes String
  ret rtcall axion_substr 0 _t1 s  ; Δ{} · makes String
  ret rtcall axion_substr i _t1 s  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret x  ; Δ{}
/=$Int x y  =
<=$Int x y  =
>=$Int x y  =
angleEnd s i  =
append xs ys  =
append$Ref xs ys  =
append$String xs ys  =
append$Tok xs ys  =
attrNameEnd s i  =
attrValueEnd s i  =
attrs s i  =
atxLevel s  =
atxText n s  =
autoEnd s i  =
autolink refs s st i  =
axion_drop_Array _p  =
axion_drop_Block _p  =
axion_drop_Found _p  =
axion_drop_List _p  =
axion_drop_List$Block _p  =
axion_drop_List$List$Block _p  =
axion_drop_List$List$Ref _p  =
axion_drop_List$List$String _p  =
axion_drop_List$Ref _p  =
axion_drop_List$String _p  =
axion_drop_List$Tok _p  =
axion_drop_Match _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$Ref _p  =
axion_drop_Ref _p  =
axion_drop_Split _p  =
axion_drop_Tok _p  =
backslash refs s st i  =
bareEnd s i depth  =
blankFrom s i  =
blankThenItem kind ls  =
blockHtml refs b  =
blockHtml$own1 refs b  =
blockRefs b  =
bracketEnd s i depth  =
closingHashes t e  =
closingTicks s i n  =
codeBlock ls  =
codeLines ls  =
codeNorm raw  =
codeSpan refs s st i  =
codeText ls  =
codeText$own0 ls  =
collectRefs bs  =
concat$Ref xs  =
concat$String xs  =
concatMap$$collectRefs xs  =
concatMap$$hoflamcap0 _cap0 xs  =
concatMap$$hoflamcap0$own0 _cap0 xs  =
concatMap$$hoflamcap0$own0_1 _cap0 xs  =
concatMap$$hoflamcap0$own1 _cap0 xs  =
consLine s i n j  =
consWord s i n j  =
copyRef r  =
copy~$List$List$Block x  =
copy~$List$List$Block$own0 x  =
copy~$List$String x  =
copy~$List$String$own0 x  =
dedent n s  =
delim refs s st i c  =
destEnd s i  =
digitRun s i  =
dropWhile$$isBlank xs  =
eq$Int x y  =
escChar c  =
escFrom s i acc  =
escUrl s  =
escUrlFrom s i acc  =
escape s  =
expandGo s i col acc  =
expandTabs s  =
fallback refs s st i img  =
fenceBody c n ind ls  =
fenceBody$own3 c n ind ls  =
fenceLen s  =
fenced ind t rest  =
fenced$own2 ind t rest  =
findChar c s i n  =
findOpener c corig cOpen inner before  =
findRef label rs  =
finishList kind start tight acc rest  =
finishList$own3 kind start tight acc rest  =
finishPara acc rest  =
finishPara$own0 acc rest  =
firstOr d ls  =
firstWord s  =
from i s  =
fromMaybe$Int d m  =
hasChar c s  =
hashStart t e  =
hexDigit d  =
hoflam10 t  =
hoflam10$own0 t  =
hoflamcap0 refs b  =
hoflamcap0$own1 refs b  =
indentFrom s i  =
indentOf s  =
inline refs s  =
inlineLink refs s st i img text close  =
interrupts l  =
isAlnum c  =
isBlank s  =
isDigit c  =
isMarker m  =
isMarker$own0 m  =
isPunct c  =
isRefDef l  =
isRule s  =
isSp c  =
isSpace c  =
isWs c  =
itemBody refs tight nl bs  =
itemBody$own3 refs tight nl bs  =
itemGo col prevText ls  =
itemLines col ls  =
itemLoose bs  =
itemNext kind ls  =
itemsHtml refs tight items  =
itemsHtml$own2 refs tight items  =
joinLines ls  =
joinLines$own0 ls  =
labelEnd s i  =
lam$0 [env ]x  =
langAttr info  =
le$Int x y  =
lineBreak refs s st i  =
lines s  =
linesFrom s i n  =
link refs s st i img  =
linkHtml refs img text dest title  =
list ls  =
listGo kind start tight acc ls  =
listMarker s  =
looseGo seen gap bs  =
lowerChar c  =
main  =
map$$collectRefs xs  =
map$$copyRef xs  =
map$$expandTabs xs  =
map$$expandTabs$own0 xs  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$$hoflamcap0 _cap0 xs  =
map$$hoflamcap0$own0 _cap0 xs  =
map$$hoflamcap0$own0_1 _cap0 xs  =
map$$hoflamcap0$own1 _cap0 xs  =
map$$toRef xs  =
map$$toRef$own0 xs  =
markerAt s kind num w  =
markerKind m  =
markerKind$own0 m  =
matchAt m cn cOpen cClose corig rest  =
maybe$Int$Int d f m  =
min a b  =
mod3 x  =
nlToSpace s i acc  =
normLabel s  =
not b  =
null xs  =
on g f x y  =
paraGo acc ls  =
paragraph ls  =
parseBlocks ls  =
quote ls  =
quoteEnd s i q start  =
quoteLines inPara ls  =
readInt s  =
readIntGo s i acc  =
refDefs ls  =
refLink refs s st i img text close  =
render refs bs  =
render$own0 refs bs  =
render$own0_1 refs bs  =
render$own1 refs bs  =
renderToks ts  =
renderToks$own0 ts  =
rep c n  =
repList c n  =
resolve before ts  =
reverse$List$Block xs  =
reverse$String xs  =
reverse$Tok xs  =
reverseOnto$List$Block xs acc  =
reverseOnto$String xs acc  =
reverseOnto$Tok xs acc  =
rtrim s  =
rtrimEnd s e  =
ruleCount s i c n  =
ruleOf3 oOpen oClose oOrig cOpen cOrig  =
runLen s i c  =
schemeLen u i  =
setextLevel s  =
show$Int x  =
skipWs s i  =
spaces n  =
splitTrail ls  =
startsAt col ls  =
startsList t  =
strConcat xs  =
strConcat$own0 xs  =
strip s  =
stripGo s i inTag acc  =
stripTags s  =
tagEnd s i  =
tagName s i  =
tagRest s i  =
textTok s st i more  =
titleEnd s i  =
titleText s  =
toHtml src  =
toLower s  =
toLowerGo s i n  =
toRef l  =
tokHtml t  =
tokHtml$own0 t  =
tokPieces ts  =
tokPieces$own0 ts  =
tokens refs s st i  =
unescFrom s i acc  =
unescape s  =
unlines xs  =
unlines$own0 xs  =
unquotedEnd s i  =
unwords xs  =
unwords$own0 xs  =
urlSafe c  =
wordEnd s i n  =
wordEndAt s i  =
words s  =
wordsFrom s i n  =
wordsStep s i n  =

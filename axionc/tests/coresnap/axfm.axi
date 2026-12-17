

















































































































































































































































































































































































































































































































































































































































                                                                                                    ret ""  ; Δ{}
                                                                                                    ret "K"  ; Δ{}
                                                                                                  else
                                                                                                  let _t96 = rtcall axion_str_cmp a "scrollUp"  ; Δ{}
                                                                                                  let _t97 = == _t96 0  ; Δ{}
                                                                                                  ret "J"  ; Δ{}
                                                                                                  ret call doTabGo cwd sel marked prog hidden rows key  ; Δ{}
                                                                                                  ret call favOrIgnore cwd sel marked prog hidden rows key  ; Δ{}
                                                                                                  ret if _t97 then
                                                                                                else
                                                                                                else
                                                                                                let _t151 = call digitStart key  ; Δ{}
                                                                                                let _t94 = rtcall axion_str_cmp a "scrollDown"  ; Δ{}
                                                                                                let _t95 = == _t94 0  ; Δ{}
                                                                                                ret "q"  ; Δ{}
                                                                                                ret call quit cwd  ; Δ{}
                                                                                                ret if _t151 then
                                                                                                ret if _t95 then
                                                                                              else
                                                                                              else
                                                                                              let _t149 = rtcall axion_str_cmp key ""  ; Δ{}
                                                                                              let _t150 = == _t149 0  ; Δ{}
                                                                                              let _t92 = rtcall axion_str_cmp a "quit"  ; Δ{}
                                                                                              let _t93 = == _t92 0  ; Δ{}
                                                                                              ret "?"  ; Δ{}
                                                                                              ret call quit cwd  ; Δ{}
                                                                                              ret if _t150 then
                                                                                              ret if _t93 then
                                                                                            else
                                                                                            else
                                                                                            let _t147 = rtcall axion_str_cmp key "\u{1b}"  ; Δ{}
                                                                                            let _t148 = == _t147 0  ; Δ{}
                                                                                            let _t90 = rtcall axion_str_cmp a "doHelp"  ; Δ{}
                                                                                            let _t91 = == _t90 0  ; Δ{}
                                                                                            ret "["  ; Δ{}
                                                                                            ret call quit cwd  ; Δ{}
                                                                                            ret if _t148 then
                                                                                            ret if _t91 then
                                                                                          drop _t143 : String
                                                                                          else
                                                                                          else
                                                                                          let _t143 = call readLastQ 0  ; Δ{} · makes String
                                                                                          let _t144 = call searchPrev raw _t143 sel  ; Δ{_t143}
                                                                                          let _t145 = rtcall axion_str_cmp key "q"  ; Δ{}
                                                                                          let _t146 = == _t145 0  ; Δ{}
                                                                                          let _t88 = rtcall axion_str_cmp a "doTabPrev"  ; Δ{}
                                                                                          let _t89 = == _t88 0  ; Δ{}
                                                                                          ret "]"  ; Δ{}
                                                                                          ret call loop cwd _t144 marked prog hidden rows cols raw  ; Δ{}
                                                                                          ret if _t146 then
                                                                                          ret if _t89 then
                                                                                        drop _t139 : String
                                                                                        else
                                                                                        else
                                                                                        let _t139 = call readLastQ 0  ; Δ{} · makes String
                                                                                        let _t140 = call searchNext raw _t139 sel  ; Δ{_t139}
                                                                                        let _t141 = rtcall axion_str_cmp key ","  ; Δ{}
                                                                                        let _t142 = == _t141 0  ; Δ{}
                                                                                        let _t86 = rtcall axion_str_cmp a "doTabNext"  ; Δ{}
                                                                                        let _t87 = == _t86 0  ; Δ{}
                                                                                        ret "T"  ; Δ{}
                                                                                        ret call loop cwd _t140 marked prog hidden rows cols raw  ; Δ{}
                                                                                        ret if _t142 then
                                                                                        ret if _t87 then
                                                                                      else
                                                                                      else
                                                                                      let _t137 = rtcall axion_str_cmp key ";"  ; Δ{}
                                                                                      let _t138 = == _t137 0  ; Δ{}
                                                                                      let _t84 = rtcall axion_str_cmp a "doTabClose"  ; Δ{}
                                                                                      let _t85 = == _t84 0  ; Δ{}
                                                                                      ret "t"  ; Δ{}
                                                                                      ret call doHelp cwd sel marked prog hidden rows  ; Δ{}
                                                                                      ret if _t138 then
                                                                                      ret if _t85 then
                                                                                    else
                                                                                    else
                                                                                    let _t135 = rtcall axion_str_cmp key "?"  ; Δ{}
                                                                                    let _t136 = == _t135 0  ; Δ{}
                                                                                    let _t82 = rtcall axion_str_cmp a "doTabNew"  ; Δ{}
                                                                                    let _t83 = == _t82 0  ; Δ{}
                                                                                    ret "B"  ; Δ{}
                                                                                    ret call doTabPrev cwd sel marked prog hidden rows  ; Δ{}
                                                                                    ret if _t136 then
                                                                                    ret if _t83 then
                                                                                  else
                                                                                  else
                                                                                  let _t133 = rtcall axion_str_cmp key "["  ; Δ{}
                                                                                  let _t134 = == _t133 0  ; Δ{}
                                                                                  let _t80 = rtcall axion_str_cmp a "doJumpMark"  ; Δ{}
                                                                                  let _t81 = == _t80 0  ; Δ{}
                                                                                  ret "b"  ; Δ{}
                                                                                  ret call doTabNext cwd sel marked prog hidden rows  ; Δ{}
                                                                                  ret if _t134 then
                                                                                  ret if _t81 then
                                                                                else
                                                                                else
                                                                                let _t131 = rtcall axion_str_cmp key "]"  ; Δ{}
                                                                                let _t132 = == _t131 0  ; Δ{}
                                                                                let _t78 = rtcall axion_str_cmp a "doSetMark"  ; Δ{}
                                                                                let _t79 = == _t78 0  ; Δ{}
                                                                                ret "i"  ; Δ{}
                                                                                ret call doTabClose cwd sel marked prog hidden rows  ; Δ{}
                                                                                ret if _t132 then
                                                                                ret if _t79 then
                                                                              else
                                                                              else
                                                                              let _t129 = rtcall axion_str_cmp key "T"  ; Δ{}
                                                                              let _t130 = == _t129 0  ; Δ{}
                                                                              let _t76 = rtcall axion_str_cmp a "doDiskUsage"  ; Δ{}
                                                                              let _t77 = == _t76 0  ; Δ{}
                                                                              ret "P"  ; Δ{}
                                                                              ret call doTabNew cwd sel marked prog hidden rows  ; Δ{}
                                                                              ret if _t130 then
                                                                              ret if _t77 then
                                                                            else
                                                                            else
                                                                            let _t127 = rtcall axion_str_cmp key "t"  ; Δ{}
                                                                            let _t128 = == _t127 0  ; Δ{}
                                                                            let _t74 = rtcall axion_str_cmp a "doCopyPath"  ; Δ{}
                                                                            let _t75 = == _t74 0  ; Δ{}
                                                                            ret "u"  ; Δ{}
                                                                            ret call doJumpMark cwd sel marked prog hidden rows  ; Δ{}
                                                                            ret if _t128 then
                                                                            ret if _t75 then
                                                                          else
                                                                          else
                                                                          let _t125 = rtcall axion_str_cmp key "B"  ; Δ{}
                                                                          let _t126 = == _t125 0  ; Δ{}
                                                                          let _t72 = rtcall axion_str_cmp a "doRestore"  ; Δ{}
                                                                          let _t73 = == _t72 0  ; Δ{}
                                                                          ret "F"  ; Δ{}
                                                                          ret call doSetMark cwd sel marked prog hidden rows  ; Δ{}
                                                                          ret if _t126 then
                                                                          ret if _t73 then
                                                                        else
                                                                        else
                                                                        let _t123 = rtcall axion_str_cmp key "b"  ; Δ{}
                                                                        let _t124 = == _t123 0  ; Δ{}
                                                                        let _t70 = rtcall axion_str_cmp a "doFilter"  ; Δ{}
                                                                        let _t71 = == _t70 0  ; Δ{}
                                                                        ret "o"  ; Δ{}
                                                                        ret call doDiskUsage cwd sel marked prog hidden rows cols raw  ; Δ{}
                                                                        ret if _t124 then
                                                                        ret if _t71 then
                                                                      else
                                                                      else
                                                                      let _t121 = rtcall axion_str_cmp key "i"  ; Δ{}
                                                                      let _t122 = == _t121 0  ; Δ{}
                                                                      let _t68 = rtcall axion_str_cmp a "doSort"  ; Δ{}
                                                                      let _t69 = == _t68 0  ; Δ{}
                                                                      ret "!"  ; Δ{}
                                                                      ret call doCopyPath cwd sel marked prog hidden rows cols raw  ; Δ{}
                                                                      ret if _t122 then
                                                                      ret if _t69 then
                                                                    else
                                                                    else
                                                                    let _t119 = rtcall axion_str_cmp key "P"  ; Δ{}
                                                                    let _t120 = == _t119 0  ; Δ{}
                                                                    let _t66 = rtcall axion_str_cmp a "doShell"  ; Δ{}
                                                                    let _t67 = == _t66 0  ; Δ{}
                                                                    ret "p"  ; Δ{}
                                                                    ret call doRestore cwd sel marked prog hidden rows  ; Δ{}
                                                                    ret if _t120 then
                                                                    ret if _t67 then
                                                                  else
                                                                  else
                                                                  let _t117 = rtcall axion_str_cmp key "u"  ; Δ{}
                                                                  let _t118 = == _t117 0  ; Δ{}
                                                                  let _t64 = rtcall axion_str_cmp a "doPaste"  ; Δ{}
                                                                  let _t65 = == _t64 0  ; Δ{}
                                                                  ret "c"  ; Δ{}
                                                                  ret call doFilter cwd sel marked prog hidden rows  ; Δ{}
                                                                  ret if _t118 then
                                                                  ret if _t65 then
                                                                else
                                                                else
                                                                let _t115 = rtcall axion_str_cmp key "F"  ; Δ{}
                                                                let _t116 = == _t115 0  ; Δ{}
                                                                let _t62 = rtcall axion_str_cmp a "clearMarks"  ; Δ{}
                                                                let _t63 = == _t62 0  ; Δ{}
                                                                ret "D"  ; Δ{}
                                                                ret call doSort cwd sel marked prog hidden rows  ; Δ{}
                                                                ret if _t116 then
                                                                ret if _t63 then
                                                              else
                                                              else
                                                              let _t113 = rtcall axion_str_cmp key "o"  ; Δ{}
                                                              let _t114 = == _t113 0  ; Δ{}
                                                              let _t60 = rtcall axion_str_cmp a "markAllTrash"  ; Δ{}
                                                              let _t61 = == _t60 0  ; Δ{}
                                                              ret "d"  ; Δ{}
                                                              ret call doShell cwd sel marked prog hidden rows  ; Δ{}
                                                              ret if _t114 then
                                                              ret if _t61 then
                                                            else
                                                            else
                                                            let _t111 = rtcall axion_str_cmp key "!"  ; Δ{}
                                                            let _t112 = == _t111 0  ; Δ{}
                                                            let _t58 = rtcall axion_str_cmp a "markTrash"  ; Δ{}
                                                            let _t59 = == _t58 0  ; Δ{}
                                                            ret " "  ; Δ{}
                                                            ret call doBulk cwd sel marked prog hidden rows  ; Δ{}
                                                            ret if _t112 then
                                                            ret if _t59 then
                                                          else
                                                          else
                                                          let _t109 = rtcall axion_str_cmp key "R"  ; Δ{}
                                                          let _t110 = == _t109 0  ; Δ{}
                                                          let _t56 = rtcall axion_str_cmp a "toggleSelect"  ; Δ{}
                                                          let _t57 = == _t56 0  ; Δ{}
                                                          ret "D"  ; Δ{}
                                                          ret call doPaste cwd sel marked prog hidden rows  ; Δ{}
                                                          ret if _t110 then
                                                          ret if _t57 then
                                                        else
                                                        else
                                                        let _t107 = rtcall axion_str_cmp key "p"  ; Δ{}
                                                        let _t108 = == _t107 0  ; Δ{}
                                                        let _t54 = rtcall axion_str_cmp a "sendAllToTrash"  ; Δ{}
                                                        let _t55 = == _t54 0  ; Δ{}
                                                        ret "S"  ; Δ{}
                                                        ret call loop cwd sel "" "" hidden rows cols raw  ; Δ{}
                                                        ret if _t108 then
                                                        ret if _t55 then
                                                      drop _t100 : String
                                                      drop _t102 : String
                                                      drop _t103 : String
                                                      drop _t104 : String
                                                      else
                                                      else
                                                      let _d1000011 = call doTrash cwd sel marked prog hidden rows cols raw _t100 _t104  ; Δ{_t100 _t104}
                                                      let _t100 = call allPathsOf cwd raw  ; Δ{} · makes String
                                                      let _t101 = call countLines raw  ; Δ{_t100}
                                                      let _t102 = showInt _t101  ; Δ{_t100} · makes String
                                                      let _t103 = rtcall axion_strcat _t102 " item(s) in this directory? [Y/n] "  ; Δ{_t100 _t102} · makes String
                                                      let _t104 = rtcall axion_strcat "trash ALL " _t103  ; Δ{_t100 _t103} · makes String
                                                      let _t105 = rtcall axion_str_cmp key "c"  ; Δ{}
                                                      let _t106 = == _t105 0  ; Δ{}
                                                      let _t52 = rtcall axion_str_cmp a "markAllLink"  ; Δ{}
                                                      let _t53 = == _t52 0  ; Δ{}
                                                      ret "M"  ; Δ{}
                                                      ret _d1000011  ; Δ{}
                                                      ret if _t106 then
                                                      ret if _t53 then
                                                    drop _t97 : String
                                                    else
                                                    else
                                                    let _d1000010 = call loop cwd sel _t97 "ln -s" hidden rows cols raw  ; Δ{_t97}
                                                    let _t50 = rtcall axion_str_cmp a "markAllMove"  ; Δ{}
                                                    let _t51 = == _t50 0  ; Δ{}
                                                    let _t97 = call allPathsOf cwd raw  ; Δ{} · makes String
                                                    let _t98 = rtcall axion_str_cmp key "D"  ; Δ{}
                                                    let _t99 = == _t98 0  ; Δ{}
                                                    ret "Y"  ; Δ{}
                                                    ret _d1000010  ; Δ{}
                                                    ret if _t51 then
                                                    ret if _t99 then
                                                  drop _t80 : String
                                                  drop _t82 : String
                                                  drop _t83 : String
                                                  drop _t84 : String
                                                  drop _t85 : String
                                                  drop _t86 : String
                                                  drop _t87 : String
                                                  drop _t88 : String
                                                  drop _t94 : String
                                                  else
                                                  else
                                                  let _d1000006 = call doTrash cwd sel marked prog hidden rows cols raw _t80 _t82  ; Δ{_t80 _t82}
                                                  let _d1000007 = call doTrash cwd sel marked prog hidden rows cols raw _t84 _t88  ; Δ{_t84 _t88}
                                                  let _d1000009 = call loop cwd sel _t94 "mv" hidden rows cols raw  ; Δ{_t94}
                                                  let _t48 = rtcall axion_str_cmp a "markAllCopy"  ; Δ{}
                                                  let _t49 = == _t48 0  ; Δ{}
                                                  let _t80 = call dup marked  ; Δ{} · makes String
                                                  let _t81 = call markCount marked  ; Δ{_t80}
                                                  let _t82 = call trashPrompt _t81  ; Δ{_t80} · makes String
                                                  let _t83 = call selPathOf cwd raw sel  ; Δ{} · makes String
                                                  let _t84 = rtcall axion_strcat _t83 "\n"  ; Δ{_t83} · makes String
                                                  let _t85 = call lineAt raw sel  ; Δ{_t84} · makes String
                                                  let _t86 = call stripSlash _t85  ; Δ{_t84 _t85} · makes String
                                                  let _t87 = rtcall axion_strcat _t86 "? [Y/n] "  ; Δ{_t84 _t86} · makes String
                                                  let _t88 = rtcall axion_strcat "trash " _t87  ; Δ{_t84 _t87} · makes String
                                                  let _t94 = call allPathsOf cwd raw  ; Δ{} · makes String
                                                  let _t95 = rtcall axion_str_cmp key "S"  ; Δ{}
                                                  let _t96 = == _t95 0  ; Δ{}
                                                  ret "d"  ; Δ{}
                                                  ret _d1000006  ; Δ{}
                                                  ret _d1000007  ; Δ{}
                                                  ret _d1000009  ; Δ{}
                                                  ret if _t49 then
                                                  ret if _t96 then
                                                drop _t91 : String
                                                else
                                                else
                                                else
                                                let _d1000008 = call loop cwd sel _t91 "cp -R" hidden rows cols raw  ; Δ{_t91}
                                                let _t46 = rtcall axion_str_cmp a "sendToTrash"  ; Δ{}
                                                let _t47 = == _t46 0  ; Δ{}
                                                let _t78 = call markCount marked  ; Δ{}
                                                let _t79 = > _t78 0  ; Δ{}
                                                let _t91 = call allPathsOf cwd raw  ; Δ{} · makes String
                                                let _t92 = rtcall axion_str_cmp key "M"  ; Δ{}
                                                let _t93 = == _t92 0  ; Δ{}
                                                ret "s"  ; Δ{}
                                                ret _d1000008  ; Δ{}
                                                ret call loop cwd sel marked prog hidden rows cols raw  ; Δ{}
                                                ret if _t47 then
                                                ret if _t79 then
                                                ret if _t93 then
                                              else
                                              else
                                              else
                                              let _t44 = rtcall axion_str_cmp a "markLink"  ; Δ{}
                                              let _t45 = == _t44 0  ; Δ{}
                                              let _t76 = call countLines raw  ; Δ{}
                                              let _t77 = == _t76 0  ; Δ{}
                                              let _t89 = rtcall axion_str_cmp key "Y"  ; Δ{}
                                              let _t90 = == _t89 0  ; Δ{}
                                              ret "m"  ; Δ{}
                                              ret if _t45 then
                                              ret if _t77 then
                                              ret if _t90 then
                                            drop _t72 : String
                                            drop _t73 : String
                                            else
                                            else
                                            let _d1000005 = call loop cwd sel _t73 "ln -s" hidden rows cols raw  ; Δ{_t73}
                                            let _t42 = rtcall axion_str_cmp a "markMove"  ; Δ{}
                                            let _t43 = == _t42 0  ; Δ{}
                                            let _t72 = call selPathOf cwd raw sel  ; Δ{} · makes String
                                            let _t73 = call markFor marked prog _t72  ; Δ{_t72} · makes String
                                            let _t74 = rtcall axion_str_cmp key "d"  ; Δ{}
                                            let _t75 = == _t74 0  ; Δ{}
                                            ret "y"  ; Δ{}
                                            ret _d1000005  ; Δ{}
                                            ret if _t43 then
                                            ret if _t75 then
                                          drop _t68 : String
                                          drop _t69 : String
                                          else
                                          else
                                          let _d1000004 = call loop cwd sel _t69 "mv" hidden rows cols raw  ; Δ{_t69}
                                          let _t40 = rtcall axion_str_cmp a "markCopy"  ; Δ{}
                                          let _t41 = == _t40 0  ; Δ{}
                                          let _t68 = call selPathOf cwd raw sel  ; Δ{} · makes String
                                          let _t69 = call markFor marked prog _t68  ; Δ{_t68} · makes String
                                          let _t70 = rtcall axion_str_cmp key "s"  ; Δ{}
                                          let _t71 = == _t70 0  ; Δ{}
                                          ret "R"  ; Δ{}
                                          ret _d1000004  ; Δ{}
                                          ret if _t41 then
                                          ret if _t71 then
                                        drop _t60 : String
                                        drop _t61 : String
                                        drop _t64 : String
                                        drop _t65 : String
                                        else
                                        else
                                        let _d1000002 = call loop cwd _t59 _t61 prog hidden rows cols raw  ; Δ{_t61}
                                        let _d1000003 = call loop cwd sel _t65 "cp -R" hidden rows cols raw  ; Δ{_t65}
                                        let _t38 = rtcall axion_str_cmp a "doBulk"  ; Δ{}
                                        let _t39 = == _t38 0  ; Δ{}
                                        let _t57 = + sel 1  ; Δ{}
                                        let _t58 = call countLines raw  ; Δ{}
                                        let _t59 = call clampSel _t57 _t58  ; Δ{}
                                        let _t60 = call selPathOf cwd raw sel  ; Δ{} · makes String
                                        let _t61 = call markToggle marked _t60  ; Δ{_t60} · makes String
                                        let _t64 = call selPathOf cwd raw sel  ; Δ{} · makes String
                                        let _t65 = call markFor marked prog _t64  ; Δ{_t64} · makes String
                                        let _t66 = rtcall axion_str_cmp key "m"  ; Δ{}
                                        let _t67 = == _t66 0  ; Δ{}
                                        ret "X"  ; Δ{}
                                        ret _d1000002  ; Δ{}
                                        ret _d1000003  ; Δ{}
                                        ret call loop cwd sel marked prog hidden rows cols raw  ; Δ{}
                                        ret if _t39 then
                                        ret if _t67 then
                                      else
                                      else
                                      else
                                      let _t36 = rtcall axion_str_cmp a "doChmod"  ; Δ{}
                                      let _t37 = == _t36 0  ; Δ{}
                                      let _t55 = call countLines raw  ; Δ{}
                                      let _t56 = == _t55 0  ; Δ{}
                                      let _t62 = rtcall axion_str_cmp key "y"  ; Δ{}
                                      let _t63 = == _t62 0  ; Δ{}
                                      ret "x"  ; Δ{}
                                      ret if _t37 then
                                      ret if _t56 then
                                      ret if _t63 then
                                    else
                                    else
                                    let _t34 = rtcall axion_str_cmp a "doAttr"  ; Δ{}
                                    let _t35 = == _t34 0  ; Δ{}
                                    let _t53 = rtcall axion_str_cmp key " "  ; Δ{}
                                    let _t54 = == _t53 0  ; Δ{}
                                    ret "r"  ; Δ{}
                                    ret call doChmod cwd sel marked prog hidden rows raw  ; Δ{}
                                    ret if _t35 then
                                    ret if _t54 then
                                  else
                                  else
                                  let _t32 = rtcall axion_str_cmp a "doRename"  ; Δ{}
                                  let _t33 = == _t32 0  ; Δ{}
                                  let _t51 = rtcall axion_str_cmp key "X"  ; Δ{}
                                  let _t52 = == _t51 0  ; Δ{}
                                  ret "f"  ; Δ{}
                                  ret call doAttr cwd sel marked prog hidden rows raw  ; Δ{}
                                  ret if _t33 then
                                  ret if _t52 then
                                else
                                else
                                let _t30 = rtcall axion_str_cmp a "doMkfile"  ; Δ{}
                                let _t31 = == _t30 0  ; Δ{}
                                let _t49 = rtcall axion_str_cmp key "x"  ; Δ{}
                                let _t50 = == _t49 0  ; Δ{}
                                ret "n"  ; Δ{}
                                ret call doRename cwd sel marked prog hidden rows raw  ; Δ{}
                                ret if _t31 then
                                ret if _t50 then
                              else
                              else
                              let _t28 = rtcall axion_str_cmp a "doMkdir"  ; Δ{}
                              let _t29 = == _t28 0  ; Δ{}
                              let _t47 = rtcall axion_str_cmp key "r"  ; Δ{}
                              let _t48 = == _t47 0  ; Δ{}
                              ret ","  ; Δ{}
                              ret call doMkfile cwd sel marked prog hidden rows  ; Δ{}
                              ret if _t29 then
                              ret if _t48 then
                            drop _t50 : String
                            drop _t53 : String
                            drop _t54 : String
                            drop acc : String
                            drop acc : String
                            else
                            else
                            let _t26 = rtcall axion_str_cmp a "searchPrev"  ; Δ{}
                            let _t27 = == _t26 0  ; Δ{}
                            let _t45 = rtcall axion_str_cmp key "f"  ; Δ{}
                            let _t46 = == _t45 0  ; Δ{}
                            let _t49 = call dup acc  ; Δ{} · makes String
                            let _t50 = rtcall axion_substr 0 cur acc  ; Δ{} · makes String
                            let _t51 = rtcall axion_str_len acc  ; Δ{_t50}
                            let _t52 = - _t51 cur  ; Δ{_t50}
                            let _t53 = rtcall axion_substr cur _t52 acc  ; Δ{_t50} · makes String
                            let _t54 = rtcall axion_strcat k _t53  ; Δ{_t50 _t53} · makes String
                            let _t55 = rtcall axion_strcat _t50 _t54  ; Δ{_t50 _t54} · makes String
                            let _t56 = rtcall axion_str_len k  ; Δ{_t55}
                            let _t57 = + cur _t56  ; Δ{_t55}
                            ret ";"  ; Δ{}
                            ret call cmdGo prompt rows cwd _t49 cur  ; Δ{_t49} · moves{_t49} · makes String
                            ret call cmdGo prompt rows cwd _t55 _t57  ; Δ{_t55} · moves{_t55} · makes String
                            ret call doMkdir cwd sel marked prog hidden rows  ; Δ{}
                            ret if _t27 then
                            ret if _t46 then
                          drop _t30 : String
                          drop _t31 : String
                          drop _t46 : String
                          drop _t9 : String
                          drop acc : String
                          else
                          else
                          else
                          let _d1000000 = call reloop _t31 0 "" "" 0 _t32  ; Δ{_t31}
                          let _d1000001 = call cmdTab prompt rows cwd _t46  ; Δ{_t46} · makes String
                          let _t24 = rtcall axion_str_cmp a "searchNext"  ; Δ{}
                          let _t25 = == _t24 0  ; Δ{}
                          let _t30 = rtcall axion_getarg 0  ; Δ{} · makes String
                          let _t31 = call startDir _t30  ; Δ{_t30} · makes String
                          let _t32 = call termRows 0  ; Δ{_t31}
                          let _t43 = rtcall axion_str_cmp key "n"  ; Δ{}
                          let _t44 = == _t43 0  ; Δ{}
                          let _t44 = call entriesRaw cwd 1  ; Δ{} · makes List$String
                          let _t45 = call firstPrefix$own0 _t44 acc  ; Δ{_t44} · moves{_t44} · makes String
                          let _t46 = call dupOrAcc _t45 acc  ; Δ{_t45} · moves{_t45} · makes String
                          let _t47 = rtcall axion_str_at 0 k  ; Δ{}
                          let _t48 = < _t47 32  ; Δ{}
                          ret "/"  ; Δ{}
                          ret _d1000000  ; Δ{}
                          ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
                          ret call bulkCheckEdited$own1_2 cwd olds edited  ; Δ{edited olds} · moves{edited olds} · makes String
                          ret call doSearch cwd sel marked prog hidden rows cols raw  ; Δ{}
                          ret call reloop cwd sel marked prog hidden rows  ; Δ{}
                          ret if _t25 then
                          ret if _t44 then
                          ret if _t48 then
                        _ ->
                        _ ->
                        _ ->
                        drop acc : String
                        else
                        else
                        else
                        let _t22 = rtcall axion_str_cmp a "doSearch"  ; Δ{}
                        let _t23 = == _t22 0  ; Δ{}
                        let _t39 = call wordStart acc cur  ; Δ{}
                        let _t40 = call cutRange acc _t39 cur  ; Δ{} · makes String
                        let _t41 = call wordStart acc cur  ; Δ{_t40}
                        let _t41 = rtcall axion_str_cmp key "/"  ; Δ{}
                        let _t42 = == _t41 0  ; Δ{}
                        let _t42 = rtcall axion_str_at 0 k  ; Δ{}
                        let _t43 = == _t42 9  ; Δ{}
                        ret ":"  ; Δ{}
                        ret call cmdGo prompt rows cwd _t40 _t41  ; Δ{_t40} · moves{_t40} · makes String
                        ret call doGoDir cwd sel marked prog hidden rows  ; Δ{}
                        ret if _t23 then
                        ret if _t42 then
                        ret if _t43 then
                      drop _t10 : String
                      drop _t13 : String
                      drop _t28 : String
                      drop acc : String
                      else
                      else
                      else
                      let _t10 = call setupSeq  ; Δ{_t9} · makes String
                      let _t11 = putStr _t10  ; Δ{_t10 _t9}
                      let _t12 = call lines marked  ; Δ{} · makes List$String
                      let _t13 = rtcall axion_read_file tmp  ; Δ{olds} · makes String
                      let _t14 = call lines _t13  ; Δ{_t13 olds} · makes List$String
                      let _t15 = rtcall axion_unlink tmp  ; Δ{edited olds}
                      let _t20 = rtcall axion_str_cmp a "doGoDir"  ; Δ{}
                      let _t21 = == _t20 0  ; Δ{}
                      let _t28 = call setupSeq  ; Δ{} · makes String
                      let _t29 = putStr _t28  ; Δ{_t28}
                      let _t36 = rtcall axion_substr 0 cur acc  ; Δ{} · makes String
                      let _t37 = rtcall axion_str_at 0 k  ; Δ{}
                      let _t38 = == _t37 23  ; Δ{}
                      let _t39 = rtcall axion_str_cmp key ":"  ; Δ{}
                      let _t40 = == _t39 0  ; Δ{}
                      let edited = call dropTrailingEmpty$own0 _t14  ; Δ{_t14 olds} · moves{_t14} · makes List$String
                      let olds = call filter$$nonEmpty _t12  ; Δ{_t12} · moves{_t12} · makes List$String
                      ret "-"  ; Δ{}
                      ret call cmdGo prompt rows cwd _t36 cur  ; Δ{_t36} · moves{_t36} · makes String
                      ret call goPrev marked prog hidden rows  ; Δ{}
                      ret case _t11 of
                      ret case _t15 of
                      ret case _t29 of
                      ret if _t21 then
                      ret if _t38 then
                      ret if _t40 then
                    _ ->
                    _ ->
                    _ ->
                    drop acc : String
                    else
                    else
                    else
                    let _t18 = rtcall axion_str_cmp a "prev"  ; Δ{}
                    let _t19 = == _t18 0  ; Δ{}
                    let _t33 = call cutRange acc 0 cur  ; Δ{} · makes String
                    let _t34 = rtcall axion_str_at 0 k  ; Δ{}
                    let _t35 = == _t34 11  ; Δ{}
                    let _t37 = rtcall axion_str_cmp key "-"  ; Δ{}
                    let _t38 = == _t37 0  ; Δ{}
                    ret "~"  ; Δ{}
                    ret call cmdGo prompt rows cwd _t33 0  ; Δ{_t33} · moves{_t33} · makes String
                    ret call goHome marked prog hidden rows  ; Δ{}
                    ret if _t19 then
                    ret if _t35 then
                    ret if _t38 then
                  drop _t10 : String
                  drop _t26 : String
                  drop _t3 : String
                  drop _t3 : String
                  drop _t3 : String
                  drop _t3 : String
                  drop _t3 : String
                  drop _t3 : String
                  drop acc : String
                  drop n : String
                  drop n : String
                  drop n : String
                  drop n : String
                  drop o : String
                  drop o : String
                  drop o : String
                  drop o : String
                  else
                  else
                  else
                  let _d1000000 = call bulkPlaceOne o n _t3  ; Δ{_t3 n ns rc rs}
                  let _d1000000 = call bulkPlaceOne o n _t3  ; Δ{_t3 n ns}
                  let _d1000000 = call bulkPlaceOne o n _t3  ; Δ{_t3 o os rc rs}
                  let _d1000000 = call bulkPlaceOne o n _t3  ; Δ{_t3 o os}
                  let _d1000000 = call bulkPlaceOne o n _t3  ; Δ{_t3 rc rs}
                  let _d1000000 = call bulkPlaceOne o n _t3  ; Δ{_t3}
                  let _t10 = call setupSeq  ; Δ{} · makes String
                  let _t11 = putStr _t10  ; Δ{_t10}
                  let _t16 = rtcall axion_str_cmp a "home"  ; Δ{}
                  let _t17 = == _t16 0  ; Δ{}
                  let _t26 = call queryCell 0  ; Δ{} · makes String
                  let _t27 = rtcall axion_system _t26  ; Δ{_t26}
                  let _t29 = call dup acc  ; Δ{} · makes String
                  let _t3 = call bulkTmpName o tag i  ; Δ{n ns rc rs} · makes String
                  let _t3 = call bulkTmpName o tag i  ; Δ{n ns} · makes String
                  let _t3 = call bulkTmpName o tag i  ; Δ{o os rc rs} · makes String
                  let _t3 = call bulkTmpName o tag i  ; Δ{o os} · makes String
                  let _t3 = call bulkTmpName o tag i  ; Δ{rc rs} · makes String
                  let _t3 = call bulkTmpName o tag i  ; Δ{} · makes String
                  let _t30 = call nextChar acc cur  ; Δ{_t29}
                  let _t31 = rtcall axion_str_at 0 k  ; Δ{}
                  let _t32 = == _t31 21  ; Δ{}
                  let _t32 = call countLines raw  ; Δ{}
                  let _t33 = call clampSel sel _t32  ; Δ{}
                  let _t34 = call termRows 0  ; Δ{}
                  let _t35 = rtcall axion_str_cmp key "~"  ; Δ{}
                  let _t36 = == _t35 0  ; Δ{}
                  let _t9 = call readMainKey 0  ; Δ{} · makes String
                  let _t9 = rtcall axion_read_key 0  ; Δ{} · makes String
                  ret "e"  ; Δ{}
                  ret 0  ; Δ{_t27}
                  ret 1  ; Δ{_t27}
                  ret 1  ; Δ{ns rc rs}
                  ret 1  ; Δ{ns}
                  ret 1  ; Δ{os rc rs}
                  ret 1  ; Δ{os}
                  ret 1  ; Δ{rc rs}
                  ret 1  ; Δ{}
                  ret _d1000000  ; Δ{ns rc rs}
                  ret _d1000000  ; Δ{ns}
                  ret _d1000000  ; Δ{os rc rs}
                  ret _d1000000  ; Δ{os}
                  ret _d1000000  ; Δ{rc rs}
                  ret _d1000000  ; Δ{}
                  ret call cmdGo prompt rows cwd _t29 _t30  ; Δ{_t29} · moves{_t29} · makes String
                  ret call reloop cwd _t33 marked prog hidden _t34  ; Δ{}
                  ret call reloop cwd sel marked prog hidden rows  ; Δ{}
                  ret call reloop cwd sel marked prog hidden rows  ; Δ{}
                  ret call reloop cwd sel marked prog hidden rows  ; Δ{}
                  ret call stepAt cwd sel marked prog hidden rows cols raw poff _t9  ; Δ{_t9} · moves{_t9}
                  ret case _t11 of
                  ret case _t27 of
                  ret case _t9 of
                  ret if _t17 then
                  ret if _t32 then
                  ret if _t36 then
                _ ->
                _ ->
                _ ->
                _ ->
                _ ->
                _ ->
                _ ->
                drop _t26 : String
                drop _t27 : String
                drop acc : String
                drop n : String
                drop n : String
                drop o : String
                drop o : String
                else
                else
                else
                else
                else
                else
                else
                else
                else
                else
                let _d1000001 = call reloopInto cwd _t27 marked prog _t29 rows  ; Δ{_t27}
                let _t14 = rtcall axion_str_cmp a "refresh"  ; Δ{}
                let _t15 = == _t14 0  ; Δ{}
                let _t2 = call /=$Int rc 0  ; Δ{n ns rc rs}
                let _t2 = call /=$Int rc 0  ; Δ{n ns}
                let _t2 = call /=$Int rc 0  ; Δ{o os rc rs}
                let _t2 = call /=$Int rc 0  ; Δ{o os}
                let _t2 = call /=$Int rc 0  ; Δ{rc rs}
                let _t2 = call /=$Int rc 0  ; Δ{}
                let _t25 = call dup acc  ; Δ{} · makes String
                let _t26 = call lineAt raw sel  ; Δ{} · makes String
                let _t26 = call prevChar acc cur  ; Δ{_t25}
                let _t27 = call stripSlash _t26  ; Δ{_t26} · makes String
                let _t27 = rtcall axion_str_at 0 k  ; Δ{}
                let _t28 = == _t27 6  ; Δ{}
                let _t28 = == hidden 1  ; Δ{_t27}
                let _t28 = call scrollUp poff rows  ; Δ{}
                let _t29 = if _t28 then
                let _t30 = rtcall axion_str_cmp key "e"  ; Δ{}
                let _t31 = == _t30 0  ; Δ{}
                ret "."  ; Δ{}
                ret 0  ; Δ{ns rc rs}
                ret 0  ; Δ{ns}
                ret 0  ; Δ{os rc rs}
                ret 0  ; Δ{os}
                ret 0  ; Δ{rc rs}
                ret 0  ; Δ{}
                ret 1  ; Δ{}
                ret 1  ; Δ{}
                ret == c 84  ; Δ{}
                ret _d1000001  ; Δ{}
                ret call cmdGo prompt rows cwd _t25 _t26  ; Δ{_t25} · moves{_t25} · makes String
                ret call hasInfix "compress" m  ; Δ{}
                ret call loopAt cwd sel marked prog hidden rows cols raw _t28  ; Δ{}
                ret call step cwd sel marked prog hidden rows cols raw key  ; Δ{}
                ret if _t15 then
                ret if _t2 then
                ret if _t2 then
                ret if _t2 then
                ret if _t2 then
                ret if _t2 then
                ret if _t2 then
                ret if _t28 then
                ret if _t31 then
              drop _t10 : String
              drop _t11 : String
              drop _t12 : String
              drop _t12 : String
              drop _t13 : String
              drop _t13 : String
              drop _t14 : String
              drop _t14 : String
              drop _t15 : String
              drop _t15 : String
              drop _t16 : String
              drop _t16 : String
              drop _t17 : String
              drop _t17 : String
              drop _t18 : String
              drop _t19 : String
              drop _t2 : String
              drop _t20 : String
              drop _t21 : String
              drop _t22 : String
              drop _t22 : String
              drop _t23 : String
              drop _t23 : String
              drop _t24 : String
              drop _t4 : String
              drop _t5 : String
              drop _t5 : String
              drop _t5 : String
              drop _t5 : String
              drop _t6 : String
              drop _t6 : String
              drop _t7 : String
              drop _t7 : String
              drop _t8 : String
              drop _t8 : String
              drop _t8 : String
              drop _t9 : String
              drop _t9 : String
              drop _t9 : String
              drop _t9 : String
              drop acc : String
              drop n : String
              drop n : String
              drop ns : List$String
              drop ns : List$String
              drop o : String
              drop o : String
              drop os : List$String
              drop os : List$String
              drop rcs
              drop rcs
              drop rcs
              drop rcs : List$Int
              drop rcs : List$Int
              drop rcs : List$Int
              else
              else
              else
              else
              else
              else
              else
              else
              else
              else
              else
              else
              let _d1000000 = call pixThen cwd sel marked prog hidden rows cols raw poff _t8 _t10  ; Δ{_t8}
              let _d1000000 = call reloopInto _t22 _t23 marked prog hidden rows  ; Δ{_t22 _t23}
              let _d1000000 = putStr _t5  ; Δ{_t5}
              let _d1000000 = rtcall axion_rename o _t4  ; Δ{_t4}
              let _t0 = rtcall axion_str_cmp o n  ; Δ{n ns rc rs}
              let _t0 = rtcall axion_str_cmp o n  ; Δ{n ns}
              let _t0 = rtcall axion_str_cmp o n  ; Δ{o os rc rs}
              let _t0 = rtcall axion_str_cmp o n  ; Δ{o os}
              let _t0 = rtcall axion_str_cmp o n  ; Δ{rc rs}
              let _t0 = rtcall axion_str_cmp o n  ; Δ{}
              let _t1 = == _t0 0  ; Δ{n ns rc rs}
              let _t1 = == _t0 0  ; Δ{n ns}
              let _t1 = == _t0 0  ; Δ{o os rc rs}
              let _t1 = == _t0 0  ; Δ{o os}
              let _t1 = == _t0 0  ; Δ{rc rs}
              let _t1 = == _t0 0  ; Δ{}
              let _t10 = call previewImage 1 cwd sel rows raw cols _t9  ; Δ{_t8 _t9}
              let _t10 = call shQuote _t9  ; Δ{_t6 _t8 _t9} · makes String
              let _t10 = putStr _t9  ; Δ{_t9}
              let _t10 = putStr _t9  ; Δ{_t9}
              let _t11 = call tabiFile 0  ; Δ{_t10 _t6 _t8} · makes String
              let _t12 = call shQuote _t11  ; Δ{_t10 _t11 _t6 _t8} · makes String
              let _t12 = call shQuote path  ; Δ{} · makes String
              let _t12 = rtcall axion_str_cmp a "toggleHidden"  ; Δ{}
              let _t13 = == _t12 0  ; Δ{}
              let _t13 = call pendingFile 0  ; Δ{_t10 _t12 _t6 _t8} · makes String
              let _t13 = call scrollPipe poff ph  ; Δ{_t12} · makes String
              let _t14 = call shQuote _t13  ; Δ{_t10 _t12 _t13 _t6 _t8} · makes String
              let _t14 = rtcall axion_strcat " 2>/dev/null" _t13  ; Δ{_t12 _t13} · makes String
              let _t15 = rtcall axion_strcat _t12 _t14  ; Δ{_t12 _t14} · makes String
              let _t15 = rtcall axion_strcat _t14 "; test -t 0 && stty -echo -icanon 2>/dev/null"  ; Δ{_t10 _t12 _t14 _t6 _t8} · makes String
              let _t16 = rtcall axion_strcat " " _t15  ; Δ{_t10 _t12 _t15 _t6 _t8} · makes String
              let _t16 = rtcall axion_strcat "file -bL -- " _t15  ; Δ{_t15} · makes String
              let _t17 = rtcall axion_run _t16  ; Δ{_t16} · makes String
              let _t17 = rtcall axion_strcat _t12 _t16  ; Δ{_t10 _t12 _t16 _t6 _t8} · makes String
              let _t18 = call lines _t17  ; Δ{_t17} · makes List$String
              let _t18 = rtcall axion_strcat " " _t17  ; Δ{_t10 _t17 _t6 _t8} · makes String
              let _t19 = rtcall axion_str_at 0 b2  ; Δ{}
              let _t19 = rtcall axion_strcat _t10 _t18  ; Δ{_t10 _t18 _t6 _t8} · makes String
              let _t20 = rtcall axion_strcat " " _t19  ; Δ{_t19 _t6 _t8} · makes String
              let _t21 = call dup acc  ; Δ{} · makes String
              let _t21 = rtcall axion_strcat _t8 _t20  ; Δ{_t20 _t6 _t8} · makes String
              let _t22 = call parentDir cwd  ; Δ{} · makes String
              let _t22 = rtcall axion_str_len acc  ; Δ{_t21}
              let _t22 = rtcall axion_strcat " " _t21  ; Δ{_t21 _t6} · makes String
              let _t23 = call baseName cwd  ; Δ{_t22} · makes String
              let _t23 = rtcall axion_str_at 0 k  ; Δ{}
              let _t23 = rtcall axion_strcat _t6 _t22  ; Δ{_t22 _t6} · makes String
              let _t24 = == _t23 2  ; Δ{}
              let _t24 = rtcall axion_str_cmp key "."  ; Δ{}
              let _t24 = rtcall axion_strcat "rm -f " _t23  ; Δ{_t23} · makes String
              let _t25 = == _t24 0  ; Δ{}
              let _t25 = call scrollDown poff rows  ; Δ{}
              let _t25 = rtcall axion_system _t24  ; Δ{_t24}
              let _t26 = rtcall axion_str_cmp key "K"  ; Δ{}
              let _t27 = == _t26 0  ; Δ{}
              let _t3 = call pathMissing n  ; Δ{}
              let _t4 = call bulkTmpName o tag i  ; Δ{} · makes String
              let _t4 = if _t1 then
              let _t4 = if _t1 then
              let _t4 = if _t1 then
              let _t4 = if _t1 then
              let _t4 = if _t1 then
              let _t4 = if _t1 then
              let _t5 = + i 1  ; Δ{ns rc rs}
              let _t5 = + i 1  ; Δ{ns}
              let _t5 = + i 1  ; Δ{os rc rs}
              let _t5 = + i 1  ; Δ{os}
              let _t5 = + i 1  ; Δ{rc rs}
              let _t5 = + i 1  ; Δ{}
              let _t5 = call editorCmd 0  ; Δ{} · makes String
              let _t5 = call filterFile 0  ; Δ{} · makes String
              let _t5 = call resetSeq  ; Δ{} · makes String
              let _t5 = call setupSeq  ; Δ{} · makes String
              let _t6 = call bulkPlace os ns rs tag _t5  ; Δ{}
              let _t6 = call bulkPlace$own0 os ns rs tag _t5  ; Δ{os} · moves{os}
              let _t6 = call bulkPlace$own0_2 os ns rs tag _t5  ; Δ{os rc rs} · moves{os rs}
              let _t6 = call bulkPlace$own1 os ns rs tag _t5  ; Δ{ns} · moves{ns}
              let _t6 = call bulkPlace$own1_2 os ns rs tag _t5  ; Δ{ns rc rs} · moves{ns rs}
              let _t6 = call bulkPlace$own2 os ns rs tag _t5  ; Δ{rc rs} · moves{rs}
              let _t6 = call hasInfix "xz" m  ; Δ{}
              let _t6 = call shQuote _t5  ; Δ{_t5} · makes String
              let _t6 = call shQuote tmp  ; Δ{_t5} · makes String
              let _t6 = putStr _t5  ; Δ{_t5}
              let _t7 = call lastqFile 0  ; Δ{_t6} · makes String
              let _t7 = rtcall axion_strcat " " _t6  ; Δ{_t5 _t6} · makes String
              let _t8 = call infoMime _t2  ; Δ{_t2} · makes String
              let _t8 = call prefetch cwd sel rows raw cols  ; Δ{}
              let _t8 = call shQuote _t7  ; Δ{_t6 _t7} · makes String
              let _t8 = putStr "\n[any key]"  ; Δ{}
              let _t8 = rtcall axion_strcat _t5 _t7  ; Δ{_t5 _t7} · makes String
              let _t9 = == c 83  ; Δ{}
              let _t9 = call infoMime _t2  ; Δ{_t2 _t8} · makes String
              let _t9 = call setupSeq  ; Δ{} · makes String
              let _t9 = call setupSeq  ; Δ{} · makes String
              let _t9 = call tabsFile 0  ; Δ{_t6 _t8} · makes String
              let _t9 = rtcall axion_system _t8  ; Δ{_t8}
              ret ""  ; Δ{}
              ret ""  ; Δ{}
              ret "1;32"  ; Δ{}
              ret "\u{f15b}"  ; Δ{}
              ret "\u{f1c9}"  ; Δ{}
              ret "code"  ; Δ{}
              ret "h"  ; Δ{}
              ret + _t4 _t6  ; Δ{rc}
              ret + _t4 _t6  ; Δ{rc}
              ret + _t4 _t6  ; Δ{rc}
              ret + _t4 _t6  ; Δ{}
              ret + _t4 _t6  ; Δ{}
              ret + _t4 _t6  ; Δ{}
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
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret call <=$Int _t19 57  ; Δ{}
              ret call cmdGo prompt rows cwd _t21 _t22  ; Δ{_t21} · moves{_t21} · makes String
              ret call drawLines$own0 _t18 1 px pw ph  ; Δ{_t18} · moves{_t18} · makes String
              ret call hasPrefix "inode/x-empty" mime  ; Δ{}
              ret call loopAt cwd sel marked prog hidden rows cols raw _t25  ; Δ{}
              ret call not _t3  ; Δ{}
              ret call textPreview path px pw ph poff  ; Δ{} · makes String
              ret case _t10 of
              ret case _t10 of
              ret case _t25 of
              ret case _t6 of
              ret case _t8 of
              ret case _t8 of
              ret case _t9 of
              ret if _t13 then
              ret if _t24 then
              ret if _t25 then
              ret if _t27 then
              ret if _t6 then
              ret if _t9 then
            Cons rc rs ->
            Cons rc rs ->
            Cons rc rs ->
            Cons rc rs ->
            Cons rc rs ->
            Cons rc rs ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            _ ->
            drop _t2 : String
            drop _t21 : String
            drop _t22 : String
            drop _t5 : String
            drop _t6 : String
            drop _t7 : String
            drop _t8 : String
            drop acc : String
            else
            else
            else
            else
            else
            else
            else
            else
            else
            else
            else
            else
            else
            else
            let _d1000000 = call cmdTilde prompt rows cwd acc cur b2 _t21  ; Δ{_t21} · makes String
            let _d1000002 = call gotoDir cwd _t22 sel marked prog hidden rows  ; Δ{_t22}
            let _t1 = call elemBy$String n all  ; Δ{}
            let _t10 = call codeExts  ; Δ{} · makes List$String
            let _t10 = call codeExts  ; Δ{} · makes List$String
            let _t10 = call codeExts  ; Δ{} · makes List$String
            let _t10 = call hasPrefix "text/" mime  ; Δ{}
            let _t10 = rtcall axion_str_cmp a "parent"  ; Δ{}
            let _t11 = == _t10 0  ; Δ{}
            let _t11 = call elemBy$String$own1 e _t10  ; Δ{_t10} · moves{_t10}
            let _t11 = call elemBy$String$own1 e _t10  ; Δ{_t10} · moves{_t10}
            let _t11 = call elemBy$String$own1 e _t10  ; Δ{_t10} · moves{_t10}
            let _t11 = if _t10 then
            let _t17 = rtcall axion_str_at 0 b2  ; Δ{}
            let _t18 = call >=$Int _t17 48  ; Δ{}
            let _t18 = call dup acc  ; Δ{} · makes String
            let _t19 = rtcall axion_str_at 0 k  ; Δ{}
            let _t2 = call bulkTmpName o tag i  ; Δ{} · makes String
            let _t2 = call not _t1  ; Δ{}
            let _t20 = == _t19 5  ; Δ{}
            let _t20 = rtcall axion_str_cmp key "h"  ; Δ{}
            let _t20 = rtcall axion_str_len key  ; Δ{}
            let _t21 = - _t20 3  ; Δ{}
            let _t21 = == _t20 0  ; Δ{}
            let _t21 = rtcall axion_read_key_timeout 25  ; Δ{} · makes String
            let _t22 = call dup acc  ; Δ{} · makes String
            let _t22 = rtcall axion_substr 3 _t21 key  ; Δ{} · makes String
            let _t23 = rtcall axion_str_cmp key "J"  ; Δ{}
            let _t24 = == _t23 0  ; Δ{}
            let _t3 = call pathMissing _t2  ; Δ{_t2}
            let _t5 = call archiveList path  ; Δ{} · makes String
            let _t5 = call hasInfix "bzip" m  ; Δ{}
            let _t5 = call nEntries cwd hidden  ; Δ{}
            let _t6 = call clampSel sel _t5  ; Δ{}
            let _t6 = call scrollPipe poff ph  ; Δ{_t5} · makes String
            let _t7 = rtcall axion_strcat _t5 _t6  ; Δ{_t5 _t6} · makes String
            let _t8 = == c 116  ; Δ{}
            let _t8 = rtcall axion_run _t7  ; Δ{_t7} · makes String
            let _t9 = call lines _t8  ; Δ{_t8} · makes List$String
            ret "0;33"  ; Δ{}
            ret "\u{f0f6}"  ; Δ{}
            ret "doc"  ; Δ{}
            ret "l"  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
            ret _d1000002  ; Δ{}
            ret call cmdGo prompt rows cwd _t18 0  ; Δ{_t18} · moves{_t18} · makes String
            ret call cmdGo prompt rows cwd _t22 cur  ; Δ{_t22} · moves{_t22} · makes String
            ret call drawLines$own0 _t9 1 px pw ph  ; Δ{_t9} · moves{_t9} · makes String
            ret call dup n  ; Δ{} · makes String
            ret call firstTaken os ns all  ; Δ{} · makes String
            ret call open cwd sel marked prog hidden rows raw  ; Δ{}
            ret call reloop cwd _t6 "" "" hidden rows  ; Δ{}
            ret if _t11 then
            ret if _t11 then
            ret if _t11 then
            ret if _t11 then
            ret if _t11 then
            ret if _t18 then
            ret if _t2 then
            ret if _t20 then
            ret if _t21 then
            ret if _t24 then
            ret if _t3 then
            ret if _t5 then
            ret if _t8 then
          _ ->
          drop _t0 : String
          drop _t0 : String
          drop _t0 : String
          drop _t0 : String
          drop _t11 : String
          drop _t11 : String
          drop _t13 : String
          drop _t14 : String
          drop _t16 : String
          drop _t17 : String
          drop _t18 : String
          drop _t2 : String
          drop _t3 : String
          drop _t3 : String
          drop _t3 : String
          drop _t3 : String
          drop _t3 : String
          drop _t4 : String
          drop _t4 : String
          drop _t4 : String
          drop _t4 : String
          drop _t4 : String
          drop _t5 : String
          drop _t5 : String
          drop _t5 : String
          drop _t5 : String
          drop _t5 : String
          drop _t5 : String
          drop _t5 : String
          drop _t5 : String
          drop _t6 : String
          drop _t6 : String
          drop _t6 : String
          drop _t6 : String
          drop _t6 : String
          drop _t6 : String
          drop _t6 : String
          drop _t6 : String
          drop _t6 : String
          drop _t7 : String
          drop _t7 : String
          drop _t7 : String
          drop _t7 : String
          drop _t7 : String
          drop _t7 : String
          drop _t8 : String
          drop _t8 : String
          drop _t8 : String
          drop _t8 : String
          drop _t8 : String
          drop a : String
          drop a : String
          drop acc : String
          drop ln : String
          drop ln : String
          drop lns : List$String
          drop news
          drop news
          drop news : List$String
          drop news : List$String
          drop o : String
          drop o : String
          drop os : List$String
          drop os : List$String
          drop rcs : List$Int
          drop rcs : List$Int
          drop rcs : List$Int
          drop ty : String
          drop ty : String
          drop tys
          drop tys
          drop tys
          drop tys
          drop y : String
          drop y : String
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
          let _d1000000 = call fileColor lsc _t8  ; Δ{_t8} · makes String
          let _d1000000 = call fileIcon icfg _t8  ; Δ{_t8} · makes String
          let _d1000000 = call fileIconColor icfg _t8  ; Δ{_t8} · makes String
          let _d1000000 = call searchKey cwd sel marked prog hidden rows cols raw osel acc _t7  ; Δ{_t7}
          let _d1000000 = call searchLoop cwd sel marked prog hidden rows cols raw osel _t16  ; Δ{_t16}
          let _d1000001 = call doUserCmd cwd sel marked prog hidden rows cols raw _t18  ; Δ{_t18}
          let _d1000001 = call searchLoop cwd sel marked prog hidden rows cols raw osel _t17  ; Δ{_t17}
          let _d1000002 = call dup a  ; Δ{a} · makes String
          let _t0 = call /=$String o n  ; Δ{}
          let _t0 = call fallbackTy y  ; Δ{y ys} · makes String
          let _t0 = call fallbackTy y  ; Δ{y ys} · makes String
          let _t0 = call fallbackTy y  ; Δ{} · makes String
          let _t0 = call fallbackTy y  ; Δ{} · makes String
          let _t0 = rtcall axion_str_cmp o n  ; Δ{}
          let _t1 = == _t0 0  ; Δ{}
          let _t1 = call rowFor lsc icfg y _t0 row sel marked prog cwd listW prev  ; Δ{_t0 y ys} · makes String
          let _t1 = call rowFor lsc icfg y _t0 row sel marked prog cwd listW prev  ; Δ{_t0 y ys} · makes String
          let _t1 = call rowFor lsc icfg y _t0 row sel marked prog cwd listW prev  ; Δ{_t0} · makes String
          let _t1 = call rowFor lsc icfg y _t0 row sel marked prog cwd listW prev  ; Δ{_t0} · makes String
          let _t10 = call clampSel sel _t9  ; Δ{}
          let _t10 = call dirPrevRow lsc icfg pw ln  ; Δ{_t9 ln lns} · makes String
          let _t10 = call dirPrevRow lsc icfg pw ln  ; Δ{_t9} · makes String
          let _t11 = call csi "m"  ; Δ{_t10 _t9 lns} · makes String
          let _t11 = call csi "m"  ; Δ{_t10 _t9} · makes String
          let _t11 = call stPermExec  ; Δ{} · makes String
          let _t11 = rtcall axion_str_at 0 k  ; Δ{}
          let _t12 = + r 1  ; Δ{_t10 _t11 _t9 lns}
          let _t12 = + r 1  ; Δ{_t10 _t11 _t9}
          let _t12 = call stPermSep  ; Δ{} · makes String
          let _t13 = call catOf ext  ; Δ{} · makes String
          let _t13 = call dirPrevGoParts lsc icfg lns _t12 px pw 0 maxRow off  ; Δ{_t10 _t11 _t9} · makes List$String
          let _t13 = call dirPrevGoParts$own2 lsc icfg lns _t12 px pw 0 maxRow off  ; Δ{_t10 _t11 _t9 lns} · moves{lns} · makes List$String
          let _t13 = call dup acc  ; Δ{} · makes String
          let _t13 = call prevChar acc cur  ; Δ{}
          let _t14 = call countLines raw  ; Δ{}
          let _t14 = call cutRange acc _t13 cur  ; Δ{} · makes String
          let _t14 = con Cons _t11 _t13  ; Δ{_t10 _t11 _t13 _t9} · moves{_t11 _t13} · makes List$String
          let _t14 = con Cons _t11 _t13  ; Δ{_t10 _t11 _t13 _t9} · moves{_t11 _t13} · makes List$String
          let _t14 = rtcall axion_str_at 0 k  ; Δ{}
          let _t14 = rtcall axion_str_at 0 key  ; Δ{}
          let _t14 = rtcall axion_str_len acc  ; Δ{_t13}
          let _t14 = rtcall axion_strcat _t13 "/*"  ; Δ{_t13} · makes String
          let _t15 = - _t14 1  ; Δ{}
          let _t15 = call nextChar acc cur  ; Δ{}
          let _t15 = call prevChar acc cur  ; Δ{_t14}
          let _t15 = con Cons _t10 _t14  ; Δ{_t10 _t14 _t9} · moves{_t10 _t14} · makes List$String
          let _t15 = con Cons _t10 _t14  ; Δ{_t10 _t14 _t9} · moves{_t10 _t14} · makes List$String
          let _t15 = rtcall axion_str_cmp _t14 m  ; Δ{_t14}
          let _t15 = rtcall axion_str_len b2  ; Δ{}
          let _t16 = == _t15 1  ; Δ{}
          let _t16 = call countLines raw  ; Δ{}
          let _t16 = call cutRange acc cur _t15  ; Δ{} · makes String
          let _t16 = call dropLast acc  ; Δ{} · makes String
          let _t16 = rtcall axion_str_at 0 k  ; Δ{}
          let _t16 = rtcall axion_str_len key  ; Δ{}
          let _t17 = - _t16 1  ; Δ{}
          let _t17 = == _t16 1  ; Δ{}
          let _t17 = call clampSel _t15 _t16  ; Δ{}
          let _t17 = call dup acc  ; Δ{} · makes String
          let _t17 = rtcall axion_strcat acc k  ; Δ{} · makes String
          let _t18 = rtcall axion_str_cmp key "l"  ; Δ{}
          let _t18 = rtcall axion_substr 1 _t17 key  ; Δ{} · makes String
          let _t19 = == _t18 0  ; Δ{}
          let _t19 = call hasPrefix "cd " key  ; Δ{}
          let _t2 = con Nil  ; Δ{_t1 ys} · makes List$String
          let _t2 = con Nil  ; Δ{_t1 ys} · makes List$String
          let _t2 = con Nil  ; Δ{_t1} · makes List$String
          let _t2 = con Nil  ; Δ{_t1} · makes List$String
          let _t20 = if _t16 then
          let _t3 = + r off  ; Δ{ln lns}
          let _t3 = + r off  ; Δ{}
          let _t3 = + row 1  ; Δ{_t1 _t2 ys}
          let _t3 = + row 1  ; Δ{_t1 _t2 ys}
          let _t3 = + row 1  ; Δ{_t1 _t2}
          let _t3 = + row 1  ; Δ{_t1 _t2}
          let _t3 = call editorCmd 0  ; Δ{} · makes String
          let _t3 = call resetSeq  ; Δ{} · makes String
          let _t3 = call selPathOf cwd raw sel  ; Δ{} · makes String
          let _t3 = call shQuote cwd  ; Δ{} · makes String
          let _t3 = call userCmdTty cwd raw sel cmd  ; Δ{} · makes String
          let _t4 = call buildConfig 0  ; Δ{}
          let _t4 = call drawRowsParts$own2_3 lsc icfg ys _t2 _t3 sel marked prog cwd listW prev  ; Δ{_t1 _t2 ys} · moves{_t2 ys} · makes List$String
          let _t4 = call drawRowsParts$own2_3 lsc icfg ys _t2 _t3 sel marked prog cwd listW prev  ; Δ{_t1 _t2 ys} · moves{_t2 ys} · makes List$String
          let _t4 = call drawRowsParts$own3 lsc icfg ys _t2 _t3 sel marked prog cwd listW prev  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
          let _t4 = call drawRowsParts$own3 lsc icfg ys _t2 _t3 sel marked prog cwd listW prev  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
          let _t4 = call envOr "SHELL" "sh"  ; Δ{_t3} · makes String
          let _t4 = call hasInfix "gzip" m  ; Δ{}
          let _t4 = call hoverStop 0  ; Δ{}
          let _t4 = call imageDelayMs  ; Δ{}
          let _t4 = call isArchiveMime mime  ; Δ{}
          let _t4 = call selPathOf cwd raw sel  ; Δ{_t3} · makes String
          let _t4 = call shQuote _t3  ; Δ{_t3} · makes String
          let _t4 = if _t0 then
          let _t4 = putStr _t3  ; Δ{_t3}
          let _t4 = rtcall axion_system _t3  ; Δ{_t3}
          let _t4 = showInt _t3  ; Δ{ln lns} · makes String
          let _t4 = showInt _t3  ; Δ{} · makes String
          let _t5 = call previewRules 0  ; Δ{} · makes String
          let _t5 = call readMainKeyTO _t4  ; Δ{} · makes String
          let _t5 = call rowFor lsc icfg y ty row sel marked prog cwd listW prev  ; Δ{ty tyss y ys} · makes String
          let _t5 = call rowFor lsc icfg y ty row sel marked prog cwd listW prev  ; Δ{ty tyss} · makes String
          let _t5 = call rowFor lsc icfg y ty row sel marked prog cwd listW prev  ; Δ{y ys} · makes String
          let _t5 = call rowFor lsc icfg y ty row sel marked prog cwd listW prev  ; Δ{} · makes String
          let _t5 = call selPathOf cwd raw sel  ; Δ{_t2} · makes String
          let _t5 = call selPathOf cwd raw sel  ; Δ{_t2} · makes String
          let _t5 = call shQuote _t4  ; Δ{_t3 _t4} · makes String
          let _t5 = if _t1 then
          let _t5 = rtcall axion_strcat " && " _t4  ; Δ{_t3 _t4} · makes String
          let _t5 = rtcall axion_strcat "stat -- " _t4  ; Δ{_t4} · makes String
          let _t5 = showInt px  ; Δ{_t4 ln lns} · makes String
          let _t5 = showInt px  ; Δ{_t4} · makes String
          let _t6 = + i 1  ; Δ{}
          let _t6 = + row 1  ; Δ{_t5 tyss ys}
          let _t6 = + row 1  ; Δ{_t5 tyss}
          let _t6 = + row 1  ; Δ{_t5 ys}
          let _t6 = + row 1  ; Δ{_t5}
          let _t6 = call infoMime _t2  ; Δ{_t2 _t5} · makes String
          let _t6 = call infoMime _t2  ; Δ{_t2 _t5} · makes String
          let _t6 = call selPathOf cwd raw sel  ; Δ{_t5} · makes String
          let _t6 = rtcall axion_run _t5  ; Δ{_t5} · makes String
          let _t6 = rtcall axion_strcat " " _t5  ; Δ{_t3 _t5} · makes String
          let _t6 = rtcall axion_strcat _t3 _t5  ; Δ{_t3 _t5} · makes String
          let _t6 = rtcall axion_strcat _t5 "H"  ; Δ{_t4 _t5 ln lns} · makes String
          let _t6 = rtcall axion_strcat _t5 "H"  ; Δ{_t4 _t5} · makes String
          let _t7 = == c 115  ; Δ{}
          let _t7 = call actionKey a  ; Δ{a} · makes String
          let _t7 = call bulkStashNext os ns tag _t6  ; Δ{} · makes List$Int
          let _t7 = call drawRowsParts lsc icfg ys tyss _t6 sel marked prog cwd listW prev  ; Δ{_t5} · makes List$String
          let _t7 = call drawRowsParts$own2 lsc icfg ys tyss _t6 sel marked prog cwd listW prev  ; Δ{_t5 ys} · moves{ys} · makes List$String
          let _t7 = call drawRowsParts$own2_3 lsc icfg ys tyss _t6 sel marked prog cwd listW prev  ; Δ{_t5 tyss ys} · moves{tyss ys} · makes List$String
          let _t7 = call drawRowsParts$own3 lsc icfg ys tyss _t6 sel marked prog cwd listW prev  ; Δ{_t5 tyss} · moves{tyss} · makes List$String
          let _t7 = call hoverSync _t5 _t6  ; Δ{_t2 _t5 _t6}
          let _t7 = call hoverSync _t5 _t6  ; Δ{_t5 _t6}
          let _t7 = call nEntries cwd hidden  ; Δ{}
          let _t7 = call previewRule _t5 _t6 mime  ; Δ{_t5 _t6} · makes String
          let _t7 = putStr _t6  ; Δ{_t6}
          let _t7 = rtcall axion_read_key 0  ; Δ{} · makes String
          let _t7 = rtcall axion_str_at 1 key  ; Δ{}
          let _t7 = rtcall axion_strcat ";" _t6  ; Δ{_t4 _t6 ln lns} · makes String
          let _t7 = rtcall axion_strcat ";" _t6  ; Δ{_t4 _t6} · makes String
          let _t7 = rtcall axion_strcat "cd " _t6  ; Δ{_t6} · makes String
          let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t3 _t6} · makes String
          let _t8 = call docExts  ; Δ{} · makes List$String
          let _t8 = call docExts  ; Δ{} · makes List$String
          let _t8 = call docExts  ; Δ{} · makes List$String
          let _t8 = call extOf raw  ; Δ{} · makes String
          let _t8 = call extOf raw  ; Δ{} · makes String
          let _t8 = call extOf raw  ; Δ{} · makes String
          let _t8 = call markCount marked  ; Δ{}
          let _t8 = call paneRule _t7  ; Δ{_t7}
          let _t8 = rtcall axion_str_cmp a "open"  ; Δ{}
          let _t8 = rtcall axion_strcat _t4 _t7  ; Δ{_t4 _t7 ln lns} · makes String
          let _t8 = rtcall axion_strcat _t4 _t7  ; Δ{_t4 _t7} · makes String
          let _t8 = rtcall axion_system _t7  ; Δ{_t7}
          let _t8 = rtcall axion_system _t7  ; Δ{_t7}
          let _t9 = + _t7 _t8  ; Δ{}
          let _t9 = == _t8 0  ; Δ{}
          let _t9 = call csi _t8  ; Δ{_t8 ln lns} · makes String
          let _t9 = call csi _t8  ; Δ{_t8} · makes String
          let _t9 = call elemBy$String$own1 e _t8  ; Δ{_t8} · moves{_t8}
          let _t9 = call elemBy$String$own1 e _t8  ; Δ{_t8} · moves{_t8}
          let _t9 = call elemBy$String$own1 e _t8  ; Δ{_t8} · moves{_t8}
          ret ""  ; Δ{}
          ret ""  ; Δ{}
          ret ""  ; Δ{}
          ret "1;31"  ; Δ{}
          ret "38;2;125;207;255"  ; Δ{}
          ret "38;2;247;118;142"  ; Δ{}
          ret "G"  ; Δ{}
          ret "\u{f1c6}"  ; Δ{}
          ret "archive"  ; Δ{}
          ret "copying"  ; Δ{}
          ret "h"  ; Δ{}
          ret "working"  ; Δ{}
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
          ret == _t11 8  ; Δ{}
          ret == _t14 33  ; Δ{}
          ret == _t14 8  ; Δ{}
          ret == _t15 0  ; Δ{}
          ret == _t7 33  ; Δ{}
          ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
          ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
          ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000001  ; Δ{}
          ret _d1000001  ; Δ{}
          ret _d1000002  ; Δ{_d1000002} · moves{_d1000002}
          ret _t11  ; Δ{_t11} · moves{_t11}
          ret _t12  ; Δ{_t12} · moves{_t12}
          ret call actionPick s _t7  ; Δ{_t7} · moves{_t7} · makes String
          ret call cmdGo prompt rows cwd _t13 _t14  ; Δ{_t13} · moves{_t13} · makes String
          ret call cmdGo prompt rows cwd _t14 _t15  ; Δ{_t14} · moves{_t14} · makes String
          ret call cmdGo prompt rows cwd _t16 cur  ; Δ{_t16} · moves{_t16} · makes String
          ret call cmdGo prompt rows cwd _t17 cur  ; Δ{_t17} · moves{_t17} · makes String
          ret call exColor lsc  ; Δ{} · makes String
          ret call exIcon icfg  ; Δ{} · makes String
          ret call loop cwd _t17 marked prog hidden rows cols raw  ; Δ{}
          ret call lscVal icfg "ic.ex"  ; Δ{} · makes String
          ret call not _t8  ; Δ{}
          ret call pixHeader "[pdf] " path mime px pw ph  ; Δ{} · makes String
          ret call reloop cwd _t10 "" "" hidden rows  ; Δ{}
          ret call reloop cwd sel marked prog hidden rows  ; Δ{}
          ret call reloop cwd sel marked prog hidden rows  ; Δ{}
          ret call settleKey cwd sel marked prog hidden rows cols raw poff _t5  ; Δ{_t5} · moves{_t5}
          ret call tabBarGo ps ai 0  ; Δ{} · makes String
          ret case _t4 of
          ret case _t4 of
          ret case _t4 of
          ret case _t4 of
          ret case _t7 of
          ret case _t7 of
          ret case _t7 of
          ret case _t8 of
          ret case _t8 of
          ret case rcs of
          ret case rcs of
          ret case rcs of
          ret case rcs of
          ret case rcs of
          ret case rcs of
          ret con Cons _t1 _t4  ; Δ{_t1 _t4} · moves{_t1 _t4} · makes List$String
          ret con Cons _t1 _t4  ; Δ{_t1 _t4} · moves{_t1 _t4} · makes List$String
          ret con Cons _t1 _t4  ; Δ{_t1 _t4} · moves{_t1 _t4} · makes List$String
          ret con Cons _t1 _t4  ; Δ{_t1 _t4} · moves{_t1 _t4} · makes List$String
          ret con Cons _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes List$String
          ret con Cons _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes List$String
          ret con Cons _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes List$String
          ret con Cons _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes List$String
          ret con Cons _t5 _t7  ; Δ{_t7} · moves{_t7} · makes List$Int
          ret con Cons _t9 _t15  ; Δ{_t15 _t9} · moves{_t15 _t9} · makes List$String
          ret con Cons _t9 _t15  ; Δ{_t15 _t9} · moves{_t15 _t9} · makes List$String
          ret con Nil  ; Δ{} · makes List$Int
          ret con Nil  ; Δ{} · makes List$String
          ret con Nil  ; Δ{} · makes List$String
          ret if _t17 then
          ret if _t19 then
          ret if _t19 then
          ret if _t20 then
          ret if _t4 then
          ret if _t4 then
          ret if _t4 then
          ret if _t7 then
          ret if _t9 then
          ret if _t9 then
          ret if _t9 then
          ret if _t9 then
        Cons _ _ ->
        Cons n ns ->
        Cons n ns ->
        Cons n ns ->
        Cons n ns ->
        Cons n ns ->
        Cons n ns ->
        Cons n ns ->
        Cons n ns ->
        Cons ty tyss ->
        Cons ty tyss ->
        Cons ty tyss ->
        Cons ty tyss ->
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
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t1 : String
        drop _t1 : String
        drop _t10 : String
        drop _t10 : String
        drop _t11 : String
        drop _t11 : String
        drop _t11 : String
        drop _t11 : String
        drop _t11 : String
        drop _t12 : String
        drop _t2 : String
        drop _t2 : String
        drop _t3 : String
        drop _t3 : String
        drop _t3 : String
        drop _t3 : String
        drop _t3 : String
        drop _t3 : String
        drop _t4 : String
        drop _t4 : String
        drop _t4 : String
        drop _t4 : String
        drop _t5 : String
        drop _t5 : String
        drop _t5 : String
        drop _t5 : String
        drop _t5 : String
        drop _t6 : String
        drop _t6 : String
        drop _t6 : String
        drop _t6 : String
        drop _t6 : String
        drop _t7 : String
        drop _t7 : String
        drop _t7 : String
        drop _t7 : String
        drop _t8 : String
        drop _t8 : String
        drop _t8 : String
        drop _t8 : String
        drop _t8 : String
        drop _t9 : String
        drop _t9 : String
        drop _t9 : String
        drop _t9 : String
        drop a : String
        drop acc : String
        drop b2 : String
        drop k : String
        drop k : String
        drop key : String
        drop key : String
        drop ln : String
        drop r : String
        drop r : String
        drop rest : List$String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop y : String
        drop ys : List$String
        drop ys : List$String
        drop ys : List$String
        drop ys : List$String
        drop ys : List$String
        drop ys : List$String
        drop ys : List$String
        drop ys : List$String
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        else
        let _d1000000 = call arrowKey b2  ; Δ{b2 k} · makes String
        let _d1000000 = call cmdEsc prompt rows cwd acc cur _t8  ; Δ{_t8} · makes String
        let _d1000000 = call doUserCmdTty cwd sel marked prog hidden rows raw _t11  ; Δ{_t11}
        let _d1000000 = call dup y  ; Δ{y ys} · makes String
        let _d1000000 = call hasInfix q _t1  ; Δ{_t1 ys}
        let _d1000000 = call hasInfix q _t1  ; Δ{_t1}
        let _d1000000 = call hasInfix q _t2  ; Δ{_t2 ys}
        let _d1000000 = call hasInfix q _t2  ; Δ{_t2}
        let _d1000000 = call kmVal y  ; Δ{y ys} · makes String
        let _d1000000 = call ruleField r 1  ; Δ{r rest} · makes String
        let _d1000000 = call stripSlash y  ; Δ{y ys} · makes String
        let _d1000001 = call dup a  ; Δ{a} · makes String
        let _d1000001 = call thumbCmd spawn path cols rows _t5 _t6  ; Δ{_t5 _t6} · makes String
        let _d1000002 = call gotoDir cwd _t11 sel marked prog hidden rows  ; Δ{_t11}
        let _d1000003 = call runBuiltin cwd sel marked prog hidden rows cols raw _t12  ; Δ{_t12}
        let _t1 = + i 1  ; Δ{ys}
        let _t1 = + i 1  ; Δ{}
        let _t1 = + r 1  ; Δ{ys}
        let _t1 = + r 1  ; Δ{ys}
        let _t1 = + r 1  ; Δ{}
        let _t1 = + r 1  ; Δ{}
        let _t1 = - i 1  ; Δ{ys}
        let _t1 = - i 1  ; Δ{}
        let _t1 = - skip 1  ; Δ{lns}
        let _t1 = - skip 1  ; Δ{}
        let _t1 = call count p ys  ; Δ{}
        let _t1 = call filter$$hoflamcap0 _cap0 _cap1 ys  ; Δ{y ys} · moves{ys} · makes List$String
        let _t1 = call filter$$neStr _cap0 ys  ; Δ{y ys} · moves{ys} · makes List$String
        let _t1 = call filter$$nonEmpty ys  ; Δ{y ys} · moves{ys} · makes List$String
        let _t1 = call stripSlash y  ; Δ{y ys} · makes String
        let _t1 = call stripSlash y  ; Δ{} · makes String
        let _t10 = * acc 10  ; Δ{}
        let _t10 = + i 1  ; Δ{_t9}
        let _t10 = + n 1  ; Δ{}
        let _t10 = - _t9 1  ; Δ{}
        let _t10 = - _t9 2  ; Δ{}
        let _t10 = - _t9 3  ; Δ{}
        let _t10 = == _t9 127  ; Δ{}
        let _t10 = call csi "0m"  ; Δ{_t8 _t9 ys} · makes String
        let _t10 = call csi "0m"  ; Δ{_t8 _t9} · makes String
        let _t10 = call dup acc  ; Δ{} · makes String
        let _t10 = call nEntries cwd hidden  ; Δ{}
        let _t10 = if _t6 then
        let _t10 = rtcall axion_strcat _t8 _t9  ; Δ{_t8 _t9 ys} · makes String
        let _t10 = rtcall axion_strcat _t8 _t9  ; Δ{_t8 _t9} · makes String
        let _t11 = + r 1  ; Δ{_t10 ys}
        let _t11 = + r 1  ; Δ{_t10}
        let _t11 = + vis 1  ; Δ{_t9}
        let _t11 = call clampSel sel _t10  ; Δ{}
        let _t11 = call dup acc  ; Δ{} · makes String
        let _t11 = rtcall axion_str_at i s  ; Δ{}
        let _t11 = rtcall axion_str_cmp b2 "F"  ; Δ{}
        let _t11 = rtcall axion_strcat _t9 _t10  ; Δ{_t10 _t8 _t9 ys} · makes String
        let _t11 = rtcall axion_strcat _t9 _t10  ; Δ{_t10 _t8 _t9} · makes String
        let _t11 = rtcall axion_substr 0 _t10 m  ; Δ{} · makes String
        let _t11 = rtcall axion_substr 2 _t10 key  ; Δ{} · makes String
        let _t11 = rtcall axion_substr 3 _t10 item  ; Δ{} · makes String
        let _t12 = - _t11 48  ; Δ{}
        let _t12 = == _t11 0  ; Δ{}
        let _t12 = call actionKey item  ; Δ{} · makes String
        let _t12 = call clipGoParts s _t10 n _t11 w  ; Δ{_t9} · makes List$String
        let _t12 = call drawLinesParts ys _t11 px pw maxRow off  ; Δ{_t10} · makes List$String
        let _t12 = call drawLinesParts$own0 ys _t11 px pw maxRow off  ; Δ{_t10 ys} · moves{ys} · makes List$String
        let _t12 = call hasPrefix _t11 mime  ; Δ{_t11}
        let _t12 = if _t10 then
        let _t12 = rtcall axion_str_at 0 k  ; Δ{}
        let _t12 = rtcall axion_str_cmp key "G"  ; Δ{}
        let _t12 = rtcall axion_str_len acc  ; Δ{_t11}
        let _t12 = rtcall axion_str_len key  ; Δ{}
        let _t12 = rtcall axion_strcat _t8 _t11  ; Δ{_t11 _t8 ys} · makes String
        let _t12 = rtcall axion_strcat _t8 _t11  ; Δ{_t11 _t8} · makes String
        let _t13 = + _t10 _t12  ; Δ{}
        let _t13 = + r 1  ; Δ{_t12 ys}
        let _t13 = + r 1  ; Δ{_t12}
        let _t13 = == _t12 0  ; Δ{}
        let _t13 = == _t12 127  ; Δ{}
        let _t13 = > _t12 1  ; Δ{}
        let _t13 = rtcall axion_str_cmp n "3"  ; Δ{}
        let _t14 = == _t13 0  ; Δ{}
        let _t14 = call drawLinesAnsiParts ys _t13 px pw maxRow off  ; Δ{_t12} · makes List$String
        let _t14 = call drawLinesAnsiParts$own0 ys _t13 px pw maxRow off  ; Δ{_t12 ys} · moves{ys} · makes List$String
        let _t15 = if _t13 then
        let _t15 = if _t13 then
        let _t16 = rtcall axion_str_cmp m mime  ; Δ{}
        let _t2 = + r off  ; Δ{y ys}
        let _t2 = + r off  ; Δ{y ys}
        let _t2 = + r off  ; Δ{}
        let _t2 = + r off  ; Δ{}
        let _t2 = > r maxRow  ; Δ{ln lns}
        let _t2 = > r maxRow  ; Δ{}
        let _t2 = call keepNonEmpty ys  ; Δ{y ys} · moves{ys} · makes List$String
        let _t2 = call stripSlash y  ; Δ{y ys} · makes String
        let _t2 = call stripSlash y  ; Δ{} · makes String
        let _t3 = + i 1  ; Δ{ys}
        let _t3 = + i 1  ; Δ{ys}
        let _t3 = + i 1  ; Δ{}
        let _t3 = + i 1  ; Δ{}
        let _t3 = call hasInfix "rar" m  ; Δ{}
        let _t3 = call hasPrefix "application/pdf" mime  ; Δ{}
        let _t3 = call runPaste cwd paths "trash"  ; Δ{}
        let _t3 = showInt _t2  ; Δ{y ys} · makes String
        let _t3 = showInt _t2  ; Δ{y ys} · makes String
        let _t3 = showInt _t2  ; Δ{} · makes String
        let _t3 = showInt _t2  ; Δ{} · makes String
        let _t4 = call confirmDefYes prompt rows  ; Δ{}
        let _t4 = call hasImgTool 0  ; Δ{}
        let _t4 = call okOrErr _t3 "trash failed" rows  ; Δ{}
        let _t4 = showInt px  ; Δ{_t3 y ys} · makes String
        let _t4 = showInt px  ; Δ{_t3 y ys} · makes String
        let _t4 = showInt px  ; Δ{_t3} · makes String
        let _t4 = showInt px  ; Δ{_t3} · makes String
        let _t5 = call stPermWrite  ; Δ{} · makes String
        let _t5 = call thumbPath "png"  ; Δ{} · makes String
        let _t5 = con Cons y ds  ; Δ{y ys} · moves{y} · makes List$String
        let _t5 = rtcall axion_str_at 0 key  ; Δ{}
        let _t5 = rtcall axion_strcat _t4 "H"  ; Δ{_t3 _t4 y ys} · makes String
        let _t5 = rtcall axion_strcat _t4 "H"  ; Δ{_t3 _t4 y ys} · makes String
        let _t5 = rtcall axion_strcat _t4 "H"  ; Δ{_t3 _t4} · makes String
        let _t5 = rtcall axion_strcat _t4 "H"  ; Δ{_t3 _t4} · makes String
        let _t6 = == _t5 33  ; Δ{}
        let _t6 = == c 120  ; Δ{}
        let _t6 = call archiveExts  ; Δ{} · makes List$String
        let _t6 = call archiveExts  ; Δ{} · makes List$String
        let _t6 = call archiveExts  ; Δ{} · makes List$String
        let _t6 = call countLines raw  ; Δ{}
        let _t6 = call hasPrefix "cd " a  ; Δ{a}
        let _t6 = call pdfThumbVar  ; Δ{_t5} · makes String
        let _t6 = con Cons y fs  ; Δ{y ys} · moves{y} · makes List$String
        let _t6 = rtcall axion_str_cmp a "bottom"  ; Δ{}
        let _t6 = rtcall axion_str_cmp b "D"  ; Δ{}
        let _t6 = rtcall axion_str_cmp prog "cp -R"  ; Δ{}
        let _t6 = rtcall axion_str_cmp prog "trash"  ; Δ{}
        let _t6 = rtcall axion_str_cmp ty "x"  ; Δ{}
        let _t6 = rtcall axion_str_cmp ty "x"  ; Δ{}
        let _t6 = rtcall axion_str_cmp ty "x"  ; Δ{}
        let _t6 = rtcall axion_strcat ";" _t5  ; Δ{_t3 _t5 y ys} · makes String
        let _t6 = rtcall axion_strcat ";" _t5  ; Δ{_t3 _t5 y ys} · makes String
        let _t6 = rtcall axion_strcat ";" _t5  ; Δ{_t3 _t5} · makes String
        let _t6 = rtcall axion_strcat ";" _t5  ; Δ{_t3 _t5} · makes String
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = == _t6 0  ; Δ{}
        let _t7 = call clampSel sel _t6  ; Δ{}
        let _t7 = call elemBy$String$own1 e _t6  ; Δ{_t6} · moves{_t6}
        let _t7 = call elemBy$String$own1 e _t6  ; Δ{_t6} · moves{_t6}
        let _t7 = call elemBy$String$own1 e _t6  ; Δ{_t6} · moves{_t6}
        let _t7 = rtcall axion_str_len fav  ; Δ{fav}
        let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t3 _t6 y ys} · makes String
        let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t3 _t6 y ys} · makes String
        let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t3 _t6} · makes String
        let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t3 _t6} · makes String
        let _t8 = + i 1  ; Δ{}
        let _t8 = call csi _t7  ; Δ{_t7 y ys} · makes String
        let _t8 = call csi _t7  ; Δ{_t7 y ys} · makes String
        let _t8 = call csi _t7  ; Δ{_t7} · makes String
        let _t8 = call csi _t7  ; Δ{_t7} · makes String
        let _t8 = call termRows 0  ; Δ{}
        let _t8 = rtcall axion_read_key_timeout 25  ; Δ{} · makes String
        let _t9 = + i 1  ; Δ{}
        let _t9 = call clip y pw  ; Δ{_t8 y ys} · makes String
        let _t9 = call clip y pw  ; Δ{_t8} · makes String
        let _t9 = call clipAnsi y pw  ; Δ{_t8 y ys} · makes String
        let _t9 = call clipAnsi y pw  ; Δ{_t8} · makes String
        let _t9 = call previewImage 0 cwd sel rows raw cols mime  ; Δ{}
        let _t9 = rtcall axion_str_at 0 k  ; Δ{}
        let _t9 = rtcall axion_str_cmp n "8"  ; Δ{}
        let _t9 = rtcall axion_str_len item  ; Δ{}
        let _t9 = rtcall axion_str_len key  ; Δ{}
        let _t9 = rtcall axion_str_len m  ; Δ{}
        let _t9 = rtcall axion_substr i 1 s  ; Δ{} · makes String
        let b2 = rtcall axion_read_key_timeout 25  ; Δ{k} · makes String
        ret "0;36"  ; Δ{}
        ret "38;2;187;154;247"  ; Δ{}
        ret "\u{1b}"  ; Δ{}
        ret "\u{f1c7}"  ; Δ{}
        ret "audio"  ; Δ{}
        ret "exit 4"  ; Δ{}
        ret "g"  ; Δ{}
        ret "l"  ; Δ{}
        ret "linking"  ; Δ{}
        ret + 1 _t1  ; Δ{}
        ret - n 1  ; Δ{}
        ret 0  ; Δ{fav}
        ret 0  ; Δ{ys}
        ret 0  ; Δ{ys}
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
        ret == _t16 0  ; Δ{}
        ret == _t9 0  ; Δ{}
        ret == c 13  ; Δ{}
        ret > _t7 0  ; Δ{fav}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret _d1000000  ; Δ{ys}
        ret _d1000000  ; Δ{ys}
        ret _d1000000  ; Δ{}
        ret _d1000000  ; Δ{}
        ret _d1000000  ; Δ{}
        ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
        ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
        ret _d1000002  ; Δ{}
        ret _d1000003  ; Δ{}
        ret _t5  ; Δ{_t5} · moves{_t5}
        ret best  ; Δ{ys}
        ret best  ; Δ{}
        ret call all p ys  ; Δ{}
        ret call any$$hoflam13 ys  ; Δ{}
        ret call any$$hoflamcap1 _cap0 ys  ; Δ{}
        ret call any$$hoflamcap1$own1 _cap0 ys  ; Δ{ys} · moves{ys}
        ret call clipGoParts s _t8 n vis w  ; Δ{} · makes List$String
        ret call cmdGo prompt rows cwd _t10 0  ; Δ{_t10} · moves{_t10} · makes String
        ret call cmdGo prompt rows cwd _t11 _t12  ; Δ{_t11} · moves{_t11} · makes String
        ret call count p ys  ; Δ{}
        ret call dirPrevGoParts lsc icfg lns r px pw _t1 maxRow off  ; Δ{} · makes List$String
        ret call dirPrevGoParts$own2 lsc icfg lns r px pw _t1 maxRow off  ; Δ{lns} · moves{lns} · makes List$String
        ret call drawLinesAnsiParts ys _t1 px pw maxRow off  ; Δ{} · makes List$String
        ret call drawLinesAnsiParts$own0 ys _t1 px pw maxRow off  ; Δ{ys} · moves{ys} · makes List$String
        ret call drawLinesParts ys _t1 px pw maxRow off  ; Δ{} · makes List$String
        ret call drawLinesParts$own0 ys _t1 px pw maxRow off  ; Δ{ys} · moves{ys} · makes List$String
        ret call dropWhile$$hoflam15 ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call dup y  ; Δ{} · makes String
        ret call dup y  ; Δ{} · makes String
        ret call elemBy$String x ys  ; Δ{}
        ret call elemBy$String$own1 x ys  ; Δ{ys} · moves{ys}
        ret call filter$$hoflamcap0 _cap0 _cap1 ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call filter$$neStr _cap0 ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call filter$$nonEmpty ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call firstDup ys  ; Δ{} · makes String
        ret call firstPrefix ys q  ; Δ{} · makes String
        ret call firstPrefix$own0 ys q  ; Δ{ys} · moves{ys} · makes String
        ret call firstRule rest ext mime  ; Δ{} · makes String
        ret call firstRule$own0 rest ext mime  ; Δ{rest} · moves{rest} · makes String
        ret call hasImgTool 0  ; Δ{}
        ret call indexOfName ys target _t3 dflt  ; Δ{}
        ret call indexOfName$own0 ys target _t3 dflt  ; Δ{ys} · moves{ys}
        ret call keepNonEmpty ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call kmVal y  ; Δ{} · makes String
        ret call laGo ys k  ; Δ{} · makes String
        ret call laGo$own0 ys k  ; Δ{ys} · moves{ys} · makes String
        ret call loop cwd 0 marked prog hidden rows cols raw  ; Δ{}
        ret call loop cwd osel marked prog hidden rows cols raw  ; Δ{}
        ret call lscVal icfg "ic.or"  ; Δ{} · makes String
        ret call matchFrom ys q _t3 lo  ; Δ{}
        ret call matchFrom$own0 ys q _t3 lo  ; Δ{ys} · moves{ys}
        ret call matchIndex ys q _t1 dflt  ; Δ{}
        ret call matchIndex$own0 ys q _t1 dflt  ; Δ{ys} · moves{ys}
        ret call orColor lsc  ; Δ{} · makes String
        ret call orIcon icfg  ; Δ{} · makes String
        ret call pick _t1 ys  ; Δ{} · makes String
        ret call pick$own1 _t1 ys  ; Δ{ys} · moves{ys} · makes String
        ret call pixHeader "[video] " path mime px pw ph  ; Δ{} · makes String
        ret call pixWaitOr cwd sel marked prog hidden rows cols raw poff mime _t9 _t10  ; Δ{}
        ret call rdtPartGo ys _t5 fs  ; Δ{_t5 ys} · moves{_t5 ys} · makes List$String
        ret call rdtPartGo ys ds _t6  ; Δ{_t6 ys} · moves{_t6 ys} · makes List$String
        ret call readIntGo s _t9 _t13  ; Δ{} · makes Maybe$Int
        ret call reloop cwd _t11 "" "" hidden rows  ; Δ{}
        ret call reloop cwd _t7 marked prog hidden _t8  ; Δ{}
        ret call reloop cwd sel marked prog hidden rows  ; Δ{}
        ret call ruleField r 1  ; Δ{} · makes String
        ret call runPaste cwd marked prog  ; Δ{}
        ret call stripSlash y  ; Δ{} · makes String
        ret call trashIfYes cwd sel marked prog hidden rows paths _t4  ; Δ{}
        ret case _t4 of
        ret con Cons _t10 _t12  ; Δ{_t10 _t12} · moves{_t10 _t12} · makes List$String
        ret con Cons _t10 _t12  ; Δ{_t10 _t12} · moves{_t10 _t12} · makes List$String
        ret con Cons _t12 _t14  ; Δ{_t12 _t14} · moves{_t12 _t14} · makes List$String
        ret con Cons _t12 _t14  ; Δ{_t12 _t14} · moves{_t12 _t14} · makes List$String
        ret con Cons _t9 _t12  ; Δ{_t12 _t9} · moves{_t12 _t9} · makes List$String
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$String
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$String
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$String
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$String
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$String
        ret con Nothing  ; Δ{} · makes Maybe$Int
        ret i  ; Δ{ys}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret i  ; Δ{}
        ret if _t10 then
        ret if _t12 then
        ret if _t12 then
        ret if _t12 then
        ret if _t13 then
        ret if _t14 then
        ret if _t15 then
        ret if _t15 then
        ret if _t2 then
        ret if _t2 then
        ret if _t3 then
        ret if _t3 then
        ret if _t4 then
        ret if _t6 then
        ret if _t6 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
        ret if _t7 then
      _ ->
      _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t10 : String
      drop _t10 : String
      drop _t11 : String
      drop _t12 : String
      drop _t13 : String
      drop _t14 : String
      drop _t14 : String
      drop _t15 : String
      drop _t16 : String
      drop _t17 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t5 : String
      drop _t6 : String
      drop _t6 : String
      drop _t6 : String
      drop _t6 : String
      drop _t6 : String
      drop _t7 : String
      drop _t7 : String
      drop _t8 : String
      drop _t9 : String
      drop _t9 : String
      drop a : String
      drop b1 : String
      drop b2 : String
      drop ds : List$String
      drop e : String
      drop k : String
      drop k : String
      drop key : String
      drop m
      drop m
      drop news : List$String
      drop news : List$String
      drop nm : String
      drop nm : String
      drop olds
      drop olds
      drop olds : List$String
      drop olds : List$String
      drop p : String
      drop rcs : List$Int
      drop rcs : List$Int
      drop rcs : List$Int
      drop rs
      drop rs
      drop tys : List$String
      drop tys : List$String
      drop v : String
      drop v : String
      drop win
      drop win
      drop win
      drop win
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
      drop xs : List$String
      drop xs : List$String
      drop xs : List$String
      drop y : String
      drop y : String
      drop y : String
      drop y : String
      drop y : String
      drop y : String
      drop y : String
      drop y : String
      drop z : List$String
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      else
      let $clargcopy0 = call axion_copy_List$String z  ; Δ{y ys} · makes List$String
      let _d1000000 = call arrowKey b2  ; Δ{b2 k} · makes String
      let _d1000000 = call cmdKey prompt rows cwd acc cur _t14  ; Δ{_t14} · makes String
      let _d1000000 = call confirm _t5 rows  ; Δ{_t5}
      let _d1000000 = call dup a  ; Δ{a} · makes String
      let _d1000000 = call hasInfix _t5 _t6  ; Δ{_t5 _t6}
      let _d1000000 = call loop cwd sel marked prog hidden rows _t1 _t3  ; Δ{_t3}
      let _d1000000 = call loop cwd sel marked prog hidden rows _t9 _t10  ; Δ{_t10}
      let _d1000000 = call loopSel cwd child marked prog hidden rows _t2  ; Δ{_t2}
      let _d1000000 = call loopSel cwd child marked prog hidden rows _t9  ; Δ{_t9}
      let _d1000000 = call reloopDispatch cwd sel marked prog hidden rows _t3  ; Δ{_t3}
      let _d1000000 = call reloopIntoDispatch cwd child marked prog hidden rows _t3  ; Δ{_t3}
      let _d1000000 = call thumbCmd spawn path cols rows _t2 _t3  ; Δ{_t2 _t3} · makes String
      let _d1000000 = rtcall axion_rename _t5 _t6  ; Δ{_t5 _t6}
      let _d1000000 = rtcall axion_system _t17  ; Δ{_t17}
      let _d1000001 = call doUserCmd cwd sel marked prog hidden rows cols raw _t7  ; Δ{_t7}
      let _t0 = + i 1  ; Δ{y ys}
      let _t0 = + i 1  ; Δ{}
      let _t0 = == i 0  ; Δ{y ys}
      let _t0 = == i 0  ; Δ{}
      let _t0 = == k ai  ; Δ{p ps}
      let _t0 = == k ai  ; Δ{}
      let _t0 = > r maxRow  ; Δ{y ys}
      let _t0 = > r maxRow  ; Δ{y ys}
      let _t0 = > r maxRow  ; Δ{}
      let _t0 = > r maxRow  ; Δ{}
      let _t0 = > skip 0  ; Δ{ln lns}
      let _t0 = > skip 0  ; Δ{}
      let _t0 = call >=$Int i lo  ; Δ{y ys}
      let _t0 = call >=$Int i lo  ; Δ{}
      let _t0 = call elemBy$String y ys  ; Δ{}
      let _t0 = call eq$String x y  ; Δ{y ys}
      let _t0 = call eq$String x y  ; Δ{}
      let _t0 = call expandDir _cap0 y  ; Δ{y ys} · makes String
      let _t0 = call expandDir _cap0 y  ; Δ{} · makes String
      let _t0 = call hasInfix q y  ; Δ{y ys}
      let _t0 = call hasInfix q y  ; Δ{}
      let _t0 = call hoflam13 y  ; Δ{}
      let _t0 = call hoflam15 y  ; Δ{y ys}
      let _t0 = call hoflamcap0 _cap0 _cap1 y  ; Δ{y ys}
      let _t0 = call hoflamcap1 _cap0 y  ; Δ{y ys}
      let _t0 = call hoflamcap1 _cap0 y  ; Δ{}
      let _t0 = call hoflamcap2 _cap0 y  ; Δ{y ys} · makes String
      let _t0 = call hoflamcap2 _cap0 y  ; Δ{} · makes String
      let _t0 = call kmKey y  ; Δ{y ys} · makes String
      let _t0 = call kmKey y  ; Δ{} · makes String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call neStr _cap0 y  ; Δ{y ys}
      let _t0 = call nonEmpty y  ; Δ{y ys}
      let _t0 = call rdtApp zs ys  ; Δ{z zs} · moves{zs} · makes List$String
      let _t0 = call relName cwd y  ; Δ{y ys} · makes String
      let _t0 = call relName cwd y  ; Δ{} · makes String
      let _t0 = call ruleField r 0  ; Δ{r rest} · makes String
      let _t0 = call ruleField r 0  ; Δ{} · makes String
      let _t0 = call shQuote y  ; Δ{y ys} · makes String
      let _t0 = call shQuote y  ; Δ{} · makes String
      let _t0 = call stripSlash y  ; Δ{y ys} · makes String
      let _t0 = call stripSlash y  ; Δ{y ys} · makes String
      let _t0 = call stripSlash y  ; Δ{} · makes String
      let _t0 = call stripSlash y  ; Δ{} · makes String
      let _t0 = callclo f $clargcopy0 y  ; Δ{$clargcopy0 y ys} · moves{$clargcopy0 y} · makes List$String
      let _t0 = callclo p y  ; Δ{}
      let _t0 = callclo p y  ; Δ{}
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = rtcall axion_str_len y  ; Δ{y ys}
      let _t1 = + k 1  ; Δ{p ps}
      let _t1 = + k 1  ; Δ{}
      let _t1 = < i hi  ; Δ{y ys}
      let _t1 = < i hi  ; Δ{}
      let _t1 = == _t0 0  ; Δ{y ys}
      let _t1 = call hasPrefix q _t0  ; Δ{_t0 y ys}
      let _t1 = call hasPrefix q _t0  ; Δ{_t0}
      let _t1 = call lsCmd cwd hidden  ; Δ{} · makes String
      let _t1 = call map$$expandDir _cap0 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$expandDir$own1 _cap0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$hoflamcap2 _cap0 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflamcap2$own1 _cap0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call qlGoParts ys  ; Δ{_t0} · makes List$String
      let _t1 = call qlGoParts$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call rdtRev ds _t0  ; Δ{_t0} · moves{_t0} · makes List$String
      let _t1 = call relNamesParts cwd ys  ; Δ{_t0} · makes List$String
      let _t1 = call relNamesParts$own1 cwd ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call resetSeq  ; Δ{} · makes String
      let _t1 = call resetSeq  ; Δ{} · makes String
      let _t1 = call resetSeq  ; Δ{} · makes String
      let _t1 = call resetSeq  ; Δ{} · makes String
      let _t1 = call ruleMatches _t0 ext mime  ; Δ{_t0 r rest}
      let _t1 = call ruleMatches _t0 ext mime  ; Δ{_t0}
      let _t1 = call selPathOf cwd raw sel  ; Δ{} · makes String
      let _t1 = call selPathOf cwd raw sel  ; Δ{} · makes String
      let _t1 = call sortFile 0  ; Δ{} · makes String
      let _t1 = call sortFile 0  ; Δ{} · makes String
      let _t1 = call termCols 0  ; Δ{}
      let _t1 = rtcall axion_str_cmp _t0 k  ; Δ{_t0 y ys}
      let _t1 = rtcall axion_str_cmp _t0 k  ; Δ{_t0}
      let _t1 = rtcall axion_str_cmp _t0 target  ; Δ{_t0 ys}
      let _t1 = rtcall axion_str_cmp _t0 target  ; Δ{_t0}
      let _t10 = + i 1  ; Δ{}
      let _t10 = call listRaw _t3  ; Δ{_t3} · makes String
      let _t10 = call shQuote path  ; Δ{_t9} · makes String
      let _t10 = if _t8 then
      let _t10 = rtcall axion_str_at 0 k  ; Δ{}
      let _t10 = rtcall axion_str_cmp key "g"  ; Δ{}
      let _t11 = == _t10 0  ; Δ{}
      let _t11 = == _t10 27  ; Δ{}
      let _t11 = call hoverFile 0  ; Δ{_t10 _t9} · makes String
      let _t11 = rtcall axion_read_key 0  ; Δ{} · makes String
      let _t11 = rtcall axion_read_key 0  ; Δ{} · makes String
      let _t12 = call shQuote _t11  ; Δ{_t10 _t11 _t9} · makes String
      let _t13 = rtcall axion_strcat " > " _t12  ; Δ{_t10 _t12 _t9} · makes String
      let _t14 = rtcall axion_read_key 0  ; Δ{} · makes String
      let _t14 = rtcall axion_strcat _t10 _t13  ; Δ{_t10 _t13 _t9} · makes String
      let _t15 = rtcall axion_strcat " </dev/null >/dev/null 2>&1 & printf '%s\\n%s\\n' \"$!\" " _t14  ; Δ{_t14 _t9} · makes String
      let _t16 = rtcall axion_strcat _t9 _t15  ; Δ{_t15 _t9} · makes String
      let _t17 = rtcall axion_strcat "setsid sh -c " _t16  ; Δ{_t16} · makes String
      let _t2 = - sel mx  ; Δ{}
      let _t2 = == _t1 0  ; Δ{y ys}
      let _t2 = == _t1 0  ; Δ{ys}
      let _t2 = == _t1 0  ; Δ{}
      let _t2 = == _t1 0  ; Δ{}
      let _t2 = == c 10  ; Δ{}
      let _t2 = call >=$Int i n  ; Δ{}
      let _t2 = call >=$Int i n  ; Δ{}
      let _t2 = call countLines raw  ; Δ{}
      let _t2 = call countLines raw  ; Δ{}
      let _t2 = call hasInfix "x-7z" m  ; Δ{}
      let _t2 = call hasPrefix "video/" mime  ; Δ{}
      let _t2 = call hoverStop 0  ; Δ{}
      let _t2 = call listFrame cwd sel marked prog rows raw cols poff  ; Δ{} · makes String
      let _t2 = call lsCmd cwd hidden  ; Δ{} · makes String
      let _t2 = call pathBase p  ; Δ{p ps} · makes String
      let _t2 = call pathBase p  ; Δ{} · makes String
      let _t2 = call selInfo _t1  ; Δ{_t1} · makes String
      let _t2 = call selInfo _t1  ; Δ{_t1} · makes String
      let _t2 = call thumbPath "jpg"  ; Δ{} · makes String
      let _t2 = con Cons " " _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
      let _t2 = con Cons " " _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
      let _t2 = con Cons "\n" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
      let _t2 = con Cons "\n" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
      let _t2 = con Nil  ; Δ{_t1} · makes List$String
      let _t2 = if _t0 then
      let _t2 = if _t0 then
      let _t2 = putStr _t1  ; Δ{_t1}
      let _t2 = putStr _t1  ; Δ{_t1}
      let _t2 = putStr _t1  ; Δ{_t1}
      let _t2 = putStr _t1  ; Δ{_t1}
      let _t2 = rtcall axion_read_file _t1  ; Δ{_t1} · makes String
      let _t2 = rtcall axion_read_file _t1  ; Δ{_t1} · makes String
      let _t2 = rtcall axion_run _t1  ; Δ{_t1} · makes String
      let _t3 = + i 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t3 = + j 1  ; Δ{}
      let _t3 = + j 1  ; Δ{}
      let _t3 = - i 1  ; Δ{}
      let _t3 = - i 1  ; Δ{}
      let _t3 = > _t2 0  ; Δ{}
      let _t3 = > _t2 0  ; Δ{}
      let _t3 = call baseName dest  ; Δ{} · makes String
      let _t3 = call dup rep  ; Δ{} · makes String
      let _t3 = call lineAt cur 1  ; Δ{} · makes String
      let _t3 = call markCount marked  ; Δ{}
      let _t3 = call rdtRev$own0 fs _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
      let _t3 = call render cwd sel marked prog rows raw cols _t2 poff hidden  ; Δ{_t2} · makes String
      let _t3 = call render cwd sel marked prog rows raw cols _t2 poff hidden  ; Δ{_t2} · makes String
      let _t3 = call stPermRead  ; Δ{} · makes String
      let _t3 = call tabSegOne _t0 _t1 _t2  ; Δ{_t2 ps} · makes String
      let _t3 = call tabSegOne _t0 _t1 _t2  ; Δ{_t2} · makes String
      let _t3 = call trim _t2  ; Δ{_t2} · makes String
      let _t3 = call trim _t2  ; Δ{_t2} · makes String
      let _t3 = call videoThumbVar  ; Δ{_t2} · makes String
      let _t3 = call writeCaps 0  ; Δ{}
      let _t3 = if _t1 then
      let _t3 = if _t1 then
      let _t3 = putStr _t2  ; Δ{_t2}
      let _t3 = rtcall axion_run _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_str_at i s  ; Δ{}
      let _t3 = rtcall axion_str_cmp k "\n"  ; Δ{}
      let _t3 = rtcall axion_str_len act  ; Δ{}
      let _t3 = rtcall axion_str_len key  ; Δ{}
      let _t3 = rtcall axion_str_len m  ; Δ{}
      let _t3 = rtcall axion_system "test -t 0 && stty sane 2>/dev/null"  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 2  ; Δ{_t3}
      let _t4 = + k 1  ; Δ{_t3 ps}
      let _t4 = + k 1  ; Δ{_t3}
      let _t4 = + t 1  ; Δ{}
      let _t4 = - _t3 1  ; Δ{}
      let _t4 = - _t3 2  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = - j i  ; Δ{}
      let _t4 = == c 119  ; Δ{}
      let _t4 = > _t3 0  ; Δ{}
      let _t4 = > _t3 2  ; Δ{}
      let _t4 = call audioExts  ; Δ{} · makes List$String
      let _t4 = call audioExts  ; Δ{} · makes List$String
      let _t4 = call audioExts  ; Δ{} · makes List$String
      let _t4 = call countLines raw  ; Δ{}
      let _t4 = call flashInfo "choose an operation for the selection: y copy · m move · s link" rows  ; Δ{}
      let _t4 = call hasPrefix "application/pdf" mime  ; Δ{}
      let _t4 = call rdtIsDir y  ; Δ{y ys}
      let _t4 = call shEscParts s _t3 n  ; Δ{} · makes List$String
      let _t4 = if _t3 then
      let _t4 = if _t3 then
      let _t4 = putStr _t3  ; Δ{_t2 _t3}
      let _t4 = putStr _t3  ; Δ{_t2 _t3}
      let _t4 = rtcall axion_resized 0  ; Δ{}
      let _t4 = rtcall axion_str_at 0 k  ; Δ{}
      let _t4 = rtcall axion_str_at 0 k  ; Δ{}
      let _t4 = rtcall axion_str_at _t3 s  ; Δ{}
      let _t4 = rtcall axion_str_at i s  ; Δ{}
      let _t4 = rtcall axion_str_cmp _t3 path  ; Δ{_t3}
      let _t4 = rtcall axion_str_cmp a "top"  ; Δ{}
      let _t4 = rtcall axion_str_cmp b "C"  ; Δ{}
      let _t4 = rtcall axion_str_cmp n "7"  ; Δ{}
      let _t4 = rtcall axion_str_cmp prog "ln -s"  ; Δ{}
      let _t4 = rtcall axion_str_cmp prog "ln -s"  ; Δ{}
      let _t4 = rtcall axion_str_cmp ty "b"  ; Δ{}
      let _t4 = rtcall axion_str_cmp ty "b"  ; Δ{}
      let _t4 = rtcall axion_str_cmp ty "b"  ; Δ{}
      let _t4 = rtcall axion_str_len b1  ; Δ{b1 k}
      let _t4 = rtcall axion_strcat _t3 "? [y/N] "  ; Δ{_t3} · makes String
      let _t5 = + i 1  ; Δ{}
      let _t5 = + i 1  ; Δ{}
      let _t5 = + i 1  ; Δ{}
      let _t5 = + i 1  ; Δ{}
      let _t5 = - _t4 48  ; Δ{}
      let _t5 = == _t4 0  ; Δ{k}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 0  ; Δ{}
      let _t5 = == _t4 1  ; Δ{}
      let _t5 = call clampSel sel _t4  ; Δ{}
      let _t5 = call elemBy$String$own1 e _t4  ; Δ{_t4} · moves{_t4}
      let _t5 = call elemBy$String$own1 e _t4  ; Δ{_t4} · moves{_t4}
      let _t5 = call elemBy$String$own1 e _t4  ; Δ{_t4} · moves{_t4}
      let _t5 = call hasPrefix "!" a  ; Δ{a}
      let _t5 = call searchPrompt rows acc  ; Δ{} · makes String
      let _t5 = call selPathOf cwd raw sel  ; Δ{} · makes String
      let _t5 = call spGoParts cmd rep _t4  ; Δ{_t3} · makes List$String
      let _t5 = call t2nParts s _t4  ; Δ{} · makes List$String
      let _t5 = call tabBarGoParts ps ai _t4  ; Δ{_t3} · makes List$String
      let _t5 = call tabBarGoParts$own0 ps ai _t4  ; Δ{_t3 ps} · moves{ps} · makes List$String
      let _t5 = call toLower fq  ; Δ{nm} · makes String
      let _t5 = if _t4 then
      let _t5 = rtcall axion_str_at 0 key  ; Δ{fav}
      let _t5 = rtcall axion_str_at _t4 s  ; Δ{}
      let _t5 = rtcall axion_str_len item  ; Δ{}
      let _t5 = rtcall axion_str_len r  ; Δ{}
      let _t5 = rtcall axion_strcat "overwrite " _t4  ; Δ{_t4} · makes String
      let _t5 = rtcall axion_substr 1 _t4 act  ; Δ{} · makes String
      let _t5 = rtcall axion_substr 2 _t4 m  ; Δ{} · makes String
      let _t5 = rtcall axion_substr i 1 s  ; Δ{} · makes String
      let _t5 = rtcall axion_substr i _t4 s  ; Δ{} · makes String
      let _t6 = + i 1  ; Δ{_t5}
      let _t6 = - 9223372036854775807 _t5  ; Δ{}
      let _t6 = - _t5 1  ; Δ{}
      let _t6 = - _t5 t  ; Δ{}
      let _t6 = call </> cwd nm  ; Δ{_t5} · makes String
      let _t6 = call <=$Int _t5 57  ; Δ{fav}
      let _t6 = call clipGoParts s j n vis w  ; Δ{_t5} · makes List$String
      let _t6 = call dup acc  ; Δ{} · makes String
      let _t6 = call dup acc  ; Δ{} · makes String
      let _t6 = call nEntries cwd hidden  ; Δ{}
      let _t6 = call nEntries cwd hidden  ; Δ{}
      let _t6 = call okOrErr _t5 "paste failed" rows  ; Δ{}
      let _t6 = call shQuote path  ; Δ{_t5} · makes String
      let _t6 = call termRows 0  ; Δ{}
      let _t6 = call toLower _t5  ; Δ{_t5} · makes String
      let _t6 = call toLower nm  ; Δ{_t5 nm} · makes String
      let _t6 = putStr _t5  ; Δ{_t5}
      let _t6 = rtcall axion_read_key 0  ; Δ{} · makes String
      let _t6 = rtcall axion_str_at 0 k  ; Δ{}
      let _t6 = rtcall axion_str_at 0 k  ; Δ{}
      let _t6 = rtcall axion_str_at _t5 cmd  ; Δ{}
      let _t6 = rtcall axion_substr i 1 cmd  ; Δ{} · makes String
      let _t6 = rtcall axion_substr i 1 s  ; Δ{} · makes String
      let _t6 = rtcall axion_substr i plen s  ; Δ{} · makes String
      let _t7 = + _t6 1  ; Δ{}
      let _t7 = + _t6 1  ; Δ{}
      let _t7 = + i 1  ; Δ{_t6}
      let _t7 = + i 1  ; Δ{_t6}
      let _t7 = + i 1  ; Δ{}
      let _t7 = - _t6 1  ; Δ{}
      let _t7 = - sel 1  ; Δ{}
      let _t7 = == _t6 27  ; Δ{}
      let _t7 = call >=$Int vis w  ; Δ{}
      let _t7 = call nextChar acc cur  ; Δ{_t6}
      let _t7 = call shEscParts s _t6 n  ; Δ{_t5} · makes List$String
      let _t7 = call substPct _t5 _t6  ; Δ{_t5 _t6} · makes String
      let _t7 = div _t6 10  ; Δ{}
      let _t7 = rtcall axion_str_cmp _t6 ext  ; Δ{_t6}
      let _t7 = rtcall axion_str_cmp _t6 pat  ; Δ{_t6}
      let _t7 = rtcall axion_str_cmp n "4"  ; Δ{}
      let _t7 = rtcall axion_substr 1 _t6 item  ; Δ{} · makes String
      let _t8 = == _t7 0  ; Δ{}
      let _t8 = > acc _t7  ; Δ{}
      let _t8 = call clampSel sel _t7  ; Δ{}
      let _t8 = call clampSel sel _t7  ; Δ{}
      let _t8 = call countLines raw  ; Δ{}
      let _t8 = call hasPrefix "cd " item  ; Δ{}
      let _t8 = call hasSuffix "/*" m  ; Δ{}
      let _t8 = call lines raw  ; Δ{} · makes List$String
      let _t8 = call spGoParts cmd rep _t7  ; Δ{_t6} · makes List$String
      let _t8 = call t2nParts s _t7  ; Δ{_t6} · makes List$String
      let _t8 = if _t4 then
      let _t8 = rtcall axion_str_cmp b2 "H"  ; Δ{}
      let _t8 = rtcall axion_str_len _t3  ; Δ{}
      let _t8 = rtcall axion_strcat "exec " _t7  ; Δ{_t7} · makes String
      let _t9 = + i plen  ; Δ{}
      let _t9 = == _t8 0  ; Δ{}
      let _t9 = == _t8 0  ; Δ{}
      let _t9 = call listRaw _t3  ; Δ{_t3} · makes String
      let _t9 = call searchSel$own0 _t8 acc osel  ; Δ{_t8} · moves{_t8}
      let _t9 = call shQuote _t8  ; Δ{_t8} · makes String
      let _t9 = call termCols 0  ; Δ{_t3}
      let _t9 = call wrapSel _t7 _t8  ; Δ{}
      let b1 = rtcall axion_read_key_timeout 25  ; Δ{k} · makes String
      let b2 = rtcall axion_read_key_timeout 25  ; Δ{k} · makes String
      let j = call escEnd s _t3 n  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret "-S"  ; Δ{}
      ret "1;35"  ; Δ{}
      ret "38;2;255;158;100"  ; Δ{}
      ret "\u{1b}"  ; Δ{}
      ret "\u{f1c8}"  ; Δ{}
      ret "j"  ; Δ{}
      ret "k"  ; Δ{}
      ret "moving"  ; Δ{}
      ret "vi"  ; Δ{}
      ret "video"  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret + _t2 1  ; Δ{}
      ret + c 32  ; Δ{}
      ret + i 1  ; Δ{}
      ret + i 1  ; Δ{}
      ret - n 1  ; Δ{}
      ret -1  ; Δ{}
      ret -1  ; Δ{}
      ret 0  ; Δ{fav}
      ret 0  ; Δ{nm}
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
      ret 1  ; Δ{nm}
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
      ret == _t3 0  ; Δ{}
      ret == _t4 0  ; Δ{}
      ret == _t4 0  ; Δ{}
      ret == _t4 10  ; Δ{}
      ret == _t4 58  ; Δ{}
      ret == _t5 10  ; Δ{}
      ret == _t6 10  ; Δ{}
      ret == _t6 115  ; Δ{}
      ret == _t7 0  ; Δ{}
      ret == _t7 0  ; Δ{}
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
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000001  ; Δ{}
      ret _t3  ; Δ{_t3} · moves{_t3}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret best  ; Δ{}
      ret best  ; Δ{}
      ret c  ; Δ{}
      ret call </> cwd nm  ; Δ{} · makes String
      ret call <=$Int _t3 126  ; Δ{}
      ret call <=$Int _t4 57  ; Δ{}
      ret call clGo s _t3 n  ; Δ{}
      ret call cmdGo prompt rows cwd _t6 0  ; Δ{_t6} · moves{_t6} · makes String
      ret call cmdGo prompt rows cwd _t6 _t7  ; Δ{_t6} · moves{_t6} · makes String
      ret call dblNl s _t7 n  ; Δ{}
      ret call doPasteRun cwd sel marked prog hidden rows  ; Δ{}
      ret call doRunList cwd sel marked prog hidden rows cols raw key  ; Δ{}
      ret call dup nm  ; Δ{} · makes String
      ret call dup s  ; Δ{} · makes String
      ret call endSearch cwd marked prog hidden rows cols raw acc _t9  ; Δ{}
      ret call escFinal s _t3 n  ; Δ{}
      ret call escFinal s _t5 n  ; Δ{}
      ret call findChar c s _t3 n  ; Δ{}
      ret call foldl$String$List$String f _t0 ys  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$String
      ret call hoverKill cur  ; Δ{}
      ret call hoverStart path act cur  ; Δ{}
      ret call infixGo q s _t5 lim  ; Δ{}
      ret call lastIndex c s _t4 i  ; Δ{}
      ret call lastIndex c s _t5 best  ; Δ{}
      ret call lastSlash p _t3  ; Δ{}
      ret call lnColor lsc  ; Δ{} · makes String
      ret call lnIcon icfg  ; Δ{} · makes String
      ret call loop cwd _t9 marked prog hidden rows cols raw  ; Δ{}
      ret call loop cwd msel marked prog hidden rows cols raw  ; Δ{}
      ret call loop cwd sel marked prog hidden rows cols raw  ; Δ{}
      ret call loop cwd sel marked prog hidden rows cols raw  ; Δ{}
      ret call loop cwd sel marked prog hidden rows cols raw  ; Δ{}
      ret call lscEnd s _t3 n  ; Δ{}
      ret call lscScan s pat _t10 n plen  ; Δ{} · makes String
      ret call lscTake s _t9 n  ; Δ{} · makes String
      ret call lscVal icfg "ic.ln"  ; Δ{} · makes String
      ret call matchBefore ys q _t0 hi _t4  ; Δ{}
      ret call matchBefore$own0 ys q _t0 hi _t4  ; Δ{ys} · moves{ys}
      ret call nlScan s _t4  ; Δ{}
      ret call pixHeader "[image] " path mime px pw ph  ; Δ{} · makes String
      ret call pixWaitOr cwd sel marked prog hidden rows cols raw poff mime st 0  ; Δ{}
      ret call pollKey cwd sel marked prog hidden rows cols raw poff  ; Δ{}
      ret call quit cwd  ; Δ{}
      ret call rdtApp _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
      ret call reloop cwd 0 marked prog hidden rows  ; Δ{}
      ret call reloop cwd _t5 marked prog hidden _t6  ; Δ{}
      ret call reloop cwd _t8 marked prog hidden rows  ; Δ{}
      ret call reloop cwd _t8 marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reloop cwd sel marked prog hidden rows  ; Δ{}
      ret call reverseOnto$String ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$String
      ret call tabScan s _t4  ; Δ{}
      ret call trimEnd s _t4  ; Δ{}
      ret call trimStart s _t4  ; Δ{}
      ret call wordEnd s _t3 n  ; Δ{}
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t11 of
      ret case _t11 of
      ret case _t2 of
      ret case _t2 of
      ret case _t2 of
      ret case _t2 of
      ret case _t2 of
      ret case _t3 of
      ret case _t3 of
      ret case _t3 of
      ret case _t4 of
      ret case _t4 of
      ret case _t4 of
      ret case _t6 of
      ret case _t6 of
      ret case _t6 of
      ret case news of
      ret case news of
      ret case news of
      ret case news of
      ret case news of
      ret case news of
      ret case news of
      ret case news of
      ret case rest of
      ret case tys of
      ret case tys of
      ret case tys of
      ret case tys of
      ret con Cons "'\\''" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
      ret con Cons "\n" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
      ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
      ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
      ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
      ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$String
      ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$String
      ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$String
      ret con Cons _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes List$String
      ret con Cons _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes List$String
      ret con Cons _t6 _t8  ; Δ{_t6 _t8} · moves{_t6 _t8} · makes List$String
      ret con Cons _t6 _t8  ; Δ{_t6 _t8} · moves{_t6 _t8} · makes List$String
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$String
      ret con Nil  ; Δ{} · makes List$Int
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
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret d  ; Δ{}
      ret dflt  ; Δ{}
      ret dflt  ; Δ{}
      ret dflt  ; Δ{}
      ret dflt  ; Δ{}
      ret e  ; Δ{e} · moves{e}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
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
      ret if _t10 then
      ret if _t11 then
      ret if _t11 then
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
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t5 then
      ret if _t6 then
      ret if _t7 then
      ret if _t7 then
      ret if _t8 then
      ret if _t8 then
      ret if _t8 then
      ret if _t8 then
      ret if _t9 then
      ret if _t9 then
      ret j  ; Δ{}
      ret j  ; Δ{}
      ret k  ; Δ{k} · moves{k}
      ret rtcall axion_read_key 0  ; Δ{} · makes String
      ret rtcall axion_substr _t4 _t7 r  ; Δ{} · makes String
      ret ys  ; Δ{}
      ret z  ; Δ{}
    Cons ln lns ->
    Cons ln lns ->
    Cons o os ->
    Cons o os ->
    Cons o os ->
    Cons o os ->
    Cons o os ->
    Cons o os ->
    Cons o os ->
    Cons o os ->
    Cons p ps ->
    Cons p ps ->
    Cons p rest ->
    Cons r rest ->
    Cons r rest ->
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
    Just x ->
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
    Nothing ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    drop _t0 : String
    drop _t0 : String
    drop _t0 : String
    drop _t0 : String
    drop _t0 : String
    drop _t0 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t1 : String
    drop _t10 : String
    drop _t10 : String
    drop _t10 : String
    drop _t10 : String
    drop _t10 : String
    drop _t10 : String
    drop _t10 : String
    drop _t11 : String
    drop _t11 : String
    drop _t11 : String
    drop _t11 : String
    drop _t11 : String
    drop _t11 : String
    drop _t11 : String
    drop _t12 : String
    drop _t12 : String
    drop _t12 : String
    drop _t12 : String
    drop _t13 : String
    drop _t13 : String
    drop _t13 : String
    drop _t13 : String
    drop _t13 : String
    drop _t14 : String
    drop _t14 : String
    drop _t14 : String
    drop _t14 : String
    drop _t15 : String
    drop _t15 : String
    drop _t15 : String
    drop _t15 : String
    drop _t16 : String
    drop _t16 : String
    drop _t16 : String
    drop _t16 : String
    drop _t17 : String
    drop _t17 : String
    drop _t17 : String
    drop _t17 : String
    drop _t18 : String
    drop _t18 : String
    drop _t19 : String
    drop _t19 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t2 : String
    drop _t20 : String
    drop _t20 : String
    drop _t21 : String
    drop _t21 : String
    drop _t22 : String
    drop _t23 : String
    drop _t23 : String
    drop _t24 : String
    drop _t26 : String
    drop _t27 : String
    drop _t28 : String
    drop _t29 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t30 : String
    drop _t31 : String
    drop _t32 : String
    drop _t33 : String
    drop _t34 : String
    drop _t35 : String
    drop _t36 : String
    drop _t37 : String
    drop _t38 : String
    drop _t39 : String
    drop _t4 : List$String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t40 : String
    drop _t41 : String
    drop _t42 : String
    drop _t43 : String
    drop _t5 : List$String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t5 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t6 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t7 : String
    drop _t8 : String
    drop _t8 : String
    drop _t8 : String
    drop _t8 : String
    drop _t8 : String
    drop _t8 : String
    drop _t8 : String
    drop _t9 : String
    drop _t9 : String
    drop _t9 : String
    drop _t9 : String
    drop _t9 : String
    drop _t9 : String
    drop a : String
    drop acc : String
    drop b1 : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop c : String
    drop cc : String
    drop cc : String
    drop cc : String
    drop cc : String
    drop comp : String
    drop cur : String
    drop cur : String
    drop cur : String
    drop cur : String
    drop d : String
    drop e : String
    drop e : String
    drop edited : List$String
    drop edited : List$String
    drop fav : String
    drop fav : String
    drop ic : String
    drop ic : String
    drop k : String
    drop kc : String
    drop key : String
    drop key : String
    drop key : String
    drop key : String
    drop km : String
    drop km : String
    drop l : String
    drop l : String
    drop label : String
    drop label : String
    drop mc : String
    drop mc : String
    drop mc : String
    drop mc : String
    drop news : List$String
    drop news : List$String
    drop nm : String
    drop nm : String
    drop nm : String
    drop olds : List$String
    drop olds : List$String
    drop olds : List$String
    drop olds : List$String
    drop p : String
    drop p : String
    drop s : String
    drop s : String
    drop tb : String
    drop tb : String
    drop ty : String
    drop ty : String
    drop v : String
    drop xs : List$String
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
    let _d1000000 = call bulkClash olds news _t13  ; Δ{_t13} · makes String
    let _d1000000 = call bulkGo olds news _t2  ; Δ{_t2} · makes String
    let _d1000000 = call bulkGo$own0 olds news _t2  ; Δ{_t2} · makes String
    let _d1000000 = call bulkGo$own0_1 olds news _t2  ; Δ{_t2} · makes String
    let _d1000000 = call bulkGo$own1 olds news _t2  ; Δ{_t2} · makes String
    let _d1000000 = call bulkRun cwd marked _t2  ; Δ{_t2} · makes String
    let _d1000000 = call bulkTakenMsg _t7  ; Δ{_t7} · makes String
    let _d1000000 = call cmdCsi prompt rows cwd acc cur _t4  ; Δ{_t4} · makes String
    let _d1000000 = call csi _t2  ; Δ{_t2} · makes String
    let _d1000000 = call doUserCmdTty cwd sel marked prog hidden rows raw _t3  ; Δ{_t3}
    let _d1000000 = call drawPreview _t0 _t1 _t2 mx mime poff hidden  ; Δ{_t0} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup c  ; Δ{c} · makes String
    let _d1000000 = call dup cc  ; Δ{cc} · makes String
    let _d1000000 = call dup cc  ; Δ{cc} · makes String
    let _d1000000 = call elemBy$String$own1 e _t3  ; Δ{_t3 e} · moves{_t3}
    let _d1000000 = call firstRule$own0 _t2 _t4 mime  ; Δ{_t2 _t4} · moves{_t2} · makes String
    let _d1000000 = call flashFail _t3 rows  ; Δ{_t3}
    let _d1000000 = call frameInfoWin _t4 _t10 _t11  ; Δ{_t11 _t4} · makes String
    let _d1000000 = call gotoTo cwd sel marked prog hidden rows _t2  ; Δ{_t2}
    let _d1000000 = call gotoTo cwd sel marked prog hidden rows _t3  ; Δ{_t3}
    let _d1000000 = call hoverKill cur  ; Δ{cur}
    let _d1000000 = call hoverKill cur  ; Δ{cur}
    let _d1000000 = call paint _t1 "▌"  ; Δ{_t1} · makes String
    let _d1000000 = call paint _t1 cell  ; Δ{_t1} · makes String
    let _d1000000 = call paint _t2 _t3  ; Δ{_t2 _t3} · makes String
    let _d1000000 = call paint _t2 _t3  ; Δ{_t2 _t3} · makes String
    let _d1000000 = call paint _t2 _t3  ; Δ{_t2 _t3} · makes String
    let _d1000000 = call paint _t2 _t3  ; Δ{_t2 _t3} · makes String
    let _d1000000 = call paint _t3 _t4  ; Δ{_t3 _t4} · makes String
    let _d1000000 = call reloop _t1 0 marked prog hidden rows  ; Δ{_t1}
    let _d1000000 = call reloop _t2 0 marked prog hidden rows  ; Δ{_t2}
    let _d1000000 = call reloop fav 0 marked prog hidden rows  ; Δ{fav}
    let _d1000000 = call runItem cwd sel marked prog hidden rows cols raw _t4  ; Δ{_t4}
    let _d1000000 = call seqNext km acc _t1  ; Δ{_t1} · makes String
    let _d1000000 = call seqResolve km _t3  ; Δ{_t3 km} · makes String
    let _d1000000 = call sizedCell _t2 _t3 prev  ; Δ{_t2} · makes String
    let _d1000000 = call stepCanon cwd sel marked prog hidden rows cols raw poff _t2  ; Δ{_t2}
    let _d1000000 = call toLower _t5  ; Δ{_t5} · makes String
    let _d1000000 = call trim _t9  ; Δ{_t9} · makes String
    let _d1000000 = call warmLoop _t3 _t4  ; Δ{_t3 _t4} · makes String
    let _d1000000 = call windowLines _t4 start mx  ; Δ{_t4} · makes List$String
    let _d1000000 = rtcall axion_mkdir_p _t3  ; Δ{_t3}
    let _d1000000 = rtcall axion_strcat " " _t2  ; Δ{_t2} · makes String
    let _d1000000 = rtcall axion_strcat " [" _t10  ; Δ{_t10} · makes String
    let _d1000000 = rtcall axion_strcat "( " _t1  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat "7;" c  ; Δ{c} · makes String
    let _d1000000 = rtcall axion_strcat "src=" _t15  ; Δ{_t15} · makes String
    let _d1000000 = rtcall axion_strcat "src=" _t6  ; Δ{_t6} · makes String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t3 _t8  ; Δ{_t3 _t8} · makes String
    let _d1000000 = rtcall axion_strcat _t4 _t11  ; Δ{_t11 _t4} · makes String
    let _d1000000 = rtcall axion_strcat a _t0  ; Δ{_t0} · makes String
    let _d1000000 = rtcall axion_strcat m _t3  ; Δ{_t3} · makes String
    let _d1000000 = rtcall axion_strcat new _t2  ; Δ{_t2} · makes String
    let _d1000000 = rtcall axion_substr 0 n _t1  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_system _t1  ; Δ{_t1}
    let _d1000000 = rtcall axion_system _t10  ; Δ{_t10}
    let _d1000000 = rtcall axion_system _t11  ; Δ{_t11}
    let _d1000000 = rtcall axion_system _t2  ; Δ{_t2}
    let _d1000000 = rtcall axion_system _t3  ; Δ{_t3}
    let _d1000000 = rtcall axion_system _t5  ; Δ{_t5}
    let _d1000000 = rtcall axion_write_file _t3 ""  ; Δ{_t3}
    let _d1000001 = call /=$String _t3 path  ; Δ{_t3 cur}
    let _d1000001 = call buildInfo "" "" "" "" _t12  ; Δ{_t12} · makes String
    let _d1000001 = call lscVal icfg _t5  ; Δ{_t5} · makes String
    let _d1000001 = call prevIconRow icfg ty nm _t4 _t6  ; Δ{_t4 _t6 nm ty} · makes String
    let _d1000001 = call warmLoop _t5 _t8  ; Δ{_t5 _t8} · makes String
    let _d1000001 = rtcall axion_strcat " " label  ; Δ{label} · makes String
    let _d1000001 = rtcall axion_strcat "src=" _t24  ; Δ{_t24} · makes String
    let _d1000001 = rtcall axion_strcat "v=" _t43  ; Δ{_t43} · makes String
    let _d1000001 = rtcall axion_strcat _t4 _t7  ; Δ{_t4 _t7} · makes String
    let _d1000001 = rtcall axion_system _t19  ; Δ{_t19}
    let _d1000001 = rtcall axion_system _t4  ; Δ{_t4}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = call dup key  ; Δ{} · makes String
    let _rcl2000001 = call step cwd sel marked prog hidden rows cols raw key  ; Δ{}
    let _t0 = + lw 1  ; Δ{}
    let _t0 = call markCount paths  ; Δ{}
    let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
    let _t0 = rtcall axion_str_len ic  ; Δ{ic}
    let _t0 = rtcall axion_strcat "/" b  ; Δ{} · makes String
    let _t1 = * rel 4  ; Δ{}
    let _t1 = + i 1  ; Δ{}
    let _t1 = + i 1  ; Δ{}
    let _t1 = + j 1  ; Δ{}
    let _t1 = + k 1  ; Δ{}
    let _t1 = + k 1  ; Δ{}
    let _t1 = - i 1  ; Δ{}
    let _t1 = - i 1  ; Δ{}
    let _t1 = - i 1  ; Δ{}
    let _t1 = - j 1  ; Δ{}
    let _t1 = < i 0  ; Δ{}
    let _t1 = < i 0  ; Δ{}
    let _t1 = < sel mx  ; Δ{}
    let _t1 = == c 9  ; Δ{}
    let _t1 = call <=$Int c 90  ; Δ{}
    let _t1 = call barSgr prog  ; Δ{} · makes String
    let _t1 = call baseName path  ; Δ{} · makes String
    let _t1 = call captureMetaCmd cwd start winNames  ; Δ{} · makes String
    let _t1 = call classifyBody cwd hidden  ; Δ{} · makes String
    let _t1 = call contByte s i  ; Δ{}
    let _t1 = call cursorSgr col  ; Δ{} · makes String
    let _t1 = call dup acc  ; Δ{} · makes String
    let _t1 = call dup dest  ; Δ{} · makes String
    let _t1 = call errDetail 0  ; Δ{} · makes String
    let _t1 = call findChar 10 s i n  ; Δ{}
    let _t1 = call grow " " n  ; Δ{} · makes String
    let _t1 = call hasInfix "tar" m  ; Δ{}
    let _t1 = call hasPrefix "." nm  ; Δ{nm}
    let _t1 = call hasPrefix "image/" mime  ; Δ{}
    let _t1 = call hasPrefix "video/" mime  ; Δ{}
    let _t1 = call lines m  ; Δ{} · makes List$String
    let _t1 = call paneX cols  ; Δ{_t0}
    let _t1 = call previewOn cols  ; Δ{}
    let _t1 = call previewOn cols  ; Δ{}
    let _t1 = call selPathOf cwd raw i  ; Δ{} · makes String
    let _t1 = call stPermType  ; Δ{} · makes String
    let _t1 = call workMsg "trash" _t0 rows  ; Δ{} · makes String
    let _t1 = rtcall axion_read_key 0  ; Δ{} · makes String
    let _t1 = rtcall axion_rename t n  ; Δ{}
    let _t1 = rtcall axion_str_at i p  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at j s  ; Δ{}
    let _t1 = rtcall axion_str_cmp k "\r"  ; Δ{}
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t1 = rtcall axion_str_len cur  ; Δ{}
    let _t1 = rtcall axion_str_len item  ; Δ{}
    let _t1 = rtcall axion_str_len q  ; Δ{}
    let _t1 = rtcall axion_str_len s  ; Δ{}
    let _t1 = rtcall axion_strcat job " ) </dev/null >/dev/null 2>&1 & exit 3"  ; Δ{} · makes String
    let _t1 = showInt fails  ; Δ{} · makes String
    let _t1 = showInt n  ; Δ{} · makes String
    let _t1 = showInt r  ; Δ{} · makes String
    let _t10 = - sel _t9  ; Δ{_t4}
    let _t10 = call colorCell _t8 i sel _t9  ; Δ{_t4 _t8 _t9} · makes String
    let _t10 = call selPathOf cwd raw sel  ; Δ{} · makes String
    let _t10 = call sepGoParts col _t9 mx  ; Δ{_t8} · makes List$String
    let _t10 = call shQuote path  ; Δ{_t9} · makes String
    let _t10 = call sixelKey _t8 _t9  ; Δ{_t7} · makes String
    let _t10 = con Cons " names for " _t9  ; Δ{_t4 _t9} · moves{_t9} · makes List$String
    let _t10 = rtcall axion_strcat "; then src=\"$th\"; " _t9  ; Δ{_t3 _t4 _t9} · makes String
    let _t10 = rtcall axion_strcat "d=" _t9  ; Δ{_t9} · makes String
    let _t10 = rtcall axion_strcat _t4 _t9  ; Δ{_t4 _t9} · makes String
    let _t11 = call pixCmd spawn _t10 cols rows mime  ; Δ{_t10} · makes String
    let _t11 = call shQuote cwd  ; Δ{} · makes String
    let _t11 = call sixelFresh  ; Δ{_t10 _t7} · makes String
    let _t11 = call tabBarNow 0  ; Δ{_t4} · makes String
    let _t11 = con Cons _t4 _t10  ; Δ{_t10 _t4} · moves{_t10 _t4} · makes List$String
    let _t11 = rtcall axion_strcat _t10 "\n"  ; Δ{_t10 _t4} · makes String
    let _t11 = rtcall axion_strcat _t4 _t10  ; Δ{_t10 _t3 _t4} · makes String
    let _t11 = showInt ph  ; Δ{_t10 _t9} · makes String
    let _t12 = call paneX cols  ; Δ{_t10 _t11 _t7}
    let _t12 = call quoteLines marked  ; Δ{_t11} · makes String
    let _t12 = call tabBarNow 0  ; Δ{} · makes String
    let _t12 = con Cons "bulk-rename: " _t11  ; Δ{_t11} · moves{_t11} · makes List$String
    let _t12 = rtcall axion_strcat " 2>/dev/null | head -n " _t11  ; Δ{_t10 _t11 _t9} · makes String
    let _t12 = rtcall axion_strcat "if " _t11  ; Δ{_t11 _t3} · makes String
    let _t13 = call firstDup news  ; Δ{} · makes String
    let _t13 = call pasteLoop prog  ; Δ{_t11 _t12} · makes String
    let _t13 = call sixelShow _t12  ; Δ{_t10 _t11 _t7} · makes String
    let _t13 = rtcall axion_strcat _t10 _t12  ; Δ{_t10 _t12 _t9} · makes String
    let _t13 = rtcall axion_strcat tpath _t12  ; Δ{_t12 _t3} · makes String
    let _t14 = call errRedir  ; Δ{_t11 _t12 _t13} · makes String
    let _t14 = call sixelMake  ; Δ{_t10 _t11 _t13 _t7} · makes String
    let _t14 = rtcall axion_strcat " -- " _t13  ; Δ{_t13 _t9} · makes String
    let _t14 = rtcall axion_strcat "; " _t13  ; Δ{_t13 _t3} · makes String
    let _t15 = call pending spawn _t14  ; Δ{_t10 _t11 _t13 _t14 _t7} · makes String
    let _t15 = rtcall axion_strcat _t13 _t14  ; Δ{_t11 _t12 _t13 _t14} · makes String
    let _t15 = rtcall axion_strcat _t3 _t14  ; Δ{_t14 _t3} · makes String
    let _t15 = rtcall axion_strcat _t9 _t14  ; Δ{_t14 _t9} · makes String
    let _t16 = call shQuote path  ; Δ{} · makes String
    let _t16 = rtcall axion_strcat "tail -n +" _t15  ; Δ{_t15} · makes String
    let _t16 = rtcall axion_strcat _t12 _t15  ; Δ{_t11 _t12 _t15} · makes String
    let _t16 = rtcall axion_strcat _t15 "; fi"  ; Δ{_t10 _t11 _t13 _t15 _t7} · makes String
    let _t17 = call thumbFresh  ; Δ{_t16} · makes String
    let _t17 = rtcall axion_run _t16  ; Δ{_t16} · makes String
    let _t17 = rtcall axion_strcat "; else " _t16  ; Δ{_t10 _t11 _t13 _t16 _t7} · makes String
    let _t17 = rtcall axion_strcat "; rc=0; for src in " _t16  ; Δ{_t11 _t16} · makes String
    let _t18 = call lines _t17  ; Δ{_t17} · makes List$String
    let _t18 = call paneW cols  ; Δ{_t16 _t17}
    let _t18 = rtcall axion_strcat _t11 _t17  ; Δ{_t11 _t17} · makes String
    let _t18 = rtcall axion_strcat _t13 _t17  ; Δ{_t10 _t11 _t13 _t17 _t7} · makes String
    let _t19 = call maxItems rows  ; Δ{_t16 _t17}
    let _t19 = rtcall axion_strcat "; then " _t18  ; Δ{_t10 _t11 _t18 _t7} · makes String
    let _t19 = rtcall axion_strcat "d=" _t18  ; Δ{_t18} · makes String
    let _t2 = + 2 _t1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 2  ; Δ{}
    let _t2 = + sel 1  ; Δ{}
    let _t2 = - _t1 1  ; Δ{}
    let _t2 = - _t1 2  ; Δ{}
    let _t2 = - i 1  ; Δ{}
    let _t2 = - idx 1  ; Δ{}
    let _t2 = - j i  ; Δ{}
    let _t2 = == _t1 0  ; Δ{}
    let _t2 = == _t1 27  ; Δ{}
    let _t2 = == _t1 39  ; Δ{}
    let _t2 = == _t1 47  ; Δ{}
    let _t2 = == _t1 58  ; Δ{}
    let _t2 = == _t1 91  ; Δ{}
    let _t2 = == _t1 c  ; Δ{}
    let _t2 = == c 114  ; Δ{}
    let _t2 = == i 0  ; Δ{}
    let _t2 = > _t1 0  ; Δ{}
    let _t2 = call </> cwd nm  ; Δ{} · makes String
    let _t2 = call >=$Int _t1 64  ; Δ{}
    let _t2 = call >=$Int _t1 n  ; Δ{}
    let _t2 = call absPath dest  ; Δ{} · makes String
    let _t2 = call baseName d  ; Δ{} · makes String
    let _t2 = call baseName t  ; Δ{} · makes String
    let _t2 = call bulkTmp 0  ; Δ{} · makes String
    let _t2 = call colorForExt ext  ; Δ{} · makes String
    let _t2 = call dup acc  ; Δ{} · makes String
    let _t2 = call dup mime  ; Δ{_t1} · makes String
    let _t2 = call entryColor lsc ty nm  ; Δ{nm ty} · makes String
    let _t2 = call expandDir cwd nm  ; Δ{} · makes String
    let _t2 = call filter$$neStr p _t1  ; Δ{_t1} · moves{_t1} · makes List$String
    let _t2 = call hasInfix "\t" key  ; Δ{}
    let _t2 = call hasPrefix "&" act  ; Δ{}
    let _t2 = call hasPrefix "&" act  ; Δ{}
    let _t2 = call hasPrefix "*." m  ; Δ{}
    let _t2 = call isPctS cmd i  ; Δ{}
    let _t2 = call isSpace _t1  ; Δ{}
    let _t2 = call lines raw  ; Δ{} · makes List$String
    let _t2 = call lines raw  ; Δ{} · makes List$String
    let _t2 = call lines raw  ; Δ{} · makes List$String
    let _t2 = call lines rules  ; Δ{} · makes List$String
    let _t2 = call lowerChar _t1  ; Δ{}
    let _t2 = call markCount marked  ; Δ{}
    let _t2 = call markSetCmd letter cwd  ; Δ{} · makes String
    let _t2 = call paneW cols  ; Δ{_t0}
    let _t2 = call pathMissing dest  ; Δ{}
    let _t2 = call permGo p 0  ; Δ{p} · makes String
    let _t2 = call readMainKeyTO 30  ; Δ{} · makes String
    let _t2 = call selPathOf cwd raw sel  ; Δ{} · makes String
    let _t2 = call seqKey key  ; Δ{} · makes String
    let _t2 = call shQuote _t1  ; Δ{_t1} · makes String
    let _t2 = call shQuote letter  ; Δ{} · makes String
    let _t2 = call stLinkSgr  ; Δ{l} · makes String
    let _t2 = call stMarkSgr  ; Δ{} · makes String
    let _t2 = call stPermType  ; Δ{label} · makes String
    let _t2 = call stTabSgr  ; Δ{tb} · makes String
    let _t2 = call stripSlash raw  ; Δ{} · makes String
    let _t2 = call trashDir 0  ; Δ{} · makes String
    let _t2 = call trashRows cwd sel paths rows raw cols  ; Δ{} · makes String
    let _t2 = call videoExts  ; Δ{} · makes List$String
    let _t2 = call videoExts  ; Δ{} · makes List$String
    let _t2 = call videoExts  ; Δ{} · makes List$String
    let _t2 = con Nil  ; Δ{_t1} · makes List$String
    let _t2 = if _t1 then
    let _t2 = putStr _t1  ; Δ{_t1}
    let _t2 = rtcall axion_rand_hex 8  ; Δ{} · makes String
    let _t2 = rtcall axion_rand_hex 8  ; Δ{} · makes String
    let _t2 = rtcall axion_rand_hex 8  ; Δ{} · makes String
    let _t2 = rtcall axion_rand_hex 8  ; Δ{} · makes String
    let _t2 = rtcall axion_resized 0  ; Δ{}
    let _t2 = rtcall axion_stdin_closed 0  ; Δ{}
    let _t2 = rtcall axion_str_at 0 k  ; Δ{k}
    let _t2 = rtcall axion_str_at 0 k  ; Δ{k}
    let _t2 = rtcall axion_str_at 0 k  ; Δ{}
    let _t2 = rtcall axion_str_at 0 k  ; Δ{}
    let _t2 = rtcall axion_str_at _t1 s  ; Δ{}
    let _t2 = rtcall axion_str_at _t1 s  ; Δ{}
    let _t2 = rtcall axion_str_at _t1 s  ; Δ{}
    let _t2 = rtcall axion_str_at i p  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_cmp a "up"  ; Δ{}
    let _t2 = rtcall axion_str_cmp b "B"  ; Δ{}
    let _t2 = rtcall axion_str_cmp b1 "O"  ; Δ{}
    let _t2 = rtcall axion_str_cmp k "Y"  ; Δ{}
    let _t2 = rtcall axion_str_cmp n "1"  ; Δ{}
    let _t2 = rtcall axion_str_cmp prog "mv"  ; Δ{}
    let _t2 = rtcall axion_str_cmp prog "mv"  ; Δ{}
    let _t2 = rtcall axion_str_cmp s "-t"  ; Δ{}
    let _t2 = rtcall axion_str_cmp ty "l"  ; Δ{}
    let _t2 = rtcall axion_str_cmp ty "l"  ; Δ{}
    let _t2 = rtcall axion_str_cmp ty "l"  ; Δ{}
    let _t2 = rtcall axion_str_len e  ; Δ{e v}
    let _t2 = rtcall axion_str_len line  ; Δ{}
    let _t2 = rtcall axion_str_len prog  ; Δ{}
    let _t2 = rtcall axion_str_len prog  ; Δ{}
    let _t2 = rtcall axion_str_len r  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t2 = rtcall axion_strcat " " name  ; Δ{} · makes String
    let _t2 = rtcall axion_strcat ": " _t1  ; Δ{_t1} · makes String
    let _t2 = rtcall axion_strcat "\n" old  ; Δ{} · makes String
    let _t2 = rtcall axion_strcat _t1 " ) &"  ; Δ{_t1} · makes String
    let _t2 = rtcall axion_strcat _t1 "D"  ; Δ{_t1} · makes String
    let _t2 = rtcall axion_strcat acc k  ; Δ{} · makes String
    let _t2 = rtcall axion_strcat ic "m"  ; Δ{ic} · makes String
    let _t2 = rtcall axion_strcat s s  ; Δ{} · makes String
    let _t2 = rtcall axion_substr i _t1 s  ; Δ{} · makes String
    let _t2 = showInt col  ; Δ{_t1} · makes String
    let _t20 = call sixelKey _t18 _t19  ; Δ{_t16 _t17} · makes String
    let _t20 = rtcall axion_strcat _t11 _t19  ; Δ{_t10 _t11 _t19 _t7} · makes String
    let _t21 = call sixelFresh  ; Δ{_t16 _t17 _t20} · makes String
    let _t21 = rtcall axion_strcat "if " _t20  ; Δ{_t10 _t20 _t7} · makes String
    let _t22 = call paneX cols  ; Δ{_t16 _t17 _t20 _t21}
    let _t22 = rtcall axion_strcat _t10 _t21  ; Δ{_t10 _t21 _t7} · makes String
    let _t23 = call sixelShow _t22  ; Δ{_t16 _t17 _t20 _t21} · makes String
    let _t23 = rtcall axion_strcat "; " _t22  ; Δ{_t22 _t7} · makes String
    let _t24 = call paneW cols  ; Δ{_t16 _t17 _t20 _t21 _t23}
    let _t24 = rtcall axion_strcat _t7 _t23  ; Δ{_t23 _t7} · makes String
    let _t25 = call maxItems rows  ; Δ{_t16 _t17 _t20 _t21 _t23}
    let _t26 = call sixelDecode _t24 _t25  ; Δ{_t16 _t17 _t20 _t21 _t23} · makes String
    let _t27 = rtcall axion_strcat "src=\"$th\"; " _t26  ; Δ{_t16 _t17 _t20 _t21 _t23 _t26} · makes String
    let _t28 = rtcall axion_strcat make _t27  ; Δ{_t16 _t17 _t20 _t21 _t23 _t27} · makes String
    let _t29 = rtcall axion_strcat "src=\"$v\"; " _t28  ; Δ{_t16 _t17 _t20 _t21 _t23 _t28} · makes String
    let _t3 = + from 1  ; Δ{_t2}
    let _t3 = + i 1  ; Δ{_t2}
    let _t3 = + i 1  ; Δ{}
    let _t3 = + i 1  ; Δ{}
    let _t3 = - _t2 1  ; Δ{}
    let _t3 = - _t2 i  ; Δ{}
    let _t3 = - _t2 i  ; Δ{}
    let _t3 = - _t2 k  ; Δ{}
    let _t3 = - _t2 k  ; Δ{}
    let _t3 = - listW 1  ; Δ{_t2}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 0  ; Δ{}
    let _t3 = == _t2 1  ; Δ{}
    let _t3 = == _t2 1  ; Δ{}
    let _t3 = == _t2 10  ; Δ{}
    let _t3 = == _t2 10  ; Δ{}
    let _t3 = == _t2 13  ; Δ{}
    let _t3 = == _t2 27  ; Δ{k}
    let _t3 = == _t2 9  ; Δ{}
    let _t3 = == _t2 9  ; Δ{}
    let _t3 = == _t2 c  ; Δ{}
    let _t3 = > _t2 0  ; Δ{e v}
    let _t3 = call </> cwd _t0  ; Δ{_t0} · makes String
    let _t3 = call </> cwd _t0  ; Δ{_t0} · makes String
    let _t3 = call </> cwd _t2  ; Δ{_t2} · makes String
    let _t3 = call >=$Int _t2 49  ; Δ{}
    let _t3 = call >=$Int t _t2  ; Δ{}
    let _t3 = call absPath _t2  ; Δ{_t2} · makes String
    let _t3 = call baseName path  ; Δ{_t2} · makes String
    let _t3 = call bookmarkFile 0  ; Δ{_t2} · makes String
    let _t3 = call catOf ext  ; Δ{} · makes String
    let _t3 = call clip nm pw  ; Δ{_t2 nm} · makes String
    let _t3 = call codeExts  ; Δ{e} · makes List$String
    let _t3 = call countLines raw  ; Δ{}
    let _t3 = call csi _t2  ; Δ{_t2} · makes String
    let _t3 = call dirName p  ; Δ{} · makes String
    let _t3 = call dup p  ; Δ{} · makes String
    let _t3 = call elemBy$String$own1 e _t2  ; Δ{_t2} · moves{_t2}
    let _t3 = call elemBy$String$own1 e _t2  ; Δ{_t2} · moves{_t2}
    let _t3 = call elemBy$String$own1 e _t2  ; Δ{_t2} · moves{_t2}
    let _t3 = call findChar 10 s i _t2  ; Δ{}
    let _t3 = call findChar 10 s i n  ; Δ{}
    let _t3 = call hasPrefix "/" nm  ; Δ{}
    let _t3 = call isDigit _t2  ; Δ{}
    let _t3 = call isSpace _t2  ; Δ{}
    let _t3 = call isSpace _t2  ; Δ{}
    let _t3 = call length news  ; Δ{}
    let _t3 = call lineAt cur 1  ; Δ{cur} · makes String
    let _t3 = call markInfo marked prog  ; Δ{_t2} · makes String
    let _t3 = call matchBefore$own0 _t2 q 0 from -1  ; Δ{_t2} · moves{_t2}
    let _t3 = call permSgr i _t2  ; Δ{} · makes String
    let _t3 = call prevChar acc cur  ; Δ{_t2}
    let _t3 = call resolveSeq km key  ; Δ{km} · makes String
    let _t3 = call searchSel$own0 _t2 acc osel  ; Δ{_t2} · moves{_t2}
    let _t3 = call selPathOf cwd raw sel  ; Δ{_t2} · makes String
    let _t3 = call shQuote _t2  ; Δ{_t2} · makes String
    let _t3 = call shQuote path  ; Δ{} · makes String
    let _t3 = call shQuote path  ; Δ{} · makes String
    let _t3 = call stMetaSgr  ; Δ{} · makes String
    let _t3 = call winPaths cwd sel raw  ; Δ{} · makes String
    let _t3 = call wordEnd s i n  ; Δ{}
    let _t3 = con Cons " kept their old name)" _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
    let _t3 = con Nil  ; Δ{_t2} · makes List$String
    let _t3 = con Nil  ; Δ{_t2} · makes List$String
    let _t3 = putStr _t2  ; Δ{_t2}
    let _t3 = rtcall axion_chr _t2  ; Δ{} · makes String
    let _t3 = rtcall axion_str_at 0 key  ; Δ{fav}
    let _t3 = rtcall axion_str_at i cmd  ; Δ{}
    let _t3 = rtcall axion_str_cmp q _t2  ; Δ{_t2}
    let _t3 = rtcall axion_str_len fq  ; Δ{nm}
    let _t3 = rtcall axion_str_len p  ; Δ{}
    let _t3 = rtcall axion_str_len s  ; Δ{}
    let _t3 = rtcall axion_str_len s  ; Δ{}
    let _t3 = rtcall axion_strcat "  " _t2  ; Δ{_t1 _t2} · makes String
    let _t3 = rtcall axion_strcat "  " l  ; Δ{_t2 l} · makes String
    let _t3 = rtcall axion_strcat "  " tb  ; Δ{_t2 tb} · makes String
    let _t3 = rtcall axion_strcat "( " _t2  ; Δ{_t2} · makes String
    let _t3 = rtcall axion_strcat _t2 "H"  ; Δ{_t1 _t2} · makes String
    let _t3 = rtcall axion_strcat _t2 "m"  ; Δ{_t2 label} · makes String
    let _t3 = rtcall axion_strcat label _t2  ; Δ{_t2} · makes String
    let _t3 = rtcall axion_strcat p "\n"  ; Δ{} · makes String
    let _t3 = rtcall axion_substr 2 _t2 item  ; Δ{} · makes String
    let _t3 = rtcall axion_substr i _t2 s  ; Δ{} · makes String
    let _t30 = call pending spawn _t29  ; Δ{_t16 _t17 _t20 _t21 _t23 _t29} · makes String
    let _t31 = rtcall axion_strcat _t30 "; fi"  ; Δ{_t16 _t17 _t20 _t21 _t23 _t30} · makes String
    let _t32 = rtcall axion_strcat "; else " _t31  ; Δ{_t16 _t17 _t20 _t21 _t23 _t31} · makes String
    let _t33 = rtcall axion_strcat _t23 _t32  ; Δ{_t16 _t17 _t20 _t21 _t23 _t32} · makes String
    let _t34 = rtcall axion_strcat "; then " _t33  ; Δ{_t16 _t17 _t20 _t21 _t33} · makes String
    let _t35 = rtcall axion_strcat _t21 _t34  ; Δ{_t16 _t17 _t20 _t21 _t34} · makes String
    let _t36 = rtcall axion_strcat "if [ \"$ok\" = 1 ] && " _t35  ; Δ{_t16 _t17 _t20 _t35} · makes String
    let _t37 = rtcall axion_strcat _t20 _t36  ; Δ{_t16 _t17 _t20 _t36} · makes String
    let _t38 = rtcall axion_strcat " && ok=1; src=\"$th\"; " _t37  ; Δ{_t16 _t17 _t37} · makes String
    let _t39 = rtcall axion_strcat _t17 _t38  ; Δ{_t16 _t17 _t38} · makes String
    let _t4 = + _t3 1  ; Δ{}
    let _t4 = + i 1  ; Δ{_t3}
    let _t4 = + i 1  ; Δ{}
    let _t4 = + j 1  ; Δ{_t3}
    let _t4 = - _t3 1  ; Δ{}
    let _t4 = - _t3 1  ; Δ{}
    let _t4 = - _t3 1  ; Δ{}
    let _t4 = - _t3 1  ; Δ{}
    let _t4 = - _t3 i  ; Δ{}
    let _t4 = - _t3 i  ; Δ{}
    let _t4 = - i 1  ; Δ{}
    let _t4 = - i 1  ; Δ{}
    let _t4 = == _t3 0  ; Δ{nm}
    let _t4 = == _t3 0  ; Δ{}
    let _t4 = == _t3 37  ; Δ{}
    let _t4 = call >=$Int _t3 49  ; Δ{fav}
    let _t4 = call charsFrom s _t3 n  ; Δ{}
    let _t4 = call classifyBody cwd hidden  ; Δ{} · makes String
    let _t4 = call csi _t3  ; Δ{_t3 label} · makes String
    let _t4 = call dropFirstLine c  ; Δ{c} · makes String
    let _t4 = call entryColor lsc ty nm  ; Δ{nm ty} · makes String
    let _t4 = call entryIcon icfg ty raw  ; Δ{_t3} · makes String
    let _t4 = call extOf _t3  ; Δ{_t2 _t3} · makes String
    let _t4 = call hasInfix "\t" a  ; Δ{a}
    let _t4 = call hasPrefix "!" item  ; Δ{}
    let _t4 = call iconPart icfg ty raw cur col  ; Δ{} · makes String
    let _t4 = call kittenShow cols rows  ; Δ{_t3} · makes String
    let _t4 = call lines mc  ; Δ{mc} · makes List$String
    let _t4 = call lines mc  ; Δ{mc} · makes List$String
    let _t4 = call markBar marked prog _t3  ; Δ{_t3} · makes String
    let _t4 = call matchFrom$own0 _t2 q 0 _t3  ; Δ{_t2} · moves{_t2}
    let _t4 = call metaShow info  ; Δ{_t3} · makes String
    let _t4 = call okToClobber _t2 _t3 rows  ; Δ{_t2 _t3}
    let _t4 = call paneCmd path act poff ph  ; Δ{} · makes String
    let _t4 = call popItem 0  ; Δ{} · makes String
    let _t4 = call prefetchBodyKitten  ; Δ{_t3} · makes String
    let _t4 = call quoteLines marked  ; Δ{_t3} · makes String
    let _t4 = call shQuote _t3  ; Δ{_t2 _t3} · makes String
    let _t4 = call stripSlash cwd  ; Δ{_t3} · makes String
    let _t4 = call thumbFresh  ; Δ{_t3} · makes String
    let _t4 = call windowGo cwd raw _t3 hi  ; Δ{_t2} · makes List$String
    let _t4 = call wrapSel _t2 _t3  ; Δ{}
    let _t4 = con Cons " already exists, nothing renamed" _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$String
    let _t4 = con Cons ", nothing renamed" _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$String
    let _t4 = con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
    let _t4 = if _t2 then
    let _t4 = if _t2 then
    let _t4 = rtcall axion_read_key_timeout 25  ; Δ{} · makes String
    let _t4 = rtcall axion_str_at 0 k  ; Δ{}
    let _t4 = rtcall axion_str_cmp b2 "C"  ; Δ{}
    let _t4 = rtcall axion_str_len b1  ; Δ{b1 k}
    let _t4 = rtcall axion_str_len q  ; Δ{}
    let _t4 = rtcall axion_strcat ";" _t3  ; Δ{_t1 _t3} · makes String
    let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3} · makes String
    let _t4 = rtcall axion_strcat _t3 "/*"  ; Δ{_t3} · makes String
    let _t4 = rtcall axion_substr 0 _t3 s  ; Δ{} · makes String
    let _t4 = rtcall axion_substr i 1 p  ; Δ{_t3} · makes String
    let _t4 = showInt _t3  ; Δ{} · makes String
    let _t40 = rtcall axion_strcat "ok=0; " _t39  ; Δ{_t16 _t39} · makes String
    let _t41 = rtcall axion_strcat tpath _t40  ; Δ{_t16 _t40} · makes String
    let _t42 = rtcall axion_strcat "; src=\"$v\"; " _t41  ; Δ{_t16 _t41} · makes String
    let _t43 = rtcall axion_strcat _t16 _t42  ; Δ{_t16 _t42} · makes String
    let _t5 = - _t3 _t4  ; Δ{}
    let _t5 = - _t4 2  ; Δ{}
    let _t5 = - left 1  ; Δ{_t3}
    let _t5 = - listW 3  ; Δ{_t4}
    let _t5 = - pw 2  ; Δ{_t4 nm ty}
    let _t5 = == _t4 0  ; Δ{k}
    let _t5 = == _t4 0  ; Δ{}
    let _t5 = == _t4 13  ; Δ{}
    let _t5 = call codePreviewCmd path poff ph  ; Δ{} · makes String
    let _t5 = call errRedir  ; Δ{_t3 _t4} · makes String
    let _t5 = call kittenShow cols rows  ; Δ{_t3 _t4} · makes String
    let _t5 = call length olds  ; Δ{_t4}
    let _t5 = call lines mc  ; Δ{_t4 mc} · makes List$String
    let _t5 = call map$$expandDir cwd edited  ; Δ{} · makes List$String
    let _t5 = call map$$expandDir cwd edited  ; Δ{} · makes List$String
    let _t5 = call map$$expandDir$own1 cwd edited  ; Δ{} · makes List$String
    let _t5 = call map$$expandDir$own1 cwd edited  ; Δ{} · makes List$String
    let _t5 = call paint _t3 _t4  ; Δ{_t3 _t4} · makes String
    let _t5 = call pick$own1 1 _t4  ; Δ{_t4} · moves{_t4} · makes String
    let _t5 = call prefetchCmd cwd sel rows raw cols  ; Δ{} · makes String
    let _t5 = call stTabSgr  ; Δ{_t4 label} · makes String
    let _t5 = call stripSlash raw  ; Δ{_t4} · makes String
    let _t5 = call toLowerGo s _t4 n  ; Δ{_t3} · makes List$String
    let _t5 = call winPaths cwd sel raw  ; Δ{} · makes String
    let _t5 = con Cons " " _t4  ; Δ{_t2 _t4} · moves{_t4} · makes List$String
    let _t5 = con Cons "bulk-rename: some renames failed (" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
    let _t5 = con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$String
    let _t5 = con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$String
    let _t5 = if _t2 then
    let _t5 = if _t2 then
    let _t5 = if _t3 then
    let _t5 = if _t3 then
    let _t5 = rtcall axion_run _t4  ; Δ{_t4} · makes String
    let _t5 = rtcall axion_str_cmp _t3 _t4  ; Δ{_t3 _t4}
    let _t5 = rtcall axion_str_cmp _t4 p  ; Δ{_t4}
    let _t5 = rtcall axion_str_cmp key "k"  ; Δ{}
    let _t5 = rtcall axion_str_len p  ; Δ{}
    let _t5 = rtcall axion_strcat "; " _t4  ; Δ{_t3 _t4} · makes String
    let _t5 = rtcall axion_strcat "ic." _t4  ; Δ{_t4} · makes String
    let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
    let _t5 = rtcall axion_strcat _t4 "; t=$(printf '\\t'); [ -f \"$f\" ] && while IFS=\"$t\" read -r k v; do [ \"$k\" = \"$L\" ] && { printf '%s' \"$v\"; break; }; done < \"$f\""  ; Δ{_t2 _t4} · makes String
    let _t5 = rtcall axion_strcat col "m"  ; Δ{_t3 _t4} · makes String
    let _t5 = rtcall axion_strcat label _t4  ; Δ{_t4} · makes String
    let _t5 = rtcall axion_substr _t1 _t4 s  ; Δ{} · makes String
    let _t6 = + i 1  ; Δ{_t5}
    let _t6 = - _t5 i  ; Δ{}
    let _t6 = == _t5 0  ; Δ{}
    let _t6 = == i sel  ; Δ{_t4 _t5}
    let _t6 = call clip nm _t5  ; Δ{_t4 nm ty} · makes String
    let _t6 = call csi _t5  ; Δ{_t5} · makes String
    let _t6 = call lines _t5  ; Δ{_t5} · makes List$String
    let _t6 = call paneW cols  ; Δ{_t5}
    let _t6 = call pending spawn make  ; Δ{_t3 _t4 _t5} · makes String
    let _t6 = call pick 1 _t5  ; Δ{_t4 _t5} · makes String
    let _t6 = call sizedCell name _t5 prev  ; Δ{_t4} · makes String
    let _t6 = call trim _t5  ; Δ{_t5} · makes String
    let _t6 = call wlGo s _t4 n _t5  ; Δ{_t3} · makes List$String
    let _t6 = con Cons "bulk-rename: " _t5  ; Δ{_t5} · moves{_t5} · makes List$String
    let _t6 = con Cons "bulk-rename: two files would be named " _t5  ; Δ{_t5} · moves{_t5} · makes List$String
    let _t6 = con Nil  ; Δ{_t5} · makes List$String
    let _t6 = if _t3 then
    let _t6 = rtcall axion_run _t5  ; Δ{_t5} · makes String
    let _t6 = rtcall axion_str_len cur  ; Δ{}
    let _t6 = rtcall axion_str_len q  ; Δ{}
    let _t6 = rtcall axion_strcat "0;" _t5  ; Δ{_t3 _t4 _t5} · makes String
    let _t6 = rtcall axion_strcat "; do b=${src##*/}; dest=\"$d/$b\"; n=1; while [ -e \"$dest\" ]; do dest=\"$d/$b.$n\"; n=$((n+1)); done; mv -- \"$src\" \"$dest\" && printf '%s\\t%s\\n' \"$dest\" \"$src\" >> \"$L\"; done" _t5  ; Δ{_t3 _t4 _t5} · makes String
    let _t6 = rtcall axion_strcat "; f=" _t5  ; Δ{_t2 _t5} · makes String
    let _t6 = rtcall axion_strcat _t3 _t5  ; Δ{_t3 _t5} · makes String
    let _t6 = rtcall axion_strcat _t5 "m"  ; Δ{_t4 _t5 label} · makes String
    let _t6 = showInt _t5  ; Δ{_t4} · makes String
    let _t7 = - _t6 1  ; Δ{}
    let _t7 = > _t6 0  ; Δ{}
    let _t7 = call csi _t6  ; Δ{_t3 _t4 _t6} · makes String
    let _t7 = call csi _t6  ; Δ{_t4 _t6 label} · makes String
    let _t7 = call entryColor lsc ty raw  ; Δ{_t4 _t5} · makes String
    let _t7 = call firstTaken olds news olds  ; Δ{} · makes String
    let _t7 = call lines _t6  ; Δ{_t6} · makes List$String
    let _t7 = call maxItems rows  ; Δ{_t5}
    let _t7 = call paint "90" "│"  ; Δ{_t6} · makes String
    let _t7 = call permGoParts p _t6  ; Δ{_t5} · makes List$String
    let _t7 = call readInt _t6  ; Δ{_t6} · makes Maybe$Int
    let _t7 = call shQuote path  ; Δ{} · makes String
    let _t7 = call trim _t6  ; Δ{_t4 _t6} · makes String
    let _t7 = con Cons "(install kitty or img2sixel for a pixel preview)" _t6  ; Δ{_t5 _t6} · moves{_t6} · makes List$String
    let _t7 = con Nil  ; Δ{_t4 _t6} · makes List$String
    let _t7 = if _t5 then
    let _t7 = rtcall axion_strcat " " _t6  ; Δ{_t4 _t6} · makes String
    let _t7 = rtcall axion_strcat _t2 _t6  ; Δ{_t2 _t6} · makes String
    let _t7 = rtcall axion_strcat _t4 _t6  ; Δ{_t3 _t4 _t6} · makes String
    let _t7 = rtcall axion_strcat _t6 "; fi"  ; Δ{_t3 _t4 _t5 _t6} · makes String
    let _t7 = rtcall axion_substr _t5 _t6 s  ; Δ{} · makes String
    let _t8 = + poff 1  ; Δ{}
    let _t8 = call fromMaybe$Int -1 _t7  ; Δ{_t7} · moves{_t7}
    let _t8 = call paneW cols  ; Δ{_t7}
    let _t8 = call prefetchBodySixel _t6 _t7  ; Δ{_t5} · makes String
    let _t8 = call readInt _t7  ; Δ{_t4 _t7} · makes Maybe$Int
    let _t8 = call rowCell icfg ty raw _t5 listW prev _t6 _t7  ; Δ{_t4 _t5 _t7} · makes String
    let _t8 = con Cons " files, nothing renamed" _t7  ; Δ{_t4 _t6 _t7} · moves{_t7} · makes List$String
    let _t8 = con Cons _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes List$String
    let _t8 = if _t5 then
    let _t8 = rtcall axion_str_cmp _t7 q  ; Δ{_t7}
    let _t8 = rtcall axion_strcat "; L=\"$HOME/.cache/axfm/trashlog\"; mkdir -p \"$d\" \"${L%/*}\" && for src in " _t7  ; Δ{_t3 _t7} · makes String
    let _t8 = rtcall axion_strcat "; else " _t7  ; Δ{_t3 _t4 _t5 _t7} · makes String
    let _t8 = rtcall axion_strcat "L=" _t7  ; Δ{_t7} · makes String
    let _t8 = rtcall axion_strcat _t4 _t7  ; Δ{_t3 _t4 _t7} · makes String
    let _t8 = rtcall axion_strcat _t6 _t7  ; Δ{_t6 _t7} · makes String
    let _t8 = rtcall axion_strcat _t7 "]"  ; Δ{_t4 _t7 label} · makes String
    let _t8 = rtcall axion_substr _t4 _t7 p  ; Δ{} · makes String
    let _t9 = + r 1  ; Δ{_t8}
    let _t9 = call entryColor lsc ty raw  ; Δ{_t4 _t8} · makes String
    let _t9 = call fromMaybe$Int 0 _t8  ; Δ{_t4 _t8} · moves{_t8}
    let _t9 = call maxItems rows  ; Δ{_t7}
    let _t9 = con Cons _t6 _t8  ; Δ{_t4 _t6 _t8} · moves{_t6 _t8} · makes List$String
    let _t9 = rtcall axion_run _t8  ; Δ{_t8} · makes String
    let _t9 = rtcall axion_strcat _t3 _t8  ; Δ{_t3 _t8} · makes String
    let _t9 = rtcall axion_strcat _t5 _t8  ; Δ{_t3 _t4 _t5 _t8} · makes String
    let _t9 = rtcall axion_strcat label _t8  ; Δ{_t4 _t8 label} · makes String
    let _t9 = showInt _t8  ; Δ{} · makes String
    let b1 = rtcall axion_read_key_timeout 25  ; Δ{k} · makes String
    let e = rtcall axion_getenv "EDITOR"  ; Δ{v} · makes String
    let j = call findChar 10 s i n  ; Δ{}
    let j = call findChar 10 s i n  ; Δ{}
    ret " "  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret "-t"  ; Δ{}
    ret "."  ; Δ{}
    ret "."  ; Δ{}
    ret "/"  ; Δ{}
    ret "1;35"  ; Δ{}
    ret "38;2;158;206;106"  ; Δ{}
    ret "7"  ; Δ{}
    ret "[ \"$(cd -- \"${src%/*}/\" && pwd -P)\" = \"$(cd -- \"$d\" && pwd -P)\" ] && continue; "  ; Δ{}
    ret "\u{f07b}"  ; Δ{}
    ret "\u{f0c1}"  ; Δ{}
    ret "\u{f127}"  ; Δ{}
    ret "\u{f1c5}"  ; Δ{}
    ret "\u{f489}"  ; Δ{}
    ret "bulk-rename: an empty name, nothing renamed"  ; Δ{}
    ret "bulk-rename: an empty name, nothing renamed"  ; Δ{}
    ret "bulk-rename: an empty name, nothing renamed"  ; Δ{}
    ret "bulk-rename: an empty name, nothing renamed"  ; Δ{}
    ret "chmod +x -- "  ; Δ{}
    ret "chmod -x -- "  ; Δ{}
    ret "d"  ; Δ{}
    ret "exit 3"  ; Δ{}
    ret "f"  ; Δ{}
    ret "image"  ; Δ{}
    ret "j"  ; Δ{}
    ret "k"  ; Δ{}
    ret "ls -Ap --group-directories-first $o -- "  ; Δ{}
    ret "ls -p --group-directories-first $o -- "  ; Δ{}
    ret "trashing"  ; Δ{}
    ret + 1 _t4  ; Δ{}
    ret + _t2 _t4  ; Δ{}
    ret - rows 1  ; Δ{}
    ret - rows 3  ; Δ{}
    ret -1  ; Δ{}
    ret -1  ; Δ{}
    ret -1  ; Δ{}
    ret 0  ; Δ{_t0 _t1 _t2 _t3 _t4}
    ret 0  ; Δ{cur}
    ret 0  ; Δ{fav}
    ret 0  ; Δ{k}
    ret 0  ; Δ{tys}
    ret 0  ; Δ{tys}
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
    ret 1  ; Δ{ic}
    ret 1  ; Δ{nm}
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
    ret 3  ; Δ{}
    ret < _t2 192  ; Δ{}
    ret < n 300  ; Δ{}
    ret == _t0 0  ; Δ{ic}
    ret == _t1 0  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == _t2 27  ; Δ{k}
    ret == _t2 32  ; Δ{}
    ret == _t5 0  ; Δ{}
    ret == _t5 0  ; Δ{}
    ret == _t8 0  ; Δ{}
    ret == _t8 start  ; Δ{}
    ret == x y  ; Δ{}
    ret > _t2 0  ; Δ{}
    ret > total 0  ; Δ{_t0 _t1 _t2 _t3 _t4}
    ret > total 0  ; Δ{tys}
    ret > total 0  ; Δ{tys}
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
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{cur}
    ret _d1000001  ; Δ{}
    ret _d1000001  ; Δ{}
    ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
    ret _rcl2000001  ; Δ{}
    ret _t1  ; Δ{_t1} · moves{_t1}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret best  ; Δ{}
    ret c  ; Δ{}
    ret call /=$Int _t2 32  ; Δ{}
    ret call <=$Int c 57  ; Δ{}
    ret call >=$Int i n  ; Δ{}
    ret call >=$Int i n  ; Δ{}
    ret call any$$hoflam13 edited  ; Δ{}
    ret call any$$hoflam13 edited  ; Δ{}
    ret call any$$hoflam13 edited  ; Δ{}
    ret call any$$hoflam13 edited  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call backOverCont s _t1  ; Δ{}
    ret call backOverCont s _t2  ; Δ{}
    ret call baseName p  ; Δ{} · makes String
    ret call bottomMatch raw q from  ; Δ{}
    ret call buildInfo "" "" "" "" tabs  ; Δ{} · makes String
    ret call builtinPreview path px pw ph mime poff hidden  ; Δ{} · makes String
    ret call bulkCheckNews$own0_1 olds _t5  ; Δ{_t5} · moves{_t5} · makes String
    ret call bulkCheckNews$own0_1 olds _t5  ; Δ{_t5} · moves{_t5} · makes String
    ret call bulkCheckNews$own1 olds _t5  ; Δ{_t5} · moves{_t5} · makes String
    ret call bulkCheckNews$own1 olds _t5  ; Δ{_t5} · moves{_t5} · makes String
    ret call bulkRestore o t  ; Δ{}
    ret call catOrBuiltin lsc ext  ; Δ{} · makes String
    ret call catOrBuiltinIcon icfg ext  ; Δ{} · makes String
    ret call clip plain listW  ; Δ{} · makes String
    ret call cmdGo prompt rows cwd _t1 cur  ; Δ{_t1} · moves{_t1} · makes String
    ret call cmdGo prompt rows cwd _t2 _t3  ; Δ{_t2} · moves{_t2} · makes String
    ret call consLine s i n _t1  ; Δ{} · makes List$String
    ret call consWord s i n _t3  ; Δ{} · makes List$String
    ret call contByte s i  ; Δ{}
    ret call contByte s i  ; Δ{}
    ret call dirColor lsc  ; Δ{} · makes String
    ret call dirIcon icfg  ; Δ{} · makes String
    ret call dirPreview path px pw ph poff hidden  ; Δ{} · makes String
    ret call doBulk cwd sel marked prog hidden rows  ; Δ{}
    ret call doPasteRun cwd sel marked prog hidden rows  ; Δ{}
    ret call doRenameOne cwd sel marked prog hidden rows raw  ; Δ{}
    ret call drawLines$own0 _t18 1 px pw ph  ; Δ{_t18} · moves{_t18} · makes String
    ret call drawLines$own0 _t8 1 px pw ph  ; Δ{_t8} · moves{_t8} · makes String
    ret call drawLinesAnsi$own0 _t6 1 px pw ph  ; Δ{_t6} · moves{_t6} · makes String
    ret call drawLinesAnsi$own0 _t7 1 px pw ph  ; Δ{_t7} · moves{_t7} · makes String
    ret call drawSep _t0 mx  ; Δ{} · makes String
    ret call dup a  ; Δ{} · makes String
    ret call dup acc  ; Δ{} · makes String
    ret call dup col  ; Δ{} · makes String
    ret call dup d  ; Δ{} · makes String
    ret call dup dflt  ; Δ{} · makes String
    ret call dup dflt  ; Δ{} · makes String
    ret call dup line  ; Δ{} · makes String
    ret call dup marked  ; Δ{} · makes String
    ret call dup old  ; Δ{} · makes String
    ret call dup p  ; Δ{} · makes String
    ret call dup problem  ; Δ{} · makes String
    ret call dup problem  ; Δ{} · makes String
    ret call dup problem  ; Δ{} · makes String
    ret call dup problem  ; Δ{} · makes String
    ret call dup prog  ; Δ{_t1} · makes String
    ret call dup s  ; Δ{} · makes String
    ret call dup s  ; Δ{} · makes String
    ret call dup s  ; Δ{} · makes String
    ret call dup s  ; Δ{} · makes String
    ret call endSearch cwd marked prog hidden rows cols raw acc _t3  ; Δ{}
    ret call entryIcon icfg ty raw  ; Δ{} · makes String
    ret call fit plain listW  ; Δ{} · makes String
    ret call flashFail label rows  ; Δ{}
    ret call frameInfoAt ls _t2 tabs  ; Δ{} · makes String
    ret call frameWait cwd sel marked prog hidden rows cols raw poff  ; Δ{}
    ret call fullWait cwd sel marked prog hidden rows cols raw poff  ; Δ{}
    ret call fwdOverCont s _t2  ; Δ{}
    ret call fwdOverCont s _t3  ; Δ{}
    ret call grow _t2 need  ; Δ{_t2} · moves{_t2} · makes String
    ret call hasPrefix "~/" nm  ; Δ{}
    ret call hasPrefix acc b  ; Δ{}
    ret call hoverKill cur  ; Δ{}
    ret call iconForExt ext  ; Δ{} · makes String
    ret call imageCmd spawn path cols rows  ; Δ{} · makes String
    ret call loGo s _t2 _t4 n  ; Δ{}
    ret call loop cwd _t4 marked prog hidden rows cols raw  ; Δ{}
    ret call loop cwd sel marked prog hidden rows cols raw  ; Δ{}
    ret call loop cwd sel marked prog hidden rows cols raw  ; Δ{}
    ret call lscVal icfg "ic.di"  ; Δ{} · makes String
    ret call markBar marked prog full  ; Δ{} · makes String
    ret call markToggle marked path  ; Δ{} · makes String
    ret call matchIndex xs acc 0 dflt  ; Δ{}
    ret call matchIndex$own0 xs acc 0 dflt  ; Δ{}
    ret call nextOrTop raw q from _t4  ; Δ{}
    ret call not _t2  ; Δ{}
    ret call not _t2  ; Δ{}
    ret call onEmpty _t3 "/"  ; Δ{_t3} · moves{_t3} · makes String
    ret call onEmpty _t8 "/"  ; Δ{_t8} · moves{_t8} · makes String
    ret call openFile cwd sel marked prog hidden rows raw  ; Δ{}
    ret call openOther cwd sel marked prog hidden rows raw  ; Δ{}
    ret call openText cwd sel marked prog hidden rows raw  ; Δ{}
    ret call paint cap "\u{e0b6}"  ; Δ{} · makes String
    ret call paint col cell  ; Δ{} · makes String
    ret call pixWaitKey cwd sel marked prog hidden rows cols raw poff mime n _t2  ; Δ{_t2} · moves{_t2}
    ret call pollKey cwd sel marked prog hidden rows cols raw poff  ; Δ{}
    ret call prevOrBottom raw q from _t3  ; Δ{}
    ret call quit cwd  ; Δ{}
    ret call readIntGo s 0 0  ; Δ{} · makes Maybe$Int
    ret call reloop cwd sel marked prog hidden rows  ; Δ{}
    ret call reloop cwd sel marked prog hidden rows  ; Δ{}
    ret call reloop cwd sel marked prog hidden rows  ; Δ{}
    ret call reloop cwd sel marked prog hidden rows  ; Δ{}
    ret call reloop cwd sel marked prog hidden rows  ; Δ{}
    ret call reloop cwd sel marked prog hidden rows  ; Δ{}
    ret call reloopIntoNative cwd child marked prog hidden rows  ; Δ{}
    ret call reloopIntoShell cwd child marked prog hidden rows  ; Δ{}
    ret call reloopNative cwd sel marked prog hidden rows  ; Δ{}
    ret call reloopShell cwd sel marked prog hidden rows  ; Δ{}
    ret call resizeCheck cwd sel marked prog hidden rows cols raw poff  ; Δ{}
    ret call resolveSeq km _t2  ; Δ{_t2} · moves{_t2} · makes String
    ret call roundCursor 0  ; Δ{}
    ret call roundRow lsc icfg raw ty marked prog cwd listW prev  ; Δ{} · makes String
    ret call settleStart cwd sel marked prog hidden rows cols raw poff  ; Δ{}
    ret call settledFull cwd sel marked prog hidden rows cols raw poff  ; Δ{}
    ret call spaceBack s _t4  ; Δ{}
    ret call starOr lsc "1;31"  ; Δ{} · makes String
    ret call starOr lsc "1;32"  ; Δ{} · makes String
    ret call starOr lsc "1;34"  ; Δ{} · makes String
    ret call starOr lsc "1;36"  ; Δ{} · makes String
    ret call starOr lsc _t2  ; Δ{_t2} · moves{_t2} · makes String
    ret call step cwd sel marked prog hidden rows cols raw k  ; Δ{}
    ret call stepAt cwd sel marked prog hidden rows cols raw poff key  ; Δ{}
    ret call stepAt cwd sel marked prog hidden rows cols raw poff key  ; Δ{}
    ret call stepAt cwd sel marked prog hidden rows cols raw poff key  ; Δ{}
    ret call strConcat$own0 _t12  ; Δ{_t12} · moves{_t12} · makes String
    ret call strConcat$own0 _t5  ; Δ{_t5} · moves{_t5} · makes String
    ret call strConcat$own0 _t6  ; Δ{_t6} · moves{_t6} · makes String
    ret call strConcat$own0 _t6  ; Δ{_t6} · moves{_t6} · makes String
    ret call tildeExpand nm  ; Δ{} · makes String
    ret call topMatch raw q from  ; Δ{}
    ret call unlines$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
    ret call wordBack s _t4  ; Δ{}
    ret call wordsFrom s _t2 n  ; Δ{} · makes List$String
    ret call wordsStep s i n  ; Δ{} · makes List$String
    ret call workShow prog n rows  ; Δ{} · makes String
    ret case _t2 of
    ret case _t3 of
    ret cols  ; Δ{}
    ret comp  ; Δ{}
    ret con Cons _t2 _t5  ; Δ{_t2 _t5} · moves{_t2 _t5} · makes List$String
    ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$String
    ret con Cons _t3 _t6  ; Δ{_t3 _t6} · moves{_t3 _t6} · makes List$String
    ret con Cons _t5 _t7  ; Δ{_t5 _t7} · moves{_t5 _t7} · makes List$String
    ret con Cons _t8 _t10  ; Δ{_t10 _t8} · moves{_t10 _t8} · makes List$String
    ret con Just acc  ; Δ{} · makes Maybe$Int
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
    ret con Nothing  ; Δ{} · makes Maybe$Int
    ret d  ; Δ{}
    ret dflt  ; Δ{}
    ret dflt  ; Δ{}
    ret div cols 2  ; Δ{}
    ret div h 2  ; Δ{}
    ret from  ; Δ{}
    ret from  ; Δ{}
    ret from  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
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
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t4 then
    ret if _t4 then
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
    ret if _t6 then
    ret if _t6 then
    ret if _t7 then
    ret if _t7 then
    ret if _t8 then
    ret j  ; Δ{}
    ret k  ; Δ{k} · moves{k}
    ret kc  ; Δ{}
    ret n  ; Δ{}
    ret n  ; Δ{}
    ret n  ; Δ{}
    ret n  ; Δ{}
    ret n  ; Δ{}
    ret p  ; Δ{}
    ret rtcall axion_str_len s  ; Δ{}
    ret rtcall axion_strcat "" ""  ; Δ{} · makes String
    ret rtcall axion_strcat "selected" ""  ; Δ{_t1} · makes String
    ret rtcall axion_strcat a b  ; Δ{} · makes String
    ret rtcall axion_strcat s ""  ; Δ{} · makes String
    ret rtcall axion_substr 0 _t2 s  ; Δ{} · makes String
    ret rtcall axion_substr 0 _t3 s  ; Δ{} · makes String
    ret rtcall axion_substr 0 i line  ; Δ{} · makes String
    ret rtcall axion_substr 0 i s  ; Δ{} · makes String
    ret rtcall axion_substr 0 k s  ; Δ{} · makes String
    ret rtcall axion_substr 0 t r  ; Δ{} · makes String
    ret rtcall axion_substr 0 w s  ; Δ{} · makes String
    ret rtcall axion_substr _t1 _t4 line  ; Δ{} · makes String
    ret rtcall axion_substr _t1 _t4 s  ; Δ{} · makes String
    ret rtcall axion_substr _t1 _t4 s  ; Δ{} · makes String
    ret rtcall axion_substr _t2 _t5 s  ; Δ{} · makes String
    ret rtcall axion_substr i _t4 s  ; Δ{} · makes String
    ret s  ; Δ{}
    ret s  ; Δ{}
    ret v  ; Δ{v} · moves{v}
    ret v  ; Δ{v} · moves{v}
  ; Δ{_t0 _t1 _t2 _t3 _t4}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t11}
  ; Δ{_t11}
  ; Δ{_t1}
  ; Δ{_t27}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{_t3}
  ; Δ{_t3}
  ; Δ{_t6}
  ; Δ{_t9}
  ; Δ{_t9}
  ; Δ{a}
  ; Δ{a}
  ; Δ{a}
  ; Δ{a}
  ; Δ{cc}
  ; Δ{cc}
  ; Δ{cur}
  ; Δ{cur}
  ; Δ{cur}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{c}
  ; Δ{e v}
  ; Δ{edited olds}
  ; Δ{e}
  ; Δ{fav}
  ; Δ{fav}
  ; Δ{fav}
  ; Δ{fav}
  ; Δ{ic}
  ; Δ{ic}
  ; Δ{km}
  ; Δ{k}
  ; Δ{k}
  ; Δ{k}
  ; Δ{k}
  ; Δ{k}
  ; Δ{k}
  ; Δ{label}
  ; Δ{ln lns}
  ; Δ{ln lns}
  ; Δ{l}
  ; Δ{mc}
  ; Δ{mc}
  ; Δ{n ns rc rs}
  ; Δ{n ns rc rs}
  ; Δ{n ns}
  ; Δ{n ns}
  ; Δ{n ns}
  ; Δ{n ns}
  ; Δ{nm ty}
  ; Δ{nm}
  ; Δ{nm}
  ; Δ{nm}
  ; Δ{nm}
  ; Δ{o os rc rs}
  ; Δ{o os rc rs}
  ; Δ{o os}
  ; Δ{o os}
  ; Δ{o os}
  ; Δ{o os}
  ; Δ{o os}
  ; Δ{o os}
  ; Δ{p}
  ; Δ{r rest}
  ; Δ{rc rs}
  ; Δ{rc rs}
  ; Δ{tb}
  ; Δ{tys}
  ; Δ{tys}
  ; Δ{v}
  ; Δ{v}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{ys}
  ; Δ{ys}
  ; Δ{ys}
  ; Δ{ys}
  ; Δ{ys}
  ; Δ{ys}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t0 : List$String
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
  drop _t1 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t10 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t11 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t12 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t13 : String
  drop _t14 : String
  drop _t14 : String
  drop _t14 : String
  drop _t14 : String
  drop _t14 : String
  drop _t14 : String
  drop _t14 : String
  drop _t14 : String
  drop _t14 : String
  drop _t15 : String
  drop _t15 : String
  drop _t15 : String
  drop _t15 : String
  drop _t15 : String
  drop _t15 : String
  drop _t15 : String
  drop _t16 : String
  drop _t16 : String
  drop _t16 : String
  drop _t16 : String
  drop _t16 : String
  drop _t16 : String
  drop _t16 : String
  drop _t17 : String
  drop _t17 : String
  drop _t17 : String
  drop _t17 : String
  drop _t17 : String
  drop _t17 : String
  drop _t17 : String
  drop _t18 : String
  drop _t18 : String
  drop _t18 : String
  drop _t18 : String
  drop _t19 : String
  drop _t19 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t20 : String
  drop _t20 : String
  drop _t21 : String
  drop _t22 : String
  drop _t23 : String
  drop _t24 : String
  drop _t25 : String
  drop _t26 : String
  drop _t27 : String
  drop _t3 : List$String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t3 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t5 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t6 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t7 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop _t9 : String
  drop c : String
  drop news : List$String
  drop pat : String
  drop q : String
  drop rng : String
  drop sed : String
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
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let $aliascopy0 = x  ; Δ{}
  let _d1000000 = call </> _t0 _t4  ; Δ{_t0 _t4} · makes String
  let _d1000000 = call </> cwd _t0  ; Δ{_t0} · makes String
  let _d1000000 = call </> cwd _t1  ; Δ{_t1} · makes String
  let _d1000000 = call absPath _t0  ; Δ{_t0} · makes String
  let _d1000000 = call buildInfo _t2 _t5 _t8 _t10 tabs  ; Δ{_t10 _t2 _t5 _t8} · makes String
  let _d1000000 = call bulkCheckRun olds news _t0  ; Δ{_t0} · makes String
  let _d1000000 = call bulkCheckRun$own0 olds news _t0  ; Δ{_t0} · makes String
  let _d1000000 = call bulkCheckRun$own0_1 olds news _t0  ; Δ{_t0} · makes String
  let _d1000000 = call bulkCheckRun$own1 olds news _t0  ; Δ{_t0} · makes String
  let _d1000000 = call captureMeta cwd start _t2  ; Δ{_t2}
  let _d1000000 = call colsOf _t0  ; Δ{_t0}
  let _d1000000 = call confirmYes _t0  ; Δ{_t0}
  let _d1000000 = call csi _t2  ; Δ{_t2} · makes String
  let _d1000000 = call dirPrevGo$own2 _t0 _t1 _t3 1 px pw poff ph  ; Δ{_t0 _t1 _t3} · moves{_t3} · makes String
  let _d1000000 = call enterOrYes _t0  ; Δ{_t0}
  let _d1000000 = call foldl$String$List$String _t0 acc _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _d1000000 = call foldl$String$List$String _t0 acc _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _d1000000 = call gotoDir cwd _t0 sel marked prog hidden rows  ; Δ{_t0}
  let _d1000000 = call gotoTo cwd sel marked prog hidden rows _t2  ; Δ{_t2}
  let _d1000000 = call gotoTo cwd sel marked prog hidden rows _t3  ; Δ{_t3}
  let _d1000000 = call gotoTo cwd sel marked prog hidden rows _t3  ; Δ{_t3}
  let _d1000000 = call hoverFor path _t1 _t3  ; Δ{_t1 _t3}
  let _d1000000 = call length _t0  ; Δ{_t0}
  let _d1000000 = call length _t1  ; Δ{_t1}
  let _d1000000 = call lines _t1  ; Δ{_t1} · makes List$String
  let _d1000000 = call lscScan lsc pat 0 _t0 _t1  ; Δ{pat} · makes String
  let _d1000000 = call lscVal _t1 k  ; Δ{_t1} · makes String
  let _d1000000 = call lscVal lsc _t1  ; Δ{_t1} · makes String
  let _d1000000 = call maybe$Int$Int d _t0 m  ; Δ{_t0}
  let _d1000000 = call paint _t0 _t1  ; Δ{_t0 _t1} · makes String
  let _d1000000 = call paint _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _d1000000 = call paint col _t3  ; Δ{_t3} · makes String
  let _d1000000 = call paneOr path px pw ph mime poff hidden _t1  ; Δ{_t1} · makes String
  let _d1000000 = call readFileTrim _t0  ; Δ{_t0} · makes String
  let _d1000000 = call reloop _t0 0 marked prog hidden rows  ; Δ{_t0}
  let _d1000000 = call reloop _t0 0 marked prog hidden rows  ; Δ{_t0}
  let _d1000000 = call rootIfEmpty _t0  ; Δ{_t0} · makes String
  let _d1000000 = call selMimeOf _t0  ; Δ{_t0} · makes String
  let _d1000000 = call seqStarts _t0 acc  ; Δ{_t0}
  let _d1000000 = call stripSlash _t1  ; Δ{_t1} · makes String
  let _d1000000 = call tabBarPick _t3 _t4  ; Δ{_t3} · makes String
  let _d1000000 = call tabGoResult cwd sel marked prog hidden rows _t5  ; Δ{_t5}
  let _d1000000 = call trim _t1  ; Δ{_t1} · makes String
  let _d1000000 = call trim _t1  ; Δ{_t1} · makes String
  let _d1000000 = call trim _t1  ; Δ{_t1} · makes String
  let _d1000000 = call trim _t1  ; Δ{_t1} · makes String
  let _d1000000 = call trim _t1  ; Δ{_t1} · makes String
  let _d1000000 = call trim _t1  ; Δ{_t1} · makes String
  let _d1000000 = call trim _t3  ; Δ{_t3} · makes String
  let _d1000000 = call trim _t3  ; Δ{_t3} · makes String
  let _d1000000 = call trim _t3  ; Δ{_t3} · makes String
  let _d1000000 = call trim _t3  ; Δ{_t3} · makes String
  let _d1000000 = call trim _t3  ; Δ{_t3} · makes String
  let _d1000000 = call trim _t5  ; Δ{_t5} · makes String
  let _d1000000 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_strcat "  " _t3  ; Δ{_t3} · makes String
  let _d1000000 = rtcall axion_strcat "  axfm — key bindings\n\n" _t14  ; Δ{_t14} · makes String
  let _d1000000 = rtcall axion_strcat " [" _t7  ; Δ{_t7} · makes String
  let _d1000000 = rtcall axion_strcat " | tail -n +" _t4  ; Δ{_t4} · makes String
  let _d1000000 = rtcall axion_strcat "'" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "(" _t5  ; Δ{_t5} · makes String
  let _d1000000 = rtcall axion_strcat "/tmp/axfm-bulk-" _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "; do b=${src##*/}; dest=\"$d/$b\"; if [ -e \"$dest\" ] || [ -L \"$dest\" ]; then " _t5  ; Δ{_t5} · makes String
  let _d1000000 = rtcall axion_strcat "L=" _t8  ; Δ{_t8} · makes String
  let _d1000000 = rtcall axion_strcat "P=" _t10  ; Δ{_t10} · makes String
  let _d1000000 = rtcall axion_strcat "P=" _t12  ; Δ{_t12} · makes String
  let _d1000000 = rtcall axion_strcat "[ -s \"$HOME/.cache/axfm/cell\" ] && exit 0; " _t4  ; Δ{_t4} · makes String
  let _d1000000 = rtcall axion_strcat "\n" _t7  ; Δ{_t7} · makes String
  let _d1000000 = rtcall axion_strcat "bat --color=always --style=plain --paging=never --line-range " _t20  ; Δ{_t20} · makes String
  let _d1000000 = rtcall axion_strcat "cd " _t8  ; Δ{_t8} · makes String
  let _d1000000 = rtcall axion_strcat "cd " _t8  ; Δ{_t8} · makes String
  let _d1000000 = rtcall axion_strcat "cfg=" _t6  ; Δ{_t6} · makes String
  let _d1000000 = rtcall axion_strcat "cfg=" _t6  ; Δ{_t6} · makes String
  let _d1000000 = rtcall axion_strcat "cfg=" _t6  ; Δ{_t6} · makes String
  let _d1000000 = rtcall axion_strcat "cfg=" _t6  ; Δ{_t6} · makes String
  let _d1000000 = rtcall axion_strcat "cfg=" _t8  ; Δ{_t8} · makes String
  let _d1000000 = rtcall axion_strcat "cw=7; ch=14; [ -r \"$HOME/.cache/axfm/cell\" ] && read cw ch < \"$HOME/.cache/axfm/cell\"; W=$(( " _t4  ; Δ{_t4} · makes String
  let _d1000000 = rtcall axion_strcat "d=" _t11  ; Δ{_t11} · makes String
  let _d1000000 = rtcall axion_strcat "d=" _t18  ; Δ{_t18} · makes String
  let _d1000000 = rtcall axion_strcat "f=" _t10  ; Δ{_t10} · makes String
  let _d1000000 = rtcall axion_strcat "f=" _t9  ; Δ{_t9} · makes String
  let _d1000000 = rtcall axion_strcat "f=" _t9  ; Δ{_t9} · makes String
  let _d1000000 = rtcall axion_strcat "ffmpeg -nostdin -v quiet -y -skip_frame nokey -ss " _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "for src in " _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "kitten icat --clear --stdin=no --scale-up --place=" _t10  ; Δ{_t10} · makes String
  let _d1000000 = rtcall axion_strcat "km=" _t27  ; Δ{_t27} · makes String
  let _d1000000 = rtcall axion_strcat "l=\"$HOME/.cache/axfm/trashlog\"; [ -s \"$l\" ] || exit 0; last=$(tail -n1 \"$l\"); t=$(printf '\\t'); dest=${last%%$t*}; orig=${last#*$t}; rc=0; if [ -e \"$dest\" ]; then mkdir -p \"${orig%/*}\" && mv -- \"$dest\" \"$orig\" || rc=1; fi; sed -i '$ d' \"$l\"; exit $rc" _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "m=$(file -bL --mime-type \"$src\" 2>/dev/null); case \"$m\" in video/*) " _t13  ; Δ{_t13} · makes String
  let _d1000000 = rtcall axion_strcat "m=$(file -bL --mime-type \"$src\" 2>/dev/null); case \"$m\" in video/*) " _t4  ; Δ{_t4} · makes String
  let _d1000000 = rtcall axion_strcat "o=''; [ -r \"$HOME/.cache/axfm/sort\" ] && read o < \"$HOME/.cache/axfm/sort\" 2>/dev/null; fq=''; [ -r \"$HOME/.cache/axfm/filter\" ] && read fq < \"$HOME/.cache/axfm/filter\" 2>/dev/null; " _t4  ; Δ{_t4} · makes String
  let _d1000000 = rtcall axion_strcat "printf '\\033[" _t5  ; Δ{_t5} · makes String
  let _d1000000 = rtcall axion_strcat "t=0; test -t 1 && t=1; r=''; k=0; case \"$TERM\" in *kitty*) k=1 ;; esac; [ -n \"$KITTY_WINDOW_ID\" ] && k=1; " _t3  ; Δ{_t3} · makes String
  let _d1000000 = rtcall axion_strcat "th=\"$HOME/.cache/axfm/thumb/$(printf %s \"$src\"|md5sum|cut -c1-32)." _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "timeout 3 sh -c " _t5  ; Δ{_t5} · makes String
  let _d1000000 = rtcall axion_strcat "trash " _t1  ; Δ{_t1} · makes String
  let _d1000000 = rtcall axion_strcat "{ bsdtar -tf " _t7  ; Δ{_t7} · makes String
  let _d1000000 = rtcall axion_strcat "{ ffmpegthumbnailer -i \"$src\" -o \"$th.$$.jpg\" -s 960 -t 10% 2>/dev/null || { " _t4  ; Δ{_t4} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/axfm.d"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/bookmarks"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/caps"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/colors"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/err"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/filter"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/hover"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/icons"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/keymap"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/lastq"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/meta"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/pending"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/previews"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/settings"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/sort"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/tabi"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/tabs"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.cache/axfm/types"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.config/axfm/config.lua"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 "/.local/share/axfm/trash"  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t5  ; Δ{_t0 _t5} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t5  ; Δ{_t0 _t5} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t5  ; Δ{_t0 _t5} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t8  ; Δ{_t0 _t8} · makes String
  let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t14  ; Δ{_t1 _t14} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t17  ; Δ{_t1 _t17} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3} · makes String
  let _d1000000 = rtcall axion_strcat _t2 _t10  ; Δ{_t10 _t2} · makes String
  let _d1000000 = rtcall axion_strcat _t2 _t7  ; Δ{_t2 _t7} · makes String
  let _d1000000 = rtcall axion_strcat _t3 _t7  ; Δ{_t3 _t7} · makes String
  let _d1000000 = rtcall axion_strcat _t4 _t17  ; Δ{_t17 _t4} · makes String
  let _d1000000 = rtcall axion_strcat _t5 _t18  ; Δ{_t18 _t5} · makes String
  let _d1000000 = rtcall axion_strcat c _t2  ; Δ{_t2 c} · makes String
  let _d1000000 = rtcall axion_system _t0  ; Δ{_t0}
  let _d1000000 = rtcall axion_system _t0  ; Δ{_t0}
  let _d1000000 = rtcall axion_system _t17  ; Δ{_t17}
  let _d1000000 = rtcall axion_system _t2  ; Δ{_t2}
  let _d1000000 = rtcall axion_system _t5  ; Δ{_t5}
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = + b 1  ; Δ{}
  let _t0 = + i 1  ; Δ{}
  let _t0 = + i 1  ; Δ{}
  let _t0 = + i plen  ; Δ{}
  let _t0 = + mx t  ; Δ{}
  let _t0 = + poff 1  ; Δ{}
  let _t0 = + poff 1  ; Δ{}
  let _t0 = + sel 1  ; Δ{}
  let _t0 = + sel 1  ; Δ{}
  let _t0 = - 0 1  ; Δ{}
  let _t0 = - 0 1  ; Δ{}
  let _t0 = - j i  ; Δ{}
  let _t0 = - j i  ; Δ{}
  let _t0 = - rows 3  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < k 0  ; Δ{}
  let _t0 = < k 0  ; Δ{}
  let _t0 = < k 0  ; Δ{}
  let _t0 = < rel 0  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = == c 32  ; Δ{}
  let _t0 = == code 0  ; Δ{}
  let _t0 = == code 0  ; Δ{}
  let _t0 = == fails 0  ; Δ{}
  let _t0 = == hidden 1  ; Δ{nm}
  let _t0 = == hidden 1  ; Δ{}
  let _t0 = == i 0  ; Δ{}
  let _t0 = == i sel  ; Δ{}
  let _t0 = == i sel  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == spawn 1  ; Δ{}
  let _t0 = == st 3  ; Δ{}
  let _t0 = > h 2  ; Δ{}
  let _t0 = > i 0  ; Δ{}
  let _t0 = > i 0  ; Δ{}
  let _t0 = > i 0  ; Δ{}
  let _t0 = > i hi  ; Δ{}
  let _t0 = > i lim  ; Δ{}
  let _t0 = > j 0  ; Δ{}
  let _t0 = > n 0  ; Δ{}
  let _t0 = > n 0  ; Δ{}
  let _t0 = > r mx  ; Δ{}
  let _t0 = call /=$String t "~"  ; Δ{}
  let _t0 = call <=$Int i 0  ; Δ{}
  let _t0 = call <=$Int idx 0  ; Δ{}
  let _t0 = call <=$Int left 0  ; Δ{}
  let _t0 = call <=$Int n 0  ; Δ{}
  let _t0 = call <=$Int total mx  ; Δ{}
  let _t0 = call >=$Int a 0  ; Δ{}
  let _t0 = call >=$Int a 0  ; Δ{}
  let _t0 = call >=$Int a 0  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call >=$Int c 65  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int j n  ; Δ{}
  let _t0 = call baseName path  ; Δ{} · makes String
  let _t0 = call buildConfigGuard  ; Δ{} · makes String
  let _t0 = call bulkProblem olds news  ; Δ{} · makes String
  let _t0 = call bulkProblem olds news  ; Δ{} · makes String
  let _t0 = call bulkProblem olds news  ; Δ{} · makes String
  let _t0 = call bulkProblem olds news  ; Δ{} · makes String
  let _t0 = call bulkStash olds news tag 0  ; Δ{} · makes List$Int
  let _t0 = call bulkStash olds news tag 0  ; Δ{} · makes List$Int
  let _t0 = call bulkStash olds news tag 0  ; Δ{} · makes List$Int
  let _t0 = call bulkStash olds news tag 0  ; Δ{} · makes List$Int
  let _t0 = call capLine 0  ; Δ{} · makes String
  let _t0 = call capsFile 0  ; Δ{} · makes String
  let _t0 = call capsFile 0  ; Δ{} · makes String
  let _t0 = call catOf ext  ; Δ{} · makes String
  let _t0 = call catOf ext  ; Δ{} · makes String
  let _t0 = call cdFile 0  ; Δ{} · makes String
  let _t0 = call classifyNow cwd hidden  ; Δ{}
  let _t0 = call classifyNow cwd hidden  ; Δ{}
  let _t0 = call clipGoParts s i n vis w  ; Δ{} · makes List$String
  let _t0 = call cmdLine "filter> " rows cwd  ; Δ{} · makes String
  let _t0 = call cmdLine "go to dir: " rows cwd  ; Δ{} · makes String
  let _t0 = call cmdLine "mkdir: " rows cwd  ; Δ{} · makes String
  let _t0 = call cmdLine "mkfile: " rows cwd  ; Δ{} · makes String
  let _t0 = call colorsFile 0  ; Δ{} · makes String
  let _t0 = call configFile 0  ; Δ{} · makes String
  let _t0 = call configFile 0  ; Δ{} · makes String
  let _t0 = call configFile 0  ; Δ{} · makes String
  let _t0 = call configFile 0  ; Δ{} · makes String
  let _t0 = call configFile 0  ; Δ{} · makes String
  let _t0 = call confirmKey "jump to mark: " rows  ; Δ{} · makes String
  let _t0 = call confirmKey "set mark (letter): " rows  ; Δ{} · makes String
  let _t0 = call confirmKey prompt rows  ; Δ{} · makes String
  let _t0 = call confirmKey prompt rows  ; Δ{} · makes String
  let _t0 = call confirmYes k  ; Δ{}
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call countLines raw  ; Δ{}
  let _t0 = call csi "2J"  ; Δ{} · makes String
  let _t0 = call csi "?1049h"  ; Δ{} · makes String
  let _t0 = call csi "?25h"  ; Δ{} · makes String
  let _t0 = call dirName o  ; Δ{} · makes String
  let _t0 = call dirName p  ; Δ{} · makes String
  let _t0 = call dirName s  ; Δ{} · makes String
  let _t0 = call drawRowsParts lsc icfg win tys row sel marked prog cwd listW prev  ; Δ{} · makes List$String
  let _t0 = call drawRowsParts$own2 lsc icfg win tys row sel marked prog cwd listW prev  ; Δ{} · makes List$String
  let _t0 = call drawRowsParts$own2_3 lsc icfg win tys row sel marked prog cwd listW prev  ; Δ{} · makes List$String
  let _t0 = call drawRowsParts$own3 lsc icfg win tys row sel marked prog cwd listW prev  ; Δ{} · makes List$String
  let _t0 = call dup acc  ; Δ{} · makes String
  let _t0 = call dup init  ; Δ{} · makes String
  let _t0 = call entriesRaw cwd hidden  ; Δ{} · makes List$String
  let _t0 = call entriesRaw cwd hidden  ; Δ{} · makes List$String
  let _t0 = call entriesRaw cwd hidden  ; Δ{} · makes List$String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "HOME" "."  ; Δ{} · makes String
  let _t0 = call envOr "OLDPWD" "."  ; Δ{} · makes String
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = call eq$String x y  ; Δ{}
  let _t0 = call errFile 0  ; Δ{} · makes String
  let _t0 = call errRedir  ; Δ{} · makes String
  let _t0 = call esc  ; Δ{} · makes String
  let _t0 = call esc  ; Δ{} · makes String
  let _t0 = call ffFrame "10"  ; Δ{} · makes String
  let _t0 = call filterFile 0  ; Δ{} · makes String
  let _t0 = call filterFile 0  ; Δ{} · makes String
  let _t0 = call hasImgTool 0  ; Δ{}
  let _t0 = call hasInfix "zip" m  ; Δ{}
  let _t0 = call hasPrefix "!!" item  ; Δ{}
  let _t0 = call hasPrefix "&" act  ; Δ{}
  let _t0 = call hasPrefix "image/" mime  ; Δ{}
  let _t0 = call hasPrefix "inode/directory" mime  ; Δ{}
  let _t0 = call hasSuffix "/" s  ; Δ{}
  let _t0 = call hasSuffix "/" y  ; Δ{}
  let _t0 = call hoverFile 0  ; Δ{} · makes String
  let _t0 = call hoverFile 0  ; Δ{} · makes String
  let _t0 = call hoverStop 0  ; Δ{}
  let _t0 = call hoverStop 0  ; Δ{}
  let _t0 = call hoverStop 0  ; Δ{}
  let _t0 = call hoverStop 0  ; Δ{}
  let _t0 = call iconsFile 0  ; Δ{} · makes String
  let _t0 = call imageExts  ; Δ{} · makes List$String
  let _t0 = call imageExts  ; Δ{} · makes List$String
  let _t0 = call imageExts  ; Δ{} · makes List$String
  let _t0 = call imgClearSeq  ; Δ{} · makes String
  let _t0 = call infoSize info  ; Δ{} · makes String
  let _t0 = call infoSize info  ; Δ{} · makes String
  let _t0 = call isDirPath dest  ; Δ{}
  let _t0 = call isProperPrefix km acc  ; Δ{}
  let _t0 = call joinPathsParts cwd xs  ; Δ{} · makes List$String
  let _t0 = call joinPathsParts$own1 cwd xs  ; Δ{} · makes List$String
  let _t0 = call keymapFile 0  ; Δ{} · makes String
  let _t0 = call keymapFile 0  ; Δ{} · makes String
  let _t0 = call kmKey y  ; Δ{} · makes String
  let _t0 = call lastqFile 0  ; Δ{} · makes String
  let _t0 = call lastqFile 0  ; Δ{} · makes String
  let _t0 = call length olds  ; Δ{}
  let _t0 = call length olds  ; Δ{}
  let _t0 = call length olds  ; Δ{}
  let _t0 = call length olds  ; Δ{}
  let _t0 = call length olds  ; Δ{}
  let _t0 = call lineAt cur 0  ; Δ{} · makes String
  let _t0 = call lineAt raw sel  ; Δ{} · makes String
  let _t0 = call lineAt raw sel  ; Δ{} · makes String
  let _t0 = call lineOffset s start  ; Δ{}
  let _t0 = call lines content  ; Δ{} · makes List$String
  let _t0 = call lines info  ; Δ{} · makes List$String
  let _t0 = call lines info  ; Δ{} · makes List$String
  let _t0 = call lines info  ; Δ{} · makes List$String
  let _t0 = call lines info  ; Δ{} · makes List$String
  let _t0 = call lines info  ; Δ{} · makes List$String
  let _t0 = call lines info  ; Δ{} · makes List$String
  let _t0 = call lines km  ; Δ{} · makes List$String
  let _t0 = call lines m  ; Δ{} · makes List$String
  let _t0 = call lines m  ; Δ{} · makes List$String
  let _t0 = call lines m  ; Δ{} · makes List$String
  let _t0 = call lines m  ; Δ{} · makes List$String
  let _t0 = call lines raw  ; Δ{} · makes List$String
  let _t0 = call lines raw  ; Δ{} · makes List$String
  let _t0 = call lines raw  ; Δ{} · makes List$String
  let _t0 = call lines raw  ; Δ{} · makes List$String
  let _t0 = call lines raw  ; Δ{} · makes List$String
  let _t0 = call lines rdt  ; Δ{} · makes List$String
  let _t0 = call listHome  ; Δ{} · makes String
  let _t0 = call listSep s  ; Δ{}
  let _t0 = call listWidth cols  ; Δ{}
  let _t0 = call lsCmd cwd hidden  ; Δ{} · makes String
  let _t0 = call lsColors 0  ; Δ{} · makes String
  let _t0 = call lscEnd s j n  ; Δ{}
  let _t0 = call markCount marked  ; Δ{}
  let _t0 = call markCount marked  ; Δ{}
  let _t0 = call markCount marked  ; Δ{}
  let _t0 = call markCount marked  ; Δ{}
  let _t0 = call markCount marked  ; Δ{}
  let _t0 = call markCount marked  ; Δ{}
  let _t0 = call markCount paths  ; Δ{}
  let _t0 = call markedHas m p  ; Δ{}
  let _t0 = call markedHas marked full  ; Δ{}
  let _t0 = call markedHas marked full  ; Δ{}
  let _t0 = call metaFile 0  ; Δ{} · makes String
  let _t0 = call metaFile 0  ; Δ{} · makes String
  let _t0 = call metaStampOk cwd start  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call onTty 0  ; Δ{}
  let _t0 = call onTty 0  ; Δ{}
  let _t0 = call onTty 0  ; Δ{}
  let _t0 = call onTty 0  ; Δ{}
  let _t0 = call paneW cols  ; Δ{}
  let _t0 = call paneW cols  ; Δ{}
  let _t0 = call paneX cols  ; Δ{}
  let _t0 = call pathMissing n  ; Δ{}
  let _t0 = call pendingFile 0  ; Δ{} · makes String
  let _t0 = call pendingFile 0  ; Δ{} · makes String
  let _t0 = call pendingFile 0  ; Δ{} · makes String
  let _t0 = call permGoParts p i  ; Δ{} · makes List$String
  let _t0 = call pickRenderer 0  ; Δ{} · makes String
  let _t0 = call pickRenderer 0  ; Δ{} · makes String
  let _t0 = call pickRenderer 0  ; Δ{} · makes String
  let _t0 = call pickRenderer 0  ; Δ{} · makes String
  let _t0 = call prefetch cwd sel rows raw cols  ; Δ{}
  let _t0 = call previewOn cols  ; Δ{tys}
  let _t0 = call previewOn cols  ; Δ{tys}
  let _t0 = call previewRules 0  ; Δ{} · makes String
  let _t0 = call previewRules 0  ; Δ{} · makes String
  let _t0 = call previewsFile 0  ; Δ{} · makes String
  let _t0 = call qlGoParts xs  ; Δ{} · makes List$String
  let _t0 = call qlGoParts$own0 xs  ; Δ{} · makes List$String
  let _t0 = call readInt key  ; Δ{} · makes Maybe$Int
  let _t0 = call readMainKeyTO 500  ; Δ{} · makes String
  let _t0 = call relNames cwd marked  ; Δ{} · makes String
  let _t0 = call restoreCmd 0  ; Δ{} · makes String
  let _t0 = call scrollStep rows  ; Δ{}
  let _t0 = call scrollStep rows  ; Δ{}
  let _t0 = call selName cwd hidden sel  ; Δ{} · makes String
  let _t0 = call selPath cwd hidden sel  ; Δ{} · makes String
  let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t0 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t0 = call sepGoParts col r mx  ; Δ{} · makes List$String
  let _t0 = call setting "cursor"  ; Δ{} · makes String
  let _t0 = call setting "statusbar"  ; Δ{} · makes String
  let _t0 = call settingsFile 0  ; Δ{} · makes String
  let _t0 = call settleMeta cwd sel rows raw  ; Δ{}
  let _t0 = call settleMeta cwd sel rows raw  ; Δ{}
  let _t0 = call shEscParts s i n  ; Δ{} · makes List$String
  let _t0 = call shQuote cwd  ; Δ{} · makes String
  let _t0 = call shQuote cwd  ; Δ{} · makes String
  let _t0 = call shQuote cwd  ; Δ{} · makes String
  let _t0 = call shQuote cwd  ; Δ{} · makes String
  let _t0 = call shQuote cwd  ; Δ{} · makes String
  let _t0 = call shQuote cwd  ; Δ{} · makes String
  let _t0 = call shQuote d  ; Δ{} · makes String
  let _t0 = call shQuote letter  ; Δ{} · makes String
  let _t0 = call shQuote p  ; Δ{} · makes String
  let _t0 = call shQuote p  ; Δ{} · makes String
  let _t0 = call shQuote p  ; Δ{} · makes String
  let _t0 = call shQuote p  ; Δ{} · makes String
  let _t0 = call shQuote path  ; Δ{} · makes String
  let _t0 = call shQuote path  ; Δ{} · makes String
  let _t0 = call shQuote path  ; Δ{} · makes String
  let _t0 = call shQuote path  ; Δ{} · makes String
  let _t0 = call shQuote path  ; Δ{} · makes String
  let _t0 = call shQuote path  ; Δ{} · makes String
  let _t0 = call sixelKey pwc phc  ; Δ{} · makes String
  let _t0 = call sortFile 0  ; Δ{} · makes String
  let _t0 = call spGoParts cmd rep i  ; Δ{} · makes List$String
  let _t0 = call spaceBack s i  ; Δ{}
  let _t0 = call splitMin  ; Δ{}
  let _t0 = call stCwdSgr  ; Δ{} · makes String
  let _t0 = call stPosSgr  ; Δ{} · makes String
  let _t0 = call startDirRaw a  ; Δ{} · makes String
  let _t0 = call stripSlash raw  ; Δ{} · makes String
  let _t0 = call stripSlash y  ; Δ{} · makes String
  let _t0 = call syncTab cwd  ; Δ{}
  let _t0 = call syncTab cwd  ; Δ{}
  let _t0 = call syncTabCmd cwd  ; Δ{} · makes String
  let _t0 = call t2nParts s i  ; Δ{} · makes List$String
  let _t0 = call tabBarGoParts xs ai k  ; Δ{} · makes List$String
  let _t0 = call tabBarGoParts$own0 xs ai k  ; Δ{} · makes List$String
  let _t0 = call tabCloseCmd 0  ; Δ{} · makes String
  let _t0 = call tabGoCmd delta  ; Δ{} · makes String
  let _t0 = call tabNewCmd cwd  ; Δ{} · makes String
  let _t0 = call tabiFile 0  ; Δ{} · makes String
  let _t0 = call tabsFile 0  ; Δ{} · makes String
  let _t0 = call tabsFile 0  ; Δ{} · makes String
  let _t0 = call tabsFile 0  ; Δ{} · makes String
  let _t0 = call tabsFile 0  ; Δ{} · makes String
  let _t0 = call thumbPath "jpg"  ; Δ{} · makes String
  let _t0 = call thumbPath "png"  ; Δ{} · makes String
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call topRow 0  ; Δ{}
  let _t0 = call trimStart s 0  ; Δ{}
  let _t0 = call typesFile 0  ; Δ{} · makes String
  let _t0 = call userCmd cwd raw sel cmd  ; Δ{} · makes String
  let _t0 = call videoThumbVar  ; Δ{} · makes String
  let _t0 = call videoThumbVar  ; Δ{} · makes String
  let _t0 = call windowGo cwd raw lo hi  ; Δ{} · makes List$String
  let _t0 = call words s  ; Δ{} · makes List$String
  let _t0 = call words sz  ; Δ{} · makes List$String
  let _t0 = call writeCapsCmd  ; Δ{} · makes String
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$1  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_rand_hex 8  ; Δ{} · makes String
  let _t0 = rtcall axion_rename t o  ; Δ{}
  let _t0 = rtcall axion_run "stty size"  ; Δ{} · makes String
  let _t0 = rtcall axion_run "stty size"  ; Δ{} · makes String
  let _t0 = rtcall axion_stdin_closed 0  ; Δ{}
  let _t0 = rtcall axion_str_at 0 ln  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_at i s  ; Δ{}
  let _t0 = rtcall axion_str_cmp a "down"  ; Δ{}
  let _t0 = rtcall axion_str_cmp a b  ; Δ{}
  let _t0 = rtcall axion_str_cmp b "A"  ; Δ{}
  let _t0 = rtcall axion_str_cmp b1 "["  ; Δ{}
  let _t0 = rtcall axion_str_cmp b2 "D"  ; Δ{}
  let _t0 = rtcall axion_str_cmp c "file"  ; Δ{c}
  let _t0 = rtcall axion_str_cmp dest src  ; Δ{}
  let _t0 = rtcall axion_str_cmp k ""  ; Δ{}
  let _t0 = rtcall axion_str_cmp k ""  ; Δ{}
  let _t0 = rtcall axion_str_cmp k "y"  ; Δ{}
  let _t0 = rtcall axion_str_cmp key ""  ; Δ{}
  let _t0 = rtcall axion_str_cmp key ""  ; Δ{}
  let _t0 = rtcall axion_str_cmp key "j"  ; Δ{}
  let _t0 = rtcall axion_str_cmp m "*"  ; Δ{}
  let _t0 = rtcall axion_str_cmp nm "~"  ; Δ{}
  let _t0 = rtcall axion_str_cmp prog "cp -R"  ; Δ{}
  let _t0 = rtcall axion_str_cmp prog "mv"  ; Δ{}
  let _t0 = rtcall axion_str_cmp prog "trash"  ; Δ{}
  let _t0 = rtcall axion_str_cmp prog "trash"  ; Δ{}
  let _t0 = rtcall axion_str_cmp s "-S"  ; Δ{}
  let _t0 = rtcall axion_str_cmp ty "d"  ; Δ{}
  let _t0 = rtcall axion_str_cmp ty "d"  ; Δ{}
  let _t0 = rtcall axion_str_cmp ty "d"  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_len a  ; Δ{a}
  let _t0 = rtcall axion_str_len a  ; Δ{}
  let _t0 = rtcall axion_str_len acc  ; Δ{}
  let _t0 = rtcall axion_str_len acc  ; Δ{}
  let _t0 = rtcall axion_str_len act  ; Δ{}
  let _t0 = rtcall axion_str_len act  ; Δ{}
  let _t0 = rtcall axion_str_len b  ; Δ{}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len c  ; Δ{c}
  let _t0 = rtcall axion_str_len cc  ; Δ{cc}
  let _t0 = rtcall axion_str_len cmd  ; Δ{}
  let _t0 = rtcall axion_str_len comp  ; Δ{}
  let _t0 = rtcall axion_str_len cur  ; Δ{}
  let _t0 = rtcall axion_str_len d  ; Δ{}
  let _t0 = rtcall axion_str_len d  ; Δ{}
  let _t0 = rtcall axion_str_len dest  ; Δ{}
  let _t0 = rtcall axion_str_len icfg  ; Δ{nm ty}
  let _t0 = rtcall axion_str_len icfg  ; Δ{}
  let _t0 = rtcall axion_str_len k  ; Δ{k}
  let _t0 = rtcall axion_str_len k  ; Δ{k}
  let _t0 = rtcall axion_str_len k  ; Δ{}
  let _t0 = rtcall axion_str_len k  ; Δ{}
  let _t0 = rtcall axion_str_len k  ; Δ{}
  let _t0 = rtcall axion_str_len kc  ; Δ{}
  let _t0 = rtcall axion_str_len key  ; Δ{}
  let _t0 = rtcall axion_str_len key  ; Δ{}
  let _t0 = rtcall axion_str_len key  ; Δ{}
  let _t0 = rtcall axion_str_len l  ; Δ{l}
  let _t0 = rtcall axion_str_len letter  ; Δ{}
  let _t0 = rtcall axion_str_len letter  ; Δ{}
  let _t0 = rtcall axion_str_len ln  ; Δ{}
  let _t0 = rtcall axion_str_len lsc  ; Δ{pat}
  let _t0 = rtcall axion_str_len nm  ; Δ{}
  let _t0 = rtcall axion_str_len nm  ; Δ{}
  let _t0 = rtcall axion_str_len old  ; Δ{}
  let _t0 = rtcall axion_str_len p  ; Δ{p}
  let _t0 = rtcall axion_str_len p  ; Δ{}
  let _t0 = rtcall axion_str_len p  ; Δ{}
  let _t0 = rtcall axion_str_len p  ; Δ{}
  let _t0 = rtcall axion_str_len problem  ; Δ{}
  let _t0 = rtcall axion_str_len problem  ; Δ{}
  let _t0 = rtcall axion_str_len problem  ; Δ{}
  let _t0 = rtcall axion_str_len problem  ; Δ{}
  let _t0 = rtcall axion_str_len prog  ; Δ{}
  let _t0 = rtcall axion_str_len q  ; Δ{}
  let _t0 = rtcall axion_str_len q  ; Δ{}
  let _t0 = rtcall axion_str_len q  ; Δ{}
  let _t0 = rtcall axion_str_len r  ; Δ{}
  let _t0 = rtcall axion_str_len rules  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len sortf  ; Δ{}
  let _t0 = rtcall axion_str_len sortf  ; Δ{}
  let _t0 = rtcall axion_str_len t  ; Δ{}
  let _t0 = rtcall axion_str_len tb  ; Δ{tb}
  let _t0 = rtcall axion_str_len v  ; Δ{v}
  let _t0 = rtcall axion_str_len v  ; Δ{v}
  let _t0 = rtcall axion_str_len y  ; Δ{}
  let _t0 = rtcall axion_str_len y  ; Δ{}
  let _t0 = rtcall axion_strcat "  keys are remappable in ~/.config/axfm/config.lua\n\n" "  press any key to close"  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat "*." ext  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat "*." ext  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat "FFF_FAV" key  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat "[ -n \"${1:-}\" ] && [ -n \"${2:-}\" ] || exit 0; sz=$(stty size <&3 2>/dev/null); rr=${sz%% *}; cc=${sz##* }; " "[ \"${rr:-0}\" -gt 0 ] && [ \"${cc:-0}\" -gt 0 ] || exit 0; cw=$(( $2 / cc )); ch=$(( $1 / rr )); [ \"$cw\" -gt 0 ] && [ \"$ch\" -gt 0 ] || exit 0; printf '%s %s' \"$cw\" \"$ch\" > \"$HOME/.cache/axfm/cell\""  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat "\n" tabs  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat "ic.*." ext  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat body "; done >/dev/null 2>&1 &"  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat c "m"  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat ext "\"; mkdir -p \"${th%/*}\"; "  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat ss " -an -sn -dn -i \"$src\" -frames:v 1 -vf 'scale=960:960:force_original_aspect_ratio=decrease' -q:v 3 \"$th.$$.jpg\""  ; Δ{} · makes String
  let _t0 = rtcall axion_substr 0 a s  ; Δ{} · makes String
  let _t0 = showInt n  ; Δ{} · makes String
  let _t0 = showInt num  ; Δ{} · makes String
  let _t0 = showInt pw  ; Δ{} · makes String
  let _t0 = showInt pwc  ; Δ{} · makes String
  let _t0 = showInt rows  ; Δ{} · makes String
  let _t0 = showInt rows  ; Δ{} · makes String
  let _t0 = showInt rows  ; Δ{} · makes String
  let _t0 = showInt rows  ; Δ{} · makes String
  let _t0 = showInt rows  ; Δ{} · makes String
  let _t0 = showInt rows  ; Δ{} · makes String
  let _t1 = + sel 4  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = - _t0 j  ; Δ{}
  let _t1 = - cols _t0  ; Δ{}
  let _t1 = - w _t0  ; Δ{c}
  let _t1 = < _t0 1  ; Δ{}
  let _t1 = < i _t0  ; Δ{}
  let _t1 = < i _t0  ; Δ{}
  let _t1 = < p 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{a}
  let _t1 = == _t0 0  ; Δ{c}
  let _t1 = == _t0 0  ; Δ{c}
  let _t1 = == _t0 0  ; Δ{k}
  let _t1 = == _t0 0  ; Δ{l}
  let _t1 = == _t0 0  ; Δ{nm ty}
  let _t1 = == _t0 0  ; Δ{p}
  let _t1 = == _t0 0  ; Δ{tb}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = == _t0 1  ; Δ{}
  let _t1 = == k 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{cc}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{c}
  let _t1 = > _t0 0  ; Δ{k}
  let _t1 = > _t0 0  ; Δ{v}
  let _t1 = > _t0 0  ; Δ{v}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 0  ; Δ{}
  let _t1 = > _t0 1  ; Δ{}
  let _t1 = > _t0 4096  ; Δ{}
  let _t1 = > _t0 n  ; Δ{}
  let _t1 = > _t0 w  ; Δ{}
  let _t1 = call </> cwd _t0  ; Δ{_t0} · makes String
  let _t1 = call </> cwd _t0  ; Δ{_t0} · makes String
  let _t1 = call >=$Int _t0 128  ; Δ{}
  let _t1 = call >=$Int _t0 n  ; Δ{}
  let _t1 = call >=$Int _t0 need  ; Δ{}
  let _t1 = call >=$Int cols _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call buildColorsCmd  ; Δ{_t0} · makes String
  let _t1 = call bulkPlace$own0_2 olds news _t0 tag 0  ; Δ{_t0} · moves{_t0}
  let _t1 = call bulkPlace$own0_2 olds news _t0 tag 0  ; Δ{_t0} · moves{_t0}
  let _t1 = call bulkPlace$own1_2 olds news _t0 tag 0  ; Δ{_t0} · moves{_t0}
  let _t1 = call bulkPlace$own2 olds news _t0 tag 0  ; Δ{_t0} · moves{_t0}
  let _t1 = call copyToClip _t0  ; Δ{_t0}
  let _t1 = call copy~$List$String xs  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String$own0 xs  ; Δ{_t0} · makes List$String
  let _t1 = call countLines raw  ; Δ{_t0}
  let _t1 = call csi "2J"  ; Δ{_t0} · makes String
  let _t1 = call csi "?25l"  ; Δ{_t0} · makes String
  let _t1 = call csi "H"  ; Δ{_t0} · makes String
  let _t1 = call csi _t0  ; Δ{_t0} · makes String
  let _t1 = call duOf _t0  ; Δ{_t0} · makes String
  let _t1 = call elemBy$String$own1 e _t0  ; Δ{_t0} · moves{_t0}
  let _t1 = call elemBy$String$own1 e _t0  ; Δ{_t0} · moves{_t0}
  let _t1 = call elemBy$String$own1 e _t0  ; Δ{_t0} · moves{_t0}
  let _t1 = call esc  ; Δ{_t0} · makes String
  let _t1 = call ffFrame "0"  ; Δ{_t0} · makes String
  let _t1 = call filter$$nonEmpty _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call filter$$nonEmpty _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call filter$$nonEmpty _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call filterFile 0  ; Δ{_t0} · makes String
  let _t1 = call firstLine c  ; Δ{c} · makes String
  let _t1 = call firstLine mc  ; Δ{mc} · makes String
  let _t1 = call firstLine mc  ; Δ{mc} · makes String
  let _t1 = call firstWord _t0  ; Δ{_t0} · makes String
  let _t1 = call fromMaybe$Int 1 _t0  ; Δ{_t0} · moves{_t0}
  let _t1 = call hasSuffix "/" a  ; Δ{}
  let _t1 = call homeClear  ; Δ{_t0} · makes String
  let _t1 = call hoverFile 0  ; Δ{_t0} · makes String
  let _t1 = call hoverLeave _t0  ; Δ{_t0}
  let _t1 = call iconPart icfg ty nm _t0 col  ; Δ{} · makes String
  let _t1 = call iconsOf 0  ; Δ{_t0} · makes String
  let _t1 = call imgClearSeq  ; Δ{tys} · makes String
  let _t1 = call imgClearSeq  ; Δ{tys} · makes String
  let _t1 = call indexOfName$own0 _t0 child 0 0  ; Δ{_t0} · moves{_t0}
  let _t1 = call infoMtime info  ; Δ{_t0} · makes String
  let _t1 = call isDirPath _t0  ; Δ{_t0}
  let _t1 = call isExecPath _t0  ; Δ{_t0}
  let _t1 = call isSpace _t0  ; Δ{}
  let _t1 = call isTextPath _t0  ; Δ{_t0}
  let _t1 = call lastIndex 47 s 0 _t0  ; Δ{}
  let _t1 = call lastIndex 47 s 0 _t0  ; Δ{}
  let _t1 = call length edited  ; Δ{}
  let _t1 = call length edited  ; Δ{}
  let _t1 = call length edited  ; Δ{}
  let _t1 = call length edited  ; Δ{}
  let _t1 = call length news  ; Δ{}
  let _t1 = call lsColors 0  ; Δ{_t0} · makes String
  let _t1 = call markPath _t0  ; Δ{_t0} · makes String
  let _t1 = call markSet _t0 cwd  ; Δ{_t0}
  let _t1 = call matchFrom$own0 _t0 q 0 0  ; Δ{_t0} · moves{_t0}
  let _t1 = call maxItems rows  ; Δ{}
  let _t1 = call metaFile 0  ; Δ{_t0} · makes String
  let _t1 = call pdfThumbVar  ; Δ{_t0} · makes String
  let _t1 = call pendingFile 0  ; Δ{q} · makes String
  let _t1 = call pick _t0 ls  ; Δ{} · makes String
  let _t1 = call pick$own1 0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call pick$own1 1 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call pick$own1 1 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call pick$own1 2 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call pick$own1 3 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call pick$own1 4 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call pick$own1 5 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call pick$own1 sel _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = call posStr sel total  ; Δ{_t0} · makes String
  let _t1 = call previewRule _t0 path mime  ; Δ{_t0} · makes String
  let _t1 = call previewRule _t0 path mime  ; Δ{_t0} · makes String
  let _t1 = call rdtKeep$own2 hidden fq _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call readFileTrim _t0  ; Δ{_t0} · makes String
  let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call reverse$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call selPathOf cwd raw msel  ; Δ{} · makes String
  let _t1 = call selPathOf cwd raw sel  ; Δ{_t0} · makes String
  let _t1 = call selPathOf cwd raw sel  ; Δ{_t0} · makes String
  let _t1 = call shEsc s 0 _t0  ; Δ{} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote _t0  ; Δ{_t0} · makes String
  let _t1 = call shQuote cwd  ; Δ{_t0} · makes String
  let _t1 = call shQuote d  ; Δ{_t0} · makes String
  let _t1 = call shQuote path  ; Δ{_t0} · makes String
  let _t1 = call sixelDecode pwc phc  ; Δ{_t0} · makes String
  let _t1 = call sixelFresh  ; Δ{_t0} · makes String
  let _t1 = call sortFile 0  ; Δ{_t0} · makes String
  let _t1 = call stripSlash _t0  ; Δ{_t0} · makes String
  let _t1 = call stripSlash _t0  ; Δ{_t0} · makes String
  let _t1 = call substPct act _t0  ; Δ{_t0} · makes String
  let _t1 = call tabToNl items  ; Δ{_t0} · makes String
  let _t1 = call tabsFile 0  ; Δ{_t0} · makes String
  let _t1 = call tabsFile 0  ; Δ{_t0} · makes String
  let _t1 = call thumbFresh  ; Δ{_t0} · makes String
  let _t1 = call thumbFresh  ; Δ{_t0} · makes String
  let _t1 = call toLowerGo s 0 _t0  ; Δ{} · makes List$String
  let _t1 = call typesFile 0  ; Δ{_t0} · makes String
  let _t1 = call windowLines raw start mx  ; Δ{} · makes List$String
  let _t1 = call workMsg prog _t0 rows  ; Δ{} · makes String
  let _t1 = con Cons "aac" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = con Cons "axi" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = con Cons "heic" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = con Cons "md" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = con Cons "mpeg" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = con Cons "tgz" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t1 = if cur then
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_run _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_run _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_run _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_cmp _t0 "1"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "kitten"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "kitten"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "kitten"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "round"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 "top"  ; Δ{_t0}
  let _t1 = rtcall axion_str_cmp _t0 cwd  ; Δ{_t0}
  let _t1 = rtcall axion_str_len _t0  ; Δ{_t0}
  let _t1 = rtcall axion_str_len _t0  ; Δ{_t0}
  let _t1 = rtcall axion_str_len _t0  ; Δ{_t0}
  let _t1 = rtcall axion_str_len _t0  ; Δ{_t0}
  let _t1 = rtcall axion_str_len acc  ; Δ{_t0}
  let _t1 = rtcall axion_str_len acc  ; Δ{}
  let _t1 = rtcall axion_str_len c  ; Δ{c}
  let _t1 = rtcall axion_str_len c  ; Δ{c}
  let _t1 = rtcall axion_str_len c  ; Δ{c}
  let _t1 = rtcall axion_str_len cmd  ; Δ{}
  let _t1 = rtcall axion_str_len cur  ; Δ{cur}
  let _t1 = rtcall axion_str_len cur  ; Δ{cur}
  let _t1 = rtcall axion_str_len e  ; Δ{e}
  let _t1 = rtcall axion_str_len init  ; Δ{_t0}
  let _t1 = rtcall axion_str_len key  ; Δ{fav}
  let _t1 = rtcall axion_str_len km  ; Δ{km}
  let _t1 = rtcall axion_str_len nm  ; Δ{_t0}
  let _t1 = rtcall axion_str_len pat  ; Δ{pat}
  let _t1 = rtcall axion_str_len q  ; Δ{}
  let _t1 = rtcall axion_str_len s  ; Δ{_t0}
  let _t1 = rtcall axion_str_len s  ; Δ{}
  let _t1 = rtcall axion_str_len s  ; Δ{}
  let _t1 = rtcall axion_str_len s  ; Δ{}
  let _t1 = rtcall axion_str_len s  ; Δ{}
  let _t1 = rtcall axion_strcat "  P  copy path        R  bulk-rename     !  shell    q  quit\n\n" _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat " " cwd  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat ":" base  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "; do " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "[" s  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "hw=$(printf %s \"$r\"|sed -n 's/.*4;\\([0-9]*\\);\\([0-9]*\\)t.*/\\1 \\2/p'); set -- $hw; " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "test -d " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "test -e " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat "test -x " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 " 2>/dev/null | grep -q '^text/\\|^inode/x-empty'"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 " 2>/dev/null"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 " 2>/dev/null"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 " selected item(s)? [Y/n] "  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 "/*"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 "/*"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 "/.cache/axfm"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 "; printf %s \"$p\" | { wl-copy 2>/dev/null || xclip -selection clipboard 2>/dev/null || xsel -b 2>/dev/null; }"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 "; printf '%s: ' \"$(basename -- \"$f\")\"; du -sh -- \"$f\" 2>/dev/null | cut -f1 | grep . || printf '%s' '—'"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 ";1H"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 ";1H"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 ";1H"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 ";1H"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 ";1H"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat _t0 ";1H"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat acc "\n"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat cwd "\n"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat perms _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_substr i _t0 s  ; Δ{} · makes String
  let _t1 = rtcall axion_substr i _t0 s  ; Δ{} · makes String
  let _t1 = rtcall axion_system _t0  ; Δ{_t0}
  let _t1 = rtcall axion_system _t0  ; Δ{_t0}
  let _t1 = rtcall axion_system _t0  ; Δ{_t0}
  let _t1 = rtcall axion_write_file tmp _t0  ; Δ{_t0}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt i  ; Δ{_t0} · makes String
  let _t1 = showInt ph  ; Δ{_t0} · makes String
  let _t1 = showInt phc  ; Δ{_t0} · makes String
  let _t10 = call configFile 0  ; Δ{_t1 _t3 _t5 _t7 _t9} · makes String
  let _t10 = call entryColor lsc ty raw  ; Δ{_t4 _t6 _t7} · makes String
  let _t10 = call previewSeg cwd sel raw cols mx prev _t9 poff hidden  ; Δ{_t1 _t2 _t3 _t7 _t8 _t9} · makes String
  let _t10 = call stLinkC info  ; Δ{_t5 _t6 _t7 _t8 _t9} · makes String
  let _t10 = call statusLine cwd total sel marked prog rows _t9  ; Δ{_t1 _t2 _t3 _t7 _t8 _t9} · makes String
  let _t10 = call trim _t9  ; Δ{_t2 _t5 _t8 _t9} · makes String
  let _t10 = con Cons "xml" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
  let _t10 = putStr _t9  ; Δ{_t9}
  let _t10 = putStr _t9  ; Δ{_t9}
  let _t10 = rtcall axion_strcat "  F  filter          :  go to dir       ~ home    -  previous dir\n" _t9  ; Δ{_t9} · makes String
  let _t10 = rtcall axion_strcat " ;; application/pdf) " _t9  ; Δ{_t0 _t1 _t9} · makes String
  let _t10 = rtcall axion_strcat "," _t9  ; Δ{_t6 _t9 rng} · makes String
  let _t10 = rtcall axion_strcat "; t=" _t9  ; Δ{_t0 _t9} · makes String
  let _t10 = rtcall axion_strcat _t0 _t9  ; Δ{_t0 _t9} · makes String
  let _t10 = rtcall axion_strcat _t0 _t9  ; Δ{_t0 _t9} · makes String
  let _t10 = rtcall axion_strcat _t1 _t9  ; Δ{_t1 _t9} · makes String
  let _t10 = rtcall axion_strcat _t2 _t9  ; Δ{_t0 _t2 _t9} · makes String
  let _t10 = rtcall axion_strcat _t3 _t9  ; Δ{_t2 _t3 _t9} · makes String
  let _t10 = rtcall axion_strcat _t4 _t9  ; Δ{_t0 _t1 _t2 _t3 _t4 _t9} · makes String
  let _t10 = rtcall axion_strcat _t4 _t9  ; Δ{_t2 _t3 _t4 _t9} · makes String
  let _t10 = rtcall axion_strcat _t6 _t9  ; Δ{_t0 _t2 _t3 _t5 _t6 _t9} · makes String
  let _t11 = call frameInfo cwd sel  ; Δ{_t1 _t10 _t2 _t3 _t7 _t8} · makes String
  let _t11 = call rowCell icfg ty raw _t7 _t8 prev _t9 _t10  ; Δ{_t10 _t4 _t6 _t7} · makes String
  let _t11 = call shQuote _t10  ; Δ{_t1 _t10 _t3 _t5 _t7 _t9} · makes String
  let _t11 = call shQuote path  ; Δ{rng sed} · makes String
  let _t11 = call stTabsC info  ; Δ{_t10 _t5 _t6 _t7 _t8 _t9} · makes String
  let _t11 = con Cons "scss" _t10  ; Δ{_t10} · moves{_t10} · makes List$String
  let _t11 = rtcall axion_strcat "  /  search (live)   ; / ,  next / prev match    o  cycle sort\n" _t10  ; Δ{_t10} · makes String
  let _t11 = rtcall axion_strcat "; " _t10  ; Δ{_t0 _t1 _t10 _t2 _t3} · makes String
  let _t11 = rtcall axion_strcat "; f=" _t10  ; Δ{_t0 _t10} · makes String
  let _t11 = rtcall axion_strcat "; printf '%s' " _t10  ; Δ{_t0 _t10 _t2 _t3 _t5} · makes String
  let _t11 = rtcall axion_strcat _t0 _t10  ; Δ{_t0 _t10} · makes String
  let _t11 = rtcall axion_strcat _t1 _t10  ; Δ{_t0 _t1 _t10} · makes String
  let _t11 = rtcall axion_strcat _t3 _t10  ; Δ{_t10 _t2 _t3} · makes String
  let _t11 = rtcall axion_strcat _t8 _t10  ; Δ{_t1 _t10 _t2 _t3 _t7 _t8} · makes String
  let _t12 = call envOr "HOME" "."  ; Δ{_t1 _t11 _t3 _t5 _t7 _t9} · makes String
  let _t12 = call paint _t6 _t11  ; Δ{_t11 _t4 _t6} · makes String
  let _t12 = call shQuote sed  ; Δ{_t11 rng sed} · makes String
  let _t12 = call stCwdC cwd  ; Δ{_t10 _t11 _t5 _t6 _t7 _t8 _t9} · makes String
  let _t12 = call statusLine cwd total sel marked prog rows _t11  ; Δ{_t1 _t10 _t11 _t2 _t3 _t7 _t8} · makes String
  let _t12 = con Cons "css" _t11  ; Δ{_t11} · moves{_t11} · makes List$String
  let _t12 = rtcall axion_strcat "  J / K             scroll preview      .       toggle hidden\n" _t11  ; Δ{_t11} · makes String
  let _t12 = rtcall axion_strcat "src=\"$th\"; " _t11  ; Δ{_t0 _t11} · makes String
  let _t12 = rtcall axion_strcat _t0 _t11  ; Δ{_t0 _t11} · makes String
  let _t12 = rtcall axion_strcat _t2 _t11  ; Δ{_t11 _t2} · makes String
  let _t12 = rtcall axion_strcat _t3 _t11  ; Δ{_t0 _t1 _t11 _t2 _t3} · makes String
  let _t12 = rtcall axion_strcat _t5 _t11  ; Δ{_t0 _t11 _t2 _t3 _t5} · makes String
  let _t12 = rtcall axion_strcat _t7 _t11  ; Δ{_t1 _t11 _t2 _t3 _t7} · makes String
  let _t13 = call entryColor lsc ty raw  ; Δ{_t12 _t4} · makes String
  let _t13 = call shQuote path  ; Δ{_t11 _t12 rng} · makes String
  let _t13 = con Cons "html" _t12  ; Δ{_t12} · moves{_t12} · makes List$String
  let _t13 = putStr _t12  ; Δ{_t12}
  let _t13 = rtcall axion_strcat "  l  Enter  (or ->) open               h  (or <-)  parent dir\n" _t12  ; Δ{_t12} · makes String
  let _t13 = rtcall axion_strcat " " _t12  ; Δ{_t0 _t12 _t2 _t3} · makes String
  let _t13 = rtcall axion_strcat "; " _t12  ; Δ{_t0 _t1 _t12 _t2} · makes String
  let _t13 = rtcall axion_strcat _t0 _t12  ; Δ{_t0 _t12} · makes String
  let _t13 = rtcall axion_strcat _t10 _t12  ; Δ{_t1 _t10 _t12 _t2 _t3 _t7 _t8} · makes String
  let _t13 = rtcall axion_strcat _t11 _t12  ; Δ{_t10 _t11 _t12 _t5 _t6 _t7 _t8 _t9} · makes String
  let _t13 = rtcall axion_strcat _t12 "/.cache/axfm/config.lua.read"  ; Δ{_t1 _t11 _t12 _t3 _t5 _t7 _t9} · makes String
  let _t13 = rtcall axion_strcat _t3 _t12  ; Δ{_t1 _t12 _t2 _t3} · makes String
  let _t14 = call cursorColor _t13  ; Δ{_t12 _t13 _t4} · makes String
  let _t14 = call shQuote _t13  ; Δ{_t1 _t11 _t13 _t3 _t5 _t7 _t9} · makes String
  let _t14 = con Cons "json" _t13  ; Δ{_t13} · moves{_t13} · makes List$String
  let _t14 = rtcall axion_strcat "  j k  (or arrows)  move cursor        g / G   top / bottom\n" _t13  ; Δ{_t13} · makes String
  let _t14 = rtcall axion_strcat _t10 _t13  ; Δ{_t10 _t13 _t5 _t6 _t7 _t8 _t9} · makes String
  let _t14 = rtcall axion_strcat _t13 " 2>/dev/null"  ; Δ{_t11 _t12 _t13 rng} · makes String
  let _t14 = rtcall axion_strcat _t2 _t13  ; Δ{_t0 _t1 _t13 _t2} · makes String
  let _t14 = rtcall axion_strcat _t2 _t13  ; Δ{_t1 _t13 _t2} · makes String
  let _t14 = rtcall axion_strcat _t3 _t13  ; Δ{_t0 _t13 _t2 _t3} · makes String
  let _t14 = rtcall axion_strcat _t8 _t13  ; Δ{_t1 _t13 _t2 _t3 _t7 _t8} · makes String
  let _t15 = call paint _t14 "\u{e0b4}"  ; Δ{_t12 _t14 _t4} · makes String
  let _t15 = con Cons "yml" _t14  ; Δ{_t14} · moves{_t14} · makes List$String
  let _t15 = rtcall axion_strcat " -- " _t14  ; Δ{_t11 _t12 _t14 rng} · makes String
  let _t15 = rtcall axion_strcat "; " _t14  ; Δ{_t0 _t1 _t14} · makes String
  let _t15 = rtcall axion_strcat "; tmp=\"$m.$$\"; { printf '%s\\n%s\\n' " _t14  ; Δ{_t0 _t14 _t2} · makes String
  let _t15 = rtcall axion_strcat _t14 "; [ -f \"$km\" ] && [ -f \"$cf\" ] && [ -f \"$ic\" ] && [ -f \"$sb\" ] && [ -f \"$pv\" ] && { if [ -e \"$cg\" ]; then cmp -s \"$cg\" \"$cs\"; else [ ! -e \"$cs\" ]; fi; } && exit 0; "  ; Δ{_t1 _t11 _t14 _t3 _t5 _t7 _t9} · makes String
  let _t15 = rtcall axion_strcat _t7 _t14  ; Δ{_t1 _t14 _t2 _t3 _t7} · makes String
  let _t15 = rtcall axion_strcat _t9 _t14  ; Δ{_t14 _t5 _t6 _t7 _t8 _t9} · makes String
  let _t16 = con Cons "yaml" _t15  ; Δ{_t15} · moves{_t15} · makes List$String
  let _t16 = rtcall axion_strcat "; cs=" _t15  ; Δ{_t1 _t11 _t15 _t3 _t5 _t7 _t9} · makes String
  let _t16 = rtcall axion_strcat _t1 _t15  ; Δ{_t0 _t1 _t15} · makes String
  let _t16 = rtcall axion_strcat _t12 _t15  ; Δ{_t11 _t12 _t15 rng} · makes String
  let _t16 = rtcall axion_strcat _t15 "\n"  ; Δ{_t12 _t15 _t4} · makes String
  let _t16 = rtcall axion_strcat _t2 _t15  ; Δ{_t0 _t15 _t2} · makes String
  let _t16 = rtcall axion_strcat _t3 _t15  ; Δ{_t1 _t15 _t2 _t3} · makes String
  let _t16 = rtcall axion_strcat _t8 _t15  ; Δ{_t15 _t5 _t6 _t7 _t8} · makes String
  let _t17 = con Cons "toml" _t16  ; Δ{_t16} · moves{_t16} · makes List$String
  let _t17 = rtcall axion_strcat " 2>/dev/null || sed -n " _t16  ; Δ{_t11 _t16 rng} · makes String
  let _t17 = rtcall axion_strcat "; m=" _t16  ; Δ{_t0 _t16} · makes String
  let _t17 = rtcall axion_strcat _t0 _t16  ; Δ{_t0 _t16} · makes String
  let _t17 = rtcall axion_strcat _t11 _t16  ; Δ{_t1 _t11 _t16 _t3 _t5 _t7 _t9} · makes String
  let _t17 = rtcall axion_strcat _t12 _t16  ; Δ{_t12 _t16 _t4} · makes String
  let _t17 = rtcall axion_strcat _t2 _t16  ; Δ{_t1 _t16 _t2} · makes String
  let _t17 = rtcall axion_strcat _t7 _t16  ; Δ{_t16 _t5 _t6 _t7} · makes String
  let _t18 = con Cons "sql" _t17  ; Δ{_t17} · moves{_t17} · makes List$String
  let _t18 = rtcall axion_strcat "; cg=" _t17  ; Δ{_t1 _t17 _t3 _t5 _t7 _t9} · makes String
  let _t18 = rtcall axion_strcat _t0 _t17  ; Δ{_t0 _t17} · makes String
  let _t18 = rtcall axion_strcat _t11 _t17  ; Δ{_t11 _t17 rng} · makes String
  let _t18 = rtcall axion_strcat _t6 _t17  ; Δ{_t17 _t5 _t6} · makes String
  let _t19 = con Cons "el" _t18  ; Δ{_t18} · moves{_t18} · makes List$String
  let _t19 = rtcall axion_strcat " -- " _t18  ; Δ{_t18 rng} · makes String
  let _t19 = rtcall axion_strcat _t9 _t18  ; Δ{_t1 _t18 _t3 _t5 _t7 _t9} · makes String
  let _t2 = + j 1  ; Δ{_t1}
  let _t2 = + poff ph  ; Δ{_t1}
  let _t2 = - _t0 _t1  ; Δ{}
  let _t2 = - _t1 1  ; Δ{_t0}
  let _t2 = - _t1 1  ; Δ{}
  let _t2 = - _t1 b  ; Δ{_t0}
  let _t2 = < _t0 _t1  ; Δ{}
  let _t2 = < i 0  ; Δ{}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = == _t1 0  ; Δ{e}
  let _t2 = == _t1 0  ; Δ{km}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = == _t1 0  ; Δ{}
  let _t2 = > _t0 _t1  ; Δ{}
  let _t2 = > _t0 _t1  ; Δ{}
  let _t2 = > _t0 _t1  ; Δ{}
  let _t2 = > _t1 0  ; Δ{_t0}
  let _t2 = > _t1 0  ; Δ{_t0}
  let _t2 = > _t1 0  ; Δ{cur}
  let _t2 = > _t1 0  ; Δ{cur}
  let _t2 = > _t1 0  ; Δ{c}
  let _t2 = > _t1 0  ; Δ{c}
  let _t2 = > _t1 0  ; Δ{c}
  let _t2 = > _t1 0  ; Δ{fav}
  let _t2 = > _t1 0  ; Δ{}
  let _t2 = call /=$Int _t0 _t1  ; Δ{}
  let _t2 = call absPath _t1  ; Δ{_t1} · makes String
  let _t2 = call bookmarkFile 0  ; Δ{_t0 _t1} · makes String
  let _t2 = call buildIconsCmd  ; Δ{_t0 _t1} · makes String
  let _t2 = call clampSel _t1 n  ; Δ{}
  let _t2 = call cmdLineInit "rename: " rows cwd _t1  ; Δ{_t1} · makes String
  let _t2 = call colorsFile 0  ; Δ{_t1} · makes String
  let _t2 = call colorsFile 0  ; Δ{_t1} · makes String
  let _t2 = call csi "2J"  ; Δ{_t0 _t1} · makes String
  let _t2 = call csi "?1049l"  ; Δ{_t0 _t1} · makes String
  let _t2 = call csi "m"  ; Δ{_t1} · makes String
  let _t2 = call csi _t1  ; Δ{_t1} · makes String
  let _t2 = call csi _t1  ; Δ{_t1} · makes String
  let _t2 = call csi _t1  ; Δ{_t1} · makes String
  let _t2 = call csi _t1  ; Δ{_t1} · makes String
  let _t2 = call csi _t1  ; Δ{_t1} · makes String
  let _t2 = call csi _t1  ; Δ{_t1} · makes String
  let _t2 = call dirPrevGoParts lsc icfg xs r px pw skip maxRow _t1  ; Δ{} · makes List$String
  let _t2 = call dirPrevGoParts$own2 lsc icfg xs r px pw skip maxRow _t1  ; Δ{} · makes List$String
  let _t2 = call drawLinesAnsiParts xs r px pw maxRow _t1  ; Δ{} · makes List$String
  let _t2 = call drawLinesAnsiParts$own0 xs r px pw maxRow _t1  ; Δ{} · makes List$String
  let _t2 = call drawLinesParts xs r px pw maxRow _t1  ; Δ{} · makes List$String
  let _t2 = call drawLinesParts$own0 xs r px pw maxRow _t1  ; Δ{} · makes List$String
  let _t2 = call dropFirstLine q  ; Δ{_t1 q} · makes String
  let _t2 = call dropWhile$$hoflam15 _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call dropWhile$$hoflam15 _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call entryColor lsc ty raw  ; Δ{_t1} · makes String
  let _t2 = call flashInfo _t1 rows  ; Δ{_t1}
  let _t2 = call helpText  ; Δ{_t0 _t1} · makes String
  let _t2 = call homeClear  ; Δ{_t1 tys} · makes String
  let _t2 = call homeClear  ; Δ{_t1 tys} · makes String
  let _t2 = call hoverFile 0  ; Δ{_t1} · makes String
  let _t2 = call iconsFile 0  ; Δ{_t1} · makes String
  let _t2 = call iconsOf 0  ; Δ{_t0 _t1} · makes String
  let _t2 = call keymapFile 0  ; Δ{_t1} · makes String
  let _t2 = call lines _t1  ; Δ{_t1} · makes List$String
  let _t2 = call lines _t1  ; Δ{_t1} · makes List$String
  let _t2 = call lines _t1  ; Δ{_t1} · makes List$String
  let _t2 = call matchBefore$own0 _t0 q 0 _t1 -1  ; Δ{_t0} · moves{_t0}
  let _t2 = call okOr _t1 "no clipboard tool (install wl-clipboard, xclip, or xsel)" rows  ; Δ{}
  let _t2 = call okOr _t1 "set mark failed" rows  ; Δ{}
  let _t2 = call okOrErr _t1 "restore failed" rows  ; Δ{}
  let _t2 = call paneX cols  ; Δ{}
  let _t2 = call pdfThumbMake  ; Δ{_t0 _t1} · makes String
  let _t2 = call pdfThumbVar  ; Δ{_t0 _t1} · makes String
  let _t2 = call pendingFile 0  ; Δ{_t0 _t1} · makes String
  let _t2 = call previewsFile 0  ; Δ{_t1} · makes String
  let _t2 = call readFileTrim _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call readInt _t1  ; Δ{_t1} · makes Maybe$Int
  let _t2 = call readInt _t1  ; Δ{_t1} · makes Maybe$Int
  let _t2 = call relNamesParts$own1 cwd _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = call selInfo _t1  ; Δ{_t1} · makes String
  let _t2 = call settingsFile 0  ; Δ{_t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = call shQuote _t1  ; Δ{_t1} · makes String
  let _t2 = call shQuote cwd  ; Δ{} · makes String
  let _t2 = call shQuote path  ; Δ{_t0 _t1} · makes String
  let _t2 = call sixelMake  ; Δ{_t0 _t1} · makes String
  let _t2 = call spaces _t1  ; Δ{c} · makes String
  let _t2 = call tabiFile 0  ; Δ{_t1} · makes String
  let _t2 = call tabiFile 0  ; Δ{_t1} · makes String
  let _t2 = call tabiFile 0  ; Δ{_t1} · makes String
  let _t2 = call termCols 0  ; Δ{}
  let _t2 = call trim _t1  ; Δ{_t1} · makes String
  let _t2 = call trim _t1  ; Δ{_t1} · makes String
  let _t2 = call trim _t1  ; Δ{_t1} · makes String
  let _t2 = call trim _t1  ; Δ{_t1} · makes String
  let _t2 = call trim _t1  ; Δ{_t1} · makes String
  let _t2 = call trim _t1  ; Δ{_t1} · makes String
  let _t2 = call trimEnd s _t1  ; Δ{}
  let _t2 = call unlines$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  let _t2 = call videoThumbMake  ; Δ{_t0 _t1} · makes String
  let _t2 = call wordsFrom s j n  ; Δ{_t1} · makes List$String
  let _t2 = con Cons "ico" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = con Cons "m4a" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = con Cons "mpg" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = con Cons "nix" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = con Cons "odt" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = con Cons "zst" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = con Nil  ; Δ{_t1} · makes List$String
  let _t2 = if _t0 then
  let _t2 = if _t0 then
  let _t2 = if _t1 then
  let _t2 = if _t1 then
  let _t2 = if _t1 then
  let _t2 = if _t1 then
  let _t2 = if _t1 then
  let _t2 = if _t1 then
  let _t2 = putStr _t1  ; Δ{_t1}
  let _t2 = rtcall axion_getenv "LS_COLORS"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_mkdir_p _t1  ; Δ{_t1}
  let _t2 = rtcall axion_readdir_typed path  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_str_cmp _t1 cwd  ; Δ{_t1 c}
  let _t2 = rtcall axion_str_cmp _t1 cwd  ; Δ{_t1 mc}
  let _t2 = rtcall axion_str_cmp _t1 cwd  ; Δ{_t1 mc}
  let _t2 = rtcall axion_str_len _t1  ; Δ{_t1}
  let _t2 = rtcall axion_str_len cc  ; Δ{cc}
  let _t2 = rtcall axion_str_len prog  ; Δ{_t1}
  let _t2 = rtcall axion_strcat "  " _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat "  d  trash selection / entry   D  trash ALL (both ask Y/n)   u  undo trash\n" _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat " " name  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat " 2>/dev/null && pwd || printf %s " _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat "-" _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat "\n" _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat "cat " _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat "f=" _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat "file -bL --mime-type " _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat "file -bL --mime-type -- " _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat "p=" _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat "printf '%s\\n%s\\n' \"$t\" \"$r\" > " _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat "r=$(dd bs=64 count=1 <&3 2>/dev/null); stty \"$old\" <&3; " _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t0 "\n"  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat _t1 " "  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat _t1 " * ${ch:-14} )); k=\"$HOME/.cache/axfm/sixel/$(printf %s \"$src\"|md5sum|cut -c1-32)_${W}x${H}.six\"; mkdir -p \"${k%/*}\"; "  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat _t1 " >/dev/null 2>&1 &"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "'"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "; }; mv \"$th.$$.jpg\" \"$th\" 2>/dev/null; }"  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat _t1 ";1H"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "\\"  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "cat \"$th\" >/dev/null 2>&1 ;; *) cat \"$src\" >/dev/null 2>&1 ;; esac"  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat paths _t1  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_system _t1  ; Δ{_t1}
  let _t2 = rtcall axion_system _t1  ; Δ{_t1}
  let _t2 = rtcall axion_system _t1  ; Δ{_t1}
  let _t2 = rtcall axion_write_file _t0 _t1  ; Δ{_t0 _t1}
  let _t2 = rtcall axion_write_file _t0 _t1  ; Δ{_t0 _t1}
  let _t2 = showInt ph  ; Δ{_t1} · makes String
  let _t2 = showInt px  ; Δ{_t0 _t1} · makes String
  let _t2 = showInt px  ; Δ{_t1} · makes String
  let _t2 = showInt total  ; Δ{_t1} · makes String
  let _t20 = con Cons "vim" _t19  ; Δ{_t19} · moves{_t19} · makes List$String
  let _t20 = rtcall axion_strcat "; pv=" _t19  ; Δ{_t1 _t19 _t3 _t5 _t7} · makes String
  let _t20 = rtcall axion_strcat rng _t19  ; Δ{_t19 rng} · makes String
  let _t21 = con Cons "ml" _t20  ; Δ{_t20} · moves{_t20} · makes List$String
  let _t21 = rtcall axion_strcat _t7 _t20  ; Δ{_t1 _t20 _t3 _t5 _t7} · makes String
  let _t22 = con Cons "zig" _t21  ; Δ{_t21} · moves{_t21} · makes List$String
  let _t22 = rtcall axion_strcat "; sb=" _t21  ; Δ{_t1 _t21 _t3 _t5} · makes String
  let _t23 = con Cons "dart" _t22  ; Δ{_t22} · moves{_t22} · makes List$String
  let _t23 = rtcall axion_strcat _t5 _t22  ; Δ{_t1 _t22 _t3 _t5} · makes String
  let _t24 = con Cons "r" _t23  ; Δ{_t23} · moves{_t23} · makes List$String
  let _t24 = rtcall axion_strcat "; ic=" _t23  ; Δ{_t1 _t23 _t3} · makes String
  let _t25 = con Cons "jl" _t24  ; Δ{_t24} · moves{_t24} · makes List$String
  let _t25 = rtcall axion_strcat _t3 _t24  ; Δ{_t1 _t24 _t3} · makes String
  let _t26 = con Cons "exs" _t25  ; Δ{_t25} · moves{_t25} · makes List$String
  let _t26 = rtcall axion_strcat "; cf=" _t25  ; Δ{_t1 _t25} · makes String
  let _t27 = con Cons "ex" _t26  ; Δ{_t26} · moves{_t26} · makes List$String
  let _t27 = rtcall axion_strcat _t1 _t26  ; Δ{_t1 _t26} · makes String
  let _t28 = con Cons "clj" _t27  ; Δ{_t27} · moves{_t27} · makes List$String
  let _t29 = con Cons "scala" _t28  ; Δ{_t28} · moves{_t28} · makes List$String
  let _t3 = + b 2  ; Δ{_t2}
  let _t3 = - _t2 1  ; Δ{}
  let _t3 = == _t2 0  ; Δ{_t1}
  let _t3 = == _t2 0  ; Δ{c}
  let _t3 = == _t2 0  ; Δ{mc}
  let _t3 = == _t2 0  ; Δ{mc}
  let _t3 = > _t2 0  ; Δ{cc}
  let _t3 = > _t2 0  ; Δ{}
  let _t3 = call absPath _t2  ; Δ{_t2} · makes String
  let _t3 = call absPath _t2  ; Δ{_t2} · makes String
  let _t3 = call buildSettingsCmd  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = call csi "?25h"  ; Δ{_t2} · makes String
  let _t3 = call csi "?25h"  ; Δ{_t2} · makes String
  let _t3 = call csi "?25h"  ; Δ{_t2} · makes String
  let _t3 = call csi "?25h"  ; Δ{_t2} · makes String
  let _t3 = call csi "?25h"  ; Δ{_t2} · makes String
  let _t3 = call csi "K"  ; Δ{_t2} · makes String
  let _t3 = call cursorColor _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call keepNonEmpty _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = call linesFrom s _t2 n  ; Δ{_t1} · makes List$String
  let _t3 = call listHome  ; Δ{_t1 _t2 tys} · makes String
  let _t3 = call listHome  ; Δ{_t1 _t2 tys} · makes String
  let _t3 = call nextSort _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = call pick$own1 0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  let _t3 = call pick$own1 n _t2  ; Δ{_t2} · moves{_t2} · makes String
  let _t3 = call rdtEntries _t2 hidden ""  ; Δ{_t0 _t1 _t2} · makes List$String
  let _t3 = call readInt _t2  ; Δ{_t2} · makes Maybe$Int
  let _t3 = call renameMaybe cwd raw sel _t2 rows  ; Δ{_t2}
  let _t3 = call render cwd msel marked prog rows raw cols _t2 0 hidden  ; Δ{_t2} · makes String
  let _t3 = call scrollPipe poff ph  ; Δ{_t2} · makes String
  let _t3 = call selPathOf cwd raw sel  ; Δ{} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = call shQuote cwd  ; Δ{_t0 _t2} · makes String
  let _t3 = call shQuote cwd  ; Δ{_t0 _t2} · makes String
  let _t3 = call sixelDecode pwc phc  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = call substPct cmd "\"$f\""  ; Δ{_t0 _t2} · makes String
  let _t3 = call substPct cmd "\"$f\""  ; Δ{_t0 _t2} · makes String
  let _t3 = call tabGoAbsCmd _t2  ; Δ{} · makes String
  let _t3 = call tabiFile 0  ; Δ{_t0 _t2} · makes String
  let _t3 = call tabiFile 0  ; Δ{_t0 _t2} · makes String
  let _t3 = call trimStart s 0  ; Δ{}
  let _t3 = call windowLines raw start mx  ; Δ{_t0 _t1 _t2} · makes List$String
  let _t3 = call windowPaths cwd raw _t0 _t2  ; Δ{} · makes String
  let _t3 = con Cons "docx" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = con Cons "m4v" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = con Cons "opus" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = con Cons "patch" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = con Cons "rar" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = con Cons "tiff" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t3 = con Nil  ; Δ{_t1 _t2} · makes List$String
  let _t3 = if _t0 then
  let _t3 = if _t0 then
  let _t3 = if _t1 then
  let _t3 = if _t1 then
  let _t3 = if _t1 then
  let _t3 = if _t1 then
  let _t3 = if _t1 then
  let _t3 = if _t1 then
  let _t3 = if _t2 then
  let _t3 = if _t2 then
  let _t3 = if _t2 then
  let _t3 = if _t2 then
  let _t3 = rtcall axion_read_file _t2  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_read_file _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = rtcall axion_readdir_listing cwd hidden _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_readdir_listing cwd hidden _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_run _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_run _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_run _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_strcat "  y m s  mark for cp / mv / ln         Y M S  mark ALL for the same     p  paste\n" _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_strcat " " _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat " * ${cw:-7} )); H=$(( " _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat " 2>/dev/null; rm -f " _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat " | head -n " _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = rtcall axion_strcat ":" _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = rtcall axion_strcat "; [ -s \"$th.$$.jpg\" ] || " _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat "_Ga=d,d=A" _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat "cat \"$th\" >/dev/null 2>&1 ;; application/pdf) " _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat "if [ \"$k\" = 1 ] && command -v kitten >/dev/null 2>&1; then r=kitten; elif command -v img2sixel >/dev/null 2>&1; then r=img2sixel; fi; " _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_strcat "nohup xdg-open " _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_strcat "old=$(stty -g <&3) || exit 0; stty raw -echo min 0 time 1 <&3; printf '\\033[14t' >/dev/tty; " _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_strcat _t0 _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat _t0 _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_strcat _t1 _t2  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t1 _t2  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t1 _t2  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t1 _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t2 " 2>/dev/null | { if [ -n \"$fq\" ]; then grep -iF -- \"$fq\"; else cat; fi; }"  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_strcat _t2 ")"  ; Δ{_t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t2 "; "  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t2 "; "  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t2 "; } 2>/dev/null"  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t2 "; }"  ; Δ{_t0 _t1 _t2} · makes String
  let _t3 = rtcall axion_strcat _t2 "H'; cat \"$k\" 2>/dev/null; printf '\\033[?25l'"  ; Δ{_t1 _t2} · makes String
  let _t3 = rtcall axion_strcat link _t2  ; Δ{_t2} · makes String
  let _t3 = rtcall axion_strcat prog " -- \"$src\" \"$dest\" || rc=1; done; exit $rc"  ; Δ{} · makes String
  let _t3 = rtcall axion_strcat s _t2  ; Δ{_t1 _t2} · makes String
  let _t3 = rtcall axion_strcat tag _t2  ; Δ{_t0 _t2} · makes String
  let _t3 = rtcall axion_substr 1 _t2 nm  ; Δ{_t0} · makes String
  let _t3 = rtcall axion_substr b _t2 s  ; Δ{_t0} · makes String
  let _t3 = rtcall axion_system _t2  ; Δ{_t2}
  let _t3 = rtcall axion_write_file _t1 _t2  ; Δ{_t1 _t2 q}
  let _t3 = rtcall axion_write_file _t1 _t2  ; Δ{_t1 _t2}
  let _t3 = showInt _t2  ; Δ{_t1} · makes String
  let _t3 = showInt _t2  ; Δ{} · makes String
  let _t3 = showInt py  ; Δ{_t0 _t1 _t2} · makes String
  let _t30 = con Cons "swift" _t29  ; Δ{_t29} · moves{_t29} · makes List$String
  let _t31 = con Cons "kt" _t30  ; Δ{_t30} · moves{_t30} · makes List$String
  let _t32 = con Cons "php" _t31  ; Δ{_t31} · moves{_t31} · makes List$String
  let _t33 = con Cons "pl" _t32  ; Δ{_t32} · moves{_t32} · makes List$String
  let _t34 = con Cons "lua" _t33  ; Δ{_t33} · moves{_t33} · makes List$String
  let _t35 = con Cons "rb" _t34  ; Δ{_t34} · moves{_t34} · makes List$String
  let _t36 = con Cons "java" _t35  ; Δ{_t35} · moves{_t35} · makes List$String
  let _t37 = con Cons "nu" _t36  ; Δ{_t36} · moves{_t36} · makes List$String
  let _t38 = con Cons "fish" _t37  ; Δ{_t37} · moves{_t37} · makes List$String
  let _t39 = con Cons "zsh" _t38  ; Δ{_t38} · moves{_t38} · makes List$String
  let _t4 = - _t2 _t3  ; Δ{}
  let _t4 = - sel 2  ; Δ{_t3}
  let _t4 = call buildPreviewsCmd  ; Δ{_t0 _t1 _t2 _t3} · makes String
  let _t4 = call csi "K"  ; Δ{_t2 _t3} · makes String
  let _t4 = call csi "K"  ; Δ{_t2 _t3} · makes String
  let _t4 = call csi "K"  ; Δ{_t2 _t3} · makes String
  let _t4 = call csi "K"  ; Δ{_t2 _t3} · makes String
  let _t4 = call csi "K"  ; Δ{_t2 _t3} · makes String
  let _t4 = call enqueueItems _t1 _t3  ; Δ{_t0 _t1 _t3} · makes String
  let _t4 = call firstLine q  ; Δ{q} · makes String
  let _t4 = call frameTys cwd start mx  ; Δ{_t0 _t1 _t2 _t3} · makes List$String
  let _t4 = call iconsFile 0  ; Δ{_t1 _t3} · makes String
  let _t4 = call lsCmd cwd hidden  ; Δ{_t0 _t2 _t3} · makes String
  let _t4 = call lsColors 0  ; Δ{_t1 _t2 _t3 tys} · makes String
  let _t4 = call lsColors 0  ; Δ{_t1 _t2 _t3 tys} · makes String
  let _t4 = call okOr _t3 "rename failed" rows  ; Δ{}
  let _t4 = call pick _t3 ls  ; Δ{_t2} · makes String
  let _t4 = call progVerb prog  ; Δ{_t2 _t3} · makes String
  let _t4 = call roundLeft marked prog _t1 _t3  ; Δ{_t1 _t3} · makes String
  let _t4 = call shQuote _t3  ; Δ{_t0 _t2 _t3} · makes String
  let _t4 = call shQuote _t3  ; Δ{_t0 _t2 _t3} · makes String
  let _t4 = call shQuote _t3  ; Δ{_t3} · makes String
  let _t4 = call sixelDecode pwc phc  ; Δ{_t0 _t1 _t2 _t3} · makes String
  let _t4 = call tabActive 0  ; Δ{_t3}
  let _t4 = call topRow 0  ; Δ{}
  let _t4 = call typesFile 0  ; Δ{_t3} · makes String
  let _t4 = call typesFile 0  ; Δ{_t3} · makes String
  let _t4 = con Cons "7z" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t4 = con Cons "diff" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t4 = con Cons "doc" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t4 = con Cons "ogg" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t4 = con Cons "svg" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t4 = con Cons "wmv" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t4 = if _t0 then
  let _t4 = if _t2 then
  let _t4 = if _t2 then
  let _t4 = if _t2 then
  let _t4 = if _t2 then
  let _t4 = if _t3 then
  let _t4 = putStr _t3  ; Δ{_t3}
  let _t4 = rtcall axion_run _t3  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_str_len _t3  ; Δ{}
  let _t4 = rtcall axion_strcat "  space  select (then y m s, d, or r: rename in $EDITOR)   c  clear marks / selection\n" _t3  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_strcat " </dev/null 2>/dev/null" _t3  ; Δ{_t2 _t3} · makes String
  let _t4 = rtcall axion_strcat " || " _t3  ; Δ{_t0 _t1 _t3} · makes String
  let _t4 = rtcall axion_strcat " || " _t3  ; Δ{_t0 _t1 _t3} · makes String
  let _t4 = rtcall axion_strcat " || unzip -l " _t3  ; Δ{_t0 _t1 _t3} · makes String
  let _t4 = rtcall axion_strcat " || { " _t3  ; Δ{_t0 _t1 _t3} · makes String
  let _t4 = rtcall axion_strcat ".axfm-rename-" _t3  ; Δ{_t0 _t3} · makes String
  let _t4 = rtcall axion_strcat "/" _t3  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat ":" _t3  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat ";" _t3  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat "\n" _t3  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_strcat "cd -- " _t3  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_strcat "command -v stty >/dev/null 2>&1 || exit 0; { exec 3</dev/tty; } 2>/dev/null || exit 0; " _t3  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_strcat "stem=$b; ext=; if [ ! -d \"$src\" ]; then case $b in ?*.*) stem=${b%.*}; ext=.${b##*.};; esac; fi; n=1; while [ -e \"$d/${stem}_$n$ext\" ] || [ -L \"$d/${stem}_$n$ext\" ]; do n=$((n+1)); done; dest=\"$d/${stem}_$n$ext\"; fi; " _t3  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_strcat "tmp=\"$f.$$\"; k=0; while IFS= read -r dd; do [ \"$k\" = \"$ai\" ] || printf '%s\\n' \"$dd\"; k=$((k+1)); done < \"$f\" > \"$tmp\"; mv \"$tmp\" \"$f\"; " "ni=$ai; [ \"$ni\" -ge \"$((n-1))\" ] && ni=$((n-2)); printf '%s' \"$ni\" > \"$i\"; sed -n \"$((ni+1))p\" \"$f\""  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat "while IFS= read -r line; do case \"$line\" in *local*=*{*}*) name=$(printf '%s\\n' \"$line\" | sed -n 's/.*local[[:space:]]\\{1,\\}\\([A-Za-z_][A-Za-z0-9_]*\\)[[:space:]]*=.*/\\1/p'); [ -n \"$name\" ] || continue; body=$(printf '%s\\n' \"$line\" | sed -n 's/.*{\\(.*\\)}.*/\\1/p'); items=$(printf '%s\\n' \"$body\" | grep -o '\"[^\"]*\"' | sed 's/^\"//; s/\"$//' | paste -sd \"$T\" -); [ -n \"$items\" ] && printf '%s\\t%s\\n' \"$name\" \"$items\" >> \"$defs\" ;; esac; done < \"$src\"; " "while IFS= read -r line; do case \"$line\" in *key*action*) k=$(printf '%s\\n' \"$line\" | sed -n 's/.*key[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$k\" ] || continue; ap=${line#*action}; case \"$ap\" in *{*) body=$(printf '%s\\n' \"$ap\" | sed -n 's/.*{\\(.*\\)}.*/\\1/p'); items=$(printf '%s\\n' \"$body\" | grep -o '\"[^\"]*\"' | sed 's/^\"//; s/\"$//' | paste -sd \"$T\" -) ;; *) x=$(printf '%s\\n' \"$ap\" | sed -n 's/[^\"]*\"\\([^\"]*\\)\".*/\\1/p'); d=$(grep \"^$x$T\" \"$defs\" 2>/dev/null | head -n1); if [ -n \"$d\" ]; then items=${d#*$T}; else items=\"$x\"; fi ;; esac; [ -n \"$items\" ] && printf '%s\\t%s\\n' \"$k\" \"$items\" >> \"$km\" ;; esac; done < \"$src\"; rm -f \"$src\" \"$defs\"; true"  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
  let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_strcat _t3 " ); [ -n \"$m\" ] && stty \"$m\" 2>/dev/null"  ; Δ{_t0 _t2 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 " -- \"$src\"; printf '\\033[?25l'"  ; Δ{_t0 _t1 _t2 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 " ; } >/dev/null 2>&1"  ; Δ{_t0 _t2 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 "; mkdir -p \"${f%/*}\"; t=$(printf '\\t'); tmp=\"$f.$$\"; : > \"$tmp\"; [ -f \"$f\" ] && while IFS=\"$t\" read -r k v; do [ \"$k\" = \"$L\" ] || printf '%s\\t%s\\n' \"$k\" \"$v\"; done < \"$f\" >> \"$tmp\"; printf '%s\\t%s\\n' \"$L\" \"$P\" >> \"$tmp\" && mv \"$tmp\" \"$f\""  ; Δ{_t0 _t1 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 "; sb=bottom; cu=square; cc=; if [ -r \"$cfg\" ]; then c=$(sed '/^[[:space:]]*--/d' \"$cfg\"); printf '%s\\n' \"$c\" | grep -qE '^[[:space:]]*statusbar[[:space:]]*=[[:space:]]*\"top\"' && sb=top; printf '%s\\n' \"$c\" | grep -qE '^[[:space:]]*cursor[[:space:]]*=[[:space:]]*\"round\"' && cu=round; cc=$(printf '%s\\n' \"$c\" | sed -n 's/^[[:space:]]*cursor_color[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p' | tail -n 1); case \"$cc\" in \\#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]) r=$((0x$(printf %s \"$cc\"|cut -c2-3))); g=$((0x$(printf %s \"$cc\"|cut -c4-5))); b=$((0x$(printf %s \"$cc\"|cut -c6-7))); cc=\"38;2;$r;$g;$b\" ;; esac; fi; mkdir -p \"${sf%/*}\"; printf ':statusbar=%s:cursor=%s:cursorcolor=%s:' \"$sb\" \"$cu\" \"$cc\" > \"$sf.$$\" && mv \"$sf.$$\" \"$sf\"; true"  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 "; tmp=\"$cf.$$\"; mkdir -p \"${cf%/*}\"; : > \"$tmp\"; [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *color*=*) m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); v=$(printf ' %s\\n' \"$line\" | sed -n 's/.*[^_[:alnum:]]color[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] && [ -n \"$v\" ] || continue; case \"$v\" in \\#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]) r=$((0x$(printf %s \"$v\"|cut -c2-3))); g=$((0x$(printf %s \"$v\"|cut -c4-5))); b=$((0x$(printf %s \"$v\"|cut -c6-7))); v=\"38;2;$r;$g;$b\" ;; esac; printf '%s=%s:' \"$m\" \"$v\" >> \"$tmp\" ;; esac; done; mv \"$tmp\" \"$cf\"; true"  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 "; tmp=\"$icf.$$\"; mkdir -p \"${icf%/*}\"; : > \"$tmp\"; if [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | grep -qE 'icons[[:space:]]*=[[:space:]]*false'; then :; else printf ':' > \"$tmp\"; [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *icon*=*) m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); v=$(printf '%s\\n' \"$line\" | sed -n 's/.*icon[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] || continue; printf '%s=%s:' \"$m\" \"$v\" >> \"$tmp\" ;; esac; done; sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *icon_color*=*) m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); v=$(printf '%s\\n' \"$line\" | sed -n 's/.*icon_color[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] && [ -n \"$v\" ] || continue; case \"$v\" in \\#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]) r=$((0x$(printf %s \"$v\"|cut -c2-3))); g=$((0x$(printf %s \"$v\"|cut -c4-5))); b=$((0x$(printf %s \"$v\"|cut -c6-7))); v=\"38;2;$r;$g;$b\" ;; esac; printf 'ic.%s=%s:' \"$m\" \"$v\" >> \"$tmp\" ;; esac; done; fi; mv \"$tmp\" \"$icf\"; true"  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 "; tmp=\"$pf.$$\"; mkdir -p \"${pf%/*}\"; : > \"$tmp\"; [ -r \"$cfg\" ] && sed '/^[[:space:]]*--/d' \"$cfg\" | while IFS= read -r line; do case \"$line\" in *match*=*action*=*|*action*=*match*=*) printf '%s\\n' \"$line\" | grep -qE '[{,][[:space:]]*key[[:space:]]*=' && continue; m=$(printf '%s\\n' \"$line\" | sed -n 's/.*match[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); a=$(printf '%s\\n' \"$line\" | sed -n 's/.*action[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p'); [ -n \"$m\" ] && [ -n \"$a\" ] && printf '%s\\t%s\\n' \"$m\" \"$a\" >> \"$tmp\" ;; esac; done; mv \"$tmp\" \"$pf\"; true"  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_strcat _t3 ";1H"  ; Δ{_t3} · makes String
  let _t4 = rtcall axion_strcat _t3 "\n"  ; Δ{_t0 _t3} · makes String
  let _t4 = rtcall axion_strcat delta " + n) % n )); printf '%s' \"$ni\" > \"$i\"; sed -n \"$((ni+1))p\" \"$f\""  ; Δ{_t1 _t3} · makes String
  let _t4 = rtcall axion_system _t3  ; Δ{_t3}
  let _t4 = showInt idx  ; Δ{_t1 _t3} · makes String
  let _t4 = showInt start  ; Δ{_t0 _t2 _t3} · makes String
  let _t40 = con Cons "bash" _t39  ; Δ{_t39} · moves{_t39} · makes List$String
  let _t41 = con Cons "sh" _t40  ; Δ{_t40} · moves{_t40} · makes List$String
  let _t42 = con Cons "hs" _t41  ; Δ{_t41} · moves{_t41} · makes List$String
  let _t43 = con Cons "go" _t42  ; Δ{_t42} · moves{_t42} · makes List$String
  let _t44 = con Cons "tsx" _t43  ; Δ{_t43} · moves{_t43} · makes List$String
  let _t45 = con Cons "jsx" _t44  ; Δ{_t44} · moves{_t44} · makes List$String
  let _t46 = con Cons "ts" _t45  ; Δ{_t45} · moves{_t45} · makes List$String
  let _t47 = con Cons "js" _t46  ; Δ{_t46} · moves{_t46} · makes List$String
  let _t48 = con Cons "py" _t47  ; Δ{_t47} · moves{_t47} · makes List$String
  let _t49 = con Cons "rs" _t48  ; Δ{_t48} · moves{_t48} · makes List$String
  let _t5 = + poff 1  ; Δ{rng}
  let _t5 = - _t4 1  ; Δ{}
  let _t5 = == _t4 0  ; Δ{}
  let _t5 = call buildSnapshotCmd  ; Δ{_t0 _t1 _t2 _t3 _t4} · makes String
  let _t5 = call clampSel _t4 n  ; Δ{_t3}
  let _t5 = call csi _t4  ; Δ{_t4} · makes String
  let _t5 = call entryColor lsc ty raw  ; Δ{_t4} · makes String
  let _t5 = call errRedir  ; Δ{_t4} · makes String
  let _t5 = call iconsOf 0  ; Δ{_t1 _t2 _t3 _t4 tys} · makes String
  let _t5 = call iconsOf 0  ; Δ{_t1 _t2 _t3 _t4 tys} · makes String
  let _t5 = call listCodes _t3  ; Δ{_t3 _t4} · makes String
  let _t5 = call listCodes _t3  ; Δ{_t3 _t4} · makes String
  let _t5 = call listWidth cols  ; Δ{_t0 _t1 _t2 _t3 _t4}
  let _t5 = call okOr _t4 "mkdir failed" rows  ; Δ{}
  let _t5 = call okOr _t4 "mkfile failed" rows  ; Δ{}
  let _t5 = call paint "1;31" msg  ; Δ{_t2 _t3 _t4} · makes String
  let _t5 = call paint "1;36" msg  ; Δ{_t2 _t3 _t4} · makes String
  let _t5 = call shQuote _t4  ; Δ{_t0 _t2 _t3 _t4} · makes String
  let _t5 = call shQuote _t4  ; Δ{_t1 _t3 _t4} · makes String
  let _t5 = call trim _t4  ; Δ{_t2 _t4} · makes String
  let _t5 = call trim _t4  ; Δ{_t4} · makes String
  let _t5 = con Cons "bz2" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t5 = con Cons "conf" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t5 = con Cons "djvu" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t5 = con Cons "flv" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t5 = con Cons "wav" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t5 = con Cons "webp" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t5 = putStr _t4  ; Δ{_t4}
  let _t5 = rtcall axion_run _t4  ; Δ{_t4} · makes String
  let _t5 = rtcall axion_str_len acc  ; Δ{_t2 _t3 _t4}
  let _t5 = rtcall axion_strcat "  <N> j/k/G  repeat / go to line N (count prefix)\n" _t4  ; Δ{_t4} · makes String
  let _t5 = rtcall axion_strcat "/" acc  ; Δ{_t2 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat "; [ \"$ni\" -lt 0 ] && exit 0; [ \"$ni\" -ge \"$n\" ] && exit 0; " "printf '%s' \"$ni\" > \"$i\"; sed -n \"$((ni+1))p\" \"$f\""  ; Δ{_t1 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat "; cf=" _t4  ; Δ{_t1 _t4} · makes String
  let _t5 = rtcall axion_strcat "; defs=\"$km.defs\"; src=\"$km.src\"; T=$(printf '\\t'); mkdir -p \"${km%/*}\"; : > \"$km\"; : > \"$defs\"; [ -r \"$cfg\" ] || { rm -f \"$defs\"; exit 0; }; sed '/^[[:space:]]*--/d' \"$cfg\" > \"$src\"; " _t4  ; Δ{_t1 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat "; f=" _t4  ; Δ{_t0 _t1 _t4} · makes String
  let _t5 = rtcall axion_strcat "; icf=" _t4  ; Δ{_t1 _t4} · makes String
  let _t5 = rtcall axion_strcat "; m=$(stty -g 2>/dev/null); stty sane 2>/dev/null; ( " _t4  ; Δ{_t0 _t2 _t4} · makes String
  let _t5 = rtcall axion_strcat "; mkdir -p \"${f%/*}\"; [ -s \"$f\" ] || printf '%s\\n' \"$P\" > \"$f\"; " "printf '%s\\n' \"$P\" >> \"$f\"; n=$(grep -c '' \"$f\"); printf '%s' \"$((n-1))\" > \"$i\""  ; Δ{_t0 _t2 _t4} · makes String
  let _t5 = rtcall axion_strcat "; pf=" _t4  ; Δ{_t1 _t4} · makes String
  let _t5 = rtcall axion_strcat "; sf=" _t4  ; Δ{_t1 _t4} · makes String
  let _t5 = rtcall axion_strcat "; { " _t4  ; Δ{_t0 _t2 _t4} · makes String
  let _t5 = rtcall axion_strcat "ai=0; [ -r \"$i\" ] && read ai < \"$i\"; [ -z \"$ai\" ] && ai=0; " _t4  ; Δ{_t1 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat "kill -TERM -- -" _t4  ; Δ{_t4} · makes String
  let _t5 = rtcall axion_strcat "ni=$(( (ai + " _t4  ; Δ{_t1 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat "tmp=\"$f.$$\"; n=0; while IFS= read -r d; do if [ \"$n\" = \"$ai\" ]; then printf '%s\\n' \"$P\"; else printf '%s\\n' \"$d\"; fi; n=$((n+1)); done < \"$f\" > \"$tmp\"; " "mv \"$tmp\" \"$f\"; fi"  ; Δ{_t0 _t2 _t4} · makes String
  let _t5 = rtcall axion_strcat "x" _t4  ; Δ{_t0 _t1 _t2 _t4} · makes String
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t0 _t1 _t4} · makes String
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t0 _t1 _t4} · makes String
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t0 _t1 _t4} · makes String
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t0 _t1 _t4} · makes String
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
  let _t5 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
  let _t5 = rtcall axion_strcat _t2 _t4  ; Δ{_t4} · makes String
  let _t5 = rtcall axion_strcat _t4 " ;; esac"  ; Δ{_t0 _t1 _t2 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat _t4 ") | while IFS= read -r n; do p=\"$d/${n%/}\"; if [ -L \"$p\" ]; then { [ -e \"$p\" ] && printf 'l\\n' || printf 'b\\n'; }; elif [ -d \"$p\" ]; then printf 'd\\n'; elif [ -x \"$p\" ]; then printf 'x\\n'; else printf 'f\\n'; fi; done; } > \"$tmp\" 2>/dev/null; mv \"$tmp\" \"$t\""  ; Δ{_t0 _t2 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat _t4 ")"  ; Δ{_t1} · makes String
  let _t5 = rtcall axion_strcat _t4 prompt  ; Δ{_t2 _t3 _t4} · makes String
  let _t5 = rtcall axion_strcat mtime _t4  ; Δ{_t4} · makes String
  let _t5 = rtcall axion_write_file _t0 _t4  ; Δ{_t0 _t4}
  let _t5 = rtcall axion_write_file _t0 _t4  ; Δ{_t0 _t4}
  let _t5 = showInt n  ; Δ{_t2 _t3 _t4} · makes String
  let _t50 = con Cons "cc" _t49  ; Δ{_t49} · moves{_t49} · makes List$String
  let _t51 = con Cons "hpp" _t50  ; Δ{_t50} · moves{_t50} · makes List$String
  let _t52 = con Cons "cpp" _t51  ; Δ{_t51} · moves{_t51} · makes List$String
  let _t53 = con Cons "h" _t52  ; Δ{_t52} · moves{_t52} · makes List$String
  let _t6 = + b 3  ; Δ{_t2 _t5}
  let _t6 = - sel 1  ; Δ{_t3}
  let _t6 = call buildKeymapCmd  ; Δ{_t0 _t1 _t2 _t3 _t4 _t5} · makes String
  let _t6 = call charsFrom acc cur _t5  ; Δ{_t2 _t3 _t4}
  let _t6 = call cursorSgr _t5  ; Δ{_t4 _t5} · makes String
  let _t6 = call previewOn cols  ; Δ{_t0 _t1 _t2 _t3 _t4}
  let _t6 = call settingsFile 0  ; Δ{_t1 _t3 _t5} · makes String
  let _t6 = call shQuote winNames  ; Δ{_t0 _t2 _t3 _t5} · makes String
  let _t6 = call stPos sel total  ; Δ{_t5} · makes String
  let _t6 = call windowLines raw start mx  ; Δ{_t1 _t2 _t3 _t4 _t5 tys} · makes List$String
  let _t6 = call windowLines raw start mx  ; Δ{_t1 _t2 _t3 _t4 _t5 tys} · makes List$String
  let _t6 = con Cons "avi" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
  let _t6 = con Cons "bmp" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
  let _t6 = con Cons "cfg" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
  let _t6 = con Cons "epub" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
  let _t6 = con Cons "flac" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
  let _t6 = con Cons "xz" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
  let _t6 = if _t2 then
  let _t6 = if _t5 then
  let _t6 = rtcall axion_strcat "  t  new tab           T  close tab      ] / [  next / prev tab\n" _t5  ; Δ{_t5} · makes String
  let _t6 = rtcall axion_strcat " ;; *) " _t5  ; Δ{_t0 _t1 _t2 _t3 _t5} · makes String
  let _t6 = rtcall axion_strcat " || tar -tf " _t5  ; Δ{_t0 _t5} · makes String
  let _t6 = rtcall axion_strcat "; (" _t5  ; Δ{_t0 _t2 _t3 _t5} · makes String
  let _t6 = rtcall axion_strcat "; [ -s \"$f\" ] || exit 0; n=$(grep -c '' \"$f\"); [ \"$n\" -le 1 ] && exit 0; " _t5  ; Δ{_t1 _t3 _t5} · makes String
  let _t6 = rtcall axion_strcat "; [ -s \"$f\" ] || exit 0; n=$(grep -c '' \"$f\"); ai=0; [ -r \"$i\" ] && read ai < \"$i\"; [ -z \"$ai\" ] && ai=0; " _t5  ; Δ{_t1 _t3 _t5} · makes String
  let _t6 = rtcall axion_strcat "\n" _t5  ; Δ{_t3 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat "\n" _t5  ; Δ{_t3 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat "\n" _t5  ; Δ{_t5} · makes String
  let _t6 = rtcall axion_strcat "] (" _t5  ; Δ{_t1 _t5} · makes String
  let _t6 = rtcall axion_strcat "if [ ! -s \"$f\" ]; then printf '%s\\n' \"$P\" > \"$f\"; printf 0 > \"$i\"; else " _t5  ; Δ{_t0 _t2 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat _t1 _t5  ; Δ{_t0 _t1 _t5} · makes String
  let _t6 = rtcall axion_strcat _t1 _t5  ; Δ{_t1 _t5} · makes String
  let _t6 = rtcall axion_strcat _t1 _t5  ; Δ{_t1 _t5} · makes String
  let _t6 = rtcall axion_strcat _t1 _t5  ; Δ{_t1 _t5} · makes String
  let _t6 = rtcall axion_strcat _t1 _t5  ; Δ{_t1 _t5} · makes String
  let _t6 = rtcall axion_strcat _t2 _t5  ; Δ{_t0 _t1 _t2 _t5} · makes String
  let _t6 = rtcall axion_strcat _t2 _t5  ; Δ{_t0 _t2 _t5} · makes String
  let _t6 = rtcall axion_strcat _t2 _t5  ; Δ{_t0 _t2 _t5} · makes String
  let _t6 = rtcall axion_strcat _t3 _t5  ; Δ{_t1 _t3 _t5} · makes String
  let _t6 = rtcall axion_strcat _t3 _t5  ; Δ{_t2 _t3 _t5} · makes String
  let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t0 _t2 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t1 _t3 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t2 _t3 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat _t4 _t5  ; Δ{_t4 _t5} · makes String
  let _t6 = rtcall axion_strcat _t5 "  —  any key"  ; Δ{_t2 _t3 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat _t5 "  —  any key"  ; Δ{_t2 _t3 _t4 _t5} · makes String
  let _t6 = rtcall axion_strcat _t5 " item(s)…"  ; Δ{_t2 _t3 _t4 _t5} · makes String
  let _t6 = showInt _t5  ; Δ{rng} · makes String
  let _t7 = + poff ph  ; Δ{_t6 rng}
  let _t7 = call cursorBack _t6  ; Δ{_t2 _t3 _t4} · makes String
  let _t7 = call drawRows$own2_3 _t4 _t5 _t6 tys start sel marked prog cwd lw prev  ; Δ{_t1 _t2 _t3 _t4 _t5 _t6 tys} · moves{_t6 tys} · makes String
  let _t7 = call drawRows$own2_3 _t4 _t5 _t6 tys start sel marked prog cwd lw prev  ; Δ{_t1 _t2 _t3 _t4 _t5 _t6 tys} · moves{_t6 tys} · makes String
  let _t7 = call okOr _t6 _t3 rows  ; Δ{}
  let _t7 = call pick _t6 ls  ; Δ{_t2 _t5} · makes String
  let _t7 = call shQuote _t6  ; Δ{_t1 _t3 _t5 _t6} · makes String
  let _t7 = call stPermsC info  ; Δ{_t5 _t6} · makes String
  let _t7 = call stripSlash raw  ; Δ{_t4 _t6} · makes String
  let _t7 = call windowPaths cwd raw _t5 _t6  ; Δ{_t3} · makes String
  let _t7 = con Cons "gif" _t6  ; Δ{_t6} · moves{_t6} · makes List$String
  let _t7 = con Cons "gz" _t6  ; Δ{_t6} · moves{_t6} · makes List$String
  let _t7 = con Cons "ini" _t6  ; Δ{_t6} · moves{_t6} · makes List$String
  let _t7 = con Cons "mov" _t6  ; Δ{_t6} · moves{_t6} · makes List$String
  let _t7 = if _t6 then
  let _t7 = rtcall axion_strcat "  b  set bookmark      B  jump to bookmark        1-9  favourites\n" _t6  ; Δ{_t6} · makes String
  let _t7 = rtcall axion_strcat " " _t6  ; Δ{_t2 _t3 _t4 _t6} · makes String
  let _t7 = rtcall axion_strcat " && f=" _t6  ; Δ{_t0 _t6} · makes String
  let _t7 = rtcall axion_strcat " && f=" _t6  ; Δ{_t0 _t6} · makes String
  let _t7 = rtcall axion_strcat "; " _t6  ; Δ{_t0 _t1 _t2 _t3 _t4 _t5 _t6} · makes String
  let _t7 = rtcall axion_strcat "; P=" _t6  ; Δ{_t0 _t6} · makes String
  let _t7 = rtcall axion_strcat "; [ -s \"$f\" ] || exit 0; n=$(grep -c '' \"$f\"); ni=" _t6  ; Δ{_t1 _t3 _t6} · makes String
  let _t7 = rtcall axion_strcat "; i=" _t6  ; Δ{_t0 _t2 _t6} · makes String
  let _t7 = rtcall axion_strcat "; km=" _t6  ; Δ{_t1 _t6} · makes String
  let _t7 = rtcall axion_strcat "; mkdir -p \"${f%/*}\"; ai=0; [ -r \"$i\" ] && read ai < \"$i\" 2>/dev/null; [ -z \"$ai\" ] && ai=0; " _t6  ; Δ{_t0 _t2 _t4 _t6} · makes String
  let _t7 = rtcall axion_strcat "@" _t6  ; Δ{_t0 _t1 _t6} · makes String
  let _t7 = rtcall axion_strcat "if [ -L \"$f\" ]; then r=$(readlink \"$f\"); if [ -e \"$f\" ]; then l=\"-> $r\"; else l=\"-> $r (broken)\"; fi; else l=\"\"; fi; " "printf '%s\\n%s\\n%s\\n%s\\n' \"$p\" \"${h:-$s}\" \"$t\" \"$l\"; done; } > \"$tmp\" 2>/dev/null; mv \"$tmp\" \"$m\""  ; Δ{_t0 _t2 _t3 _t5 _t6} · makes String
  let _t7 = rtcall axion_strcat _t0 _t6  ; Δ{_t0 _t6} · makes String
  let _t7 = rtcall axion_strcat _t1 _t6  ; Δ{_t1 _t6} · makes String
  let _t7 = rtcall axion_strcat _t2 _t6  ; Δ{_t2 _t6} · makes String
  let _t7 = rtcall axion_strcat _t2 _t6  ; Δ{_t6} · makes String
  let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t0 _t1 _t2 _t3 _t6} · makes String
  let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t0 _t2 _t3 _t6} · makes String
  let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t1 _t3 _t6} · makes String
  let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t1 _t3 _t6} · makes String
  let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t2 _t3 _t6} · makes String
  let _t7 = rtcall axion_strcat _t4 _t6  ; Δ{_t2 _t3 _t4 _t6} · makes String
  let _t7 = rtcall axion_strcat _t4 _t6  ; Δ{_t2 _t3 _t4 _t6} · makes String
  let _t7 = rtcall axion_strcat cwd _t6  ; Δ{_t3 _t4 _t6} · makes String
  let _t7 = rtcall axion_strcat cwd _t6  ; Δ{_t3 _t4 _t6} · makes String
  let _t7 = rtcall axion_strcat size _t6  ; Δ{_t6} · makes String
  let _t8 = - listW 1  ; Δ{_t4 _t6 _t7}
  let _t8 = call drawRows$own2_3 _t1 _t2 _t3 _t4 start sel paths "trash" cwd _t5 _t7  ; Δ{_t0 _t1 _t2 _t3 _t4} · moves{_t3 _t4} · makes String
  let _t8 = call previewsFile 0  ; Δ{_t1 _t3 _t5 _t7} · makes String
  let _t8 = call sepSeg lw mx prev  ; Δ{_t1 _t2 _t3 _t7} · makes String
  let _t8 = call sepSeg lw mx prev  ; Δ{_t1 _t2 _t3 _t7} · makes String
  let _t8 = call stMetaC info  ; Δ{_t5 _t6 _t7} · makes String
  let _t8 = call trim _t7  ; Δ{_t2 _t5 _t7} · makes String
  let _t8 = con Cons "hcl" _t7  ; Δ{_t7} · moves{_t7} · makes List$String
  let _t8 = con Cons "png" _t7  ; Δ{_t7} · moves{_t7} · makes List$String
  let _t8 = con Cons "tar" _t7  ; Δ{_t7} · moves{_t7} · makes List$String
  let _t8 = con Cons "webm" _t7  ; Δ{_t7} · moves{_t7} · makes List$String
  let _t8 = if _t2 then
  let _t8 = putStr _t7  ; Δ{_t7}
  let _t8 = rtcall axion_strcat "  x  attributes      X  toggle +x       i  size (du)\n" _t7  ; Δ{_t7} · makes String
  let _t8 = rtcall axion_strcat "; i=" _t7  ; Δ{_t1 _t7} · makes String
  let _t8 = rtcall axion_strcat "; i=" _t7  ; Δ{_t1 _t7} · makes String
  let _t8 = rtcall axion_strcat "; tmp=\"$t.$$\"; { printf '%s\\n' " _t7  ; Δ{_t0 _t2 _t7} · makes String
  let _t8 = rtcall axion_strcat "s=${o%%|*}; t=${o#*|}; t=${t%%.*}; p=${o##*|}; h=$(printf %s \"$s\" | numfmt --to=iec 2>/dev/null); " _t7  ; Δ{_t0 _t2 _t3 _t5 _t6 _t7} · makes String
  let _t8 = rtcall axion_strcat "src=\"$th\"; " _t7  ; Δ{_t0 _t1 _t2 _t7} · makes String
  let _t8 = rtcall axion_strcat _t0 _t7  ; Δ{_t0 _t7} · makes String
  let _t8 = rtcall axion_strcat _t0 _t7  ; Δ{_t0 _t7} · makes String
  let _t8 = rtcall axion_strcat _t0 _t7  ; Δ{_t0 _t7} · makes String
  let _t8 = rtcall axion_strcat _t1 _t7  ; Δ{_t0 _t1 _t7} · makes String
  let _t8 = rtcall axion_strcat _t1 _t7  ; Δ{_t1 _t7} · makes String
  let _t8 = rtcall axion_strcat _t2 _t7  ; Δ{_t0 _t2 _t7} · makes String
  let _t8 = rtcall axion_strcat _t3 _t7  ; Δ{_t1 _t3 _t7} · makes String
  let _t8 = rtcall axion_strcat _t3 _t7  ; Δ{_t2 _t3 _t7} · makes String
  let _t8 = rtcall axion_strcat _t3 _t7  ; Δ{_t2 _t3 _t7} · makes String
  let _t8 = rtcall axion_strcat _t4 _t7  ; Δ{_t0 _t2 _t4 _t7} · makes String
  let _t8 = rtcall axion_strcat _t4 _t7  ; Δ{_t2 _t3 _t4 _t7} · makes String
  let _t8 = rtcall axion_strcat _t5 _t7  ; Δ{_t0 _t1 _t2 _t3 _t4 _t5 _t7} · makes String
  let _t8 = rtcall axion_strcat acc _t7  ; Δ{_t2 _t3 _t4 _t7} · makes String
  let _t8 = rtcall axion_system _t7  ; Δ{_t7}
  let _t8 = rtcall axion_write_file _t4 _t7  ; Δ{_t3 _t4 _t7}
  let _t8 = rtcall axion_write_file _t4 _t7  ; Δ{_t3 _t4 _t7}
  let _t8 = showInt _t7  ; Δ{_t6 rng} · makes String
  let _t9 = 1  ; Δ{_t4 _t6 _t7}
  let _t9 = call frameInfo cwd sel  ; Δ{_t1 _t2 _t3 _t7 _t8} · makes String
  let _t9 = call infoMime info  ; Δ{_t1 _t2 _t3 _t7 _t8} · makes String
  let _t9 = call okOrErr _t8 "chmod failed" rows  ; Δ{}
  let _t9 = call paint "1;33" _t8  ; Δ{_t2 _t3 _t8} · makes String
  let _t9 = call pick b ls  ; Δ{_t2 _t5 _t8} · makes String
  let _t9 = call shQuote _t8  ; Δ{_t1 _t3 _t5 _t7 _t8} · makes String
  let _t9 = call stMarksC marked prog  ; Δ{_t5 _t6 _t7 _t8} · makes String
  let _t9 = con Cons "jpeg" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
  let _t9 = con Cons "mkv" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
  let _t9 = con Cons "tf" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
  let _t9 = if _t0 then
  let _t9 = rtcall axion_strcat "  n  mkdir           f  mkfile          r  rename   e  refresh\n" _t8  ; Δ{_t8} · makes String
  let _t9 = rtcall axion_strcat " | while IFS= read -r n; do [ -z \"$n\" ] && continue; f=\"$d/${n%/}\"; o=$(stat -c '%s|%y|%A' -- \"$f\" 2>/dev/null); " _t8  ; Δ{_t0 _t2 _t3 _t5 _t6 _t8} · makes String
  let _t9 = rtcall axion_strcat "; " _t8  ; Δ{_t0 _t1 _t2 _t3 _t4 _t8} · makes String
  let _t9 = rtcall axion_strcat "; f=" _t8  ; Δ{_t0 _t8} · makes String
  let _t9 = rtcall axion_strcat "; i=" _t8  ; Δ{_t0 _t2 _t8} · makes String
  let _t9 = rtcall axion_strcat "; i=" _t8  ; Δ{_t1 _t8} · makes String
  let _t9 = rtcall axion_strcat "x" _t8  ; Δ{_t0 _t8} · makes String
  let _t9 = rtcall axion_strcat _t1 _t8  ; Δ{_t1 _t8} · makes String
  let _t9 = rtcall axion_strcat _t1 _t8  ; Δ{_t1 _t8} · makes String
  let _t9 = rtcall axion_strcat _t2 _t8  ; Δ{_t0 _t1 _t2 _t8} · makes String
  let _t9 = rtcall axion_strcat _t2 _t8  ; Δ{_t0 _t2 _t8} · makes String
  let _t9 = rtcall axion_strcat _t2 _t8  ; Δ{_t2 _t8} · makes String
  let _t9 = rtcall axion_strcat _t2 _t8  ; Δ{_t2 _t8} · makes String
  let _t9 = rtcall axion_strcat _t8 "p"  ; Δ{_t6 _t8 rng} · makes String
  let _t9 = rtcall axion_strcat prompt _t8  ; Δ{_t2 _t3 _t4 _t8} · makes String
  let a = call lookupAction km s  ; Δ{} · makes String
  let c = call clip s w  ; Δ{} · makes String
  let c = call cursorColor col  ; Δ{} · makes String
  let c = call lscVal icfg "di"  ; Δ{} · makes String
  let c = call lscVal icfg "ex"  ; Δ{} · makes String
  let c = call lscVal icfg "ln"  ; Δ{} · makes String
  let c = call lscVal icfg "or"  ; Δ{} · makes String
  let c = call lscVal icfg _t0  ; Δ{_t0} · makes String
  let c = call lscVal icfg _t0  ; Δ{_t0} · makes String
  let c = call lscVal lsc "*"  ; Δ{} · makes String
  let c = call lscVal lsc "di"  ; Δ{} · makes String
  let c = call lscVal lsc "ex"  ; Δ{} · makes String
  let c = call lscVal lsc "ln"  ; Δ{} · makes String
  let c = call lscVal lsc "or"  ; Δ{} · makes String
  let c = call lscVal lsc _t0  ; Δ{_t0} · makes String
  let c = call setting "cursorcolor"  ; Δ{} · makes String
  let c = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let cc = call catColor lsc ext  ; Δ{} · makes String
  let cc = call lscVal icfg _t1  ; Δ{_t1} · makes String
  let cur = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let cur = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let e = call extOf _t0  ; Δ{_t0} · makes String
  let fav = rtcall axion_getenv _t0  ; Δ{_t0} · makes String
  let h = call maxItems rows  ; Δ{}
  let i = call lastSlash p _t1  ; Δ{}
  let i = call lineOffset s idx  ; Δ{}
  let i = call listSep s  ; Δ{}
  let i = call nlIdx s  ; Δ{}
  let i = call nlIdx s  ; Δ{}
  let i = call tabIdx line  ; Δ{}
  let i = call tabIdx line  ; Δ{}
  let ic = call iconColor icfg ty raw  ; Δ{} · makes String
  let k = call lastIndex 46 s 0 -1  ; Δ{}
  let k = rtcall axion_read_key 0  ; Δ{} · makes String
  let k = rtcall axion_read_key_timeout ms  ; Δ{} · makes String
  let km = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let l = call infoLink info  ; Δ{} · makes String
  let label = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
  let lw = call listWidth cols  ; Δ{tys}
  let lw = call listWidth cols  ; Δ{tys}
  let mc = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let mc = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let msel = call searchSel$own0 _t0 acc osel  ; Δ{_t0} · moves{_t0}
  let mx = call maxItems rows  ; Δ{}
  let mx = call maxItems rows  ; Δ{}
  let mx = call maxItems rows  ; Δ{}
  let mx = call maxItems rows  ; Δ{}
  let n = call countLines raw  ; Δ{}
  let nm = call rdtName ln  ; Δ{ty} · makes String
  let nm = call rdtName ln  ; Δ{} · makes String
  let p = - poff _t0  ; Δ{}
  let p = call infoPerms info  ; Δ{} · makes String
  let pat = rtcall axion_strcat key "="  ; Δ{} · makes String
  let prev = if _t0 then
  let prev = if _t0 then
  let q = rtcall axion_read_file _t0  ; Δ{_t0} · makes String
  let rng = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
  let sed = rtcall axion_strcat _t6 _t10  ; Δ{_t10 _t6 rng} · makes String
  let start = call viewStart sel _t0 mx  ; Δ{}
  let start = call viewStart sel total mx  ; Δ{}
  let start = call viewStart sel total mx  ; Δ{}
  let start = call viewStart sel total mx  ; Δ{}
  let t = call findChar 9 r 0 _t0  ; Δ{}
  let t = call topRow 0  ; Δ{}
  let tb = call infoTabs info  ; Δ{} · makes String
  let total = call countLines raw  ; Δ{}
  let total = call countLines raw  ; Δ{}
  let total = call countLines raw  ; Δ{}
  let ty = call rdtCode ln  ; Δ{} · makes String
  let tys = call frameTys cwd start mx  ; Δ{} · makes List$String
  let tys = call frameTys cwd start mx  ; Δ{} · makes List$String
  let v = rtcall axion_getenv "VISUAL"  ; Δ{} · makes String
  let v = rtcall axion_getenv name  ; Δ{} · makes String
  ret " 2>\"$HOME/.cache/axfm/err\""  ; Δ{}
  ret "1;38;2;122;162;247"  ; Δ{}
  ret "1;38;2;122;162;247;48;2;41;46;66"  ; Δ{}
  ret "1;38;2;247;118;142"  ; Δ{}
  ret "38;2;122;162;247"  ; Δ{}
  ret "38;2;122;162;247"  ; Δ{}
  ret "38;2;125;207;255"  ; Δ{}
  ret "38;2;158;206;106"  ; Δ{}
  ret "38;2;187;154;247"  ; Δ{}
  ret "38;2;224;175;104"  ; Δ{}
  ret "38;2;247;118;142"  ; Δ{}
  ret "38;2;86;95;137"  ; Δ{}
  ret "\u{1b}"  ; Δ{}
  ret "if [ -r \"$cg\" ]; then cat \"$cg\" > \"$cs.$$\" && mv -f \"$cs.$$\" \"$cs\"; else rm -f \"$cs\"; fi"  ; Δ{}
  ret "{ [ -f \"$k\" ] && ! [ \"$src\" -nt \"$k\" ]; }"  ; Δ{}
  ret "{ [ -f \"$th\" ] && [ \"$th\" -nt \"$src\" ]; }"  ; Δ{}
  ret "{ pdftoppm -png -f 1 -l 1 -r 96 -singlefile \"$src\" \"${th%.png}.$$\" 2>/dev/null; mv \"${th%.png}.$$.png\" \"$th\" 2>/dev/null; }"  ; Δ{}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{}
  ret + _t0 2  ; Δ{}
  ret + _t1 1  ; Δ{}
  ret + poff _t0  ; Δ{}
  ret 40  ; Δ{}
  ret 60  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret == _t0 100  ; Δ{}
  ret == _t1 0  ; Δ{}
  ret == _t1 0  ; Δ{}
  ret == _t2 0  ; Δ{}
  ret == _t2 0  ; Δ{}
  ret == _t3 0  ; Δ{}
  ret == x y  ; Δ{}
  ret > _t0 0  ; Δ{}
  ret > _t0 4  ; Δ{}
  ret > _t1 0  ; Δ{}
  ret > _t2 0  ; Δ{}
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
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call any$$hoflamcap1 acc xs  ; Δ{}
  ret call any$$hoflamcap1$own1 acc xs  ; Δ{}
  ret call baseAfter s _t1  ; Δ{} · makes String
  ret call bulkReport _t1  ; Δ{} · makes String
  ret call bulkReport _t1  ; Δ{} · makes String
  ret call bulkReport _t1  ; Δ{} · makes String
  ret call bulkReport _t1  ; Δ{} · makes String
  ret call bulkStash os ns tag i  ; Δ{} · makes List$Int
  ret call capLine 1  ; Δ{} · makes String
  ret call clGo s 0 _t0  ; Δ{}
  ret call clampNeg _t1 from  ; Δ{}
  ret call clampNeg _t2 from  ; Δ{}
  ret call clipGo s 0 _t0 0 w  ; Δ{} · makes String
  ret call cmdGo prompt rows cwd "" 0  ; Δ{} · makes String
  ret call cmdGo prompt rows cwd _t0 _t1  ; Δ{_t0} · moves{_t0} · makes String
  ret call cmdGo prompt rows cwd _t0 _t1  ; Δ{_t0} · moves{_t0} · makes String
  ret call dblNl s 0 _t0  ; Δ{}
  ret call dirBefore s _t1  ; Δ{} · makes String
  ret call dispatchWait cwd sel marked prog hidden rows cols raw poff _t0  ; Δ{_t0} · moves{_t0}
  ret call elemBy$String$own1 p _t0  ; Δ{_t0} · moves{_t0}
  ret call filter$$hoflamcap0 fq hidden _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call filter$$hoflamcap0 fq hidden _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call forceWrite _t3 _t4  ; Δ{_t4} · moves{_t4} · makes String
  ret call fromMaybe$Int 0 _t3  ; Δ{_t3} · moves{_t3}
  ret call fromMaybe$Int 24 _t2  ; Δ{_t2} · moves{_t2}
  ret call fromMaybe$Int 80 _t2  ; Δ{_t2} · moves{_t2}
  ret call hoflam11 eta$1 eta$2  ; Δ{} · makes List$String
  ret call infixGo q s 0 _t2  ; Δ{}
  ret call ippGo$own0 _t0 acc  ; Δ{_t0} · moves{_t0}
  ret call joinPaths$own1 cwd _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call joinPaths$own1 cwd _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call kittenRenderSrc _t0 _t1 _t3 _t5  ; Δ{} · makes String
  ret call laGo$own0 _t0 k  ; Δ{_t0} · moves{_t0} · makes String
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call linesFrom s 0 _t0  ; Δ{} · makes List$String
  ret call loGo s idx 0 _t0  ; Δ{}
  ret call loop cwd _t1 marked prog hidden rows _t2 raw  ; Δ{}
  ret call loopAt cwd sel marked prog hidden rows cols raw 0  ; Δ{}
  ret call map$$hoflamcap2 cwd xs  ; Δ{} · makes List$String
  ret call map$$hoflamcap2$own1 cwd xs  ; Δ{} · makes List$String
  ret call nlScan s 0  ; Δ{}
  ret call not _t1  ; Δ{}
  ret call pick$own1 0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call qlGo$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret call rdtPartGo _t1 _t2 _t3  ; Δ{_t1 _t2 _t3} · moves{_t1 _t2 _t3} · makes List$String
  ret call rdtVisible hidden fq y  ; Δ{}
  ret call reverse$String _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  ret call reverse$String _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  ret call reverseOnto$String xs _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call searchLoop cwd sel marked prog hidden rows cols raw sel ""  ; Δ{}
  ret call selMimeOf path  ; Δ{} · makes String
  ret call sepGo col t _t1  ; Δ{} · makes String
  ret call spGo cmd rep 0  ; Δ{} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call strConcat$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call strConcat$own0 _t2  ; Δ{_t2} · moves{_t2} · makes String
  ret call t2n s 0  ; Δ{} · makes String
  ret call tabScan s 0  ; Δ{}
  ret call tabSwitch cwd sel marked prog hidden rows "-1"  ; Δ{}
  ret call tabSwitch cwd sel marked prog hidden rows "1"  ; Δ{}
  ret call wlGo s _t0 _t1 count  ; Δ{} · makes List$String
  ret call wordBack s _t0  ; Δ{}
  ret call wordsFrom s 0 _t0  ; Δ{} · makes List$String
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
  ret case _t10 of
  ret case _t10 of
  ret case _t13 of
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t2 of
  ret case _t3 of
  ret case _t4 of
  ret case _t4 of
  ret case _t4 of
  ret case _t5 of
  ret case _t5 of
  ret case _t5 of
  ret case _t5 of
  ret case _t5 of
  ret case _t7 of
  ret case _t8 of
  ret case _t8 of
  ret case _t8 of
  ret case _t9 of
  ret case m of
  ret case olds of
  ret case olds of
  ret case olds of
  ret case olds of
  ret case olds of
  ret case olds of
  ret case olds of
  ret case olds of
  ret case ps of
  ret case rs of
  ret case rs of
  ret case win of
  ret case win of
  ret case win of
  ret case win of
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
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons "c" _t53  ; Δ{_t53} · moves{_t53} · makes List$String
  ret con Cons "jpg" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
  ret con Cons "mp3" _t6  ; Δ{_t6} · moves{_t6} · makes List$String
  ret con Cons "mp4" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
  ret con Cons "pdf" _t6  ; Δ{_t6} · moves{_t6} · makes List$String
  ret con Cons "zip" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
  ret con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$String
  ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
  ret con Cons z a  ; Δ{} · makes List$String
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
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
  ret if _t2 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t3 then
  ret if _t4 then
  ret if _t4 then
  ret if _t4 then
  ret if _t6 then
  ret if _t8 then
  ret if _t9 then
  ret if active then
  ret if b then
  ret if prev then
  ret if prev then
  ret if prev then
  ret if yes then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret rtcall axion_strcat "{ [ \"$(stat -Lc %s -- \"$src\" 2>/dev/null || echo 0)\" -gt 1000000 ] && command -v magick >/dev/null 2>&1 && magick -define jpeg:size=$((W*2))x$((H*2)) \"$src[0]\" -auto-orient -thumbnail \"${W}x${H}\" -define png:compression-level=1 \"png:$k.$$.png\" 2>/dev/null && img2sixel -S -d none \"$k.$$.png\" >\"$k.$$.t\" 2>/dev/null && mv \"$k.$$.t\" \"$k\"; } || { " "dim=$(identify -ping -format '%wx%h' \"$src\"[0] 2>/dev/null); [ -n \"$dim\" ] || dim=$(file -bL -- \"$src\" 2>/dev/null|grep -oE '[0-9]+ ?x ?[0-9]+'|tr -d ' '|sort -t x -k1,1n|tail -1); iw=${dim%x*}; ih=${dim#*x}; if [ -n \"$dim\" ] && [ \"$((iw*H))\" -ge \"$((ih*W))\" ]; then f=\"-w $W\"; else f=\"-h $H\"; fi; [ -n \"$dim\" ] || f=\"-w $W\"; img2sixel -S -d none $f -- \"$src\" >\"$k.$$.t\" 2>/dev/null && mv \"$k.$$.t\" \"$k\"; }; rm -f \"$k.$$.png\" \"$k.$$.t\""  ; Δ{} · makes String
  ret rtcall axion_substr 0 1 ln  ; Δ{} · makes String
  ret rtcall axion_substr 0 _t0 s  ; Δ{} · makes String
  ret rtcall axion_substr 0 _t0 s  ; Δ{} · makes String
  ret rtcall axion_substr 1 _t1 ln  ; Δ{} · makes String
  ret rtcall axion_substr _t0 _t4 s  ; Δ{} · makes String
  ret rtcall axion_substr j _t1 s  ; Δ{} · makes String
  ret s  ; Δ{}
  ret x  ; Δ{}
/=$Int x y  =
/=$String x y  =
</> a b  =
<=$Int x y  =
>=$Int x y  =
absPath d  =
actionKey a  =
actionPick s kc  =
all p xs  =
allPaths cwd hidden  =
allPathsOf cwd raw  =
any$$hoflam13 xs  =
any$$hoflamcap1 _cap0 xs  =
any$$hoflamcap1$own1 _cap0 xs  =
archiveExts  =
archiveList path  =
arrowKey b  =
audioExts  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
backOverCont s i  =
barSgr prog  =
baseAfter s k  =
baseName s  =
bookmarkFile d  =
bottomMatch raw q from  =
buildColorsCmd  =
buildConfig d  =
buildConfigGuard  =
buildIconsCmd  =
buildInfo size mtime link perms tabs  =
buildKeymapCmd  =
buildPreviewsCmd  =
buildSettingsCmd  =
buildSnapshotCmd  =
builtinPreview path px pw ph mime poff hidden  =
bulkCheckEdited cwd olds edited  =
bulkCheckEdited$own1 cwd olds edited  =
bulkCheckEdited$own1_2 cwd olds edited  =
bulkCheckEdited$own2 cwd olds edited  =
bulkCheckNews olds news  =
bulkCheckNews$own0 olds news  =
bulkCheckNews$own0_1 olds news  =
bulkCheckNews$own1 olds news  =
bulkCheckRun olds news problem  =
bulkCheckRun$own0 olds news problem  =
bulkCheckRun$own0_1 olds news problem  =
bulkCheckRun$own1 olds news problem  =
bulkClash olds news d  =
bulkGo olds news tag  =
bulkGo$own0 olds news tag  =
bulkGo$own0_1 olds news tag  =
bulkGo$own1 olds news tag  =
bulkPlace olds news rcs tag i  =
bulkPlace$own0 olds news rcs tag i  =
bulkPlace$own0_2 olds news rcs tag i  =
bulkPlace$own1 olds news rcs tag i  =
bulkPlace$own1_2 olds news rcs tag i  =
bulkPlace$own2 olds news rcs tag i  =
bulkPlaceOne o n t  =
bulkProblem olds news  =
bulkReport fails  =
bulkRestore o t  =
bulkRun cwd marked tmp  =
bulkStash olds news tag i  =
bulkStashNext os ns tag i  =
bulkTakenMsg t  =
bulkTmp d  =
bulkTmpName o tag i  =
capLine n  =
capsFile d  =
captureMeta cwd start winNames  =
captureMetaCmd cwd start winNames  =
catColor lsc ext  =
catOf e  =
catOrBuiltin lsc ext  =
catOrBuiltinIcon icfg ext  =
cdFile d  =
charsFrom s i n  =
clGo s i n  =
clampNeg a from  =
clampSel i n  =
classifyBody cwd hidden  =
classifyNow cwd hidden  =
clip s w  =
clipAnsi s w  =
clipGo s i n vis w  =
clipGoParts s i n vis w  =
cmdCsi prompt rows cwd acc cur b2  =
cmdEsc prompt rows cwd acc cur b1  =
cmdGo prompt rows cwd acc cur  =
cmdKey prompt rows cwd acc cur k  =
cmdLine prompt rows cwd  =
cmdLineInit prompt rows cwd init  =
cmdTab prompt rows cwd acc  =
cmdTilde prompt rows cwd acc cur n t  =
codeExts  =
codePreviewCmd path poff ph  =
colorCell cell i sel col  =
colorForExt e  =
colorsFile d  =
colsOf sz  =
configFile d  =
confirm prompt rows  =
confirmDefYes prompt rows  =
confirmKey prompt rows  =
confirmYes k  =
consLine s i n j  =
consWord s i n j  =
contByte s i  =
copyToClip path  =
copy~$List$String x  =
copy~$List$String$own0 x  =
count p xs  =
countLines s  =
csi s  =
cursorBack n  =
cursorColor col  =
cursorSgr col  =
cutRange s a b  =
dblNl s i n  =
digitStart k  =
dirBefore s k  =
dirColor lsc  =
dirIcon icfg  =
dirName s  =
dirPrevGo lsc icfg xs r px pw skip maxRow  =
dirPrevGo$own2 lsc icfg xs r px pw skip maxRow  =
dirPrevGoParts lsc icfg xs r px pw skip maxRow off  =
dirPrevGoParts$own2 lsc icfg xs r px pw skip maxRow off  =
dirPrevRow lsc icfg pw ln  =
dirPreview path px pw ph poff hidden  =
dispatchWait cwd sel marked prog hidden rows cols raw poff key  =
doAttr cwd sel marked prog hidden rows raw  =
doBulk cwd sel marked prog hidden rows  =
doChmod cwd sel marked prog hidden rows raw  =
doCopyPath cwd sel marked prog hidden rows cols raw  =
doDiskUsage cwd sel marked prog hidden rows cols raw  =
doFilter cwd sel marked prog hidden rows  =
doGoDir cwd sel marked prog hidden rows  =
doHelp cwd sel marked prog hidden rows  =
doJumpMark cwd sel marked prog hidden rows  =
doMkdir cwd sel marked prog hidden rows  =
doMkfile cwd sel marked prog hidden rows  =
doPaste cwd sel marked prog hidden rows  =
doPasteRun cwd sel marked prog hidden rows  =
doRename cwd sel marked prog hidden rows raw  =
doRenameOne cwd sel marked prog hidden rows raw  =
doRestore cwd sel marked prog hidden rows  =
doRunList cwd sel marked prog hidden rows cols raw items  =
doSearch cwd sel marked prog hidden rows cols raw  =
doSetMark cwd sel marked prog hidden rows  =
doShell cwd sel marked prog hidden rows  =
doSort cwd sel marked prog hidden rows  =
doTabClose cwd sel marked prog hidden rows  =
doTabGo cwd sel marked prog hidden rows key  =
doTabNew cwd sel marked prog hidden rows  =
doTabNext cwd sel marked prog hidden rows  =
doTabPrev cwd sel marked prog hidden rows  =
doTrash cwd sel marked prog hidden rows cols raw paths prompt  =
doUserCmd cwd sel marked prog hidden rows cols raw cmd  =
doUserCmdTty cwd sel marked prog hidden rows raw cmd  =
docExts  =
drawLines xs r px pw maxRow  =
drawLines$own0 xs r px pw maxRow  =
drawLinesAnsi xs r px pw maxRow  =
drawLinesAnsi$own0 xs r px pw maxRow  =
drawLinesAnsiParts xs r px pw maxRow off  =
drawLinesAnsiParts$own0 xs r px pw maxRow off  =
drawLinesParts xs r px pw maxRow off  =
drawLinesParts$own0 xs r px pw maxRow off  =
drawPreview path px pw ph mime poff hidden  =
drawRows lsc icfg win tys row sel marked prog cwd listW prev  =
drawRows$own2 lsc icfg win tys row sel marked prog cwd listW prev  =
drawRows$own2_3 lsc icfg win tys row sel marked prog cwd listW prev  =
drawRows$own3 lsc icfg win tys row sel marked prog cwd listW prev  =
drawRowsParts lsc icfg win tys row sel marked prog cwd listW prev  =
drawRowsParts$own2 lsc icfg win tys row sel marked prog cwd listW prev  =
drawRowsParts$own2_3 lsc icfg win tys row sel marked prog cwd listW prev  =
drawRowsParts$own3 lsc icfg win tys row sel marked prog cwd listW prev  =
drawSep col mx  =
dropFirstLine s  =
dropLast s  =
dropTrailingEmpty xs  =
dropTrailingEmpty$own0 xs  =
dropWhile$$hoflam15 xs  =
duOf path  =
dup s  =
dupOrAcc comp acc  =
editorCmd d  =
elemBy$String x xs  =
elemBy$String$own1 x xs  =
endSearch cwd marked prog hidden rows cols raw acc msel  =
enqueueItems new old  =
enterOrYes k  =
entriesRaw cwd hidden  =
entryColor lsc ty raw  =
entryIcon icfg ty raw  =
envOr name dflt  =
eq$Int x y  =
eq$String x y  =
errDetail d  =
errFile d  =
errRedir  =
esc  =
escEnd s i n  =
escFinal s i n  =
exColor lsc  =
exIcon icfg  =
expandDir cwd nm  =
extOf s  =
fallbackTy y  =
favOrIgnore cwd sel marked prog hidden rows key  =
ffFrame ss  =
fileColor lsc ext  =
fileIcon icfg ext  =
fileIconColor icfg ext  =
filter$$hoflamcap0 _cap0 _cap1 xs  =
filter$$neStr _cap0 xs  =
filter$$nonEmpty xs  =
filterFile d  =
findChar c s i n  =
firstDup xs  =
firstLine s  =
firstPrefix xs q  =
firstPrefix$own0 xs q  =
firstRule rs ext mime  =
firstRule$own0 rs ext mime  =
firstTaken olds news all  =
firstWord s  =
fit s w  =
flashFail msg rows  =
flashInfo msg rows  =
foldl$String$List$String f z xs  =
forceWrite d s  =
frameInfo cwd sel  =
frameInfoAt ls b tabs  =
frameInfoWin ls rel tabs  =
frameTys cwd start mx  =
frameWait cwd sel marked prog hidden rows cols raw poff  =
fromMaybe$Int d m  =
fullWait cwd sel marked prog hidden rows cols raw poff  =
fwdOverCont s i  =
goHome marked prog hidden rows  =
goPrev marked prog hidden rows  =
gotoDir cwd nm sel marked prog hidden rows  =
gotoTo cwd sel marked prog hidden rows dest  =
grow s need  =
hasImgTool d  =
hasInfix q s  =
hasPrefix p s  =
hasSuffix q s  =
helpText  =
hoflam11 a z  =
hoflam13 y  =
hoflam15 y  =
hoflamcap0 fq hidden y  =
hoflamcap1 acc y  =
hoflamcap2 cwd y  =
homeClear  =
hoverFile d  =
hoverFor path act cur  =
hoverKill cur  =
hoverLeave path  =
hoverStart path act cur  =
hoverStop d  =
hoverSync path mime  =
iconColor icfg ty raw  =
iconForExt e  =
iconPart icfg ty raw cur col  =
iconsFile d  =
iconsOf d  =
imageCmd spawn path cols rows  =
imageDelayMs  =
imageExts  =
imgClearSeq  =
indexOfName xs target i dflt  =
indexOfName$own0 xs target i dflt  =
infixGo q s i lim  =
infoLink info  =
infoMime info  =
infoMtime info  =
infoPerms info  =
infoSize info  =
infoTabs info  =
ippGo xs acc  =
ippGo$own0 xs acc  =
isArchiveMime m  =
isDigit c  =
isDirPath p  =
isExecPath p  =
isPctS cmd i  =
isProperPrefix km acc  =
isSpace c  =
isTextPath p  =
joinPaths cwd xs  =
joinPaths$own1 cwd xs  =
joinPathsParts cwd xs  =
joinPathsParts$own1 cwd xs  =
keepNonEmpty xs  =
keymapFile d  =
kittenRenderSrc pw ph px py  =
kittenShow cols rows  =
kmKey line  =
kmVal line  =
laGo xs k  =
laGo$own0 xs k  =
lam$0 [env ]eta$1 eta$2  =
lam$1 [env ]x  =
lastIndex c s i best  =
lastSlash p i  =
lastqFile d  =
le$Int x y  =
length xs  =
lineAt s idx  =
lineOffset s idx  =
lines s  =
linesFrom s i n  =
listCodes s  =
listFrame cwd sel marked prog rows raw cols poff  =
listHome  =
listRaw s  =
listSep s  =
listWidth cols  =
lnColor lsc  =
lnIcon icfg  =
loGo s idx i n  =
lookupAction content k  =
loop cwd sel marked prog hidden rows cols raw  =
loopAt cwd sel marked prog hidden rows cols raw poff  =
loopSel cwd child marked prog hidden rows raw  =
lowerChar c  =
lsCmd cwd hidden  =
lsColors d  =
lscEnd s j n  =
lscScan s pat i n plen  =
lscTake s j n  =
lscVal lsc key  =
main  =
map$$expandDir _cap0 xs  =
map$$expandDir$own1 _cap0 xs  =
map$$hoflamcap2 _cap0 xs  =
map$$hoflamcap2$own1 _cap0 xs  =
markBar marked prog full  =
markCount m  =
markFor marked prog path  =
markInfo marked prog  =
markPath letter  =
markSet letter cwd  =
markSetCmd letter cwd  =
markToggle m p  =
markedHas m p  =
matchBefore xs q i hi best  =
matchBefore$own0 xs q i hi best  =
matchFrom xs q i lo  =
matchFrom$own0 xs q i lo  =
matchIndex xs q i dflt  =
matchIndex$own0 xs q i dflt  =
maxItems rows  =
maybe$Int$Int d f m  =
metaFile d  =
metaShow info  =
metaStampOk cwd start  =
nEntries cwd hidden  =
neStr a b  =
nextChar s i  =
nextOrTop raw q from a  =
nextSort s  =
nlIdx s  =
nlScan s i  =
nonEmpty s  =
not b  =
null xs  =
okOr code label rows  =
okOrErr code label rows  =
okToClobber dest src rows  =
onEmpty s dflt  =
onTty d  =
open cwd sel marked prog hidden rows raw  =
openFile cwd sel marked prog hidden rows raw  =
openOther cwd sel marked prog hidden rows raw  =
openText cwd sel marked prog hidden rows raw  =
orColor lsc  =
orIcon icfg  =
paint c s  =
paneCmd path act poff ph  =
paneOr path px pw ph mime poff hidden act  =
paneRule act  =
paneW cols  =
paneX cols  =
parentDir s  =
pasteLoop prog  =
pathBase p  =
pathMissing p  =
pdfThumbMake  =
pdfThumbVar  =
pending spawn job  =
pendingFile d  =
permGo p i  =
permGoParts p i  =
permSgr i c  =
pick i xs  =
pick$own1 i xs  =
pickRenderer d  =
pixCmd spawn path cols rows mime  =
pixHeader label path mime px pw ph  =
pixThen cwd sel marked prog hidden rows cols raw poff mime st  =
pixWaitKey cwd sel marked prog hidden rows cols raw poff mime n key  =
pixWaitOr cwd sel marked prog hidden rows cols raw poff mime st n  =
pollKey cwd sel marked prog hidden rows cols raw poff  =
popItem d  =
posStr sel total  =
prefetch cwd sel rows raw cols  =
prefetchBodyKitten  =
prefetchBodySixel pwc phc  =
prefetchCmd cwd sel rows raw cols  =
prevChar s i  =
prevIconRow icfg ty nm col name  =
prevOrBottom raw q from a  =
previewImage spawn cwd sel rows raw cols mime  =
previewOn cols  =
previewRule rules path mime  =
previewRules d  =
previewSeg cwd sel raw cols mx prev mime poff hidden  =
previewsFile d  =
progVerb prog  =
qlGo xs  =
qlGo$own0 xs  =
qlGoParts xs  =
qlGoParts$own0 xs  =
queryCell d  =
quit cwd  =
quoteLines m  =
rdtApp xs ys  =
rdtCode ln  =
rdtEntries rdt hidden fq  =
rdtIsDir ln  =
rdtKeep hidden fq xs  =
rdtKeep$own2 hidden fq xs  =
rdtName ln  =
rdtPartGo xs ds fs  =
rdtRev xs acc  =
rdtRev$own0 xs acc  =
rdtVisible hidden fq ln  =
readFileTrim path  =
readInt s  =
readIntGo s i acc  =
readLastQ d  =
readMainKey dummy  =
readMainKeyTO ms  =
relName cwd p  =
relNames cwd m  =
relNamesParts cwd xs  =
relNamesParts$own1 cwd xs  =
reloop cwd sel marked prog hidden rows  =
reloopDispatch cwd sel marked prog hidden rows sortf  =
reloopInto cwd child marked prog hidden rows  =
reloopIntoDispatch cwd child marked prog hidden rows sortf  =
reloopIntoNative cwd child marked prog hidden rows  =
reloopIntoShell cwd child marked prog hidden rows  =
reloopNative cwd sel marked prog hidden rows  =
reloopShell cwd sel marked prog hidden rows  =
renameMaybe cwd raw sel nm rows  =
render cwd sel marked prog rows raw cols info poff hidden  =
resetSeq  =
resizeCheck cwd sel marked prog hidden rows cols raw poff  =
resolveSeq km acc  =
restoreCmd d  =
reverse$String xs  =
reverseOnto$String xs acc  =
rootIfEmpty d  =
roundCursor d  =
roundLeft marked prog full cap  =
roundRow lsc icfg raw ty marked prog cwd listW prev  =
rowCell icfg ty raw name listW prev cur col  =
rowFor lsc icfg raw ty i sel marked prog cwd listW prev  =
ruleField r k  =
ruleMatches m ext mime  =
runBuiltin cwd sel marked prog hidden rows cols raw k  =
runItem cwd sel marked prog hidden rows cols raw item  =
runPaste cwd marked prog  =
scrollDown poff rows  =
scrollPipe poff ph  =
scrollStep rows  =
scrollUp poff rows  =
searchKey cwd sel marked prog hidden rows cols raw osel acc k  =
searchLoop cwd sel marked prog hidden rows cols raw osel acc  =
searchNext raw q from  =
searchPrev raw q from  =
searchPrompt rows acc  =
searchSel xs acc dflt  =
searchSel$own0 xs acc dflt  =
selInfo path  =
selMime cwd hidden sel  =
selMimeOf path  =
selName cwd hidden sel  =
selPath cwd hidden sel  =
selPathOf cwd raw sel  =
sepGo col r mx  =
sepGoParts col r mx  =
sepSeg lw mx prev  =
seqKey key  =
seqNext km acc k  =
seqResolve km s  =
seqStarts b acc  =
setting k  =
settingsFile d  =
settleKey cwd sel marked prog hidden rows cols raw poff key  =
settleMeta cwd sel rows raw  =
settleStart cwd sel marked prog hidden rows cols raw poff  =
settledFull cwd sel marked prog hidden rows cols raw poff  =
setupSeq  =
shEsc s i n  =
shEscParts s i n  =
shQuote s  =
sixelDecode pwc phc  =
sixelFresh  =
sixelKey pwc phc  =
sixelMake  =
sixelShow px  =
sizedCell plain listW prev  =
sortFile d  =
spGo cmd rep i  =
spGoParts cmd rep i  =
spaceBack s i  =
spaces n  =
splitMin  =
stCwdC cwd  =
stCwdSgr  =
stLinkC info  =
stLinkSgr  =
stMarkSgr  =
stMarksC marked prog  =
stMetaC info  =
stMetaSgr  =
stPermExec  =
stPermRead  =
stPermSep  =
stPermType  =
stPermWrite  =
stPermsC info  =
stPos sel total  =
stPosSgr  =
stTabSgr  =
stTabsC info  =
starOr lsc d  =
startDir a  =
startDirRaw a  =
statusLine cwd total sel marked prog rows info  =
step cwd sel marked prog hidden rows cols raw key  =
stepAt cwd sel marked prog hidden rows cols raw poff key  =
stepCanon cwd sel marked prog hidden rows cols raw poff key  =
strConcat xs  =
strConcat$own0 xs  =
stripSlash s  =
substPct cmd rep  =
syncTab cwd  =
syncTabCmd cwd  =
t2n s i  =
t2nParts s i  =
tabActive d  =
tabBarGo xs ai k  =
tabBarGo$own0 xs ai k  =
tabBarGoParts xs ai k  =
tabBarGoParts$own0 xs ai k  =
tabBarNow d  =
tabBarPick ps ai  =
tabCloseCmd d  =
tabGoAbsCmd idx  =
tabGoCmd delta  =
tabGoResult cwd sel marked prog hidden rows dest  =
tabIdx s  =
tabNewCmd cwd  =
tabScan s i  =
tabSegOne active num base  =
tabSwitch cwd sel marked prog hidden rows delta  =
tabToNl s  =
tabiFile d  =
tabsFile d  =
termCols dummy  =
termRows dummy  =
textPreview path px pw ph poff  =
thumbCmd spawn path cols rows tpath make  =
thumbFresh  =
thumbPath ext  =
tildeExpand nm  =
toLower s  =
toLowerGo s i n  =
topMatch raw q from  =
topRow d  =
trashDir d  =
trashIfYes cwd sel marked prog hidden rows paths yes  =
trashPrompt n  =
trashRows cwd sel paths rows raw cols  =
trim s  =
trimEnd s j  =
trimStart s i  =
typesFile d  =
unlines xs  =
unlines$own0 xs  =
userCmd cwd raw sel cmd  =
userCmdTty cwd raw sel cmd  =
videoExts  =
videoThumbMake  =
videoThumbVar  =
viewStart sel total mx  =
warmLoop paths body  =
winPaths cwd sel raw  =
windowGo cwd raw i hi  =
windowLines s start count  =
windowPaths cwd raw lo hi  =
wlGo s i n left  =
wordBack s i  =
wordEnd s i n  =
wordStart s i  =
words s  =
wordsFrom s i n  =
wordsStep s i n  =
workMsg prog n rows  =
workShow prog n rows  =
wrapSel i n  =
writeCaps d  =
writeCapsCmd  =

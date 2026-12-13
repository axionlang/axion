



























                                                                                                      ret putStrLn "done"  ; Δ{}
                                                                                                    _ ->
                                                                                                    ret 0  ; Δ{}
                                                                                                    ret 1  ; Δ{}
                                                                                                  drop _t127 : String
                                                                                                  drop _t128 : String
                                                                                                  else
                                                                                                  let _t124 = call openFds 0  ; Δ{}
                                                                                                  let _t125 = == _t124 before  ; Δ{}
                                                                                                  let _t126 = if _t125 then
                                                                                                  let _t127 = showInt _t126  ; Δ{} · makes String
                                                                                                  let _t128 = rtcall axion_strcat "fds back to the start: " _t127  ; Δ{_t127} · makes String
                                                                                                  let _t129 = putStrLn _t128  ; Δ{_t128}
                                                                                                  ret case _t129 of
                                                                                                _ ->
                                                                                              drop path : String
                                                                                              let _t123 = rtcall axion_unlink path  ; Δ{path}
                                                                                              ret case _t123 of
                                                                                            _ ->
                                                                                          let _t122 = rtcall ax_net_close l  ; Δ{path}
                                                                                          ret case _t122 of
                                                                                        _ ->
                                                                                      let _t121 = rtcall ax_net_close s  ; Δ{path}
                                                                                      ret case _t121 of
                                                                                    _ ->
                                                                                  let _t120 = rtcall ax_net_close c  ; Δ{path}
                                                                                  ret case _t120 of
                                                                                _ ->
                                                                              drop _t117 : Buffer
                                                                              let _t115 = con Nil  ; Δ{path} · makes List$Int
                                                                              let _t116 = con Cons 1 _t115  ; Δ{_t115 path} · moves{_t115} · makes List$Int
                                                                              let _t117 = call packed$own0 _t116  ; Δ{_t116 path} · moves{_t116} · makes Buffer
                                                                              let _t118 = rtcall ax_fd_from_buffer _t117  ; Δ{_t117 path}
                                                                              let _t119 = rtcall ax_net_send_fd c _t118  ; Δ{path}
                                                                              ret case _t119 of
                                                                            _ ->
                                                                          let _t114 = rtcall ax_map_unmap k2  ; Δ{path}
                                                                          ret case _t114 of
                                                                        _ ->
                                                                      drop _t107 : String
                                                                      drop _t109 : String
                                                                      drop _t110 : String
                                                                      drop _t111 : String
                                                                      drop _t112 : String
                                                                      let _t105 = rtcall ax_net_take_fd c  ; Δ{path}
                                                                      let _t106 = rtcall ax_map_read_u32 k2 0  ; Δ{path}
                                                                      let _t107 = showInt _t106  ; Δ{path} · makes String
                                                                      let _t108 = rtcall ax_map_len k2  ; Δ{_t107 path}
                                                                      let _t109 = showInt _t108  ; Δ{_t107 path} · makes String
                                                                      let _t110 = rtcall axion_strcat " len " _t109  ; Δ{_t107 _t109 path} · makes String
                                                                      let _t111 = rtcall axion_strcat _t107 _t110  ; Δ{_t107 _t110 path} · makes String
                                                                      let _t112 = rtcall axion_strcat "keymap: " _t111  ; Δ{_t111 path} · makes String
                                                                      let _t113 = putStrLn _t112  ; Δ{_t112 path}
                                                                      let k = rtcall ax_map_fd _t105 8  ; Δ{path}
                                                                      let k2 = rtcall ax_map_resize k 4  ; Δ{path}
                                                                      ret case _t113 of
                                                                    _ ->
                                                                  drop _t102 : String
                                                                  drop _t103 : String
                                                                  let _t102 = rtcall ax_net_recv_str c  ; Δ{path} · makes String
                                                                  let _t103 = rtcall axion_strcat "client got: " _t102  ; Δ{_t102 path} · makes String
                                                                  let _t104 = putStrLn _t103  ; Δ{_t103 path}
                                                                  ret case _t104 of
                                                                _ ->
                                                                ret 0  ; Δ{_t91 path}
                                                                ret 1  ; Δ{_t91 path}
                                                              drop _t100 : String
                                                              drop _t89 : List$Int
                                                              drop _t91 : String
                                                              drop _t97 : String
                                                              drop _t98 : String
                                                              drop _t99 : String
                                                              else
                                                              let _t100 = rtcall axion_strcat "client ready: " _t99  ; Δ{_t99 path} · makes String
                                                              let _t101 = putStrLn _t100  ; Δ{_t100 path}
                                                              let _t85 = rtcall ax_fd_num s  ; Δ{path}
                                                              let _t86 = rtcall ax_fd_num c  ; Δ{path}
                                                              let _t87 = con Nil  ; Δ{path} · makes List$Int
                                                              let _t88 = con Cons _t86 _t87  ; Δ{_t87 path} · moves{_t87} · makes List$Int
                                                              let _t89 = con Cons _t85 _t88  ; Δ{_t88 path} · moves{_t88} · makes List$Int
                                                              let _t90 = call length ready2  ; Δ{path ready2}
                                                              let _t91 = showInt _t90  ; Δ{path ready2} · makes String
                                                              let _t92 = rtcall ax_fd_num c  ; Δ{_t91 path ready2}
                                                              let _t93 = call head$Int ready2  ; Δ{_t91 path ready2} · moves{ready2} · makes Maybe$Int
                                                              let _t94 = call fromMaybe$Int 0 _t93  ; Δ{_t91 _t93 path} · moves{_t93}
                                                              let _t95 = == _t92 _t94  ; Δ{_t91 path}
                                                              let _t96 = if _t95 then
                                                              let _t97 = showInt _t96  ; Δ{_t91 path} · makes String
                                                              let _t98 = rtcall axion_strcat " " _t97  ; Δ{_t91 _t97 path} · makes String
                                                              let _t99 = rtcall axion_strcat _t91 _t98  ; Δ{_t91 _t98 path} · makes String
                                                              let ready2 = rtcall ax_net_poll _t89 1000  ; Δ{_t89 path} · makes List
                                                              ret case _t101 of
                                                            _ ->
                                                          drop _t80 : List$Int
                                                          drop _t82 : String
                                                          drop _t83 : String
                                                          drop quiet : List
                                                          let _t78 = rtcall ax_fd_num s  ; Δ{path}
                                                          let _t79 = con Nil  ; Δ{path} · makes List$Int
                                                          let _t80 = con Cons _t78 _t79  ; Δ{_t79 path} · moves{_t79} · makes List$Int
                                                          let _t81 = call length quiet  ; Δ{path quiet}
                                                          let _t82 = showInt _t81  ; Δ{path} · makes String
                                                          let _t83 = rtcall axion_strcat "server quiet: " _t82  ; Δ{_t82 path} · makes String
                                                          let _t84 = putStrLn _t83  ; Δ{_t83 path}
                                                          let quiet = rtcall ax_net_poll _t80 0  ; Δ{_t80 path} · makes List
                                                          ret case _t84 of
                                                        _ ->
                                                      let _t77 = rtcall ax_net_send s "keymap"  ; Δ{path}
                                                      ret case _t77 of
                                                    _ ->
                                                  drop _t75 : Buffer
                                                  let _t72 = con Nil  ; Δ{path} · makes List$Int
                                                  let _t73 = con Cons 43 _t72  ; Δ{_t72 path} · moves{_t72} · makes List$Int
                                                  let _t74 = con Cons 42 _t73  ; Δ{_t73 path} · moves{_t73} · makes List$Int
                                                  let _t75 = call packed$own0 _t74  ; Δ{_t74 path} · moves{_t74} · makes Buffer
                                                  let _t76 = rtcall ax_net_send_fd s keymap  ; Δ{path}
                                                  let keymap = rtcall ax_fd_from_buffer _t75  ; Δ{_t75 path}
                                                  ret case _t76 of
                                                _ ->
                                              let _t71 = rtcall ax_map_unmap bad  ; Δ{path}
                                              ret case _t71 of
                                            _ ->
                                          drop _t68 : String
                                          drop _t69 : String
                                          let _t66 = rtcall ax_net_take_fd s  ; Δ{path}
                                          let _t67 = rtcall ax_map_len bad  ; Δ{path}
                                          let _t68 = showInt _t67  ; Δ{path} · makes String
                                          let _t69 = rtcall axion_strcat "failed map: " _t68  ; Δ{_t68 path} · makes String
                                          let _t70 = putStrLn _t69  ; Δ{_t69 path}
                                          let bad = rtcall ax_map_fd _t66 16  ; Δ{path}
                                          ret case _t70 of
                                        _ ->
                                      let _t65 = rtcall ax_fd_close none  ; Δ{path}
                                      ret case _t65 of
                                    _ ->
                                  drop _t62 : String
                                  drop _t63 : String
                                  let _t61 = rtcall ax_fd_num none  ; Δ{path}
                                  let _t62 = showInt _t61  ; Δ{path} · makes String
                                  let _t63 = rtcall axion_strcat "no more fds: " _t62  ; Δ{_t62 path} · makes String
                                  let _t64 = putStrLn _t63  ; Δ{_t63 path}
                                  let none = rtcall ax_net_take_fd s  ; Δ{path}
                                  ret case _t64 of
                                _ ->
                              let _t60 = rtcall ax_map_unmap m  ; Δ{path}
                              ret case _t60 of
                            _ ->
                          drop _t41 : String
                          drop _t51 : String
                          drop _t53 : String
                          drop _t54 : String
                          drop _t55 : String
                          drop _t56 : String
                          drop _t57 : String
                          drop _t58 : String
                          let _t40 = rtcall ax_map_len m  ; Δ{path}
                          let _t41 = showInt _t40  ; Δ{path} · makes String
                          let _t42 = rtcall ax_map_read_u32 m 0  ; Δ{_t41 path}
                          let _t43 = rtcall ax_map_read_u32 m 4  ; Δ{_t41 path}
                          let _t44 = rtcall ax_map_read_u32 m 8  ; Δ{_t41 path}
                          let _t45 = rtcall ax_map_read_u32 m 12  ; Δ{_t41 path}
                          let _t46 = con Nil  ; Δ{_t41 path} · makes List$Int
                          let _t47 = con Cons _t45 _t46  ; Δ{_t41 _t46 path} · moves{_t46} · makes List$Int
                          let _t48 = con Cons _t44 _t47  ; Δ{_t41 _t47 path} · moves{_t47} · makes List$Int
                          let _t49 = con Cons _t43 _t48  ; Δ{_t41 _t48 path} · moves{_t48} · makes List$Int
                          let _t50 = con Cons _t42 _t49  ; Δ{_t41 _t49 path} · moves{_t49} · makes List$Int
                          let _t51 = call showInts$own0 _t50  ; Δ{_t41 _t50 path} · moves{_t50} · makes String
                          let _t52 = rtcall ax_map_read_u8 m 0  ; Δ{_t41 _t51 path}
                          let _t53 = showInt _t52  ; Δ{_t41 _t51 path} · makes String
                          let _t54 = rtcall axion_strcat " first byte " _t53  ; Δ{_t41 _t51 _t53 path} · makes String
                          let _t55 = rtcall axion_strcat _t51 _t54  ; Δ{_t41 _t51 _t54 path} · makes String
                          let _t56 = rtcall axion_strcat " bytes: " _t55  ; Δ{_t41 _t55 path} · makes String
                          let _t57 = rtcall axion_strcat _t41 _t56  ; Δ{_t41 _t56 path} · makes String
                          let _t58 = rtcall axion_strcat "mapped: " _t57  ; Δ{_t57 path} · makes String
                          let _t59 = putStrLn _t58  ; Δ{_t58 path}
                          let m = rtcall ax_map_fd f 16  ; Δ{path}
                          ret case _t59 of
                        _ ->
                        ret 0  ; Δ{path}
                        ret 1  ; Δ{path}
                      drop _t37 : String
                      drop _t38 : String
                      else
                      let _t34 = rtcall ax_fd_num f  ; Δ{path}
                      let _t35 = call >=$Int _t34 0  ; Δ{path}
                      let _t36 = if _t35 then
                      let _t37 = showInt _t36  ; Δ{path} · makes String
                      let _t38 = rtcall axion_strcat "an fd came: " _t37  ; Δ{_t37 path} · makes String
                      let _t39 = putStrLn _t38  ; Δ{_t38 path}
                      let f = rtcall ax_net_take_fd s  ; Δ{path}
                      ret case _t39 of
                    _ ->
                  drop _t31 : String
                  drop _t32 : String
                  drop msg : Buffer
                  let _t29 = rtcall axion_buf_len msg  ; Δ{msg path}
                  let _t30 = call words32 msg 0 _t29  ; Δ{msg path} · makes List$Int
                  let _t31 = call showInts$own0 _t30  ; Δ{_t30 path} · moves{_t30} · makes String
                  let _t32 = rtcall axion_strcat "got: " _t31  ; Δ{_t31 path} · makes String
                  let _t33 = putStrLn _t32  ; Δ{_t32 path}
                  let msg = rtcall ax_net_recv_buf s 64  ; Δ{path} · makes Buffer
                  ret case _t33 of
                _ ->
              drop _t25 : Buffer
              drop _t26 : String
              drop _t27 : String
              let _t22 = con Nil  ; Δ{path} · makes List$Int
              let _t23 = con Cons 2 _t22  ; Δ{_t22 path} · moves{_t22} · makes List$Int
              let _t24 = con Cons 1 _t23  ; Δ{_t23 path} · moves{_t23} · makes List$Int
              let _t25 = call packed$own0 _t24  ; Δ{_t24 path} · moves{_t24} · makes Buffer
              let _t26 = showInt sent  ; Δ{path} · makes String
              let _t27 = rtcall axion_strcat "sent: " _t26  ; Δ{_t26 path} · makes String
              let _t28 = putStrLn _t27  ; Δ{_t27 path}
              let sent = rtcall ax_net_send_buf c _t25 0 8  ; Δ{_t25 path}
              ret case _t28 of
            _ ->
          drop _t20 : Buffer
          let _t1 = + off 4  ; Δ{rest x}
          let _t1 = + off 4  ; Δ{}
          let _t15 = con Nil  ; Δ{path} · makes List$Int
          let _t16 = con Cons 4294967295 _t15  ; Δ{_t15 path} · moves{_t15} · makes List$Int
          let _t17 = con Cons 13 _t16  ; Δ{_t16 path} · moves{_t16} · makes List$Int
          let _t18 = con Cons 11 _t17  ; Δ{_t17 path} · moves{_t17} · makes List$Int
          let _t19 = con Cons 7 _t18  ; Δ{_t18 path} · moves{_t18} · makes List$Int
          let _t20 = call packed$own0 _t19  ; Δ{_t19 path} · moves{_t19} · makes Buffer
          let _t21 = rtcall ax_net_send_fd c shm  ; Δ{path}
          let s = rtcall ax_net_accept l  ; Δ{path}
          let shm = rtcall ax_fd_from_buffer _t20  ; Δ{_t20 path}
          ret call pokeAll b _t1 rest  ; Δ{}
          ret call pokeAll$own2 b _t1 rest  ; Δ{rest x} · moves{rest}
          ret case _t21 of
        _ ->
        _ ->
        _ ->
      drop _t10 : List$Int
      drop _t12 : String
      drop _t13 : String
      drop m
      drop m
      drop ready : List
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop ys : List$Int
      let _t0 = call length ys  ; Δ{}
      let _t0 = call showInt$fn y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call showInt$fn y  ; Δ{} · makes String
      let _t0 = rtcall axion_poke_u32 b off x  ; Δ{rest x}
      let _t0 = rtcall axion_poke_u32 b off x  ; Δ{}
      let _t1 = call map$$showInt$fn ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$showInt$fn$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = con Cons _t8 _t9  ; Δ{_t9 path} · moves{_t9} · makes List$Int
      let _t11 = call length ready  ; Δ{path ready}
      let _t12 = showInt _t11  ; Δ{path} · makes String
      let _t13 = rtcall axion_strcat "ready: " _t12  ; Δ{_t12 path} · makes String
      let _t14 = putStrLn _t13  ; Δ{_t13 path}
      let _t3 = + i 1  ; Δ{}
      let _t8 = rtcall ax_fd_num l  ; Δ{path}
      let _t9 = con Nil  ; Δ{path} · makes List$Int
      let c = rtcall ax_unix_connect path  ; Δ{path}
      let ready = rtcall ax_net_poll _t10 1000  ; Δ{_t10 path} · makes List
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret b  ; Δ{b} · moves{b}
      ret b  ; Δ{b} · moves{b}
      ret call findChar c s _t3 n  ; Δ{}
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t0 of
      ret case _t0 of
      ret case _t14 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Just y  ; Δ{y} · moves{y} · makes Maybe$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret d  ; Δ{}
      ret i  ; Δ{}
    Cons x rest ->
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just x ->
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
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call findChar 10 s i n  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = == _t1 c  ; Δ{}
    let _t2 = rtcall axion_peek_u32 b off  ; Δ{}
    let _t3 = + off 4  ; Δ{}
    let _t4 = call words32 b _t3 n  ; Δ{} · makes List$Int
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{path}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call consLine s i n _t1  ; Δ{} · makes List$String
    ret con Cons _t2 _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret con Nil  ; Δ{} · makes List$String
    ret if _t2 then
    ret n  ; Δ{}
    ret rtcall ax_fd_num l  ; Δ{path}
  ; Δ{_t91 path}
  ; Δ{b}
  ; Δ{b}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{rest x}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t1 : List$String
  drop _t1 : List$String
  drop _t1 : List$String
  drop _t1 : String
  drop _t5 : String
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = call length _t1  ; Δ{_t1}
  let _d1000000 = call maybe$Int$Int d _t0 m  ; Δ{_t0}
  let _d1000000 = rtcall axion_str_join " " _t1  ; Δ{_t1} · makes String
  let _d1000000 = rtcall axion_str_join " " _t1  ; Δ{_t1} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = + off 4  ; Δ{}
  let _t0 = - j i  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < i n  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call length xs  ; Δ{}
  let _t0 = call length xs  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = rtcall axion_rand_hex 8  ; Δ{} · makes String
  let _t0 = rtcall axion_readdir "/proc/self/fd"  ; Δ{} · makes String
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = * 4 _t0  ; Δ{}
  let _t1 = * 4 _t0  ; Δ{}
  let _t1 = > _t0 n  ; Δ{}
  let _t1 = call lines _t0  ; Δ{_t0} · makes List$String
  let _t1 = call map$$showInt$fn xs  ; Δ{} · makes List$String
  let _t1 = call map$$showInt$fn$own0 xs  ; Δ{} · makes List$String
  let _t1 = rtcall axion_strcat _t0 ".sock"  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_substr i _t0 s  ; Δ{} · makes String
  let _t2 = + j 1  ; Δ{_t1}
  let _t2 = call pokeAll b 0 xs  ; Δ{b}
  let _t2 = call pokeAll$own2 b 0 xs  ; Δ{b}
  let _t2 = rtcall ax_fd_num l  ; Δ{path}
  let _t3 = call >=$Int _t2 0  ; Δ{path}
  let _t3 = call linesFrom s _t2 n  ; Δ{_t1} · makes List$String
  let _t4 = if _t3 then
  let _t5 = showInt _t4  ; Δ{path} · makes String
  let _t6 = rtcall axion_strcat "listening: " _t5  ; Δ{_t5 path} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6 path}
  let b = rtcall axion_buf_new _t1  ; Δ{} · makes Buffer
  let b = rtcall axion_buf_new _t1  ; Δ{} · makes Buffer
  let before = call openFds 0  ; Δ{}
  let l = rtcall ax_unix_listen path  ; Δ{path}
  let path = rtcall axion_strcat "/tmp/axion-wire-" _t1  ; Δ{_t1} · makes String
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call linesFrom s 0 _t0  ; Δ{} · makes List$String
  ret case _t2 of
  ret case _t2 of
  ret case _t7 of
  ret case m of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x0  ; Δ{} · makes String
  ret x  ; Δ{}
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
consLine s i n j  =
findChar c s i n  =
fromMaybe$Int d m  =
head$Int xs  =
lam$0 [env ]x  =
le$Int x y  =
length xs  =
lines s  =
linesFrom s i n  =
main  =
map$$showInt$fn xs  =
map$$showInt$fn$own0 xs  =
maybe$Int$Int d f m  =
openFds d  =
packed xs  =
packed$own0 xs  =
pokeAll b off xs  =
pokeAll$own2 b off xs  =
showInt$fn x0  =
showInts xs  =
showInts$own0 xs  =
words32 b off n  =

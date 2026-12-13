









                      ret putStrLn "done"  ; Δ{}
                    _ ->
                  drop path : String
                  let _t7 = rtcall axion_unlink path  ; Δ{path}
                  ret case _t7 of
                _ ->
              let _t6 = rtcall ax_net_close l  ; Δ{path}
              ret case _t6 of
            _ ->
            let _t10 = con Nil  ; Δ{_t9} · makes List$Conn
            let _t8 = + k n  ; Δ{}
            let _t9 = con Conn s _t8  ; Δ{} · makes Conn
            ret con Cons _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9} · makes List$Conn
            ret con Nil  ; Δ{} · makes List$Conn
          _ ->
          _ ->
          let _t5 = call finish after2  ; Δ{after2 path} · moves{after2}
          let after2 = call concatMap$$step after1  ; Δ{after1 path} · moves{after1} · makes List$Conn
          ret case _t5 of
          ret n  ; Δ{}
        _ ->
        _ ->
        drop _t4 : String
        drop _t5 : String
        drop _t6 : String
        drop c
        let _t3 = putStrLn "closed"  ; Δ{}
        let _t4 = showInt n  ; Δ{} · makes String
        let _t5 = rtcall axion_strcat _t4 " bytes"  ; Δ{_t4} · makes String
        let _t6 = rtcall axion_strcat "got " _t5  ; Δ{_t5} · makes String
        let _t7 = putStrLn _t6  ; Δ{_t6}
        ret case _t3 of
        ret case _t7 of
      Conn s k ->
      _ ->
      drop c
      drop cs
      drop cs : List$Conn
      drop xs
      drop xs
      drop xs
      drop xs
      let _t0 = call append$Conn zs ys  ; Δ{z zs} · moves{zs} · makes List$Conn
      let _t0 = call closeConn c  ; Δ{c rest} · moves{c}
      let _t0 = call concat$Conn ys  ; Δ{y ys} · moves{ys} · makes List$Conn
      let _t0 = rtcall ax_net_close s  ; Δ{}
      let _t1 = call finish rest  ; Δ{rest} · moves{rest}
      let _t3 = con Conn s 0  ; Δ{path} · makes Conn
      let _t4 = rtcall ax_net_close c  ; Δ{after1 path}
      let after1 = call step _t3  ; Δ{_t3 path} · moves{_t3} · makes List$Conn
      ret + _t0 _t1  ; Δ{}
      ret 0  ; Δ{}
      ret call append$Conn y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$Conn
      ret case _t0 of
      ret case _t4 of
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$Conn
      ret con Nil  ; Δ{} · makes List$Conn
      ret ys  ; Δ{}
    Conn s n ->
    Cons c rest ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_List$Conn _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = call closeConn c  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Conn _dd1  ; Δ{}
    ret call axion_drop_List$List$Conn _dd1  ; Δ{}
    ret case _t2 of
    ret case c of
  ; Δ{after1 path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{path}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t1 : String
  drop b : Buffer
  else
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = field sk c  ; Δ{}
  let _t0 = rtcall axion_rand_hex 8  ; Δ{} · makes String
  let _t1 = == n 0  ; Δ{}
  let _t1 = rtcall axion_strcat _t0 ".sock"  ; Δ{_t0} · makes String
  let _t2 = rtcall ax_net_send c "abc"  ; Δ{path}
  let b = rtcall ax_net_recv_buf _t0 64  ; Δ{} · makes Buffer
  let c = rtcall ax_unix_connect path  ; Δ{path}
  let l = rtcall ax_unix_listen path  ; Δ{path}
  let n = rtcall axion_buf_len b  ; Δ{b}
  let path = rtcall axion_strcat "/tmp/axion-recsock-" _t1  ; Δ{_t1} · makes String
  let s = rtcall ax_net_accept l  ; Δ{path}
  ret case _t2 of
  ret case c of
  ret case cs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
append$Conn xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Conn _p  =
axion_drop_List$List$Conn _p  =
closeConn c  =
concat$Conn xs  =
finish cs  =
main  =
step c  =

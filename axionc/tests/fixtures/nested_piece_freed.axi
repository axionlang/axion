-- A piece of a field (`acts (rio r)`) still used after the record's last read (`rdead r`, given
-- away): the record must outlive the piece. axwl's evdevIn crashed natively when the record was
-- freed at its last read (AXION_NO_PIECES_DEAD_CHECK=1 brings that back; the verifier refuses it).
data Out = Out { acts :: List Int, n :: Int }
data Read = Read { rio :: Out, rdead :: List Int, rpads :: List Int }

mkRead :: Int -> Read
mkRead k = Read (Out [k, k + 1] k) [k * 2] [k]

closeDead :: List Int %1 -> List Int -> List Int
closeDead ins dead = ins ++ dead

go :: List Int -> List Int %1 -> Int
go xs ins = sum xs + length ins

main :: IO ()
main = do
  let r = mkRead 3
  putStrLn (showInt (go (acts (rio r)) (closeDead [1] (rdead r))))

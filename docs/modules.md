# Modules (multi-file programs)

Axión programs can span multiple files. A module brings another file's top-level
definitions — functions, `data` types, classes, instances, and `foreign` imports — into
scope.

```haskell
-- Lib.axi
double :: Int -> Int
double n = n + n

-- Main.axi
import Lib
main :: Int
main = double 21        -- 42
```

```sh
axionc run Main.axi           # resolves `import Lib` → ./Lib.axi
```

## Resolution

- `import Foo` loads `Foo.axi` from the **importing file's directory**; `import Foo.Bar`
  loads `Foo/Bar.axi`.
- Imports are **transitive** — an imported module's own imports are resolved too.
- Each module is loaded and merged **at most once** across the whole program, so a
  **diamond** (two modules importing a third) merges the shared module once, and an import
  **cycle** (`A` imports `B` imports `A`) terminates cleanly instead of looping.
- A definition the importing file already provides is **not** overwritten by an import (local
  definitions win), the same rule the built-in prelude follows. The imported module keeps its own:
  its definition is merged under a module-prefixed name (`Lib_helper`) and the module's own calls
  go to it, so `import Lib` plus a local `helper` changes nothing inside `Lib`.

## Qualified imports

```haskell
-- Shapes.axi
data Shape = Circle Int | Square Int
area :: Shape -> Int
area s = case s of
  Circle r -> 3 * r * r
  Square w -> w * w

-- Main.axi
import qualified Shapes as S
isCircle :: S.Shape -> Bool
isCircle s = case s of
  S.Circle _ -> True
  _ -> False
main :: Int
main = S.area (S.Circle 2)        -- 12
```

`import qualified Foo as F` brings in Foo's functions, types and constructors under `F.`: `F.f`,
`F.T`, `F.C`, in expressions, patterns and signatures. Without `as`, the last component of the
module path is the qualifier: `import qualified Geo.Shapes` is used as `Shapes.area` or
`Geo.Shapes.area`. The importing file can define the same names (its own `area`, `Shape`) without
a clash, and the module's own code keeps calling its own definitions.

As in Haskell, a qualified name has no spaces: `F.f` is the name, `F . f` composes a constructor
with a function, and `S.double . S.double` composes two qualified names. Internally `F.f` is the
name `F_f`, which is also what an error message shows.

## Status / limitations

Whole-module import works and is exercised across all three backends
(`multi_file_imports_resolve_and_handle_cycles`, `qualified_imports_are_used_with_dotted_names`).
Not yet supported: selective import lists (`import Foo (bar, baz)`), and record field names of a
qualified import keep no qualifier (write `radius r`, not `S.radius r`). Classes are merged
unqualified. Explicit export lists are not enforced — every top-level definition of an imported
module is visible. The tree-sitter grammar (editor highlighting) still reads `F.f` as a composition.

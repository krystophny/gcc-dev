# PR85547: character array constructor with type-spec loses its length

**Bugzilla:** https://gcc.gnu.org/bugzilla/show_bug.cgi?id=85547 (ASSIGNED,
anlauf; duplicate PR111304). Part 1, r16-7400-gdf7f52b3a4c, fixed `len()` only.
**Status:** analysis posted as [comment 12](https://gcc.gnu.org/bugzilla/show_bug.cgi?id=85547#c12)
(text in `bugzilla-draft.txt`). Fork issue
[lazy-fortran/gcc#54](https://github.com/lazy-fortran/gcc/issues/54), fork fix
[lazy-fortran/gcc#55](https://github.com/lazy-fortran/gcc/pull/55).

## Symptom

`reproducer.f90` passes `[character(len=256) :: s]` with a deferred-length
`s = "short"` to an assumed-length dummy. The elements must have length 256.

| Compiler | Output |
| --- | --- |
| gfortran 11.5.0 (aarch64-darwin) | same wrong dump pattern (link not tested) |
| gfortran 12.2.0 (x86_64-linux) | `malloc(): corrupted top size`, ASan heap-buffer-overflow |
| gfortran 16.2.0 (aarch64-darwin) | `len=5 [short]`, ASan heap-buffer-overflow, WRITE of size 256 at line 5 |
| gfortran 16.2.1 (x86_64-linux) | `malloc(): corrupted top size`, ASan heap-buffer-overflow |
| gfortran master 20261214 (x86_64-linux) | `len=256 [short]`, ASan clean |
| LLVM Flang 23 | `len=256 [short]` |

## Root cause

16.2.1 `-fdump-tree-original`: the first temporary is right, the
actual-argument temporary `atmp.10` takes the length of the first element.

```
atmp.7.dtype = {.elem_len=256, .version=0, .rank=1, .type=6};
atmp.10.dtype = {.elem_len=(unsigned long) .s, .version=0, .rank=1, .type=6};
D.4756 = (void * restrict) __builtin_malloc (MAX_EXPR <(unsigned long) SAVE_EXPR <(sizetype) NON_LVALUE_EXPR <.s>>, 1>);
__builtin_memmove (... atmp.10.data ..., ... atmp.7.data ..., 256);
show (&atmp.10, .s);
```

`gfc_conv_array_parameter` set the string length from
`get_array_ctor_strlen`, the length of the first constructor element.

## Trunk status

r17-2625-gf764d7111a29 (PR53296, 2026-07-21) uses the type-spec length in
`gfc_conv_array_parameter` when `length_from_typespec` is set. Master then
emits `show (&atmp.10, 256);`. A `git bisect` over gcc/fortran commits
between the gcc-16 branch point 376d03b7b44 and master 1f7dc35375f confirms
f764d7111a29 as the first fixed commit (dump-pattern classification).

| Branch | Contains f764d7111a29 | Cherry-pick |
| --- | --- | --- |
| master | yes | |
| releases/gcc-16 | no | clean |
| releases/gcc-15 | no | clean |
| releases/gcc-14 | no | conflict in `trans-expr.cc` only |

Still wrong on master: a non-constant type-spec length (`nonconst.f90`,
`[character(len=k) :: "xyz", "q"]`) gives `len=3` instead of 6 and an ASan
global-buffer-overflow. `get_array_charlen` (trans-array.cc) takes the
first element's length for `EXPR_ARRAY` when the length is not constant.
16.2.1 gives the same length and a heap-buffer-overflow.

## Testcases

`reproducer.f90` is the Bugzilla reproducer and `nonconst.f90` the remaining
non-constant case. The fork fix carries `gfortran.dg/array_constructor_typespec_2.f90`
and `_3.f90` (dg-do run, also under `gfortran.dg/asan/`). They cross
constant, non-constant, zero and negative type-spec lengths with literal,
deferred-length, shorter, longer, function-result, nested and implied-do
elements, used as actual argument, ASSOCIATE selector, LEN, assignment,
concatenation and TRANSPOSE (RESHAPE ()). Flang 23.1.7 passes them except
for the non-constant negative length with a nested constructor, where it
crashes (SIGBUS).

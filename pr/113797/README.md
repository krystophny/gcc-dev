# Bug 113797: Length of a deferred-length character result is static

- **Bugzilla:** https://gcc.gnu.org/bugzilla/show_bug.cgi?id=113797
- **Issue:** https://github.com/lazy-fortran/gcc/issues/53
- **Fix PR:** https://github.com/lazy-fortran/gcc/pull/52

## Summary

`gfc_conv_procedure_call` made the caller's temporary for the length of a
deferred-length character function result static, so OpenMP threads that
run the same call share it and get wrong lengths or a corrupted heap. The
fix keeps the temporary automatic and sets it to zero where it is created,
before the type of the result refers to it, which avoids the
`-Wuninitialized` warning from comment 3.

The patch changes 8 lines outside the testsuite and is attached on
Bugzilla and on gcc-patches. v2 lets the dump scan in
`gfortran.dg/pr113797.f90` match `integer(kind=4)`, the length type with
`-m32`, as Harald Anlauf asked in his review of v1.

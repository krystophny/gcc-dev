# Bug 129647: INTENT(IN) CLASS dummy, write through pointer component lost

- **Bugzilla:** https://gcc.gnu.org/bugzilla/show_bug.cgi?id=129647
- **Attachment:** https://gcc.gnu.org/bugzilla/attachment.cgi?id=66564
- **Submission comment:** https://gcc.gnu.org/bugzilla/show_bug.cgi?id=129647#c1
- **GitHub issue:** https://github.com/lazy-fortran/gcc/issues/56
- **Fork PR:** https://github.com/lazy-fortran/gcc/pull/57
- **Branch commit:** `41225e665df`

## Summary

create_fn_spec gave an INTENT(IN) CLASS dummy the fnspec 'r' unless its
declared type had pointer components. An extension with pointer
components can be the dynamic type, and the caller then dropped writes
through those components at -O1 and above. The fix gives no CLASS dummy
'r'. Not a regression (fails with 8.5 to master).

## Testing

check-fortran and libgomp Fortran on x86_64-pc-linux-gnu, master
1f7dc35375f with and without the patch: only gfortran.dg/pr129647.f90
changes, from two FAIL to PASS. pr49213.f90 fails in both.

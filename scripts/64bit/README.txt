You'll need:
- a recent ECL (tested with git snapshot from 2019-03-06)
- NDK version 19b (llvm & built in standalone toolchain)

The above ECL snapshot will fail to finish 'make install',
but it will copy the exe and lib, which is all we need!

Currently a patch is needed:
- run script nr. '2-' until it will fail
- apply 'patch.diff' to 'build/ecl/config-internal.h'
- continue with scipt nr. '.3-'

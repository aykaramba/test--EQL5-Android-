Built with:
- ECL  git snapshot 2019-03-06
- Qt   5.12.1
- EQL5 19.2.1
- NDK  18b standalone toolchain

N.B: We should build EQL5 with the exact same NDK version that has been used
     to cross compile Qt 5.12.1 aarch64, that is: NDK 18b (stdlibc++ will most
     probably differ between different NDK versions).
     This is not absolutely required, but sure the best choice, since cross-
     compiling Qt 5.12.1 code will need NDK 18b anyway when linking.

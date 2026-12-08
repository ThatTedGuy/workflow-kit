# Code check samples

Small files in several languages that `tools/test-install.ps1` copies into a test project to check `check-code.ps1`. Each has one function of 6 or more lines, plus short ones, and syntax that could fool the parser: braces in strings and comments, lambdas, macros, and Rust lifetimes. With the function limit set to 4, only the long one in each file may be reported.

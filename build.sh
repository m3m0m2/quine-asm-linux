#!/bin/sh
# (c) 2026 m3m0m2 (on github)
# gcc -nostdlib -static quine.s -o quine
set -e

echo './update-strings.sh > quine2.s'
./update-strings.sh > quine2.s
echo 'gcc -nostdlib -static quine2.s -o quine2'
gcc -nostdlib -static quine2.s -o quine2

echo './quine2 > quine3.s'
./quine2 > quine3.s
echo 'diff quine2.s quine3.s'
diff quine2.s quine3.s

echo 'There should be no difference between the two'

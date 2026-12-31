#!/bin/bash
# scheme-alone.sh : runs a program in Scheme with TR7 alone , without anything of Scheme+ : no conversion , no library
# of Scheme+ (used by run-benchmarks.sh and r7rs/run-r7rs.sh for the versions in Scheme of the benchmarks)
# scheme-alone.sh library DIR FILE   : puts the library of FILE (bench-common) in the directory DIR
# scheme-alone.sh build DIR FILE.scm : puts the program FILE.scm in DIR , ready to run
# scheme-alone.sh run DIR NAME       : runs the program NAME.scm of DIR
# Author: Damien Mattei
R=$(cd "$(dirname "$0")/../.." && pwd)
S=${TR7:-$(cat "$R/.tr7" 2>/dev/null || echo tr7i)}
case $1 in
  library|build) mkdir -p "$2" && cp "$3" "$2/" ;;
  run) cd "$2" || exit 1 # TR7 looks for the library in the current directory , or in TR7_LIB_PATH when it is set
       [ -n "$TR7_LIB_PATH" ] && export TR7_LIB_PATH=.:$TR7_LIB_PATH
       "$S" "$3.scm" ;;
esac

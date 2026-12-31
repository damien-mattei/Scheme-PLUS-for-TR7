# Makefile of Scheme+ for TR7 (TR7 2.0.20)
# author: Damien Mattei

# make           : expands every library of Scheme+ in lib/ (tools/make-libraries.scm) : the
#                  converted programs and the libraries are plain TR7 code , without the macros of Scheme+
#                  make TR7=/path/tr7i the first time when tr7i is not in the PATH (the path is kept in .tr7)
# make test      : the tests (tests/annotation.sh , tests/errors.sh , tests/run-tests.sh , and tests/sweet-testsuite.sh : the
#                  test suite of the sweet-expressions)
# make examples  : converts the examples (examples/Makefile)
# make clean     : removes what make , make test and make examples write
# The generated files are in lib/ , in the directories output_files_directory/ and in .tr7
# TR7 must find its own libraries (srfi 69 ...) : where it was built or installed , else in the directory of $TR7_LIB_PATH

SHELL := /bin/bash

TR7 := $(or $(TR7),$(shell cat .tr7 2>/dev/null),tr7i)

# the expander , r7rs.scm the first : tr7i receives these files one after the other (after a load , TR7 does not come back to the file)
EXPANDER := $(patsubst %,expander/%.scm,r7rs writer ports reader expander standard dump)
SOURCES := $(EXPANDER) $(wildcard tools/make-libraries.scm Scheme+.sld Scheme+/*.sld SRFI-105/*.sld SRFI-110/*.sld *-infix2prefix4tr7.scm)

all: .tr7 lib/tables.scm

.tr7:
	@command -v "$(TR7)" > /dev/null || { echo "TR7 is not found : make TR7=/path/of/tr7i"; exit 1; }
	@"$(TR7)" -c "(import (scheme base) (srfi 1) (srfi 69) (srfi 136) (srfi 143))" < /dev/null || { echo "TR7 does not find its libraries (tr7libs) : export TR7_LIB_PATH=/path/of/tr7libs"; exit 1; }
	@echo "$$(command -v "$(TR7)")" > .tr7

# lib/tables.scm is written the last one
lib/tables.scm: $(SOURCES)
	@mkdir -p lib
	"$(TR7)" $(EXPANDER) -1 tools/make-libraries.scm < /dev/null
	@test $@ -nt tools/make-libraries.scm

test: all
	tests/annotation.sh
	tests/errors.sh
	tests/run-tests.sh
	tests/sweet-testsuite.sh

examples: all
	$(MAKE) -C examples

clean:
	rm -rf lib .tr7 tests/output_files_directory
	$(MAKE) -C examples clean

.PHONY: all test examples clean

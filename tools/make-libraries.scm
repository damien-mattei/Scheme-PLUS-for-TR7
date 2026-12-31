;; make-libraries.scm
;; TR7 version , from the one of Scheme+ for Kaappi
;;
;; expands the libraries of Scheme+ (run by make , from the directory of the repository , after the files of expander/) : the files given are
;;   lib/scheme+.scm : what a converted program needs : r7rs.scm , writer.scm , ports.scm , reader.scm and the code of the libraries of (Scheme+)
;;   lib/parser.scm  : the expander , and the code of the other libraries : the parser of SRFI 105 , the type annotation , SRFI 110
;;   lib/curly-infix2prefix4tr7.scm , lib/sweet-infix2prefix4tr7.scm : the converters , that need the two files before and lib/tables.scm
;;   lib/tables.scm  : the tables of the expander for all these libraries
;; tr7i receives them one after the other : after a load , TR7 does not come back to the file

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


(define sources '("expander/r7rs.scm" "expander/writer.scm" "expander/ports.scm" "expander/reader.scm"))
(define parser-sources '("expander/expander.scm" "expander/standard.scm" "expander/dump.scm"))

(define libraries '((Scheme+) (Scheme+ match) (Scheme+ array) (Scheme+ source-locations)
		    (SRFI-105 SRFI-105-curly-infix) (SRFI-105 annot+) (SRFI-105 parser-common) (SRFI-105 tr7-writer) (SRFI-110 kernel)))
(define status 0)
(for-each
 (lambda (name)
   (guard (e (#t (set! status 1) (x:warning name ":" (if (error-object? e) (r7:error-text e) e))))
     (if (not (x:find-library name)) (error "unknown library"))))
 libraries)
(if (> status 0) (exit status))

(define runtime (x:needed '((Scheme+))))
(define all (x:needed libraries))
(define parser (filter (lambda (l) (not (memq l runtime))) all))

(define (show port . l) (for-each (lambda (x) (display x port)) l) (newline port))
(define (copy-file file port)
  (r7:call-with-input-file file (lambda (in) (let loop ((line (read-line in))) (if (not (eof-object? line)) (begin (show port line) (loop (read-line in))))))))
(define (write-file name write-contents)
  (let ((port (open-output-file (string-append "lib/" name))))
    (show port ";; lib/" name " : made by make , from the sources of Scheme+ for TR7 ; do not edit") (newline port)
    (write-contents port)
    (close-port port)))
(define (write-library l port) ; the code of an expanded library
  (newline port) (show port ";; " (x:library-name l)) (for-each (lambda (form) (x:write-code form port)) (x:library-code l)))
(define (write-libraries name sources libraries)
  (write-file name (lambda (port) (for-each (lambda (f) (copy-file f port)) sources) (for-each (lambda (l) (write-library l port)) libraries))))

(write-libraries "scheme+.scm" sources runtime)
(write-libraries "parser.scm" parser-sources parser)
(for-each
 (lambda (name)
   (write-file name (lambda (port) (show port "(set! x:evaluate? #f)") (x:program (x:read-file name) (lambda (form) (x:write-code form port))))))
 '("curly-infix2prefix4tr7.scm" "sweet-infix2prefix4tr7.scm"))
(write-file "tables.scm" (lambda (port) (x:dump-tables all runtime port)))

(show (current-output-port) (length all) " libraries expanded")
(exit 0)

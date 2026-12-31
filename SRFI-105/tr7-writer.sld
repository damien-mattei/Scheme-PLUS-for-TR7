;; tr7-writer.sld
;; TR7 version , written for Scheme+ for TR7

;; The writer of the converted code , shared by the converters of Scheme+ for TR7 (curly-infix2prefix4tr7.scm , SRFI 105 , and
;; sweet-infix2prefix4tr7.scm , SRFI 110) : expand-and-write writes a program with all its macros expanded , plain TR7 code , after
;; the code of the libraries of the user that it imports ; write-form writes a form in prefix Scheme with the macros of Scheme+
;; (option --prefix of the converters , and the libraries). The procedures x: are those of expander/expander.scm.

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


(define-library (SRFI-105 tr7-writer)

  (import
	(scheme base)
	(scheme write)
	(scheme file)
	(scheme process-context)
	(only (srfi 1) any every filter)
	(only (Scheme+ tr7-names) pretty-print)
	(only (tr7 base) x:program x:write-code x:needed x:imports-of x:library-name x:library-code x:library-path x:directory
	      x:file-directory x:compiled? set-library-path!))

  (export write-form search-libraries expand-and-write only-libraries?)

  (begin

    ;; where the libraries of the program src are searched : the directories (options -I) , then the one of the program ; called before
    ;; the program is read , because the parser looks at the libraries that it imports
    (define (search-libraries directories src) (set-library-path! (append directories (list (x:file-directory src)))))

    ;; write a form of the converted code on the port
    (define (write-form expr port) (pretty-print expr port))

    ;; a file that contains only define-library : it is imported by programs , it can not be run
    (define (only-libraries? forms)
      (and (pair? forms) (every (lambda (f) (and (pair? f) (eq? (car f) 'define-library))) forms)))

    ;; the program (its forms) , converted from the file src , for TR7 : it loads the libraries of Scheme+ of the repository home ,
    ;; or of the one of the environment variable SCHEME_PLUS_TR7 ; after a load , TR7 does not come back to the program : the forms of a
    ;; library are read and evaluated
    (define (expand-and-write forms src home port)
      (let ((code '()))
	(parameterize ((x:directory (x:file-directory src)))
	  (x:program forms (lambda (c) (set! code (cons c code)))))
	(display ";; converted by Scheme+ for TR7 from " port) (display src port) (newline port)
	(let ((libraries (x:needed (x:imports-of forms))))
	  (define (load-file name) (write-form `(r7:load ,name) port))
	  (write-form '(import (scheme base) (scheme read) (scheme eval) (scheme file) (scheme process-context) (only (tr7 environment) current-environment)) port)
	  (write-form `(define r7:home (or (get-environment-variable "SCHEME_PLUS_TR7") ,home)) port)
	  (write-form '(define (r7:load file)
			 (let ((port (open-input-file (string-append r7:home "/lib/" file))))
			   (let loop ((form (read port)))
			     (if (eof-object? form) (close-port port) (begin (eval form (current-environment)) (loop (read port)))))))
		      port)
	  (load-file "scheme+.scm")
	  (when (any (lambda (l) (eq? (x:library-code l) 'parser)) libraries) (load-file "parser.scm"))
	  (for-each (lambda (l)
		      (display ";; library " port) (write (x:library-name l) port) (newline port)
		      (for-each (lambda (c) (x:write-code c port)) (x:library-code l)))
		    (filter (lambda (l) (not (x:compiled? l))) libraries)))
	(display ";; program" port) (newline port)
	(for-each (lambda (c) (x:write-code c port)) (reverse code))))

  ) ; end begin
) ; end library

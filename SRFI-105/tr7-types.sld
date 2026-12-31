;; Translated from Scheme+ for Kaappi (kaappi-types.sld) for TR7.
;; tr7-types.sld

;; The final pass of the type annotation in TR7. The annotation (annot+.sld , the same as in Racket) writes the operations of
;; racket/flonum and racket/fixnum : (fl+ x y) when x and y are flonums , (fx+ i 1) when i is a fixnum. Scheme+ gives them as
;; procedures : a call for each operation. This pass writes instead the names of MIT Scheme flo:+ , int:+ ... (the pass of
;; Scheme+ for MIT Scheme , kept) : Scheme+/tr7-names.sld exports under these names the generic operations of TR7 , that a program
;; that overloads + does not change :
;;  - fl+ -> flo:+ , with all its arguments ((+ a b c) is faster in TR7 than (+ (+ a b) c) , with the same result) , unary fl- ->
;;    flo:negate ... ;
;;  - fx+ -> int:+ , fxquotient -> int:quotient ... (the operations fx+ ... of TR7 are not faster than its generic ones) ;
;;  - fl+/fx , fx/fl< ... , the operations of a flonum and a fixnum -> flo:+ , flo:< ... too : TR7 converts the fixnum itself , as without the
;;    annotation (the macros of flonum-fixnum.sld , with their test , are three times slower : TR7 is an interpreter).
;; These operations do not check the types.
;; The other operations (the names used as values : (map fl+ l1 l2) , and the operations whose number of arguments is not
;; handled below) are written with the generic operations : orig-+ ... (the + of TR7 , even when the program overloads +).
;; flmin/fx and fx/flmin are kept : macros of Scheme+ (flonum-fixnum.sld) , that convert the fixnum.
;; tr7-final-pass also notes the names that the code uses : the converter imports them (tr7-imports).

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


(define-library (SRFI-105 tr7-types)

  (import
	(scheme base)
	(scheme cxr))

  (export tr7-final-pass
	  tr7-imports)

  (begin



    ;; ---------- the operations

    ;; the generic operations : for the names of operations used as values , and the cases not handled below
    (define generic-names
      '((fl+ . orig-+) (fl- . orig--) (fl* . orig-*) (fl/ . orig-/)
	(fl< . orig-<) (fl> . orig->) (fl<= . orig-<=) (fl>= . orig->=) (fl= . orig-=) (fl≠ . orig-≠)
	(fx+ . orig-+) (fx- . orig--) (fx* . orig-*)
	(fx< . orig-<) (fx> . orig->) (fx<= . orig-<=) (fx>= . orig->=) (fx= . orig-=) (fx≠ . orig-≠)
	(flabs . abs) (fxabs . abs) (flsqrt . sqrt) (flexp . exp) (fllog . log) (flsin . sin) (flcos . cos)
	(fltan . tan) (flatan . atan) (flexpt . orig-expt) (flmin . min) (flmax . max) (fxmin . min) (fxmax . max)
	(flfloor . floor) (flceiling . ceiling) (flround . round) (fltruncate . truncate)
	(fxquotient . quotient) (fxremainder . remainder) (fxmodulo . modulo)
	(fx->fl . inexact) (->fl . inexact)))

    (define (generic-name s)
      (let ((p (assq s generic-names)))
	(if p (cdr p) s)))

    ;; the typed operations : (name how) ; how :
    ;;   (chain op identity) : n arguments ; one argument : itself ; no argument : identity
    ;;   (minus op neg) : one argument : (neg a) , else op with all the arguments
    ;;   (divide op one) : one argument : (op one a) , else op with all the arguments
    ;;   (unary op) , (binary op) , (unary-or-binary op op2)
    ;;   (not-equal op) : two arguments , (not (op a b))
    ;; fxmin , fxmax and fxnot are kept : the procedures of Scheme+ (tr7-names.sld)
    (define typed-operations
      '((fl+ (chain flo:+ 0.0)) (fl* (chain flo:* 1.0)) (fl- (minus flo:- flo:negate)) (fl/ (divide flo:/ 1.0))
	(flmin (chain flo:min #f)) (flmax (chain flo:max #f))
	(flabs (unary flo:abs)) (flsqrt (unary flo:sqrt)) (flexp (unary flo:exp)) (fllog (unary flo:log))
	(flsin (unary flo:sin)) (flcos (unary flo:cos)) (fltan (unary flo:tan))
	(flatan (unary-or-binary flo:atan flo:atan2)) (flexpt (binary flo:expt))
	(flfloor (unary flo:floor)) (flceiling (unary flo:ceiling)) (fltruncate (unary flo:truncate))
	(flround (unary flo:round)) ; to even , as in Racket
	(fl< (binary flo:<)) (fl> (binary flo:>)) (fl<= (binary flo:<=)) (fl>= (binary flo:>=))
	(fl= (binary flo:=)) (fl≠ (not-equal flo:=))
	(fl+/fx (binary flo:+)) (fx/fl+ (binary flo:+)) (fl-/fx (binary flo:-)) (fx/fl- (binary flo:-))
	(fl*/fx (binary flo:*)) (fx/fl* (binary flo:*)) (fl//fx (binary flo:/)) (fx/fl/ (binary flo:/))
	(fl</fx (binary flo:<)) (fx/fl< (binary flo:<)) (fl>/fx (binary flo:>)) (fx/fl> (binary flo:>))
	(fl<=/fx (binary flo:<=)) (fx/fl<= (binary flo:<=)) (fl>=/fx (binary flo:>=)) (fx/fl>= (binary flo:>=))
	(fl=/fx (binary flo:=)) (fx/fl= (binary flo:=)) (fl≠/fx (not-equal flo:=)) (fx/fl≠ (not-equal flo:=))
	(fx+ (chain int:+ 0)) (fx* (chain int:* 1)) (fx- (minus int:- int:negate))
	(fxquotient (binary int:quotient)) (fxremainder (binary int:remainder)) (fxmodulo (binary int:modulo))
	(fxabs (unary int:abs))
	(fx< (binary int:<)) (fx> (binary int:>)) (fx<= (binary int:<=)) (fx>= (binary int:>=))
	(fx= (binary int:=)) (fx≠ (not-equal int:=))
	(fx->fl (unary int:->flonum))))

    (define (operation e) ; how to write a typed operation whose number of arguments is handled , or #f
      (and (pair? e) (symbol? (car e)) (list? e)
	   (let ((d (assq (car e) typed-operations)))
	     (and d
		  (let ((how (cadr d)) (n (length (cdr e))))
		    (and (case (car how)
			   ((chain) (or (> n 0) (caddr how)))
			   ((minus divide) (> n 0))
			   ((unary) (= n 1))
			   ((binary not-equal) (= n 2))
			   ((unary-or-binary) (or (= n 1) (= n 2)))
			   (else #f))
			 how))))))

    (define used '()) ; the names of MIT Scheme written by the pass (given by Scheme+/tr7-names)

    (define (use! name)
      (unless (memq name used)
	(set! used (cons name used)))
      name)

    ;; the import of the names used , for the converter : a list of import sets , empty when no name is used
    (define (tr7-imports)
      (if (null? used)
	  '()
	  (list `(only (Scheme+ tr7-names) ,@(reverse used)))))


    ;; ---------- the pass

    (define (tr7-final-pass forms)
      (set! used '())
      (walk-list forms))

    (define (walk x)
      (cond ((symbol? x) (generic-name x)) ; a name of operation used as a value
	    ((not (pair? x)) x)
	    ((memq (car x) '(quote quasiquote syntax quasisyntax)) x)
	    ((operation x) => (lambda (how) (typed-expression how (walk-list (cdr x)))))
	    (else (walk-list x))))

    (define (walk-list l) ; from the left , for the order of the names in the import
      (cond ((pair? l) (let ((first (walk (car l)))) (cons first (walk-list (cdr l)))))
	    ((null? l) l)
	    (else (walk l))))

    (define (typed-expression how args)
      (define (chain) (cons (use! (cadr how)) args))
      (case (car how)
	((chain) (if (null? args) (caddr how) (if (null? (cdr args)) (car args) (chain))))
	((minus) (if (null? (cdr args)) (list (use! (caddr how)) (car args)) (chain)))
	((divide) (if (null? (cdr args)) (list (use! (cadr how)) (caddr how) (car args)) (chain)))
	((unary-or-binary) (cons (use! (if (null? (cdr args)) (cadr how) (caddr how))) args))
	((not-equal) (list 'not (cons (use! (cadr how)) args)))
	(else (cons (use! (cadr how)) args))))

  ) ; end begin
) ; end library

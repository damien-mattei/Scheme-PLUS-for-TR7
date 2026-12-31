;; r7rs.scm
;; TR7 version , written for Scheme+ for TR7 (from the one of Scheme+ for Kaappi)

;; What the programs converted by Scheme+ and its libraries use and that TR7 (2.0.20) does not give , or gives with a wrong result.
;; r7:f is written by the expander (expander.scm) for the f of a library when r7:f exists ; the other names are those of TR7.
;; make copies this file at the beginning of lib/scheme+.scm , that every converted program needs.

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


(import (scheme base) (scheme write) (scheme read) (scheme file) (scheme char) (scheme cxr) (scheme eval) (scheme inexact)
	(scheme time) (scheme lazy) (scheme case-lambda) (scheme process-context) (scheme load) (scheme repl)
	(srfi 1) (srfi 69) (srfi 136) (only (srfi 143) fixnum?) ; lists , hash tables , record types
	(prefix (only (tr7 environment) defined? current-environment) e:))


;; ---------- the unspecified value , the one of (void)
;; TR7 : (if #f #f) is #f , a set! or a for-each gives no value at all (an error when it is an argument) , and a variable whose value is
;; the #<VOID> of (newline) is an unbound variable : here an object of our own

(define-record-type void (r7:make-void) r7:void?)
(define r7:void (r7:make-void))


;; ---------- the procedures of TR7 that lose the result of the procedure they call
;; (list (eval ...)) , (list (call-with-port ...)) are errors ("undefined value returned") , and dynamic-wind gives the value of its last
;; procedure ; here the values are kept

(define (r7:eval form . environment) ; one value
  (let ((r (eval form (if (pair? environment) (car environment) r7:program-environment)))) r))
(define (r7:dynamic-wind before thunk after)
  (let ((r '()))
    (dynamic-wind before (lambda () (call-with-values thunk (lambda l (set! r l)))) after)
    (if (and (pair? r) (null? (cdr r))) (car r) (apply values r))))
(define (r7:call-with-port port proc)
  (call-with-values (lambda () (proc port)) (lambda l (close-port port) (if (and (pair? l) (null? (cdr l))) (car l) (apply values l)))))
(define (r7:call-with-input-file file proc) (r7:call-with-port (open-input-file file) proc))
(define (r7:call-with-output-file file proc) (r7:call-with-port (open-output-file file) proc))
(define (r7:with-input-from-file file thunk)
  (r7:call-with-port (open-input-file file) (lambda (port) (parameterize ((current-input-port port)) (thunk)))))
(define (r7:with-output-to-file file thunk)
  (r7:call-with-port (open-output-file file) (lambda (port) (parameterize ((current-output-port port)) (thunk)))))
(define (r7:read-string k . port) ; the end of the file is not ""
  (let ((s (apply read-string k port))) (if (and (> k 0) (= (string-length s) 0)) (eof-object) s)))


;; ---------- numbers
;; TR7 has integers of 62 bits and floats , no greater integers (the result of an operation is then a float) , no fractions , no
;; complex numbers

(define (flonum? x) (and (number? x) (inexact? x)))
(define r7:exact-integer? fixnum?) ; exact-integer? of TR7 accepts only a number ; all its exact integers are fixnums
(define (r7:rational? x) (and (number? x) (or (exact? x) (finite? x))))
(define exact->inexact inexact)
(define inexact->exact exact)

;; TR7 : (max 3 1.5) is 13.0 , (min 1 2.0) is 2.0 , (floor 5) is 5.0
(define (r7:same2 f a b) (if (eq? (exact? a) (exact? b)) (f a b) (f (inexact a) (inexact b))))
(define (r7:max a . l)
  (cond ((null? l) (max a)) ((null? (cdr l)) (r7:same2 max a (car l))) (else (apply r7:max (r7:same2 max a (car l)) (cdr l)))))
(define (r7:min a . l)
  (cond ((null? l) (min a)) ((null? (cdr l)) (r7:same2 min a (car l))) (else (apply r7:min (r7:same2 min a (car l)) (cdr l)))))
(define (r7:floor x) (if (exact? x) x (floor x)))
(define (r7:ceiling x) (if (exact? x) x (ceiling x)))
(define (r7:truncate x) (if (exact? x) x (truncate x)))

(define (denominator x) (if (exact? x) 1 (let loop ((x x) (d 1.)) (if (= x (floor x)) d (loop (* x 2.) (* d 2.))))))
(define (numerator x) (if (exact? x) x (* x (denominator x))))
(define (rationalize x y) ; the simplest number between x - y and x + y ; without fractions it is a float when it is not an integer
  (define (simplest lo hi)
    (let ((f (r7:floor lo))) (cond ((= f lo) f) ((< f (r7:floor hi)) (+ f 1)) (else (+ f (/ 1 (simplest (/ 1 (- hi f)) (/ 1 (- lo f)))))))))
  (let* ((d (abs y)) (lo (- x d)) (hi (+ x d)))
    (cond ((> lo 0) (simplest lo hi)) ((< hi 0) (- (simplest (- hi) (- lo)))) (else (if (exact? lo) 0 0.)))))

(define (r7:no-complex name . l) (apply error (string-append name " : TR7 has no complex numbers") l))
(define (real-part z) z)
(define (imag-part z) 0)
(define magnitude abs)
(define (angle z) (if (< z 0) (acos -1.) 0))
(define (make-rectangular a b) (if (and (exact? b) (= b 0)) a (r7:no-complex "make-rectangular" a b)))
(define (make-polar m a) (if (and (exact? a) (= a 0)) m (r7:no-complex "make-polar" m a)))

;; TR7 reads an integer of more than 62 bits with a wrong value , and 1/2 is a symbol : here they are read as TR7 computes them , floats ;
;; in the bases 2 , 8 and 16 , and after #e , it can read after the end of the string : the digits and the prefixes are read here
(define r7:limit 2305843009213693952.) ; 2^61
(define (r7:string->number s . radix+)
  (let ((n (string-length s)) (radix (if (pair? radix+) (car radix+) 10)))
    (cond ((and (> n 2) (char=? (string-ref s 0) #\#) (assv (char-downcase (string-ref s 1)) '((#\x . 16) (#\b . 2) (#\o . 8) (#\d . 10))))
	   => (lambda (a) (r7:string->number (substring s 2 n) (cdr a))))
	  ((and (> n 2) (char=? (string-ref s 0) #\#) (memv (string-ref s 1) '(#\e #\E #\i #\I)))
	   (let ((x (r7:string->number (substring s 2 n) radix))) (and x (if (char-ci=? (string-ref s 1) #\e) (exact x) (inexact x)))))
	  ((= n 0) #f)
	  ((r7:position #\/ s)
	   => (lambda (i)
		(let ((a (r7:string->number (substring s 0 i) radix)) (b (r7:string->number (substring s (+ i 1) n) radix)))
		  (and a b (exact? a) (exact? b) (> b 0) (not (memv (string-ref s (+ i 1)) '(#\+ #\-))) (/ a b)))))
	  ((not (= radix 10)) (r7:digits (string->list s) radix))
	  ((string->number s) => (lambda (x) (if (and (exact? x) (> n 18)) (r7:great-integer s x) x)))
	  (else #f))))
(define (r7:position c s) (let loop ((l (string->list s)) (i 0)) (cond ((null? l) #f) ((char=? (car l) c) i) (else (loop (cdr l) (+ i 1))))))
(define (r7:digits l radix) ; a list of characters , with a sign or not
  (let* ((sign (memv (car l) '(#\+ #\-))) (digits (if sign (cdr l) l)))
    (and (pair? digits)
	 (let loop ((l digits) (x 0))
	   (if (null? l)
	       (if (and sign (char=? (car sign) #\-)) (- x) x)
	       (let ((d (memv (char-downcase (car l)) '(#\f #\e #\d #\c #\b #\a #\9 #\8 #\7 #\6 #\5 #\4 #\3 #\2 #\1 #\0))))
		 (and d (<= (length d) radix) (loop (cdr l) (+ (* x radix) (- (length d) 1))))))))))
(define (r7:great-integer s x) ; x , or a float when s is too great for the integers of TR7
  (let ((f (string->number (string-append s "."))))
    (if (or (< (abs f) r7:limit) (and (= (abs f) r7:limit) (eq? (< f 0) (< x 0)))) x f)))

;; the number written s in a program , or #f ; an integer that TR7 does not have is refused : the program would be wrong without a message
(define (r7:literal s)
  (let ((x (r7:string->number s)))
    (if (and x (inexact? x) (not (any (lambda (c) (memv c '(#\. #\/ #\i #\I))) (string->list s))) (or (char=? (string-ref s 0) #\#) (not (string-index s char-alphabetic?))))
	(error (string-append "TR7 has no integer of more than 62 bits : " s (if (char=? (string-ref s 0) #\#) "" (string-append " (as a float : " s ".)"))))
	x)))

;; the text of a number , read again exactly : TR7 writes a float with 16 digits , (+ 0.1 0.2) is written 0.3 , and -0.0 is written 0.0
(define (r7:number-text x)
  (let ((s (number->string x)))
    (cond ((or (exact? x) (not (finite? x))) s)
	  ((= x 0) (if (< (atan x -1) 0) "-0.0" s))
	  ((= (string->number s) x) s)
	  (else (r7:seventeen-digits s x)))))
(define (r7:seventeen-digits s x) ; s has 16 digits , rounded : of the numbers of 17 digits near it that are x , the one in the middle
  (let* ((l (string->list s)) (sign (if (char=? (car l) #\-) "-" ""))
	 (e (let ((m (memv #\e l))) (if m (string->number (list->string (cdr (if (eqv? (cadr m) #\+) (cdr m) m)))) 0)))
	 (mantissa (let loop ((l l) (r '())) (if (or (null? l) (char=? (car l) #\e)) (reverse r) (loop (cdr l) (if (char=? (car l) #\-) r (cons (car l) r))))))
	 (after (let ((m (memv #\. mantissa))) (if m (- (length m) 1) 0))) ; the digits after the point
	 (digits (string->number (list->string (filter char-numeric? mantissa)))))
    (let widen ((d digits) (e (- e after)))
      (cond ((< d 1000000000000000) (widen (* d 10) (- e 1))) ; 16 digits
	    ((>= d 10000000000000000) (widen (quotient d 10) (+ e 1))) ; the 0 of 1314187634942182.0
	    (else
	     (let loop ((k -9) (texts '()))
	       (if (> k 9)
		   (if (null? texts) (error "r7:number-text : no text for the number" s) (list-ref (reverse texts) (quotient (- (length texts) 1) 2)))
		   (let ((t (string-append sign (number->string (+ (* d 10) k)) "e" (number->string (- e 1)))))
		     (loop (+ k 1) (if (= (string->number t) x) (cons (r7:point t) texts) texts))))))))))
(define (r7:point t) ; 30000000000000004e-17 -> 0.30000000000000004 , 3.0000000000000004e+20
  (let* ((i (r7:position #\e t)) (e (string->number (substring t (+ i 1) (string-length t)))) (negative? (char=? (string-ref t 0) #\-))
	 (d (substring t (if negative? 1 0) i)) (n (string-length d)) (place (+ n e))) ; the point is after place digits
    (string-append
     (if negative? "-" "")
     (cond ((and (> place 0) (< place n)) (string-append (substring d 0 place) "." (substring d place n)))
	   ((and (<= place 0) (> place -4)) (string-append "0." (make-string (- place) #\0) d))
	   (else (string-append (substring d 0 1) "." (substring d 1 n) "e" (number->string (- place 1))))))))

;; the fixnums of Racket , that the type annotation of Scheme+ knows (61 bits)
(define r7:greatest-fixnum 1152921504606846975)
(define (r7:fixnum? x) (and (number? x) (exact? x) (<= -1152921504606846976 x 1152921504606846975)))

;; the bitwise operations of SRFI 151 : TR7 stops with a memory fault in fxand , fxior and fxxor ; here 4 bits at a time with a table , a
;; negative number is used through its complement
(define r7:nibbles ; the and of two numbers from 0 to 15
  (let ((v (make-vector 256 0)))
    (do ((a 0 (+ a 1))) ((= a 16) v)
      (do ((b 0 (+ b 1))) ((= b 16))
	(vector-set! v (+ (* 16 a) b)
		     (let loop ((a a) (b b) (bit 1) (r 0))
		       (if (= bit 16) r (loop (quotient a 2) (quotient b 2) (* bit 2) (if (and (odd? a) (odd? b)) (+ r bit) r)))))))))
(define (r7:common-bits a b) ; a and b not negative
  (let loop ((a a) (b b) (bit 1) (r 0))
    (if (or (= a 0) (= b 0))
	r
	(loop (quotient a 16) (quotient b 16) (* bit 16) (+ r (* bit (vector-ref r7:nibbles (+ (* 16 (remainder a 16)) (remainder b 16)))))))))
(define (bitwise-not a) (- -1 a))
(define (r7:and2 a b)
  (cond ((and (>= a 0) (>= b 0)) (r7:common-bits a b))
	((>= a 0) (- a (r7:common-bits a (- -1 b)))) ; the bits of a that are not in the complement of b
	((>= b 0) (- b (r7:common-bits b (- -1 a))))
	(else (- -1 (r7:or2 (- -1 a) (- -1 b))))))
(define (r7:or2 a b)
  (if (and (>= a 0) (>= b 0)) (- (+ a b) (r7:common-bits a b)) (- -1 (r7:and2 (- -1 a) (- -1 b)))))
(define (r7:xor2 a b) (- (r7:or2 a b) (r7:and2 a b)))
(define (bitwise-and . l) (fold r7:and2 -1 l))
(define (bitwise-ior . l) (fold r7:or2 0 l))
(define (bitwise-xor . l) (fold r7:xor2 0 l))
(define (arithmetic-shift a n) (if (>= n 0) (* a (expt 2 n)) (floor-quotient a (expt 2 (- n)))))


;; ---------- lists , tables

;; r7:every1 , r7:proper-length : for the expander , with one list
(define (r7:every1 pred l) (or (null? l) (and (pred (car l)) (r7:every1 pred (cdr l)))))
(define (r7:proper-length l) (let loop ((l l) (n 0)) (if (pair? l) (loop (cdr l) (+ n 1)) n)))

;; the value of a key , or #f
(define (x:get table key) (hash-table-ref/default table key #f))

;; the SRFI 69 of TR7 stops when make-hash-table has three arguments , as its two procedures here do
(define (r7:alist->hash-table alist . args)
  (let ((h (apply make-hash-table args)))
    (for-each (lambda (p) (if (not (hash-table-exists? h (car p))) (hash-table-set! h (car p) (cdr p)))) alist)
    h))
(define (r7:hash-table-copy table . mutable)
  (let ((new (make-hash-table (hash-table-equivalence-function table) (hash-table-hash-function table))))
    (hash-table-walk table (lambda (key value) (hash-table-set! new key value)))
    new))


;; ---------- errors

(define (r7:error-text e) ; the message and the irritants
  (let ((port (open-output-string)) (message (error-object-message e)))
    (if (string? message) (display message port) (write message port))
    (for-each (lambda (x) (write-char #\space port) (write x port)) (error-object-irritants e))
    (get-output-string port)))


;; ---------- records : a field of a type of SRFI 136 is (name accessor modifier) , the modifier is #f for a field that does not change

(define r7:rtd-name record-type-name)
(define (r7:rtd-field-names type) (map car (record-type-fields type)))
(define (r7:rtd-field type field) (or (assq field (record-type-fields type)) (error "record: unknown field" field)))
(define (r7:rtd-accessor type field) (cadr (r7:rtd-field type field)))
(define (r7:rtd-mutator type field) (or (caddr (r7:rtd-field type field)) (error "record: this field does not change" field)))


;; ---------- strings : SRFI 13 , a part of it ; a criterion is a character or a predicate

(define (r7:criterion c) (if (char? c) (lambda (x) (char=? x c)) c))
(define (r7:part s range) (if (null? range) s (apply substring s (car range) (if (pair? (cdr range)) (cdr range) (list (string-length s))))))
(define (string-null? s) (= (string-length s) 0))
(define (string-prefix? p s) (and (<= (string-length p) (string-length s)) (string=? p (substring s 0 (string-length p)))))
(define (string-suffix? p s)
  (let ((n (string-length s)) (m (string-length p))) (and (<= m n) (string=? p (substring s (- n m) n)))))
(define (string-index s c . range) ; string-ref of TR7 goes through a string that has a character outside ASCII : lists here
  (let ((ok? (r7:criterion c)))
    (let loop ((l (string->list (r7:part s range))) (i (if (pair? range) (car range) 0)))
      (cond ((null? l) #f) ((ok? (car l)) i) (else (loop (cdr l) (+ i 1)))))))
(define (string-index-right s c . range)
  (let* ((ok? (r7:criterion c)) (part (r7:part s range)))
    (let loop ((l (reverse (string->list part))) (i (+ (if (pair? range) (car range) 0) (string-length part) -1)))
      (cond ((null? l) #f) ((ok? (car l)) i) (else (loop (cdr l) (- i 1)))))))
(define (r7:not-criterion c) (let ((ok? (r7:criterion c))) (lambda (x) (not (ok? x)))))
(define (string-skip s c . range) (apply string-index s (r7:not-criterion c) range))
(define (string-skip-right s c . range) (apply string-index-right s (r7:not-criterion c) range))
(define (string-contains s p) ; the index of the first p in s , or #f
  (let ((lp (string->list p)))
    (let loop ((l (string->list s)) (i 0))
      (cond ((let same ((a l) (b lp)) (or (null? b) (and (pair? a) (char=? (car a) (car b)) (same (cdr a) (cdr b))))) i)
	    ((null? l) #f)
	    (else (loop (cdr l) (+ i 1)))))))
(define (string-contains-ci s p) (string-contains (string-foldcase s) (string-foldcase p)))
(define (string-join l . separator+)
  (let ((separator (if (pair? separator+) (car separator+) " ")))
    (if (null? l) "" (apply string-append (car l) (append-map (lambda (s) (list separator s)) (cdr l))))))
(define (string-take s n) (substring s 0 n))
(define (string-drop s n) (substring s n (string-length s)))
(define (string-take-right s n) (let ((m (string-length s))) (substring s (- m n) m)))
(define (string-drop-right s n) (substring s 0 (- (string-length s) n)))
(define (string-pad s n . c)
  (let ((m (string-length s))) (if (>= m n) (string-take-right s n) (string-append (make-string (- n m) (if (pair? c) (car c) #\space)) s))))
(define (string-pad-right s n . c)
  (let ((m (string-length s))) (if (>= m n) (string-take s n) (string-append s (make-string (- n m) (if (pair? c) (car c) #\space))))))
(define (r7:blank c) (if (pair? c) (car c) char-whitespace?))
(define (string-trim s . c) (let ((i (string-skip s (r7:blank c)))) (if i (string-drop s i) "")))
(define (string-trim-right s . c) (let ((i (string-skip-right s (r7:blank c)))) (if i (string-take s (+ i 1)) "")))
(define (string-trim-both s . c) (apply string-trim (apply string-trim-right s c) c))
(define (string-any c s) (any (r7:criterion c) (string->list s)))
(define (string-every c s) (every (r7:criterion c) (string->list s)))
(define (string-count s c) (count (r7:criterion c) (string->list s)))
(define (string-filter c s) (list->string (filter (r7:criterion c) (string->list s))))
(define (string-delete c s) (list->string (remove (r7:criterion c) (string->list s))))
(define (string-reverse s) (list->string (reverse (string->list s))))
(define (string-concatenate l) (apply string-append l))


;; ---------- symbols , ports

(define (r7:read-characters port) ; the list of all the characters of the port
  (let loop ((l '())) (let ((c (read-char port))) (if (eof-object? c) (reverse l) (loop (cons c l))))))

(define r7:symbol-count 0)
(define (gensym . prefix) ; a new symbol , that a program can not write by chance
  (set! r7:symbol-count (+ r7:symbol-count 1))
  (string->symbol (string-append "{" (if (pair? prefix) (car prefix) "g") "}-" (number->string r7:symbol-count))))
;; the characters written by the procedure write-to on the port that it receives , a string
(define (r7:output write-to) (let ((port (open-output-string))) (write-to port) (get-output-string port)))
(define (with-output-to-string thunk)
  (let ((port (open-output-string))) (parameterize ((current-output-port port)) (thunk)) (get-output-string port)))


;; ---------- the names of the operators : TR7 does not give the name of a procedure , the libraries of Scheme+ give those of the operators

(define r7:procedure-names '()) ; ((procedure . name) ...)
(define (r7:name-procedures! procedures names) (set! r7:procedure-names (append (map cons procedures names) r7:procedure-names)))
(define (r7:procedure-name p) (let ((a (assq p r7:procedure-names))) (and a (cdr a))))
(r7:name-procedures! (list + - * / < > <= >= = expt equal? quotient remainder modulo) '(+ - * / < > <= >= = expt equal? quotient remainder modulo))


;; ---------- the environment of the programs
;; (interaction-environment) of TR7 is not the one of the program ; an error in eval , caught by guard , leaves the program in the other
;; environment : the programs evaluate in their own

(define r7:program-environment (e:current-environment))
(define (rootlet) r7:program-environment)
(define (r7:interaction-environment) r7:program-environment)
(define (null-environment . version) r7:program-environment)
(define (scheme-report-environment . version) r7:program-environment)
(define r7:syntax-names ; the names of the macros and of the special forms of R7RS
  '(quote quasiquote unquote unquote-splicing lambda define if set! begin let let* letrec letrec* let-values let*-values define-values cond case and or when unless do
    delay delay-force parameterize guard case-lambda define-record-type define-syntax let-syntax letrec-syntax syntax-rules er-macro-transformer syntax-error
    cond-expand include include-ci import define-library else => _ ... assert))
(define (r7:binding name) ; #f (not bound) , variable or syntax
  (if (memq name r7:syntax-names) 'syntax (and (e:defined? name r7:program-environment) 'variable)))
(define (defined? name . environment) (eq? (r7:binding name) 'variable))
(define (symbol->value name . environment) (and (defined? name) (r7:eval name)))


;; ---------- the identifiers renamed by the macros (expander.scm) : syntax->datum of Scheme+ takes away the renaming

(define x:aliases (make-hash-table eq?)) ; alias -> (symbol . environment)
(define (x:base id) (let ((a (x:get x:aliases id))) (if a (x:base (car a)) id)))

(define (x:strip x) ; a datum without alias ; the same object when there is none
  (cond ((symbol? x) (x:base x))
	((pair? x) (let ((a (x:strip (car x))) (d (x:strip (cdr x)))) (if (and (eq? a (car x)) (eq? d (cdr x))) x (cons a d))))
	((vector? x) (let* ((l (vector->list x)) (new (map x:strip l))) (if (every eq? new l) x (list->vector new))))
	(else x)))

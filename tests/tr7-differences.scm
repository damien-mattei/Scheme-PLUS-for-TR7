;; tr7-differences.scm : the known differences of TR7 in the tests of Scheme+ (with Racket , the reference)
;; Each entry is (reason form expected actual) , the texts that (tests rackunit) writes for a failed check. A failed check
;; equal to an entry is counted as a known difference of TR7 , not as a failure ; a check that fails with another value is a
;; failure.
;; All of them come from TR7 itself : it has no fractions , so / always gives a float ; sqrt , sin , exp always give a float too ;
;; it has no complex numbers , (sqrt -4.0) is +nan.0 ; set! of a name defined nowhere is not an error , it defines the name (the
;; converter writes a warning).
;; This file is part of Scheme+ for TR7

(division-gives-a-float
 "(+ (- 23 (/ 12 3)) -2)"
 "17"
 "17.0")
(division-gives-a-float
 "(/ (/ 100 10) 5)"
 "2"
 "2.0")
(division-gives-a-float
 "(- 9 (/ 4 2))"
 "7"
 "7.0")
(division-gives-a-float
 "(+ (/ 8 2) 8)"
 "12"
 "12.0")
(division-gives-a-float
 "(+ (/ 10 2) 8)"
 "13"
 "13.0")
(sqrt-gives-a-float
 "(!*prec-generic-infix-parser-runtime (list |√| 16) (lambda (op a b) (op a b)))"
 "4"
 "4.0")
(sqrt-gives-a-float
 "(|√| 25)"
 "5"
 "5.0")
(sqrt-gives-a-float
 "(line-length 0 0 3 4)"
 "5"
 "5.0")
(division-gives-a-float ; {x <- (x - 5) / 3} , with 20 in x
 "x"
 "5"
 "5.0")
(sqrt-gives-a-float
 "p19-e13"
 "4"
 "4.0")
(sin-and-exp-give-a-float
 "(* (+ 3 1) (- (* 2 (+ 2 1)) (sin 0)))"
 "24"
 "24.0")
(sin-and-exp-give-a-float
 "(p28-generic -4.0 0)"
 "(0 +nan.0 2)"
 "(0.0 +nan.0 2.0)")
(set!-defines-a-name-defined-nowhere
 "((lambda () (:=> p30-new 1)))"
 "an-error"
 "no-error")

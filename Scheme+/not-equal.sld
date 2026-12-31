;; Translated from Scheme+ for Kaappi (not-equal.sld) for TR7.



(define-library (Scheme+ not-equal)

  (import
	(scheme base)
	(scheme case-lambda)
	(scheme char)
	(scheme complex)
	(scheme cxr)
	(scheme eval)
	(scheme file)
	(scheme inexact)
	(scheme lazy)
	(scheme process-context)
	(scheme read)
	(scheme write)
	(Scheme+ tr7-compat)
	(only (Scheme+ tr7-names)
	      fx=))

  (export
	<>
	≠
	fx≠
	fl≠)

  (begin




   ; or flonums

  


;; not equal operator for numbers

;; scheme@(guile-user)> (<> 1 2)
;; #t
;; scheme@(guile-user)> {1 <> 2}
;; #t
;; scheme@(guile-user)> {1 <> 1}
;; #f


(define (<> x y)
  (not (= x y)))

(define (≠ x y)
  (not (= x y)))

;; specialized versions of ≠ (and <>) for fixnums and flonums
(define (fx≠ x y)
  (not (fx= x y)))

(define (fl≠ x y)
  (not (fl= x y)))





 ; end library

  ) ; end begin
) ; end library

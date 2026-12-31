;; Translated from Scheme+ for Kaappi (little-greater-or-equal.sld) for TR7.



(define-library (Scheme+ little-greater-or-equal)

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
	(Scheme+ tr7-compat))

  (export
	≤
	≥)

  (begin




  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)

  ) ; end begin
) ; end library

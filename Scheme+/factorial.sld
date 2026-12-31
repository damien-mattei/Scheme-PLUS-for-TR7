;; Translated from Scheme+ for Kaappi (factorial.sld) for TR7.

(define-library (Scheme+ factorial)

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
	!)

  (begin



  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

  ) ; end begin
) ; end library

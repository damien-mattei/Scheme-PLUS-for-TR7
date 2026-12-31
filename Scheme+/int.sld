;; Translated from Scheme+ for Kaappi (int.sld) for TR7.

(define-library (Scheme+ int)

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
	int)

  (begin




  


;; (int -3.7)
;; -3
(define (int x)
  (inexact->exact (truncate x)))

  ) ; end begin
) ; end library

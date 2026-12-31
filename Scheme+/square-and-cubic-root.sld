;; Translated from Scheme+ for Kaappi (square-and-cubic-root.sld) for TR7.

(define-library (Scheme+ square-and-cubic-root)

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
	√
	∛)

  (begin




  


  ;; (√ 2)
  ;; 1.4142135623730951
  (define √ sqrt)

  ;; (∛ 7)
  ;; 1.912931182772389
  (define ∛ (lambda (x) (expt x (/ 1.0 3)))) ; TR7 has no fractions

  ) ; end begin
) ; end library

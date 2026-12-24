;;; init.el --- Load configuration -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(when (native-comp-available-p)
  (setq native-comp-async-report-warnings-errors 'silent))

(setq custom-file (make-temp-file "emacs-custom-" nil ".el"))

;;;; Packages

(setq package-archives
      '(("gnu-devel" . "https://elpa.gnu.org/devel/")
        ("gnu" . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/")))

(setq package-pinned-packages '((org . "gnu-devel")))

(setq package-vc-register-as-project nil)
(setq package-review-policy nil)

(setq use-package-expand-minimally t
      use-package-enable-imenu-support t)

(setq mode-line-collapse-minor-modes t)

(require 'init-essentials)
(require 'init-ui)
(require 'init-completion)
(require 'init-vc)
(require 'init-org)
(require 'init-prog)
(require 'init-tramp)

(load (locate-user-emacs-file "custom-local.el") :no-error :no-message)

(provide 'init)
;;; init.el ends here

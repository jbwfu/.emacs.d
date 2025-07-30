;;; init-package.el --- Initialize package configurations -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Initialize package system

(setq package-vc-register-as-project nil
      package-install-upgrade-built-in t)

(setq use-package-always-ensure t
      use-package-always-defer t
      use-package-compute-statistics t
      use-package-expand-minimally t
      use-package-enable-imenu-support t)

(setq package-archives '(("gnu-devel" . "https://elpa.gnu.org/devel/")
                         ("melpa" . "https://melpa.org/packages/")
                         ("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")))

(unless (bound-and-true-p package--initialized)
  (package-initialize))

(use-package diminish :ensure t)

(provide 'init-package)

;;; init-package.el ends here

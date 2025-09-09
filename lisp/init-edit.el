;;; init-edit.el --- Initialize editing configurations  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;; Delete selection if you insert
(use-package delsel
  :ensure nil
  :hook (after-init . delete-selection-mode))

;; Unbind C-j from `electric-newline-and-maybe-indent'.
(use-package electric
  :ensure nil
  :bind
  (("C-j" . nil)))

;; Automatic parenthesis pairing
(use-package elec-pair
  :ensure nil
  :hook (after-init . electric-pair-mode))

;; Automatically reload files was modified by external program
(use-package autorevert
  :ensure nil
  :diminish
  :hook (after-init . global-auto-revert-mode))

;; Show line numbers
(use-package display-line-numbers
  :ensure nil
  :hook ((prog-mode dired-mode) . display-line-numbers-mode)
  :init (setq display-line-numbers-width-start 400))

;; Fill columns
(use-package display-fill-column-indicator
  :ensure nil
  :config
  (defun sny/fci-turn-on-advice (orig-fn &rest args)
    (unless (or (string= (buffer-name) " *Agenda Commands*")
                (eq major-mode 'org-agenda-mode))
      (apply orig-fn args)))
  (advice-add 'display-fill-column-indicator--turn-on :around #'sny/fci-turn-on-advice)
  :hook (after-init . global-display-fill-column-indicator-mode))

;; Edit multiple regions in the same way simultaneously
(use-package iedit
  :ensure t
  :bind ("C-;" . iedit-mode))

;; Increase selected region by semantic units
(use-package expand-region
  :ensure t
  :config (setq expand-region-smart-cursor t)
  :bind (("S-SPC" . er/expand-region)
         ;; An alternative binding, as "S-SPC" is often captured by system
         ;; services like Input Method Editors (IMEs) on Linux.
         ("C-=" . er/expand-region)))

;; Misc options
(use-package emacs
  :ensure nil
  :init
  (setq-default require-final-newline t)

  (setq-default indent-tabs-mode nil)
  (setq-default tab-width 4)

  (setq backward-delete-char-untabify-method 'hungry)
  (setq next-line-add-newlines nil))

(provide 'init-edit)

;;; init-edit.el ends here

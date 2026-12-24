;;; init-base.el --- Basic Emacs configurations -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(defcustom x/linux-super-key-name "<menu>"
  "Key to translate as the Super modifier on Linux/WSL, or nil to disable."
  :type '(choice (const :tag "Disabled" nil)
                 (string :tag "Key Name"))
  :group 'keyboard)

(defvar mac-option-modifier)
(defvar mac-command-modifier)
(defvar w32-apps-modifier)

(cond
 ((eq system-type 'darwin)
  (setq mac-option-modifier 'meta
        mac-command-modifier 'super))
 ((eq system-type 'windows-nt)
  (setq w32-apps-modifier 'super))
 ((eq system-type 'gnu/linux)
  (when x/linux-super-key-name
    (let ((super-key (kbd x/linux-super-key-name)))
      (keymap-global-unset x/linux-super-key-name)
      (define-key key-translation-map super-key 'event-apply-super-modifier)))))

(use-package emacs
  :ensure nil
  :hook (after-init . global-visual-wrap-prefix-mode)
  :init
  (setq elisp-fontify-semantically t)
  (setq use-short-answers t)
  (setq ring-bell-function #'ignore)
  (setq save-silently t)
  (setq disabled-command-function nil)
  (setq ad-redefinition-action 'accept)
  (setq make-backup-files nil)
  (setq auto-save-default nil)
  (setq create-lockfiles nil)
  (setq-default indent-tabs-mode nil)
  (setq tab-width 4)
  (setq require-final-newline t)
  (setq backward-delete-char-untabify-method 'hungry)
  (setq next-line-add-newlines nil)
  (setq sentence-end-double-space nil)
  (setq mark-even-if-inactive nil)
  (setq mouse-drag-copy-region nil)
  (setq select-enable-primary nil)
  (setq select-enable-clipboard t)
  (setq-default truncate-lines t)
  (setq auto-hscroll-mode 'current-line))

(use-package simple
  :ensure nil
  :init
  (setq column-number-mode nil)
  (setq line-number-mode nil)
  (setq size-indication-mode nil)
  (setq kill-do-not-save-duplicates t)
  (setq kill-ring-max 512)
  (setq kill-whole-line t)
  (setq save-interprogram-paste-before-kill t))

(use-package saveplace
  :ensure nil
  :init
  (save-place-mode 1))

(use-package recentf
  :ensure nil
  :hook (after-init . recentf-mode)
  :init
  (setq recentf-max-saved-items 100)
  (setq recentf-save-file-modes nil)
  (setq recentf-keep nil)
  (setq recentf-initialize-file-name-history nil)
  (setq recentf-show-file-shortcuts-flag nil))

(use-package savehist
  :ensure nil
  :hook (after-init . savehist-mode)
  :init
  (setq history-length 128)
  (setq history-delete-duplicates t)
  :config
  (setq savehist-save-minibuffer-history t))

;; Smooth scrolling
(use-package ultra-scroll
  :ensure t
  :hook after-init
  :init
  (setq scroll-conservatively 105)
  (setq scroll-margin 0))

(use-package delsel
  :ensure nil
  :hook (after-init . delete-selection-mode))

(use-package electric
  :ensure nil
  :init
  (keymap-global-unset "C-j"))

(use-package elec-pair
  :ensure nil
  :hook (after-init . electric-pair-mode))

(use-package autorevert
  :ensure nil
  :diminish
  :hook (after-init . global-auto-revert-mode))

(use-package display-line-numbers
  :ensure nil
  :hook ((prog-mode dired-mode) . display-line-numbers-mode)
  :init (setq display-line-numbers-width 4))

(use-package display-fill-column-indicator
  :ensure nil
  :hook ((prog-mode text-mode) . display-fill-column-indicator-mode))

(use-package iedit
  :ensure t
  :bind ("C-;" . iedit-mode))

(use-package expreg
  :ensure t
  :bind (("S-SPC" . expreg-expand)
         ("C-=" . expreg-expand)
         ("C--" . expreg-contract)))

(provide 'init-essentials)
;;; init-essentials.el ends here

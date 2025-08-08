;;; init-base.el --- Basic Emacs configurations -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;; system

(defcustom sny/linux-super-key-name "<menu>"
  "Specifies a key to act as the Super modifier in Emacs.

This is mainly useful for graphical Emacs running under WSL
(Windows Subsystem for Linux), where the native Windows/Super
key is often not passed through to applications.

A common solution is to map the physical \"Menu\" key for this
purpose. To do so, set this variable to the string '<menu>'."
  :type '(choice (const :tag "Disabled" nil)
                 (string :tag "Key Name"))
  :group 'Keyboard)

(cond
 ((eq system-type 'darwin)
  (setq mac-option-modifier 'meta)
  (setq mac-command-modifier 'super))
 ((eq system-type 'windows-nt)
  (setq w32-apps-modifier 'super))
 ((eq system-type 'gnu/linux)
  (let ((super-key (kbd sny/linux-super-key-name)))
    (global-set-key super-key nil)
    (define-key key-translation-map super-key 'event-apply-super-modifier))))

;; Save place
(use-package saveplace
  :hook (after-init . save-place-mode))

(use-package recentf
  :hook (after-init . recentf-mode)
  :config
  (setq recentf-max-saved-items 100)
  (setq recentf-save-file-modes nil)
  (setq recentf-keep nil)
  (setq recentf-auto-cleanup nil)
  (setq recentf-initialize-file-name-history nil)
  (setq recentf-show-file-shortcuts-flag nil))

(use-package savehist
  :init
  (setq history-length 128)
  (setq history-delete-duplicates t)
  :hook (after-init . savehist-mode)
  :config
  (setq savehist-save-minibuffer-history t))

(use-package emacs
  :ensure nil
  :init
  (setq use-short-answers t)
  (setq mark-even-if-inactive nil)
  (setq ring-bell-function 'ignore)

  ;; Do not create backup files (~), auto-save files (#), or lock files (.#).
  (setq make-backup-files nil
        auto-save-default nil
        create-lockfiles nil)

  ;; advice.el
  (setq ad-redefinition-action 'accept)

  ;; When saving, do it silently without prompting.
  (setq save-silently t)

  ;; enable all commands
  (setq disabled-command-function nil)

  ;; Disable auto copyings
  (setq mouse-drag-copy-region nil)
  (setq select-enable-primary nil
        select-enable-clipboard t)

  ;; paragraphs.el
  (setq sentence-end-double-space nil)

  ;; Long lines
  (setq-default truncate-lines t)
  (setq auto-hscroll-mode 'current-line)
  (global-visual-wrap-prefix-mode 1))

(use-package sample
  :ensure nil
  :init
  ;; Hide line/column/filesize in mode-line
  (setq column-number-mode nil
        line-number-mode nil
        size-indication-mode nil)

  (setq kill-do-not-save-duplicates t
        kill-ring-max 512
        kill-whole-line t
        save-interprogram-paste-before-kill t))

;; Smooth scrolling
(use-package ultra-scroll
  :hook after-init
  :init
  (setq scroll-conservatively 105
        scroll-margin 0))

(provide 'init-base)

;;; init-base.el ends here

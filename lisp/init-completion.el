;;; init-completion.el --- Modern completion system  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;; Optionally use the `orderless' completion style.
(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion))))
  (orderless-component-separator #'orderless-escapable-split-on-space))

;; VERTical Interactive COmpletion
(use-package vertico
  :ensure t
  :hook ((after-init . vertico-mode)
         (rfn-eshadow-update-overlay . vertico-directory-tidy))
  :bind (:map vertico-map
              ("<escape>" . keyboard-escape-quit)
              ("<return>" . vertico-directory-enter)
              ("<backspace>" . vertico-directory-delete-char)
              ("<M-backspace>" . vertico-directory-delete-word))
  :config
  (setq vertico-count 15
        vertico-resize t
        vertico-scroll-margin 4
        vertico-cycle t)
  (setq vertico-count-format '("[%s] " . "%s/%s")))

;;; Rich annotations for minibuffer
(use-package marginalia
  :ensure t
  :hook after-init
  :config
  (setq marginalia-field-width 60)
  (setq marginalia-separator " "))

;;; Consult is useful previewing current content in buffer
(use-package consult
  :ensure t
  :bind (;; Use remap
         ([remap yank-pop]  . consult-yank-pop)      ; "M-y"
         ([remap goto-line] . consult-goto-line)     ; "M-g g" "M-g M-g"
         ([remap imenu]     . consult-imenu-multi)   ; "M-g i"
         ([remap isearch-forward]  . consult-line)   ; "C-s"
         ([remap switch-to-buffer] . consult-buffer) ; "C-x b"

         ("M-s" . consult-ripgrep)
         ("M-i" . consult-info))
  :init
  (setq register-preview-delay 0.5
        register-preview-function #'consult-register-format)

  (with-eval-after-load 'xref
    (setq xref-show-xrefs-function #'consult-xref
          xref-show-definitions-function #'consult-xref))

  :config
  (setq completion-in-region-function #'consult-completion-in-region)
  (setq consult-async-min-input 3
        consult-async-input-debounce 0.50
        consult-async-input-throttle 0.75)

  (consult-customize
   consult-line consult-line-multi :preview-key 'any
   consult-buffer consult-recent-file consult-theme :preview-key '(:debounce 0.5 any)
   consult-goto-line :preview-key '(:debounce 0.5 any)
   consult-ripgrep consult-git-grep consult-grep
   :initial ((lambda ()
               (if (region-active-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'symbol t))))
   :preview-key '(:debounce 0.5 any))


  ;; Use `consult-ripgrep' instead of `project-find-regexp' in `project'
  (with-eval-after-load 'project
    (keymap-substitute project-prefix-map #'project-find-regexp #'consult-ripgrep)
    (cl-nsubstitute-if '(consult-ripgrep "Find regexp")
                       (pcase-lambda (`(,cmd _))
                         (eq cmd #'project-find-regexp))
                       project-switch-commands))

  (setq consult-narrow-key "<")
  (consult-customize consult-buffer :prompt "Buffer → "))

(use-package emacs
  :ensure nil
  :init
  ;; TAB cycle if there are only few candidates
  (setq completion-cycle-threshold nil) ; Always show candidates in menu

  ;; Do not use the TAB key for `completion-at-point'.
  (setq tab-always-indent 'complete)
  (setq tab-first-completion nil)

  ;; Emacs 30: `cape-dict' is used instead.
  ;; NOTE: `setopt' is necessary.
  (setopt text-mode-ispell-word-completion nil)

  ;;  Hide commands in M-x which do not apply to the current mode.
  (setq read-extended-command-predicate #'command-completion-default-include-p))

(use-package minibuffer
  :ensure nil
  :init
  ;; Sort candidates by `minibuffer-sort-by-history'
  (setq completions-sort 'historical
        completion-auto-help nil
        completion-show-help nil
        completion-show-inline-help nil)

  ;; Ignore cases for completions
  (setq-default completion-ignore-case t)
  (setq read-file-name-completion-ignore-case t
        read-buffer-completion-ignore-case t)

  (setq minibuffer-default-prompt-format " [%s]"
        minibuffer-completion-auto-choose t
        minibuffer-visible-completions nil)

  ;; Support opening new minibuffers from inside existing minibuffers
  (setq enable-recursive-minibuffers t)
  (setq read-minibuffer-restore-windows nil))

(provide 'init-completion)

;;; init-completion.el ends here

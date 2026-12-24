;;; init-completion.el --- Modern completion system  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(eval-when-compile
  (require 'savehist nil t)
  (require 'cape nil t)
  (require 'corfu nil t)
  (require 'corfu-auto nil t)
  (require 'corfu-popupinfo nil t)
  (require 'consult nil t))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion))))
  (orderless-component-separator #'orderless-escapable-split))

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

(use-package marginalia
  :ensure t
  :hook after-init
  :config
  (setq marginalia-field-width 60)
  (setq marginalia-separator " "))

(use-package consult
  :ensure t
  :bind (;; Use remap
         ([remap yank-pop]  . consult-yank-pop)    ; "M-y"
         ([remap goto-line] . consult-goto-line)   ; "M-g g" "M-g M-g"
         ([remap imenu]     . consult-imenu-multi) ; "M-g i"
         ([remap isearch-forward]  . consult-line) ; "C-s"
         ([remap switch-to-buffer] . consult-buffer) ; "C-x b"
         ("M-s r" . consult-ripgrep)
         ("M-i" . consult-info))
  :init
  (setq register-preview-delay 0.5
        register-preview-function #'consult-register-format)
  :config
  (setq completion-in-region-function #'consult-completion-in-region)
  (setq consult-async-min-input 3
        consult-async-input-debounce 0.50
        consult-async-input-throttle 0.75)
  (setq consult-narrow-key "<")

  (consult-customize
   consult-line consult-line-multi :preview-key 'any
   consult-buffer consult-recent-file consult-theme :preview-key '(:debounce 0.5 any)
   consult-goto-line :preview-key '(:debounce 0.5 any)
   consult-ripgrep consult-git-grep consult-grep
   :initial (if (region-active-p)
                (buffer-substring-no-properties (region-beginning) (region-end))
              (thing-at-point 'symbol t))
   :preview-key '(:debounce 0.5 any))
  (consult-customize consult-buffer :prompt "Buffer → ")
  (with-eval-after-load 'project
    (keymap-substitute project-prefix-map #'project-find-regexp #'consult-ripgrep)
    (cl-nsubstitute-if '(consult-ripgrep "Find regexp")
                       (pcase-lambda (`(,cmd _))
                         (eq cmd #'project-find-regexp))
                       project-switch-commands)))

(use-package emacs
  :ensure nil
  :init
  (setq completion-cycle-threshold nil)
  (setq tab-always-indent 'complete)
  (setq tab-first-completion nil)
  (setq read-extended-command-predicate #'command-completion-default-include-p)
  (setopt text-mode-ispell-word-completion nil))

(use-package minibuffer
  :ensure nil
  :init
  (setq-default completion-ignore-case t)
  (setq completions-sort 'historical)
  (setq completion-auto-help nil)
  (setq completion-show-help nil)
  (setq completion-show-inline-help nil)
  (setq read-file-name-completion-ignore-case t)
  (setq read-buffer-completion-ignore-case t)
  (setq minibuffer-default-prompt-format " [%s]")
  (setq minibuffer-completion-auto-choose t)
  (setq minibuffer-visible-completions nil)
  (setq enable-recursive-minibuffers t)
  (setq read-minibuffer-restore-windows nil))

;; (defvar completion-in-region--data)

(use-package cape
  :ensure t
  :bind ("C-c p" . cape-prefix-map)
  :init
  (setq cape-dict-case-fold t
        cape-dict-case-replace t
        cape-dict-limit 40)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block)
  (add-hook 'completion-at-point-functions #'cape-keyword)
  (advice-add 'pcomplete-completions-at-point :around #'cape-wrap-nonexclusive))

(use-package corfu
  :ensure t
  :hook ((after-init . global-corfu-mode)
         (corfu-mode . corfu-history-mode)
         (prog-mode . corfu-popupinfo-mode))
  :bind (:map corfu-map
              ("<escape>" . corfu-quit)
              ("<tab>"    . corfu-insert)
              ("C-i" . corfu-insert-separator))
  :config
  (setq corfu-auto t)
  (setq corfu-auto-delay 0.15)
  (setq corfu-auto-prefix 2)
  (setq corfu-count 8)
  (setq corfu-scroll-margin 4)
  (setq corfu-min-width 20)
  (setq corfu-max-width 60)
  (setq corfu-cycle t)
  (setq corfu-preselect 'directory)
  (setq corfu-popupinfo-delay '(0.5 . 0.25))
  (setq corfu-popupinfo-hide nil)
  (setq corfu-popupinfo-max-width 80)
  (setq corfu-popupinfo-min-width 20)
  (with-eval-after-load 'savehist
    (add-to-list 'savehist-additional-variables 'corfu-history)))

(use-package x-elisp-completion
  :ensure nil
  :hook (emacs-lisp-mode . x-elisp-completion-mode))

(provide 'init-completion)
;;; init-completion.el ends here

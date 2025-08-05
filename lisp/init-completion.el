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
  (setq consult-async-min-input 3
        consult-async-input-debounce 0.50
        consult-async-input-throttle 0.75)

  (consult-customize
   consult-buffer consult-recent-file consult-theme :preview-key '(:debounce 0.5 any)
   consult-goto-line :preview-key '(:debounce 0.5 any))

  (setq consult-narrow-key "<")
  (consult-customize consult-buffer :prompt "Buffer → "))

(provide 'init-completion)

;;; init-completion.el ends here

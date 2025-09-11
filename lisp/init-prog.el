;;; init-prog.el --- Initialize programming configurations. -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

;; Tree-sitter support
(use-package treesit
  :ensure nil
  :defer t
  :config
  ;; Note: The value of `treesit-auto-install-grammar` being 'ask will
  ;; conflict with `treesit-auto-install`. The `treesit` installation
  ;; prompt is always prioritized over `treesit-auto`.
  (setq treesit-auto-install-grammar 'always))

(use-package treesit-auto
  :ensure t
  :hook (prog-mode . global-treesit-auto-mode)
  :config
  (setopt treesit-auto-install t)
  (treesit-auto-add-to-auto-mode-alist 'all))

;; Setup `eglot'
(use-package eglot
  :ensure t
  :hook ((prog-mode . (lambda ()
                        (unless (derived-mode-p
                                 'emacs-lisp-mode 'lisp-mode)
                          (eglot-ensure)))))
  :bind (:map eglot-mode-map
              ("<f2>" . eglot-rename)))

;; Show function arglist or variable docstring
(use-package eldoc
  :ensure nil
  :diminish)

(use-package eldoc-box
  :ensure t
  :custom
  (eldoc-box-lighter nil)
  (eldoc-box-only-multi-line t)
  (eldoc-box-clear-with-C-g t)
  :hook ((eglot-managed-mode . eldoc-box-hover-at-point-mode))
  :config
  ;; Prettify `eldoc-box' frame
  (custom-set-faces
   '(eldoc-box-border ((t (:inherit posframe-border :background unspecified))))
   '(eldoc-box-body ((t (:inherit tooltip)))))

  (setf (alist-get 'left-fringe eldoc-box-frame-parameters) 8
        (alist-get 'right-fringe eldoc-box-frame-parameters) 8)

  (defun sny/eldoc-box-inhibit-if-region-active (orig-fn &rest args)
    (let ((eldoc-box--inhibit-childframe (or eldoc-box--inhibit-childframe
                                             (region-active-p))))
      (apply orig-fn args)))
  (advice-add 'eldoc-box--eldoc-message-function :around #'sny/eldoc-box-inhibit-if-region-active))

;; Cross-referencing commands
(use-package xref
  :bind ("M-/" . xref-find-references)
  :init
  (with-eval-after-load 'consult
    (setq xref-show-xrefs-function #'consult-xref
          xref-show-definitions-function #'consult-xref))

  (when (executable-find "rg")
    (setq xref-search-program 'ripgrep)))

;;; format buffer
(defun sny/format-buffer ()
  "Format the current buffer based on its major-mode."
  (interactive)
  (cond
   ((and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (save-excursion
      (when (eglot-server-capable :codeActionProvider)
        (condition-case nil
            (call-interactively 'eglot-code-action-organize-imports)
          (error nil)))
      (if (eglot-server-capable :documentFormattingProvider)
          (eglot-format-buffer)
        (delete-trailing-whitespace))))
   ((derived-mode-p 'go-ts-mode 'go-mode)
    (save-excursion
      (gofmt)))
   ((derived-mode-p 'emacs-lisp-mode)
    (save-excursion
      (untabify (point-min) (point-max))
      (indent-region (point-min) (point-max))
      (goto-char (point-min))
      (while (comment-search-forward (point-max) t)
        (comment-indent))
      (delete-trailing-whitespace)))
   (t
    (save-excursion
      (indent-region (point-min) (point-max))
      (delete-trailing-whitespace)))))

(define-minor-mode sny-format-on-save-mode
  "Minor mode to automatically format the buffer before saving."
  :init-value nil
  ;; :lighter " FmtSave"
  (if sny-format-on-save-mode
      (add-hook 'before-save-hook #'sny/format-buffer nil t)
    (remove-hook 'before-save-hook #'sny/format-buffer t)))

(add-hook 'prog-mode-hook #'sny-format-on-save-mode)

(provide 'init-prog)

;;; init-prog.el ends here

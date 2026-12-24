;;; x-format.el --- Format-on-save helper -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(declare-function eglot-managed-p "eglot")
(declare-function eglot-server-capable "eglot")
(declare-function eglot-code-action-organize-imports "eglot")
(declare-function eglot-format-buffer "eglot")

;;;###autoload
(defun x/format-buffer ()
  "Format the current buffer based on its major mode."
  (interactive)
  (cond
   ((and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (save-excursion
      (when (eglot-server-capable :codeActionProvider)
        (ignore-errors (call-interactively #'eglot-code-action-organize-imports)))
      (when (eglot-server-capable :documentFormattingProvider)
        (eglot-format-buffer))))
   ((derived-mode-p 'emacs-lisp-mode)
    (save-excursion
      (untabify (point-min) (point-max))
      (indent-region (point-min) (point-max))
      (goto-char (point-min))
      (while (comment-search-forward (point-max) t)
        (comment-indent))
      (delete-trailing-whitespace)))))

;;;###autoload
(define-minor-mode x-format-on-save-mode
  "Minor mode to automatically format the buffer before saving."
  :lighter nil
  (if x-format-on-save-mode
      (add-hook 'before-save-hook #'x/format-buffer nil t)
    (remove-hook 'before-save-hook #'x/format-buffer t)))

(provide 'x-format)
;;; x-format.el ends here

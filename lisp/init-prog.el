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

(provide 'init-prog)

;;; init-prog.el ends here

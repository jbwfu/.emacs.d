;;; init-git.el --- Version control systems -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package magit
  :ensure t
  :defer t
  :config
  (setq magit-diff-refine-hunk t)

  ;; (setq magit-section-initial-visibility-alist '((stashes . hide)
  ;;                                                (unstaged . show)
  ;;                                                (staged . hide)
  ;;                                                (hunk . hide)))

  ;; TODO: Further restrict commit message style.
  (setq git-commit-style-convention-checks '(non-empty-second-line
                                             overlong-summary-line))
  :bind ("C-x g" . magit-status))

(provide 'init-git)

;;; init-git.el ends here

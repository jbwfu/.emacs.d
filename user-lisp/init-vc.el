;;; init-vc.el --- Version control systems -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package magit
  :ensure t
  :defer t
  :bind ("C-x g" . magit-status)
  :config
  (setq magit-diff-refine-hunk t)

  ;; (setq magit-section-initial-visibility-alist '((stashes . hide)
  ;;                                                (unstaged . show)
  ;;                                                (staged . hide)
  ;;                                                (hunk . hide)))

  ;; TODO: Further restrict commit message style.
  (setq git-commit-style-convention-checks '(non-empty-second-line
                                             overlong-summary-line)))

(provide 'init-vc)
;;; init-vc.el ends here

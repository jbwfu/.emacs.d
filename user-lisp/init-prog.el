;;; init-prog.el --- Programming configuration -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(declare-function consult-xref "consult")
(declare-function refactor-rename "eglot")

(use-package treesit
  :ensure nil
  :demand t
  :config
  (setopt treesit-enabled-modes t)
  (setopt treesit-auto-install-grammar 'ask))

(use-package eglot
  :ensure t
  ;; :hook ((prog-mode . (lambda ()
  ;;                       (unless (derived-mode-p
  ;;                                'emacs-lisp-mode 'lisp-mode)
  ;;                         (eglot-ensure)))))
  :hook ((go-ts-mode python-ts-mode typescript-ts-mode tsx-ts-mode js-ts-mode)
         . eglot-ensure)
  :bind (:map eglot-mode-map
              ("<f2>" . refactor-rename))
  :config
  (add-to-list 'eglot-server-programs
               '((js-mode js-ts-mode tsx-ts-mode typescript-ts-mode)
                 . ("tsc" "--lsp" "--stdio"))))

(use-package eldoc
  :ensure nil
  :defer t
  :diminish)

(use-package eldoc-box
  :ensure t
  :hook (eglot-managed-mode . eldoc-box-hover-mode)
  :custom
  (eldoc-box-lighter nil)
  (eldoc-box-only-multi-line t)
  (eldoc-box-clear-with-C-g t)
  :config
  (setf (alist-get 'left-fringe eldoc-box-frame-parameters) 8
        (alist-get 'right-fringe eldoc-box-frame-parameters) 8))

(use-package xref
  :ensure nil
  :bind ("M-/" . xref-find-references)
  :init
  (with-eval-after-load 'consult
    (setq xref-show-xrefs-function #'consult-xref
          xref-show-definitions-function #'consult-xref))
  (when (executable-find "rg")
    (setq xref-search-program 'ripgrep)))

(use-package x-format
  :ensure nil
  :hook (prog-mode . x-format-on-save-mode))

(use-package docker
  :ensure t
  :defer t
  :custom
  (docker-command "podman")
  (docker-compose-command "podman compose")
  (docker-container-tramp-method "podman")
  (docker-inspect-view-mode 'json-ts-mode))

(use-package go-ts-mode
  :ensure nil
  :defer t
  :hook (go-ts-mode . (lambda () (setq-local tab-width 4)))
  :config
  (setopt go-ts-indent-offset 4))

(use-package kdl-mode
  :ensure t
  :mode "\\.kdl\\'")

(use-package mise
  :ensure t
  :hook (after-init . global-mise-mode))

(use-package wakatime-mode
  :ensure t
  :hook (prog-mode . wakatime-mode))

(with-eval-after-load 'eglot
  (setq-default eglot-workspace-configuration
                (plist-put (default-value 'eglot-workspace-configuration)
                           :gopls '(:staticcheck t :usePlaceholders t))))

(provide 'init-prog)
;;; init-prog.el ends here

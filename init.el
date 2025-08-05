;;; init.el --- Load the full configuration -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Load `custom-file'
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

(push (expand-file-name "lisp" user-emacs-directory) load-path)

(require 'init-package)
(require 'init-base)
(require 'init-git)
(require 'init-ui)
(require 'init-edit)
(require 'init-completion)

(provide 'init)
;;; init.el ends here

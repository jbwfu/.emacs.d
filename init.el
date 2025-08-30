;;; init.el --- Load the full configuration -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;; Drop user customizations into a temporary file
(setq custom-file (make-temp-file "emacs-custom-" nil ".el"))

(push (expand-file-name "lisp" user-emacs-directory) load-path)

(require 'init-package)

;; Load user-specific packages
(load (locate-user-emacs-file "custom-pre.el") :no-error :no-message)

(require 'init-base)
(require 'init-git)
(require 'init-ui)
(require 'init-edit)
(require 'init-completion)

(require 'init-org)

(require 'init-prog)
(require 'init-go)

(require 'init-containerd)

;; Load final user settings and overrides
(load (locate-user-emacs-file "custom-post.el") :no-error :no-message)

(provide 'init)

;;; init.el ends here

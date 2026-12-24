;;; init-tramp.el --- TRAMP remote access configuration -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(eval-when-compile
  (require 'tramp nil t)
  (require 'magit nil t))

(use-package tramp
  :ensure nil
  :defer t
  :config
  (setq tramp-default-method "scp")
  (setq tramp-use-scp-direct-remote-copying t)
  (setq remote-file-name-inhibit-locks t)
  (setq remote-file-name-inhibit-auto-save t)
  (setq remote-file-name-inhibit-auto-save-visited t)
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

;; Direct async processes for SSH/SCP
(connection-local-set-profile-variables
 'remote-direct-async-process
 '((tramp-direct-async-process . t)))
(connection-local-set-profiles
 '(:application tramp :protocol "ssh")
 'remote-direct-async-process)
(connection-local-set-profiles
 '(:application tramp :protocol "scp")
 'remote-direct-async-process)

;; Force simple bash shell on remote hosts
(connection-local-set-profile-variables
 'tramp-connection-local-default-shell-profile
 '((shell-file-name . "/bin/bash")
   (shell-command-switch . "-c")))

(use-package tramp-hlo
  :ensure t
  :after tramp
  :config
  (tramp-hlo-setup))

(defun x/magit-remote-optimize ()
  "Disable expensive Magit defaults in remote repositories."
  (when (file-remote-p default-directory)
    (setq-local magit-refresh-status-buffer nil)
    (setq-local magit-diff-highlight-indentation nil)))

(with-eval-after-load 'magit
  (add-hook 'magit-mode-hook #'x/magit-remote-optimize))

(provide 'init-tramp)
;;; init-tramp.el ends here

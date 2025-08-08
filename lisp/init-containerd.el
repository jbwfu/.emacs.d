;;; init-containerd.el --- Container management -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package docker
  :ensure t
  :defer t
  :config
  (setq docker-inspect-view-mode 'json-ts-mode))

(provide 'init-containerd)

;;; init-containerd.el ends here

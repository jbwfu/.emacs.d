;;; init-edit.el --- Custom functions  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(require 'cl-lib)
(require 'dired-aux)

(defun sny/rename--validate-directory-name (new-basename)
  "Validate inputs for directory rename.
On success, return a cons cell (OLD-DIR . NEW-DIR). On failure, signal an error."
  (let* ((current-file (buffer-file-name))
         (_ (unless current-file (error "Buffer is not visiting a file")))
         (old-dir (file-name-directory current-file))
         (old-dir-entity (directory-file-name old-dir))
         (parent-dir (file-name-directory old-dir-entity))
         (new-dir (expand-file-name new-basename parent-dir)))
    (cond
     ((string-empty-p new-basename)
      (error "New directory name cannot be empty"))
     ((string-match-p "[/\\]" new-basename)
      (error "New name cannot contain slashes ('/' or '\\'). Enter a name, not a path"))
     ((file-exists-p new-dir)
      (error "Cannot rename: target '%s' already exists" new-dir))
     (t
      (cons old-dir new-dir)))))

(defun sny/rename-current-file-directory (new-basename no-confirm)
  "Rename the directory containing the current buffer's file."
  (interactive "sRename current directory to: \nP")
  (let* ((pair (sny/rename--validate-directory-name new-basename))
         (old-dir (car pair))
         (new-dir (cadr pair)))

    (if pair
        (if (or no-confirm
                (y-or-n-p (format "Rename '%s' to '%s'?"
                                  (file-name-as-directory old-dir)
                                  (file-name-as-directory new-dir))))
            (progn
              (dired-rename-file old-dir new-dir t)
              (message "Successfully renamed directory to '%s'" (file-name-as-directory new-dir))))
      (message "Directory rename aborted."))))


(defun sny/reload--initialize-modes-backend (major-mode &rest minor-modes)
  "The core logic for re-initializing modes. Not for direct interactive use.
This function re-initializes MAJOR-MODE and any number of
minor modes specified in the MINOR-MODES list."
  (fundamental-mode)
  (funcall major-mode)

  (when minor-modes
    (dolist (mode minor-modes)
      (unless (symbol-value mode)
      (funcall mode 1))))

  (message "Re-initialized: %s %s"
           major-mode
           (if minor-modes
               (format "(and %s)" minor-modes)
             "")))


(defun sny/eglot-shutdown-all-servers-for-current-project (&optional preserve-buffers)
  "Shut down ALL Eglot servers associated with the current buffer's project."
  (interactive "P")
  (if-let* ((current-server (eglot-current-server))
            (project (eglot--project current-server))
            (project-servers (gethash project eglot--servers-by-project)))
      (progn
        (message "Project '%s': Shutting down %d server(s)..."
                 (project-name project)
                 (length project-servers))
        (dolist (server project-servers)
          (with-demoted-errors "[eglot] project shutdown error: %s"
            (eglot-shutdown server nil nil preserve-buffers)))
        (message "Project '%s': All %d server(s) are shut down."
                 (project-name project)
                 (length project-servers)))
    (message "No active Eglot project found for the current buffer.")))

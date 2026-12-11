;;; config.el -*- lexical-binding: t; -*-

(require 'cl-lib)

;; EasySession owns the active saved environment. Built-in tab-bar tabs are
;; restored per session, so no other session's tabs are displayed.
(setq doom-theme 'doom-one
      tab-bar-show t
      tab-bar-tab-hints nil
      tab-bar-new-tab-choice "*scratch*"
      tab-bar-new-button-show nil
      tab-bar-close-button-show nil)
(tab-bar-mode 1)

(defvar ec-last-easysession-name nil)

(defun ec-easysession-remember-name ()
  "Remember the active session across EasySession's shutdown cleanup."
  (setq ec-last-easysession-name easysession--current-session-name))

(defun ec-easysession-start-empty ()
  "Start a new session with one empty tab and no frame destruction."
  (tab-bar-close-other-tabs)
  (tab-bar-new-tab)
  ;; The newly created tab is selected; close the old tab at position one.
  (tab-bar-close-tab 1 1)
  (delete-other-windows)
  (switch-to-buffer (get-buffer-create "*scratch*"))
  (tab-bar-rename-tab "*scratch*"))

(use-package! easysession
  :demand t
  :init
  (require 'savehist)
  (add-to-list 'savehist-additional-variables 'ec-last-easysession-name)
  (savehist-mode 1)
  :config
  (setq easysession-directory (expand-file-name "runtime/easysession"
                                                (file-name-directory (directory-file-name doom-user-dir)))
        easysession-save-interval (* 5 60)
        easysession-switch-to-save-session t
        easysession-switch-to-exclude-current nil
        easysession-setup-load-session t
        easysession-mode-line-misc-info nil
        easysession-save-mode-lighter nil
        easysession-refresh-tab-bar t)
  (when ec-last-easysession-name
    (setq easysession--current-session-name ec-last-easysession-name))
  (add-hook 'easysession-after-load-hook #'ec-easysession-remember-name)
  (require 'easysession-magit)
  (easysession-magit-mode 1)
  (require 'easysession-scratch)
  (easysession-scratch-mode 1)
  (add-hook 'easysession-new-session-hook #'ec-easysession-start-empty)
  (easysession-setup))

(defconst ec-jump-ignored-buffer-names
  '("*which-key*" "*Messages*" "*Warnings*" "*Help*" "*Backtrace*"))

(defun ec--jump-buffer-name-p (name)
  "Return non-nil when NAME is a useful user-pane buffer name."
  (and name
       (not (string-prefix-p " " name))
       (not (member name ec-jump-ignored-buffer-names))))

(defun ec--live-window-targets (tab-name)
  "Build jump targets for the currently visible windows in TAB-NAME."
  (let ((index 0)
        (targets '()))
    (dolist (window (window-list nil 'no-mini))
      (let ((buffer-name (buffer-name (window-buffer window))))
        (when (ec--jump-buffer-name-p buffer-name)
          (push (list (format "Window  %s / %s" tab-name buffer-name)
                      'session-window
                      (list tab-name index buffer-name))
                targets))
        (setq index (1+ index))))
    (nreverse targets)))

(defun ec--saved-window-targets (tab)
  "Build jump targets for the saved window configuration of TAB."
  (let ((tab-name (or (alist-get 'name (cdr tab)) "(unnamed)"))
        (wc (alist-get 'wc (cdr tab)))
        (ws (alist-get 'ws (cdr tab))))
    (if (window-configuration-p wc)
        (save-window-excursion
          (let ((inhibit-redisplay t)
                (buffer-list-update-hook nil)
                (window-buffer-change-functions nil)
                (window-configuration-change-hook nil)
                (window-state-change-functions nil)
                (window-size-change-functions nil)
                (window-selection-change-functions nil)
                (window-state-change-hook nil))
            (set-window-configuration wc nil t)
            (ec--live-window-targets tab-name)))
      (when ws
        (let ((index 0)
              (targets '()))
          (dolist (buffer-name (window-state-buffers ws))
            (when (ec--jump-buffer-name-p buffer-name)
              (push (list (format "Window  %s / %s" tab-name buffer-name)
                          'session-window
                          (list tab-name index buffer-name))
                    targets))
            (setq index (1+ index)))
          (nreverse targets))))))

(defun ec--jump-to-session-window (target)
  "Switch to TARGET's tab and focus its recorded buffer/window."
  (pcase-let ((`(,tab-name ,index ,buffer-name) target))
    (tab-bar-switch-to-tab tab-name)
    (let* ((windows (window-list nil 'no-mini))
           (window (or (cl-find buffer-name windows
                                :key (lambda (w) (buffer-name (window-buffer w)))
                                :test #'equal)
                       (nth index windows)
                       (selected-window))))
      (select-window window))))

(defun ec-jump-to-tab ()
  "Jump to any window in the current session or restore another session's active window."
  (interactive)
  (let ((current (easysession-get-session-name))
        (candidates '()))
    (dolist (tab (tab-bar-tabs))
      (let ((tab-name (or (alist-get 'name (cdr tab)) "(unnamed)")))
        (if (eq (car tab) 'current-tab)
            (setq candidates (append (ec--live-window-targets tab-name) candidates))
          (setq candidates (append (ec--saved-window-targets tab) candidates)))))
    (dolist (tab (tab-bar-tabs))
      (let ((name (alist-get 'name (cdr tab))))
        (when name
          (push (list (format "Tab     %s" name) 'tab name) candidates))))
    (dolist (name (easysession--get-all-names))
      (unless (equal name current)
        (push (list (format "Session %s" name) 'session name) candidates)))
    (let* ((choice (completing-read "Jump to tab or session: "
                                    (mapcar #'car candidates) nil t))
           (target (assoc choice candidates)))
      (when target
        (pcase (nth 1 target)
          ('session-window (ec--jump-to-session-window (nth 2 target)))
          ('tab (tab-bar-switch-to-tab (nth 2 target)))
          ('session
           (easysession-switch-to (nth 2 target))))))))

;; Local tab commands use the natural tab prefix. Session switching and
;; cross-session jumping are separate actions.
(map! :leader "TAB" nil
      :leader "W" nil)
(map! :leader
      (:prefix ("TAB" . "tabs")
       :desc "New tab" "n" #'tab-new
       :desc "Close tab" "x" #'tab-close
       :desc "Close other tabs" "X" #'tab-close-other
       :desc "Next tab" "l" #'tab-next
       :desc "Previous tab" "h" #'tab-previous
       :desc "Rename tab" "r" #'tab-rename
       :desc "Switch tab by name" "t" #'tab-switch
       :desc "Duplicate tab" "d" #'tab-duplicate
       :desc "Undo closed tab" "u" #'tab-undo
       :desc "Move tab" "m" #'tab-move
       :desc "Switch session" "s" nil
       :desc "Switch session" "TAB" #'easysession-switch-to)
      :desc "Jump to tab or session" "j" #'ec-jump-to-tab)

(defvar-local ec-markdown-raw-point nil)
(defvar-local ec-markdown-raw-window-start nil)

(defun ec--markdown-enter-preview ()
  "Render the current Markdown buffer and select its preview in this window."
  (unless (derived-mode-p 'markdown-mode)
    (user-error "Markdown preview is only available in Markdown buffers"))
  (unless buffer-file-name
    (user-error "Save the Markdown file before previewing it"))
  (setq ec-markdown-raw-point (point)
        ec-markdown-raw-window-start (window-start))
  (let ((source (current-buffer)))
    (save-window-excursion
      (markdown-live-preview-mode 1))
    (let ((preview (with-current-buffer source markdown-live-preview-buffer)))
      (if (buffer-live-p preview)
        (switch-to-buffer preview)
      (user-error "Could not render the Markdown preview")))))

(defun ec-markdown-toggle-preview ()
  "Toggle between raw Markdown and its rendered preview in the same window."
  (interactive)
  (if (bound-and-true-p markdown-live-preview-source-buffer)
      (let ((source markdown-live-preview-source-buffer))
        (with-current-buffer source
          (let ((raw-point ec-markdown-raw-point)
                (raw-start ec-markdown-raw-window-start))
            (markdown-live-preview-mode -1)
            (switch-to-buffer source)
            (when raw-point (goto-char raw-point))
            (when raw-start (set-window-start (selected-window) raw-start)))))
    (if (and (bound-and-true-p markdown-live-preview-mode)
             (buffer-live-p markdown-live-preview-buffer))
        (switch-to-buffer markdown-live-preview-buffer)
      (ec--markdown-enter-preview))))

(after! markdown-mode
  (setq markdown-command
        (expand-file-name "bin/markdown-render"
                          (file-name-directory (directory-file-name doom-user-dir))))
  (map! :map markdown-mode-map
        :localleader "m" #'ec-markdown-toggle-preview))

(after! eww
  (map! :map eww-mode-map
        :localleader "m" #'ec-markdown-toggle-preview))

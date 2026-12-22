;;; init.el --- User Emacs configuration -*- lexical-binding: t -*-

;; Bootstrap straight.el
(defvar bootstrap-version)
(let ((bootstrap-file (expand-file-name "straight/repos/straight.el/bootstrap.el" (or (bound-and-true-p straight-base-dir) user-emacs-directory)))
	  (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
	(with-current-buffer (url-retrieve-synchronously "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el" 'silent 'inhibit-cookies)
	  (goto-char (point-max))
	  (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

;; Tell straight.el to use Emacs's built-in packages instead of cloning them
;; (including when pulled in as transitive dependencies).
(setq straight-built-in-pseudo-packages
      (append straight-built-in-pseudo-packages
              '(use-package bind-key which-key
                project icomplete org completion-preview
                eglot xref eldoc flymake jsonrpc
                external-completion seq)))

(require 'use-package)

(use-package emacs
  :straight (:type built-in)
  :config
  (setopt mode-line-collapse-minor-modes t)
  (setq-default truncate-lines t)
  (setq eldoc-echo-area-use-multiline-p nil)
  (pixel-scroll-precision-mode t))

(use-package exec-path-from-shell
  :config
  (exec-path-from-shell-initialize))

;; Set up which key first. Even if something else breaks, this will
;; help me out.

(use-package which-key
  :straight (:type built-in)
  :config
  (which-key-mode 1)
  (setq which-key-idle-delay 0.5)
  (setq which-key-side-window-location 'bottom))

;;
;; THEME & APPEARANCE
;;

(use-package modus-themes
  :config
  (setq modus-themes-to-toggle '(modus-operandi modus-vivendi))
  (load-theme 'modus-operandi t)
  :bind ("C-c C-\\" . modus-themes-toggle))

;;
;; ESSENTIAL BUILT IN PACKAGES
;;

(use-package magit
  :bind (("C-x g" . magit-status)
		 ("C-c g" . magit-file-dispatch)))

(use-package project
  :straight (:type built-in)
  :config
  (setq project-vc-extra-root-markers '(".project")))

(use-package icomplete
  :straight (:type built-in)
  :config
  (setq completion-auto-help nil)
  (fido-vertical-mode 1))

;;
;; ORG & SOME RICE
;;

(use-package org
  :straight (:type built-in)
  :custom
  (org-hide-emphasis-markers t)
  (org-ellipsis " ▾ ")
  (org-pretty-entities t)
  (org-hide-macro-markers t)
  (org-log-into-drawer t)
  (org-startup-indented t)
  :config
  (add-hook 'org-mode-hook #'visual-line-mode)
  (global-set-key (kbd "C-c l") #'org-store-link)
  (global-set-key (kbd "C-c a") #'org-agenda)
  (global-set-key (kbd "C-c c") #'org-capture)
  (setq org-use-speed-commands t)
  (setq org-refile-targets '((org-agenda-files :maxlevel . 3)))
  (setq org-refile-use-outline-path 'file)
  (setq org-outline-path-complete-in-steps nil)
  (setq org-directory "~/GoogleDrive/sync/org")
  (setq org-preview-latex-default-process 'dvisvgm)
  (setq org-agenda-files (directory-files-recursively org-directory "\\.org$"))
  (setq org-default-notes-file (concat org-directory "/todo.org")))

(use-package completion-preview
  :straight (:type built-in)
  :hook (prog-mode . completion-preview-mode)
  :config
  (setq completion-show-help nil)
  (setq completions-header-format nil)
  (setq completions-format 'one-column)
  (setq completions-max-height 15)
  (setq completions-detailed t)
  :bind
  (:map completion-preview-active-mode-map
		("M-n" . completion-preview-next-candidate)
		("M-p" . completion-preview-prev-candidate)))

;;
;; THIRD PARTY PACKAGES
;;

(use-package ghostel
  :straight t
  :bind (("C-c t" . ghostel)
		 :map project-prefix-map
		 ("t" . ghostel-project)
         ("T" . ghostel-project-list-buffers)))

(use-package agy
  :straight (agy :type git :host github :repo "thenilpenguin/agy.el")
  :custom
  (agy-environment '("AGY_CLI_HIDE_LOGO=1"
                     "AGY_CLI_HIDE_ACCOUNT=1"))
  :bind (("C-c A" . agy)
         ("C-c r a" . agy-annotate)
         ("C-c r s" . agy-annotate-send)
         ("C-c r l" . agy-annotate-list)
         ("C-c r d" . agy-annotate-remove)
         ("C-c r c" . agy-annotate-clear)
         :map project-prefix-map
         ("a" . agy-project)
         ("A" . agy-project-new)))

(use-package hyperbole
  :demand t
  :config (hyperbole-mode 1))

;;
;; LANGUAGE SUPPORT
;;

(use-package eglot
  :straight (:type built-in)
  :hook ((odin-ts-mode typescript-ts-mode tsx-ts-mode js-ts-mode go-ts-mode go-mod-ts-mode markdown-mode gfm-mode) . eglot-ensure)
  :bind (:map eglot-mode-map ("C-c e a" . eglot-code-actions)
              ("C-c e r" . eglot-rename)
              ("C-c e f" . eglot-format)
              ("C-c e d" . flymake-show-buffer-diagnostics))
  :config
  (add-to-list 'eglot-server-programs '(odin-ts-mode . ("ols")))
  (add-to-list 'eglot-server-programs '((markdown-mode gfm-mode) . ("oxfmt" "--lsp")))
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (add-hook 'before-save-hook #'eglot-format nil t)
              (when (derived-mode-p 'go-ts-mode)
                (add-hook 'before-save-hook
                          (lambda () (ignore-errors (eglot-code-action-organize-imports (point-min) (point-max))))
                          nil t)))))


(add-hook 'prog-mode-hook #'hs-minor-mode)

(add-to-list 'auto-mode-alist '("\\.go\\'" . go-ts-mode))
(add-to-list 'auto-mode-alist '("go\\.mod\\'" . go-mod-ts-mode))
(setq go-ts-mode-indent-offset 4)

(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
(add-to-list 'major-mode-remap-alist '(javascript-mode . js-ts-mode))
(add-to-list 'major-mode-remap-alist '(js-mode . js-ts-mode))

(use-package markdown-mode
  :mode (("README\\.md\\'" . gfm-mode)
         ("\\.md\\'"          . markdown-mode)
         ("\\.markdown\\'"    . markdown-mode))
  :init (setq markdown-command "multimarkdown"))

(use-package odin-ts-mode
  :straight (odin-ts-mode :type git
						  :host github
						  :repo "Sampie159/odin-ts-mode")
  :mode ("\\.odin\\'" . odin-ts-mode))

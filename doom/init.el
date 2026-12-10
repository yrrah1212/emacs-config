;;; init.el -*- lexical-binding: t; -*-
;; Stock Doom baseline for evaluating its native workflows before adding project-specific behavior.

(doom! :completion
       (corfu +orderless)
       vertico

       :ui
       doom
       dashboard
       hl-todo
       modeline
       ophints
       (popup +defaults)
       (vc-gutter +pretty)
       vi-tilde-fringe
       window-select

       :editor
       (evil +everywhere)
       fold
       multiple-cursors
       snippets

       :emacs
       dired
       electric
       ibuffer
       tramp
       undo
       vc

       :term
       vterm

       :checkers
       syntax

       :tools
       (eval +overlay)
       lookup
       (lsp +eglot)
       magit

       :lang
       emacs-lisp
       json
       markdown
       org
       (python +lsp +pyright)
       (rust +lsp)
       sh

       :config
       (default +bindings +smartparens))

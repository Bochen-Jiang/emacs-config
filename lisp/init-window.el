;;; init-window.el --- Window management configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 包含 Ace-Window (跳转), Winum (数字切换), Winner (布局撤销)
;;; Code:

;; ========================================
;; 1. Winner Mode - 窗口布局撤销/重做
;; ========================================
(use-package winner
  :ensure nil
  :hook (after-init . winner-mode)
  :bind (("C-c <left>" . winner-undo)
         ("C-c <right>" . winner-redo)))

;; ========================================
;; 2. Ace Window - 智能窗口跳转
;; ========================================
(use-package ace-window
  :ensure t
  :bind (("M-o" . ace-window))
  :config
  (set-face-attribute 'aw-leading-char-face nil :height 2.0 :foreground "#ff6b6b" :weight 'bold)
  (setq aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l)
        aw-scope 'frame
        aw-background t
        aw-dispatch-alist
        '((?x aw-delete-window "Delete Window")
          (?m aw-swap-window "Swap Windows")
          (?M aw-move-window "Move Window")
          (?j aw-switch-buffer-in-window "Select Buffer")
          (?n aw-flip-window)
          (?u aw-switch-buffer-other-window "Switch Buffer Other Window")
          (?c aw-split-window-vert "Split Vert")
          (?v aw-split-window-horz "Split Horz")
          (?t aw-transpose-frame "Transpose Frame")
          (?? aw-show-dispatch-help))))

;; ========================================
;; 3. Winum - 窗口数字编号 (核心修复)
;; ========================================
(use-package winum
  :ensure t
  :init
  ;; 在加载前就启用，确保覆盖 Emacs 默认的 M-0 行为
  (setq winum-keymap (make-sparse-keymap))
  (require 'winum)

  :config
  (setq winum-scope 'frame-local
        winum-reverse-frame-list nil
        winum-auto-assign-0-to-minibuffer nil
        winum-auto-setup-mode-line t
        winum-ignored-buffers '(" *which-key*"))

  ;; --- 关键修复在这里 ---
  ;; 强制将 M-0 绑定到 treemacs-select-window
  (define-key winum-keymap (kbd "M-0") 'treemacs-select-window)
  ;; M-1 到 M-9 保持默认 (切换到对应窗口)

  ;; 立即启用
  (winum-mode 1))

;; ========================================
;; 4. Windmove - Shift+方向键 切换窗口
;; ========================================
(use-package windmove
  :ensure nil
  :bind (("S-<left>" . windmove-left)
         ("S-<right>" . windmove-right)
         ("S-<up>" . windmove-up)
         ("S-<down>" . windmove-down)))

(provide 'init-window)
;;; init-window.el ends here

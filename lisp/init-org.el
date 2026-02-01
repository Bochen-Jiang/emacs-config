;;; init-org.el --- 视觉增强与智能 LaTeX 联动版 -*- lexical-binding: t -*-

;; ============================================================
;; 1. 变量设置
;; ============================================================
(defvar my/obsidian-vault-path "/Volumes/Files/Notes/obsidian/")
(defvar my/org-notes-path "/Volumes/Files/Notes/emacs_note/")

;; ============================================================
;; 2. 字体与视觉敏感度设置 (解决标题不智能与重点不突出问题)
;; ============================================================
(defun my/org-apply-styles ()
  "安全地应用 Org-mode 视觉层级与智能缩放"
  (ignore-errors
    (let ((base-font (if (eq system-type 'darwin) "PingFang SC" "sans-serif")))
      ;; 使用相对比例 (:height 1.5 表示是正文的 1.5 倍)
      (set-face-attribute 'org-level-1 nil :family base-font :height 1.5 :weight 'bold :foreground "#51afef")
      (set-face-attribute 'org-level-2 nil :family base-font :height 1.3 :weight 'bold :foreground "#c678dd")
      (set-face-attribute 'org-level-3 nil :family base-font :height 1.15 :weight 'bold :foreground "#98be65")
      (set-face-attribute 'org-level-4 nil :family base-font :height 1.1 :weight 'bold :foreground "#da8548"))

    ;; 增强内容敏感度 (让重点内容跳出来)
    (set-face-attribute 'org-bold nil :foreground "#ff942f" :weight 'bold) ; 加粗变橙色
    (set-face-attribute 'org-code nil :foreground "#da8548" :background "#2e323b" :box (:line-width 1 :color "#2e323b")) ; 代码块带框
    (set-face-attribute 'org-block nil :background "#282c34" :extend t) ; 代码块深色背景
    (set-face-attribute 'org-table nil :foreground "#bbc2cf" :background "#2a2e38")))

;; ============================================================
;; 3. Org-mode 核心配置
;; ============================================================
(use-package org
  :ensure t
  :hook ((org-mode . org-indent-mode)
         (org-mode . visual-line-mode)
         (org-mode . my/org-apply-styles)) ; 绑定样式引擎
  :config
  (setq org-directory my/org-notes-path)
  (setq org-startup-indented t)
  (setq org-image-actual-width 600)
  (setq org-hide-emphasis-markers t)
  (setq org-ellipsis " ⤵")

  ;; --- 导出设置 ---
  (with-eval-after-load 'ox
    (require 'ox-gfm nil t)
    (add-to-list 'org-export-backends 'gfm)))

;; ============================================================
;; 4. LaTeX 深度配置 (解决自动预览问题)
;; ============================================================
(with-eval-after-load 'org
  ;; 路径修复
  (let ((tex-path "/Library/TeX/texbin"))
    (setenv "PATH" (concat tex-path ":" (getenv "PATH")))
    (add-to-list 'exec-path tex-path))

  ;; 渲染参数
  (setq org-preview-latex-default-process 'dvisvgm)
  (setq org-startup-with-latex-preview t)

  ;; 颜色与比例 (强制适配主题)
  (setq org-format-latex-options
        (list :foreground 'default :background "Transparent" :scale 1.8 :matchers '("begin" "$1" "$" "$$" "\\(" "\\[")))

  ;; 自动清理缓存
  (setq org-preview-latex-image-directory (expand-file-name "ltximg/" user-emacs-directory)))

;; 自动触发插件 (核心：光标移开即预览)
(use-package org-fragtog
  :ensure t
  :hook (org-mode . org-fragtog-mode))

;; 输入加速
(use-package cdlatex
  :ensure t
  :hook (org-mode . turn-on-org-cdlatex))

;; ============================================================
;; 5. UI 与 智能缩放插件
;; ============================================================

;; 全局智能缩放 (快捷键：Ctrl+Alt+等号/减号)
(use-package default-text-scale
  :ensure t
  :bind (("C-M-=" . default-text-scale-increase)
         ("C-M--" . default-text-scale-decrease))
  :config
  (default-text-scale-mode 1))

(use-package org-modern
  :ensure t
  :hook (org-mode . org-modern-mode)
  :config
  (setq org-modern-star '("◉" "○" "◈" "◇" "✳" "◆")
        org-modern-list '((43 . "➤") (45 . "–") (42 . "•"))))

(use-package olivetti
  :ensure t
  :hook (org-mode . olivetti-mode)
  :config (setq olivetti-body-width 100))

(use-package org-appear
  :ensure t
  :hook (org-mode . org-appear-mode)
  :config
  (setq org-appear-autoemphasis t)
  (setq org-appear-autolinks t))

;; ============================================================
;; 6. 联动函数与 Roam (保持原样)
;; ============================================================
(use-package org-roam
  :ensure t
  :custom
  (org-roam-directory (file-truename my/org-notes-path))
  :bind (("C-c n f" . org-roam-node-find)
         ("C-c n i" . org-roam-node-insert)
         ("C-c n l" . org-roam-buffer-toggle))
  :config
  (org-roam-db-autosync-mode))

(defun my/org-export-to-obsidian-gfm ()
  (interactive)
  (let* ((filename (buffer-file-name))
         (dest-path (expand-file-name (concat (file-name-base filename) ".md") my/obsidian-vault-path)))
    (org-gfm-export-to-markdown nil nil nil)
    (rename-file (concat (file-name-sans-extension filename) ".md") dest-path t)
    (message "✨ 同步完成")))

(defun my/obsidian-import-to-org ()
  (interactive)
  (let* ((md-file (read-file-name "选择 MD: " my/obsidian-vault-path))
         (org-file (expand-file-name (concat (file-name-base md-file) ".org") my/org-notes-path)))
    (shell-command (format "pandoc -f markdown+wikilinks+smart -t org \"%s\" -o \"%s\"" md-file org-file))
    (find-file org-file)))

(define-prefix-command 'my-obsidian-prefix)
(global-set-key (kbd "C-c o") 'my-obsidian-prefix)
(define-key my-obsidian-prefix (kbd "s") 'my/org-export-to-obsidian-gfm)
(define-key my-obsidian-prefix (kbd "i") 'my/obsidian-import-to-org)
(use-package org-download
  :ensure t
  :after org
  :hook (org-mode . org-download-enable)
  :bind (:map org-mode-map
              ("C-c o v" . org-download-clipboard)
              ("C-c o d" . org-download-screenshot))
  :config
  ;; 1. 【核心修改】隐藏那个丑陋的 "DOWNLOADED:..." 链接文本
  ;; 将注释函数设为空，这样插入图片时就不会带上那行路径文本了
  (setq org-download-annotate-function (lambda (_link) ""))

  ;; 2. 存储路径保持为你要求的目录
  (setq org-download-method 'directory)
  (setq org-download-image-dir "/Volumes/Files/Notes/pcs")
  (setq org-download-heading-lvl nil)
  (setq org-download-timestamp "%Y%m%d-%H%M%S_")

  (when (eq system-type 'darwin)
    (setq org-download-screenshot-method "screencapture -i %s")))

;; 3. 【自适应大小】优化图片在 Org 中的显示
(with-eval-after-load 'org
  (setq org-startup-with-inline-images t)
  ;; 核心：如果图片没有设置宽度属性，默认显示为窗口宽度的一定比例或固定像素
  ;; 设置为 nil 表示尝试使用图片原始宽度，设置为 600 则默认限制在 600 像素
  (setq org-image-actual-width 600))
(provide 'init-org)

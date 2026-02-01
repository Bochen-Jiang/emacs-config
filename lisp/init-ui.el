;;; init-ui.el --- 终极版：通过强调规则实现加粗变色 -*- lexical-binding: t -*-

;; ============================================================
;; 1. 全局字体与界面清理 (保持原样)
;; ============================================================
(defun my/set-font-faces ()
  (when (display-graphic-p)
    (let ((font-name (cond
                      ((find-font (font-spec :name "JetBrains Mono")) "JetBrains Mono")
                      ((find-font (font-spec :name "Menlo")) "Menlo")
                      (t "monospaced"))))
      (set-face-attribute 'default nil :family font-name :height 180)
      (set-fontset-font t 'han (font-spec :family "PingFang SC")))))

(if (daemonp)
    (add-hook 'after-make-frame-functions (lambda (frame) (with-selected-frame frame (my/set-font-faces))))
  (my/set-font-faces))

;; ============================================================
;; 2. 主题加载 (Monokai Pro)
;; ============================================================
(use-package doom-themes
  :ensure t
  :config
  (load-theme 'doom-monokai-pro t)
  (doom-themes-org-config))

;; ============================================================
;; 3. 【核心修复】不使用 Face，直接修改 Org 强调映射
;; ============================================================
(with-eval-after-load 'org
  ;; 1. 定义加粗的视觉效果：亮黄色 + 加粗
  ;; 这行代码直接绕过了不存在的 "org-bold"
  (setq org-emphasis-alist
        '(("*" (:foreground "#f1fa8c" :weight bold)) ; 加粗变黄
          ("/" italic)
          ("_" underline)
          ("=" (:foreground "#adf195"))              ; 等宽变绿
          ("~" (:foreground "#ffad5c"))              ; 代码变橙
          ("+" (:strike-through t))))

  ;; 2. 标题颜色与级差 (还原图片风格)
  (set-face-attribute 'org-level-1 nil :height 1.5 :foreground "#72f1b8" :weight 'bold)
  (set-face-attribute 'org-level-2 nil :height 1.3 :foreground "#adf195" :weight 'bold)
  (set-face-attribute 'org-level-3 nil :height 1.1 :foreground "#fdf993" :weight 'bold)

  ;; 3. 视觉细节
  (setq org-hide-emphasis-markers t) ; 隐藏星号
  (setq org-ellipsis " ⤵")
  (set-face-attribute 'org-ellipsis nil :foreground "#fdf993" :underline nil)
  (set-face-attribute 'org-meta-line nil :height 0.8 :foreground "#5b6268"))

;; ============================================================
;; 4. 插件配置
;; ============================================================
(use-package org-superstar
  :ensure t
  :hook (org-mode . org-superstar-mode)
  :config
  (setq org-superstar-headline-bullets-list '("◎" "○" "◈" "◇")
        org-superstar-remove-leading-stars t))

(use-package olivetti
  :ensure t
  :hook (org-mode . olivetti-mode)
  :config (setq olivetti-body-width 100))

(use-package org-appear
  :ensure t
  :hook (org-mode . org-appear-mode)
  :config (setq org-appear-autoemphasis t))

;; ============================================================
;; 5. 基础优化
;; ============================================================
(global-hl-line-mode 1)
(global-display-line-numbers-mode 1)
(when (display-graphic-p) (menu-bar-mode -1) (tool-bar-mode -1) (scroll-bar-mode -1))
(setq-default line-spacing 0.15)

(provide 'init-ui)

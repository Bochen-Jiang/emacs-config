;;; init-completion.el --- Code completion -*- lexical-binding: t -*-
;;; Commentary:
;; 包含 Company (补全), Ivy (搜索), Posframe (美化)
;; 修复：函数名拼写错误，以及优化搜索逻辑为"空格通配符"模式

;;; Code:

;; ============================================
;; 1. Company - 代码自动补全
;; ============================================
(use-package company
  :ensure t
  :hook (after-init . global-company-mode)
  :config
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.1
        company-tooltip-align-annotations t
        company-show-numbers t
        company-selection-wrap-around t
        company-transformers '(company-sort-by-occurrence)
        company-dabbrev-downcase nil)
  (setq company-backends
        '((company-capf :with company-yasnippet)
          (company-dabbrev-code company-keywords)
          company-files
          company-dabbrev)))

(use-package company-box
  :ensure t
  :if (display-graphic-p)
  :hook (company-mode . company-box-mode))

;; ============================================
;; 2. Ivy/Counsel - 搜索核心
;; ============================================

(use-package ivy
  :ensure t
  :diminish
  :hook (after-init . ivy-mode)
  :config
  (setq ivy-use-virtual-buffers t
        ivy-count-format "(%d/%d) "
        ivy-height 20
        ivy-display-style 'fancy)

  ;; --- 核心修改：改为智能空格模式 ---
  ;; ivy--regex-ignore-order: 允许你用空格隔开关键词
  ;; 例如：输入 "vol" 能匹配 "Volumes"
  ;; 例如：在 M-x 中输入 "pro swi" 能匹配 "projectile-switch-project"
  (setq ivy-re-builders-alist
        '((t . ivy--regex-ignore-order))))

(use-package counsel
  :ensure t
  :after ivy
  :bind (("M-x"     . counsel-M-x)
         ("C-x C-f" . counsel-find-file)
         ("C-x C-r" . counsel-recentf)
         ("C-x b"   . counsel-switch-buffer))
  :config
  (counsel-mode 1))

(use-package swiper
  :ensure t
  :after ivy
  :bind (("C-s" . swiper)
         ("C-r" . swiper-backward)))

;; ============================================
;; 3. Ivy Posframe - 顶部悬浮界面 (修复版)
;; ============================================

(use-package ivy-posframe
  :ensure t
  :after ivy
  :init (ivy-posframe-mode 1)
  :config
  ;; --- 修复：之前漏写了 -frame- 导致报错 ---
  ;; 正确函数名：ivy-posframe-display-at-frame-top-center
  (setq ivy-posframe-display-functions-alist '((t . ivy-posframe-display-at-frame-top-center)))

  ;; 样式调整
  (setq ivy-posframe-height-alist '((t . 20))
        ivy-posframe-width 120
        ivy-posframe-border-width 3)

  ;; 颜色设置
  (set-face-attribute 'ivy-posframe-border nil :background "#c800ff")
  (set-face-attribute 'ivy-posframe nil :background "#282c34"))

;; ============================================
;; 4. 辅助插件
;; ============================================
(use-package ivy-rich
  :ensure t
  :after ivy
  :init (ivy-rich-mode 1)
  :config
  (setq ivy-rich-path-style 'abbrev))

(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode))

(provide 'init-completion)
;;; init-completion.el ends here

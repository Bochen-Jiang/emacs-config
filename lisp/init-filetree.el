;;; init-filetree.el --- File tree and project navigation -*- lexical-binding: t -*-
;;; Commentary:
;;; Treemacs 核心配置、扩展集成及外观美化
;;; Code:

;; ========================================
;; Treemacs - 核心配置
;; ========================================

(use-package treemacs
  :ensure t
  :defer t
  :init
  (with-eval-after-load 'winum
    ;; 确保 winum 能识别 treemacs 窗口，但具体的 M-0 绑定交给下面的 :bind 处理
    (define-key winum-keymap (kbd "M-0") #'treemacs-select-window))

  :config
  ;; -------------------------------------------------------------------------
  ;; 基础行为配置
  ;; -------------------------------------------------------------------------
  (setq treemacs-collapse-dirs                 3      ; 目录折叠阈值
        treemacs-deferred-git-apply-delay      0.5
        treemacs-directory-name-top-level      t
        treemacs-display-in-side-window        t
        treemacs-eldoc-display                 t
        treemacs-file-event-delay              2000
        treemacs-file-follow-delay             0.2
        treemacs-follow-after-init             t
        treemacs-expand-after-init             t
        treemacs-git-command-pipe              ""
        treemacs-goto-tag-strategy             'refetch-index
        treemacs-header-scroll-indicators      '(nil . "^^^^^^")
        treemacs-hide-dot-git-directory        t
        treemacs-indentation                   2
        treemacs-indentation-string            " "
        treemacs-is-never-other-window         nil
        treemacs-max-git-entries               5000
        treemacs-missing-project-action        'ask
        treemacs-move-forward-on-expand        nil
        treemacs-no-png-images                 nil
        treemacs-no-delete-other-windows       t
        treemacs-project-follow-cleanup        nil
        treemacs-persist-file                  (expand-file-name "treemacs-persist" user-emacs-directory)
        treemacs-position                      'left
        treemacs-read-string-input             'from-minibuffer
        treemacs-recenter-display-file         nil
        treemacs-show-cursor                   nil
        treemacs-show-hidden-files             t
        treemacs-silent-filewatch              nil
        treemacs-silent-refresh                nil
        treemacs-sorting                       'alphabetic-case-insensitive-asc ; 建议改为 A-Z 排序，原配置为 desc (Z-A)
        treemacs-space-between-root-nodes      t
        treemacs-tag-follow-cleanup            t
        treemacs-tag-follow-delay              1.5
        treemacs-user-mode-line-format         nil
        treemacs-user-header-line-format       nil
        treemacs-width                         35
        treemacs-width-is-initially-locked     nil
        treemacs-workspace-switch-cleanup      nil)

  ;; 开启常用模式
  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (treemacs-fringe-indicator-mode 'always)
  (pcase (cons (not (null (executable-find "git")))
               (not (null treemacs-python-executable)))
    (`(t . t)
     (treemacs-git-mode 'deferred))
`    (`(t . _)
     (treemacs-git-mode 'simple)))

  ;; -------------------------------------------------------------------------
  ;; 自定义外观 (匹配紫色/暗色主题)
  ;; -------------------------------------------------------------------------
  ;; 建议：将这些设置放入 hook 中，以防切换主题时被覆盖。
  ;; 如果你只使用一套主题，直接放在这里也没问题。
  (treemacs-load-theme "all-the-icons") ;; 确保在此处加载图标主题

  (set-face-attribute 'treemacs-root-face nil
                      :foreground "#c800ff" :weight 'bold :height 1.2)
  (set-face-attribute 'treemacs-directory-face nil
                      :foreground "#a000cc" :weight 'bold)
  (set-face-attribute 'treemacs-file-face nil
                      :foreground "#ffffff")
  (set-face-attribute 'treemacs-git-unmodified-face nil
                      :foreground "#7fdb7f")
  (set-face-attribute 'treemacs-git-modified-face nil
                      :foreground "#feca57")
  (set-face-attribute 'treemacs-git-added-face nil
                      :foreground "#4ecdc4")
  (set-face-attribute 'treemacs-git-renamed-face nil
                      :foreground "#96ceb4")
  (set-face-attribute 'treemacs-git-ignored-face nil
                      :foreground "#a0a0a0")
  (set-face-attribute 'treemacs-git-untracked-face nil
                      :foreground "#ff6b6b")

  (message "Treemacs 文件树系统加载完成")

  :bind
  (:map global-map
        ("M-0"       . treemacs-select-window)
        ("C-x t 1"   . treemacs-delete-other-windows)
        ("C-x t t"   . treemacs)
        ("C-x t B"   . treemacs-bookmark)
        ("C-x t C-t" . treemacs-find-file)
        ("C-x t M-t" . treemacs-find-tag)
        ("C-x t p"   . treemacs-peek-mode)
        ("C-x t r"   . treemacs-remove-project-from-project)
        ("C-x t c"   . treemacs-create-file)
        ("C-x t d "  . treemacs-create-dir)
        ("C-x t D"   . treemacs-delete)
        ("C-x t M-R" . treemacs-move)
        ("C-x t C"   . treemacs-copy)
        ("C-x t P"   . treemacs-copy-project)
        ("C-x t T"   . treemacs-toggle-show-dotfiles)
        ("C-x t W"   . treemacs-toggle-fixed-width)
        ("C-x t w"   . treemacs-toggle-width)
        ("C-x t s"   . treemacs-resize)
        ("C-x t S"   . treemacs-select-directory)
        ("C-x t z"   . treemacs-toggle)
	("C-x t a"   . treemacs-add-project-to-workspace) ; 添加项目
        ("C-x t r"   . treemacs-remove-project-from-workspace) ; 移除项))

;; ========================================
;; Treemacs 扩展集成
;; ========================================

(use-package treemacs-projectile
  :after (treemacs projectile)
  :ensure t
  :config
  (treemacs-projectile-mode 1))

(use-package treemacs-magit
  :after (treemacs magit)
  :ensure t)

(use-package treemacs-tab-bar
  :after treemacs
  :ensure t
  :config (treemacs-tab-bar-mode))

;; ========================================
;; Treemacs Icons
;; ========================================

;; 注意: 第一次使用需要运行 M-x all-the-icons-install-fonts 安装字体
(use-package treemacs-all-the-icons
  :after treemacs
  :ensure t
  :config
  ;; 主题加载已移动到 treemacs 主配置的 :config 中，确保顺序正确
  nil)

(use-package treemacs-icons-dired
  :after (treemacs dired)
  :ensure t
  :config (treemacs-icons-dired-mode))

(provide 'init-filetree)
;;; init-filetree.el ends here

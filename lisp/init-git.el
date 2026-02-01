;;; init-git.el --- Version control configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 包含 Magit, Git-timemachine, Git-link, Diff-hl, Forge
;;; Code:

;; ========================================
;; 1. Magit - Git 操作神器
;; ========================================

(use-package magit
  :ensure t
  :bind (("C-x g"   . magit-status)
         ("C-x M-g" . magit-dispatch)
         ("C-c g"   . magit-file-dispatch))
  :config
  ;; -------------------------------------------------------------------------
  ;; 基础行为
  ;; -------------------------------------------------------------------------
  (setq magit-save-repository-buffers 'dontask       ; 不询问直接保存相关 buffer
        magit-set-upstream-on-push 'ask-if-missing   ; push 时如果没 upstream 则询问
        magit-revert-buffers 'silent                 ; 自动刷新 buffer 不提示
        magit-diff-refine-hunk 'all                  ; 高亮精细的字符级差异
        magit-log-margin-show-committer-date t       ; 日志显示提交时间
        magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1) ; 全屏显示状态

  ;; -------------------------------------------------------------------------
  ;; 外观定制 (匹配暗紫色主题)
  ;; -------------------------------------------------------------------------
  ;; 建议放在 init-ui.el 或主题配置中，但放在这里也没问题
  (set-face-attribute 'magit-diff-added nil
                      :background "#1a3a1a" :foreground "#7fdb7f")
  (set-face-attribute 'magit-diff-removed nil
                      :background "#3a1a1a" :foreground "#ff6b6b")
  (set-face-attribute 'magit-diff-added-highlight nil
                      :background "#2a4a2a" :foreground "#9feb9f")
  (set-face-attribute 'magit-diff-removed-highlight nil
                      :background "#4a2a2a" :foreground "#ff8b8b")
  (set-face-attribute 'magit-section-heading nil
                      :foreground "#c800ff" :weight 'bold)
  (set-face-attribute 'magit-branch-local nil
                      :foreground "#4ecdc4")
  (set-face-attribute 'magit-branch-remote nil
                      :foreground "#feca57"))

;; ========================================
;; 2. Diff-hl - 侧边栏实时 Diff 指示器
;; ========================================

(use-package diff-hl
  :ensure t
  :hook ((after-init . global-diff-hl-mode)          ; 全局启用
         (dired-mode . diff-hl-dired-mode)           ; Dired 中也显示
         (magit-pre-refresh . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  ;; 开启实时 Diff (打字时无需保存即可看到变化)
  (diff-hl-flydiff-mode 1)

  (setq diff-hl-side 'left
        diff-hl-draw-borders nil)

  ;; 外观定制
  (custom-set-faces
   '(diff-hl-insert ((t (:foreground "#98be65" :background "nil"))))
   '(diff-hl-delete ((t (:foreground "#ff6c6b" :background "nil"))))
   '(diff-hl-change ((t (:foreground "#51afef" :background "nil"))))))

;; ========================================
;; 3. Git Time Machine - 查看文件历史版本
;; ========================================

(use-package git-timemachine
  :ensure t
  :bind ("C-x v t" . git-timemachine-toggle)
  :config
  (setq git-timemachine-show-minibuffer-details t))

;; ========================================
;; 4. Git Link - 生成代码托管网站链接
;; ========================================

(use-package git-link
  :ensure t
  :bind (("C-x v l" . git-link)
         ("C-x v L" . git-link-commit)
         ("C-x v o" . git-link-open-in-browser)) ; 类似 VSCode 的 Open in GitHub
  :config
  (setq git-link-open-in-browser t
        git-link-use-commit t))

;; ========================================
;; 5. Forge - 在 Magit 中处理 PR/Issues (可选)
;; ========================================

(use-package forge
  :ensure t
  :after magit
  :config
  ;; 数据库文件位置
  (setq forge-database-file (expand-file-name "forge-database.sqlite" user-emacs-directory)))

(provide 'init-git)
;;; init-git.el ends here

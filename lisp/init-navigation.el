;;; init-navigation.el --- Navigation enhancements configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 包含 Avy (光标跳转), Ace-Window (窗口跳转), Winum (窗口编号)
;;; Code:

;; ========================================
;; 1. Avy - 屏幕内字符快速跳转
;; ========================================
(use-package avy
  :ensure t
  :bind (("C-;" . avy-goto-char)          ; 输入1个字符跳转
         ("C-'" . avy-goto-char-2)        ; 输入2个字符跳转 (更精准)
         ("C-:" . avy-goto-char-timer)    ; 输入一串字符 (最灵活)
         ("M-g f" . avy-goto-line)        ; 跳到行
         ("M-g w" . avy-goto-word-1)      ; 跳到单词首
         ("M-g e" . avy-goto-word-0))     ; 跳到单词尾
  :config
  (setq avy-background t                  ; 变暗背景以突出提示字符
        avy-all-windows 'all-frames       ; 可以在所有显示器的所有 Emacs 窗口间跳转
        avy-style 'pre                    ; 提示字符显示在目标之前 (个人觉得比 at-full 更干净)
        avy-timeout-seconds 0.3
        ;; 使用最容易按到的键作为跳转键
        avy-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l ?q ?w ?e ?r ?u ?i ?o ?p)))

;; ========================================
;; 2. Ace Window - 窗口间快速切换
;; ========================================
;; 当你分屏超过2个时，用 C-x o 切换很慢，用这个可以直接跳到目标窗口
(use-package ace-window
  :ensure t
  :bind ("M-o" . ace-window)
  :config
  ;; 给窗口标记加上大号字体，看得更清楚
  (set-face-attribute 'aw-leading-char-face nil :height 2.0 :foreground "red")
  (setq aw-keys '(?a ?s ?d ?f ?g ?h ?j ?k ?l)
        aw-scope 'frame))

;; ========================================
;; 3. Winum - 窗口数字编号 (Treemacs 依赖)
;; ========================================
;; 配合 init-filetree.el 使用：
;; M-0 : 跳到 Treemacs
;; M-1 : 跳到主窗口 1
;; M-2 : 跳到窗口 2 ...
(use-package winum
  :ensure t
  :hook (after-init . winum-mode)
  :config
  (setq winum-scope 'frame-local        ; 数字只在当前 Frame 有效
        winum-auto-setup-mode-line t    ; 在状态栏显示窗口数字
        winum-ignored-buffers '(" *which-key*"))) ; 忽略 which-key 窗口

;; ========================================
;; 4. Avy 扩展功能
;; ========================================

;; Avy Zap: 快速删除从光标到指定字符的内容
(use-package avy-zap
  :ensure t
  :bind (("M-z" . avy-zap-to-char-dwim)      ; 删除到字符 (智能判断)
         ("M-Z" . avy-zap-up-to-char-dwim))) ; 删除到字符前

;; 配合 Counsel/Ivy 使用 Avy
;; 在 Counsel 的搜索列表中，按 C-; j 可以直接跳到某一行结果，而不是狂按 C-n
(with-eval-after-load 'counsel
  (defun counsel-avy-action (x)
    "使用 avy 选择 counsel 结果"
    (avy-action-goto x))

  (with-eval-after-load 'ivy
    (ivy-add-actions 'counsel-find-file
                     '(("j" counsel-avy-action "avy跳转")))))

;; ========================================
;; 5. 辅助导航
;; ========================================

;; 更好的 Goto-Line (带预览)
(use-package goto-line-preview
  :ensure t
  :bind ([remap goto-line] . goto-line-preview))

(provide 'init-navigation)
;;; init-navigation.el ends here

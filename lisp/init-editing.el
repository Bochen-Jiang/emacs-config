;;; init-editing.el --- Editing enhancements configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 包含 Undo-tree, Avy, Multiple-Cursors, Expand-Region, Hungry-delete 等增强

;;; Code:

;; ========================================
;; 1. 撤销系统增强 (Undo Tree)
;; ========================================
(use-package undo-tree
  :ensure t
  :diminish undo-tree-mode
  :hook (after-init . global-undo-tree-mode)
  :config
  ;; 这是一个常见痛点：防止 undo-tree 文件污染项目目录
  ;; 将所有历史记录统一存在 ~/.emacs.d/undo-tree-history 中
  (let ((target-dir (expand-file-name "undo-tree-history" user-emacs-directory)))
    (unless (file-exists-p target-dir)
      (make-directory target-dir t))
    (setq undo-tree-history-directory-alist `(("." . ,target-dir))))

  (setq undo-tree-visualizer-timestamps t
        undo-tree-visualizer-diff t
        undo-tree-auto-save-history t)

  :bind (("C-x u" . undo-tree-visualize)
         ("C-/"   . undo-tree-undo)    ; 兼容常规撤销快捷键
         ("C-_"   . undo-tree-undo)
         ("M-_"   . undo-tree-redo)))

;; ========================================
;; 2. 快速跳转 (Avy) - 核心插件
;; ========================================
;; 无论你在屏幕哪里，按 C-j 加一个字符，就能瞬间跳过去
(use-package avy
  :ensure t
  :bind (("C-j" . avy-goto-char-timer)  ; 极其好用：输入几个字符快速定位
         ("M-g l" . avy-goto-line)      ; 快速跳到某行
         ("M-g w" . avy-goto-word-1)))  ; 快速跳到单词

;; ========================================
;; 3. 语义化选区 (Expand Region)
;; ========================================
;; 按一次选中单词，再按选中括号内容，再按选中整行...
(use-package expand-region
  :ensure t
  :bind ("C-=" . er/expand-region))

;; ========================================
;; 4. 多光标编辑 (Multiple Cursors)
;; ========================================
;; 类似 VS Code 的 Ctrl+D 功能
(use-package multiple-cursors
  :ensure t
  :bind (("C->" . mc/mark-next-like-this)        ; 选中下一个相同的词
         ("C-<" . mc/mark-previous-like-this)    ; 选中上一个
         ("C-c C-<" . mc/edit-lines)))           ; 每行末尾添加光标

;; ========================================
;; 5. 饥饿删除 (Hungry Delete)
;; ========================================
;; 按一次 Backspace 删除所有连续的空格/空行 (写代码神器)
(use-package hungry-delete
  :ensure t
  :hook ((prog-mode . hungry-delete-mode)
         (c++-mode . hungry-delete-mode)
         (python-mode . hungry-delete-mode))
  :config
  (setq hungry-delete-join-reluctantly t))

;; ========================================
;; 6. 移动行/区域 (Drag Stuff)
;; ========================================
;; Alt + 上/下 移动当前行
(use-package drag-stuff
  :ensure t
  :hook (after-init . drag-stuff-global-mode)
  :config
  (drag-stuff-define-keys))

;; ========================================
;; 7. 基础括号匹配
;; ========================================
(electric-pair-mode 1)
;; 只有在某些特定模式下禁用，通常全局开启即可
(setq electric-pair-inhibit-predicate
      (lambda (c)
        (if (char-equal c ?<) t (electric-pair-default-inhibit c))))

;; ========================================
;; 8. 杂项优化
;; ========================================
;; 自动重载文件 (当文件在外部被修改时)
(global-auto-revert-mode 1)
(setq global-auto-revert-non-file-buffers t)

;; 保存时删除行尾空格
(add-hook 'before-save-hook 'delete-trailing-whitespace)

(provide 'init-editing)
;;; init-editing.el ends here

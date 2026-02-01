;; ============================================
;; AMX - M-x 历史记录增强
;; ============================================
;; amx 是 smex 的现代分支。
;; 当配合 counsel-M-x 使用时，amx 会作为后台引擎，
;; 帮助 counsel 将你最常使用的命令排序在最前面。

(use-package amx
  :ensure t
  :after ivy          ; 确保在 ivy 之后加载
  :init (amx-mode 1)  ; 启动 amx
  :config
  ;; 将历史记录文件存放在干净的地方
  (setq amx-save-file (expand-file-name "amx-items" user-emacs-directory)
        amx-history-length 50         ; 记录最近 50 条命令历史
        amx-show-key-bindings nil)    ; 设为 nil，因为 counsel-M-x 已经会显示快捷键了
  )

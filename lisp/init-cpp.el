;;; init-cpp.el --- C/C++ development configuration -*- lexical-binding: t -*-
;;; Code:

;; ========================================
;; 1. 基础配置 (Linux 风格)
;; ========================================
(use-package cc-mode
  :ensure nil
  :hook ((c-mode-common . (lambda ()
                            (c-set-style "linux")
                            (setq c-basic-offset 4)
                            (setq tab-width 4)
                            (setq indent-tabs-mode nil)))))

;; ========================================
;; 2. 语法高亮
;; ========================================
(use-package modern-cpp-font-lock
  :ensure t
  :hook (c++-mode . modern-c++-font-lock-mode))

;; ========================================
;; 3. LSP 智能补全
;; ========================================
(use-package lsp-mode
  :ensure t
  :init (setq lsp-keymap-prefix "C-c l")
  :hook ((c-mode . lsp-deferred)
         (c++-mode . lsp-deferred)
         (c++-ts-mode . lsp-deferred)
         (c-mode-common . lsp-deferred))
  :config
  ;; 关闭语义高亮（解决粉色背景/各种花哨颜色干扰）
  (setq lsp-semantic-tokens-enable nil)

  ;; 性能优化
  (setq lsp-auto-guess-root t
        lsp-idle-delay 0.5)
  ;; Clangd 参数优化
  (setq lsp-clients-clangd-args '("-j=4"
                                  "--background-index"
                                  "--clang-tidy"
                                  "--header-insertion=never")))

(use-package lsp-ui
  :ensure t
  :after lsp-mode
  :hook (lsp-mode . lsp-ui-mode)
  :config
  ;; 关闭自动文档弹窗（解决挡视线问题）
  (setq lsp-ui-doc-enable nil)
  ;; 关闭侧边栏 Hover 信息
  (setq lsp-ui-sideline-show-hover nil)
  ;; 依然显示代码 Code Action (比如快速修复的小灯泡)
  (setq lsp-ui-sideline-show-code-actions t))

;; ========================================
;; 4. 运行与调试 (F5 / F6) - 核心修复版
;; ========================================

(defun my/c++-run-interactive ()
  "F5: 交互式运行 (支持 cin 输入)"
  (interactive)
  (save-buffer)
  (let* ((src-file (buffer-file-name))
         (exe-file "/tmp/c_algo_exec")
         (buf-name "*Algo-Run*")
         ;; -fsanitize=address 用于检测内存泄漏和越界，刷题神器
         (cmd (format "g++ -std=c++17 -g -fsanitize=address \"%s\" -o %s && %s"
                      src-file exe-file exe-file)))

    ;; 确保清理旧窗口
    (let ((old-win (get-buffer-window buf-name)))
      (when old-win (delete-window old-win)))

    ;; 运行
    (async-shell-command cmd buf-name)

    ;; 窗口优化：聚焦到底部并进入插入模式
    (let ((win (get-buffer-window buf-name)))
      (when win
        (select-window win)
        (enlarge-window -10) ; 缩小窗口高度
        ;; 自动滚动到底部
        (with-current-buffer buf-name
          (local-set-key (kbd "q") 'kill-buffer-and-window) ; 按 q 关闭
          (goto-char (point-max)))))))

(defun my/c++-debug-interactive ()
  "F6: 调试 (修复了异步编译导致无法启动调试的问题)"
  (interactive)
  (save-buffer)
  (let* ((src-file (buffer-file-name))
         (exe-file "/tmp/c_algo_exec")
         ;; 使用 shell-command 进行【同步编译】
         ;; 只有编译成功返回 0，才会继续执行后面的 lldb
         (compile-cmd (format "g++ -std=c++17 -g \"%s\" -o %s" src-file exe-file)))

    (message "🔍 Compiling for debug...")

    ;; 如果编译成功 (返回值为 0)
    (if (eq 0 (shell-command compile-cmd))
        (progn
          (message "✅ Compilation successful. Starting LLDB...")
          ;; 启动 GUD-LLDB
          (gud-lldb (format "lldb %s" exe-file)))
      ;; 编译失败
      (message "❌ Compilation failed! Check *Shell Command Output* buffer."))))

;; 绑定快捷键辅助函数
(defun my/setup-cpp-keys ()
  (local-set-key (kbd "<f5>") 'my/c++-run-interactive)
  (local-set-key (kbd "<f6>") 'my/c++-debug-interactive))

;; 应用到所有 C++ 相关模式
(add-hook 'c++-mode-hook 'my/setup-cpp-keys)
(add-hook 'c-mode-hook 'my/setup-cpp-keys)
(add-hook 'c++-ts-mode-hook 'my/setup-cpp-keys)

;; ========================================
;; 5. 终端
;; ========================================
(use-package vterm
  :ensure t
  :bind ("C-t" . my/toggle-vterm)
  :config
  (setq vterm-max-scrollback 10000)
  (defun my/toggle-vterm ()
    "在底部切换 Vterm"
    (interactive)
    (let* ((buf-name "*vterm*")
           (win (get-buffer-window buf-name)))
      (if win
          (delete-window win)
        (let ((root (if (project-current) (project-root (project-current)) default-directory)))
          (unless (get-buffer buf-name)
            (with-current-buffer (vterm buf-name)
              (vterm-send-string (format "cd %s\n" root))))
          (select-window (split-window-below -15))
          (switch-to-buffer buf-name))))))

(provide 'init-cpp)

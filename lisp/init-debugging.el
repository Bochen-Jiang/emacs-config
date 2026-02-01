;;; init-debugging.el --- debugging configuration -*- lexical-binding: t -*-
;;; Commentary:
;;; 支持 C++ (via dap-cpptools) 和 Python (via dap-python) 的调试配置
;;; 重要提示：第一次使用 C++ 调试需运行 M-x dap-cpptools-setup
;;; 重要提示：第一次使用 Python 调试需运行 M-x dap-python-install-debugger

;;; Code:

(use-package dap-mode
  :ensure t
  :after (lsp-mode)
  :diminish
  :hook ((lsp-mode . dap-mode)
         (dap-mode . dap-ui-mode)
         (dap-mode . dap-tooltip-mode)
         (python-mode . (lambda () (require 'dap-python)))
         (c++-mode . (lambda () (require 'dap-cpptools))))
  
  :bind (;; --- 全局调试快捷键 ---
         ("<f8>" . dap-debug)                 ; F8: 启动调试 (Run)
         ("<f9>" . dap-breakpoint-toggle)     ; F9: 切换断点
         
         ;; --- 调试过程控制 (仅在 dap-mode 激活时生效，但这里绑定全局以防万一) ---
         ("<f10>" . dap-next)                 ; F10: 下一步 (Step Over)
         ("<f11>" . dap-step-in)              ; F11: 步入 (Step In)
         ("S-<f11>" . dap-step-out)           ; Shift+F11: 步出 (Step Out)
         ("<f12>" . dap-continue)             ; F12: 继续运行
         
         ;; --- 辅助工具 ---
         ("C-c d h" . dap-hydra)              ; 呼出调试菜单面板
         ("C-c d r" . dap-debug-restart)      ; 重启调试
         ("C-c d q" . dap-disconnect))        ; 退出调试
         
  :config
  ;; 1. 基础 UI 设置
  (setq dap-auto-configure-features '(sessions locals breakpoints expressions tooltip)
        dap-print-io t                        ; 调试输出显示在 buffer 中
        dap-auto-show-output nil              ; 不自动弹出输出窗口 (防止太烦)
        dap-output-window-min-height 10)

  ;; 2. UI 界面美化 (侧边栏布局)
  (if (display-graphic-p)
      (setq dap-ui-buffer-configurations
            '((locals . ((side . right) (slot . 1) (window-width . 0.30)))
              (breakpoints . ((side . right) (slot . 2) (window-width . 0.30)))
              (sessions . ((side . right) (slot . 3) (window-width . 0.30)))
              (repl . ((side . bottom) (slot . 1) (window-height . 0.20))))))

  ;; 3. C++ 调试配置 (DAP Cpptools)
  (require 'dap-cpptools)
  
  ;; 这是一个非常重要的模板，用于单文件调试 (LeetCode/刷题)
  ;; 它假设你已经用 init-cpp.el 里的 F5 或 F6 编译出了同名的可执行文件
  (dap-register-debug-template
   "C++ : Debug Current File"
   (list :type "cppdbg"
         :request "launch"
         :name "C++ : Debug Current File"
         :MIMode "gdb"   ; Linux/Windows 用 gdb, macOS 可能需要改为 lldb
         ;; 重要：使用 fileDirname 而不是 workspaceFolder，确保单文件也能找到
         :program "${fileDirname}/${fileBasenameNoExtension}"
         :cwd "${fileDirname}"
         :stopAtEntry t  ; 启动后自动暂停在 main 函数第一行
         :setupCommands '((:description "Enable pretty-printing for gdb"
                           :text "-enable-pretty-printing"
                           :ignoreFailures t))))

  ;; 4. Python 调试配置 (Debugpy)
  (require 'dap-python)
  ;; 尝试自动寻找 python 解释器，优先使用 projectile 虚拟环境，否则用系统 python
  (setq dap-python-debugger 'debugpy)
  
  (defun my/dap-python-setup ()
    (setq dap-python-executable 
          (if (bound-and-true-p projectile-project-root)
              (let ((venv-python (expand-file-name "venv/bin/python" (projectile-project-root))))
                (if (file-exists-p venv-python)
                    venv-python
                  (executable-find "python3")))
            (executable-find "python3"))))
  
  (add-hook 'dap-python-mode-hook 'my/dap-python-setup)

  ;; 5. 自动安装提示
  ;; 检查 dap 适配器是否安装，如果没有则提示
  (defun my/check-dap-adapters ()
    (interactive)
    (unless (file-exists-p dap-cpptools-debug-path)
      (message "⚠️ C++ 调试器未安装，正在自动下载... (如果下载失败请检查网络)")
      (dap-cpptools-setup))
    (unless (file-exists-p (expand-file-name "debugpy" dap-python-debugger-path))
      (message "⚠️ Python 调试器未安装，正在自动安装...")
      (dap-python-install-debugger)))
  
  ;; 首次运行 dap-debug 时检查
  (advice-add 'dap-debug :before #'my/check-dap-adapters))

(provide 'init-debugging)
;;; init-debugging.el ends here

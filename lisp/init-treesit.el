;;; init-treesit.el --- Tree-sitter configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 新一代语法高亮引擎配置 (仅限 Emacs 29+)
;; 依赖插件: treesit-auto
;;; Code:

;; 只有 Emacs 29 及以上版本才加载此配置
(when (>= emacs-major-version 29)

  (use-package treesit-auto
    :ensure t
    :custom
    ;; 设置为 'prompt，第一次打开新语言文件时询问是否安装
    ;; 设置为 t 则自动安装不询问
    (treesit-auto-install 'prompt)

    :config
    ;; 1. 强制使用最高级别的语法高亮 (让代码颜色最丰富)
    (setq treesit-font-lock-level 4)

    ;; 2. 将所有支持的语言自动映射到 -ts-mode
    ;; 例如：打开 .cpp 自动用 c++-ts-mode，而不是旧的 c++-mode
    (treesit-auto-add-to-auto-mode-alist 'all)

    ;; 3. 全局启用
    (global-treesit-auto-mode))

  ;; --------------------------------------------------------
  ;; 针对特定语言的微调 (可选)
  ;; --------------------------------------------------------

  ;; C++ 配置
  (with-eval-after-load 'c++-ts-mode
    ;; 可以在这里绑定 specific keymap
    (define-key c++-ts-mode-map (kbd "C-c c") 'compile))

  ;; Python 配置
  (with-eval-after-load 'python-ts-mode
    ;; 如果需要特定的 python 设置
    nil)
)

(provide 'init-treesit)
;;; init-treesit.el ends here

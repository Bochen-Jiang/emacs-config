;;; init-yasnippet.el --- Snippets configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 代码片段模板系统
;; 依赖: init-completion.el (用于 company 集成)

;;; Code:

;; ========================================
;; Yasnippet 核心
;; ========================================

(use-package yasnippet
  :ensure t
  :hook (after-init . yas-global-mode) ; 全局启用，不仅仅是 prog-mode
  :config
  ;; 重新加载所有片段
  (yas-reload-all)

  ;; 消除 GUI 下可能出现的重影提示
  (setq yas-triggers-in-field t)

  ;; -------------------------------------------------------------------------
  ;; 按键绑定策略
  ;; -------------------------------------------------------------------------
  ;; 你选择了将 Yasnippet 的展开键从 TAB 移到 Shift-TAB。
  ;; 这是一个很好的策略，可以彻底避免与 Company 补全的 TAB 键冲突。
  :bind
  (:map yas-minor-mode-map
        ;; 解除默认的 TAB 绑定
        ("<tab>" . nil)
        ("TAB" . nil)
        ;; 绑定 Shift-TAB 为展开键
        ("S-<tab>" . yas-expand)))

;; ========================================
;; 官方代码片段库
;; ========================================

(use-package yasnippet-snippets
  :ensure t
  :after yasnippet
  :config
  ;; 这里的 snippets 是社区维护的标准库
  (yas-reload-all))

;; ========================================
;; 自定义片段目录 (可选)
;; ========================================

;; 你的自定义 snippets 默认存放在 ~/.emacs.d/snippets
;; 可以通过 M-x yas-new-snippet 创建新片段

(provide 'init-yasnippet)
;;; init-yasnippet.el ends here

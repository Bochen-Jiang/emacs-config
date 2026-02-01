;;; early-init.el --- Early initialization configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 早期初始化配置 - 修复版
;;; Code:

;; ========================================
;; 1. 性能优化设置
;; ========================================

;; 禁用包初始化（在 init.el 中手动控制）
(setq package-enable-at-startup nil)

;; 保存原始的文件名处理程序列表，启动后恢复
(defvar file-name-handler-alist-original file-name-handler-alist)
(setq file-name-handler-alist nil)

;; 增加垃圾回收阈值，极大地减少启动期间的GC次数
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

;; 禁止在启动期间自动加载 site-start.el 和 default.el
(setq site-run-file nil)
(setq inhibit-default-init t)

;; ========================================
;; 2. 立即设置UI (防止闪烁)
;; ========================================

;; 禁止启动画面
(setq inhibit-startup-screen t
      inhibit-startup-message t
      inhibit-startup-echo-area-message t
      initial-scratch-message nil)

;; 禁用 UI 元素 (菜单栏、工具栏、滚动条)
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; 禁止调整窗口大小的闪烁
(setq frame-inhibit-implied-resize t)

;; ========================================
;; 3. 模块加载优化
;; ========================================

;; 禁用自动压缩文件
(setq auto-compression-mode nil)

;; ========================================
;; 4. 启动后恢复设置 (GC 和 文件处理)
;; ========================================

(add-hook 'emacs-startup-hook
          (lambda ()
            "启动完成后恢复 GC 和文件处理设置"
            (setq gc-cons-threshold 16777216) ; 恢复到 16MB
            (setq file-name-handler-alist file-name-handler-alist-original)))

(provide 'early-init)
;;; early-init.el ends here

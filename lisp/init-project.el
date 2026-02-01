;;; init-project.el --- Project management -*- lexical-binding: t -*-
;;; Commentary:
;; Projectile 项目管理配置
;;; Code:

(use-package projectile
  :ensure t
  :init
  ;; 1. 全局启用 Projectile 模式 (这很重要，否则快捷键无效)
  (projectile-mode +1)

  :bind
  ;; 2. 强制绑定快捷键前缀 C-c p
  ;; 注意：这里使用了 :map projectile-mode-map 确保只有在模式开启时才生效
  (:map projectile-mode-map
        ("C-c p" . projectile-command-map))

  :config
  ;; ============================================
  ;; 核心配置
  ;; ============================================

  ;; [关键] 使用原生扫描，解决 U 盘/macOS 权限报错问题
  (setq projectile-indexing-method 'native)

  ;; 缓存文件以加速下次访问
  (setq projectile-enable-caching t)

  ;; 告诉 Projectile 项目通常在哪里 (可选，方便自动发现)
  ;; (setq projectile-project-search-path '("~/Projects/" "~/workspace/"))

  ;; 排序方式：最近使用的排在前面
  (setq projectile-sort-order 'recently-active)

  ;; 模式栏显示名字
  (setq projectile-mode-line-prefix " Proj")

  ;; 常用快捷键说明:
  ;; C-c p f : 寻找当前项目中的文件 (Find file)
  ;; C-c p p : 切换项目 (Switch project)
  ;; C-c p a : 添加新项目 (Add project)
  ;; C-c p i : 清除缓存 (Invalidate cache) - 如果加了新文件找不到，按这个
  )

;; 配合 Counsel/Ivy 进行搜索 (如果安装了 counsel-projectile)
(use-package counsel-projectile
  :ensure t
  :after (projectile counsel)
  :config
  (counsel-projectile-mode))

(provide 'init-project)
;;; init-project.el ends here

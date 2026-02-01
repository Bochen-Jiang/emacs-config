;;; init-auto-save.el --- Auto-save and Backup configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 自动保存(#file#)、备份(file~)与锁文件配置
;;; Code:

;; ========================================
;; 1. 关键路径定义
;; ========================================

(defvar my/auto-save-dir (expand-file-name "auto-save/" user-emacs-directory)
  "自动保存文件 (#filename#) 的存放目录")

(defvar my/backup-dir (expand-file-name "backups/" user-emacs-directory)
  "备份文件 (filename~) 的存放目录")

;; 确保目录存在
(unless (file-exists-p my/auto-save-dir)
  (make-directory my/auto-save-dir t))

(unless (file-exists-p my/backup-dir)
  (make-directory my/backup-dir t))

;; ========================================
;; 2. 核心行为配置 (No Littering)
;; ========================================

;; [重要] 禁止创建锁文件 (.#filename)
;; 这些文件在 git 或云同步(Dropbox/OneDrive)中非常烦人，单人开发不需要。
(setq create-lockfiles nil)

;; 备份设置 (filename~)
(setq backup-directory-alist `((".*" . ,my/backup-dir)) ; 所有备份统一放到 backup-dir
      make-backup-files t                               ; 开启备份
      backup-by-copying t                               ; 复制而不是重命名 (保留原文件属性)
      version-control t                                 ; 启用版本控制 (file.~1~, file.~2~...)
      kept-new-versions 10                              ; 保留最新的 10 个版本
      kept-old-versions 5                               ; 保留最旧的 5 个版本
      delete-old-versions t                             ; 自动删除多余的旧版本
      vc-make-backup-files t)                           ; 即使在 Git 仓库中也进行备份 (这是双重保险)

;; 自动保存设置 (#filename#)
;; 这种文件用于 Emacs 崩溃后恢复，不是直接写入原文件
(setq auto-save-file-name-transforms
      `((".*" ,my/auto-save-dir t))  ; 最后一个 t 表示将路径展开，避免同名文件冲突
      auto-save-default t            ; 开启自动保存
      auto-save-timeout 20           ; 闲置 20秒 自动保存
      auto-save-interval 200         ; 输入 200字符 自动保存
      auto-save-no-message t         ; 悄悄保存，不要在 Minibuffer 刷屏
      auto-save-visited-file-name nil) ; 不直接覆盖原文件，只写 #file#

;; ========================================
;; 3. 远程编辑优化 (TRAMP)
;; ========================================

;; 远程编辑时，将临时文件存在本地，避免网络延迟导致卡顿
(setq tramp-auto-save-directory my/auto-save-dir)

;; ========================================
;; 4. 自动清理机制
;; ========================================

(defun my/clean-old-auto-saves ()
  "清理超过 7 天的自动保存文件 (#...#)"
  (interactive)
  (message "正在清理旧的自动保存文件...")
  (let ((current-time (float-time (current-time)))
        (count 0))
    (dolist (file (directory-files my/auto-save-dir t "^#.*#$"))
      ;; 检查文件是否可读且是一个普通文件
      (when (and (file-regular-p file)
                 (> (- current-time (float-time (nth 5 (file-attributes file))))
                    (* 7 24 60 60))) ; 7天
        (condition-case nil
            (progn
              (delete-file file)
              (setq count (1+ count)))
          (error nil))))
    (if (> count 0)
        (message "已清理 %d 个旧自动保存文件" count)
      (message "没有需要清理的文件"))))

;; 启动 10 分钟后运行一次清理，之后每 1 周运行一次
;; 避免启动时立即运行拖慢速度
(run-with-idle-timer 600 t #'my/clean-old-auto-saves)

;; ========================================
;; 5. 辅助功能
;; ========================================

(defun my/auto-save-status ()
  "显示当前的备份和自动保存位置"
  (interactive)
  (message "Backup Dir: %s\nAuto-Save Dir: %s\nLockfiles: %s"
           my/backup-dir
           my/auto-save-dir
           (if create-lockfiles "Enabled" "Disabled")))

(provide 'init-auto-save)
;;; init-auto-save.el ends here

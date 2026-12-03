;;; early-init.el --- Fast startup and clean UI -*- lexical-binding: t; -*-

;; 启动期间调高 GC 阈值，加速启动
(setq gc-cons-threshold (* 50 1000 1000))

;; 禁止 package.el 在 init.el 之前自动初始化
(setq package-enable-at-startup nil)

;; 在窗口绘制前关闭多余 UI 元素，避免画面闪烁
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(push '(font . "Maple Mono NF CN") default-frame-alist)
(setq inhibit-startup-screen t)

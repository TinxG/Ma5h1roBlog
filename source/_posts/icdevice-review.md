---
title: 集成电路器件导论（第 3–7 章）期末交互式复习工作台使用说明
date: 2026-12-20 17:16:00
categories:
  - 应用
  - 学习工具
tags:
  - 集成电路器件导论
  - 期末复习
  - 交互式网页
---

整理了一套针对北京大学集成电路学院（王宗巍老师 2026 秋季学期）《集成电路器件导论》第 3–7 章的期末交互式复习站点，托管于 GitHub Pages（独立仓库，与主博客零耦合）。现在已加入博客右上角 **「应用 → 器件导论复习」** 菜单，也可以通过下方链接直接访问。

## 在线入口

- **主复习站点**：[https://tinxg.github.io/icdevice_review/](https://tinxg.github.io/icdevice_review/)
- **单面 A4 Cheatsheet（网页打印版）**：[cheatsheet.html](https://tinxg.github.io/icdevice_review/cheatsheet.html)
- **单面 A4 Cheatsheet（预导出高清 PDF）**：[IC_Devices_Ch3-7_A4_Cheatsheet.pdf](https://tinxg.github.io/icdevice_review/IC_Devices_Ch3-7_A4_Cheatsheet.pdf)
- **项目源码仓库**：[TinxG/icdevice_review](https://github.com/TinxG/icdevice_review)

## 主要内容

1. **第 3–7 章模块化精讲**
   - 涵盖 PN 结、金属-半导体结、MOS 电容、MOSFET 晶体管、双极型晶体管 BJT。
2. **6 个可调参交互式 SVG 物理实验台**
   - PN 耗尽层
   - 肖特基 TE → 隧穿
   - MOS 五状态 C–V 曲线
   - 速度饱和与 CMOS VTC
   - 亚阈值 / DIBL 效应
   - BJT 四模式与 Early 效应
3. **物理常数与全公式/概念查表**
   - 统一物理常数与第 2 章前置基础速查卡。
   - 共 86 条公式与概念查表，支持考前遮盖自测与 `*拓展` 内容一键筛选。
4. **第 3–7 次作业共 26 道习题分步精讲**
   - 提供分步解析，并支持与对应知识点双向对照跳转。

## 推荐使用方式与离线使用

- **理解物理图像**：复习每一章时配合对应的可调参 SVG 物理实验台拖动参数，直观观察耗尽层、C–V、VTC 等曲线变化。
- **考前自测**：在 86 条公式/概念查表中开启遮盖自测，并按需筛选 `*拓展` 条目；需要纸质速查时可直接打开网页打印版或下载预导出高清 PDF。
- **离线使用**：站点内置 KaTeX 字体与渲染引擎，无外部联网依赖；下载仓库后直接双击 `index.html` 即可离线浏览。

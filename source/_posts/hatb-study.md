---
title: HATB：基于 HBM V-die 的热点自适应热桥设计与 COMSOL 二维热仿真验证
date: 2026-12-20 17:22:00
description: 公开 HBM V-die 热点自适应热桥（HATB）二维稳态热仿真的实验数据、脚本、验证记录、综合报告与课堂展示材料。
categories:
  - 项目
  - 科研与仿真
tags:
  - HBM
  - 热仿真
  - COMSOL
  - 开源项目
---

**HATB（Heatspot-Adaptive Thermal Bridge，热点自适应热桥）** 是以 HBM V-die 对流受限散热路径为背景的一项 COMSOL 6.4 二维稳态热仿真研究。核心思路是在热点附近布置贯穿 BEOL 并连接钝化层的铜热桥，在不大幅增加总铜投影面积的前提下降低热点到冷却边界的局部热阻。

<!-- more -->

## 仓库与资料入口

- **GitHub 仓库**：[https://github.com/TinxG/HATB_Study](https://github.com/TinxG/HATB_Study)
- **综合实验报告**：[PDF 版本](https://github.com/TinxG/HATB_Study/blob/main/reports/HATB_%E4%BA%8C%E7%BB%B4%E7%83%AD%E4%BB%BF%E7%9C%9F%E7%BB%BC%E5%90%88%E5%AE%9E%E9%AA%8C%E6%8A%A5%E5%91%8A.pdf) / [Markdown 源稿](https://github.com/TinxG/HATB_Study/blob/main/reports/HATB_%E4%BA%8C%E7%BB%B4%E7%83%AD%E4%BB%BF%E7%9C%9F%E7%BB%BC%E5%90%88%E5%AE%9E%E9%AA%8C%E6%8A%A5%E5%91%8A.md)
- **课堂展示材料**：[PPTX](https://github.com/TinxG/HATB_Study/blob/main/presentation/HATB-N8_V-die%E7%83%AD%E4%BB%BF%E7%9C%9F%E8%AF%BE%E5%A0%82%E5%B1%95%E7%A4%BA_v8.pptx) / [PDF](https://github.com/TinxG/HATB_Study/blob/main/presentation/HATB-N8_V-die%E7%83%AD%E4%BB%BF%E7%9C%9F%E8%AF%BE%E5%A0%82%E5%B1%95%E7%A4%BA_v8.pdf)
- **复现指南**：[docs/REPRODUCTION_GUIDE.md](https://github.com/TinxG/HATB_Study/blob/main/docs/REPRODUCTION_GUIDE.md)

## 核心研究结论

1. **D1 初版 HATB** 只明显降低了 BEOL 内部温差（E1 中由 `1.545 K` 降至 `0.010 K`），但全局 `Tmax` 仅降低约 `0.007 K`，没有解决整体热瓶颈。
2. **改进截面与布局后收益显著**：D2 宽焊盘截面相对无桥基线降低 `0.219 K`；在相同 `1560 μm²` 总铜投影面积下，8 点均匀分布的 **HATB-N8** 相对中心单桥布局再降低 `0.996 K`。
3. **最终工程方案 HATB-N8**：在 `h = 30,000 W/(m²·K)`、`Tcoolant = 45 °C` 条件下，`Tmax = 61.968 °C`、`Rth = 8.484 K/W`、`η_T = 10.426%`，相对无桥设计降低 **`1.975 K`**（`w_via = 7.222 μm`，`w_pad = 37.500 μm`，残余钝化厚度 `2 μm`）。
4. **N32 是理想数值最低点而非制造方案**：N16 → N32 仅额外降低 `0.050 K`，但通孔/焊盘宽度缩至约 `1.806 / 9.375 μm`；N8 是在热收益与线宽、工艺窗口和良率风险之间的工程折中。
5. **冷却越强，绝对温降越大**：E6 五档对流系数（`10k / 20k / 30k / 40k / 50k W/(m²·K)`）下，HATB-N8 相对无桥的温降依次为 `0.835 / 1.690 / 1.975 / 2.114 / 2.198 K`。

## 实验矩阵与验证摘要

仓库公开了从 `D1` 初版筛选到 `E1–E7`（Cu 覆盖率、同铜面积布局、残余钝化厚度、热点对准误差、外部对流系数、热桥簇数）的完整 CSV 原始数据、绘图脚本与验证记录：

- **网格无关性**：HATB-N8 完成 coarse / medium / fine 三档网格求解，medium → fine 的 `Tmax` 相对变化为 `2.543×10⁻⁶`，满足 `<1%` 门槛。
- **能量守恒（source-sink）**：41 条正式记录全部 `<1%`（均值 `0.110%`、中位数 `0.081%`、P95 `0.345%`、最大值 `0.367%`）；严格 `<0.1%` 通过率为 `56.1%`，仓库中已明确记录这一数值限制。
- **研究边界**：模型为二维稳态等效导热与理想界面，用于验证研究可行性，不构成三维多物理场预测、工艺良率结论或产品级封装设计。

## 如何复现

- **结果级复现（无需 COMSOL）**：安装 Python 3.9+（推荐 3.12）及 `requirements.txt` 依赖，即可从冻结 CSV/JSON 重建图表和 HTML 报告：

```powershell
git clone https://github.com/TinxG/HATB_Study.git
cd HATB_Study
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env.local
.\.venv\Scripts\python.exe scripts\check_environment.py --profile light
```

- **模型级重算（可选）**：需自行准备 COMSOL Multiphysics 6.4（含 Heat Transfer Module）、外部 `.mph` 模型树及独立安装的 COMSOL-MCP；仓库不随附 102 个 `.mph` 二进制文件，仅提供 [MODEL_MANIFEST.csv](https://github.com/TinxG/HATB_Study/blob/main/models/MODEL_MANIFEST.csv) 清单与 SHA-256。

## 主要参考文献

- Heesoo Yang et al., *Vertical-Die (V-die) 3.5D Integration for Cool Ultrahigh-Bandwidth Memory Systems*, 2026 IEEE/JSAP Symposium on VLSI Technology and Circuits. DOI: [10.1109/VLSITechnologyandCir65830.2026.11577552](https://doi.org/10.1109/VLSITechnologyandCir65830.2026.11577552)
- Naiyin Zhang and Junchao Wang, *COMSOL-MCP: An Open-Source Model Context Protocol Interface for AI-Assisted Multiphysics Simulation*, *Neurocomputing*, 703:134481, 2026. DOI: [10.1016/j.neucom.2026.134481](https://doi.org/10.1016/j.neucom.2026.134481)

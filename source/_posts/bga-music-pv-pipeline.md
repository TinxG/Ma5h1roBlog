---
title: bga-music-pv-pipeline：端到端 GPU 加速 Music PV / 音游 BGA 制作管线与 Agent Skill
date: 2026-12-20 17:26:00
description: 结合 180 Hz 音频 DSP 提取、Three.js 4× MSAA WebGL2 并行渲染与 FFmpeg NVENC 编码的可复用 Music PV / BGA 制作 Agent Skill。
categories:
  - 项目
  - 工具与管线
tags:
  - Music PV
  - BGA
  - Three.js
  - Agent Skill
  - 开源项目
---

**bga-music-pv-pipeline** 是一套端到端 GPU 加速的 **Music PV / 音游 BGA** 制作管线与可复用 **Agent Skill**，目标输出规格为 `1080p60 20Mbps` 成片与 `4K 16:9` 封面。

它将确定性 `180 Hz` 音频 DSP 特征提取、`Three.js` `4× MSAA` PBR + 自定义 GLSL 着色器、Headless Chrome WebGL2 多进程并行渲染与 `FFmpeg` `h264_nvenc` 编码整合到一套工作流中，并内置 **“冷峻建筑明暗对比 BGA（Cold Architectural Chiaroscuro BGA）”** 视觉规范与防穿帮运镜法则。

<!-- more -->

## 仓库入口

- **GitHub 仓库**：[https://github.com/TinxG/bga-music-pv-pipeline](https://github.com/TinxG/bga-music-pv-pipeline)
- **中文 README**：[README.zh-CN.md](https://github.com/TinxG/bga-music-pv-pipeline/blob/main/README.zh-CN.md)

## 核心特性

1. **确定性 180 Hz → 60 fps 音频 DSP 管线**（`scripts/extract_audio_features.py` + `scripts/audio_bridge.js`）
   - 基于 `librosa.effects.hpss` 谐波/打击乐分离、3× 过采样 STFT、立体声宽度/声像、频谱质心与音高估计。
   - 导出每帧 80 维 `Float32` 二进制（`audio_60fps.bin`）、离散瞬态事件（`audio_events.json`）、元数据（`audio_meta.json`）以及免 CORS 浏览器包（`audio_bundle.js`）。
   - 浏览器端通过二分查找查询事件，保证多 Worker 并行渲染时帧状态 100% 一致（零接缝漂移）。
2. **多进程 GPU 渲染编排器**（`scripts/orchestrator_template.js`）
   - 默认模式输出全高清 `1080p` 关键帧画廊。
   - `--audit-full` 渲染整首曲目 `720p30` 带音轨预览及 4 段轻量 `854×480@15fps` 审片文件。
   - `--clips` 导出精选 `1080p60 20Mbps` 片段供人工审阅。
   - `--render` 输出最终 `1920×1080 60fps CFR 20Mbps BT.709` 成片（`h264_nvenc p7 HQ` + `320k AAC` + `+faststart`）。
3. **内置视觉风格规范与 GLSL 参考库**
   - [art-style-cold-chiaroscuro-bga.md](https://github.com/TinxG/bga-music-pv-pipeline/blob/main/references/art-style-cold-chiaroscuro-bga.md)：冷峻建筑明暗对比配色、PBR 材质、雾效照明、8 模式 Glitch 套件、2D 排版与 4K 撕裂空间封面标准。
   - [camera-and-storytelling-guide.md](https://github.com/TinxG/bga-music-pv-pipeline/blob/main/references/camera-and-storytelling-guide.md)：7 幕叙事节奏、AE 式速度曲线运镜与强制防穿帮清单。
   - [glsl_glitch_and_sky_library.glsl](https://github.com/TinxG/bga-music-pv-pipeline/blob/main/scripts/glsl_glitch_and_sky_library.glsl)：阴天/平流层穹顶、宽高比修正径向碎裂与 Sobel 蓝图 Glitch、ACES 明暗对比调色片段库。

## 作为 Agent Skill 安装

克隆仓库到 Agent 技能目录（保持目录名为 `bga-music-pv-pipeline`）：

```powershell
# Antigravity 全局安装（Windows PowerShell）
git clone https://github.com/TinxG/bga-music-pv-pipeline.git "$env:USERPROFILE\.gemini\config\skills\bga-music-pv-pipeline"
```

```bash
# Antigravity 全局安装（macOS / Linux）
git clone https://github.com/TinxG/bga-music-pv-pipeline.git ~/.gemini/config/skills/bga-music-pv-pipeline

# 仅当前工作区安装
git clone https://github.com/TinxG/bga-music-pv-pipeline.git .agents/skills/bga-music-pv-pipeline

# 其他 Agent 工具（如 Claude Code）
git clone https://github.com/TinxG/bga-music-pv-pipeline.git ~/.claude/skills/bga-music-pv-pipeline
```

## 独立脚本快速上手

依赖环境：Python 3.9+（`numpy`、`soundfile`、`librosa`、`scipy`）、Node.js 18+、Google Chrome（WebGL2 `--headless=new`）、FFmpeg & FFprobe。

```bash
# 1. 解码音频并提取 DSP 特征
mkdir -p work
ffmpeg -i input_track.mp3 -ar 44100 -ac 2 work/audio.wav
python scripts/extract_audio_features.py --wav work/audio.wav --out work --bpm 0 --t0 -1 --fps 60

# 2. 准备好 work/ 下的 3D 场景与 audio_bridge.js / audio_bundle.js 后运行编排器
node orchestrator.js                        # 1080p 关键帧预览
node orchestrator.js --audit-full --workers=6   # 全曲 720p30 + 4 段审片
node orchestrator.js --clips                # 精选 1080p60 20Mbps 片段
node orchestrator.js --render --workers=6   # 最终 1080p60 20Mbps 成片
```

> 说明：本仓库提供 Skill 规范、参考文档、GLSL 片段库、音频提取脚本与编排模板；具体曲目的 3D 场景文件（`director.js`、`worlds.js`、`editorial_2d.js`、`index.html`）需在各项目的 `work/` 目录中按 `SKILL.md` 构建。无 NVIDIA 显卡可将编排器中的 `h264_nvenc` 参数替换为 `libx264`（如 `-c:v libx264 -preset medium -crf 18`）。本项目采用 MIT 许可证。

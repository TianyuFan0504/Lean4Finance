# Lean4Finance

**让 AI 拆解研报，让 Lean 检查推导。**

Lean4Finance 是一个用 Lean 4 核验金融研报和财务模型的开源项目。给出一条投资判断，你可以沿着它回到原文、检查计算，并区分哪些结论从前提必然成立，哪些还需要分析师提供证据。当前案例聚焦英文 NVIDIA 公司研究。

[**项目主页**](https://tianyufan0504.github.io/Lean4Finance/) · [**交互对比**](https://tianyufan0504.github.io/Lean4Finance/compare.html) · [**实验报告**](research_v2/P0_11_13_RESULTS.md) · [**FinLean 1.6**](finlean-plugin-1.6/README.md) · [MIT](LICENSE)

[![Lean4Finance · 从研报原文到数学证明](docs/cover.svg)](https://tianyufan0504.github.io/Lean4Finance/compare.html)

[English overview](#english-overview) · [快速开始](#快速开始) · [三组对照](#三组对照) · [工作原理](#工作原理) · [安装插件](#安装插件) · [参与复核](#参与复核)

## 22.1 亿美元，怎么会占 300.4 亿的 9.3%？

[Zacks 在 2024 年 8 月 30 日的英伟达研报第 5 页](https://public.fidelityresearch.com/NationalFinancialNet/Api/PDF?doctag=NVDA_20240830&feedID=7127&versionTag=1#page=5)给出了当季收入、非 GAAP 营业费用和费用率。把三个数摆在一起，问题就出现了。

| FY2025 第二季度 | 研报正文 | 英伟达公告 |
|---|---:|---:|
| 收入 | 300.4 亿美元 | 300.4 亿美元 |
| 非 GAAP 营业费用 | 22.1 亿美元 | 27.92 亿美元 |
| 用金额复算的费用率 | 约 7.36% | 约 9.29% |

**差额能用四舍五入解释吗？** 假设金额和百分比分别允许最后一位的半个单位误差，且两端都算在内。把费用取到最高、收入取到最低，费用率仍低于 7.375%。而要显示成 9.3%，至少需要 9.25%。

[六条 Lean 定理](experiments/nvda20/supplement/Zacks.lean)检查了有理数区间和官方点值。[公司公告的非 GAAP 表](https://nvidianews.nvidia.com/news/nvidia-announces-financial-results-for-second-quarter-fiscal-2025/)提供了判断错误归属的依据。三组都发现了这处差异，区间证明是事后追加的同题复核。它不能单独否定报告的目标价或评级。

其他案例也可以直接在浏览器里复核。

- [晨星的 29% 是从哪一年算起的？](https://tianyufan0504.github.io/Lean4Finance/#morning) 切换基期，检查增长是否过度集中在第一年。
- [为什么 157 美元的目标价差了 9 美分？](https://tianyufan0504.github.io/Lean4Finance/#zacks) 切换显示精度，观察矛盾何时消失。
- [两种现金流口径相差多少？](experiments/nvda20/proofs/hf-c2.lean#L52-L57) 在 Henry Fund 原报告的指定折现、时点与股数条件下，核对每股差额超过 12.90 美元的推导。

## 快速开始

### 1. 阅读与交互

直接访问[演示站](https://tianyufan0504.github.io/Lean4Finance/)，或下载仓库后用浏览器打开 [docs/index.html](docs/index.html) 和 [docs/compare.html](docs/compare.html)。案例、图表、对照数据和金融库检索可离线使用。查看发行方原件及 GitHub 文件需联网。

### 2. 复算 20 份报告的实验成绩

只需 Git 和 Python 3.10 以上版本的标准库。

```sh
git clone https://github.com/TianyuFan0504/Lean4Finance.git
cd Lean4Finance
python3 experiments/nvda20/replay.py
```

程序从 [496 条匿名评审标签](experiments/nvda20/labels.csv)重新计算组内去重、逐份配对和主要指标，核对 Lean 文件哈希。预期实质发现数依次为 **76、73、66**。此步骤不会请求模型、上传材料、执行模型生成的代码或重新评判语义。

### 3. 自己检查一份证明

安装 [elan](https://github.com/leanprover/elan) 和固定版本的 Lean 后，在仓库根目录运行以下命令。两个示例只依赖 Lean 标准库，不需要插件、Mathlib 或远程服务器。

```sh
elan toolchain install leanprover/lean4:v4.36.0
lean experiments/nvda20/supplement/Zacks.lean
lean experiments/nvda20/proofs/hf-c2.lean
```

要看失败是什么样子，可直接阅读[被拒绝的 Zacks 程序](experiments/nvda20/diagnostics/z5-c2.lean.txt)和[诊断记录](experiments/nvda20/runs.json)。它把每股收益分别放大 1,000 倍和 100 倍，要求证明 `7390 < 792`。Lean 拒绝了这条命题。回到原表才能识别单位混用。

### 4. 构建共享金融库

完整项目使用 [Lean 4.36.0](lean-toolchain) 和 [Mathlib v4.36.0](lakefile.toml)。首次构建需要下载依赖和编译缓存。

```sh
lake exe cache get
lake build ResearchCore
lake build
```

[共享库目录](https://tianyufan0504.github.io/Lean4Finance/#library)包含 39 个模块、718 条公开声明，其中有 292 条定理。可搜索 EPS、增长、现金流、会计口径和估值。这个数字统计的是可复用的代码，与实验中生成的定理数分开。

## 三组对照

**直接用 Claude Code 检查研报，加入 Lean 多得到了什么？**

我们在 20 份此前未处理过的英文英伟达公司研报上，用 Claude Code 当时的默认模型 MiniMax-M4 运行了 60 个独立任务。三组得到相同的逐页文本，自主选择问题，各有一轮程序执行反馈和一次修复机会。

| 指标 | A · 直接检查与 Python | B · 数学建模与 Python | C · 数学建模与 Lean |
|---|---:|---:|---:|
| 首轮程序通过 | 18 / 20 | 18 / 20 | 12 / 20 |
| 最终程序通过 | 20 / 20 | 20 / 20 | 18 / 20 |
| 提交候选 | 184 | 171 | 141 |
| 盲评接受的实质发现 | 76 | 73 | 66 |
| 触及独立重点的报告 | 18 / 20 | 20 / 20 | 20 / 20 |
| 单份中位有效耗时 | 167 秒 | 225 秒 | 268 秒 |

实质发现包含错误候选、条件冲突、关键假设、具体推导缺口和口径歧义。按每份报告内的经济问题去重。相同问题可以被多组发现。耗时不含排队、休眠、传输重试和后续审阅。

- **发现能力**。C 与 B 逐份对照，3 份发现更多、7 份持平、10 份更少。未观察到加入 Lean 后能发现更多实质问题。
- **证明价值**。首轮有 5 份出现内核直接否定 AI 所写数学命题的诊断。18 份通过检查的文件共有 341 条公开定理，含辅助引理。文件通过不等于整份研报已获证明。
- **独有发现**。C 有 10 项初步独有的实质发现。事后再核对其他组的代码和实际证明范围，没有一项同时满足“对照未发现”和“证明覆盖范围实质扩大”。

7 个来源中，晨星与 Zacks 共占 15 份。每份每种方法只运行一次。评审由同一模型的独立会话完成，尚无外部金融专家裁决。选题、口径和生成波动均会影响差异。本实验未评测股价走势或投资收益。

[实验设计](research_v2/P0_11_13.md) · [来源和版本](experiments/nvda20/manifest.csv) · [公开数据说明](experiments/nvda20/README.md) · [逐份结果](https://tianyufan0504.github.io/Lean4Finance/#comparison) · [完整报告](research_v2/P0_11_13_RESULTS.md)

## 工作原理

| 步骤 | 输入与工作 | 输出 |
|---|---|---|
| 读取 | 读取报告的 PDF、HTML 文本或 XLSX 单元格、公式和已有缓存 | 来源指纹、页码、证据位置 |
| 建模 | Claude Code 区分原文事实、分析师预测、模型解释和待证结论，自主编写 Lean 定义 | 变量、条件、数学命题 |
| 核验 | 默认原生工作流冻结可编译规格，随后追加证明，保存失败与诊断 | 已证、已证否定、仅实例、未解决等结果 |
| 复核 | 另一个会话对照原文和实际证明，检查单位、时间、舍入及结论范围 | 语义审阅、证据与可复查源码 |

上表描述插件默认流程。NVDA-20 的 C 组独立编写标准库 Lean 程序，允许一次修复，未强制冻结每条原命题。实验保留了修复时改题的风险。

**Lean 能检查给定假设是否足以推出写下的命题。** 数字是否来自正确行、两个 EPS 是否使用同一个预测窗口、客户是否会兑现订单，都需要原文或外部证据。没有找到证明也不能据此认定结论为假。

## 安装插件

FinLean 1.6 是 Claude Code 插件。完整审计目前使用 macOS 客户端和自行部署的 Linux Lean 核验端。插件安装包不提供公共计算服务。只想阅读、复算或运行独立定理的读者可以跳过本节。

### 客户端

准备好 Claude Code、Python 3.12 和已获授权的输入文件。使用本仓库或[安装包](releases/FinLean-Shared-1.6.zip)解压后的根目录，保留安装目录及 Python 环境。

```sh
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install pymupdf openpyxl lxml
python finlean-plugin-1.6/install.py install --host claude
~/.local/bin/finlean --version
```

若使用安装包，可在下载 ZIP 及[校验文件](releases/FinLean-Shared-1.6.zip.sha256)的同一目录执行 `shasum -a 256 -c FinLean-Shared-1.6.zip.sha256`。安装器注册用户级本地市场和 CLI，将运行目录保存到 `~/.config/finlean/global.json`。已有服务配置时安装过程会执行环境检查和共享库构建。

### 连接已有验证端

验证端需要 Lean 4.36.0、匹配的 Mathlib、项目环境脚本、隔离执行账户、Landlock 和 libseccomp。请先核对 [执行端代码](artifacts/full/native_runner.py) 及[原生验证说明](research_v2/P0_9.md)。下列环境变量须分别指向已配置的 SSH 别名、远端项目绝对路径和远端环境绝对路径。

```sh
python finlean-plugin-1.6/install.py configure --host claude \
  --alias "${FINLEAN_SSH_HOST}" --project "${FINLEAN_PROJECT}" --env "${FINLEAN_ENV}"
~/.local/bin/finlean doctor --json
~/.local/bin/finlean library build
~/.local/bin/finlean library stats
```

首次配置后重启 Claude Code，使用 `/finlean:global` 或 `/finlean:audit`。也可直接运行 CLI，将路径替换为自己的原件和证明。

```sh
~/.local/bin/finlean global report.pdf
~/.local/bin/finlean global model.xlsx --stdlib
~/.local/bin/finlean audit report.pdf --lean Audit.lean
~/.local/bin/finlean global --serve
```

打开[本机工作台](http://127.0.0.1:8787/native.html)对照原文、源码与回执。网页演示不连接这个服务。`--stdlib` 跳过共享库检索，仍使用验证端。自带证明文件走独立检查流程。旧版 DSL 是可选的历史路径。详见[安装及扩展指南](finlean-plugin-1.6/README.md)。

### 数据与安全

- Claude Code 配置的模型服务会收到原文、选段或表格内容。远端核验器接收 Lean 源码，源码可能含原文引句和数字。使用前确认拥有相应处理权限。
- PDF 文本层可能遗漏图表或改变列顺序，工作簿缓存可能过期。当前只检查支持的公式与已有数值，不运行宏。不要将未经授权的材料、密钥或服务配置提交到仓库。
- 在隔离环境检查陌生的代码或文件。工作台应仅在可信的本地环境使用。发现安全问题，请使用 GitHub 私下报告渠道（如已启用），不要在公开议题粘贴敏感内容。

## 仓库导航

| 路径 | 用途 |
|---|---|
| [docs](docs/) | 静态门户、交互案例与实验对比 |
| [experiments/nvda20](experiments/nvda20/) | 实验协议、匿名标签、复算程序、通过与失败的文件 |
| [ResearchCore](ResearchCore/) · [ResearchExtensions](ResearchExtensions/) | 通用金融定义、定理和扩展 |
| [ReportModels](ReportModels/) · [ReportCorpus](ReportCorpus/) | 报告级模型与已整理的证明 |
| [finlean-plugin-1.6](finlean-plugin-1.6/) · [workbench](workbench/) | 当前插件与本地交互工作台 |
| [artifacts/full](artifacts/full/) · [research_pipeline](research_pipeline/) | 核验管线与实现 |
| [research_v2](research_v2/) · [项目计划](research_v2/PROJECT_PLAN.md) | 设计、研究记录和限制 |
| [PROJECT_HISTORY.md](PROJECT_HISTORY.md) | 历史实验与版本背景 |

旧版本、失败样本和研究记录为复核保留。部分历史链接依赖未分发的受限原件或本地运行产物。早期基金案例使用 [Finance Last Exam 指定版本](https://github.com/MiniMax-AI/Finance-Last-Exam/tree/d00e01870df20522841be5210b47d502f4e9642c/public_tasks/cn-redemption-shock-long/environment/workspace) 的外部输入，见[数据审计脚本](artifacts/fle-data/data_audit.py)。

## 参与复核

欢迎通过 [Issues](https://github.com/TianyuFan0504/Lean4Finance/issues) 指出证据误读或提交可复现问题。请附报告发行日期、可公开的来源链接、页码或单元格、计算口径和预期结果。修改定理时请同时说明前提变化，并保留原命题的状态。新增研究样本请使用英文 NVIDIA 公司研报，避免上传受限原件。

本项目借鉴 [Lean-CN-Law](https://lean-cn-law.com/) 将公众案例与技术证明配对展示的方法。项目独立维护，不代表任何发行方、标的公司或模型服务商的意见，不提供投资建议。

## English overview

Lean4Finance uses Claude Code to turn selected claims from equity research into Lean 4 propositions. A reviewer can trace a number to its source, inspect assumptions and replay a proof. The project currently studies English-language NVIDIA company reports.

[Explore the case studies](https://tianyufan0504.github.io/Lean4Finance/) or [compare three workflows](https://tianyufan0504.github.io/Lean4Finance/compare.html). Run `python3 experiments/nvda20/replay.py` to recompute the published counts offline. The 20-report comparison found no increase in substantive findings from adding Lean. Its clearest contribution was rejecting false mathematical claims written by the model. Full plugin audits require a separately configured Linux verifier.

## License

原创内容按 [MIT License](LICENSE) 发布。第三方组件沿用各自条款，见 [Third-party notices](THIRD_PARTY_NOTICES.md)。研报、数据、商标和外部资料的权利归各自权利人。

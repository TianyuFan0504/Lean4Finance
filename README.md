# Lean4Finance

用 Claude Code 和 Lean 4 核对真实英文 NVIDIA 研究报告与财务模型。项目侧重原文证据、计算条件和投资论证是否自洽。不会生成新的投资建议。

## FinLean 1.6

- [下载 1.6 安装包](releases/FinLean-Shared-1.6.zip) · [SHA-256 校验](releases/FinLean-Shared-1.6.zip.sha256) · [安装指南](finlean-plugin-1.6/README.md)
- [研究计划](research_v2/FINLEAN_TODO_6.md) · [原生 Lean 工作流](research_v2/P0_9.md) · [共享库与实际复用结果](research_v2/P0_10.md)
- [ResearchCore](ResearchCore.lean) · [扩展模块](ResearchExtensions/) · [工作台](workbench/) · [验证管线](artifacts/full/)
- [12 组冲突复核](research_v2/MUS_12_SOURCE_REVIEW.md) · [口径和精度验收](research_v2/P0_8.md) · [四组对照](research_v2/P0_6C_7B.md)

默认使用原生 Lean。Claude Code 自主检索共享金融库、编写规格和证明，并独立复核原文。可用 --stdlib 跳过共享库，或用 --dsl 选择历史结构化工作流。库目录含 718 个公开声明，其中 292 条定理。四份自主选库的报告均为部分覆盖，内核通过不代表报告正确或已完整建模。

## 本机使用

需要已有的 FinLean 内网 Lean 4.36.0 验证端和个人 SSH 配置。macOS 安装 Claude Code、Python 3.12、PyMuPDF、openpyxl 和 lxml 后，在项目根目录运行以下命令。

```sh
python3 finlean-plugin-1.6/install.py install --host claude
~/.local/bin/finlean library stats
~/.local/bin/finlean library search "每股收益"
~/.local/bin/finlean global --serve
```

访问 [本机原生工作台](http://127.0.0.1:8787/native.html)。也可以直接执行 `finlean global report.pdf`。导入原件前请确认有权使用。模型服务会收到用于核验的原文内容。历史工具的 JSON 修复依赖可通过 `npm ci --prefix artifacts/adaptive/logs/tools` 安装。

## 快照内容

仓库保留源码、工作台、试验协议、汇总数据和当前版本安装包。原件、受限评测资料、模型会话、连接信息、密钥、缓存和临时构建物留在本机。已生成的 Lean 代码含部分财务事实、引文位置和推导。历史证明与内核记录单独存放在 [evidence](artifacts/full/evidence/)，不作为新任务缓存加载。旧工作台的原文对照依赖本机材料，克隆后默认进入原生审计页面。历史文档里指向本地产物的链接可能需要先准备原件或重新生成。第三方组件保留原有许可证。

- [共享库验收](artifacts/full/library/acceptance.json) · [原生验证验收](artifacts/full/native-acceptance.json) · [结构化实验汇总](artifacts/full/comparison.json)
- [工程历史](PROJECT_HISTORY.md) · [FLE 数据审计计划](research_v2/FINLEAN_TODO_5.md) · [基金赎回核对](research_v2/FLE_DATA_ONLY.md)

## 独立构建

使用 [lean-toolchain](lean-toolchain) 指定的 Lean 4.36.0 和 [lake-manifest.json](lake-manifest.json) 锁定的依赖。在能获取依赖的本地环境中运行以下命令。

```sh
lake build
lake env lean artifacts/fle-data/Reconcile.lean
```

研究管线的 Python 依赖见 [requirements.txt](research_pipeline/requirements.txt) 和 [Linux 环境版本](research_pipeline/requirements-linux.lock.txt)。工作台模板、核验器和测试位于 [research_pipeline](research_pipeline/)。部分 Lean 文件用于历史失败记录和负例检查，不属于默认构建目标。

基金案例的原始输入取自 [FLE 固定版本](https://github.com/MiniMax-AI/Finance-Last-Exam/tree/d00e01870df20522841be5210b47d502f4e9642c/public_tasks/cn-redemption-shock-long/environment/workspace)。按原目录层级将该 workspace 的内容置于 `artifacts/fle-data/source/`，再从 `artifacts/fle-data` 运行 `python3 data_audit.py run`。独立检查已提交的 Reconcile.lean 不需要原始文件。

完整插件依赖另行配置的 Lean 验证服务。隧道使用 SSH 别名 `finlean-nas`，也可通过 `FINLEAN_SSH_HOST` 指定。部署验收脚本使用 `FINLEAN_D4_PUBLIC_SHA256` 核对受信任的公钥指纹。文档里的 FINLEAN_PROJECT、FINLEAN_HOME 和 FINLEAN_ENV 由部署者指定。内网执行端的外部依赖仍需由本机中转。

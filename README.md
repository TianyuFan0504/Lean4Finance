# Lean4Finance

用 Lean 4 和 Claude Code 检查金融数据的一致性。当前工作聚焦原始文件中的持仓、成交、现金和时间口径，保留金融研报形式化与历史实验的源码。

## 从哪里开始

- [当前计划](research_v2/FINLEAN_TODO_5.md) 和 [基金赎回原始数据核对](research_v2/FLE_DATA_ONLY.md)
- [数据核对脚本](artifacts/fle-data/data_audit.py) 和 [20 条相容性与边界检查](artifacts/fle-data/Reconcile.lean)
- [FinLean 1.3.0](finlean-plugin-1.3/README.md) 和 [冻结规格与证明隔离](research_v2/P0_4D.md)
- [工程历史](PROJECT_HISTORY.md) 和 [独立验收说明](research_v2/P0_4E.md)

## 构建

使用 [lean-toolchain](lean-toolchain) 指定的 Lean 4.36.0 和 [lake-manifest.json](lake-manifest.json) 锁定的依赖。在能获取依赖的本地环境中运行以下命令。

```sh
lake build
lake env lean artifacts/fle-data/Reconcile.lean
```

研究管线的 Python 依赖见 [requirements.txt](research_pipeline/requirements.txt) 和 [Linux 环境版本](research_pipeline/requirements-linux.lock.txt)。工作台模板、核验器和测试位于 [research_pipeline](research_pipeline/)。部分 Lean 文件用于历史失败记录和负例检查，不属于默认构建目标。

## 数据与部署

这是源码快照。未包含原始研报、私有评测材料、模型会话、密钥、服务器配置、构建缓存或打包成品。历史文档中指向本地产物的链接需生成对应文件后才能使用。已生成的 Lean 文件保留了部分财务事实与出处。外部库与参考代码保留其原有许可证。

基金案例的原始输入取自 [FLE 固定版本](https://github.com/MiniMax-AI/Finance-Last-Exam/tree/d00e01870df20522841be5210b47d502f4e9642c/public_tasks/cn-redemption-shock-long/environment/workspace)。按原目录层级将该 workspace 的内容置于 `artifacts/fle-data/source/`，再从 `artifacts/fle-data` 运行 `python3 data_audit.py run`。独立检查已提交的 Reconcile.lean 不需要原始文件。

完整插件依赖另行配置的 Lean 验证服务。隧道使用 SSH 别名 `finlean-nas`，也可通过 `FINLEAN_SSH_HOST` 指定。部署验收脚本使用 `FINLEAN_D4_PUBLIC_SHA256` 核对受信任的公钥指纹。文档里的 FINLEAN_PROJECT、FINLEAN_HOME 和 FINLEAN_ENV 由部署者指定。内网执行端的外部依赖仍需由本机中转。

# Lean4Finance

**English** · [简体中文](README.zh-CN.md)

**AI reads the report. Lean checks the reasoning.**

Lean4Finance is an open-source toolkit for checking financial research and models with Lean 4. Trace a claim to the source, inspect the assumptions and replay the proof. The examples cover NVIDIA equity research and company filings in English and Chinese.

[**Website**](https://tianyufan0504.github.io/Lean4Finance/?lang=en) · [**User guide**](https://tianyufan0504.github.io/Lean4Finance/?lang=en#review) · [**Interactive example**](https://tianyufan0504.github.io/Lean4Finance/?lang=en#comparison) · [**Study report**](research_v2/P0_11_13_RESULTS.md) · [**FinLean 1.6**](finlean-plugin-1.6/README.md) · [MIT](LICENSE)

[![Lean4Finance · The calculated and reported expense ratios do not overlap even after allowing for rounding](docs/cover.svg)](https://tianyufan0504.github.io/Lean4Finance/?lang=en#comparison)

[Quick start](#quick-start) · [Verification records](#verification-records) · [How it works](#how-it-works) · [Install the plugin](#install-the-plugin) · [Contributing](#contributing)

## Can $2.21 billion be 9.3% of $30.04 billion?

[Page 5 of the August 30, 2024 Zacks report on NVIDIA](https://public.fidelityresearch.com/NationalFinancialNet/Api/PDF?doctag=NVDA_20240830&feedID=7127&versionTag=1#page=5) gives quarterly revenue, non-GAAP operating expenses and an expense ratio. Dividing the two amounts yields a different ratio from the one in the text.

| Q2 FY2025 | Zacks report | NVIDIA earnings release |
|---|---:|---:|
| Revenue | $30.04 billion | $30.04 billion |
| Non-GAAP operating expenses | $2.21 billion | $2.792 billion |
| Expenses divided by revenue | ≈ 7.36% | ≈ 9.29% |

**Could rounding explain the gap?** Allow half a unit in the last displayed place for each amount and percentage, including both endpoints. Even the highest possible expenses divided by the lowest possible revenue give a ratio below 7.375%. A ratio displayed as 9.3% must reach at least 9.25%.

[Six Lean theorems](experiments/nvda20/supplement/Zacks.lean) check the rational intervals and the company’s reported values. [NVIDIA’s non-GAAP table](https://nvidianews.nvidia.com/news/nvidia-announces-financial-results-for-second-quarter-fiscal-2025/) helps identify which input to investigate. This follow-up proof rules out rounding under the stated assumptions. It cannot establish why the figures differ or invalidate the price target or rating on its own.

Explore other cases in your browser.

- [Which year starts Morningstar’s 29% growth forecast?](https://tianyufan0504.github.io/Lean4Finance/?lang=en#morning) Change the base year and see how much growth has to occur in the first year.
- [Why is a $157 target off by nine cents?](https://tianyufan0504.github.io/Lean4Finance/?lang=en#zacks) Change the display precision and see when the figures reconcile.
- [How much does the cash flow assumption matter?](experiments/nvda20/proofs/hf-c2.lean#L52-L57) Check why two cash flow figures imply a difference of more than $12.90 per share under the Henry Fund report’s timing, discounting and share-count assumptions.

## Quick start

### 1. Explore the examples

[Visit the website](https://tianyufan0504.github.io/Lean4Finance/?lang=en) or download the repository and open [docs/index.html](docs/index.html) in your browser. Select **EN** or **中文** in the header. The cases, charts and searchable financial library work offline. Links to publishers and GitHub require internet access.

The [filing walkthroughs](https://tianyufan0504.github.io/Lean4Finance/?lang=en#review/examples) include source links, downloadable Lean proofs and step-by-step checks for Shanxi Fen Wine and GlobalSCAPE.

### 2. Run a standalone proof

Install [elan](https://github.com/leanprover/elan), then run these commands at the repository root. Both examples use only the Lean standard library. You can run them without the plugin, Mathlib or a remote server.

```sh
elan toolchain install leanprover/lean4:v4.36.0
lean experiments/nvda20/supplement/Zacks.lean
lean experiments/nvda20/proofs/hf-c2.lean
```

To inspect a failed proof, open the [rejected Zacks submission](experiments/nvda20/diagnostics/z5-c2.lean.txt) and [diagnostic records](experiments/nvda20/runs.json). The model scaled EPS by 1,000 in one calculation and by 100 in another. Lean rejected the resulting claim `7390 < 792`. Reviewing the source revealed the unit mismatch.

### 3. Build the shared library

The full project uses [Lean 4.36.0](lean-toolchain) and [Mathlib v4.36.0](lakefile.toml). The first build downloads dependencies and cached build artifacts.

```sh
lake exe cache get
lake build ResearchCore
lake build
```

The [FinLean 1.6 library snapshot](https://tianyufan0504.github.io/Lean4Finance/?lang=en#library) contains 39 modules and 718 public declarations, including 292 theorems. Search for EPS, growth, cash flow, accounting definitions or valuation. These counts describe the reusable library. The study below counts theorems generated for individual reports separately.

## Verification records

[Browse the original reports and Lean files](https://tianyufan0504.github.io/Lean4Finance/?lang=en#comparison/rows) for 20 English-language NVIDIA reports. Eighteen files passed verification and two did not. The passing files contain 341 theorems, including numerical checks, helper lemmas and conditional results.

Check the financial definitions, units and periods before reading each theorem. A successful proof covers the stated claim under its assumptions. If Lean refutes a claim, review the extracted figures and model definitions before attributing the error to the report.

[Sources and versions](experiments/nvda20/manifest.csv) · [Proof files](experiments/nvda20/proofs/) · [Experiment archive and reproduction instructions](experiments/nvda20/README.md)

## How it works

| Stage | What happens | Output |
|---|---|---|
| Read | Extract text from PDF or HTML, or cells, formulas and cached values from XLSX. | Document fingerprint, page numbers and evidence locations |
| Model | Claude Code distinguishes reported facts, forecasts, interpretations and claims, then writes Lean definitions. | Variables, assumptions and propositions |
| Verify | The default native workflow freezes a compilable specification before adding proofs. It retains failures and diagnostics. | Proved or refuted claims, checks of individual instances and unresolved goals |
| Review | A separate session checks the proof against the source, including units, timing, rounding and scope. | Interpretation review, supporting evidence and source code |

The table describes the plugin’s default workflow. In the NVDA-20 study, the model used Lean’s standard library and had one revision attempt. The study did not freeze every original proposition, so a revision could change the question.

**Lean checks whether the stated assumptions imply a formal claim.** Verifying that the figures came from the right row, that EPS estimates cover the same period or that customers will fulfill orders requires evidence from the report or other sources. A missing proof alone does not make a claim false.

## Install the plugin

FinLean 1.6 is a Claude Code plugin. A full audit currently uses a macOS client and a self-hosted Linux verifier. The package does not include a hosted verification service. You can skip this section to explore the site or run the standalone examples.

### Client

Set up Claude Code and Python 3.12. Use only documents you have permission to process. Run the following at the repository root or in the root of the extracted [installation package](releases/FinLean-Shared-1.6.zip). Keep the directory and virtual environment in place.

```sh
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install pymupdf openpyxl lxml
python finlean-plugin-1.6/install.py install --host claude
~/.local/bin/finlean --version
```

To verify the ZIP before extraction, download the [checksum file](releases/FinLean-Shared-1.6.zip.sha256) to the same directory and run `shasum -a 256 -c FinLean-Shared-1.6.zip.sha256`. The installer registers a local marketplace and CLI for the current user and stores the runtime paths in `~/.config/finlean/global.json`. If a verifier is already configured, installation also checks the environment and builds the shared library.

### Connect an existing verifier

The verifier needs Lean 4.36.0, matching Mathlib dependencies, the project environment script, isolated execution accounts, Landlock and libseccomp. Review the [runner](artifacts/full/native_runner.py) and [native verification notes](research_v2/P0_9.md). Set `FINLEAN_SSH_HOST` to your SSH alias, `FINLEAN_PROJECT` to the remote project’s absolute path and `FINLEAN_ENV` to the absolute path of its runtime environment.

```sh
python finlean-plugin-1.6/install.py configure --host claude \
  --alias "${FINLEAN_SSH_HOST}" --project "${FINLEAN_PROJECT}" --env "${FINLEAN_ENV}"
~/.local/bin/finlean doctor --json
~/.local/bin/finlean library build
~/.local/bin/finlean library stats
```

Restart Claude Code after the first configuration. Use `/finlean:global` or `/finlean:audit`. Alternatively, run the CLI directly, replacing the sample paths with your own documents and proof files.

```sh
~/.local/bin/finlean global report.pdf
~/.local/bin/finlean global model.xlsx --stdlib
~/.local/bin/finlean audit report.pdf --lean Audit.lean
~/.local/bin/finlean global --serve
```

Open the [local workbench](http://127.0.0.1:8787/native.html) to inspect the source, Lean code and verification records. The public demo does not connect to your service. The `--stdlib` flag skips shared library retrieval and still requires the verifier. You can submit an existing proof for direct checking. The legacy DSL is optional. See the [installation and extension guide](finlean-plugin-1.6/README.md).

### Data and security

- The model service configured in Claude Code receives document text, excerpts or spreadsheet contents. The remote verifier receives Lean source code, which can include quotes and financial figures. Confirm that you have permission to process these materials.
- PDF text extraction can omit figures or change column order. Spreadsheet caches may be stale. The workflow checks supported formulas and available values without running macros. Keep restricted documents, credentials and service configurations out of the repository.
- Inspect unfamiliar files and code in an isolated environment. Use the workbench only in a trusted local environment. If GitHub private vulnerability reporting is enabled, use it for security issues. Keep sensitive information out of public issues.

## Repository map

| Path | Contents |
|---|---|
| [docs](docs/) | Bilingual website, interactive examples and verification records |
| [experiments/nvda20](experiments/nvda20/) | Protocol, anonymized labels, replay scripts and successful and failed submissions |
| [ResearchCore](ResearchCore/) · [ResearchExtensions](ResearchExtensions/) | Shared financial definitions, theorems and extensions |
| [ReportModels](ReportModels/) · [ReportCorpus](ReportCorpus/) | Report-specific models and curated proofs |
| [finlean-plugin-1.6](finlean-plugin-1.6/) · [workbench](workbench/) | Current plugin and local workbench |
| [artifacts/full](artifacts/full/) · [research_pipeline](research_pipeline/) | Verification pipeline and implementation |
| [research_v2](research_v2/) · [Project plan](research_v2/PROJECT_PLAN.md) | Design, research notes and limitations |
| [PROJECT_HISTORY.md](PROJECT_HISTORY.md) | Earlier experiments and version history |

We retain earlier versions, failed attempts and research records for review. Some historical links refer to restricted originals or local outputs that are not distributed. An early fund case uses external inputs from a [pinned version of Finance Last Exam](https://github.com/MiniMax-AI/Finance-Last-Exam/tree/d00e01870df20522841be5210b47d502f4e9642c/public_tasks/cn-redemption-shock-long/environment/workspace). See the [data audit script](artifacts/fle-data/data_audit.py).

## Contributing

Use [Issues](https://github.com/TianyuFan0504/Lean4Finance/issues) to report a misreading or a reproducible problem. Include the publication date, a public source link, a page or cell reference, the calculation basis and the expected result. When revising a theorem, explain any changes to its assumptions and preserve the original claim’s status. For new research samples, use English-language reports on NVIDIA and avoid uploading restricted originals.

[Lean-CN-Law](https://lean-cn-law.com/) inspired the presentation of public examples alongside technical proofs. Lean4Finance is independent and does not represent the views of any publisher, covered company or model provider. It does not provide investment advice.

## License

Original project material is available under the [MIT License](LICENSE). Third-party components retain their own terms. See [third-party notices](THIRD_PARTY_NOTICES.md). Rights to research reports, data, trademarks and external materials remain with their respective owners.

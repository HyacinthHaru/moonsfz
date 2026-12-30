# moonsfz

[mooncakes.io](https://mooncakes.io/docs/HyacinthHaru/moonsfz)

纯 MoonBit 实现的 **SFZ v1 / v2 采样音源格式（`.sfz`）** 解析、Opcode 语义校验、层级继承求解与 MIDI 触发匹配库。零外部 C FFI 依赖，原生支持 `wasm`、`wasm-gc`、`js` 与 `native` 全目标后端。

Pure-MoonBit **SFZ v1 / v2 sample instrument format** parser, semantic opcode linter, hierarchy cascade resolver, and MIDI trigger matching engine. Zero C FFI dependencies across `wasm`, `wasm-gc`, `js`, and `native`.

## 核心架构与特性 / Architecture & Scope

```text
.sfz Source ──▶ Preprocessor (#define / #include)
            ──▶ Lexer & Section Parser (<control>/<global>/<master>/<group>/<region>/...)
            ──▶ Semantic Opcode Validator (Diagnostic codes E000..W002+)
            ──▶ Hierarchy Cascade Resolver & MIDI Trigger Engine
```

- **SFZ 语法解析（Lexer & Parser）**：支持行注释 `//`、块注释 `/* ... */`（保留行列号 `SourceSpan`）、`#define` / `#include` 预处理指令收集、标准与扩展 `<header>` 解析，以及含空格采样路径（如 `sample=grand soft C4.wav`）的无引号多 Opcode 同行切分。
- **音高与范围语义校验（Semantic Linter）**：支持 MIDI 整数（`0..127`）与国际音高记号（IPN，如 `c4`、`C#4`、`bb2`、`c-1`）双向解析；检测孤立 Opcode、同节重复声明、越界音高/力度、反转区间（`lokey > hikey` / `lovel > hivel`）及缺失采样声明。
- **层级继承与触发匹配（Cascade & Trigger Engine）**：按 `<control>` (`default_path`) 与 `<global>` → `<master>` → `<group>` → `<region>` 作用域规则合并有效参数，给定 MIDI Note-On（音高 + 力度）即可计算命中的采样 Region。
- **无损格式化与采样资源预检（Lossless CST & Asset Preflight）**：基于 CST 保留注释、指令顺序与未展开宏引用的 `format_sfz_lossless`；结合磁盘目录项与 WAV / FLAC 头部元数据检查采样文件缺失（`E015`）、路径大小写不一致（`W008`）以及 `offset` / `end` / `loop_start` / `loop_end` 帧索引越界（`E016`）。

## 安装 / Installation

作为 MoonBit 库安装：

```bash
moon add HyacinthHaru/moonsfz
```

在 `moon.pkg` 中引入：

```text
import {
  "HyacinthHaru/moonsfz" @sfz
}
```

从源码构建命令行工具：

```bash
git clone https://github.com/HyacinthHaru/moonsfz.git && cd moonsfz && moon build --target native --release cmd/main
```

## 快速上手 / Quick Start

```mbt check
///|
test {
  let patch =
    #|#define $SPLIT 64
    #|<control>
    #|default_path=samples\
    #|<group>
    #|lokey=c3 hikey=c5 pitch_keycenter=c4
    #|<region>
    #|lovel=1 hivel=$SPLIT sample=piano_soft.wav
    #|<region>
    #|lovel=65 hivel=127 sample=piano_forte.wav
  let doc = @moonsfz.parse_sfz(patch)
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  assert_eq(@moonsfz.resolve_regions(doc).length(), 2)
  let hits = @moonsfz.match_regions(doc, { key: 60, velocity: 96, })
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].sample, "samples/piano_forte.wav")
  assert_eq(@moonsfz.format_midi_note(hits[0].pitch_keycenter), Some("C4"))
}
```

```mbt check
///|
test {
  let files : Map[String, String] = Map([])
  files["instruments/strings.sfz"] = (
    #|<control>
    #|default_path=samples/
    #|set_cc1=127
    #|#include "../shared/keyswitch.sfzh"
    #|<region>
    #|sw_last=c1 trigger=first sample=lead.wav
    #|<region>
    #|sw_last=c1 trigger=legato sample=legato.wav
    #|<region>
    #|lokey=46 hikey=46 group=1 off_by=2 sample=hat_open.wav
    #|<region>
    #|lokey=42 hikey=42 group=2 sample=hat_closed.wav
  )
  files["shared/keyswitch.sfzh"] = (
    #|<global>
    #|sw_lokey=c1 sw_hikey=c1 sw_default=c1
  )
  let doc = @moonsfz.parse_sfz_with_includes("instruments/strings.sfz", files)
  assert_eq(
    @moonsfz.validate_sfz_with_options(doc, @moonsfz.default_lint_options()).length(),
    0,
  )
  let state = @moonsfz.SamplerState::new(doc)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(first.triggered[0].sample, "samples/lead.wav")
  let legato = state.process(@moonsfz.NoteOn(key=64, velocity=100, rand=0.5))
  assert_eq(legato.triggered[0].sample, "samples/legato.wav")
  ignore(state.process(@moonsfz.NoteOn(key=46, velocity=100, rand=0.5)))
  let choked = state.process(@moonsfz.NoteOn(key=42, velocity=100, rand=0.5))
  assert_eq(choked.choked_groups, [1])
}
```

```mbt check
///|
test {
  let source =
    #|// keep comment
    #|#define $ROOT samples
    #|<region> sample=$ROOT/kick.wav loop_end=500 // trailing
  let formatted = @moonsfz.format_sfz_lossless(source)
  assert_true(formatted.contains("// keep comment"))
  assert_true(formatted.contains("#define $ROOT samples"))
  assert_true(formatted.contains("sample=$ROOT/kick.wav"))
  assert_true(formatted.contains("// trailing"))

  // 44-byte WAV header: mono 8-bit, block_align=1, data_size=100 -> 100 frames.
  let wav_bytes : Array[Int32] = [
    0x52, 0x49, 0x46, 0x46, 0x00, 0x00, 0x00, 0x00, 0x57, 0x41, 0x56, 0x45, 0x66,
    0x6d, 0x74, 0x20, 0x10, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0x40,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x08, 0x00, 0x64, 0x61, 0x74,
    0x61, 0x64, 0x00, 0x00, 0x00,
  ]
  let wav = Bytes::makei(wav_bytes.length(), fn(i) { wav_bytes[i].to_byte() })
  let doc = @moonsfz.parse_sfz("<region> sample=Samples/Kick.WAV loop_end=500")
  let dirs : Map[String, Array[String]] = {
    "": ["samples"],
    "samples": ["kick.wav"],
  }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = Map([])
  match @moonsfz.inspect_audio_header(wav) {
    Ok(info) => headers["samples/kick.wav"] = info
    Err(msg) => fail(msg)
  }
  let codes = @moonsfz.validate_sfz_assets(doc, dirs, headers).map(fn(d) {
    d.code
  })
  assert_true(codes.contains("W008"))
  assert_true(codes.contains("E016"))
}
```

## 运行与测试 / Build & Verify

```bash
moon check --deny-warn     # 严格静态类型与零警告检查
moon test --target all     # 在 wasm / wasm-gc / js / native 四后端运行测试套件
moon run cmd/main          # 无参数运行内置演示，退出码 0，可直接用于 CI
moon fmt                   # 代码格式化
```

### 命令行工具 / CLI

```bash
moon run cmd/main -- --help
moon run cmd/main -- --version
moon run cmd/main -- lint examples/piano/piano.sfz --spec v2
moon run cmd/main -- lint examples/piano --json
moon run cmd/main -- lint examples/piano/piano.sfz --no-assets
moon run cmd/main -- format examples/piano/piano.sfz
moon run cmd/main -- format --check examples/piano/piano.sfz
moon run cmd/main -- format examples/piano/piano.sfz --write
moon run cmd/main -- inspect examples/piano/piano.sfz
```

- `lint <file.sfz|dir>`：传入目录时递归查找以 `.sfz` 结尾的入口文件（`.sfzh` 不作为顶层入口），并从磁盘加载 `#include` 依赖展开后检查。默认同时检查采样资源：缺失文件输出 `E015`，大小写不一致输出 `W008`，WAV / FLAC 头部帧数越界输出 `E016`；加 `--no-assets` 可跳过磁盘采样检查。`--spec v1|v2` 限制目标规范版本，`--allow-vendor` 允许私有扩展，`--json` 输出确定性 JSON 数组；存在 `Error` 诊断时退出码为 1。
- `format <file.sfz>`：调用 `format_sfz_lossless` 输出格式化结果，保留注释、指令顺序与未展开宏；加 `--write`（或 `-w`）写回原文件。
- `inspect <file.sfz>`：展开 `#include` 后输出 `resolve_regions` 的 JSON 结果。
- `--version` / `-V` 打印 CLI 版本号；`format --check` 仅检查格式是否与无损格式化结果一致（不一致退出码为 1）。
- 核心库 `HyacinthHaru/moonsfz` 保持纯内存接口，不依赖 `moonbitlang/x/fs`；磁盘读写只发生在 `cmd/main`。

## 兼容范围与边界 / Specification Scope

规范数据以 [`sfzformat/sfzformat.github.io`](https://github.com/sfzformat/sfzformat.github.io) 的 `_data/sfz/syntax.yml`（CC0-1.0）为准，静态检查规则参考 [`jisaacstone/sfzlint`](https://github.com/jisaacstone/sfzlint)（MIT），按三部分界定完整交付行为：

- **语法、预处理与区块结构**：支持 `SFZ v1`（`<region>`、`<group>`）与 `SFZ v2`（`<control>`、`<global>`、`<curve>`、`<effect>`）全部标准区块头（兼容 `<master>` 层级）、`//` 与 `/* ... */` 注释、`#define` 顺序宏覆盖、`#include`（`.sfz` / `.sfzh`）内存文件表递归展开与循环引用检查、无引号含空格路径切分及反斜杠归一化。
- **静态规范检查**：覆盖 `syntax.yml` 中 `SFZ v1`（192 条）与 `SFZ v2`（205 条）全部 397 条标准 Opcode 规则（含 `loccN`/`hiccN`、`eqN_*`、`*_onccN`、`*_curveccN` 等带编号指令的归一化匹配），检查参数类型、物理取值范围、枚举值、区间上下界反转及 `<curve>` 曲线编号引用；支持指定 `v1` 或 `v2` 目标版本，对超版本指令或 ARIA / Cakewalk 私有扩展输出诊断。
- **作用域合并与触发状态机**：按 `<control>`（`default_path`、`octave_offset`、`note_offset`、`set_ccN`）及 `<global>` → `<master>` → `<group>` → `<region>` 规则合并属性并处理同级重置；针对输入 MIDI 事件与随机数维护状态机，完整处理键值偏移、力度、`trigger` 五种触发模式（含 `first` / `legato` 在押音符计数）、`sw_*` Keyswitch 切换键状态、CC / 弯音 / 触后门限、`seq_length` / `seq_position` 轮询步进、`lorand`..`hirand` 随机门限，以及 `group` / `off_by` / `off_mode` 互斥组关断输出，并提供 `format_sfz` 与 JSON 导入导出。采样资源预检只读取 WAV / FLAC 头部元数据（声道、采样率、位深、总帧数）用于路径大小写与帧索引越界检查，不做 PCM 波形解码及包络/滤波/LFO 音频合成。

## 开发路线图 / Roadmap

- [x] **Milestone 1 — 基础语法树、解析与初版检查 (`v0.1.0`)**
  - `SfzDocument` / `SfzSection` / `SfzOpcode` / `ResolvedRegion` / `SfzDiagnostic` 数据结构与行列位置记录
  - 注释剥离、含空格路径解析、`#define` 顺序宏展开、路径归一化、IPN 音名正反向转换、基础范围检查、`resolve_regions` 与 `format_sfz`
- [x] **Milestone 2 — `#include` 内存文件表展开与 `<control>` 偏移参数 (`v0.2.0`)**
  - 基于 `Map[String, String]` 的 `#include`（`.sfz` / `.sfzh`）递归展开、相对路径规范化与循环引用检查
  - `<control>` 区块 `octave_offset`、`note_offset` 与 `set_ccN` 默认状态处理
- [x] **Milestone 3 — `syntax.yml` 全量 SFZ v1/v2 Opcode 规则表与版本检查 (`v0.3.0`)**
  - 收录 `syntax.yml` 全部 397 条 `SFZ v1` / `SFZ v2` 标准 Opcode 规则与带编号指令归一化匹配，补齐 `<curve>` 引用检查
  - 支持 `v1` / `v2` 目标版本检查、私有扩展标记与未知指令拼写提示
- [x] **Milestone 4 — 有状态触发/互斥引擎与 JSON 导入导出 (`v0.4.0`)**
  - 实现 `first` / `legato` 连奏计数、`sw_*` Keyswitch 状态、CC / 弯音 / 触后门限、`seq_length` / `seq_position` 轮询、`lorand` / `hirand` 随机门限与 `group` / `off_by` / `off_mode` 互斥组关断状态机
  - 支持 JSON 导入导出与规范对照测试集

## 开源许可 / License

本项目采用 Apache-2.0 许可证。第三方规范与参考项目归属声明见 [NOTICE](./NOTICE)。

# moonsfz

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

## 运行与测试 / Build & Verify

```bash
moon check --deny-warn     # 严格静态类型与零警告检查
moon test --target all     # 在 wasm / wasm-gc / js / native 四后端运行测试套件
moon run cmd/main          # 运行多文件 #include、规范检查、触发状态机与 JSON 导出综合示例
moon fmt                   # 代码格式化
```

## 兼容范围与边界 / Specification Scope

规范数据以 [`sfzformat/sfzformat.github.io`](https://github.com/sfzformat/sfzformat.github.io) 的 `_data/sfz/syntax.yml`（CC0-1.0）为准，静态检查规则参考 [`jisaacstone/sfzlint`](https://github.com/jisaacstone/sfzlint)（MIT），按三部分界定完整交付行为：

- **语法、预处理与区块结构**：支持 `SFZ v1`（`<region>`、`<group>`）与 `SFZ v2`（`<control>`、`<global>`、`<curve>`、`<effect>`）全部标准区块头（兼容 `<master>` 层级）、`//` 与 `/* ... */` 注释、`#define` 顺序宏覆盖、`#include`（`.sfz` / `.sfzh`）内存文件表递归展开与循环引用检查、无引号含空格路径切分及反斜杠归一化。
- **静态规范检查**：覆盖 `syntax.yml` 中 `SFZ v1`（192 条）与 `SFZ v2`（205 条）全部 397 条标准 Opcode 规则（含 `loccN`/`hiccN`、`eqN_*`、`*_onccN`、`*_curveccN` 等带编号指令的归一化匹配），检查参数类型、物理取值范围、枚举值、区间上下界反转及 `<curve>` 曲线编号引用；支持指定 `v1` 或 `v2` 目标版本，对超版本指令或 ARIA / Cakewalk 私有扩展输出诊断。
- **作用域合并与触发状态机**：按 `<control>`（`default_path`、`octave_offset`、`note_offset`、`set_ccN`）及 `<global>` → `<master>` → `<group>` → `<region>` 规则合并属性并处理同级重置；针对输入 MIDI 事件与随机数维护状态机，完整处理键值偏移、力度、`trigger` 五种触发模式（含 `first` / `legato` 在押音符计数）、`sw_*` Keyswitch 切换键状态、CC / 弯音 / 触后门限、`seq_length` / `seq_position` 轮询步进、`lorand`..`hirand` 随机门限，以及 `group` / `off_by` / `off_mode` 互斥组关断输出，并提供 `format_sfz` 与 JSON 导入导出。不涉及音频文件解码及包络/滤波/LFO 的 PCM 波形合成。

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
- [x] **Milestone 4 — 有状态触发/互斥引擎与 JSON 导入导出 (`v1.0.0`)**
  - 实现 `first` / `legato` 连奏计数、`sw_*` Keyswitch 状态、CC / 弯音 / 触后门限、`seq_length` / `seq_position` 轮询、`lorand` / `hirand` 随机门限与 `group` / `off_by` / `off_mode` 互斥组关断状态机
  - 支持 JSON 导入导出与规范对照测试集

## 开源许可 / License

Apache-2.0

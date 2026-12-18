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

## 运行与测试 / Build & Verify

```bash
moon check --deny-warn     # 严格静态类型与零警告检查
moon test --target all     # 在 wasm / wasm-gc / js / native 四后端运行测试套件
moon run cmd/main          # 运行双层力度钢琴采样触发 CLI 示例
moon fmt                   # 代码格式化
```

## 开发路线图 / Roadmap

- [x] **Milestone 1 — 核心 AST 与初版解析/校验骨架 (`v0.1.0`)**
  - `SfzDocument` / `SfzSection` / `SfzOpcode` / `SfzDiagnostic` 强类型模型与源码位置追踪
  - 注释剥离、无引号空格路径解析、IPN 音名解析、基础范围校验与四级作用域触发原型
- [ ] **Milestone 2 — 预处理器展开与虚拟文件系统 (`v0.2.0`)**
  - `#define $VAR` 宏文本替换（含 Opcode 名与值内插）
  - 基于内存 `Map[String, String]` 文件表的 `#include` 递归展开、相对路径规范化与循环引用检测
- [ ] **Milestone 3 — SFZ v1/v2 强类型 Opcode 字典与深度 Linter (`v0.3.0`)**
  - 覆盖 150+ 标准 SFZ v1/v2 Opcode（包络 `ampeg_*`、滤波器 `cutoff`/`resonance`/`fil_type`、循环模式 `loop_mode`、弯音与包络调制等）的类型与物理单位范围校验
  - 未知 Opcode 拼写近似提示与采样路径存在性检查钩子
- [ ] **Milestone 4 — 有状态触发引擎、格式化器与 JSON 导出 (`v1.0.0`)**
  - 支持 Round-Robin（`seq_length` / `seq_position`）、随机层（`lorand` / `hirand`）、CC 控制器条件（`loccN` / `hiccN`）与释放触发（`trigger=release`）
  - SFZ 规范化 Pretty-Printer（Formatter）与确定性 JSON Schema 导出

## 开源许可 / License

Apache-2.0

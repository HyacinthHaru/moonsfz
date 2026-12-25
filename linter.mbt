///|
/// Default semantic lint options: allow standard SFZ v1/v2 and warn on
/// vendor-specific extensions.
pub fn default_lint_options() -> LintOptions {
  { max_version: None, allow_vendor_extensions: false, }
}

///|
/// Run baseline structural and semantic checks over a parsed `SfzDocument`.
pub fn validate_sfz(doc : SfzDocument) -> Array[SfzDiagnostic] {
  validate_sfz_with_options(doc, {
    max_version: None,
    allow_vendor_extensions: true,
  })
}

///|
fn is_vendor_version(ver : SfzSpecVersion) -> Bool {
  match ver {
    Aria | Cakewalk | CakewalkV2 | LinuxSampler | Sfizz => true
    V1 | V2 => false
  }
}

///|
fn version_rank(ver : SfzSpecVersion) -> Int32 {
  match ver {
    V1 => 1
    V2 => 2
    Aria => 3
    Cakewalk => 4
    CakewalkV2 => 5
    LinuxSampler => 6
    Sfizz => 7
  }
}

///|
fn version_label(ver : SfzSpecVersion) -> String {
  match ver {
    V1 => "v1"
    V2 => "v2"
    Aria => "aria"
    Cakewalk => "cakewalk"
    CakewalkV2 => "cakewalk_v2"
    LinuxSampler => "linuxsampler"
    Sfizz => "sfizz"
  }
}

///|
fn is_standard_version(ver : SfzSpecVersion) -> Bool {
  match ver {
    V1 | V2 => true
    Aria | Cakewalk | CakewalkV2 | LinuxSampler | Sfizz => false
  }
}

///|
fn parse_integer_double(raw : String) -> Double? {
  let chars = raw.to_array()
  let n = chars.length()
  if n == 0 {
    return None
  }
  let mut idx = 0
  let mut sign = 1.0
  if chars[0] == '-' {
    sign = -1.0
    idx = 1
  }
  if idx >= n {
    return None
  }
  let mut value = 0.0
  while idx < n {
    let c = chars[idx]
    if c < '0' || c > '9' {
      return None
    }
    value = value * 10.0 + (c.to_int() - '0'.to_int()).to_double()
    idx = idx + 1
  }
  Some(value * sign)
}

///|
fn option_matches(options : Array[String], raw : String) -> Bool {
  let lowered = raw.to_lower()
  for opt in options {
    if opt.to_lower() == lowered {
      return true
    }
  }
  false
}

///|
fn value_out_of_range(value : Double, spec : OpcodeSpec) -> Bool {
  match spec.min_val {
    Some(min_v) => if value < min_v { return true }
    None => ()
  }
  match spec.max_val {
    Some(max_v) => if value > max_v { return true }
    None => ()
  }
  false
}

///|
fn validate_spec_value(
  op : SfzOpcode,
  spec : OpcodeSpec,
  options : LintOptions,
  out : Array[SfzDiagnostic],
) -> Unit {
  let raw = op.raw_value
  if spec.accepts_note_name {
    if (op.name == "lokey" || op.name == "hikey") && raw == "-1" {
      match options.max_version {
        Some(V1) =>
          out.push({
            code: "E002",
            severity: Error,
            message: "MIDI note value `-1` for `\{op.name}` is not allowed in SFZ v1",
            span: op.span,
          })
        _ => ()
      }
      return
    }
    match parse_midi_note(raw) {
      Some(v) =>
        if value_out_of_range(v.to_double(), spec) {
          out.push({
            code: "E002",
            severity: Error,
            message: "MIDI note value `\{raw}` for `\{op.name}` out of range",
            span: op.span,
          })
        }
      None =>
        out.push({
          code: "E002",
          severity: Error,
          message: "Invalid MIDI note literal `\{raw}` for `\{op.name}`",
          span: op.span,
        })
    }
    if spec.options.length() > 0 && !option_matches(spec.options, raw) {
      out.push({
        code: "E009",
        severity: Error,
        message: "Unsupported enum value `\{raw}` for `\{op.name}`",
        span: op.span,
      })
    }
    return
  }
  match spec.value_type {
    Integer =>
      match parse_integer_double(raw) {
        Some(v) =>
          if value_out_of_range(v, spec) {
            out.push({
              code: "E002",
              severity: Error,
              message: "Integer value `\{raw}` for `\{op.name}` out of range",
              span: op.span,
            })
          }
        None =>
          out.push({
            code: "E002",
            severity: Error,
            message: "Invalid integer literal `\{raw}` for `\{op.name}`",
            span: op.span,
          })
      }
    Float =>
      match parse_float(raw) {
        Some(v) =>
          if value_out_of_range(v, spec) {
            out.push({
              code: "E008",
              severity: Error,
              message: "Numeric value `\{raw}` for `\{op.name}` out of range",
              span: op.span,
            })
          }
        None =>
          out.push({
            code: "E008",
            severity: Error,
            message: "Invalid numeric literal `\{raw}` for `\{op.name}`",
            span: op.span,
          })
      }
    Text => ()
    Any =>
      match (spec.min_val, spec.max_val) {
        (None, None) => ()
        _ =>
          match parse_float(raw) {
            Some(v) =>
              if value_out_of_range(v, spec) {
                out.push({
                  code: "E008",
                  severity: Error,
                  message: "Numeric value `\{raw}` for `\{op.name}` out of range",
                  span: op.span,
                })
              }
            None =>
              out.push({
                code: "E008",
                severity: Error,
                message: "Invalid numeric literal `\{raw}` for `\{op.name}`",
                span: op.span,
              })
          }
      }
  }
  if spec.options.length() > 0 && !option_matches(spec.options, raw) {
    out.push({
      code: "E009",
      severity: Error,
      message: "Unsupported enum value `\{raw}` for `\{op.name}`",
      span: op.span,
    })
  }
}

///|
fn check_modulated_cc_indices(
  op : SfzOpcode,
  options : LintOptions,
  out : Array[SfzDiagnostic],
) -> Unit {
  if parse_cc_opcode(op.name) is Some(_) ||
    parse_set_cc_opcode(op.name) is Some(_) {
    return
  }
  let max_cc = match options.max_version {
    Some(V1) => 127
    _ => if options.allow_vendor_extensions { 155 } else { 137 }
  }
  let chars = op.name.to_lower().to_array()
  let n = chars.length()
  let mut i = 0
  while i + 2 < n {
    if chars[i] == 'c' &&
      chars[i + 1] == 'c' &&
      chars[i + 2] >= '0' &&
      chars[i + 2] <= '9' {
      let num_start = i + 2
      let mut j = num_start
      while j < n && chars[j] >= '0' && chars[j] <= '9' {
        j = j + 1
      }
      let cc = digits_to_int(chars, num_start, j)
      if cc < 0 || cc > max_cc {
        out.push({
          code: "E010",
          severity: Error,
          message: "MIDI CC index `\{cc}` in `\{op.name}` out of range 0..\{max_cc}",
          span: op.span,
        })
      }
      i = j
    } else {
      i = i + 1
    }
  }
}

///|
fn levenshtein_distance(a : String, b : String) -> Int32 {
  let ac = a.to_array()
  let bc = b.to_array()
  let an = ac.length()
  let bn = bc.length()
  if an == 0 {
    return bn
  }
  if bn == 0 {
    return an
  }
  let mut prev : Array[Int32] = []
  for j = 0; j <= bn; j = j + 1 {
    prev.push(j)
  }
  for i = 1; i <= an; i = i + 1 {
    let curr : Array[Int32] = []
    curr.push(i)
    for j = 1; j <= bn; j = j + 1 {
      let cost = if ac[i - 1] == bc[j - 1] { 0 } else { 1 }
      let mut v = prev[j] + 1
      let ins = curr[j - 1] + 1
      if ins < v {
        v = ins
      }
      let sub = prev[j - 1] + cost
      if sub < v {
        v = sub
      }
      curr.push(v)
    }
    prev = curr
  }
  prev[bn]
}

///|
fn suggest_opcode_name(raw_lower : String) -> String? {
  let mut best : String? = None
  let mut best_dist = 3
  let raw_len = raw_lower.length()
  for name, spec in opcode_specs_table {
    if is_standard_version(spec.version) {
      let candidate = name.to_lower()
      let diff = raw_len - candidate.length()
      if diff >= -2 && diff <= 2 {
        let dist = levenshtein_distance(raw_lower, candidate)
        if dist <= 2 && dist < best_dist {
          best = Some(name)
          best_dist = dist
        }
      }
    }
  }
  best
}

///|
fn check_int_pair(
  out : Array[SfzDiagnostic],
  pairs : Map[String, (Int32, SourceSpan)],
  lo_name : String,
  hi_name : String,
) -> Unit {
  match (pairs.get(lo_name), pairs.get(hi_name)) {
    (Some((lo_v, span)), Some((hi_v, _))) =>
      if lo_v > hi_v {
        out.push({
          code: "E003",
          severity: Error,
          message: "Inverted range: `\{lo_name}` (\{lo_v}) > `\{hi_name}` (\{hi_v})",
          span,
        })
      }
    _ => ()
  }
}

///|
fn check_float_pair(
  out : Array[SfzDiagnostic],
  pairs : Map[String, (Double, SourceSpan)],
  lo_name : String,
  hi_name : String,
) -> Unit {
  match (pairs.get(lo_name), pairs.get(hi_name)) {
    (Some((lo_v, span)), Some((hi_v, _))) =>
      if lo_v > hi_v {
        out.push({
          code: "E003",
          severity: Error,
          message: "Inverted range: `\{lo_name}` (\{lo_v}) > `\{hi_name}` (\{hi_v})",
          span,
        })
      }
    _ => ()
  }
}

///|
priv struct EffectiveRegion {
  span : SourceSpan
  opcodes : Map[String, String]
  scope_id : Int32
  default_path : String
  local_spans : Map[String, SourceSpan]
}

///|
fn collect_effective_regions(doc : SfzDocument) -> Array[EffectiveRegion] {
  let regions : Array[EffectiveRegion] = []
  let global_ops : Map[String, String] = Map([])
  let master_ops : Map[String, String] = Map([])
  let group_ops : Map[String, String] = Map([])
  let mut default_path = ""
  let mut scope_id = 0
  for section in doc.sections {
    match section.kind {
      Control =>
        for op in section.opcodes {
          if op.name == "default_path" {
            default_path = op.raw_value
          }
        }
      Global => {
        scope_id = scope_id + 1
        global_ops.clear()
        master_ops.clear()
        group_ops.clear()
        apply_region_state(section.opcodes, global_ops)
      }
      Master => {
        scope_id = scope_id + 1
        master_ops.clear()
        group_ops.clear()
        apply_region_state(section.opcodes, master_ops)
      }
      Group => {
        scope_id = scope_id + 1
        group_ops.clear()
        apply_region_state(section.opcodes, group_ops)
      }
      Region => {
        let eff : Map[String, String] = Map([])
        for k, v in global_ops {
          eff[k] = v
        }
        for k, v in master_ops {
          eff[k] = v
        }
        for k, v in group_ops {
          eff[k] = v
        }
        apply_region_state(section.opcodes, eff)
        let local_spans : Map[String, SourceSpan] = Map([])
        for op in section.opcodes {
          if !local_spans.contains(op.name) {
            local_spans[op.name] = op.span
          }
        }
        regions.push({
          span: section.span,
          opcodes: eff,
          scope_id,
          default_path,
          local_spans,
        })
      }
      _ => ()
    }
  }
  regions
}

///|
fn is_prefixed_number(name : String, prefix : String) -> Bool {
  if !name.has_prefix(prefix) {
    return false
  }
  let chars = name.to_array()
  let start = prefix.length()
  if start >= chars.length() {
    return false
  }
  for i = start; i < chars.length(); i = i + 1 {
    let c = chars[i]
    if c < '0' || c > '9' {
      return false
    }
  }
  true
}

///|
fn is_control_only_opcode(name : String, normalized : NormalizedOpcode) -> Bool {
  if name == "default_path" || name == "octave_offset" || name == "note_offset" {
    return true
  }
  match parse_set_cc_opcode(name) {
    Some(_) => return true
    None => ()
  }
  if is_prefixed_number(name, "set_realcc") ||
    is_prefixed_number(name, "label_cc") ||
    is_prefixed_number(name, "label_key") {
    return true
  }
  normalized.pattern == "hint_*"
}

///|
fn is_curve_point_opcode(
  _op : SfzOpcode,
  normalized : NormalizedOpcode,
) -> Bool {
  if normalized.pattern != "vN" || normalized.numbers.length() != 1 {
    return false
  }
  let (_, value) = normalized.numbers[0]
  value >= 0 && value <= 127
}

///|
fn is_region_voice_opcode(name : String) -> Bool {
  if name.has_prefix("ampeg_") {
    return true
  }
  match name {
    "sample"
    | "key"
    | "lokey"
    | "hikey"
    | "lovel"
    | "hivel"
    | "volume"
    | "pan"
    | "transpose"
    | "tune"
    | "loop_mode"
    | "trigger"
    | "cutoff"
    | "resonance"
    | "group"
    | "off_by" => true
    _ => false
  }
}

///|
fn check_opcode_header_scope(
  section : SfzSection,
  op : SfzOpcode,
  normalized : NormalizedOpcode,
  out : Array[SfzDiagnostic],
) -> Unit {
  match section.kind {
    Curve =>
      if op.name != "curve_index" && !is_curve_point_opcode(op, normalized) {
        out.push({
          code: "W005",
          severity: Warning,
          message: "Opcode `\{op.name}` is not allowed inside `<\{section.raw_header}>` section",
          span: op.span,
        })
      }
    Control =>
      if !is_control_only_opcode(op.name, normalized) &&
        op.name != "define" &&
        is_region_voice_opcode(op.name) {
        out.push({
          code: "W005",
          severity: Warning,
          message: "Region/voice opcode `\{op.name}` is not allowed inside `<\{section.raw_header}>` section",
          span: op.span,
        })
      }
    _ =>
      if is_control_only_opcode(op.name, normalized) {
        out.push({
          code: "W005",
          severity: Warning,
          message: "Control-only opcode `\{op.name}` is not allowed inside `<\{section.raw_header}>` section",
          span: op.span,
        })
      }
  }
}

///|
fn is_integer_literal(raw : String?) -> Bool {
  match raw {
    Some(s) => parse_uint(s) is Some(_)
    None => true
  }
}

///|
fn effective_int_or(
  eff : Map[String, String],
  name : String,
  default : Int32,
) -> Int32 {
  match eff.get(name) {
    Some(raw) =>
      match parse_uint(raw) {
        Some(v) => v
        None => default
      }
    None => default
  }
}

///|
fn effective_float_or(
  eff : Map[String, String],
  name : String,
  default : Double,
) -> Double {
  match eff.get(name) {
    Some(raw) =>
      match parse_float(raw) {
        Some(v) => v
        None => default
      }
    None => default
  }
}

///|
fn effective_lower_or(
  eff : Map[String, String],
  name : String,
  default : String,
) -> String {
  match eff.get(name) {
    Some(raw) => trim_ascii(raw).to_lower()
    None => default
  }
}

///|
fn effective_midi_key(
  eff : Map[String, String],
  name : String,
  default : Int32,
) -> Int32 {
  match eff.get(name) {
    Some(raw) =>
      if raw == "-1" {
        -1
      } else {
        match parse_midi_note(raw) {
          Some(v) => v
          None => default
        }
      }
    None => default
  }
}

///|
fn effective_key_range(eff : Map[String, String]) -> (Int32, Int32) {
  let mut lokey = 0
  let mut hikey = 127
  match eff.get("key") {
    Some(raw) =>
      match parse_midi_note(raw) {
        Some(k) => {
          lokey = k
          hikey = k
        }
        None => ()
      }
    None => ()
  }
  match eff.get("lokey") {
    Some(raw) =>
      if raw == "-1" {
        lokey = -1
      } else {
        match parse_midi_note(raw) {
          Some(v) => lokey = v
          None => ()
        }
      }
    None => ()
  }
  match eff.get("hikey") {
    Some(raw) =>
      if raw == "-1" {
        hikey = -1
      } else {
        match parse_midi_note(raw) {
          Some(v) => hikey = v
          None => ()
        }
      }
    None => ()
  }
  (lokey, hikey)
}

///|
fn effective_vel_range(eff : Map[String, String]) -> (Int32, Int32) {
  let lovel = effective_int_or(eff, "lovel", 0)
  let hivel = effective_int_or(eff, "hivel", 127)
  (lovel, hivel)
}

///|
fn check_dead_region_diagnostics(
  regions : Array[EffectiveRegion],
  out : Array[SfzDiagnostic],
) -> Unit {
  for region in regions {
    let eff = region.opcodes
    match (eff.get("seq_position"), eff.get("seq_length")) {
      (Some(pos_raw), Some(len_raw)) =>
        match (parse_uint(pos_raw), parse_uint(len_raw)) {
          (Some(pos), Some(len)) =>
            if pos > 0 && len > 0 && pos > len {
              out.push({
                code: "W006",
                severity: Warning,
                message: "Dead region: `seq_position` (\{pos}) exceeds `seq_length` (\{len}); this round-robin slot can never match",
                span: region.span,
              })
            }
          _ => ()
        }
      _ => ()
    }
    let lorand = effective_float_or(eff, "lorand", 0.0)
    let hirand = effective_float_or(eff, "hirand", 1.0)
    if lorand == hirand && lorand < 1.0 {
      out.push({
        code: "W006",
        severity: Warning,
        message: "Dead region: empty random window `[\{lorand}, \{hirand})` can never match",
        span: region.span,
      })
    }
    let lokey = effective_midi_key(eff, "lokey", 0)
    let hikey = effective_midi_key(eff, "hikey", 127)
    let lokey_numeric = is_integer_literal(eff.get("lokey"))
    let hikey_numeric = is_integer_literal(eff.get("hikey"))
    if (lokey == -1 && hikey >= 0 && hikey_numeric) ||
      (hikey == -1 && lokey >= 0 && lokey_numeric) {
      out.push({
        code: "W006",
        severity: Warning,
        message: "Dead region: incomplete `-1` key range configuration disables the region",
        span: region.span,
      })
    }
  }
}

///|
fn w007_signature(eff : Map[String, String]) -> String {
  let trigger = effective_lower_or(eff, "trigger", "attack")
  let seq_length = effective_int_or(eff, "seq_length", 1)
  let seq_position = effective_int_or(eff, "seq_position", 1)
  let lorand = effective_float_or(eff, "lorand", 0.0)
  let hirand = effective_float_or(eff, "hirand", 1.0)
  let sw_last = effective_lower_or(eff, "sw_last", "")
  let sw_down = effective_lower_or(eff, "sw_down", "")
  let sw_up = effective_lower_or(eff, "sw_up", "")
  let group = effective_int_or(eff, "group", 0)
  let off_by = effective_int_or(eff, "off_by", 0)
  let pan = effective_float_or(eff, "pan", 0.0)
  let transpose = effective_int_or(eff, "transpose", 0)
  let tune = effective_int_or(eff, "tune", 0)
  let offset = effective_int_or(eff, "offset", 0)
  let sb = StringBuilder()
  sb.write_string(
    "trigger=\{trigger}|seq_length=\{seq_length}|seq_position=\{seq_position}|lorand=\{lorand}|hirand=\{hirand}|sw_last=\{sw_last}|sw_down=\{sw_down}|sw_up=\{sw_up}|group=\{group}|off_by=\{off_by}|pan=\{pan}|transpose=\{transpose}|tune=\{tune}|offset=\{offset}",
  )
  match eff.get("lochan") {
    Some(v) => sb.write_string("|lochan=\{trim_ascii(v).to_lower()}")
    None => ()
  }
  match eff.get("hichan") {
    Some(v) => sb.write_string("|hichan=\{trim_ascii(v).to_lower()}")
    None => ()
  }
  for cc = 0; cc <= 127; cc = cc + 1 {
    match eff.get("locc\{cc}") {
      Some(v) => sb.write_string("|locc\{cc}=\{v}")
      None => ()
    }
    match eff.get("hicc\{cc}") {
      Some(v) => sb.write_string("|hicc\{cc}=\{v}")
      None => ()
    }
  }
  sb.to_string()
}

///|
fn has_crossfade_opcodes(eff : Map[String, String]) -> Bool {
  for name, _ in eff {
    if name.has_prefix("xfin_") || name.has_prefix("xfout_") {
      return true
    }
  }
  false
}

///|
priv struct RegionFingerprint {
  scope_id : Int32
  sample : String
  lokey : Int32
  hikey : Int32
  lovel : Int32
  hivel : Int32
  signature : String
  span : SourceSpan
}

///|
fn check_duplicate_regions(
  regions : Array[EffectiveRegion],
  out : Array[SfzDiagnostic],
) -> Unit {
  let seen : Array[RegionFingerprint] = []
  for region in regions {
    let eff = region.opcodes
    let raw_sample = match eff.get("sample") {
      Some(v) => v
      None => ""
    }
    if raw_sample.length() == 0 {
      continue
    }
    let sample = normalize_sample_path(region.default_path, raw_sample)
    if sample.length() == 0 || has_crossfade_opcodes(eff) {
      continue
    }
    let (lokey, hikey) = effective_key_range(eff)
    let (lovel, hivel) = effective_vel_range(eff)
    let signature = w007_signature(eff)
    let mut duplicate_of : RegionFingerprint? = None
    for prev in seen {
      if prev.scope_id == region.scope_id &&
        prev.sample == sample &&
        prev.signature == signature &&
        lokey <= prev.hikey &&
        prev.lokey <= hikey &&
        lovel <= prev.hivel &&
        prev.lovel <= hivel {
        duplicate_of = Some(prev)
        break
      }
    }
    match duplicate_of {
      Some(prev) =>
        out.push({
          code: "W007",
          severity: Warning,
          message: "Duplicate overlapping region for sample `\{sample}` (matches region at line \{prev.span.line}); possible copy-paste causing phase cancellation",
          span: region.span,
        })
      None => ()
    }
    seen.push({
      scope_id: region.scope_id,
      sample,
      lokey,
      hikey,
      lovel,
      hivel,
      signature,
      span: region.span,
    })
  }
}

///|
/// Run full SFZ v1/v2 spec validation with lint options.
pub fn validate_sfz_with_options(
  doc : SfzDocument,
  options : LintOptions,
) -> Array[SfzDiagnostic] {
  let out : Array[SfzDiagnostic] = []
  for d in doc.diagnostics {
    out.push(d)
  }
  let declared_curves : Map[Int32, Bool] = Map([])
  let mut curve_order = 0
  for section in doc.sections {
    if section.kind == Curve {
      let mut explicit : Int32? = None
      for op in section.opcodes {
        if op.name == "curve_index" {
          match parse_uint(op.raw_value) {
            Some(v) => {
              explicit = Some(v)
              declared_curves[v] = true
            }
            None => ()
          }
        }
      }
      match explicit {
        Some(_) => ()
        None => declared_curves[curve_order] = true
      }
      curve_order = curve_order + 1
    }
  }
  for section in doc.sections {
    match header_spec_version(section.kind) {
      Some(ver) => {
        match options.max_version {
          Some(max_v) =>
            if version_rank(ver) > version_rank(max_v) {
              out.push({
                code: "E013",
                severity: Error,
                message: "Version violation: <\{section.raw_header}> requires \{version_label(ver)}",
                span: section.span,
              })
            }
          None => ()
        }
        if !options.allow_vendor_extensions && is_vendor_version(ver) {
          out.push({
            code: "W003",
            severity: Warning,
            message: "Vendor extension header `<\{(section.raw_header)}>` (\{version_label(ver)})",
            span: section.span,
          })
        }
      }
      None => ()
    }
    let seen : Map[String, SourceSpan] = Map([])
    let mut lokey : (Int32, SourceSpan)? = None
    let mut hikey : (Int32, SourceSpan)? = None
    let mut lovel : (Int32, SourceSpan)? = None
    let mut hivel : (Int32, SourceSpan)? = None
    let locc_map : Map[Int32, (Int32, SourceSpan)] = Map([])
    let hicc_map : Map[Int32, Int32] = Map([])
    let int_pairs : Map[String, (Int32, SourceSpan)] = Map([])
    let float_pairs : Map[String, (Double, SourceSpan)] = Map([])
    let mut has_sample = false
    for op in section.opcodes {
      if seen.contains(op.name) {
        out.push({
          code: "W001",
          severity: Warning,
          message: "Duplicate opcode `\{op.name}` in `<\{section.raw_header}>`",
          span: op.span,
        })
      } else {
        seen[op.name] = op.span
      }
      if op.name == "sample" && op.raw_value.length() > 0 {
        has_sample = true
      }
      let normalized = normalize_opcode_name(op.name)
      check_opcode_header_scope(section, op, normalized, out)
      match lookup_opcode_spec(op.name) {
        Some(spec) => {
          match options.max_version {
            Some(max_v) =>
              if version_rank(spec.version) > version_rank(max_v) {
                out.push({
                  code: "E013",
                  severity: Error,
                  message: "Version violation: opcode `\{op.name}` requires \{version_label(spec.version)}",
                  span: op.span,
                })
              }
            None => ()
          }
          if !options.allow_vendor_extensions &&
            is_vendor_version(spec.version) &&
            op.name != "curve_index" {
            out.push({
              code: "W003",
              severity: Warning,
              message: "Vendor extension opcode `\{op.name}` (\{version_label(spec.version)})",
              span: op.span,
            })
          }
          let mut skip_spec_value = false
          if op.name == "octave_offset" || op.name == "note_offset" {
            skip_spec_value = true
          }
          match parse_set_cc_opcode(op.name) {
            Some(_) => skip_spec_value = true
            None => ()
          }
          if !skip_spec_value {
            validate_spec_value(op, spec, options, out)
          }
        }
        None => {
          let lower_name = op.name.to_lower()
          match suggest_opcode_name(lower_name) {
            Some(candidate) =>
              out.push({
                code: "W004",
                severity: Warning,
                message: "Unknown opcode `\{op.name}`; did you mean `\{candidate}`?",
                span: op.span,
              })
            None =>
              out.push({
                code: "W004",
                severity: Warning,
                message: "Unknown opcode `\{op.name}`",
                span: op.span,
              })
          }
        }
      }
      if normalized.pattern.contains("curvecc") ||
        normalized.pattern == "amp_velcurve_N" {
        match parse_uint(op.raw_value) {
          Some(curve_index) =>
            if curve_index >= 7 && !declared_curves.contains(curve_index) {
              out.push({
                code: "E014",
                severity: Error,
                message: "Undefined `<curve>` reference index \{curve_index} in `\{op.name}`",
                span: op.span,
              })
            }
          None => ()
        }
      }
      if op.name == "lokey" || op.name == "hikey" {
        let parsed = if op.raw_value == "-1" {
          Some(-1)
        } else {
          parse_midi_note(op.raw_value)
        }
        match parsed {
          Some(v) =>
            if op.name == "lokey" {
              lokey = Some((v, op.span))
            } else {
              hikey = Some((v, op.span))
            }
          None => ()
        }
      } else if op.name == "lovel" || op.name == "hivel" {
        match parse_uint(op.raw_value) {
          Some(v) =>
            if op.name == "lovel" {
              lovel = Some((v, op.span))
            } else {
              hivel = Some((v, op.span))
            }
          None => ()
        }
      }
      match op.name {
        "lorand" | "hirand" | "lobpm" | "hibpm" =>
          match parse_float(op.raw_value) {
            Some(v) => float_pairs[op.name] = (v, op.span)
            None => ()
          }
        "lobend"
        | "hibend"
        | "lochanaft"
        | "hichanaft"
        | "lopolyaft"
        | "hipolyaft"
        | "loop_start"
        | "loop_end"
        | "offset"
        | "end" =>
          match parse_uint(op.raw_value) {
            Some(v) => int_pairs[op.name] = (v, op.span)
            None => ()
          }
        "sw_lokey" | "sw_hikey" =>
          match parse_midi_note(op.raw_value) {
            Some(v) => int_pairs[op.name] = (v, op.span)
            None =>
              match parse_uint(op.raw_value) {
                Some(v) => int_pairs[op.name] = (v, op.span)
                None => ()
              }
          }
        _ => ()
      }
      match parse_cc_opcode(op.name) {
        Some((is_lo, cc)) =>
          if cc < 0 || cc > 127 {
            out.push({
              code: "E010",
              severity: Error,
              message: "MIDI CC index `\{cc}` in `\{op.name}` out of range 0..127",
              span: op.span,
            })
          } else {
            match parse_uint(op.raw_value) {
              Some(v) =>
                if v >= 0 && v <= 127 {
                  if is_lo {
                    locc_map[cc] = (v, op.span)
                  } else {
                    hicc_map[cc] = v
                  }
                }
              None => ()
            }
          }
        None => ()
      }
      if op.name == "octave_offset" {
        match parse_uint(op.raw_value) {
          Some(v) =>
            if v < -10 || v > 10 {
              out.push({
                code: "E002",
                severity: Error,
                message: "Octave offset value `\{op.raw_value}` for `octave_offset` out of range -10..10",
                span: op.span,
              })
            }
          None =>
            out.push({
              code: "E002",
              severity: Error,
              message: "Invalid integer literal `\{op.raw_value}` for `octave_offset`",
              span: op.span,
            })
        }
      } else if op.name == "note_offset" {
        match parse_uint(op.raw_value) {
          Some(v) =>
            if v < -127 || v > 127 {
              out.push({
                code: "E002",
                severity: Error,
                message: "Note offset value `\{op.raw_value}` for `note_offset` out of range -127..127",
                span: op.span,
              })
            }
          None =>
            out.push({
              code: "E002",
              severity: Error,
              message: "Invalid integer literal `\{op.raw_value}` for `note_offset`",
              span: op.span,
            })
        }
      } else {
        match parse_set_cc_opcode(op.name) {
          Some((is_hdcc, cc)) =>
            if cc < 0 || cc > 127 {
              out.push({
                code: "E010",
                severity: Error,
                message: "MIDI CC index `\{cc}` in `\{op.name}` out of range 0..127",
                span: op.span,
              })
            } else {
              match parse_initial_cc_value(op.raw_value, is_hdcc) {
                Some(_) => ()
                None =>
                  out.push({
                    code: "E002",
                    severity: Error,
                    message: "CC value `\{op.raw_value}` for `\{op.name}` out of range or invalid",
                    span: op.span,
                  })
              }
            }
          None => ()
        }
      }
      check_modulated_cc_indices(op, options, out)
    }
    match (lokey, hikey) {
      (Some((lo, span)), Some((hi, _))) =>
        if lo > hi {
          out.push({
            code: "E003",
            severity: Error,
            message: "Inverted key range: `lokey` (\{lo}) > `hikey` (\{hi})",
            span,
          })
        }
      _ => ()
    }
    match (lovel, hivel) {
      (Some((lo, span)), Some((hi, _))) =>
        if lo > hi {
          out.push({
            code: "E003",
            severity: Error,
            message: "Inverted velocity range: `lovel` (\{lo}) > `hivel` (\{hi})",
            span,
          })
        }
      _ => ()
    }
    for cc, lo_pair in locc_map {
      let (lo_v, span) = lo_pair
      match hicc_map.get(cc) {
        Some(hi_v) =>
          if lo_v > hi_v {
            out.push({
              code: "E003",
              severity: Error,
              message: "Inverted CC\{cc} range: `locc\{cc}` (\{lo_v}) > `hicc\{cc}` (\{hi_v})",
              span,
            })
          }
        None => ()
      }
    }
    check_int_pair(out, int_pairs, "lobend", "hibend")
    check_int_pair(out, int_pairs, "lochanaft", "hichanaft")
    check_int_pair(out, int_pairs, "lopolyaft", "hipolyaft")
    check_int_pair(out, int_pairs, "loop_start", "loop_end")
    check_int_pair(out, int_pairs, "offset", "end")
    check_int_pair(out, int_pairs, "sw_lokey", "sw_hikey")
    check_float_pair(out, float_pairs, "lorand", "hirand")
    check_float_pair(out, float_pairs, "lobpm", "hibpm")
    if section.kind == Region && !has_sample {
      out.push({
        code: "W002",
        severity: Warning,
        message: "`<region>` does not specify a local `sample` opcode",
        span: section.span,
      })
    }
  }
  let effective_regions = collect_effective_regions(doc)
  check_dead_region_diagnostics(effective_regions, out)
  check_duplicate_regions(effective_regions, out)
  out
}

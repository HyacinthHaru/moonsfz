///|
/// Parse a MIDI note value from either integer string (`"0"`..`"127"`)
/// or International Pitch Notation (`"c4"` -> 60, `"f#3"` -> 54, `"bb2"` -> 46).
pub fn parse_midi_note(raw : String) -> Int32? {
  let chars = raw.to_lower().to_array()
  let n = chars.length()
  if n == 0 {
    return None
  }
  if chars[0] >= '0' && chars[0] <= '9' {
    let mut acc = 0
    for i = 0; i < n; i = i + 1 {
      let c = chars[i]
      if c < '0' || c > '9' {
        return None
      }
      acc = acc * 10 + (c.to_int() - '0'.to_int())
    }
    return Some(acc)
  }
  let semitone = match chars[0] {
    'c' => 0
    'd' => 2
    'e' => 4
    'f' => 5
    'g' => 7
    'a' => 9
    'b' => 11
    _ => return None
  }
  let mut idx = 1
  let mut alter = 0
  if idx < n && chars[idx] == '#' {
    alter = 1
    idx = idx + 1
  } else if idx < n && chars[idx] == 'b' {
    alter = -1
    idx = idx + 1
  }
  if idx >= n {
    return None
  }
  let mut sign = 1
  if chars[idx] == '-' {
    sign = -1
    idx = idx + 1
  }
  if idx >= n {
    return None
  }
  let mut oct = 0
  while idx < n {
    let c = chars[idx]
    if c < '0' || c > '9' {
      return None
    }
    oct = oct * 10 + (c.to_int() - '0'.to_int())
    idx = idx + 1
  }
  Some((oct * sign + 1) * 12 + semitone + alter)
}

///|
/// Format a MIDI note number (`0..127`) into canonical sharp-based IPN (`60` -> `"C4"`).
pub fn format_midi_note(note : Int32) -> String? {
  if note < 0 || note > 127 {
    return None
  }
  let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
  let pitch_class = note % 12
  let octave = note / 12 - 1
  Some("\{names[pitch_class]}\{octave}")
}

///|
fn parse_uint(raw : String) -> Int32? {
  let chars = raw.to_array()
  let n = chars.length()
  if n == 0 {
    return None
  }
  let mut sign = 1
  let mut start = 0
  if chars[0] == '-' {
    sign = -1
    start = 1
  }
  if start >= n {
    return None
  }
  let mut acc = 0
  for i = start; i < n; i = i + 1 {
    let c = chars[i]
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10 + (c.to_int() - '0'.to_int())
  }
  Some(acc * sign)
}

///|
fn parse_float(raw : String) -> Double? {
  let chars = raw.to_array()
  let n = chars.length()
  if n == 0 {
    return None
  }
  let mut sign = 1.0
  let mut idx = 0
  if chars[0] == '-' {
    sign = -1.0
    idx = 1
  } else if chars[0] == '+' {
    idx = 1
  }
  if idx >= n {
    return None
  }
  let mut int_part = 0.0
  let mut frac_part = 0.0
  let mut frac_div = 1.0
  let mut in_frac = false
  let mut digits = 0
  while idx < n {
    let c = chars[idx]
    if c == '.' && !in_frac {
      in_frac = true
    } else if c >= '0' && c <= '9' {
      let d = (c.to_int() - '0'.to_int()).to_double()
      if in_frac {
        frac_div = frac_div * 10.0
        frac_part = frac_part + d / frac_div
      } else {
        int_part = int_part * 10.0 + d
      }
      digits = digits + 1
    } else {
      return None
    }
    idx = idx + 1
  }
  if digits == 0 {
    None
  } else {
    Some((int_part + frac_part) * sign)
  }
}

///|
fn float_opcode_bounds(name : String) -> (Double, Double)? {
  match name {
    "volume" => Some((-144.0, 6.0))
    "pan" => Some((-100.0, 100.0))
    "ampeg_attack" | "ampeg_hold" | "ampeg_decay" | "ampeg_release" =>
      Some((0.0, 100.0))
    "ampeg_sustain" => Some((0.0, 100.0))
    "cutoff" => Some((1.0, 24000.0))
    "resonance" => Some((0.0, 40.0))
    "transpose" => Some((-127.0, 127.0))
    "tune" => Some((-100.0, 100.0))
    _ => None
  }
}

///|
fn enum_opcode_values(name : String) -> Array[String]? {
  match name {
    "loop_mode" =>
      Some(["no_loop", "one_shot", "loop_continuous", "loop_sustain"])
    "trigger" => Some(["attack", "release", "first", "legato", "release_key"])
    "off_mode" => Some(["fast", "normal", "time"])
    _ => None
  }
}

///|
fn parse_cc_opcode(name : String) -> (Bool, Int32)? {
  let is_lo = if name.has_prefix("locc") {
    true
  } else if name.has_prefix("hicc") {
    false
  } else {
    return None
  }
  let chars = name.to_array()
  let n = chars.length()
  if n <= 4 {
    return None
  }
  let mut cc = 0
  for i = 4; i < n; i = i + 1 {
    let c = chars[i]
    if c < '0' || c > '9' {
      return None
    }
    cc = cc * 10 + (c.to_int() - '0'.to_int())
  }
  Some((is_lo, cc))
}

///|
fn parse_set_cc_opcode(name : String) -> (Bool, Int32)? {
  let chars = name.to_array()
  let n = chars.length()
  let mut is_hdcc = false
  let mut start = 0
  if name.has_prefix("set_hdcc") {
    is_hdcc = true
    start = 8
  } else if name.has_prefix("set_cc") {
    start = 6
  } else {
    return None
  }
  if start >= n {
    return None
  }
  let mut cc = 0
  for i = start; i < n; i = i + 1 {
    let c = chars[i]
    if c < '0' || c > '9' {
      return None
    }
    cc = cc * 10 + (c.to_int() - '0'.to_int())
  }
  Some((is_hdcc, cc))
}

///|
fn parse_initial_cc_value(raw : String, is_hdcc : Bool) -> Int32? {
  if is_hdcc {
    match parse_float(raw) {
      Some(v) => if v >= 0.0 && v <= 1.0 { return Some((v * 127.0).to_int()) }
      None => ()
    }
  }
  match parse_uint(raw) {
    Some(v) => if v >= 0 && v <= 127 { Some(v) } else { None }
    None => None
  }
}

///|
fn is_midi_note_opcode(name : String) -> Bool {
  name == "lokey" ||
  name == "hikey" ||
  name == "key" ||
  name == "pitch_keycenter"
}

///|
fn is_midi_7bit_opcode(name : String) -> Bool {
  name == "lovel" || name == "hivel"
}

///|
/// Run baseline structural and semantic checks over a parsed `SfzDocument`.
pub fn validate_sfz(doc : SfzDocument) -> Array[SfzDiagnostic] {
  let out : Array[SfzDiagnostic] = []
  for d in doc.diagnostics {
    out.push(d)
  }
  for section in doc.sections {
    let seen : Map[String, SourceSpan] = Map([])
    let mut lokey : (Int32, SourceSpan)? = None
    let mut hikey : (Int32, SourceSpan)? = None
    let mut lovel : (Int32, SourceSpan)? = None
    let mut hivel : (Int32, SourceSpan)? = None
    let locc_map : Map[Int32, (Int32, SourceSpan)] = Map([])
    let hicc_map : Map[Int32, Int32] = Map([])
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
      if is_midi_note_opcode(op.name) {
        match parse_midi_note(op.raw_value) {
          Some(v) => {
            if v < 0 || v > 127 {
              out.push({
                code: "E002",
                severity: Error,
                message: "MIDI note value `\{op.raw_value}` (\{v}) for `\{op.name}` out of range 0..127",
                span: op.span,
              })
            }
            if op.name == "lokey" {
              lokey = Some((v, op.span))
            } else if op.name == "hikey" {
              hikey = Some((v, op.span))
            }
          }
          None =>
            out.push({
              code: "E002",
              severity: Error,
              message: "Invalid MIDI note literal `\{op.raw_value}` for `\{op.name}`",
              span: op.span,
            })
        }
      } else if is_midi_7bit_opcode(op.name) {
        match parse_uint(op.raw_value) {
          Some(v) => {
            if v < 0 || v > 127 {
              out.push({
                code: "E002",
                severity: Error,
                message: "Velocity value `\{op.raw_value}` for `\{op.name}` out of range 0..127",
                span: op.span,
              })
            }
            if op.name == "lovel" {
              lovel = Some((v, op.span))
            } else if op.name == "hivel" {
              hivel = Some((v, op.span))
            }
          }
          None =>
            out.push({
              code: "E002",
              severity: Error,
              message: "Invalid integer literal `\{op.raw_value}` for `\{op.name}`",
              span: op.span,
            })
        }
      } else {
        match float_opcode_bounds(op.name) {
          Some((min_v, max_v)) =>
            match parse_float(op.raw_value) {
              Some(v) =>
                if v < min_v || v > max_v {
                  out.push({
                    code: "E008",
                    severity: Error,
                    message: "Numeric value `\{op.raw_value}` for `\{op.name}` out of range \{min_v}..\{max_v}",
                    span: op.span,
                  })
                }
              None =>
                out.push({
                  code: "E008",
                  severity: Error,
                  message: "Invalid numeric literal `\{op.raw_value}` for `\{op.name}`",
                  span: op.span,
                })
            }
          None =>
            match enum_opcode_values(op.name) {
              Some(allowed) =>
                if !allowed.contains(op.raw_value.to_lower()) {
                  out.push({
                    code: "E009",
                    severity: Error,
                    message: "Unsupported enum value `\{op.raw_value}` for `\{op.name}`",
                    span: op.span,
                  })
                }
              None =>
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
                          if v < 0 || v > 127 {
                            out.push({
                              code: "E002",
                              severity: Error,
                              message: "CC value `\{op.raw_value}` for `\{op.name}` out of range 0..127",
                              span: op.span,
                            })
                          } else if is_lo {
                            locc_map[cc] = (v, op.span)
                          } else {
                            hicc_map[cc] = v
                          }
                        None =>
                          out.push({
                            code: "E002",
                            severity: Error,
                            message: "Invalid CC value `\{op.raw_value}` for `\{op.name}`",
                            span: op.span,
                          })
                      }
                    }
                  None => ()
                }
            }
        }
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
    if section.kind == Region && !has_sample {
      out.push({
        code: "W002",
        severity: Warning,
        message: "`<region>` does not specify a local `sample` opcode",
        span: section.span,
      })
    }
  }
  out
}

///|
/// Normalize SFZ `default_path` and `sample` paths (`\` -> `/`), preserving
/// built-in generator waveforms such as `*sine` or `*silence`.
pub fn normalize_sample_path(default_path : String, sample : String) -> String {
  if sample.length() == 0 {
    return ""
  }
  let clean_sample = replace_backslashes(sample)
  if clean_sample.has_prefix("*") {
    return clean_sample
  }
  let clean_base = replace_backslashes(default_path)
  if clean_base.length() == 0 {
    return clean_sample
  }
  if clean_base.has_suffix("/") {
    clean_base + clean_sample
  } else {
    clean_base + "/" + clean_sample
  }
}

///|
fn replace_backslashes(path : String) -> String {
  let buf = StringBuilder()
  let mut prev_slash = false
  for c in path.to_array() {
    let ch = if c == '\\' { '/' } else { c }
    if ch == '/' {
      if !prev_slash {
        buf.write_char('/')
      }
      prev_slash = true
    } else {
      buf.write_char(ch)
      prev_slash = false
    }
  }
  buf.to_string()
}

///|
fn apply_region_state(
  opcodes : Array[SfzOpcode],
  state : Map[String, String],
) -> Unit {
  for op in opcodes {
    state[op.name] = op.raw_value
  }
}

///|
/// Extract global `<control>` state including default path, pitch offsets,
/// and initial controller values.
pub fn extract_control_state(doc : SfzDocument) -> ControlState {
  let mut default_path = ""
  let mut octave_offset = 0
  let mut note_offset = 0
  let initial_cc : Map[Int32, Int32] = Map([])
  for section in doc.sections {
    if section.kind == Control {
      for op in section.opcodes {
        if op.name == "default_path" {
          default_path = op.raw_value
        } else if op.name == "octave_offset" {
          match parse_uint(op.raw_value) {
            Some(v) => octave_offset = v
            None => ()
          }
        } else if op.name == "note_offset" {
          match parse_uint(op.raw_value) {
            Some(v) => note_offset = v
            None => ()
          }
        } else {
          match parse_set_cc_opcode(op.name) {
            Some((is_hdcc, cc)) =>
              if cc >= 0 && cc <= 127 {
                match parse_initial_cc_value(op.raw_value, is_hdcc) {
                  Some(v) => initial_cc[cc] = v
                  None => ()
                }
              }
            None => ()
          }
        }
      }
    }
  }
  { default_path, octave_offset, note_offset, initial_cc, }
}

///|
/// Resolve all `<region>` blocks in `doc` by cascading `<control>`, `<global>`,
/// `<master>`, `<group>`, and local `<region>` opcodes into `ResolvedRegion`.
pub fn resolve_regions(doc : SfzDocument) -> Array[ResolvedRegion] {
  let resolved : Array[ResolvedRegion] = []
  let mut default_path = ""
  let mut octave_offset = 0
  let mut note_offset = 0
  let global_ops : Map[String, String] = Map([])
  let master_ops : Map[String, String] = Map([])
  let group_ops : Map[String, String] = Map([])
  let mut region_idx = 0
  for section in doc.sections {
    match section.kind {
      Control =>
        for op in section.opcodes {
          if op.name == "default_path" {
            default_path = op.raw_value
          } else if op.name == "octave_offset" {
            match parse_uint(op.raw_value) {
              Some(v) => octave_offset = v
              None => ()
            }
          } else if op.name == "note_offset" {
            match parse_uint(op.raw_value) {
              Some(v) => note_offset = v
              None => ()
            }
          }
        }
      Global => {
        global_ops.clear()
        master_ops.clear()
        group_ops.clear()
        apply_region_state(section.opcodes, global_ops)
      }
      Master => {
        master_ops.clear()
        group_ops.clear()
        apply_region_state(section.opcodes, master_ops)
      }
      Group => {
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
        let mut lokey = 0
        let mut hikey = 127
        let mut pitch_keycenter = 60
        let mut lovel = 0
        let mut hivel = 127
        match eff.get("key") {
          Some(raw) =>
            match parse_midi_note(raw) {
              Some(k) => {
                lokey = k
                hikey = k
                pitch_keycenter = k
              }
              None => ()
            }
          None => ()
        }
        match eff.get("lokey") {
          Some(raw) =>
            match parse_midi_note(raw) {
              Some(v) => lokey = v
              None => ()
            }
          None => ()
        }
        match eff.get("hikey") {
          Some(raw) =>
            match parse_midi_note(raw) {
              Some(v) => hikey = v
              None => ()
            }
          None => ()
        }
        match eff.get("pitch_keycenter") {
          Some(raw) =>
            match parse_midi_note(raw) {
              Some(v) => pitch_keycenter = v
              None => ()
            }
          None => ()
        }
        let pitch_offset = octave_offset * 12 + note_offset
        if pitch_offset != 0 {
          lokey = (lokey + pitch_offset).clamp(min=0, max=127)
          hikey = (hikey + pitch_offset).clamp(min=0, max=127)
          pitch_keycenter = (pitch_keycenter + pitch_offset).clamp(
            min=0,
            max=127,
          )
        }
        match eff.get("lovel") {
          Some(raw) =>
            match parse_uint(raw) {
              Some(v) => lovel = v
              None => ()
            }
          None => ()
        }
        match eff.get("hivel") {
          Some(raw) =>
            match parse_uint(raw) {
              Some(v) => hivel = v
              None => ()
            }
          None => ()
        }
        let volume = match eff.get("volume") {
          Some(raw) => parse_float(raw).unwrap_or(0.0)
          None => 0.0
        }
        let pan = match eff.get("pan") {
          Some(raw) => parse_float(raw).unwrap_or(0.0)
          None => 0.0
        }
        let transpose = match eff.get("transpose") {
          Some(raw) => parse_uint(raw).unwrap_or(0)
          None => 0
        }
        let tune = match eff.get("tune") {
          Some(raw) => parse_uint(raw).unwrap_or(0)
          None => 0
        }
        let loop_mode = eff.get("loop_mode").unwrap_or("no_loop").to_lower()
        let trigger = eff.get("trigger").unwrap_or("attack").to_lower()
        let sample_raw = eff.get("sample").unwrap_or("")
        let sample = normalize_sample_path(default_path, sample_raw)
        resolved.push({
          region_index: region_idx,
          sample,
          lokey,
          hikey,
          lovel,
          hivel,
          pitch_keycenter,
          volume,
          pan,
          transpose,
          tune,
          loop_mode,
          trigger,
          opcodes: eff,
        })
        region_idx = region_idx + 1
      }
      _ => ()
    }
  }
  resolved
}

///|
/// Evaluate which attack-triggered `<region>` entries match a MIDI note-on `TriggerEvent`.
pub fn match_regions(
  doc : SfzDocument,
  event : TriggerEvent,
) -> Array[MatchedRegion] {
  let matches : Array[MatchedRegion] = []
  for r in resolve_regions(doc) {
    let is_note_on_trigger = r.trigger == "attack" ||
      r.trigger == "first" ||
      r.trigger == "legato"
    if is_note_on_trigger &&
      event.key >= r.lokey &&
      event.key <= r.hikey &&
      event.velocity >= r.lovel &&
      event.velocity <= r.hivel {
      matches.push({
        region_index: r.region_index,
        sample: r.sample,
        lokey: r.lokey,
        hikey: r.hikey,
        lovel: r.lovel,
        hivel: r.hivel,
        pitch_keycenter: r.pitch_keycenter,
      })
    }
  }
  matches
}

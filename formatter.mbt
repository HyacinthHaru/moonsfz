///|
fn canonical_header_name(section : SfzSection) -> String {
  match section.kind {
    Control => "control"
    Global => "global"
    Master => "master"
    Group => "group"
    Region => "region"
    Curve => "curve"
    Effect => "effect"
    Midi => "midi"
    Sample => "sample"
    Custom(name) => name
  }
}

///|
/// Format an `SfzDocument` into canonical, deterministic SFZ text with one
/// `opcode=value` per line so space-containing sample paths round-trip cleanly.
pub fn format_sfz(doc : SfzDocument) -> String {
  let buf = StringBuilder()
  let mut wrote_header_block = false
  let define_keys : Array[String] = []
  for k, _ in doc.defines {
    define_keys.push(k)
  }
  define_keys.sort()
  for k in define_keys {
    match doc.defines.get(k) {
      Some(v) => {
        buf.write_string("#define \{k} \{v}\n")
        wrote_header_block = true
      }
      None => ()
    }
  }
  for inc in doc.includes {
    buf.write_string("#include \"\{inc}\"\n")
    wrote_header_block = true
  }
  for idx, section in doc.sections {
    if idx > 0 || wrote_header_block {
      buf.write_char('\n')
    }
    buf.write_string("<\{canonical_header_name(section)}>\n")
    for op in section.opcodes {
      let need_quote = op.raw_value.contains("<") ||
        op.raw_value.contains("=") ||
        op.raw_value.contains("//") ||
        op.raw_value.contains("/*")
      if need_quote {
        buf.write_string("\{op.name}=\"\{op.raw_value}\"\n")
      } else {
        buf.write_string("\{op.name}=\{op.raw_value}\n")
      }
    }
  }
  buf.to_string()
}

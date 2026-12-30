///|
priv struct CstLineRecord {
  code : Array[Char]
  events : Array[(Int32, CstNode)]
  line_no : Int32
}

///|
fn cst_is_macro_ident_char(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') ||
  (c >= 'A' && c <= 'Z') ||
  (c >= '0' && c <= '9') ||
  c == '_'
}

///|
fn cst_normalize_source(source : String) -> Array[Char] {
  let raw = source.to_array()
  let n = raw.length()
  let out : Array[Char] = []
  let mut i = if n > 0 && raw[0] == '\u{FEFF}' { 1 } else { 0 }
  while i < n {
    let c = raw[i]
    if c == '\r' {
      out.push('\n')
      if i + 1 < n && raw[i + 1] == '\n' {
        i = i + 2
      } else {
        i = i + 1
      }
    } else {
      out.push(c)
      i = i + 1
    }
  }
  out
}

///|
fn cst_has_non_space_code(code : Array[Char]) -> Bool {
  for c in code {
    if !is_horizontal_space(c) {
      return true
    }
  }
  false
}

///|
fn cst_finish_line(
  records : Array[CstLineRecord],
  code : Array[Char],
  events : Array[(Int32, CstNode)],
  line_no : Int32,
  suppress_blank : Bool,
) -> Unit {
  if events.length() == 0 && !cst_has_non_space_code(code) {
    if !suppress_blank {
      records.push({ code: [], events: [], line_no, })
    }
  } else {
    records.push({ code, events, line_no, })
  }
}

///|
fn cst_scan_lines(
  chars : Array[Char],
  diagnostics : Array[SfzDiagnostic],
) -> Array[CstLineRecord] {
  let records : Array[CstLineRecord] = []
  let n = chars.length()
  let mut i = 0
  let mut line_no = 1
  let mut col = 1
  let mut code : Array[Char] = []
  let mut events : Array[(Int32, CstNode)] = []
  let mut in_quote = false
  let mut suppress_empty_line = false
  while i < n {
    let c = chars[i]
    if !in_quote && c == '/' && i + 1 < n && chars[i + 1] == '/' {
      let mut end = i + 2
      while end < n && chars[end] != '\n' {
        end = end + 1
      }
      let text = slice_string(chars, i, end)
      events.push((code.length(), CstLineComment(text~)))
      col = col + (end - i)
      i = end
    } else if !in_quote && c == '/' && i + 1 < n && chars[i + 1] == '*' {
      let start_span : SourceSpan = { line: line_no, column: col, }
      let mut close = i + 2
      let mut closed = false
      while close + 1 < n {
        if chars[close] == '*' && chars[close + 1] == '/' {
          closed = true
          break
        }
        close = close + 1
      }
      let end = if closed { close + 2 } else { n }
      if !closed {
        diagnostics.push({
          code: "E000",
          severity: Error,
          message: "Unterminated block comment",
          span: start_span,
        })
      }
      let text = slice_string(chars, i, end)
      let mut nl_count = 0
      let mut last_nl = i
      for k = i; k < end; k = k + 1 {
        if chars[k] == '\n' {
          nl_count = nl_count + 1
          last_nl = k
        }
      }
      events.push((code.length(), CstBlockComment(text~)))
      if nl_count > 0 {
        cst_finish_line(records, code, events, line_no, false)
        code = []
        events = []
        in_quote = false
        line_no = line_no + nl_count
        col = end - last_nl
        suppress_empty_line = true
      } else {
        for k = i; k < end; k = k + 1 {
          code.push(' ')
        }
        col = col + (end - i)
      }
      i = end
    } else if c == '\n' {
      cst_finish_line(records, code, events, line_no, suppress_empty_line)
      code = []
      events = []
      in_quote = false
      suppress_empty_line = false
      line_no = line_no + 1
      col = 1
      i = i + 1
    } else {
      if c == '"' {
        in_quote = !in_quote
      }
      code.push(c)
      col = col + 1
      i = i + 1
    }
  }
  if code.length() > 0 || events.length() > 0 {
    cst_finish_line(records, code, events, line_no, suppress_empty_line)
  }
  records
}

///|
fn cst_parse_code_line(
  code : Array[Char],
  line_no : Int32,
  diagnostics : Array[SfzDiagnostic],
) -> Array[(Int32, CstNode)] {
  let nodes : Array[(Int32, CstNode)] = []
  let n = code.length()
  let mut i = 0
  while i < n && is_horizontal_space(code[i]) {
    i = i + 1
  }
  if i >= n {
    return nodes
  }
  if code[i] == '#' {
    let raw = trim_ascii(slice_string(code, i, n))
    if raw.has_prefix("#define") {
      let rest = trim_ascii(slice_string(code, i + 7, n))
      let rchars = rest.to_array()
      let rn = rchars.length()
      let mut split = 0
      while split < rn && !is_horizontal_space(rchars[split]) {
        split = split + 1
      }
      let key = slice_string(rchars, 0, split)
      let raw_val = trim_ascii(slice_string(rchars, split, rn))
      if key.length() == 0 || raw_val.length() == 0 {
        diagnostics.push({
          code: "E004",
          severity: Error,
          message: "Malformed #define directive; expected `#define $NAME value`",
          span: { line: line_no, column: i + 1, },
        })
      }
      nodes.push((i, CstDefine(key~, raw_value=raw_val, trailing_comment=None)))
      return nodes
    } else if raw.has_prefix("#include") {
      let raw_path = strip_quotes(trim_ascii(slice_string(code, i + 8, n)))
      if raw_path.length() == 0 {
        diagnostics.push({
          code: "E005",
          severity: Error,
          message: "Malformed #include directive; expected target path",
          span: { line: line_no, column: i + 1, },
        })
      }
      nodes.push((i, CstInclude(raw_path~, trailing_comment=None)))
      return nodes
    }
  }
  while i < n {
    while i < n && is_horizontal_space(code[i]) {
      i = i + 1
    }
    if i >= n {
      break
    }
    if code[i] == '<' {
      let h_col = i + 1
      let mut j = i + 1
      while j < n && code[j] != '>' {
        j = j + 1
      }
      if j >= n {
        diagnostics.push({
          code: "E006",
          severity: Error,
          message: "Unclosed section header `<...>`",
          span: { line: line_no, column: h_col, },
        })
        break
      }
      let header_name = trim_ascii(slice_string(code, i + 1, j))
      nodes.push((i, CstHeader(raw_name=header_name, trailing_comment=None)))
      i = j + 1
    } else {
      match find_opcode_eq(code, i, n) {
        Some(eq_idx) => {
          let raw_name = slice_string(code, i, eq_idx)
          let val_start = eq_idx + 1
          let mut raw_val = ""
          let mut val_end = n
          let mut quoted = false
          if val_start < n && code[val_start] == '"' {
            quoted = true
            let mut close = val_start + 1
            while close < n && code[close] != '"' {
              close = close + 1
            }
            if close < n {
              raw_val = slice_string(code, val_start + 1, close)
              val_end = close + 1
            } else {
              raw_val = slice_string(code, val_start, n)
              val_end = n
              diagnostics.push({
                code: "E007",
                severity: Error,
                message: "Unterminated quoted opcode value",
                span: { line: line_no, column: val_start + 1, },
              })
            }
          } else {
            let mut cursor = val_start
            while cursor < n {
              if code[cursor] == '<' {
                val_end = cursor
                break
              }
              if is_horizontal_space(code[cursor]) {
                let mut next = cursor
                while next < n && is_horizontal_space(code[next]) {
                  next = next + 1
                }
                if next < n &&
                  (
                    code[next] == '<' ||
                    find_opcode_eq(code, next, n) is Some(_)
                  ) {
                  val_end = cursor
                  break
                }
                cursor = next
              } else {
                cursor = cursor + 1
              }
            }
            raw_val = trim_ascii(slice_string(code, val_start, val_end))
          }
          nodes.push(
            (
              i,
              CstOpcode(
                raw_name~,
                raw_value=raw_val,
                quoted~,
                trailing_comment=None,
              ),
            ),
          )
          i = val_end
        }
        None => {
          diagnostics.push({
            code: "E007",
            severity: Error,
            message: "Unexpected token in SFZ section body",
            span: { line: line_no, column: i + 1, },
          })
          while i < n && !is_horizontal_space(code[i]) {
            i = i + 1
          }
        }
      }
    }
  }
  nodes
}

///|
fn cst_set_trailing(node : CstNode, comment : String) -> CstNode {
  match node {
    CstDefine(key~, raw_value~, ..) =>
      CstDefine(key~, raw_value~, trailing_comment=Some(comment))
    CstInclude(raw_path~, ..) =>
      CstInclude(raw_path~, trailing_comment=Some(comment))
    CstHeader(raw_name~, ..) =>
      CstHeader(raw_name~, trailing_comment=Some(comment))
    CstOpcode(raw_name~, raw_value~, quoted~, ..) =>
      CstOpcode(raw_name~, raw_value~, quoted~, trailing_comment=Some(comment))
    other => other
  }
}

///|
/// Parse an SFZ source string into a lossless CST that preserves comments,
/// directive order, and unexpanded `$VAR` macro references.
pub fn parse_sfz_cst(source : String) -> SfzCst {
  let diagnostics : Array[SfzDiagnostic] = []
  let chars = cst_normalize_source(source)
  let records = cst_scan_lines(chars, diagnostics)
  let nodes : Array[CstNode] = []
  let mut saw_header = false
  for record in records {
    let has_code = cst_has_non_space_code(record.code)
    if !has_code && record.events.length() == 0 {
      if nodes.length() > 0 && !(nodes[nodes.length() - 1] is CstBlankLine) {
        nodes.push(CstBlankLine)
      }
      continue
    }
    let code_nodes : Array[(Int32, CstNode)] = if has_code {
      cst_parse_code_line(record.code, record.line_no, diagnostics)
    } else {
      []
    }
    let merge_events : Array[(Int32, CstNode)] = []
    let mut line_comment : (Int32, String)? = None
    for ev in record.events {
      match ev.1 {
        CstLineComment(text~) => line_comment = Some((ev.0, text))
        _ => merge_events.push(ev)
      }
    }
    let mut standalone_line_comment : (Int32, String)? = None
    match line_comment {
      Some((pos, text)) =>
        if code_nodes.length() > 0 {
          for idx, item in code_nodes {
            if idx == code_nodes.length() - 1 {
              code_nodes[idx] = (item.0, cst_set_trailing(item.1, text))
            }
          }
        } else {
          standalone_line_comment = Some((pos, text))
        }
      None => ()
    }
    let mut ci = 0
    let mut ei = 0
    while ci < code_nodes.length() || ei < merge_events.length() {
      let take_event = if ci >= code_nodes.length() {
        true
      } else if ei >= merge_events.length() {
        false
      } else {
        merge_events[ei].0 <= code_nodes[ci].0
      }
      if take_event {
        nodes.push(merge_events[ei].1)
        ei = ei + 1
      } else {
        let item = code_nodes[ci]
        let node = item.1
        match node {
          CstHeader(..) => saw_header = true
          CstOpcode(..) =>
            if !saw_header {
              diagnostics.push({
                code: "E001",
                severity: Error,
                message: "Orphan opcode outside any section header",
                span: { line: record.line_no, column: item.0 + 1, },
              })
            }
          _ => ()
        }
        nodes.push(node)
        ci = ci + 1
      }
    }
    match standalone_line_comment {
      Some((_, text)) => nodes.push(CstLineComment(text~))
      None => ()
    }
  }
  while nodes.length() > 0 && nodes[nodes.length() - 1] is CstBlankLine {
    ignore(nodes.pop())
  }
  { nodes, diagnostics, }
}

///|
fn cst_normalize_opcode_name(raw : String) -> String {
  let chars = raw.to_array()
  let n = chars.length()
  let buf = StringBuilder()
  let mut i = 0
  let mut seg_start = 0
  while i < n {
    if chars[i] == '$' {
      if i > seg_start {
        buf.write_string(slice_string(chars, seg_start, i).to_lower())
      }
      let mut j = i + 1
      while j < n && cst_is_macro_ident_char(chars[j]) {
        j = j + 1
      }
      buf.write_string(slice_string(chars, i, j))
      i = j
      seg_start = j
    } else {
      i = i + 1
    }
  }
  if seg_start < n {
    buf.write_string(slice_string(chars, seg_start, n).to_lower())
  }
  buf.to_string()
}

///|
fn cst_append_trailing_comment(base : String, trailing : String?) -> String {
  match trailing {
    Some(comment) => base + " " + comment
    None => base
  }
}

///|
fn cst_serialize_node(node : CstNode) -> String {
  match node {
    CstBlankLine => ""
    CstLineComment(text~) => text
    CstBlockComment(text~) => text
    CstDefine(key~, raw_value~, trailing_comment~) => {
      let base = if raw_value.length() == 0 {
        "#define \{key}"
      } else {
        "#define \{key} \{raw_value}"
      }
      cst_append_trailing_comment(base, trailing_comment)
    }
    CstInclude(raw_path~, trailing_comment~) =>
      cst_append_trailing_comment("#include \"\{raw_path}\"", trailing_comment)
    CstHeader(raw_name~, trailing_comment~) =>
      cst_append_trailing_comment("<\{raw_name.to_lower()}>", trailing_comment)
    CstOpcode(raw_name~, raw_value~, quoted~, trailing_comment~) => {
      let name = cst_normalize_opcode_name(raw_name)
      let need_quote = quoted ||
        raw_value.contains("<") ||
        raw_value.contains("=") ||
        raw_value.contains("//") ||
        raw_value.contains("/*")
      let base = if need_quote {
        "\{name}=\"\{raw_value}\""
      } else {
        "\{name}=\{raw_value}"
      }
      cst_append_trailing_comment(base, trailing_comment)
    }
  }
}

///|
/// Format a lossless CST into canonical SFZ text while preserving comments,
/// directive ordering, and unexpanded macro references.
pub fn format_sfz_cst(cst : SfzCst) -> String {
  let lines : Array[String] = []
  let mut pending_blank = false
  for node in cst.nodes {
    match node {
      CstBlankLine => if lines.length() > 0 { pending_blank = true }
      _ => {
        if pending_blank {
          lines.push("")
          pending_blank = false
        }
        lines.push(cst_serialize_node(node))
      }
    }
  }
  if lines.length() == 0 {
    return ""
  }
  let buf = StringBuilder()
  for idx, line in lines {
    if idx > 0 {
      buf.write_char('\n')
    }
    buf.write_string(line)
  }
  buf.write_char('\n')
  buf.to_string()
}

///|
/// Parse and format an SFZ source string losslessly in one step.
pub fn format_sfz_lossless(source : String) -> String {
  format_sfz_cst(parse_sfz_cst(source))
}

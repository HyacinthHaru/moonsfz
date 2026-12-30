///|
fn is_horizontal_space(c : Char) -> Bool {
  c == ' ' || c == '\t'
}

///|
fn is_ident_char(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') ||
  (c >= 'A' && c <= 'Z') ||
  (c >= '0' && c <= '9') ||
  c == '_' ||
  c == '$'
}

///|
fn slice_string(chars : Array[Char], start : Int32, end : Int32) -> String {
  let buf = StringBuilder()
  for i = start; i < end; i = i + 1 {
    buf.write_char(chars[i])
  }
  buf.to_string()
}

///|
fn trim_ascii(s : String) -> String {
  let chars = s.to_array()
  let mut start = 0
  let mut end = chars.length()
  while start < end &&
        (
          chars[start] == ' ' ||
          chars[start] == '\t' ||
          chars[start] == '\r' ||
          chars[start] == '\n'
        ) {
    start = start + 1
  }
  while end > start &&
        (
          chars[end - 1] == ' ' ||
          chars[end - 1] == '\t' ||
          chars[end - 1] == '\r' ||
          chars[end - 1] == '\n'
        ) {
    end = end - 1
  }
  slice_string(chars, start, end)
}

///|
fn chars_to_string(chars : Array[Char]) -> String {
  slice_string(chars, 0, chars.length())
}

///|
fn strip_quotes(s : String) -> String {
  let chars = s.to_array()
  let n = chars.length()
  if n >= 2 && chars[0] == '"' && chars[n - 1] == '"' {
    slice_string(chars, 1, n - 1)
  } else {
    s
  }
}

///|
/// Expand active `#define` variables (e.g. `$VEL` or `$CC`) inside a non-directive line.
fn expand_defines_in_line(
  line_chars : Array[Char],
  defines : Map[String, String],
) -> Array[Char] {
  if defines.is_empty() {
    return line_chars
  }
  let n = line_chars.length()
  let out : Array[Char] = []
  let mut i = 0
  while i < n {
    if line_chars[i] == '$' {
      let mut j = i + 1
      while j < n &&
            (
              (line_chars[j] >= 'a' && line_chars[j] <= 'z') ||
              (line_chars[j] >= 'A' && line_chars[j] <= 'Z') ||
              (line_chars[j] >= '0' && line_chars[j] <= '9') ||
              line_chars[j] == '_'
            ) {
        j = j + 1
      }
      if j > i + 1 {
        let token = slice_string(line_chars, i, j)
        match defines.get(token) {
          Some(rep) => {
            for rc in rep.to_array() {
              out.push(rc)
            }
            i = j
            continue
          }
          None => {
            let mut k = j - 1
            let mut matched = false
            while k >= i + 2 {
              match defines.get(slice_string(line_chars, i, k)) {
                Some(rep) => {
                  for rc in rep.to_array() {
                    out.push(rc)
                  }
                  i = k
                  matched = true
                  break
                }
                None => k = k - 1
              }
            }
            if matched {
              continue
            }
          }
        }
      }
    }
    out.push(line_chars[i])
    i = i + 1
  }
  out
}

///|
/// Check if `chars[pos..]` starts a new `opcode=` token and return index of `=`.
fn find_opcode_eq(chars : Array[Char], pos : Int32, limit : Int32) -> Int32? {
  if pos >= limit || !is_ident_char(chars[pos]) {
    return None
  }
  let mut i = pos
  while i < limit && is_ident_char(chars[i]) {
    i = i + 1
  }
  if i < limit && chars[i] == '=' {
    Some(i)
  } else {
    None
  }
}

///|
/// Strip `//` and `/* ... */` comments while preserving line breaks and columns.
fn strip_comments(
  source : String,
  diagnostics : Array[SfzDiagnostic],
) -> Array[Char] {
  let chars = source.to_array()
  let n = chars.length()
  let out : Array[Char] = []
  let mut i = 0
  let mut line = 1
  let mut col = 1
  let mut in_quote = false
  if n > 0 && chars[0] == '\u{FEFF}' {
    i = 1
  }
  while i < n {
    let c = chars[i]
    if !in_quote && c == '/' && i + 1 < n && chars[i + 1] == '/' {
      while i < n && chars[i] != '\n' {
        i = i + 1
      }
    } else if !in_quote && c == '/' && i + 1 < n && chars[i + 1] == '*' {
      let start_span = { line, column: col, }
      out.push(' ')
      out.push(' ')
      i = i + 2
      col = col + 2
      let mut closed = false
      while i < n {
        if chars[i] == '*' && i + 1 < n && chars[i + 1] == '/' {
          out.push(' ')
          out.push(' ')
          i = i + 2
          col = col + 2
          closed = true
          break
        } else if chars[i] == '\n' {
          out.push('\n')
          i = i + 1
          line = line + 1
          col = 1
        } else {
          out.push(' ')
          i = i + 1
          col = col + 1
        }
      }
      if !closed {
        diagnostics.push({
          code: "E000",
          severity: Error,
          message: "Unterminated block comment",
          span: start_span,
        })
      }
    } else if c == '\n' {
      out.push('\n')
      i = i + 1
      line = line + 1
      col = 1
      in_quote = false
    } else if c == '\r' {
      out.push(' ')
      i = i + 1
    } else {
      if c == '"' {
        in_quote = !in_quote
      }
      out.push(c)
      i = i + 1
      col = col + 1
    }
  }
  out
}

///|
fn parse_directive_line(
  line_chars : Array[Char],
  line_no : Int32,
  defines : Map[String, String],
  includes : Array[String],
  diagnostics : Array[SfzDiagnostic],
) -> Bool {
  let n = line_chars.length()
  let mut i = 0
  while i < n && is_horizontal_space(line_chars[i]) {
    i = i + 1
  }
  if i >= n || line_chars[i] != '#' {
    return false
  }
  let col = i + 1
  let raw = trim_ascii(slice_string(line_chars, i, n))
  if raw.has_prefix("#define") {
    let rest = trim_ascii(slice_string(line_chars, i + 7, n))
    let rchars = rest.to_array()
    let rn = rchars.length()
    let mut split = 0
    while split < rn && !is_horizontal_space(rchars[split]) {
      split = split + 1
    }
    let key = slice_string(rchars, 0, split)
    let raw_val = trim_ascii(slice_string(rchars, split, rn))
    let val = chars_to_string(
      expand_defines_in_line(raw_val.to_array(), defines),
    )
    if key.length() == 0 || raw_val.length() == 0 {
      diagnostics.push({
        code: "E004",
        severity: Error,
        message: "Malformed #define directive; expected `#define $NAME value`",
        span: { line: line_no, column: col, },
      })
    } else {
      defines[key] = val
    }
    true
  } else if raw.has_prefix("#include") {
    let rest = strip_quotes(trim_ascii(slice_string(line_chars, i + 8, n)))
    if rest.length() == 0 {
      diagnostics.push({
        code: "E005",
        severity: Error,
        message: "Malformed #include directive; expected target path",
        span: { line: line_no, column: col, },
      })
    } else {
      includes.push(rest)
    }
    true
  } else {
    false
  }
}

///|
/// Parse an SFZ document string into a structured `SfzDocument`.
pub fn parse_sfz(source : String) -> SfzDocument {
  let diagnostics : Array[SfzDiagnostic] = []
  let sections : Array[SfzSection] = []
  let defines : Map[String, String] = Map([])
  let includes : Array[String] = []
  let cleaned = strip_comments(source, diagnostics)
  let total = cleaned.length()
  let mut pos = 0
  let mut line_no = 1
  while pos <= total {
    let line_start = pos
    while pos < total && cleaned[pos] != '\n' {
      pos = pos + 1
    }
    let line_end = pos
    pos = pos + 1
    let line_chars : Array[Char] = []
    for k = line_start; k < line_end; k = k + 1 {
      line_chars.push(cleaned[k])
    }
    if !parse_directive_line(
        line_chars, line_no, defines, includes, diagnostics,
      ) {
      let line_chars = expand_defines_in_line(line_chars, defines)
      let n = line_chars.length()
      let mut i = 0
      while i < n {
        while i < n && is_horizontal_space(line_chars[i]) {
          i = i + 1
        }
        if i >= n {
          break
        }
        if line_chars[i] == '<' {
          let h_col = i + 1
          let mut j = i + 1
          while j < n && line_chars[j] != '>' {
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
          let header_name = trim_ascii(slice_string(line_chars, i + 1, j))
          sections.push({
            kind: SfzHeaderKind::from_name(header_name),
            raw_header: header_name,
            opcodes: [],
            span: { line: line_no, column: h_col, },
          })
          i = j + 1
        } else {
          match find_opcode_eq(line_chars, i, n) {
            Some(eq_idx) => {
              let op_col = i + 1
              let op_name = slice_string(line_chars, i, eq_idx).to_lower()
              let val_start = eq_idx + 1
              let mut raw_val = ""
              let mut val_end = n
              if val_start < n && line_chars[val_start] == '"' {
                let mut close = val_start + 1
                while close < n && line_chars[close] != '"' {
                  close = close + 1
                }
                if close < n {
                  raw_val = slice_string(line_chars, val_start + 1, close)
                  val_end = close + 1
                } else {
                  raw_val = slice_string(line_chars, val_start, n)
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
                  if line_chars[cursor] == '<' {
                    val_end = cursor
                    break
                  }
                  if is_horizontal_space(line_chars[cursor]) {
                    let mut next = cursor
                    while next < n && is_horizontal_space(line_chars[next]) {
                      next = next + 1
                    }
                    if next < n &&
                      (
                        line_chars[next] == '<' ||
                        find_opcode_eq(line_chars, next, n) is Some(_)
                      ) {
                      val_end = cursor
                      break
                    }
                    cursor = next
                  } else {
                    cursor = cursor + 1
                  }
                }
                raw_val = trim_ascii(
                  slice_string(line_chars, val_start, val_end),
                )
              }
              let opcode : SfzOpcode = {
                name: op_name,
                raw_value: raw_val,
                span: { line: line_no, column: op_col, },
              }
              if sections.length() == 0 {
                diagnostics.push({
                  code: "E001",
                  severity: Error,
                  message: "Orphan opcode `\{op_name}` outside any section header",
                  span: opcode.span,
                })
              } else {
                sections[sections.length() - 1].opcodes.push(opcode)
              }
              i = val_end
            }
            None => {
              let bad_col = i + 1
              while i < n && !is_horizontal_space(line_chars[i]) {
                i = i + 1
              }
              diagnostics.push({
                code: "E007",
                severity: Error,
                message: "Unexpected token in SFZ section body",
                span: { line: line_no, column: bad_col, },
              })
            }
          }
        }
      }
    }
    line_no = line_no + 1
  }
  { sections, defines, includes, diagnostics, }
}

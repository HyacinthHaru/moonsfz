///|
/// Normalize a virtual file path: convert backslashes to `/` and resolve `.`
/// and `..` segments.
fn normalize_virtual_path(path : String) -> String {
  let normalized = replace_backslashes(path)
  let segments : Array[String] = []
  for segment in normalized.split("/") {
    if segment.length() == 0 || segment == "." {
      continue
    }
    if segment == ".." {
      if segments.length() > 0 {
        ignore(segments.pop())
      }
    } else {
      segments.push(segment.to_owned())
    }
  }
  segments.join("/")
}

///|
fn parent_directory(path : String) -> String {
  let chars = path.to_array()
  let mut idx = chars.length()
  while idx > 0 {
    idx = idx - 1
    if chars[idx] == '/' {
      return slice_string(chars, 0, idx)
    }
  }
  ""
}

///|
fn resolve_include_path(current_path : String, include_path : String) -> String {
  let normalized = replace_backslashes(include_path)
  if normalized.has_prefix("/") {
    normalize_virtual_path(normalized)
  } else {
    let parent = parent_directory(current_path)
    if parent.length() == 0 {
      normalize_virtual_path(normalized)
    } else {
      normalize_virtual_path("\{parent}/\{normalized}")
    }
  }
}

///|
fn include_target_from_line(line_chars : Array[Char]) -> (String, Int32)? {
  let n = line_chars.length()
  let mut i = 0
  while i < n && is_horizontal_space(line_chars[i]) {
    i = i + 1
  }
  if i >= n || line_chars[i] != '#' {
    return None
  }
  let raw = trim_ascii(slice_string(line_chars, i, n))
  if raw.has_prefix("#include") {
    let target = strip_quotes(trim_ascii(slice_string(line_chars, i + 8, n)))
    Some((target, i + 1))
  } else {
    None
  }
}

///|
fn write_sfz_line(out : StringBuilder, line_chars : Array[Char]) -> Unit {
  for c in line_chars {
    out.write_char(c)
  }
  out.write_char('\n')
}

///|
fn expand_includes_file(
  path : String,
  files : Map[String, String],
  active_stack : Array[String],
  includes : Array[String],
  diagnostics : Array[SfzDiagnostic],
  out : StringBuilder,
) -> Unit {
  match files.get(path) {
    None => ()
    Some(source) => {
      let cleaned = strip_comments(source, diagnostics)
      active_stack.push(path)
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
        match include_target_from_line(line_chars) {
          Some((target_raw, col)) =>
            if target_raw.length() == 0 {
              diagnostics.push({
                code: "E005",
                severity: Error,
                message: "Malformed #include directive; expected target path",
                span: { line: line_no, column: col, },
              })
            } else {
              let target = resolve_include_path(path, target_raw)
              if active_stack.contains(target) {
                diagnostics.push({
                  code: "E012",
                  severity: Error,
                  message: "Circular `#include` detected: `\{target}`",
                  span: { line: line_no, column: col, },
                })
              } else if !files.contains(target) {
                diagnostics.push({
                  code: "E011",
                  severity: Error,
                  message: "Included file not found: `\{target}`",
                  span: { line: line_no, column: col, },
                })
              } else {
                includes.push(target)
                expand_includes_file(
                  target, files, active_stack, includes, diagnostics, out,
                )
              }
            }
          None => write_sfz_line(out, line_chars)
        }
        line_no = line_no + 1
      }
      ignore(active_stack.pop())
    }
  }
}

///|
/// Parse an SFZ document from a virtual file table, recursively expanding
/// `#include` directives relative to the including file.
pub fn parse_sfz_with_includes(
  entry_path : String,
  files : Map[String, String],
) -> SfzDocument {
  let entry = normalize_virtual_path(entry_path)
  match files.get(entry) {
    None => {
      let diagnostics : Array[SfzDiagnostic] = [
        {
          code: "E011",
          severity: Error,
          message: "Missing include/entry file: `\{entry}`",
          span: { line: 1, column: 1, },
        },
      ]
      { sections: [], defines: Map([]), includes: [], diagnostics, }
    }
    Some(_) => {
      let diagnostics : Array[SfzDiagnostic] = []
      let includes : Array[String] = []
      let active_stack : Array[String] = []
      let out = StringBuilder()
      expand_includes_file(
        entry, files, active_stack, includes, diagnostics, out,
      )
      let parsed = parse_sfz(out.to_string())
      let all_diagnostics : Array[SfzDiagnostic] = []
      for d in diagnostics {
        all_diagnostics.push(d)
      }
      for d in parsed.diagnostics {
        all_diagnostics.push(d)
      }
      {
        sections: parsed.sections,
        defines: parsed.defines,
        includes,
        diagnostics: all_diagnostics,
      }
    }
  }
}

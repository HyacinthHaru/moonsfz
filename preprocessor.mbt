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
fn define_target_from_line(line_chars : Array[Char]) -> (String, String)? {
  let n = line_chars.length()
  let mut i = 0
  while i < n && is_horizontal_space(line_chars[i]) {
    i = i + 1
  }
  if i >= n || line_chars[i] != '#' {
    return None
  }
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
    let val = trim_ascii(slice_string(rchars, split, rn))
    if key.length() == 0 || val.length() == 0 {
      None
    } else {
      Some((key, val))
    }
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
  active_defines : Map[String, String],
  includes : Array[String],
  diagnostics : Array[SfzDiagnostic],
  out : StringBuilder,
  line_origins : Array[(String, Int32)],
) -> Unit {
  match files.get(path) {
    None => ()
    Some(source) => {
      let file_diagnostics : Array[SfzDiagnostic] = []
      let cleaned = strip_comments(source, file_diagnostics)
      active_stack.push(path)
      let total = cleaned.length()
      let mut pos = 0
      let mut line_no = 1
      let local_to_expanded : Array[Int32] = []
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
        let expanded_line = line_origins.length() + 1
        local_to_expanded.push(expanded_line)
        match include_target_from_line(line_chars) {
          Some((target_raw, col)) => {
            out.write_char('\n')
            line_origins.push((path, line_no))
            if target_raw.length() == 0 {
              diagnostics.push({
                code: "E005",
                severity: Error,
                message: "Malformed #include directive; expected target path",
                span: { line: expanded_line, column: col, },
              })
            } else {
              let expanded_target = chars_to_string(
                expand_defines_in_line(target_raw.to_array(), active_defines),
              )
              let target = resolve_include_path(path, expanded_target)
              if active_stack.contains(target) {
                diagnostics.push({
                  code: "E012",
                  severity: Error,
                  message: "Circular `#include` detected: `\{target}`",
                  span: { line: expanded_line, column: col, },
                })
              } else if !files.contains(target) {
                diagnostics.push({
                  code: "E011",
                  severity: Error,
                  message: "Included file not found: `\{target}`",
                  span: { line: expanded_line, column: col, },
                })
              } else {
                includes.push(target)
                expand_includes_file(
                  target, files, active_stack, active_defines, includes, diagnostics,
                  out, line_origins,
                )
              }
            }
          }
          None => {
            match define_target_from_line(line_chars) {
              Some((key, raw_val)) => {
                let expanded_val = chars_to_string(
                  expand_defines_in_line(raw_val.to_array(), active_defines),
                )
                active_defines[key] = expanded_val
              }
              None => ()
            }
            write_sfz_line(out, line_chars)
            line_origins.push((path, line_no))
          }
        }
        line_no = line_no + 1
      }
      for d in file_diagnostics {
        let local_line = d.span.line
        let mapped_line = if local_line >= 1 &&
          local_line <= local_to_expanded.length() {
          local_to_expanded[local_line - 1]
        } else {
          local_line
        }
        diagnostics.push({
          code: d.code,
          severity: d.severity,
          message: d.message,
          span: { line: mapped_line, column: d.span.column, },
        })
      }
      ignore(active_stack.pop())
    }
  }
}

///|
/// Parse an SFZ document from a virtual file table, recursively expanding
/// `#include` directives relative to the including file, and retain the
/// expanded-line to source-file mapping.
pub fn parse_sfz_bundle_with_includes(
  entry_path : String,
  files : Map[String, String],
) -> SfzParseBundle {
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
      let line_origins : Array[(String, Int32)] = [(entry, 1)]
      {
        document: { sections: [], defines: Map([]), includes: [], diagnostics, },
        line_origins,
      }
    }
    Some(_) => {
      let diagnostics : Array[SfzDiagnostic] = []
      let includes : Array[String] = []
      let active_stack : Array[String] = []
      let active_defines : Map[String, String] = Map([])
      let out = StringBuilder()
      let line_origins : Array[(String, Int32)] = []
      expand_includes_file(
        entry, files, active_stack, active_defines, includes, diagnostics, out, line_origins,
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
        document: {
          sections: parsed.sections,
          defines: parsed.defines,
          includes,
          diagnostics: all_diagnostics,
        },
        line_origins,
      }
    }
  }
}

///|
/// Resolve an expanded-stream span back to its origin file and line.
pub fn resolve_span(bundle : SfzParseBundle, span : SourceSpan) -> ResolvedSpan {
  let idx = span.line - 1
  if idx >= 0 && idx < bundle.line_origins.length() {
    let origin = bundle.line_origins[idx]
    { file: origin.0, line: origin.1, column: span.column, }
  } else {
    let entry_file = if bundle.line_origins.length() > 0 {
      bundle.line_origins[0].0
    } else {
      ""
    }
    { file: entry_file, line: span.line, column: span.column, }
  }
}

///|
/// Format a diagnostic with its cross-file origin in GCC-style form.
pub fn format_bundle_diagnostic(
  bundle : SfzParseBundle,
  diag : SfzDiagnostic,
) -> String {
  let resolved = resolve_span(bundle, diag.span)
  let level = match diag.severity {
    Error => "error"
    Warning => "warning"
  }
  "\{resolved.file}:\{resolved.line}:\{resolved.column}: \{level}[\{diag.code}]: \{diag.message}"
}

///|
/// Parse an SFZ document from a virtual file table, recursively expanding
/// `#include` directives relative to the including file.
pub fn parse_sfz_with_includes(
  entry_path : String,
  files : Map[String, String],
) -> SfzDocument {
  parse_sfz_bundle_with_includes(entry_path, files).document
}

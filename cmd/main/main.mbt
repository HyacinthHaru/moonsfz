///|
#cfg(any(target="native", target="wasm", target="js"))
const AUDIO_HEADER_LIMIT : Int32 = 8192

///|
const CLI_VERSION : String = "0.4.1"

///|
fn slice_chars(chars : Array[Char], start : Int32, end : Int32) -> String {
  let buf = StringBuilder()
  for i = start; i < end; i = i + 1 {
    buf.write_char(chars[i])
  }
  buf.to_string()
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
fn normalize_line_endings(s : String) -> String {
  let chars = s.to_array()
  let n = chars.length()
  let out : Array[Char] = []
  let mut i = 0
  while i < n {
    if chars[i] == '\r' && i + 1 < n && chars[i + 1] == '\n' {
      out.push('\n')
      i = i + 2
    } else {
      out.push(chars[i])
      i = i + 1
    }
  }
  slice_chars(out, 0, out.length())
}

///|
fn normalize_virtual(path : String) -> String {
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
fn is_absolute_path(path : String) -> Bool {
  if path.has_prefix("/") {
    true
  } else {
    let chars = path.to_array()
    chars.length() >= 3 && chars[1] == ':' && chars[2] == '/'
  }
}

///|
fn normalize_abs_path(path : String) -> String {
  let cleaned = replace_backslashes(path)
  let full = if is_absolute_path(cleaned) {
    cleaned
  } else {
    match @env.current_dir() {
      Some(cwd) => {
        let clean_cwd = replace_backslashes(cwd)
        if clean_cwd.has_suffix("/") {
          clean_cwd + cleaned
        } else {
          clean_cwd + "/" + cleaned
        }
      }
      None => cleaned
    }
  }
  let has_root = full.has_prefix("/")
  let normalized = normalize_virtual(full)
  if has_root {
    if normalized.length() == 0 {
      "/"
    } else {
      "/" + normalized
    }
  } else {
    normalized
  }
}

///|
fn abs_path_to_key(abs_path : String) -> String {
  normalize_virtual(abs_path)
}

///|
fn key_to_disk_path(key : String) -> String {
  let chars = key.to_array()
  if key.has_prefix("/") {
    key
  } else if chars.length() >= 2 && chars[1] == ':' {
    key
  } else {
    "/" + key
  }
}

///|
fn parent_virtual_key(key : String) -> String {
  let chars = key.to_array()
  let mut idx = chars.length()
  while idx > 0 {
    idx = idx - 1
    if chars[idx] == '/' {
      return slice_chars(chars, 0, idx)
    }
  }
  ""
}

///|
fn parent_abs_directory(abs_path : String) -> String {
  let chars = abs_path.to_array()
  let mut idx = chars.length()
  while idx > 0 {
    idx = idx - 1
    if chars[idx] == '/' {
      if idx == 0 {
        return "/"
      }
      if idx == 2 && chars[1] == ':' {
        return slice_chars(chars, 0, 3)
      }
      return slice_chars(chars, 0, idx)
    }
  }
  ""
}

///|
fn path_segments(path : String) -> Array[String] {
  let out : Array[String] = []
  for segment in path.split("/") {
    if segment.length() == 0 || segment == "." {
      continue
    }
    out.push(segment.to_owned())
  }
  out
}

///|
fn relative_path(from_dir : String, target : String) -> String {
  let from_segments = path_segments(from_dir)
  let target_segments = path_segments(target)
  let from_drive = if from_segments.length() > 0 &&
    from_segments[0].has_suffix(":") {
    from_segments[0]
  } else {
    ""
  }
  let target_drive = if target_segments.length() > 0 &&
    target_segments[0].has_suffix(":") {
    target_segments[0]
  } else {
    ""
  }
  if from_drive != target_drive {
    return target
  }
  let max_common = if from_segments.length() < target_segments.length() {
    from_segments.length()
  } else {
    target_segments.length()
  }
  let mut common = 0
  while common < max_common && from_segments[common] == target_segments[common] {
    common = common + 1
  }
  let parts : Array[String] = []
  for i = common; i < from_segments.length(); i = i + 1 {
    parts.push("..")
  }
  for i = common; i < target_segments.length(); i = i + 1 {
    parts.push(target_segments[i])
  }
  if parts.length() == 0 {
    "."
  } else {
    parts.join("/")
  }
}

///|
fn display_key(key : String, base_abs : String) -> String {
  if key.length() == 0 {
    ""
  } else {
    relative_path(base_abs, key_to_disk_path(key))
  }
}

///|
fn resolve_include_key(current_key : String, include_path : String) -> String {
  let normalized = replace_backslashes(include_path)
  if normalized.has_prefix("/") {
    normalize_virtual(normalized)
  } else {
    let parent = parent_virtual_key(current_key)
    if parent.length() == 0 {
      normalize_virtual(normalized)
    } else {
      normalize_virtual(parent + "/" + normalized)
    }
  }
}

///|
fn is_macro_ident_char(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') ||
  (c >= 'A' && c <= 'Z') ||
  (c >= '0' && c <= '9') ||
  c == '_'
}

///|
fn expand_define_macros(
  value : String,
  defines : Map[String, String],
) -> String {
  if defines.is_empty() {
    return value
  }
  let chars = value.to_array()
  let n = chars.length()
  let out : Array[Char] = []
  let mut i = 0
  while i < n {
    if chars[i] == '$' {
      let mut j = i + 1
      while j < n && is_macro_ident_char(chars[j]) {
        j = j + 1
      }
      if j > i + 1 {
        let token = slice_chars(chars, i, j)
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
              match defines.get(slice_chars(chars, i, k)) {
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
    out.push(chars[i])
    i = i + 1
  }
  slice_chars(out, 0, out.length())
}

///|
fn load_disk_file(
  key : String,
  files : Map[String, String],
  loaded : Map[String, Bool],
  active_defines : Map[String, String],
) -> Unit {
  if loaded.contains(key) {
    return
  }
  loaded[key] = true
  let disk_path = key_to_disk_path(key)
  if !@fs.path_exists(disk_path) {
    return
  }
  let is_directory : Bool = @fs.is_dir(disk_path) catch { _ => false }
  if is_directory {
    return
  }
  let mut source_opt : String? = None
  try {
    source_opt = Some(@fs.read_file_to_string(disk_path))
  } catch {
    _ => ()
  }
  match source_opt {
    None => ()
    Some(source) => {
      files[key] = source
      let cst = @sfz.parse_sfz_cst(source)
      for node in cst.nodes {
        match node {
          @sfz.CstDefine(key~, raw_value~, ..) =>
            active_defines[key] = expand_define_macros(
              raw_value, active_defines,
            )
          @sfz.CstInclude(raw_path~, ..) =>
            if raw_path.length() > 0 {
              let expanded = expand_define_macros(raw_path, active_defines)
              let target_key = resolve_include_key(key, expanded)
              load_disk_file(target_key, files, loaded, active_defines)
            }
          _ => ()
        }
      }
    }
  }
}

///|
fn scan_sfz_dir(
  dir_disk : String,
  out : Array[String],
  visited : Map[String, Bool],
) -> Unit {
  if visited.contains(dir_disk) {
    return
  }
  visited[dir_disk] = true
  let mut entries : Array[String] = []
  try {
    entries = @fs.read_dir(dir_disk).to_owned()
  } catch {
    _ => ()
  }
  entries.sort()
  for name in entries {
    let child = if dir_disk.has_suffix("/") {
      dir_disk + name
    } else {
      dir_disk + "/" + name
    }
    let is_directory : Bool = @fs.is_dir(child) catch { _ => false }
    if is_directory {
      scan_sfz_dir(child, out, visited)
    } else if name.to_lower().has_suffix(".sfz") {
      out.push(child)
    }
  }
}

///|
fn collect_sfz_entries(dir_abs : String) -> Array[String] {
  let out : Array[String] = []
  let visited : Map[String, Bool] = Map([])
  scan_sfz_dir(dir_abs, out, visited)
  out.sort()
  out
}

///|
fn split_sample_segments(path : String) -> Array[String] {
  let out : Array[String] = []
  for segment in path.split("/") {
    if segment.length() > 0 {
      out.push(segment.to_owned())
    }
  }
  out
}

///|
fn find_dir_entry(entries : Array[String], segment : String) -> String? {
  for entry in entries {
    if entry == segment {
      return Some(entry)
    }
  }
  let lowered = segment.to_lower()
  let mut matched : String? = None
  let mut count = 0
  for entry in entries {
    if entry.to_lower() == lowered {
      count = count + 1
      matched = Some(entry)
    }
  }
  if count == 1 {
    matched
  } else {
    None
  }
}

///|
fn ensure_dir_loaded(
  disk_dir : String,
  rel_dir : String,
  dir_entries : Map[String, Array[String]],
) -> Unit {
  if dir_entries.contains(rel_dir) {
    return
  }
  let mut entries : Array[String] = []
  try {
    entries = @fs.read_dir(disk_dir).to_owned()
  } catch {
    _ => ()
  }
  entries.sort()
  dir_entries[rel_dir] = entries
}

///|
fn resolve_sample_actual(
  base_dir : String,
  sample_path : String,
  dir_entries : Map[String, Array[String]],
) -> String? {
  let segments = split_sample_segments(sample_path)
  if segments.length() == 0 {
    return None
  }
  let mut current = ""
  let mut cur_abs_dir = base_dir
  for idx, segment in segments {
    if segment == "." {
      continue
    }
    if segment == ".." {
      cur_abs_dir = parent_abs_directory(cur_abs_dir)
      if current.length() == 0 || current == ".." || current.has_suffix("/..") {
        current = if current.length() == 0 { ".." } else { current + "/.." }
      } else {
        current = parent_virtual_key(current)
      }
      ensure_dir_loaded(cur_abs_dir, current, dir_entries)
      continue
    }
    ensure_dir_loaded(cur_abs_dir, current, dir_entries)
    let entries : Array[String] = match dir_entries.get(current) {
      Some(found) => found
      None => []
    }
    match find_dir_entry(entries, segment) {
      None => return None
      Some(actual) => {
        let next = if current.length() == 0 {
          actual
        } else {
          current + "/" + actual
        }
        if idx == segments.length() - 1 {
          return Some(next)
        }
        current = next
        cur_abs_dir = if cur_abs_dir.has_suffix("/") {
          cur_abs_dir + actual
        } else {
          cur_abs_dir + "/" + actual
        }
      }
    }
  }
  None
}

///|
fn is_audio_sample_path(path : String) -> Bool {
  let lower = path.to_lower()
  lower.has_suffix(".wav") || lower.has_suffix(".flac")
}

///|
#cfg(any(target="native", target="wasm", target="js"))
fn read_audio_info(disk_path : String) -> @sfz.AudioSampleInfo? {
  let mut info : @sfz.AudioSampleInfo? = None
  try {
    let file = @fs.open(disk_path, mode=@fs.ReadOnly)
    defer file.close()
    let size = file.size()
    let limit : Int32 = if size <= 0L {
      0
    } else if size > AUDIO_HEADER_LIMIT.to_int64() {
      AUDIO_HEADER_LIMIT
    } else {
      size.to_int()
    }
    if limit >= 12 {
      let bytes = file.read_exactly(limit)
      match @sfz.inspect_audio_header(bytes) {
        Ok(parsed) => info = Some(parsed)
        Err(_) => ()
      }
    }
  } catch {
    _ => ()
  }
  info
}

///|
#cfg(target="wasm-gc")
fn read_audio_info(disk_path : String) -> @sfz.AudioSampleInfo? {
  let mut info : @sfz.AudioSampleInfo? = None
  let mut bytes_opt : Bytes? = None
  try {
    bytes_opt = Some(@fs.read_file_to_bytes(disk_path))
  } catch {
    _ => ()
  }
  match bytes_opt {
    Some(bytes) =>
      match @sfz.inspect_audio_header(bytes) {
        Ok(parsed) => info = Some(parsed)
        Err(_) => ()
      }
    None => ()
  }
  info
}

///|
fn scan_assets(
  base_dir : String,
  doc : @sfz.SfzDocument,
) -> (Map[String, Array[String]], Map[String, @sfz.AudioSampleInfo]) {
  let dir_entries : Map[String, Array[String]] = Map([])
  let audio_headers : Map[String, @sfz.AudioSampleInfo] = Map([])
  for region in @sfz.resolve_regions(doc) {
    let sample = region.sample
    if sample.length() == 0 || sample.has_prefix("*") {
      continue
    }
    match resolve_sample_actual(base_dir, sample, dir_entries) {
      None => ()
      Some(actual) =>
        if is_audio_sample_path(actual) && !audio_headers.contains(actual) {
          let disk_path = if base_dir.has_suffix("/") {
            base_dir + actual
          } else {
            base_dir + "/" + actual
          }
          match read_audio_info(disk_path) {
            Some(info) => audio_headers[actual] = info
            None => ()
          }
        }
    }
  }
  (dir_entries, audio_headers)
}

///|
fn make_display_bundle(
  bundle : @sfz.SfzParseBundle,
  base_abs : String,
) -> @sfz.SfzParseBundle {
  let origins : Array[(String, Int32)] = []
  for origin in bundle.line_origins {
    origins.push((display_key(origin.0, base_abs), origin.1))
  }
  { document: bundle.document, line_origins: origins, }
}

///|
fn json_escape(raw : String) -> String {
  let out = StringBuilder()
  let hex = "0123456789abcdef".to_array()
  for c in raw.to_array() {
    let code = c.to_int()
    if c == '"' {
      out.write_string("\\\"")
    } else if c == '\\' {
      out.write_string("\\\\")
    } else if c == '\n' {
      out.write_string("\\n")
    } else if c == '\r' {
      out.write_string("\\r")
    } else if c == '\t' {
      out.write_string("\\t")
    } else if code == 8 {
      out.write_string("\\b")
    } else if code == 12 {
      out.write_string("\\f")
    } else if code < 0x20 {
      out.write_string("\\u00")
      out.write_char(hex[(code >> 4) & 0xF])
      out.write_char(hex[code & 0xF])
    } else {
      out.write_char(c)
    }
  }
  out.to_string()
}

///|
fn json_diagnostic(
  resolved : @sfz.ResolvedSpan,
  diag : @sfz.SfzDiagnostic,
) -> String {
  let level = if diag.severity == @sfz.Error { "error" } else { "warning" }
  let out = StringBuilder()
  out.write_string("{\"file\":\"")
  out.write_string(json_escape(resolved.file))
  out.write_string("\",\"line\":")
  out.write_string(resolved.line.to_string())
  out.write_string(",\"column\":")
  out.write_string(resolved.column.to_string())
  out.write_string(",\"severity\":\"")
  out.write_string(level)
  out.write_string("\",\"code\":\"")
  out.write_string(json_escape(diag.code))
  out.write_string("\",\"message\":\"")
  out.write_string(json_escape(diag.message))
  out.write_string("\"}")
  out.to_string()
}

///|
fn parse_spec_arg(raw : String) -> @sfz.SfzSpecVersion {
  match raw.to_lower() {
    "v1" => @sfz.V1
    "v2" => @sfz.V2
    other => {
      eprintln("error: unsupported spec `\{other}`; expected v1 or v2")
      @env.exit(1)
    }
  }
}

///|
fn fail_usage(message : String) -> Unit {
  eprintln("error: \{message}")
  eprintln("Run `moonsfz --help` for usage.")
  @env.exit(1)
}

///|
fn read_text_or_exit(path : String, shown : String) -> String {
  let mut result : String? = None
  try {
    result = Some(@fs.read_file_to_string(path))
  } catch {
    @fs.IOError(msg) => {
      eprintln("error: failed to read `\{shown}`: \{msg}")
      @env.exit(1)
    }
  }
  match result {
    Some(source) => source
    None => ""
  }
}

///|
fn print_help() -> Unit {
  println("moonsfz - SFZ v1/v2 parser, linter, formatter and inspector")
  println("")
  println("Usage:")
  println(
    "  moonsfz lint <file.sfz|dir> [--spec v1|v2] [--allow-vendor] [--no-assets] [--json]",
  )
  println("  moonsfz format <file.sfz> [--write] [--check]")
  println("  moonsfz inspect <file.sfz>")
  println("  moonsfz --version")
  println("  moonsfz --help")
  println("")
  println("Commands:")
  println(
    "  lint     Validate SFZ files (recursively for directories) and referenced samples",
  )
  println(
    "  format   Losslessly reformat an SFZ file (use --write / -w to update in place)",
  )
  println("  inspect  Resolve regions and print them as JSON")
  println("  help     Show this help message")
  println("")
  println("Options:")
  println("  --spec v1|v2      Restrict lint to SFZ v1 or v2 standard opcodes")
  println("  --allow-vendor    Allow vendor extension headers/opcodes")
  println(
    "  --no-assets       Skip sample existence, case and frame-bound checks",
  )
  println("  --json            Emit lint diagnostics as a JSON array")
  println("  --write, -w       Write formatted output back to the input file")
  println(
    "  --check           Check formatting without writing (exit 1 if needed)",
  )
  println("  --version, -V     Print moonsfz version")
}

///|
fn run_lint(args : Array[String]) -> Unit {
  let mut target : String? = None
  let mut spec : @sfz.SfzSpecVersion? = None
  let mut allow_vendor = false
  let mut no_assets = false
  let mut json = false
  let mut i = 2
  while i < args.length() {
    let arg = args[i]
    if arg == "--help" || arg == "-h" {
      print_help()
      return
    } else if arg == "--spec" {
      if i + 1 >= args.length() {
        fail_usage("`--spec` requires v1 or v2")
      } else {
        i = i + 1
        spec = Some(parse_spec_arg(args[i]))
      }
    } else if arg.has_prefix("--spec=") {
      let chars = arg.to_array()
      spec = Some(parse_spec_arg(slice_chars(chars, 7, chars.length())))
    } else if arg == "--allow-vendor" {
      allow_vendor = true
    } else if arg == "--no-assets" {
      no_assets = true
    } else if arg == "--json" {
      json = true
    } else if arg.has_prefix("-") {
      fail_usage("unknown lint option `\{arg}`")
    } else if target is None {
      target = Some(arg)
    } else {
      fail_usage("unexpected argument `\{arg}`")
    }
    i = i + 1
  }
  let target_raw = match target {
    Some(value) => value
    None => {
      eprintln("error: lint requires <file.sfz|dir>")
      @env.exit(1)
    }
  }
  let target_abs = normalize_abs_path(target_raw)
  if !@fs.path_exists(target_abs) {
    eprintln("error: path not found: \{target_raw}")
    @env.exit(1)
  }
  let target_is_dir : Bool = @fs.is_dir(target_abs) catch { _ => false }
  let entries : Array[String] = if target_is_dir {
    collect_sfz_entries(target_abs)
  } else {
    [target_abs]
  }
  let lint_options : @sfz.LintOptions = {
    max_version: spec,
    allow_vendor_extensions: allow_vendor,
  }
  let json_objects : Array[String] = []
  let mut has_error = false
  for entry_abs in entries {
    let entry_key = abs_path_to_key(entry_abs)
    let files : Map[String, String] = Map([])
    let loaded : Map[String, Bool] = Map([])
    let active_defines : Map[String, String] = Map([])
    load_disk_file(entry_key, files, loaded, active_defines)
    let bundle = @sfz.parse_sfz_bundle_with_includes(entry_key, files)
    let diags : Array[@sfz.SfzDiagnostic] = []
    for diag in @sfz.validate_sfz_with_options(bundle.document, lint_options) {
      diags.push(diag)
    }
    if !no_assets {
      let base_dir = parent_abs_directory(entry_abs)
      let (dir_entries, audio_headers) = scan_assets(base_dir, bundle.document)
      for
        diag in @sfz.validate_sfz_assets(
          bundle.document,
          dir_entries,
          audio_headers,
        ) {
        diags.push(diag)
      }
    }
    let display_base = if target_is_dir {
      target_abs
    } else {
      parent_abs_directory(entry_abs)
    }
    let display_bundle = make_display_bundle(bundle, display_base)
    for diag in diags {
      if diag.severity == @sfz.Error {
        has_error = true
      }
      if json {
        let resolved = @sfz.resolve_span(display_bundle, diag.span)
        json_objects.push(json_diagnostic(resolved, diag))
      } else {
        println(@sfz.format_bundle_diagnostic(display_bundle, diag))
      }
    }
  }
  if json {
    println("[" + json_objects.join(",") + "]")
  }
  if has_error {
    @env.exit(1)
  }
}

///|
fn run_format(args : Array[String]) -> Unit {
  let mut target : String? = None
  let mut write = false
  let mut check = false
  let mut i = 2
  while i < args.length() {
    let arg = args[i]
    if arg == "--help" || arg == "-h" {
      print_help()
      return
    } else if arg == "--write" || arg == "-w" {
      write = true
    } else if arg == "--check" {
      check = true
    } else if arg.has_prefix("-") {
      fail_usage("unknown format option `\{arg}`")
    } else if target is None {
      target = Some(arg)
    } else {
      fail_usage("unexpected argument `\{arg}`")
    }
    i = i + 1
  }
  if check && write {
    fail_usage("`--check` cannot be combined with `--write`")
  }
  let target_raw = match target {
    Some(value) => value
    None => {
      eprintln("error: format requires <file.sfz>")
      @env.exit(1)
    }
  }
  let path = normalize_abs_path(target_raw)
  if !@fs.path_exists(path) {
    eprintln("error: file not found: \{target_raw}")
    @env.exit(1)
  }
  let is_directory : Bool = @fs.is_dir(path) catch { _ => false }
  if is_directory {
    eprintln("error: format expects a .sfz file, got directory: \{target_raw}")
    @env.exit(1)
  }
  let source = read_text_or_exit(path, target_raw)
  let formatted = @sfz.format_sfz_lossless(source)
  if check {
    if normalize_line_endings(source) != formatted {
      eprintln("error: needs formatting: \{target_raw}")
      @env.exit(1)
    }
    return
  }
  if write {
    @fs.write_string_to_file(path, formatted) catch {
      @fs.IOError(msg) => {
        eprintln("error: failed to write `\{target_raw}`: \{msg}")
        @env.exit(1)
      }
    }
  } else if formatted.length() > 0 {
    println(formatted.trim_end(chars="\n"))
  }
}

///|
fn run_inspect(args : Array[String]) -> Unit {
  let mut target : String? = None
  let mut i = 2
  while i < args.length() {
    let arg = args[i]
    if arg == "--help" || arg == "-h" {
      print_help()
      return
    } else if arg.has_prefix("-") {
      fail_usage("unknown inspect option `\{arg}`")
    } else if target is None {
      target = Some(arg)
    } else {
      fail_usage("unexpected argument `\{arg}`")
    }
    i = i + 1
  }
  let target_raw = match target {
    Some(value) => value
    None => {
      eprintln("error: inspect requires <file.sfz>")
      @env.exit(1)
    }
  }
  let path = normalize_abs_path(target_raw)
  if !@fs.path_exists(path) {
    eprintln("error: file not found: \{target_raw}")
    @env.exit(1)
  }
  let is_directory : Bool = @fs.is_dir(path) catch { _ => false }
  if is_directory {
    eprintln("error: inspect expects a .sfz file, got directory: \{target_raw}")
    @env.exit(1)
  }
  let entry_key = abs_path_to_key(path)
  let files : Map[String, String] = Map([])
  let loaded : Map[String, Bool] = Map([])
  let active_defines : Map[String, String] = Map([])
  load_disk_file(entry_key, files, loaded, active_defines)
  let bundle = @sfz.parse_sfz_bundle_with_includes(entry_key, files)
  println(@sfz.resolved_regions_to_json(@sfz.resolve_regions(bundle.document)))
}

///|
fn run_demo() -> Unit {
  // 1) Multi-file #include instrument loading.
  let files : Map[String, String] = Map([])
  files["instruments/strings.sfz"] = (
    #|<control>
    #|default_path=samples/strings/
    #|set_cc1=64
    #|#include "../shared/keyswitch.sfzh"
    #|#include "../shared/roundrobin.sfzh"
  )
  files["shared/keyswitch.sfzh"] = (
    #|#define $KS c1
    #|<global>
    #|sw_lokey=$KS sw_hikey=$KS sw_default=$KS
  )
  files["shared/roundrobin.sfzh"] = (
    #|<group>
    #|lokey=c3 hikey=c5 lovel=1 hivel=127 locc1=64 hicc1=127
    #|<region>
    #|sw_last=$KS seq_length=2 seq_position=1 sample=lead_a.wav
    #|<region>
    #|sw_last=$KS seq_length=2 seq_position=2 sample=lead_b.wav
  )
  let strings_doc = @sfz.parse_sfz_with_includes(
    "instruments/strings.sfz", files,
  )
  let strings_diags = @sfz.validate_sfz(strings_doc)
  println(
    "1) #include instrument: \{strings_doc.includes.length()} includes, \{strings_doc.sections.length()} sections, \{strings_diags.length()} diagnostics",
  )
  for path in strings_doc.includes {
    println("   include: \{path}")
  }

  // 2) syntax.yml static specification report.
  let report_src =
    #|<control>
    #|<region>
    #|sample=violin.wav lokey=c5 hikey=c3 volume_curvecc8=8 amp_attack=2 ampeg_relase=0.3
  let report_doc = @sfz.parse_sfz(report_src)
  let report = @sfz.validate_sfz_with_options(
    report_doc,
    @sfz.default_lint_options(),
  )
  println("2) spec check: \{report.length()} diagnostics")
  for d in report {
    let level = if d.severity == @sfz.Error { "error" } else { "warning" }
    println(
      "   \{d.code} (\{level}) L\{d.span.line}:\{d.span.column} \{d.message}",
    )
  }

  // 3) Stateful event stream: keyswitch, legato, and hi-hat choking.
  let performance_doc = @sfz.parse_sfz(
    (
      #|<control>
      #|default_path=samples/
      #|<global>
      #|sw_lokey=c1 sw_hikey=c2 sw_default=c1
      #|<group>
      #|lokey=c3 hikey=c5
      #|<region>
      #|sw_last=c1 trigger=first sample=strings_lead.wav
      #|<region>
      #|sw_last=c1 trigger=legato sample=strings_legato.wav
      #|<region>
      #|sw_last=c2 trigger=attack sample=strings_pizz.wav
      #|<region>
      #|lokey=42 hikey=42 group=2 sample=hat_closed.wav
      #|<region>
      #|lokey=46 hikey=46 group=1 off_by=2 sample=hat_open.wav
    ),
  )
  let state = @sfz.SamplerState::new(performance_doc)
  let events : Array[(String, @sfz.MidiEvent)] = [
    ("NoteOn C4", @sfz.NoteOn(key=60, velocity=100, rand=0.5)),
    ("NoteOn E4", @sfz.NoteOn(key=64, velocity=100, rand=0.5)),
    ("NoteOff C4", @sfz.NoteOff(key=60, velocity=64, rand=0.5)),
    ("NoteOff E4", @sfz.NoteOff(key=64, velocity=64, rand=0.5)),
    ("Keyswitch C2", @sfz.NoteOn(key=36, velocity=100, rand=0.5)),
    ("NoteOn C4", @sfz.NoteOn(key=60, velocity=100, rand=0.5)),
    ("OpenHat", @sfz.NoteOn(key=46, velocity=100, rand=0.5)),
    ("ClosedHat", @sfz.NoteOn(key=42, velocity=100, rand=0.5)),
  ]
  println("3) SamplerState event stream")
  for item in events {
    let result = state.process(item.1)
    let names = result.triggered.map(fn(r) { r.sample }).join(", ")
    let choked_parts : Array[String] = []
    for g in result.choked_groups {
      choked_parts.push("\{g}")
    }
    let choked = choked_parts.join(", ")
    println("   \{item.0} -> triggered=[\{names}] choked=[\{choked}]")
  }

  // 4) JSON summary output.
  let json_summary = @sfz.resolved_regions_to_json(
    @sfz.resolve_regions(strings_doc),
  )
  println("4) JSON summary: \{json_summary}")

  // 5) Lossless formatting keeps comments and unexpanded macros.
  let draft =
    #|// keep this comment
    #|#define $LAYER soft
    #|<region> sample=piano_$LAYER.wav lovel=1 hivel=64 // soft layer
  println("5) lossless format:")
  println(@sfz.format_sfz_lossless(draft).trim_end(chars="\n"))
}

///|
fn main {
  let args = @env.args()
  if args.length() <= 1 {
    run_demo()
  } else {
    match args[1] {
      "--help" | "-h" | "help" => print_help()
      "--version" | "-V" => println("moonsfz \{CLI_VERSION}")
      "lint" => run_lint(args)
      "format" => run_format(args)
      "inspect" => run_inspect(args)
      other => {
        eprintln("error: unknown command `\{other}`")
        print_help()
        @env.exit(1)
      }
    }
  }
}

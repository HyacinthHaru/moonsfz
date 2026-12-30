///|
test "normalize_virtual normalizes separators and dot segments" {
  assert_eq(normalize_virtual("a\\b\\c.sfz"), "a/b/c.sfz")
  assert_eq(normalize_virtual("a/./b/../c"), "a/c")
  assert_eq(normalize_virtual("/a//b/"), "a/b")
  assert_eq(normalize_virtual("../a"), "a")
}

///|
test "relative_path computes dot relative paths" {
  assert_eq(relative_path("/a/b", "/a/b/c/d.sfz"), "c/d.sfz")
  assert_eq(relative_path("/a/b", "/a/c.sfz"), "../c.sfz")
  assert_eq(relative_path("/a/b", "/a/b"), ".")
  assert_eq(relative_path("C:/a", "D:/b"), "D:/b")
}

///|
test "resolve_include_key resolves relative and absolute include paths" {
  assert_eq(
    resolve_include_key("instruments/strings.sfz", "../shared/ks.sfzh"),
    "shared/ks.sfzh",
  )
  assert_eq(resolve_include_key("main.sfz", "sub/a.sfzh"), "sub/a.sfzh")
  assert_eq(resolve_include_key("dir/main.sfz", "/abs/x.sfzh"), "abs/x.sfzh")
  assert_eq(resolve_include_key("dir/main.sfz", "..\\other.sfzh"), "other.sfzh")
}

///|
test "expand_define_macros expands tokens and preserves unknown macros" {
  let defines : Map[String, String] = { "$ART": "pp", "$ROOT": "c4" }
  assert_eq(expand_define_macros("$ROOT/$ART.wav", defines), "c4/pp.wav")
  assert_eq(expand_define_macros("$ART_$ROOT", defines), "pp_c4")
  assert_eq(expand_define_macros("$UNKNOWN/a", defines), "$UNKNOWN/a")
  let empty : Map[String, String] = Map([])
  assert_eq(expand_define_macros("$ROOT", empty), "$ROOT")
}

///|
test "find_dir_entry matches exact and unique case-insensitive entries" {
  assert_eq(find_dir_entry(["Samples", "kick.wav"], "Samples"), Some("Samples"))
  assert_eq(find_dir_entry(["Samples", "kick.wav"], "samples"), Some("Samples"))
  assert_eq(find_dir_entry(["Kick.wav", "kick.wav"], "KICK.WAV"), None)
  assert_eq(find_dir_entry(["kick.wav"], "snare.wav"), None)
}

///|
test "is_audio_sample_path recognizes wav and flac extensions" {
  assert_true(is_audio_sample_path("samples/Kick.WAV"))
  assert_true(is_audio_sample_path("a/b.FLAC"))
  assert_true(!is_audio_sample_path("a/b.sfz"))
  assert_true(!is_audio_sample_path("a/wav"))
}

///|
test "json_escape escapes quotes backslashes and control characters" {
  assert_eq(json_escape("a\"b\\c\n\t\r"), "a\\\"b\\\\c\\n\\t\\r")
  assert_eq(json_escape("\u{0001}"), "\\u0001")
  assert_eq(json_escape("plain"), "plain")
}

///|
test "json_diagnostic renders deterministic diagnostic JSON" {
  let resolved : @sfz.ResolvedSpan = { file: "a\"b.sfz", line: 3, column: 7, }
  let diag : @sfz.SfzDiagnostic = {
    code: "E010",
    severity: @sfz.Warning,
    message: "bad \"value\"",
    span: { line: 1, column: 1, },
  }
  assert_eq(
    json_diagnostic(resolved, diag),
    "{\"file\":\"a\\\"b.sfz\",\"line\":3,\"column\":7,\"severity\":\"warning\",\"code\":\"E010\",\"message\":\"bad \\\"value\\\"\"}",
  )
}

///|
test "normalize_line_endings converts crlf to lf" {
  assert_eq(normalize_line_endings("a\r\nb\r\n"), "a\nb\n")
  assert_eq(normalize_line_endings("a\nb\n"), "a\nb\n")
  assert_eq(normalize_line_endings("a\rb"), "a\rb")
}

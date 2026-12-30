///|
test "strip_comments protects quoted comment markers and normalizes bom and crlf" {
  let diagnostics : Array[SfzDiagnostic] = []
  let cleaned = chars_to_string(
    strip_comments(
      "\u{FEFF}<region> sample=\"a//b.wav\" label_cc1=\"http://example.com\" note=\"fx/*1*/.wav\" // tail\r\n<region> a=1\r\n",
      diagnostics,
    ),
  )
  assert_eq(diagnostics.length(), 0)
  assert_true(cleaned.has_prefix("<region> sample=\"a//b.wav\""))
  assert_true(cleaned.contains("label_cc1=\"http://example.com\""))
  assert_true(cleaned.contains("note=\"fx/*1*/.wav\""))
  assert_true(!cleaned.contains("// tail"))
  assert_true(!cleaned.contains("\u{FEFF}"))
  assert_true(cleaned.contains("<region> a=1 \n"))
}

///|
test "levenshtein_distance computes edit distance" {
  assert_eq(levenshtein_distance("kitten", "sitting"), 3)
  assert_eq(levenshtein_distance("", "abc"), 3)
  assert_eq(levenshtein_distance("same", "same"), 0)
}

///|
test "suggest_opcode_name proposes closest standard opcode" {
  assert_eq(suggest_opcode_name("ampeg_relase"), Some("ampeg_release"))
  assert_eq(suggest_opcode_name("zzzzzzzzzzzzzzzz"), None)
}

///|
test "parse_signed_int64 parses signs whitespace and rejects junk" {
  assert_eq(parse_signed_int64("42"), Some(42L))
  assert_eq(parse_signed_int64(" -7 "), Some(-7L))
  assert_eq(parse_signed_int64("+15"), Some(15L))
  assert_eq(parse_signed_int64(""), None)
  assert_eq(parse_signed_int64("-"), None)
  assert_eq(parse_signed_int64("12x"), None)
}

///|
test "normalize_virtual_path resolves separators and dot segments" {
  assert_eq(normalize_virtual_path("a\\b\\c.sfz"), "a/b/c.sfz")
  assert_eq(normalize_virtual_path("dir/../other/./file.sfz"), "other/file.sfz")
  assert_eq(normalize_virtual_path("../x/y.sfzh"), "x/y.sfzh")
}

///|
test "resolve_sample_asset_path resolves case-insensitively and normalizes dots" {
  let entries : Map[String, Array[String]] = {
    "": ["Samples", "sub"],
    "Samples": ["Kick.WAV", "sub"],
    "Samples/sub": ["snare.wav"],
    "sub": [],
  }
  let (found, actual, mismatch) = resolve_sample_asset_path(
    "./samples/kick.wav", entries,
  )
  assert_true(found)
  assert_eq(actual, "Samples/Kick.WAV")
  assert_true(mismatch)
  let (found2, actual2, mismatch2) = resolve_sample_asset_path(
    "Samples/sub/../Kick.WAV", entries,
  )
  assert_true(found2)
  assert_eq(actual2, "Samples/Kick.WAV")
  assert_true(!mismatch2)
  let (found3, _, _) = resolve_sample_asset_path("missing.wav", entries)
  assert_true(!found3)
}

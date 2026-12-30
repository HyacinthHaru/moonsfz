///|
fn audio_bytes_match(data : Bytes, offset : Int32, text : String) -> Bool {
  let chars = text.to_array()
  if offset < 0 || offset + chars.length() > data.length() {
    return false
  }
  for i = 0; i < chars.length(); i = i + 1 {
    if data[offset + i].to_int() != chars[i].to_int() {
      return false
    }
  }
  true
}

///|
fn audio_u16_le(data : Bytes, offset : Int32) -> Int32 {
  data[offset].to_int() | (data[offset + 1].to_int() << 8)
}

///|
fn audio_u32_le(data : Bytes, offset : Int32) -> Int64 {
  let b0 = data[offset].to_int().to_int64()
  let b1 = data[offset + 1].to_int().to_int64()
  let b2 = data[offset + 2].to_int().to_int64()
  let b3 = data[offset + 3].to_int().to_int64()
  b0 | (b1 << 8) | (b2 << 16) | (b3 << 24)
}

///|
fn audio_u24_be(data : Bytes, offset : Int32) -> Int64 {
  let b0 = data[offset].to_int().to_int64()
  let b1 = data[offset + 1].to_int().to_int64()
  let b2 = data[offset + 2].to_int().to_int64()
  (b0 << 16) | (b1 << 8) | b2
}

///|
fn parse_wav_header(data : Bytes) -> Result[AudioSampleInfo, String] {
  let len = data.length()
  if len < 12 {
    return Err("Truncated WAV header: expected at least 12 bytes")
  }
  if !audio_bytes_match(data, 0, "RIFF") || !audio_bytes_match(data, 8, "WAVE") {
    return Err("Invalid WAV header: expected `RIFF` and `WAVE` signatures")
  }
  let mut pos = 12
  let mut has_fmt = false
  let mut channels : Int32? = None
  let mut sample_rate : Int32? = None
  let mut block_align : Int32? = None
  let mut bits_per_sample : Int32? = None
  let mut data_size : Int64? = None
  while pos + 8 <= len {
    let size = audio_u32_le(data, pos + 4)
    let body = pos + 8
    if audio_bytes_match(data, pos, "fmt ") {
      if size < 16L {
        return Err("Invalid WAV fmt chunk: expected at least 16 bytes")
      }
      if body.to_int64() + 16L > len.to_int64() {
        return Err("Truncated WAV fmt chunk")
      }
      channels = Some(audio_u16_le(data, body + 2))
      sample_rate = Some(audio_u32_le(data, body + 4).to_int())
      block_align = Some(audio_u16_le(data, body + 12))
      bits_per_sample = Some(audio_u16_le(data, body + 14))
      has_fmt = true
      let next = body.to_int64() + size + size % 2L
      if next > len.to_int64() {
        return Err("Truncated WAV chunk after fmt")
      }
      pos = next.to_int()
    } else if audio_bytes_match(data, pos, "data") {
      data_size = Some(size)
      if has_fmt {
        break
      }
      let next = body.to_int64() + size + size % 2L
      if next > len.to_int64() {
        break
      }
      pos = next.to_int()
    } else {
      let next = body.to_int64() + size + size % 2L
      if next > len.to_int64() {
        return Err("Truncated WAV chunk")
      }
      pos = next.to_int()
    }
  }
  match (channels, sample_rate, block_align, bits_per_sample, data_size) {
    (Some(ch), Some(sr), Some(ba), Some(bits), Some(ds)) => {
      if ch <= 0 {
        return Err("Invalid WAV header: channel count must be positive")
      }
      if sr <= 0 {
        return Err("Invalid WAV header: sample rate must be positive")
      }
      if ba <= 0 {
        return Err("Invalid WAV header: block_align must be positive")
      }
      if bits <= 0 {
        return Err("Invalid WAV header: bits per sample must be positive")
      }
      let total_frames = ds / ba.to_int64()
      Ok({
        format: Wav,
        sample_rate: sr,
        channels: ch,
        bits_per_sample: bits,
        total_frames,
      })
    }
    _ =>
      if data_size is None {
        Err("Missing WAV data chunk")
      } else {
        Err("Missing WAV fmt chunk")
      }
  }
}

///|
fn parse_flac_header(data : Bytes) -> Result[AudioSampleInfo, String] {
  let len = data.length()
  if len < 4 || !audio_bytes_match(data, 0, "fLaC") {
    return Err("Invalid FLAC header: missing `fLaC` marker")
  }
  let mut pos = 4
  while pos + 4 <= len {
    let header = data[pos].to_int()
    let is_last = (header & 0x80) != 0
    let block_type = header & 0x7F
    let block_len = audio_u24_be(data, pos + 1)
    let body = pos + 4
    let body_end = body.to_int64() + block_len
    if block_type == 0 && block_len < 34L {
      return Err("Invalid FLAC STREAMINFO block: expected at least 34 bytes")
    }
    if body_end > len.to_int64() {
      return Err("Truncated FLAC metadata block")
    }
    if block_type == 0 {
      let b10 = data[body + 10].to_int().to_int64()
      let b11 = data[body + 11].to_int().to_int64()
      let b12 = data[body + 12].to_int().to_int64()
      let b13 = data[body + 13].to_int().to_int64()
      let b14 = data[body + 14].to_int().to_int64()
      let b15 = data[body + 15].to_int().to_int64()
      let b16 = data[body + 16].to_int().to_int64()
      let b17 = data[body + 17].to_int().to_int64()
      let sample_rate = ((b10 << 12) | (b11 << 4) | (b12 >> 4)).to_int()
      let channels = (((b12 >> 1) & 0x07L) + 1L).to_int()
      let bits = ((((b12 & 0x01L) << 4) | (b13 >> 4)) + 1L).to_int()
      let total_frames = ((b13 & 0x0FL) << 32) |
        (b14 << 24) |
        (b15 << 16) |
        (b16 << 8) |
        b17
      if sample_rate <= 0 {
        return Err("Invalid FLAC STREAMINFO: sample rate must be positive")
      }
      if channels <= 0 || channels > 8 {
        return Err("Invalid FLAC STREAMINFO: channel count out of range")
      }
      if bits <= 0 || bits > 32 {
        return Err("Invalid FLAC STREAMINFO: bits per sample out of range")
      }
      return Ok({
        format: Flac,
        sample_rate,
        channels,
        bits_per_sample: bits,
        total_frames,
      })
    }
    if is_last {
      break
    }
    pos = body_end.to_int()
  }
  Err("Missing FLAC STREAMINFO metadata block")
}

///|
/// Inspect the container header bytes of a WAV or FLAC sample and derive its
/// format metadata and total frame count. Only the header region is required
/// for WAV input; the sample payload does not need to be present.
pub fn inspect_audio_header(data : Bytes) -> Result[AudioSampleInfo, String] {
  if audio_bytes_match(data, 0, "fLaC") {
    parse_flac_header(data)
  } else if audio_bytes_match(data, 0, "RIFF") {
    parse_wav_header(data)
  } else {
    Err("Unsupported audio header: expected RIFF/WAVE or fLaC signature")
  }
}

///|
fn split_path_segments(path : String) -> Array[String] {
  let out : Array[String] = []
  let mut cur : Array[Char] = []
  for c in path.to_array() {
    if c == '/' {
      if cur.length() > 0 {
        out.push(slice_string(cur, 0, cur.length()))
      }
      cur = []
    } else {
      cur.push(c)
    }
  }
  if cur.length() > 0 {
    out.push(slice_string(cur, 0, cur.length()))
  }
  out
}

///|
fn join_path_segments(segments : Array[String]) -> String {
  let sb = StringBuilder()
  for i = 0; i < segments.length(); i = i + 1 {
    if i > 0 {
      sb.write_char('/')
    }
    sb.write_string(segments[i])
  }
  sb.to_string()
}

///|
fn resolve_dir_entry(
  dir_entries : Map[String, Array[String]],
  current_dir : String,
  segment : String,
) -> (Bool, String, Bool) {
  match dir_entries.get(current_dir) {
    None => (false, "", false)
    Some(entries) => {
      for entry in entries {
        if entry == segment {
          return (true, entry, true)
        }
      }
      let lowered = segment.to_lower()
      let mut matched : String? = None
      let mut match_count = 0
      for entry in entries {
        if entry.to_lower() == lowered {
          match_count = match_count + 1
          matched = Some(entry)
        }
      }
      if match_count == 1 {
        match matched {
          Some(entry) => (true, entry, false)
          None => (false, "", false)
        }
      } else {
        (false, "", false)
      }
    }
  }
}

///|
fn resolve_sample_asset_path(
  path : String,
  dir_entries : Map[String, Array[String]],
) -> (Bool, String, Bool) {
  let segments = split_path_segments(path)
  let mut current_dir = ""
  let actual_segments : Array[String] = []
  let mut case_mismatch = false
  for segment in segments {
    if segment == "." {
      continue
    }
    if segment == ".." {
      let can_pop = actual_segments.length() > 0 &&
        actual_segments[actual_segments.length() - 1] != ".."
      if can_pop {
        ignore(actual_segments.pop())
      } else {
        actual_segments.push("..")
      }
      current_dir = join_path_segments(actual_segments)
      continue
    }
    let (found, actual, exact) = resolve_dir_entry(
      dir_entries, current_dir, segment,
    )
    if !found {
      return (false, "", false)
    }
    if !exact {
      case_mismatch = true
    }
    actual_segments.push(actual)
    current_dir = join_path_segments(actual_segments)
  }
  (true, join_path_segments(actual_segments), case_mismatch)
}

///|
fn parse_signed_int64(raw : String) -> Int64? {
  let chars = trim_ascii(raw).to_array()
  let n = chars.length()
  if n == 0 {
    return None
  }
  let mut idx = 0
  let mut sign = 1L
  if chars[0] == '-' {
    sign = -1L
    idx = 1
  } else if chars[0] == '+' {
    idx = 1
  }
  if idx >= n {
    return None
  }
  let mut acc = 0L
  while idx < n {
    let c = chars[idx]
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10L + (c.to_int() - '0'.to_int()).to_int64()
    idx = idx + 1
  }
  Some(acc * sign)
}

///|
/// Validate every `<region>` sample path against a case-sensitive directory
/// table and optional audio header metadata.
pub fn validate_sfz_assets(
  doc : SfzDocument,
  dir_entries : Map[String, Array[String]],
  audio_headers : Map[String, AudioSampleInfo],
) -> Array[SfzDiagnostic] {
  let out : Array[SfzDiagnostic] = []
  for region in collect_effective_regions(doc) {
    let eff = region.opcodes
    let raw_sample = match eff.get("sample") {
      Some(v) => v
      None => ""
    }
    if raw_sample.length() == 0 {
      continue
    }
    let normalized = normalize_sample_path(region.default_path, raw_sample)
    if normalized.length() == 0 || normalized.has_prefix("*") {
      continue
    }
    let span = match region.local_spans.get("sample") {
      Some(s) => s
      None => region.span
    }
    let (found, actual, case_mismatch) = resolve_sample_asset_path(
      normalized, dir_entries,
    )
    if !found {
      out.push({
        code: "E015",
        severity: Error,
        message: "Sample file not found: `\{normalized}`",
        span,
      })
      continue
    }
    if case_mismatch {
      out.push({
        code: "W008",
        severity: Warning,
        message: "Case-sensitive path mismatch: referenced `\{normalized}`, actual `\{actual}`",
        span,
      })
    }
    let info = match audio_headers.get(actual) {
      Some(i) => Some(i)
      None => audio_headers.get(normalized)
    }
    match info {
      Some(audio_info) =>
        if audio_info.total_frames > 0L {
          for name in ["offset", "end", "loop_start", "loop_end"] {
            match eff.get(name) {
              Some(raw) =>
                match parse_signed_int64(raw) {
                  Some(value) =>
                    if value >= 0L && value >= audio_info.total_frames {
                      let op_span = match region.local_spans.get(name) {
                        Some(s) => s
                        None => span
                      }
                      out.push({
                        code: "E016",
                        severity: Error,
                        message: "Sample frame index out of bounds `0..\{audio_info.total_frames - 1L}` for `\{name}` (\{value})",
                        span: op_span,
                      })
                    }
                  None => ()
                }
              None => ()
            }
          }
        }
      None => ()
    }
  }
  out
}

///|
fn is_ascii_lower_letter(c : Char) -> Bool {
  c >= 'a' && c <= 'z'
}

///|
fn is_ascii_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
fn digits_to_int(chars : Array[Char], start : Int32, end : Int32) -> Int32 {
  let mut value = 0
  for i = start; i < end; i = i + 1 {
    value = value * 10 + (chars[i].to_int() - '0'.to_int())
  }
  value
}

///|
fn placeholder_for_index(index : Int32) -> String {
  if index == 0 {
    "N"
  } else if index == 1 {
    "X"
  } else {
    "Y"
  }
}

///|
/// Normalize an opcode name by replacing numeric components with stable
/// placeholders (`N`, `X`, `Y`) and applying SFZ special-case patterns.
pub fn normalize_opcode_name(raw_name : String) -> NormalizedOpcode {
  let chars = raw_name.to_lower().to_array()
  let n = chars.length()
  let out = StringBuilder()
  let numbers : Array[(String, Int32)] = []
  let mut i = 0
  while i < n {
    if is_ascii_lower_letter(chars[i]) {
      let pre_start = i
      while i < n && is_ascii_lower_letter(chars[i]) {
        i = i + 1
      }
      let pre_end = i
      if i < n && is_ascii_digit(chars[i]) {
        let num_start = i
        while i < n && is_ascii_digit(chars[i]) {
          i = i + 1
        }
        let token = slice_string(chars, pre_start, i)
        if token == "vel2" ||
          token == "cutoff2" ||
          token == "resonance2" ||
          token == "wave2" {
          out.write_string(token)
        } else if numbers.length() < 3 {
          let placeholder = placeholder_for_index(numbers.length())
          let value = digits_to_int(chars, num_start, i)
          numbers.push((placeholder, value))
          for k = pre_start; k < pre_end; k = k + 1 {
            out.write_char(chars[k])
          }
          out.write_string(placeholder)
        } else {
          for k = pre_start; k < i; k = k + 1 {
            out.write_char(chars[k])
          }
        }
      } else {
        for k = pre_start; k < i; k = k + 1 {
          out.write_char(chars[k])
        }
      }
    } else if is_ascii_digit(chars[i]) {
      let num_start = i
      while i < n && is_ascii_digit(chars[i]) {
        i = i + 1
      }
      if numbers.length() < 3 {
        let placeholder = placeholder_for_index(numbers.length())
        let value = digits_to_int(chars, num_start, i)
        numbers.push((placeholder, value))
        out.write_string(placeholder)
      } else {
        for k = num_start; k < i; k = k + 1 {
          out.write_char(chars[k])
        }
      }
    } else {
      out.write_char(chars[i])
      i = i + 1
    }
  }
  let pattern = out.to_string()
  let final_pattern = if pattern.has_prefix("varN") {
    let prefix = pattern[:8]
    if prefix == "varN_mod" || prefix == "varN_onc" || prefix == "varN_cur" {
      "varNN" + pattern[4:].to_owned()
    } else {
      "varNN_*"
    }
  } else if pattern.has_prefix("hint_") {
    "hint_*"
  } else if pattern.has_suffix("_mod") {
    "*_mod"
  } else {
    pattern
  }
  { pattern: final_pattern, numbers, }
}

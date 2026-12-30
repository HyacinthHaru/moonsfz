///|
/// Stateful MIDI trigger engine tracking controller values, held notes, and
/// keyswitch state across events.
#derive(Eq, Debug)
pub(all) struct SamplerState {
  regions : Array[ResolvedRegion]
  cc_values : FixedArray[Int32]
  mut pitch_bend : Int32
  mut chanaft : Int32
  poly_aftertouch : Map[Int32, Int32]
  held_keys : Map[Int32, Bool]
  mut held_performance_count : Int32
  mut last_keyswitch_key : Int32?
  keyswitch_ranges : Array[(Int32, Int32)]
  keyswitch_keys : Array[Int32]
  seq_counters : FixedArray[Int32]
  active_voices : Array[(Int32, Int32?, Int32?, String)]
}

///|
fn opcode_int_value(
  opcodes : Map[String, String],
  name : String,
  default_value : Int32,
) -> Int32 {
  match opcodes.get(name) {
    Some(raw) => parse_uint(raw).unwrap_or(default_value)
    None => default_value
  }
}

///|
fn opcode_float_value(
  opcodes : Map[String, String],
  name : String,
  default_value : Double,
) -> Double {
  match opcodes.get(name) {
    Some(raw) => parse_float(raw).unwrap_or(default_value)
    None => default_value
  }
}

///|
/// Create a sampler state with resolved regions, `<control>` offsets, and
/// initial CC values applied.
pub fn SamplerState::new(doc : SfzDocument) -> SamplerState {
  let regions = resolve_regions(doc)
  let control = extract_control_state(doc)
  let cc_values = FixedArray::make(128, 0)
  for cc, value in control.initial_cc {
    if cc >= 0 && cc <= 127 {
      cc_values[cc] = value
    }
  }
  let keyswitch_ranges : Array[(Int32, Int32)] = []
  let keyswitch_keys : Array[Int32] = []
  let mut last_keyswitch_key : Int32? = None
  for region in regions {
    let mut lo : Int32? = None
    let mut hi : Int32? = None
    match region.opcodes.get("sw_lokey") {
      Some(raw) =>
        match parse_midi_note(raw) {
          Some(v) => lo = Some(v)
          None => ()
        }
      None => ()
    }
    match region.opcodes.get("sw_hikey") {
      Some(raw) =>
        match parse_midi_note(raw) {
          Some(v) => hi = Some(v)
          None => ()
        }
      None => ()
    }
    match (lo, hi) {
      (None, None) => ()
      _ => {
        let range_lo = lo.unwrap_or(0)
        let range_hi = hi.unwrap_or(127)
        keyswitch_ranges.push((range_lo, range_hi))
      }
    }
    let switch_names = ["sw_default", "sw_last", "sw_down", "sw_up"]
    for name in switch_names {
      match region.opcodes.get(name) {
        Some(raw) =>
          match parse_midi_note(raw) {
            Some(v) => {
              if !keyswitch_keys.contains(v) {
                keyswitch_keys.push(v)
              }
              if name == "sw_default" {
                match last_keyswitch_key {
                  None => last_keyswitch_key = Some(v)
                  Some(_) => ()
                }
              }
            }
            None => ()
          }
        None => ()
      }
    }
  }
  let seq_counters = FixedArray::make(regions.length(), 1)
  {
    regions,
    cc_values,
    pitch_bend: 0,
    chanaft: 0,
    poly_aftertouch: Map([]),
    held_keys: Map([]),
    held_performance_count: 0,
    last_keyswitch_key,
    keyswitch_ranges,
    keyswitch_keys,
    seq_counters,
    active_voices: [],
  }
}

///|
fn SamplerState::in_keyswitch_range(self : SamplerState, key : Int32) -> Bool {
  for range in self.keyswitch_ranges {
    if key >= range.0 && key <= range.1 {
      return true
    }
  }
  false
}

///|
fn SamplerState::is_keyswitch_key(self : SamplerState, key : Int32) -> Bool {
  self.keyswitch_keys.contains(key) || self.in_keyswitch_range(key)
}

///|
fn SamplerState::region_condition_matches(
  self : SamplerState,
  region : ResolvedRegion,
  key : Int32,
  velocity : Int32,
  rand : Double,
) -> Bool {
  if key < region.lokey || key > region.hikey {
    return false
  }
  if velocity < region.lovel || velocity > region.hivel {
    return false
  }
  match region.opcodes.get("sw_last") {
    Some(raw) =>
      match parse_midi_note(raw) {
        Some(v) => if self.last_keyswitch_key != Some(v) { return false }
        None => ()
      }
    None => ()
  }
  match region.opcodes.get("sw_down") {
    Some(raw) =>
      match parse_midi_note(raw) {
        Some(v) => if !self.held_keys.contains(v) { return false }
        None => ()
      }
    None => ()
  }
  match region.opcodes.get("sw_up") {
    Some(raw) =>
      match parse_midi_note(raw) {
        Some(v) => if self.held_keys.contains(v) { return false }
        None => ()
      }
    None => ()
  }
  for name, raw in region.opcodes {
    match parse_cc_opcode(name) {
      Some((is_lo, cc)) =>
        if cc >= 0 && cc <= 127 {
          match parse_uint(raw) {
            Some(v) =>
              if is_lo {
                if self.cc_values[cc] < v {
                  return false
                }
              } else if self.cc_values[cc] > v {
                return false
              }
            None => ()
          }
        }
      None => ()
    }
  }
  let lobend = opcode_int_value(region.opcodes, "lobend", -8192)
  let hibend = opcode_int_value(region.opcodes, "hibend", 8191)
  if self.pitch_bend < lobend || self.pitch_bend > hibend {
    return false
  }
  let lochanaft = opcode_int_value(region.opcodes, "lochanaft", 0)
  let hichanaft = opcode_int_value(region.opcodes, "hichanaft", 127)
  if self.chanaft < lochanaft || self.chanaft > hichanaft {
    return false
  }
  let lopolyaft = opcode_int_value(region.opcodes, "lopolyaft", 0)
  let hipolyaft = opcode_int_value(region.opcodes, "hipolyaft", 127)
  let polyaft = self.poly_aftertouch.get(key).unwrap_or(0)
  if polyaft < lopolyaft || polyaft > hipolyaft {
    return false
  }
  let lorand = opcode_float_value(region.opcodes, "lorand", 0.0)
  let hirand = opcode_float_value(region.opcodes, "hirand", 1.0)
  if rand < lorand {
    return false
  }
  if hirand == 1.0 {
    if rand > hirand {
      return false
    }
  } else if rand >= hirand {
    return false
  }
  true
}

///|
fn SamplerState::seq_step_matches(
  self : SamplerState,
  region_index : Int32,
  region : ResolvedRegion,
) -> Bool {
  let length = opcode_int_value(region.opcodes, "seq_length", 1)
  let position = opcode_int_value(region.opcodes, "seq_position", 1)
  let current = self.seq_counters[region_index]
  let matched = current == position
  let effective_length = if length > 0 { length } else { 1 }
  self.seq_counters[region_index] = current % effective_length + 1
  matched
}

///|
fn region_off_mode(region : ResolvedRegion) -> String {
  match region.opcodes.get("off_mode") {
    Some(raw) => raw.to_lower()
    None => "fast"
  }
}

///|
fn SamplerState::clear_voices_for_key(self : SamplerState, key : Int32) -> Unit {
  let kept : Array[(Int32, Int32?, Int32?, String)] = []
  for voice in self.active_voices {
    if voice.0 != key {
      kept.push(voice)
    }
  }
  self.active_voices.clear()
  for voice in kept {
    self.active_voices.push(voice)
  }
}

///|
fn SamplerState::register_triggered(
  self : SamplerState,
  triggered : Array[ResolvedRegion],
  key : Int32,
  choked_groups : Array[Int32],
  choked_off_modes : Array[(Int32, String)],
) -> Unit {
  let new_groups : Array[Int32] = []
  for region in triggered {
    let raw_group = opcode_int_value(region.opcodes, "group", 0)
    if raw_group > 0 && !new_groups.contains(raw_group) {
      new_groups.push(raw_group)
    }
  }
  let kept : Array[(Int32, Int32?, Int32?, String)] = []
  for voice in self.active_voices {
    let matched = match voice.2 {
      Some(ob) => new_groups.contains(ob)
      None => false
    }
    if matched {
      match voice.1 {
        Some(vg) => {
          if !choked_groups.contains(vg) {
            choked_groups.push(vg)
          }
          let pair = (vg, voice.3)
          if !choked_off_modes.contains(pair) {
            choked_off_modes.push(pair)
          }
        }
        None => ()
      }
    } else {
      kept.push(voice)
    }
  }
  self.active_voices.clear()
  for voice in kept {
    self.active_voices.push(voice)
  }
  for region in triggered {
    let raw_group = opcode_int_value(region.opcodes, "group", 0)
    let group = if raw_group > 0 { Some(raw_group) } else { None }
    let raw_off_by = opcode_int_value(region.opcodes, "off_by", 0)
    let off_by = if raw_off_by > 0 { Some(raw_off_by) } else { None }
    self.active_voices.push((key, group, off_by, region_off_mode(region)))
  }
  choked_groups.sort()
  choked_off_modes.sort_by(fn(a, b) {
    let by_group = if a.0 < b.0 { -1 } else if a.0 > b.0 { 1 } else { 0 }
    if by_group != 0 {
      by_group
    } else {
      a.1.lexical_compare(b.1)
    }
  })
}

///|
/// Process a single MIDI event and return triggered regions and choked groups.
pub fn SamplerState::process(
  self : SamplerState,
  event : MidiEvent,
) -> EngineStepResult {
  let triggered : Array[ResolvedRegion] = []
  let choked_groups : Array[Int32] = []
  let choked_off_modes : Array[(Int32, String)] = []
  match event {
    ControlChange(cc~, value~) =>
      if cc >= 0 && cc <= 127 {
        self.cc_values[cc] = value
      }
    PitchBend(value~) => self.pitch_bend = value
    ChannelAftertouch(value~) => self.chanaft = value
    PolyAftertouch(key~, value~) => self.poly_aftertouch[key] = value
    NoteOn(key~, velocity~, rand~) => {
      if velocity <= 0 {
        return self.process(NoteOff(key~, velocity=0, rand~))
      }
      let is_keyswitch = self.is_keyswitch_key(key)
      let prior_held = self.held_performance_count
      if !self.held_keys.contains(key) {
        self.held_keys[key] = true
        if !is_keyswitch {
          self.held_performance_count = self.held_performance_count + 1
        }
      }
      if is_keyswitch {
        if self.in_keyswitch_range(key) {
          self.last_keyswitch_key = Some(key)
        }
      } else {
        for idx, region in self.regions {
          let trigger_allows = match region.trigger {
            "attack" => true
            "first" => prior_held == 0
            "legato" => prior_held > 0
            _ => false
          }
          if trigger_allows &&
            self.region_condition_matches(region, key, velocity, rand) &&
            self.seq_step_matches(idx, region) {
            triggered.push(region)
          }
        }
        self.register_triggered(triggered, key, choked_groups, choked_off_modes)
      }
    }
    NoteOff(key~, velocity~, rand~) => {
      let is_keyswitch = self.is_keyswitch_key(key)
      if self.held_keys.contains(key) {
        self.held_keys.remove(key)
        if !is_keyswitch {
          self.held_performance_count = self.held_performance_count - 1
        }
      }
      self.clear_voices_for_key(key)
      if !is_keyswitch {
        for idx, region in self.regions {
          if (region.trigger == "release" || region.trigger == "release_key") &&
            self.region_condition_matches(region, key, velocity, rand) &&
            self.seq_step_matches(idx, region) {
            triggered.push(region)
          }
        }
        self.register_triggered(triggered, key, choked_groups, choked_off_modes)
      }
    }
  }
  { triggered, choked_groups, choked_off_modes, }
}

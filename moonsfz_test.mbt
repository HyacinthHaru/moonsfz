///|
test "parse comments, directives, headers, and space-containing sample paths" {
  let src =
    #|// leading line comment
    #|#define $VEL_SPLIT 79
    #|#include "mappings/pedal.sfz"
    #|/* block
    #|   comment */
    #|<control> default_path=audio/
    #|<region> sample=acoustic grand C4.wav lokey=c3 hikey=c5
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.defines.get("$VEL_SPLIT"), Some("79"))
  assert_eq(doc.includes, ["mappings/pedal.sfz"])
  assert_eq(doc.sections.length(), 2)
  assert_eq(doc.sections[0].kind, @moonsfz.Control)
  assert_eq(doc.sections[1].kind, @moonsfz.Region)
  assert_eq(doc.sections[1].opcodes[0].name, "sample")
  assert_eq(doc.sections[1].opcodes[0].raw_value, "acoustic grand C4.wav")
  assert_eq(doc.sections[1].opcodes[1].name, "lokey")
  assert_eq(doc.sections[1].opcodes[1].raw_value, "c3")
}

///|
test "expand #define macros in opcode names, values, and sequential redefinitions" {
  let src =
    #|#define $CC_PEDAL 64
    #|#define $ROOT c4
    #|<region> locc$CC_PEDAL=64 pitch_keycenter=$ROOT sample=p1.wav
    #|#define $ROOT c5
    #|<region> pitch_keycenter=$ROOT sample=p2.wav
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(doc.sections.length(), 2)
  assert_eq(doc.sections[0].opcodes[0].name, "locc64")
  assert_eq(doc.sections[0].opcodes[0].raw_value, "64")
  assert_eq(doc.sections[0].opcodes[1].raw_value, "c4")
  assert_eq(doc.sections[1].opcodes[0].raw_value, "c5")
}

///|
test "parse_midi_note handles numbers and IPN pitch names" {
  assert_eq(@moonsfz.parse_midi_note("60"), Some(60))
  assert_eq(@moonsfz.parse_midi_note("0"), Some(0))
  assert_eq(@moonsfz.parse_midi_note("127"), Some(127))
  assert_eq(@moonsfz.parse_midi_note("c4"), Some(60))
  assert_eq(@moonsfz.parse_midi_note("C#4"), Some(61))
  assert_eq(@moonsfz.parse_midi_note("bb2"), Some(46))
  assert_eq(@moonsfz.parse_midi_note("c-1"), Some(0))
  assert_eq(@moonsfz.parse_midi_note("g9"), Some(127))
  assert_eq(@moonsfz.parse_midi_note("invalid"), None)
  assert_eq(@moonsfz.format_midi_note(0), Some("C-1"))
  assert_eq(@moonsfz.format_midi_note(60), Some("C4"))
  assert_eq(@moonsfz.format_midi_note(61), Some("C#4"))
  assert_eq(@moonsfz.format_midi_note(127), Some("G9"))
  assert_eq(@moonsfz.format_midi_note(-1), None)
  assert_eq(@moonsfz.format_midi_note(128), None)
}

///|
test "validate_sfz catches orphan, duplicate, out-of-range, and inverted ranges" {
  let src =
    #|volume=-6
    #|<region>
    #|lokey=80 hikey=60
    #|lovel=10 hivel=200
    #|hikey=60
  let doc = @moonsfz.parse_sfz(src)
  let diags = @moonsfz.validate_sfz(doc)
  let codes = diags.map(fn(d) { d.code })
  assert_true(codes.contains("E001"))
  assert_true(codes.contains("W001"))
  assert_true(codes.contains("E002"))
  assert_true(codes.contains("E003"))
  assert_true(codes.contains("W002"))
}

///|
test "match_regions cascades control, global, group, and region opcodes" {
  let src =
    #|<control>
    #|default_path=piano/
    #|<global>
    #|lokey=48 hikey=72
    #|<group>
    #|lovel=1 hivel=64
    #|<region>
    #|sample=soft_c4.wav pitch_keycenter=c4
    #|<group>
    #|lovel=65 hivel=127
    #|<region>
    #|sample=hard_c4.wav pitch_keycenter=c4
  let doc = @moonsfz.parse_sfz(src)
  let soft = @moonsfz.match_regions(doc, { key: 60, velocity: 40, })
  assert_eq(soft.length(), 1)
  assert_eq(soft[0].sample, "piano/soft_c4.wav")
  assert_eq(soft[0].pitch_keycenter, 60)
  let loud = @moonsfz.match_regions(doc, { key: 60, velocity: 100, })
  assert_eq(loud.length(), 1)
  assert_eq(loud[0].sample, "piano/hard_c4.wav")
  let miss = @moonsfz.match_regions(doc, { key: 36, velocity: 100, })
  assert_eq(miss.length(), 0)
}

///|
test "normalize_sample_path normalizes backslashes and preserves built-in oscillators" {
  assert_eq(
    @moonsfz.normalize_sample_path("samples\\piano", "keys\\c4.wav"),
    "samples/piano/keys/c4.wav",
  )
  assert_eq(
    @moonsfz.normalize_sample_path("samples\\\\piano\\", "c4.wav"),
    "samples/piano/c4.wav",
  )
  assert_eq(@moonsfz.normalize_sample_path("samples/piano/", "*sine"), "*sine")
}

///|
test "validate_sfz checks envelope, filter, pan, and volume numeric bounds" {
  let valid_doc = @moonsfz.parse_sfz(
    "<region> sample=*sine volume=-6.5 pan=25 ampeg_release=0.45 cutoff=1200.5",
  )
  assert_eq(@moonsfz.validate_sfz(valid_doc).length(), 0)
  let bad_doc = @moonsfz.parse_sfz(
    "<region> sample=*sine volume=18.0 pan=-150 ampeg_sustain=abc",
  )
  let diags = @moonsfz.validate_sfz(bad_doc)
  assert_eq(diags.length(), 3)
  assert_true(diags.iter().all(fn(d) { d.code == "E008" }))
}

///|
test "validate_sfz checks loop_mode, trigger, and off_mode enum literals" {
  let ok_doc = @moonsfz.parse_sfz(
    "<region> sample=snare.wav loop_mode=one_shot trigger=attack off_mode=fast",
  )
  assert_eq(@moonsfz.validate_sfz(ok_doc).length(), 0)
  let bad_doc = @moonsfz.parse_sfz(
    "<region> sample=snare.wav loop_mode=oneshot trigger=note_off",
  )
  let diags = @moonsfz.validate_sfz(bad_doc)
  assert_eq(diags.length(), 2)
  assert_true(diags.iter().all(fn(d) { d.code == "E009" }))
}

///|
test "resolve_regions flattens master hierarchy and excludes release triggers from attack query" {
  let src =
    #|<global> volume=-3.5 loop_mode=loop_sustain
    #|<master> transpose=-12
    #|<group> pan=15
    #|<region> key=c4 sample=attack.wav
    #|<region> key=c4 trigger=release sample=key_off.wav
  let doc = @moonsfz.parse_sfz(src)
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions.length(), 2)
  assert_eq(regions[0].volume, -3.5)
  assert_eq(regions[0].transpose, -12)
  assert_eq(regions[0].pan, 15.0)
  assert_eq(regions[0].loop_mode, "loop_sustain")
  assert_eq(regions[1].trigger, "release")
  let hits = @moonsfz.match_regions(doc, { key: 60, velocity: 80, })
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].sample, "attack.wav")
}

///|
test "format_sfz produces deterministic lossless round-trip output" {
  let src =
    #|<CONTROL> default_path=samples/piano/
    #|<Region> sample=grand soft C4.wav lokey=c3 hikey=c5
  let doc1 = @moonsfz.parse_sfz(src)
  let formatted = @moonsfz.format_sfz(doc1)
  let doc2 = @moonsfz.parse_sfz(formatted)
  assert_eq(@moonsfz.resolve_regions(doc1), @moonsfz.resolve_regions(doc2))
}

///|
test "validate_sfz checks loccN and hiccN controller index, bounds, and inversion" {
  let ok_doc = @moonsfz.parse_sfz(
    "<region> sample=pedal.wav locc64=64 hicc64=127",
  )
  assert_eq(@moonsfz.validate_sfz(ok_doc).length(), 0)
  let bad_doc = @moonsfz.parse_sfz(
    "<region> sample=pedal.wav locc200=10 locc64=100 hicc64=20",
  )
  let codes = @moonsfz.validate_sfz(bad_doc).map(fn(d) { d.code })
  assert_true(codes.contains("E010"))
  assert_true(codes.contains("E003"))
}

///|
test "parse_sfz_with_includes expands a single include into the document" {
  let main_src =
    #|#include "common/vel.sfzh"
    #|<region> sample=after.wav
  let inc_src =
    #|<region> sample=included.wav
  let files : Map[String, String] = {
    "main.sfz": main_src,
    "common/vel.sfzh": inc_src,
  }
  let doc = @moonsfz.parse_sfz_with_includes("main.sfz", files)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.includes, ["common/vel.sfzh"])
  assert_eq(doc.sections.length(), 2)
  assert_eq(doc.sections[0].kind, @moonsfz.Region)
  assert_eq(doc.sections[0].opcodes[0].raw_value, "included.wav")
  assert_eq(doc.sections[1].kind, @moonsfz.Region)
  assert_eq(doc.sections[1].opcodes[0].raw_value, "after.wav")
}

///|
test "parse_sfz_with_includes resolves nested paths and parent segments" {
  let main_src =
    #|#include "..\..\shared\vel.sfzh"
    #|<region> sample=piano.wav
  let vel_src =
    #|#define $ROOT c4
    #|#include "../lib/notes.sfzh"
  let notes_src =
    #|<group> pitch_keycenter=$ROOT
  let files : Map[String, String] = {
    "instruments/sub/piano.sfz": main_src,
    "shared/vel.sfzh": vel_src,
    "lib/notes.sfzh": notes_src,
  }
  let doc = @moonsfz.parse_sfz_with_includes("instruments/sub/piano.sfz", files)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.includes, ["shared/vel.sfzh", "lib/notes.sfzh"])
  assert_eq(doc.sections.length(), 2)
  assert_eq(doc.sections[0].kind, @moonsfz.Group)
  assert_eq(doc.sections[0].opcodes[0].raw_value, "c4")
  assert_eq(doc.sections[1].opcodes[0].raw_value, "piano.wav")
}

///|
test "parse_sfz_with_includes keeps #define state across include boundaries" {
  let main_src =
    #|#include "defs.sfzh"
    #|<region> pitch_keycenter=$ROOT lokey=$LO sample=grand.wav
  let defs_src =
    #|#define $ROOT c4
    #|#define $LO c2
  let files : Map[String, String] = {
    "main.sfz": main_src,
    "defs.sfzh": defs_src,
  }
  let doc = @moonsfz.parse_sfz_with_includes("main.sfz", files)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.defines.get("$ROOT"), Some("c4"))
  assert_eq(doc.defines.get("$LO"), Some("c2"))
  assert_eq(doc.sections.length(), 1)
  assert_eq(doc.sections[0].opcodes[0].name, "pitch_keycenter")
  assert_eq(doc.sections[0].opcodes[0].raw_value, "c4")
  assert_eq(doc.sections[0].opcodes[1].raw_value, "c2")
}

///|
test "parse_sfz_with_includes reports E011 for a missing include" {
  let main_src =
    #|#include "missing.sfzh"
    #|<region> sample=kept.wav
  let files : Map[String, String] = { "main.sfz": main_src }
  let doc = @moonsfz.parse_sfz_with_includes("main.sfz", files)
  assert_eq(doc.diagnostics.length(), 1)
  assert_eq(doc.diagnostics[0].code, "E011")
  assert_eq(doc.diagnostics[0].severity, @moonsfz.Error)
  assert_eq(doc.includes.length(), 0)
  assert_eq(doc.sections.length(), 1)
  assert_eq(doc.sections[0].opcodes[0].raw_value, "kept.wav")
}

///|
test "parse_sfz_with_includes reports E011 for a missing entry file" {
  let files : Map[String, String] = Map([])
  let doc = @moonsfz.parse_sfz_with_includes("absent.sfz", files)
  assert_eq(doc.diagnostics.length(), 1)
  assert_eq(doc.diagnostics[0].code, "E011")
  assert_eq(doc.diagnostics[0].severity, @moonsfz.Error)
  assert_eq(doc.includes.length(), 0)
  assert_eq(doc.sections.length(), 0)
}

///|
test "parse_sfz_with_includes detects direct circular includes" {
  let loop_src =
    #|#include "loop.sfz"
    #|<region> sample=once.wav
  let files : Map[String, String] = { "loop.sfz": loop_src }
  let doc = @moonsfz.parse_sfz_with_includes("loop.sfz", files)
  assert_eq(doc.diagnostics.length(), 1)
  assert_eq(doc.diagnostics[0].code, "E012")
  assert_eq(doc.includes.length(), 0)
  assert_eq(doc.sections.length(), 1)
  assert_eq(doc.sections[0].opcodes[0].raw_value, "once.wav")
}

///|
test "parse_sfz_with_includes detects indirect circular includes" {
  let a_src =
    #|#include "b.sfz"
    #|<region> sample=a.wav
  let b_src =
    #|#include "a.sfz"
    #|<group> volume=-1
  let files : Map[String, String] = { "a.sfz": a_src, "b.sfz": b_src }
  let doc = @moonsfz.parse_sfz_with_includes("a.sfz", files)
  assert_eq(doc.diagnostics.length(), 1)
  assert_eq(doc.diagnostics[0].code, "E012")
  assert_eq(doc.includes, ["b.sfz"])
  assert_eq(doc.sections.length(), 2)
  assert_eq(doc.sections[0].kind, @moonsfz.Group)
  assert_eq(doc.sections[1].opcodes[0].raw_value, "a.wav")
}

///|
test "control octave_offset shifts key-derived pitch boundaries" {
  let src =
    #|<control>
    #|octave_offset=1
    #|<region>
    #|key=c3 sample=shifted.wav
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions.length(), 1)
  assert_eq(regions[0].lokey, 60)
  assert_eq(regions[0].hikey, 60)
  assert_eq(regions[0].pitch_keycenter, 60)
}

///|
test "control note_offset shifts explicit key ranges and keycenter" {
  let src =
    #|<control>
    #|note_offset=-2
    #|<region>
    #|lokey=c3 hikey=c4 pitch_keycenter=c4 sample=detuned.wav
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions.length(), 1)
  assert_eq(regions[0].lokey, 46)
  assert_eq(regions[0].hikey, 58)
  assert_eq(regions[0].pitch_keycenter, 58)
}

///|
test "multiple control sections override offsets for subsequent regions" {
  let src =
    #|<control>
    #|octave_offset=1
    #|<region>
    #|key=c3 sample=first.wav
    #|<control>
    #|octave_offset=-1
    #|note_offset=2
    #|<region>
    #|key=c3 sample=second.wav
  let doc = @moonsfz.parse_sfz(src)
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions.length(), 2)
  assert_eq(regions[0].lokey, 60)
  assert_eq(regions[0].pitch_keycenter, 60)
  assert_eq(regions[1].lokey, 38)
  assert_eq(regions[1].hikey, 38)
  assert_eq(regions[1].pitch_keycenter, 38)
}

///|
test "extract_control_state collects default path, offsets, and initial CCs" {
  let src =
    #|<control>
    #|default_path=samples/
    #|octave_offset=1
    #|note_offset=-3
    #|set_cc64=127
    #|set_hdcc1=0.5
    #|<control>
    #|default_path=other/
    #|set_cc64=64
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  let state = @moonsfz.extract_control_state(doc)
  assert_eq(state.default_path, "other/")
  assert_eq(state.octave_offset, 1)
  assert_eq(state.note_offset, -3)
  assert_eq(state.initial_cc.get(64), Some(64))
  assert_eq(state.initial_cc.get(1), Some(63))
}

///|
test "validate_sfz reports invalid control offsets and set_cc opcodes" {
  let src =
    #|<control>
    #|octave_offset=99
    #|note_offset=-200
    #|set_cc64=200
    #|set_cc999=10
  let doc = @moonsfz.parse_sfz(src)
  let diags = @moonsfz.validate_sfz(doc)
  assert_eq(diags.length(), 4)
  let mut e002 = 0
  let mut e010 = 0
  for d in diags {
    if d.code == "E002" {
      e002 = e002 + 1
    } else if d.code == "E010" {
      e010 = e010 + 1
    }
  }
  assert_eq(e002, 3)
  assert_eq(e010, 1)
}

///|
test "control offsets clamp shifted pitch fields to MIDI bounds" {
  let src =
    #|<control>
    #|note_offset=-60
    #|<region>
    #|key=c4 sample=low.wav
    #|<control>
    #|note_offset=100
    #|<region>
    #|key=c7 sample=high.wav
  let doc = @moonsfz.parse_sfz(src)
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions.length(), 2)
  assert_eq(regions[0].lokey, 0)
  assert_eq(regions[0].hikey, 0)
  assert_eq(regions[0].pitch_keycenter, 0)
  assert_eq(regions[1].lokey, 127)
  assert_eq(regions[1].hikey, 127)
  assert_eq(regions[1].pitch_keycenter, 127)
}

///|
test "normalize_opcode_name maps locc64 to loccN" {
  let normalized = @moonsfz.normalize_opcode_name("locc64")
  assert_eq(normalized.pattern, "loccN")
  assert_eq(normalized.numbers, [("N", 64)])
}

///|
test "normalize_opcode_name maps eq3_freq to eqN_freq" {
  let normalized = @moonsfz.normalize_opcode_name("eq3_freq")
  assert_eq(normalized.pattern, "eqN_freq")
  assert_eq(normalized.numbers, [("N", 3)])
}

///|
test "normalize_opcode_name maps eq1_gain_oncc20 to eqN_gain_onccX" {
  let normalized = @moonsfz.normalize_opcode_name("eq1_gain_oncc20")
  assert_eq(normalized.pattern, "eqN_gain_onccX")
  assert_eq(normalized.numbers, [("N", 1), ("X", 20)])
}

///|
test "normalize_opcode_name preserves fixed vel2 token" {
  let normalized = @moonsfz.normalize_opcode_name("ampeg_vel2attack")
  assert_eq(normalized.pattern, "ampeg_vel2attack")
  assert_eq(normalized.numbers.length(), 0)
}

///|
test "normalize_opcode_name maps cutoff2_oncc74 to cutoff2_onccN" {
  let normalized = @moonsfz.normalize_opcode_name("cutoff2_oncc74")
  assert_eq(normalized.pattern, "cutoff2_onccN")
  assert_eq(normalized.numbers, [("N", 74)])
}

///|
test "normalize_opcode_name maps volume_curvecc11 to volume_curveccN" {
  let normalized = @moonsfz.normalize_opcode_name("volume_curvecc11")
  assert_eq(normalized.pattern, "volume_curveccN")
  assert_eq(normalized.numbers, [("N", 11)])
}

///|
test "normalize_opcode_name maps lfo01_freq to lfoN_freq" {
  let normalized = @moonsfz.normalize_opcode_name("lfo01_freq")
  assert_eq(normalized.pattern, "lfoN_freq")
  assert_eq(normalized.numbers, [("N", 1)])
}

///|
test "normalize_opcode_name maps eg01_time1 to egN_timeX" {
  let normalized = @moonsfz.normalize_opcode_name("eg01_time1")
  assert_eq(normalized.pattern, "egN_timeX")
  assert_eq(normalized.numbers, [("N", 1), ("X", 1)])
}

///|
test "normalize_opcode_name handles var special opcode patterns" {
  let var_lokey = @moonsfz.normalize_opcode_name("var01_lokey")
  assert_eq(var_lokey.pattern, "varNN_*")
  assert_eq(var_lokey.numbers, [("N", 1)])
  let var_oncc = @moonsfz.normalize_opcode_name("var01_oncc7")
  assert_eq(var_oncc.pattern, "varNN_onccX")
  assert_eq(var_oncc.numbers, [("N", 1), ("X", 7)])
  let var_curvecc = @moonsfz.normalize_opcode_name("var01_curvecc3")
  assert_eq(var_curvecc.pattern, "varNN_curveccX")
  assert_eq(var_curvecc.numbers, [("N", 1), ("X", 3)])
  let var_mod = @moonsfz.normalize_opcode_name("var01_mod")
  assert_eq(var_mod.pattern, "varNN_mod")
  assert_eq(var_mod.numbers, [("N", 1)])
}

///|
test "normalize_opcode_name handles hint and _mod suffix patterns" {
  let hint = @moonsfz.normalize_opcode_name("hint_ram_based")
  assert_eq(hint.pattern, "hint_*")
  assert_eq(hint.numbers.length(), 0)
  let mod = @moonsfz.normalize_opcode_name("cutoff_mod")
  assert_eq(mod.pattern, "*_mod")
  assert_eq(mod.numbers.length(), 0)
}

///|
test "normalize_opcode_name preserves all fixed-number tokens" {
  let cutoff2 = @moonsfz.normalize_opcode_name("cutoff2")
  assert_eq(cutoff2.pattern, "cutoff2")
  let resonance2 = @moonsfz.normalize_opcode_name("resonance2_oncc5")
  assert_eq(resonance2.pattern, "resonance2_onccN")
  assert_eq(resonance2.numbers, [("N", 5)])
  let wave2 = @moonsfz.normalize_opcode_name("wave2")
  assert_eq(wave2.pattern, "wave2")
}

///|
test "normalize_opcode_name maps multiple placeholders and lowercases input" {
  let normalized = @moonsfz.normalize_opcode_name("LFO01_FREQ_LFO2_ONCC3")
  assert_eq(normalized.pattern, "lfoN_freq_lfoX_onccY")
  assert_eq(normalized.numbers, [("N", 1), ("X", 2), ("Y", 3)])
}

///|
test "count_standard_opcodes matches sfz v1 and v2 table counts" {
  assert_eq(@moonsfz.count_standard_opcodes(@moonsfz.V1), 192)
  assert_eq(@moonsfz.count_standard_opcodes(@moonsfz.V2), 205)
  assert_eq(
    @moonsfz.count_standard_opcodes(@moonsfz.V1) +
    @moonsfz.count_standard_opcodes(@moonsfz.V2),
    397,
  )
  assert_eq(@moonsfz.count_standard_opcodes(@moonsfz.Sfizz), 1)
  assert_eq(@moonsfz.count_standard_opcodes(@moonsfz.LinuxSampler), 1)
  assert_eq(@moonsfz.count_standard_opcodes(@moonsfz.CakewalkV2), 0)
}

///|
test "header_spec_version maps section headers to spec versions" {
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Region), Some(@moonsfz.V1))
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Group), Some(@moonsfz.V1))
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Control), Some(@moonsfz.V2))
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Global), Some(@moonsfz.V2))
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Curve), Some(@moonsfz.V2))
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Effect), Some(@moonsfz.V2))
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Master), Some(@moonsfz.Aria))
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Midi), Some(@moonsfz.Aria))
  assert_eq(
    @moonsfz.header_spec_version(@moonsfz.Sample),
    Some(@moonsfz.Cakewalk),
  )
  assert_eq(@moonsfz.header_spec_version(@moonsfz.Custom("custom")), None)
}

///|
test "lookup_opcode_spec resolves v1 opcode specs and options" {
  match @moonsfz.lookup_opcode_spec("ampeg_release") {
    Some(spec) => {
      assert_eq(spec.pattern, "ampeg_release")
      assert_eq(spec.version, @moonsfz.V1)
      assert_eq(spec.value_type, @moonsfz.Float)
      assert_eq(spec.min_val, Some(0.0))
      assert_eq(spec.max_val, Some(100.0))
      assert_eq(spec.options.length(), 0)
    }
    None => fail("ampeg_release spec not found")
  }
  match @moonsfz.lookup_opcode_spec("volume") {
    Some(spec) => {
      assert_eq(spec.min_val, Some(-144.0))
      assert_eq(spec.max_val, Some(6.0))
    }
    None => fail("volume spec not found")
  }
  match @moonsfz.lookup_opcode_spec("loop_mode") {
    Some(spec) => {
      assert_eq(spec.value_type, @moonsfz.Text)
      assert_eq(spec.options, [
        "no_loop", "one_shot", "loop_continuous", "loop_sustain",
      ])
    }
    None => fail("loop_mode spec not found")
  }
  match @moonsfz.lookup_opcode_spec("trigger") {
    Some(spec) =>
      assert_eq(spec.options, [
        "attack", "release", "first", "legato", "release_key",
      ])
    None => fail("trigger spec not found")
  }
  match @moonsfz.lookup_opcode_spec("offset") {
    Some(spec) => {
      assert_eq(spec.value_type, @moonsfz.Integer)
      assert_eq(spec.min_val, Some(0.0))
      assert_eq(spec.max_val, Some(4294967296.0))
    }
    None => fail("offset spec not found")
  }
}

///|
test "lookup_opcode_spec resolves v2 and numbered modulation specs" {
  match @moonsfz.lookup_opcode_spec("sw_default") {
    Some(spec) => {
      assert_eq(spec.version, @moonsfz.V2)
      assert_eq(spec.value_type, @moonsfz.Integer)
      assert_eq(spec.min_val, Some(0.0))
      assert_eq(spec.max_val, Some(127.0))
    }
    None => fail("sw_default spec not found")
  }
  match @moonsfz.lookup_opcode_spec("cutoff2") {
    Some(spec) => {
      assert_eq(spec.version, @moonsfz.V2)
      assert_eq(spec.value_type, @moonsfz.Float)
      assert_eq(spec.min_val, Some(0.0))
      assert_eq(spec.max_val, None)
    }
    None => fail("cutoff2 spec not found")
  }
  match @moonsfz.lookup_opcode_spec("ampeg_attack_oncc1") {
    Some(spec) => {
      assert_eq(spec.pattern, "ampeg_attack_onccN")
      assert_eq(spec.version, @moonsfz.V2)
      assert_eq(spec.min_val, Some(-100.0))
      assert_eq(spec.max_val, Some(100.0))
    }
    None => fail("ampeg_attack_onccN spec not found")
  }
  match @moonsfz.lookup_opcode_spec("lfo01_freq") {
    Some(spec) => {
      assert_eq(spec.pattern, "lfoN_freq")
      assert_eq(spec.version, @moonsfz.V2)
      assert_eq(spec.value_type, @moonsfz.Float)
      assert_eq(spec.min_val, None)
      assert_eq(spec.max_val, None)
    }
    None => fail("lfoN_freq spec not found")
  }
  match @moonsfz.lookup_opcode_spec("eq3_gain_oncc20") {
    Some(spec) => {
      assert_eq(spec.pattern, "eqN_gain_onccX")
      assert_eq(spec.version, @moonsfz.V2)
      assert_eq(spec.min_val, Some(-96.0))
      assert_eq(spec.max_val, Some(24.0))
    }
    None => fail("eqN_gain_onccX spec not found")
  }
  match @moonsfz.lookup_opcode_spec("ampeg_attackcc1") {
    Some(spec) => {
      assert_eq(spec.pattern, "ampeg_attackccN")
      assert_eq(spec.version, @moonsfz.V1)
      assert_eq(spec.min_val, Some(-100.0))
      assert_eq(spec.max_val, Some(100.0))
    }
    None => fail("ampeg_attackccN spec not found")
  }
}

///|
test "lookup_opcode_spec marks note-name accepting opcodes" {
  for
    name in [
      "key", "lokey", "hikey", "pitch_keycenter", "amp_keycenter", "fil_keycenter",
      "fil2_keycenter", "pan_keycenter", "sw_last", "sw_down", "sw_up", "sw_previous",
      "sw_default", "xfin_lokey", "xfout_hikey",
    ] {
    match @moonsfz.lookup_opcode_spec(name) {
      Some(spec) => assert_true(spec.accepts_note_name)
      None => fail("missing note-name spec: \{name}")
    }
  }
  for name in ["volume", "loop_mode", "cutoff", "trigger"] {
    match @moonsfz.lookup_opcode_spec(name) {
      Some(spec) => assert_true(!spec.accepts_note_name)
      None => fail("missing non-note spec: \{name}")
    }
  }
}

///|
test "lookup_opcode_spec falls back between cc alias forms" {
  match @moonsfz.lookup_opcode_spec("volume_cc1") {
    Some(spec) => {
      assert_eq(spec.pattern, "volume_onccN")
      assert_eq(spec.version, @moonsfz.V2)
      assert_eq(spec.min_val, Some(-144.0))
      assert_eq(spec.max_val, Some(48.0))
    }
    None => fail("volume_ccN alias lookup failed")
  }
  match @moonsfz.lookup_opcode_spec("ampeg_attack_cc1") {
    Some(spec) => assert_eq(spec.pattern, "ampeg_attack_onccN")
    None => fail("ampeg_attack_ccN alias lookup failed")
  }
}

///|
test "lookup_opcode_spec handles literal-digit names and unknown opcodes" {
  match @moonsfz.lookup_opcode_spec("effect1") {
    Some(spec) => {
      assert_eq(spec.pattern, "effect1")
      assert_eq(spec.version, @moonsfz.V1)
      assert_eq(spec.min_val, Some(0.0))
      assert_eq(spec.max_val, Some(100.0))
    }
    None => fail("effect1 spec not found")
  }
  match @moonsfz.lookup_opcode_spec("fil2_keycenter") {
    Some(spec) => {
      assert_eq(spec.pattern, "fil2_keycenter")
      assert_eq(spec.version, @moonsfz.V2)
      assert_true(spec.accepts_note_name)
    }
    None => fail("fil2_keycenter spec not found")
  }
  match @moonsfz.lookup_opcode_spec("md5") {
    Some(spec) => {
      assert_eq(spec.pattern, "md5")
      assert_eq(spec.value_type, @moonsfz.Text)
    }
    None => fail("md5 spec not found")
  }
  match @moonsfz.lookup_opcode_spec("not_a_real_opcode") {
    None => ()
    Some(_) => fail("unknown opcode unexpectedly resolved")
  }
}

///|
test "default_lint_options allows standards and warns on vendor extensions" {
  let opts = @moonsfz.default_lint_options()
  assert_eq(opts.max_version, None)
  assert_eq(opts.allow_vendor_extensions, false)
}

///|
test "validate_sfz_with_options enforces V1 max_version on headers and opcodes" {
  let doc = @moonsfz.parse_sfz(
    "<global> volume=-3\n<region> sample=a.wav ampeg_attack_oncc1=-10",
  )
  let opts : @moonsfz.LintOptions = {
    max_version: Some(@moonsfz.V1),
    allow_vendor_extensions: false,
  }
  let diags = @moonsfz.validate_sfz_with_options(doc, opts)
  let mut e013 = 0
  for d in diags {
    if d.code == "E013" {
      e013 = e013 + 1
    }
  }
  assert_eq(e013, 2)
}

///|
test "validate_sfz_with_options allows standard v1 documents by default" {
  let doc = @moonsfz.parse_sfz(
    "<region> sample=a.wav lokey=c3 hikey=c5 pitch_keycenter=c4 volume=-3.5 loop_mode=loop_continuous",
  )
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  assert_eq(diags.length(), 0)
}

///|
test "validate_sfz_with_options warns on vendor extension headers and opcodes" {
  let doc = @moonsfz.parse_sfz(
    "<master> volume=-3\n<region> sample=a.wav hint_ram_based=1",
  )
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  let mut w003 = 0
  for d in diags {
    if d.code == "W003" {
      w003 = w003 + 1
    }
  }
  assert_eq(w003, 2)
  let permissive : @moonsfz.LintOptions = {
    max_version: None,
    allow_vendor_extensions: true,
  }
  let permissive_diags = @moonsfz.validate_sfz_with_options(doc, permissive)
  for d in permissive_diags {
    assert_true(d.code != "W003")
  }
}

///|
test "validate_sfz_with_options reports E014 for undefined curve reference" {
  let doc = @moonsfz.parse_sfz("<region> sample=a.wav volume_curvecc1=8")
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  let mut e014 = 0
  for d in diags {
    if d.code == "E014" {
      e014 = e014 + 1
    }
  }
  assert_eq(e014, 1)
}

///|
test "validate_sfz_with_options accepts defined curve reference" {
  let doc = @moonsfz.parse_sfz(
    "<curve> curve_index=8\n<region> sample=a.wav volume_curvecc1=8",
  )
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  assert_eq(diags.length(), 0)
}

///|
test "validate_sfz_with_options reports E003 for inverted random range" {
  let doc = @moonsfz.parse_sfz("<region> sample=a.wav lorand=0.8 hirand=0.2")
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  let codes = diags.map(fn(d) { d.code })
  assert_true(codes.contains("E003"))
}

///|
test "validate_sfz_with_options catches additional inverted range pairs" {
  let doc = @moonsfz.parse_sfz(
    "<region> sample=a.wav lobend=100 hibend=-100 lochanaft=100 hichanaft=10 lopolyaft=100 hipolyaft=10 lobpm=100 hibpm=10 loop_start=10 loop_end=5 offset=10 end=5 sw_lokey=c5 sw_hikey=c3 lorand=0.8 hirand=0.2",
  )
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  let mut e003 = 0
  for d in diags {
    if d.code == "E003" {
      e003 = e003 + 1
    }
  }
  assert_eq(e003, 8)
}

///|
test "validate_sfz_with_options suggests nearest opcode for typos" {
  let doc = @moonsfz.parse_sfz("<region> sample=a.wav ampeg_relase=1")
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  let mut found = false
  for d in diags {
    if d.code == "W004" && d.message.contains("ampeg_release") {
      found = true
    }
  }
  assert_true(found)
}

///|
test "validate_sfz_with_options validates full opcode spec types and options" {
  let src =
    #|<region> sample=a.wav
    #|amp_keytrack=500
    #|sw_default=200
    #|loop_type=sideways
    #|key=invalid
  let doc = @moonsfz.parse_sfz(src)
  let diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  let mut e002 = 0
  let mut e008 = 0
  let mut e009 = 0
  for d in diags {
    if d.code == "E002" {
      e002 = e002 + 1
    } else if d.code == "E008" {
      e008 = e008 + 1
    } else if d.code == "E009" {
      e009 = e009 + 1
    }
  }
  assert_eq(e002, 2)
  assert_eq(e008, 1)
  assert_eq(e009, 1)
  let ok_doc = @moonsfz.parse_sfz(
    "<region> sample=a.wav loop_type=FORWARD sw_last=c4 sw_default=C#4",
  )
  let ok_diags = @moonsfz.validate_sfz_with_options(
    ok_doc,
    @moonsfz.default_lint_options(),
  )
  assert_eq(ok_diags.length(), 0)
}

///|
test "validate_sfz_with_options handles V2 -1 keys and strict V1 rejection" {
  let doc = @moonsfz.parse_sfz("<region> sample=a.wav lokey=-1 hikey=c4")
  let v2_diags = @moonsfz.validate_sfz_with_options(
    doc,
    @moonsfz.default_lint_options(),
  )
  assert_eq(v2_diags.length(), 0)
  let strict_v1 : @moonsfz.LintOptions = {
    max_version: Some(@moonsfz.V1),
    allow_vendor_extensions: false,
  }
  let v1_diags = @moonsfz.validate_sfz_with_options(doc, strict_v1)
  let mut e002 = 0
  for d in v1_diags {
    if d.code == "E002" {
      e002 = e002 + 1
    }
  }
  assert_eq(e002, 1)
}

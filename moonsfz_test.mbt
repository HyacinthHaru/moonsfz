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

///|
test "sampler state applies initial set_cc gates and control change updates" {
  let src =
    #|<control>
    #|set_cc64=127
    #|<region>
    #|sample=pedal_down.wav lokey=c4 hikey=c4 locc64=127
    #|<region>
    #|sample=pedal_up.wav lokey=c4 hikey=c4 hicc64=0
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let down = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(down.triggered.length(), 1)
  assert_eq(down.triggered[0].sample, "pedal_down.wav")
  assert_eq(down.choked_groups, [])
  let change = state.process(@moonsfz.ControlChange(cc=64, value=0))
  assert_eq(change.triggered.length(), 0)
  let up = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(up.triggered.length(), 1)
  assert_eq(up.triggered[0].sample, "pedal_up.wav")
}

///|
test "sampler state handles first and legato trigger modes across note holds" {
  let src =
    #|<region>
    #|trigger=first sample=first.wav lovel=1 hivel=127
    #|<region>
    #|trigger=legato sample=legato.wav lovel=1 hivel=127
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(first.triggered.map(fn(r) { r.sample }), ["first.wav"])
  let second = state.process(@moonsfz.NoteOn(key=64, velocity=100, rand=0.5))
  assert_eq(second.triggered.map(fn(r) { r.sample }), ["legato.wav"])
  assert_eq(
    state.process(@moonsfz.NoteOff(key=60, velocity=64, rand=0.5)).triggered.length(),
    0,
  )
  assert_eq(
    state.process(@moonsfz.NoteOff(key=64, velocity=64, rand=0.5)).triggered.length(),
    0,
  )
  let again = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(again.triggered.map(fn(r) { r.sample }), ["first.wav"])
}

///|
test "sampler state switches sw_last regions via keyswitch range and sw_default" {
  let src =
    #|<group>
    #|sw_lokey=c1 sw_hikey=c2 sw_default=c1
    #|<region>
    #|sw_last=c1 sample=pizz.wav lokey=c3 hikey=c5
    #|<region>
    #|sw_last=c2 sample=arco.wav lokey=c3 hikey=c5
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let initial = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(initial.triggered.map(fn(r) { r.sample }), ["pizz.wav"])
  let ks_on = state.process(@moonsfz.NoteOn(key=36, velocity=100, rand=0.5))
  assert_eq(ks_on.triggered.length(), 0)
  let switched = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(switched.triggered.map(fn(r) { r.sample }), ["arco.wav"])
  let ks_back = state.process(@moonsfz.NoteOff(key=36, velocity=64, rand=0.5))
  assert_eq(ks_back.triggered.length(), 0)
  ignore(state.process(@moonsfz.NoteOn(key=24, velocity=100, rand=0.5)))
  let back = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(back.triggered.map(fn(r) { r.sample }), ["pizz.wav"])
}

///|
test "sampler state gates sw_down and sw_up regions on held keyswitch keys" {
  let src =
    #|<region>
    #|sw_down=c1 sample=sustain.wav lokey=c3 hikey=c5
    #|<region>
    #|sw_up=c1 sample=muted.wav lokey=c3 hikey=c5
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let normal = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(normal.triggered.map(fn(r) { r.sample }), ["muted.wav"])
  let down = state.process(@moonsfz.NoteOn(key=24, velocity=100, rand=0.5))
  assert_eq(down.triggered.length(), 0)
  let sustained = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(sustained.triggered.map(fn(r) { r.sample }), ["sustain.wav"])
  ignore(state.process(@moonsfz.NoteOff(key=24, velocity=64, rand=0.5)))
  let released = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(released.triggered.map(fn(r) { r.sample }), ["muted.wav"])
}

///|
test "sampler state triggers release and release_key regions on note off" {
  let src =
    #|<region>
    #|sample=attack.wav lokey=c4 hikey=c4 lovel=1 hivel=127
    #|<region>
    #|trigger=release sample=release.wav lokey=c4 hikey=c4 lovel=1 hivel=127
    #|<region>
    #|trigger=release_key sample=release_key.wav lokey=c4 hikey=c4 lovel=1 hivel=127
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let on = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(on.triggered.map(fn(r) { r.sample }), ["attack.wav"])
  let off = state.process(@moonsfz.NoteOff(key=60, velocity=64, rand=0.5))
  let off_samples = off.triggered.map(fn(r) { r.sample })
  assert_eq(off_samples.length(), 2)
  assert_true(off_samples.contains("release.wav"))
  assert_true(off_samples.contains("release_key.wav"))
}

///|
test "sampler state excludes keyswitch keys from held note counting" {
  let src =
    #|<group>
    #|sw_lokey=c1 sw_hikey=c1 sw_default=c1
    #|<region>
    #|sw_last=c1 trigger=first sample=first.wav lokey=c3 hikey=c5
    #|<region>
    #|sw_last=c1 trigger=legato sample=legato.wav lokey=c3 hikey=c5
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let ks = state.process(@moonsfz.NoteOn(key=24, velocity=100, rand=0.5))
  assert_eq(ks.triggered.length(), 0)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(first.triggered.map(fn(r) { r.sample }), ["first.wav"])
}

///|
test "sampler state stores controller, bend, and aftertouch events without triggering" {
  let src =
    #|<region>
    #|sample=a.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let cc = state.process(@moonsfz.ControlChange(cc=1, value=64))
  assert_eq(cc.triggered.length(), 0)
  let bend = state.process(@moonsfz.PitchBend(value=2048))
  assert_eq(bend.triggered.length(), 0)
  assert_eq(state.pitch_bend, 2048)
  let chanaft = state.process(@moonsfz.ChannelAftertouch(value=32))
  assert_eq(chanaft.triggered.length(), 0)
  assert_eq(state.chanaft, 32)
  let polyaft = state.process(@moonsfz.PolyAftertouch(key=60, value=12))
  assert_eq(polyaft.triggered.length(), 0)
  assert_eq(state.poly_aftertouch.get(60), Some(12))
}

///|
test "sampler state end-to-end plays keyswitched legato with cc gate and release" {
  let src =
    #|#define $KS c1
    #|<control>
    #|default_path=samples\strings\
    #|set_cc1=64
    #|<global>
    #|sw_lokey=$KS sw_hikey=$KS sw_default=$KS
    #|<group>
    #|lokey=c3 hikey=c5 lovel=1 hivel=127 locc1=64 hicc1=64
    #|<region>
    #|trigger=first sample=lead.wav
    #|<region>
    #|trigger=legato sample=legato.wav
    #|<region>
    #|trigger=release sample=release.wav
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  let state = @moonsfz.SamplerState::new(doc)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=90, rand=0.5))
  assert_eq(first.triggered.map(fn(r) { r.sample }), [
    "samples/strings/lead.wav",
  ])
  let legato = state.process(@moonsfz.NoteOn(key=64, velocity=90, rand=0.5))
  assert_eq(legato.triggered.map(fn(r) { r.sample }), [
    "samples/strings/legato.wav",
  ])
  let release = state.process(@moonsfz.NoteOff(key=60, velocity=64, rand=0.5))
  assert_eq(release.triggered.map(fn(r) { r.sample }), [
    "samples/strings/release.wav",
  ])
  ignore(state.process(@moonsfz.ControlChange(cc=1, value=0)))
  let gated = state.process(@moonsfz.NoteOn(key=60, velocity=90, rand=0.5))
  assert_eq(gated.triggered.length(), 0)
}

///|
test "sampler state rotates round-robin seq positions over six triggers" {
  let src =
    #|<region>
    #|seq_length=3 seq_position=1 sample=rr1.wav
    #|<region>
    #|seq_length=3 seq_position=2 sample=rr2.wav
    #|<region>
    #|seq_length=3 seq_position=3 sample=rr3.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let names : Array[String] = []
  for i = 0; i < 6; i = i + 1 {
    let step = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
    assert_eq(step.triggered.length(), 1)
    names.push(step.triggered[0].sample)
  }
  assert_eq(names, [
    "rr1.wav", "rr2.wav", "rr3.wav", "rr1.wav", "rr2.wav", "rr3.wav",
  ])
}

///|
test "sampler state seq counter only advances when region conditions match" {
  let src =
    #|<region>
    #|seq_length=2 seq_position=1 lokey=c4 hikey=c4 sample=rr.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(first.triggered.length(), 1)
  let miss = state.process(@moonsfz.NoteOn(key=62, velocity=100, rand=0.5))
  assert_eq(miss.triggered.length(), 0)
  let skipped = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(skipped.triggered.length(), 0)
  let wrapped = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(wrapped.triggered.length(), 1)
}

///|
test "sampler state applies lorand and hirand random layers" {
  let src =
    #|<region>
    #|lorand=0.0 hirand=0.5 sample=low.wav
    #|<region>
    #|lorand=0.5 hirand=1.0 sample=high.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let low = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.0))
  assert_eq(low.triggered.map(fn(r) { r.sample }), ["low.wav"])
  let near_edge = state.process(
    @moonsfz.NoteOn(key=60, velocity=100, rand=0.4999),
  )
  assert_eq(near_edge.triggered.map(fn(r) { r.sample }), ["low.wav"])
  let boundary = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(boundary.triggered.map(fn(r) { r.sample }), ["high.wav"])
  let top = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=1.0))
  assert_eq(top.triggered.map(fn(r) { r.sample }), ["high.wav"])
}

///|
test "sampler state filters regions by pitch bend range" {
  let src =
    #|<region>
    #|lobend=-1000 hibend=1000 sample=center.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let center = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(center.triggered.length(), 1)
  ignore(state.process(@moonsfz.PitchBend(value=1001)))
  let high = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(high.triggered.length(), 0)
  ignore(state.process(@moonsfz.PitchBend(value=1000)))
  let edge = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(edge.triggered.length(), 1)
  ignore(state.process(@moonsfz.PitchBend(value=-1001)))
  let low = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(low.triggered.length(), 0)
}

///|
test "sampler state filters regions by channel and poly aftertouch" {
  let src =
    #|<region>
    #|lochanaft=20 hichanaft=80 sample=chan.wav
    #|<region>
    #|lopolyaft=10 hipolyaft=50 sample=poly.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let initial = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(initial.triggered.length(), 0)
  ignore(state.process(@moonsfz.ChannelAftertouch(value=50)))
  let chan = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(chan.triggered.map(fn(r) { r.sample }), ["chan.wav"])
  ignore(state.process(@moonsfz.PolyAftertouch(key=60, value=30)))
  let both = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(both.triggered.length(), 2)
  let other_key = state.process(@moonsfz.NoteOn(key=64, velocity=100, rand=0.5))
  assert_eq(other_key.triggered.length(), 1)
}

///|
test "sampler state chokes open hi-hat when closed hi-hat triggers" {
  let src =
    #|<region>
    #|lokey=42 hikey=42 group=1 off_by=2 sample=open.wav
    #|<region>
    #|lokey=46 hikey=46 group=2 sample=closed.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let open = state.process(@moonsfz.NoteOn(key=42, velocity=100, rand=0.5))
  assert_eq(open.triggered.map(fn(r) { r.sample }), ["open.wav"])
  assert_eq(open.choked_groups, [])
  let closed = state.process(@moonsfz.NoteOn(key=46, velocity=100, rand=0.5))
  assert_eq(closed.triggered.map(fn(r) { r.sample }), ["closed.wav"])
  assert_eq(closed.choked_groups, [1])
  let again = state.process(@moonsfz.NoteOn(key=46, velocity=100, rand=0.5))
  assert_eq(again.triggered.map(fn(r) { r.sample }), ["closed.wav"])
  assert_eq(again.choked_groups, [])
}

///|
test "sampler state reports deduplicated sorted choked groups" {
  let src =
    #|<region>
    #|lokey=60 hikey=60 group=3 off_by=2 sample=open3.wav
    #|<region>
    #|lokey=72 hikey=72 group=1 off_by=2 sample=open1.wav
    #|<region>
    #|lokey=74 hikey=74 group=1 off_by=2 sample=open1b.wav
    #|<region>
    #|lokey=84 hikey=84 group=2 sample=closed.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  ignore(state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5)))
  ignore(state.process(@moonsfz.NoteOn(key=72, velocity=100, rand=0.5)))
  ignore(state.process(@moonsfz.NoteOn(key=74, velocity=100, rand=0.5)))
  let closed = state.process(@moonsfz.NoteOn(key=84, velocity=100, rand=0.5))
  assert_eq(closed.triggered.map(fn(r) { r.sample }), ["closed.wav"])
  assert_eq(closed.choked_groups, [1, 3])
}

///|
test "sampler state clears active voices on note off before later choking" {
  let src =
    #|<region>
    #|lokey=42 hikey=42 group=1 off_by=2 sample=open.wav
    #|<region>
    #|lokey=46 hikey=46 group=2 sample=closed.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  ignore(state.process(@moonsfz.NoteOn(key=42, velocity=100, rand=0.5)))
  ignore(state.process(@moonsfz.NoteOff(key=42, velocity=64, rand=0.5)))
  let closed = state.process(@moonsfz.NoteOn(key=46, velocity=100, rand=0.5))
  assert_eq(closed.triggered.map(fn(r) { r.sample }), ["closed.wav"])
  assert_eq(closed.choked_groups, [])
}

///|
test "sampler state end-to-end drum kit with round robin, random layers, and choking" {
  let src =
    #|<control>
    #|default_path=drums/
    #|<group>
    #|lovel=1 hivel=127
    #|<region>
    #|lokey=46 hikey=46 group=1 off_by=2 sample=open.wav
    #|<region>
    #|lokey=42 hikey=42 group=2 sample=closed.wav
    #|<region>
    #|lokey=38 hikey=38 seq_length=2 seq_position=1 sample=snare_a.wav
    #|<region>
    #|lokey=38 hikey=38 seq_length=2 seq_position=2 sample=snare_b.wav
    #|<region>
    #|lokey=36 hikey=36 lorand=0.0 hirand=0.5 sample=kick_soft.wav
    #|<region>
    #|lokey=36 hikey=36 lorand=0.5 hirand=0.7 sample=kick_hard.wav
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  let state = @moonsfz.SamplerState::new(doc)
  let open = state.process(@moonsfz.NoteOn(key=46, velocity=100, rand=0.5))
  assert_eq(open.triggered.map(fn(r) { r.sample }), ["drums/open.wav"])
  let closed = state.process(@moonsfz.NoteOn(key=42, velocity=100, rand=0.5))
  assert_eq(closed.triggered.map(fn(r) { r.sample }), ["drums/closed.wav"])
  assert_eq(closed.choked_groups, [1])
  let snare1 = state.process(@moonsfz.NoteOn(key=38, velocity=100, rand=0.5))
  assert_eq(snare1.triggered.map(fn(r) { r.sample }), ["drums/snare_a.wav"])
  let snare2 = state.process(@moonsfz.NoteOn(key=38, velocity=100, rand=0.5))
  assert_eq(snare2.triggered.map(fn(r) { r.sample }), ["drums/snare_b.wav"])
  let kick1 = state.process(@moonsfz.NoteOn(key=36, velocity=100, rand=0.2))
  assert_eq(kick1.triggered.map(fn(r) { r.sample }), ["drums/kick_soft.wav"])
  let kick2 = state.process(@moonsfz.NoteOn(key=36, velocity=100, rand=0.6))
  assert_eq(kick2.triggered.map(fn(r) { r.sample }), ["drums/kick_hard.wav"])
}

///|
test "document_to_json round-trips macros, sections, and escaped strings" {
  let src =
    #|#define $ROOT c4
    #|#define $SPLIT 64
    #|<control>
    #|default_path=samples\piano\
    #|<global>
    #|volume=-3.5
    #|<group>
    #|lokey=c3 hikey=c5 pitch_keycenter=$ROOT
    #|<region>
    #|lovel=1 hivel=$SPLIT sample=Grand "Soft" C4.wav
    #|<region>
    #|lovel=65 hivel=127 sample=back\slash.wav
  let original = @moonsfz.parse_sfz(src)
  let encoded = @moonsfz.document_to_json(original)
  assert_true(encoded.contains("Grand \\\"Soft\\\" C4.wav"))
  let decoded = @moonsfz.document_from_json(encoded).unwrap()
  assert_eq(decoded, original)
  assert_eq(@moonsfz.format_sfz(decoded), @moonsfz.format_sfz(original))
}

///|
test "document_to_json round-trips all header kinds and parser diagnostics" {
  let src =
    #|orphan=2
    #|<control>
    #|<global>
    #|<master>
    #|<group>
    #|<region> sample=a.wav
    #|<curve> curve_index=7
    #|<effect>
    #|<midi>
    #|<sample>
    #|<custom> foo=1
    #|stray
  let original = @moonsfz.parse_sfz(src)
  assert_true(original.diagnostics.length() > 0)
  let encoded = @moonsfz.document_to_json(original)
  let decoded = @moonsfz.document_from_json(encoded).unwrap()
  assert_eq(decoded, original)
}

///|
test "document_from_json returns error for malformed JSON or schema" {
  let invalid = @moonsfz.document_from_json("{\"sections\": [")
  assert_true(invalid is Err(_))
  let empty = @moonsfz.document_from_json("")
  assert_true(empty is Err(_))
  let wrong_shape = @moonsfz.document_from_json("[1,2,3]")
  assert_true(wrong_shape is Err(_))
  let missing = @moonsfz.document_from_json(
    "{\"defines\":{},\"diagnostics\":[],\"includes\":[],\"sections\":[{\"raw_header\":\"region\"}]}",
  )
  assert_true(missing is Err(_))
}

///|
test "document_to_json emits deterministic sorted defines" {
  let src =
    #|#define $Z 1
    #|#define $A 2
    #|<region> sample=a.wav volume=$A pitch_keycenter=$Z
  let doc = @moonsfz.parse_sfz(src)
  let json = @moonsfz.document_to_json(doc)
  assert_eq(json, @moonsfz.document_to_json(doc))
  let ordered = match (json.find("\"$A\""), json.find("\"$Z\"")) {
    (Some(a_idx), Some(z_idx)) => a_idx < z_idx
    _ => false
  }
  assert_true(ordered)
}

///|
test "document_to_json matches snapshot for minimal region" {
  let doc = @moonsfz.parse_sfz("<region> sample=a.wav")
  assert_eq(
    @moonsfz.document_to_json(doc),
    "{\"defines\":{},\"diagnostics\":[],\"includes\":[],\"sections\":[{\"column\":1,\"kind\":\"region\",\"line\":1,\"opcodes\":[{\"column\":10,\"line\":1,\"name\":\"sample\",\"raw_value\":\"a.wav\"}],\"raw_header\":\"region\"}]}",
  )
}

///|
test "resolved_regions_to_json matches snapshot" {
  let src =
    #|<control>
    #|default_path=samples/
    #|<region>
    #|sample=piano.wav lokey=c3 hikey=c5 pitch_keycenter=c4 volume=-2.5 pan=25 transpose=2 tune=-10 loop_mode=loop_continuous trigger=attack
  let regions = @moonsfz.resolve_regions(@moonsfz.parse_sfz(src))
  assert_eq(
    @moonsfz.resolved_regions_to_json(regions),
    "[{\"hikey\":72,\"hivel\":127,\"lokey\":48,\"loop_mode\":\"loop_continuous\",\"lovel\":0,\"opcodes\":{\"hikey\":\"c5\",\"lokey\":\"c3\",\"loop_mode\":\"loop_continuous\",\"pan\":\"25\",\"pitch_keycenter\":\"c4\",\"sample\":\"piano.wav\",\"transpose\":\"2\",\"trigger\":\"attack\",\"tune\":\"-10\",\"volume\":\"-2.5\"},\"pan\":25,\"pitch_keycenter\":60,\"region_index\":0,\"sample\":\"samples/piano.wav\",\"transpose\":2,\"trigger\":\"attack\",\"tune\":-10,\"volume\":-2.5}]",
  )
}

///|
test "resolved_regions_to_json handles empty and multiple regions" {
  assert_eq(@moonsfz.resolved_regions_to_json([]), "[]")
  let doc = @moonsfz.parse_sfz("<region> sample=a.wav\n<region> sample=b.wav")
  let json = @moonsfz.resolved_regions_to_json(@moonsfz.resolve_regions(doc))
  let first = json.find("\"region_index\":0")
  let second = json.find("\"region_index\":1")
  let ordered = match (first, second) {
    (Some(a_idx), Some(b_idx)) => a_idx < b_idx
    _ => false
  }
  assert_true(ordered)
}

///|
fn fixture_strings_files() -> Map[String, String] {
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
  files
}

///|
test "end-to-end includes strings keyswitch expression and round robin" {
  let files = fixture_strings_files()
  let doc = @moonsfz.parse_sfz_with_includes("instruments/strings.sfz", files)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.includes, ["shared/keyswitch.sfzh", "shared/roundrobin.sfzh"])
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  let state = @moonsfz.SamplerState::new(doc)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=90, rand=0.5))
  assert_eq(first.triggered.map(fn(r) { r.sample }), [
    "samples/strings/lead_a.wav",
  ])
  let second = state.process(@moonsfz.NoteOn(key=64, velocity=90, rand=0.5))
  assert_eq(second.triggered.map(fn(r) { r.sample }), [
    "samples/strings/lead_b.wav",
  ])
  let third = state.process(@moonsfz.NoteOn(key=60, velocity=90, rand=0.5))
  assert_eq(third.triggered.map(fn(r) { r.sample }), [
    "samples/strings/lead_a.wav",
  ])
  ignore(state.process(@moonsfz.ControlChange(cc=1, value=0)))
  let gated = state.process(@moonsfz.NoteOn(key=64, velocity=90, rand=0.5))
  assert_eq(gated.triggered.length(), 0)
  ignore(state.process(@moonsfz.ControlChange(cc=1, value=127)))
  let resumed = state.process(@moonsfz.NoteOn(key=64, velocity=90, rand=0.5))
  assert_eq(resumed.triggered.map(fn(r) { r.sample }), [
    "samples/strings/lead_b.wav",
  ])
}

///|
test "end-to-end drum kit enforces one_shot and open hi-hat choking" {
  let src =
    #|<control>
    #|default_path=drums/
    #|<group>
    #|lovel=1 hivel=127
    #|<region>
    #|lokey=42 hikey=42 group=2 sample=closed.wav loop_mode=one_shot
    #|<region>
    #|lokey=46 hikey=46 group=1 off_by=2 sample=open.wav loop_mode=one_shot
    #|<region>
    #|lokey=36 hikey=36 sample=kick.wav loop_mode=one_shot trigger=attack
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(@moonsfz.validate_sfz(doc).length(), 0)
  let state = @moonsfz.SamplerState::new(doc)
  let open = state.process(@moonsfz.NoteOn(key=46, velocity=100, rand=0.5))
  assert_eq(open.triggered.map(fn(r) { r.sample }), ["drums/open.wav"])
  assert_eq(open.triggered[0].loop_mode, "one_shot")
  let closed = state.process(@moonsfz.NoteOn(key=42, velocity=100, rand=0.5))
  assert_eq(closed.triggered.map(fn(r) { r.sample }), ["drums/closed.wav"])
  assert_eq(closed.choked_groups, [1])
  let kick = state.process(@moonsfz.NoteOn(key=36, velocity=100, rand=0.5))
  assert_eq(kick.triggered.map(fn(r) { r.sample }), ["drums/kick.wav"])
  let off = state.process(@moonsfz.NoteOff(key=36, velocity=64, rand=0.5))
  assert_eq(off.triggered.length(), 0)
}

///|
test "strict v1 and v2 lint comparison covers headers, opcodes, and vendor extensions" {
  let v1_doc = @moonsfz.parse_sfz(
    "<region> sample=a.wav key=c4 loop_mode=no_loop",
  )
  let strict_v1 : @moonsfz.LintOptions = {
    max_version: Some(@moonsfz.V1),
    allow_vendor_extensions: false,
  }
  assert_eq(@moonsfz.validate_sfz_with_options(v1_doc, strict_v1).length(), 0)
  let v2_doc = @moonsfz.parse_sfz(
    (
      #|<control>
      #|set_cc1=64
      #|<global>
      #|ampeg_release=0.2
      #|<region>
      #|sample=b.wav sw_default=c4
    ),
  )
  let v2_std = @moonsfz.validate_sfz_with_options(
    v2_doc,
    @moonsfz.default_lint_options(),
  )
  assert_eq(v2_std.length(), 0)
  let v2_under_v1 = @moonsfz.validate_sfz_with_options(v2_doc, strict_v1)
  let mut e013 = 0
  for d in v2_under_v1 {
    if d.code == "E013" {
      e013 = e013 + 1
    }
  }
  assert_true(e013 >= 2)
  let vendor_doc = @moonsfz.parse_sfz("<region> sample=c.wav amp_attack=2")
  let vendor_default = @moonsfz.validate_sfz_with_options(
    vendor_doc,
    @moonsfz.default_lint_options(),
  )
  let vendor_codes = vendor_default.map(fn(d) { d.code })
  assert_true(vendor_codes.contains("W003"))
  let permissive : @moonsfz.LintOptions = {
    max_version: None,
    allow_vendor_extensions: true,
  }
  assert_eq(
    @moonsfz.validate_sfz_with_options(vendor_doc, permissive).length(),
    0,
  )
}

///|
test "malformed and boundary inputs are tolerated" {
  let malformed = @moonsfz.parse_sfz(
    (
      #|#define
      #|#include
      #|<region
      #|sample=a.wav
      #|!!!
      #|/* open
    ),
  )
  let codes = malformed.diagnostics.map(fn(d) { d.code })
  assert_true(codes.contains("E000"))
  assert_true(codes.contains("E004"))
  assert_true(codes.contains("E005"))
  assert_true(codes.contains("E006"))
  assert_true(codes.contains("E007"))
  assert_true(codes.contains("E001"))
  let empty = @moonsfz.parse_sfz("")
  assert_eq(@moonsfz.resolve_regions(empty).length(), 0)
  assert_eq(@moonsfz.validate_sfz(empty).length(), 0)
  let empty_state = @moonsfz.SamplerState::new(empty)
  assert_eq(
    empty_state.process(@moonsfz.NoteOn(key=200, velocity=0, rand=1.0)).triggered.length(),
    0,
  )
  assert_eq(
    empty_state.process(@moonsfz.ControlChange(cc=200, value=300)).triggered.length(),
    0,
  )
  assert_eq(
    empty_state.process(@moonsfz.NoteOff(key=-5, velocity=0, rand=0.0)).triggered.length(),
    0,
  )
  let extremes = @moonsfz.parse_sfz(
    "<region> sample=edge.wav lokey=0 hikey=127 lovel=1 hivel=127",
  )
  assert_eq(@moonsfz.validate_sfz(extremes).length(), 0)
  let extreme_state = @moonsfz.SamplerState::new(extremes)
  assert_eq(
    extreme_state.process(@moonsfz.NoteOn(key=0, velocity=1, rand=0.0)).triggered.length(),
    1,
  )
  assert_eq(
    extreme_state.process(@moonsfz.NoteOn(key=127, velocity=127, rand=1.0)).triggered.length(),
    1,
  )
  assert_eq(
    extreme_state.process(@moonsfz.NoteOn(key=0, velocity=0, rand=0.5)).triggered.length(),
    0,
  )
}

///|
test "validate_sfz_with_options checks modulated cc indices against version limits" {
  let volume_doc = @moonsfz.parse_sfz("<region> sample=a.wav volume_oncc999=10")
  let v1 : @moonsfz.LintOptions = {
    max_version: Some(@moonsfz.V1),
    allow_vendor_extensions: false,
  }
  let v2 : @moonsfz.LintOptions = {
    max_version: Some(@moonsfz.V2),
    allow_vendor_extensions: false,
  }
  assert_true(
    @moonsfz.validate_sfz_with_options(volume_doc, v1)
    .map(fn(d) { d.code })
    .contains("E010"),
  )
  assert_true(
    @moonsfz.validate_sfz_with_options(volume_doc, v2)
    .map(fn(d) { d.code })
    .contains("E010"),
  )
  let attack_doc = @moonsfz.parse_sfz(
    "<region> sample=a.wav ampeg_attack_oncc135=10",
  )
  assert_true(
    @moonsfz.validate_sfz_with_options(attack_doc, v1)
    .map(fn(d) { d.code })
    .contains("E010"),
  )
  let v2_diags = @moonsfz.validate_sfz_with_options(attack_doc, v2)
  assert_eq(v2_diags.length(), 0)
  let vendor : @moonsfz.LintOptions = {
    max_version: None,
    allow_vendor_extensions: true,
  }
  let edge_doc = @moonsfz.parse_sfz(
    "<region> sample=a.wav ampeg_attack_oncc155=10 ampeg_attack_oncc156=10",
  )
  let edge_diags = @moonsfz.validate_sfz_with_options(edge_doc, vendor)
  let mut e010 = 0
  for d in edge_diags {
    if d.code == "E010" {
      e010 = e010 + 1
    }
  }
  assert_eq(e010, 1)
}

///|
test "sampler state does not self-choke layered regions from one note on" {
  let src =
    #|<region>
    #|lokey=60 hikey=60 group=2 off_by=2 off_mode=normal sample=layer_a.wav
    #|<region>
    #|lokey=60 hikey=60 group=2 off_by=2 off_mode=fast sample=layer_b.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(first.triggered.map(fn(r) { r.sample }), [
    "layer_a.wav", "layer_b.wav",
  ])
  assert_eq(first.choked_groups, [])
  assert_eq(first.choked_off_modes, [])
  let second = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(second.triggered.map(fn(r) { r.sample }), [
    "layer_a.wav", "layer_b.wav",
  ])
  assert_eq(second.choked_groups, [2])
  assert_eq(second.choked_off_modes, [(2, "fast"), (2, "normal")])
}

///|
test "sampler state removes ungrouped voices matched by off_by" {
  let src =
    #|<region>
    #|lokey=50 hikey=50 off_by=3 sample=orphan.wav
    #|<region>
    #|lokey=52 hikey=52 group=3 sample=choker.wav
  let doc = @moonsfz.parse_sfz(src)
  let state = @moonsfz.SamplerState::new(doc)
  ignore(state.process(@moonsfz.NoteOn(key=50, velocity=100, rand=0.5)))
  assert_eq(state.active_voices.length(), 1)
  let choked = state.process(@moonsfz.NoteOn(key=52, velocity=100, rand=0.5))
  assert_eq(choked.choked_groups, [])
  assert_eq(choked.choked_off_modes, [])
  assert_eq(state.active_voices.length(), 1)
  assert_eq(state.active_voices[0].0, 52)
}

///|
test "expand_defines_in_line matches glued underscore suffix by prefix" {
  let src =
    #|#define $ART pizz
    #|<region> sample=violin_$ART_c4.wav
  let doc = @moonsfz.parse_sfz(src)
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions.length(), 1)
  assert_eq(regions[0].sample, "violin_pizz_c4.wav")
  let longest_src =
    #|#define $ART pizz
    #|#define $ART_LONG legato
    #|<region> sample=violin_$ART_LONG_c4.wav
    #|<region> sample=violin_$ART_c4.wav
  let longest_doc = @moonsfz.parse_sfz(longest_src)
  let longest = @moonsfz.resolve_regions(longest_doc)
  assert_eq(longest.map(fn(r) { r.sample }), [
    "violin_legato_c4.wav", "violin_pizz_c4.wav",
  ])
}

///|
test "include-expanded document round-trips through JSON" {
  let doc = @moonsfz.parse_sfz_with_includes(
    "instruments/strings.sfz",
    fixture_strings_files(),
  )
  let restored = @moonsfz.document_from_json(@moonsfz.document_to_json(doc)).unwrap()
  assert_eq(restored, doc)
  assert_eq(@moonsfz.format_sfz(restored), @moonsfz.format_sfz(doc))
}

///|
test "utf-8 bom is stripped for entry source and included files" {
  let bom = "\u{FEFF}"
  let doc = @moonsfz.parse_sfz(
    bom + "<control>\ndefault_path=samples/\n<region> sample=c4.wav",
  )
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.sections.length(), 2)
  assert_eq(doc.sections[0].kind, @moonsfz.Control)
  assert_eq(doc.sections[0].opcodes[0].raw_value, "samples/")
  assert_eq(doc.sections[1].opcodes[0].raw_value, "c4.wav")
  let files : Map[String, String] = {
    "main.sfz": bom + "#include \"sub.sfzh\"\n<region> sample=main.wav\n",
    "sub.sfzh": bom + "<group> volume=-3\n",
  }
  let bundle = @moonsfz.parse_sfz_bundle_with_includes("main.sfz", files)
  assert_eq(bundle.document.diagnostics.length(), 0)
  assert_eq(bundle.document.sections.length(), 2)
  assert_eq(bundle.document.sections[0].kind, @moonsfz.Group)
  assert_eq(bundle.document.sections[1].opcodes[0].raw_value, "main.wav")
}

///|
test "nested #define expands right-hand side against active defines" {
  let src =
    #|#define $DIR samples
    #|#define $PIANO $DIR/piano
    #|<region> sample=$PIANO/c4.wav
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.defines.get("$DIR"), Some("samples"))
  assert_eq(doc.defines.get("$PIANO"), Some("samples/piano"))
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions.length(), 1)
  assert_eq(regions[0].sample, "samples/piano/c4.wav")
}

///|
test "quoted opcode values keep spaces, equals, and angle brackets" {
  let src =
    #|<control> default_path="samples/Grand Piano/"
    #|<region> sample="my = <weird> piano.wav" lokey=60
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.sections[0].opcodes[0].name, "default_path")
  assert_eq(doc.sections[0].opcodes[0].raw_value, "samples/Grand Piano/")
  assert_eq(doc.sections[1].opcodes[0].name, "sample")
  assert_eq(doc.sections[1].opcodes[0].raw_value, "my = <weird> piano.wav")
  assert_eq(doc.sections[1].opcodes[1].name, "lokey")
  assert_eq(doc.sections[1].opcodes[1].raw_value, "60")
  let regions = @moonsfz.resolve_regions(doc)
  assert_eq(regions[0].sample, "samples/Grand Piano/my = <weird> piano.wav")
  let unclosed = @moonsfz.parse_sfz("<region> sample=\"unterminated.wav")
  assert_true(unclosed.diagnostics.map(fn(d) { d.code }).contains("E007"))
}

///|
test "preprocessor expands macros in #include directive paths" {
  let files : Map[String, String] = {
    "instruments/main.sfz": (
      #|#define $SHARED ../shared
      #|#include "$SHARED/vel.sfzh"
      #|<region> sample=after.wav
    ),
    "shared/vel.sfzh": (
      #|<group> volume=-3
    ),
  }
  let bundle = @moonsfz.parse_sfz_bundle_with_includes(
    "instruments/main.sfz", files,
  )
  assert_eq(bundle.document.diagnostics.length(), 0)
  assert_eq(bundle.document.includes, ["shared/vel.sfzh"])
  assert_eq(bundle.document.sections.length(), 2)
  assert_eq(bundle.document.sections[0].kind, @moonsfz.Group)
  assert_eq(bundle.document.sections[1].opcodes[0].raw_value, "after.wav")
}

///|
test "bundle source map resolves nested include E003 to origin file line" {
  let files : Map[String, String] = {
    "main.sfz": "#include \"shared/mid.sfzh\"\n<region> sample=root.wav\n",
    "shared/mid.sfzh": "#include \"sub.sfzh\"\n",
    "shared/sub.sfzh": (
      #|<control>
      #|octave_offset=0
      #|<region>
      #|lokey=90 hikey=40 sample=bad.wav
    ),
  }
  let bundle = @moonsfz.parse_sfz_bundle_with_includes("main.sfz", files)
  assert_eq(bundle.document.diagnostics.length(), 0)
  let lint = @moonsfz.validate_sfz(bundle.document)
  let mut found : @moonsfz.SfzDiagnostic? = None
  for d in lint {
    if d.code == "E003" {
      found = Some(d)
    }
  }
  let diag = found.unwrap()
  let resolved = @moonsfz.resolve_span(bundle, diag.span)
  assert_eq(resolved.file, "shared/sub.sfzh")
  assert_eq(resolved.line, 4)
  assert_eq(resolved.column, diag.span.column)
  assert_eq(
    @moonsfz.format_bundle_diagnostic(bundle, diag),
    "shared/sub.sfzh:4:1: error[E003]: Inverted key range: `lokey` (90) > `hikey` (40)",
  )
}

///|
test "bundle source map resolves missing nested include E011 to origin line" {
  let files : Map[String, String] = {
    "main.sfz": "#include \"shared/mid.sfzh\"\n",
    "shared/mid.sfzh": "#include \"sub.sfzh\"\n",
    "shared/sub.sfzh": (
      #|<control>
      #|octave_offset=0
      #|<region>
      #|#include "missing/leaf.sfzh"
    ),
  }
  let bundle = @moonsfz.parse_sfz_bundle_with_includes("main.sfz", files)
  let diags = bundle.document.diagnostics
  assert_eq(diags.length(), 1)
  assert_eq(diags[0].code, "E011")
  let resolved = @moonsfz.resolve_span(bundle, diags[0].span)
  assert_eq(resolved.file, "shared/sub.sfzh")
  assert_eq(resolved.line, 4)
  assert_eq(resolved.column, 1)
  let formatted = @moonsfz.format_bundle_diagnostic(bundle, diags[0])
  assert_true(formatted.has_prefix("shared/sub.sfzh:4:1: error[E011]: "))
  assert_true(formatted.contains("shared/missing/leaf.sfzh"))
}

///|
test "bundle source map resolves unclosed block comment and fallback spans" {
  let files : Map[String, String] = {
    "main.sfz": "#include \"sub.sfzh\"\n",
    "sub.sfzh": (
      #|<control>
      #|<region>
      #|/* never closed
    ),
  }
  let bundle = @moonsfz.parse_sfz_bundle_with_includes("main.sfz", files)
  let diags = bundle.document.diagnostics
  assert_eq(diags.length(), 1)
  assert_eq(diags[0].code, "E000")
  let resolved = @moonsfz.resolve_span(bundle, diags[0].span)
  assert_eq(resolved.file, "sub.sfzh")
  assert_eq(resolved.line, 3)
  let fallback = @moonsfz.resolve_span(bundle, { line: 999, column: 7, })
  let expected : @moonsfz.ResolvedSpan = {
    file: "main.sfz",
    line: 999,
    column: 7,
  }
  assert_eq(fallback, expected)
}

///|
test "lossless cst preserves comments redefinitions and unexpanded macros" {
  let src =
    #|// leading note
    #|/* multi
    #|   line block */
    #|#define $PEDAL 64 // pedal cc
    #|#define $ART pp
    #|#define $ROOT c4
    #|<CONTROL> // control section
    #|default_path=samples/
    #|<region> LOCC$PEDAL=64 pitch_keycenter=$ROOT sample=violin_$ART_$ROOT.wav // first
    #|#define $ROOT c5
    #|<region> pitch_keycenter=$ROOT sample=violin_$ART_$ROOT.wav
  let formatted = @moonsfz.format_sfz_lossless(src)
  assert_true(formatted.contains("// leading note"))
  assert_true(formatted.contains("/* multi\n   line block */"))
  assert_true(formatted.contains("#define $PEDAL 64 // pedal cc"))
  assert_true(formatted.contains("<control> // control section"))
  assert_true(formatted.contains("#define $ROOT c4"))
  assert_true(formatted.contains("#define $ROOT c5"))
  assert_true(formatted.contains("locc$PEDAL=64"))
  assert_true(formatted.contains("sample=violin_$ART_$ROOT.wav // first"))
  assert_true(formatted.contains("$ART"))
  assert_true(
    @moonsfz.resolve_regions(@moonsfz.parse_sfz(src)) ==
    @moonsfz.resolve_regions(@moonsfz.parse_sfz(formatted)),
  )
  assert_eq(@moonsfz.format_sfz_lossless(formatted), formatted)
}

///|
test "lossless cst quotes values with equals and less-than idempotently" {
  let src =
    #|<region>
    #|label="a=b<c" sample="plain.wav"
    #|note=a=b
  let formatted = @moonsfz.format_sfz_lossless(src)
  assert_true(formatted.contains("label=\"a=b<c\""))
  assert_true(formatted.contains("sample=\"plain.wav\""))
  assert_true(formatted.contains("note=\"a=b\""))
  assert_eq(@moonsfz.format_sfz_lossless(formatted), formatted)
  assert_true(
    @moonsfz.resolve_regions(@moonsfz.parse_sfz(src)) ==
    @moonsfz.resolve_regions(@moonsfz.parse_sfz(formatted)),
  )
}

///|
test "lossless cst preserves macro include path and trailing comment" {
  let src =
    #|#define $SHARED ../shared
    #|#include "$SHARED/sub.sfzh" // shared header
    #|<region>
    #|sample=a.wav
  let cst = @moonsfz.parse_sfz_cst(src)
  assert_eq(cst.diagnostics.length(), 0)
  assert_true(
    cst.nodes[1]
    is @moonsfz.CstInclude(
      raw_path="$SHARED/sub.sfzh",
      trailing_comment=Some("// shared header"),
    ),
  )
  let formatted = @moonsfz.format_sfz_lossless(src)
  assert_true(
    formatted.contains("#include \"$SHARED/sub.sfzh\" // shared header"),
  )
  assert_eq(@moonsfz.format_sfz_lossless(formatted), formatted)
  assert_eq(@moonsfz.parse_sfz(formatted).includes, ["$SHARED/sub.sfzh"])
  assert_true(
    @moonsfz.resolve_regions(@moonsfz.parse_sfz(src)) ==
    @moonsfz.resolve_regions(@moonsfz.parse_sfz(formatted)),
  )
}

///|
test "lossless cst collapses blank lines and normalizes bom and crlf" {
  let src = "\u{FEFF}\r\n// head\r\n\r\n\r\n<REGION>\r\n\r\n\r\nkey=60 // k\r\n\r\n\r\nsample=a.wav\r\n\r\n"
  let formatted = @moonsfz.format_sfz_lossless(src)
  let expected = "// head\n\n<region>\n\nkey=60 // k\n\nsample=a.wav\n"
  assert_eq(formatted, expected)
  assert_eq(@moonsfz.format_sfz_lossless(formatted), formatted)
  assert_true(!formatted.contains("\n\n\n"))
  assert_true(!formatted.contains("\r"))
}

///|
test "lossless cst keeps standalone block comments in source order" {
  let src =
    #|/* before */
    #|<region>
    #|/* middle */
    #|key=60
    #|/* after */
    #|sample=a.wav
  let formatted = @moonsfz.format_sfz_lossless(src)
  assert_eq(
    formatted, "/* before */\n<region>\n/* middle */\nkey=60\n/* after */\nsample=a.wav\n",
  )
  assert_eq(@moonsfz.format_sfz_lossless(formatted), formatted)
}

///|
test "lossless cst handles empty comment-only and inline block comments" {
  assert_eq(@moonsfz.format_sfz_lossless(""), "")
  assert_eq(@moonsfz.format_sfz_lossless("   \n\n"), "")
  let comment_only = @moonsfz.format_sfz_lossless("// only\n")
  assert_eq(comment_only, "// only\n")
  assert_eq(@moonsfz.format_sfz_lossless(comment_only), comment_only)
  let inline =
    #|<region> /* inline */
    #|key=60 /* after */ // trailing
  let formatted = @moonsfz.format_sfz_lossless(inline)
  assert_true(formatted.contains("<region>"))
  assert_true(formatted.contains("/* inline */"))
  assert_true(formatted.contains("/* after */"))
  assert_true(formatted.contains("// trailing"))
  assert_true(formatted.contains("key=60"))
  assert_eq(@moonsfz.format_sfz_lossless(formatted), formatted)
}

///|
test "validate_sfz reports W005 for control opcodes outside control section" {
  let default_path_doc = @moonsfz.parse_sfz(
    "<region> default_path=samples/ sample=a.wav",
  )
  let default_path_codes = @moonsfz.validate_sfz(default_path_doc).map(fn(d) {
    d.code
  })
  assert_true(default_path_codes.contains("W005"))
  let hint_doc = @moonsfz.parse_sfz("<region> sample=a.wav hint_ram_based=1")
  let hint_codes = @moonsfz.validate_sfz(hint_doc).map(fn(d) { d.code })
  assert_true(hint_codes.contains("W005"))
  let set_cc_doc = @moonsfz.parse_sfz("<global> set_cc1=64 label_cc2=on")
  let set_cc_codes = @moonsfz.validate_sfz(set_cc_doc).map(fn(d) { d.code })
  assert_true(set_cc_codes.contains("W005"))
}

///|
test "validate_sfz reports W005 for region opcodes inside control section" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<control>
      #|sample=a.wav
      #|lokey=60
      #|ampeg_release=0.2
      #|default_path=samples/
    ),
  )
  let mut w005 = 0
  for d in @moonsfz.validate_sfz(doc) {
    if d.code == "W005" {
      w005 = w005 + 1
    }
  }
  assert_eq(w005, 3)
}

///|
test "validate_sfz reports W005 for non-curve opcodes inside curve section" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<curve>
      #|curve_index=1
      #|v0=0
      #|v127=127
      #|volume=-3
    ),
  )
  let mut w005 = 0
  for d in @moonsfz.validate_sfz(doc) {
    if d.code == "W005" {
      w005 = w005 + 1
    }
  }
  assert_eq(w005, 1)
  let valid_curve = @moonsfz.parse_sfz("<curve> curve_index=1 v000=0 v127=127")
  let mut valid_w005 = 0
  for d in @moonsfz.validate_sfz(valid_curve) {
    if d.code == "W005" {
      valid_w005 = valid_w005 + 1
    }
  }
  assert_eq(valid_w005, 0)
}

///|
test "validate_sfz reports W006 for dead round-robin slot and empty random window" {
  let rr_doc = @moonsfz.parse_sfz(
    "<region> sample=rr.wav seq_position=4 seq_length=3",
  )
  let rr_codes = @moonsfz.validate_sfz(rr_doc).map(fn(d) { d.code })
  assert_true(rr_codes.contains("W006"))
  let rand_doc = @moonsfz.parse_sfz(
    "<region> sample=rand.wav lorand=0.4 hirand=0.4",
  )
  let rand_codes = @moonsfz.validate_sfz(rand_doc).map(fn(d) { d.code })
  assert_true(rand_codes.contains("W006"))
  let valid_doc = @moonsfz.parse_sfz(
    "<region> sample=ok.wav seq_position=2 seq_length=3 lorand=0.4 hirand=0.5",
  )
  let valid_codes = @moonsfz.validate_sfz(valid_doc).map(fn(d) { d.code })
  assert_true(!valid_codes.contains("W006"))
}

///|
test "validate_sfz reports W006 for incomplete -1 key bound" {
  let doc = @moonsfz.parse_sfz("<region> sample=a.wav lokey=-1 hikey=60")
  let mut w006 = 0
  for d in @moonsfz.validate_sfz(doc) {
    if d.code == "W006" {
      w006 = w006 + 1
    }
  }
  assert_eq(w006, 1)
}

///|
test "validate_sfz reports W007 for duplicated overlapping region in same group" {
  let src =
    #|<group>
    #|lokey=60 hikey=60
    #|<region>
    #|sample=dup.wav
    #|<region>
    #|sample=dup.wav
  let doc = @moonsfz.parse_sfz(src)
  let mut w007 = 0
  let mut span_line = 0
  for d in @moonsfz.validate_sfz(doc) {
    if d.code == "W007" {
      w007 = w007 + 1
      span_line = d.span.line
    }
  }
  assert_eq(w007, 1)
  assert_eq(span_line, 5)
}

///|
test "validate_sfz does not report W007 for distinct layers" {
  let src =
    #|<group>
    #|lokey=60 hikey=60
    #|<region>
    #|sample=layer.wav pan=-50
    #|<region>
    #|sample=layer.wav pan=50
    #|<region>
    #|sample=layer.wav seq_length=2 seq_position=1
    #|<region>
    #|sample=layer.wav seq_length=2 seq_position=2
    #|<region>
    #|sample=layer.wav xfin_lovel=1 xfin_hivel=60
    #|<region>
    #|sample=layer.wav xfin_lovel=61 xfin_hivel=127
    #|<region>
    #|sample=layer.wav lovel=1 hivel=60
    #|<region>
    #|sample=layer.wav lovel=61 hivel=127
    #|<group>
    #|<region>
    #|sample=separate.wav
    #|<group>
    #|<region>
    #|sample=separate.wav
  let doc = @moonsfz.parse_sfz(src)
  let mut w007 = 0
  for d in @moonsfz.validate_sfz(doc) {
    if d.code == "W007" {
      w007 = w007 + 1
    }
  }
  assert_eq(w007, 0)
}

///|
fn test_bytes_from_ints(values : Array[Int32]) -> Bytes {
  Bytes::makei(values.length(), fn(i) { values[i].to_byte() })
}

///|
fn test_push_ascii(out : Array[Int32], text : String) -> Unit {
  for c in text.to_array() {
    out.push(c.to_int())
  }
}

///|
fn test_push_u16_le(out : Array[Int32], value : Int32) -> Unit {
  out.push(value & 0xFF)
  out.push((value >> 8) & 0xFF)
}

///|
fn test_push_u32_le(out : Array[Int32], value : Int32) -> Unit {
  out.push(value & 0xFF)
  out.push((value >> 8) & 0xFF)
  out.push((value >> 16) & 0xFF)
  out.push((value >> 24) & 0xFF)
}

///|
fn test_push_u64_be(out : Array[Int32], value : Int64) -> Unit {
  for shift in [56, 48, 40, 32, 24, 16, 8, 0] {
    out.push(((value >> shift) & 0xFFL).to_int())
  }
}

///|
fn test_wav_header(
  sample_rate : Int32,
  channels : Int32,
  bits : Int32,
  data_size : Int32,
  include_junk : Bool,
) -> Bytes {
  let out : Array[Int32] = []
  test_push_ascii(out, "RIFF")
  test_push_u32_le(out, 0)
  test_push_ascii(out, "WAVE")
  if include_junk {
    test_push_ascii(out, "JUNK")
    test_push_u32_le(out, 3)
    out.push(1)
    out.push(2)
    out.push(3)
    out.push(0)
  }
  test_push_ascii(out, "fmt ")
  test_push_u32_le(out, 16)
  test_push_u16_le(out, 1)
  test_push_u16_le(out, channels)
  test_push_u32_le(out, sample_rate)
  let block_align = channels * (bits / 8)
  test_push_u32_le(out, sample_rate * block_align)
  test_push_u16_le(out, block_align)
  test_push_u16_le(out, bits)
  test_push_ascii(out, "data")
  test_push_u32_le(out, data_size)
  test_bytes_from_ints(out)
}

///|
fn test_flac_header(
  sample_rate : Int32,
  channels : Int32,
  bits : Int32,
  total_frames : Int64,
) -> Bytes {
  let out : Array[Int32] = []
  test_push_ascii(out, "fLaC")
  out.push(0x80)
  out.push(0)
  out.push(0)
  out.push(34)
  for i = 0; i < 10; i = i + 1 {
    out.push(0)
  }
  let packed = (sample_rate.to_int64() << 44) |
    ((channels - 1).to_int64() << 41) |
    ((bits - 1).to_int64() << 36) |
    total_frames
  test_push_u64_be(out, packed)
  for i = 0; i < 16; i = i + 1 {
    out.push(0)
  }
  test_bytes_from_ints(out)
}

///|
test "inspect_audio_header parses WAV with extension chunks and header-only data" {
  let wav = test_wav_header(44100, 2, 16, 4000, true)
  match @moonsfz.inspect_audio_header(wav) {
    Ok(info) => {
      assert_eq(info.format, @moonsfz.Wav)
      assert_eq(info.sample_rate, 44100)
      assert_eq(info.channels, 2)
      assert_eq(info.bits_per_sample, 16)
      assert_eq(info.total_frames, 1000L)
    }
    Err(msg) => fail(msg)
  }
}

///|
test "inspect_audio_header parses FLAC STREAMINFO with 36-bit frame count" {
  let flac = test_flac_header(48000, 2, 24, 5000000000L)
  match @moonsfz.inspect_audio_header(flac) {
    Ok(info) => {
      assert_eq(info.format, @moonsfz.Flac)
      assert_eq(info.sample_rate, 48000)
      assert_eq(info.channels, 2)
      assert_eq(info.bits_per_sample, 24)
      assert_eq(info.total_frames, 5000000000L)
    }
    Err(msg) => fail(msg)
  }
}

///|
test "inspect_audio_header returns Err for malformed or truncated streams" {
  assert_true(@moonsfz.inspect_audio_header(b"not-an-audio-file") is Err(_))
  assert_true(@moonsfz.inspect_audio_header(b"RIFF") is Err(_))
  let truncated_flac = test_bytes_from_ints([
    102, 76, 97, 67, 128, 0, 0, 34, 0, 0, 0, 0, 0, 0, 0, 0,
  ])
  assert_true(@moonsfz.inspect_audio_header(truncated_flac) is Err(_))
}

///|
test "validate_sfz_assets reports E015 for missing sample files" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<control>
      #|default_path=missing/
      #|<region>
      #|sample=ghost.wav
    ),
  )
  let dirs : Map[String, Array[String]] = {
    "": ["samples"],
    "samples": ["kick.wav"],
  }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = Map([])
  let diags = @moonsfz.validate_sfz_assets(doc, dirs, headers)
  let mut e015 = 0
  let mut span_line = 0
  for d in diags {
    if d.code == "E015" {
      e015 = e015 + 1
      assert_eq(d.severity, @moonsfz.Error)
      span_line = d.span.line
    }
  }
  assert_eq(e015, 1)
  assert_eq(span_line, 4)
}

///|
test "validate_sfz_assets reports W008 for case-sensitive path mismatches" {
  let doc = @moonsfz.parse_sfz("<region> sample=Samples/Kick_01.WAV")
  let dirs : Map[String, Array[String]] = {
    "": ["samples"],
    "samples": ["kick_01.wav"],
  }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = Map([])
  let diags = @moonsfz.validate_sfz_assets(doc, dirs, headers)
  assert_eq(diags.length(), 1)
  assert_eq(diags[0].code, "W008")
  assert_eq(diags[0].severity, @moonsfz.Warning)
  assert_true(diags[0].message.contains("referenced `Samples/Kick_01.WAV`"))
  assert_true(diags[0].message.contains("actual `samples/kick_01.wav`"))
}

///|
test "validate_sfz_assets reports E016 for out-of-bounds WAV and FLAC frame positions" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<control>
      #|default_path=samples/
      #|<region>
      #|sample=wav.wav loop_end=100
      #|<region>
      #|sample=flac.flac offset=1200 loop_start=-1
    ),
  )
  let dirs : Map[String, Array[String]] = {
    "": ["samples"],
    "samples": ["wav.wav", "flac.flac"],
  }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = {
    "samples/wav.wav": {
      format: @moonsfz.Wav,
      sample_rate: 44100,
      channels: 2,
      bits_per_sample: 16,
      total_frames: 100L,
    },
    "samples/flac.flac": {
      format: @moonsfz.Flac,
      sample_rate: 48000,
      channels: 2,
      bits_per_sample: 24,
      total_frames: 1000L,
    },
  }
  let diags = @moonsfz.validate_sfz_assets(doc, dirs, headers)
  let mut e016 = 0
  let mut wav_line = 0
  let mut flac_line = 0
  for d in diags {
    if d.code == "E016" {
      e016 = e016 + 1
      assert_eq(d.severity, @moonsfz.Error)
      if d.span.line == 4 {
        wav_line = wav_line + 1
        assert_true(d.message.contains("0..99"))
      } else if d.span.line == 6 {
        flac_line = flac_line + 1
        assert_true(d.message.contains("0..999"))
      }
    }
  }
  assert_eq(e016, 2)
  assert_eq(wav_line, 1)
  assert_eq(flac_line, 1)
}

///|
test "validate_sfz_assets skips built-in generator samples" {
  let doc = @moonsfz.parse_sfz(
    "<region> sample=*sine lokey=60 hikey=60\n<region> sample=*silence",
  )
  let dirs : Map[String, Array[String]] = Map([])
  let headers : Map[String, @moonsfz.AudioSampleInfo] = Map([])
  assert_eq(@moonsfz.validate_sfz_assets(doc, dirs, headers).length(), 0)
}

///|
test "validate_sfz_assets uses region section span for inherited samples" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<group>
      #|sample=shared.wav
      #|<region>
      #|lokey=60
    ),
  )
  let dirs : Map[String, Array[String]] = { "": [] }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = Map([])
  let diags = @moonsfz.validate_sfz_assets(doc, dirs, headers)
  assert_eq(diags.length(), 1)
  assert_eq(diags[0].code, "E015")
  assert_eq(diags[0].span.line, 3)
}

///|
test "validate_sfz_assets resolves parent directory default_path samples" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<control>
      #|default_path=../Samples/
      #|<region>
      #|sample=Kick.WAV loop_end=100
    ),
  )
  let dirs : Map[String, Array[String]] = {
    "..": ["samples"],
    "../samples": ["kick.wav"],
  }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = {
    "../samples/kick.wav": {
      format: @moonsfz.Wav,
      sample_rate: 44100,
      channels: 2,
      bits_per_sample: 16,
      total_frames: 100L,
    },
  }
  let diags = @moonsfz.validate_sfz_assets(doc, dirs, headers)
  let codes = diags.map(fn(d) { d.code })
  assert_true(codes.contains("W008"))
  assert_true(codes.contains("E016"))
  assert_true(!codes.contains("E015"))
  for d in diags {
    if d.code == "W008" {
      assert_true(d.message.contains("actual `../samples/kick.wav`"))
    }
  }
}

///|
test "validate_sfz_assets folds internal parent segments in sample paths" {
  let doc = @moonsfz.parse_sfz(
    "<region> sample=sub/../Samples/Kick.WAV loop_end=100",
  )
  let dirs : Map[String, Array[String]] = {
    "": ["sub", "samples"],
    "sub": [],
    "samples": ["kick.wav"],
  }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = {
    "samples/kick.wav": {
      format: @moonsfz.Wav,
      sample_rate: 44100,
      channels: 2,
      bits_per_sample: 16,
      total_frames: 100L,
    },
  }
  let diags = @moonsfz.validate_sfz_assets(doc, dirs, headers)
  let codes = diags.map(fn(d) { d.code })
  assert_true(codes.contains("W008"))
  assert_true(codes.contains("E016"))
  assert_true(!codes.contains("E015"))
  for d in diags {
    if d.code == "W008" {
      assert_true(d.message.contains("actual `samples/kick.wav`"))
    }
  }
}

///|
test "quoted opcodes containing comment markers round-trip through formatters" {
  let src =
    #|<region> sample="a//b.wav" label_cc1="http://example.com"
    #|<region> sample="fx/*1*/.wav"
  let doc = @moonsfz.parse_sfz(src)
  assert_eq(doc.diagnostics.length(), 0)
  assert_eq(doc.sections[0].opcodes[0].raw_value, "a//b.wav")
  assert_eq(doc.sections[0].opcodes[1].raw_value, "http://example.com")
  assert_eq(doc.sections[1].opcodes[0].raw_value, "fx/*1*/.wav")
  let formatted = @moonsfz.format_sfz(doc)
  assert_true(formatted.contains("sample=\"a//b.wav\""))
  assert_true(formatted.contains("label_cc1=\"http://example.com\""))
  assert_true(formatted.contains("sample=\"fx/*1*/.wav\""))
  let reparsed = @moonsfz.parse_sfz(formatted)
  assert_eq(reparsed.sections[0].opcodes[0].raw_value, "a//b.wav")
  assert_eq(reparsed.sections[0].opcodes[1].raw_value, "http://example.com")
  assert_eq(reparsed.sections[1].opcodes[0].raw_value, "fx/*1*/.wav")
  let lossless = @moonsfz.format_sfz_lossless(src)
  assert_true(lossless.contains("sample=\"a//b.wav\""))
  assert_true(lossless.contains("label_cc1=\"http://example.com\""))
  assert_true(lossless.contains("sample=\"fx/*1*/.wav\""))
  assert_eq(@moonsfz.format_sfz_lossless(lossless), lossless)
  let lossless_doc = @moonsfz.parse_sfz(lossless)
  assert_eq(lossless_doc.sections[0].opcodes[0].raw_value, "a//b.wav")
  assert_eq(lossless_doc.sections[0].opcodes[1].raw_value, "http://example.com")
  assert_eq(lossless_doc.sections[1].opcodes[0].raw_value, "fx/*1*/.wav")
}

///|
test "sampler state treats note-on with zero velocity as note-off" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<region>
      #|sample=first.wav trigger=first lokey=60 hikey=60
      #|<region>
      #|sample=release.wav trigger=release lokey=60 hikey=60
    ),
  )
  let state = @moonsfz.SamplerState::new(doc)
  let first = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(first.triggered.map(fn(r) { r.sample }), ["first.wav"])
  let off = state.process(@moonsfz.NoteOn(key=60, velocity=0, rand=0.5))
  assert_eq(off.triggered.map(fn(r) { r.sample }), ["release.wav"])
  let again = state.process(@moonsfz.NoteOn(key=60, velocity=100, rand=0.5))
  assert_eq(again.triggered.map(fn(r) { r.sample }), ["first.wav"])
}

///|
test "validate_sfz_assets reports E016 at the exact out-of-bounds opcode span" {
  let doc = @moonsfz.parse_sfz(
    (
      #|<control>
      #|default_path=samples/
      #|<region>
      #|sample=wav.wav
      #|  lokey=60
      #|  loop_end=100
      #|<region>
      #|  offset=200
      #|  sample=wav.wav
    ),
  )
  let dirs : Map[String, Array[String]] = {
    "": ["samples"],
    "samples": ["wav.wav"],
  }
  let headers : Map[String, @moonsfz.AudioSampleInfo] = {
    "samples/wav.wav": {
      format: @moonsfz.Wav,
      sample_rate: 44100,
      channels: 2,
      bits_per_sample: 16,
      total_frames: 100L,
    },
  }
  let diags = @moonsfz.validate_sfz_assets(doc, dirs, headers)
  let spans : Array[@moonsfz.SourceSpan] = []
  for d in diags {
    if d.code == "E016" {
      spans.push(d.span)
    }
  }
  assert_eq(spans.length(), 2)
  assert_eq(spans[0], { line: 6, column: 3, })
  assert_eq(spans[1], { line: 8, column: 3, })
}

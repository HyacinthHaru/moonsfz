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

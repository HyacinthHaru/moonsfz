///|
fn main {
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
}

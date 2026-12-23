///|
/// 1-based source location in an SFZ file.
#derive(Eq, Debug)
pub(all) struct SourceSpan {
  line : Int32
  column : Int32
}

///|
/// Standard SFZ v1/v2 section header kinds.
#derive(Eq, Debug)
pub(all) enum SfzHeaderKind {
  Control
  Global
  Master
  Group
  Region
  Curve
  Effect
  Midi
  Sample
  Custom(String)
}

///|
/// Parse a header name (without `<` and `>`) into `SfzHeaderKind`.
pub fn SfzHeaderKind::from_name(name : String) -> SfzHeaderKind {
  match name.to_lower() {
    "control" => Control
    "global" => Global
    "master" => Master
    "group" => Group
    "region" => Region
    "curve" => Curve
    "effect" => Effect
    "midi" => Midi
    "sample" => Sample
    other => Custom(other)
  }
}

///|
/// Raw `opcode=value` assignment inside an SFZ section.
#derive(Eq, Debug)
pub(all) struct SfzOpcode {
  name : String
  raw_value : String
  span : SourceSpan
}

///|
/// A `<header>` block and the opcodes declared directly beneath it.
#derive(Eq, Debug)
pub(all) struct SfzSection {
  kind : SfzHeaderKind
  raw_header : String
  opcodes : Array[SfzOpcode]
  span : SourceSpan
}

///|
/// Diagnostic severity emitted by the parser or semantic linter.
#derive(Eq, Debug)
pub(all) enum DiagnosticSeverity {
  Error
  Warning
}

///|
/// Structured diagnostic with stable error/warning code and source location.
#derive(Eq, Debug)
pub(all) struct SfzDiagnostic {
  code : String
  severity : DiagnosticSeverity
  message : String
  span : SourceSpan
}

///|
/// Parsed SFZ syntax tree along with collected preprocessor directives.
#derive(Eq, Debug)
pub(all) struct SfzDocument {
  sections : Array[SfzSection]
  defines : Map[String, String]
  includes : Array[String]
  diagnostics : Array[SfzDiagnostic]
}

///|
/// Effective `<control>` state including pitch offsets and initial CC values.
#derive(Eq, Debug)
pub(all) struct ControlState {
  default_path : String
  octave_offset : Int32
  note_offset : Int32
  initial_cc : Map[Int32, Int32]
}

///|
/// Incoming MIDI note-on query used to evaluate active SFZ regions.
#derive(Eq, Debug)
pub(all) struct TriggerEvent {
  key : Int32
  velocity : Int32
}

///|
/// Effective region parameters resolved across `<global>`/`<master>`/`<group>`/`<region>`.
#derive(Eq, Debug)
pub(all) struct MatchedRegion {
  region_index : Int32
  sample : String
  lokey : Int32
  hikey : Int32
  lovel : Int32
  hivel : Int32
  pitch_keycenter : Int32
}

///|
/// Flattened `<region>` representation after applying `<control>`, `<global>`,
/// `<master>`, and `<group>` cascade inheritance.
#derive(Eq, Debug)
pub(all) struct ResolvedRegion {
  region_index : Int32
  sample : String
  lokey : Int32
  hikey : Int32
  lovel : Int32
  hivel : Int32
  pitch_keycenter : Int32
  volume : Double
  pan : Double
  transpose : Int32
  tune : Int32
  loop_mode : String
  trigger : String
  opcodes : Map[String, String]
}

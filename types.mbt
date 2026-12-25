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
/// Source location resolved back to an original file through cross-file
/// include expansion.
#derive(Eq, Debug)
pub(all) struct ResolvedSpan {
  file : String
  line : Int32
  column : Int32
}

///|
/// Parse result bundled with per-expanded-line origin mapping.
#derive(Eq, Debug)
pub(all) struct SfzParseBundle {
  document : SfzDocument
  line_origins : Array[(String, Int32)]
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

///|
/// Normalized opcode name with ordered numeric placeholder bindings.
#derive(Eq, Debug)
pub(all) struct NormalizedOpcode {
  pattern : String
  numbers : Array[(String, Int32)]
}

///|
/// SFZ specification provenance for an opcode or section header.
#derive(Eq, Debug)
pub(all) enum SfzSpecVersion {
  V1
  V2
  Aria
  Cakewalk
  CakewalkV2
  LinuxSampler
  Sfizz
}

///|
/// Value type category of an SFZ opcode.
#derive(Eq, Debug)
pub(all) enum OpcodeValueType {
  Integer
  Float
  Text
  Any
}

///|
/// Static specification entry for a normalized SFZ opcode pattern.
#derive(Eq, Debug)
pub(all) struct OpcodeSpec {
  pattern : String
  version : SfzSpecVersion
  value_type : OpcodeValueType
  min_val : Double?
  max_val : Double?
  options : Array[String]
  accepts_note_name : Bool
}

///|
/// Options controlling semantic lint behavior and version compatibility.
#derive(Eq, Debug)
pub(all) struct LintOptions {
  max_version : SfzSpecVersion?
  allow_vendor_extensions : Bool
}

///|
/// Incoming MIDI event processed by the stateful sampler engine.
#derive(Eq, Debug)
pub(all) enum MidiEvent {
  NoteOn(key~ : Int32, velocity~ : Int32, rand~ : Double)
  NoteOff(key~ : Int32, velocity~ : Int32, rand~ : Double)
  ControlChange(cc~ : Int32, value~ : Int32)
  PitchBend(value~ : Int32)
  ChannelAftertouch(value~ : Int32)
  PolyAftertouch(key~ : Int32, value~ : Int32)
}

///|
/// Lossless concrete syntax tree node preserving comments and unexpanded
/// macro references.
#derive(Eq, Debug)
pub(all) enum CstNode {
  CstBlankLine
  CstLineComment(text~ : String)
  CstBlockComment(text~ : String)
  CstDefine(key~ : String, raw_value~ : String, trailing_comment~ : String?)
  CstInclude(raw_path~ : String, trailing_comment~ : String?)
  CstHeader(raw_name~ : String, trailing_comment~ : String?)
  CstOpcode(
    raw_name~ : String,
    raw_value~ : String,
    quoted~ : Bool,
    trailing_comment~ : String?,
  )
}

///|
/// Lossless CST for an SFZ source string together with parse diagnostics.
#derive(Eq, Debug)
pub(all) struct SfzCst {
  nodes : Array[CstNode]
  diagnostics : Array[SfzDiagnostic]
}

///|
/// Result of processing one MIDI event in `SamplerState`.
#derive(Eq, Debug)
pub(all) struct EngineStepResult {
  triggered : Array[ResolvedRegion]
  choked_groups : Array[Int32]
  choked_off_modes : Array[(Int32, String)]
}

///|
/// Supported sample container formats recognized from file headers.
#derive(Eq, Debug)
pub(all) enum AudioContainerFormat {
  Wav
  Flac
}

///|
/// Header-derived metadata for a sample audio file.
#derive(Eq, Debug)
pub(all) struct AudioSampleInfo {
  format : AudioContainerFormat
  sample_rate : Int32
  channels : Int32
  bits_per_sample : Int32
  total_frames : Int64
}

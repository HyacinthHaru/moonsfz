///|
fn make_opcode_spec(
  pattern : String,
  version : SfzSpecVersion,
  value_type : OpcodeValueType,
  min_val : Double?,
  max_val : Double?,
  options : Array[String],
  accepts_note_name : Bool,
) -> OpcodeSpec {
  {
    pattern,
    version,
    value_type,
    min_val,
    max_val,
    options,
    accepts_note_name,
  }
}

///|
fn build_opcode_specs_table() -> Map[String, OpcodeSpec] {
  let table : Map[String, OpcodeSpec] = Map([])
  table["#define"] = make_opcode_spec(
    "#define",
    V2,
    Text,
    None,
    None,
    [],
    false,
  )
  table["#include"] = make_opcode_spec(
    "#include",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["*_mod"] = make_opcode_spec(
    "*_mod",
    Aria,
    Text,
    None,
    None,
    ["add", "mult"],
    false,
  )
  table["amp_attack"] = make_opcode_spec(
    "amp_attack",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_decay"] = make_opcode_spec(
    "amp_decay",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_delay"] = make_opcode_spec(
    "amp_delay",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_hold"] = make_opcode_spec(
    "amp_hold",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_keycenter"] = make_opcode_spec(
    "amp_keycenter",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["amp_keytrack"] = make_opcode_spec(
    "amp_keytrack",
    V1,
    Float,
    Some(-96.0),
    Some(12.0),
    [],
    false,
  )
  table["amp_random"] = make_opcode_spec(
    "amp_random",
    V1,
    Float,
    Some(0.0),
    Some(24.0),
    [],
    false,
  )
  table["amp_release"] = make_opcode_spec(
    "amp_release",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_sustain"] = make_opcode_spec(
    "amp_sustain",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_vel2attack"] = make_opcode_spec(
    "amp_vel2attack",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_vel2decay"] = make_opcode_spec(
    "amp_vel2decay",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_vel2delay"] = make_opcode_spec(
    "amp_vel2delay",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_vel2hold"] = make_opcode_spec(
    "amp_vel2hold",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_vel2release"] = make_opcode_spec(
    "amp_vel2release",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_vel2sustain"] = make_opcode_spec(
    "amp_vel2sustain",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_velcurve_N"] = make_opcode_spec(
    "amp_velcurve_N",
    V1,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["amp_veltrack"] = make_opcode_spec(
    "amp_veltrack",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amp_veltrack_ccN"] = make_opcode_spec(
    "amp_veltrack_ccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["amp_veltrack_curveccN"] = make_opcode_spec(
    "amp_veltrack_curveccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["amp_veltrack_onccN"] = make_opcode_spec(
    "amp_veltrack_onccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["amp_veltrack_random"] = make_opcode_spec(
    "amp_veltrack_random",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["ampeg_attack"] = make_opcode_spec(
    "ampeg_attack",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_attack_onccN"] = make_opcode_spec(
    "ampeg_attack_onccN",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_attack_shape"] = make_opcode_spec(
    "ampeg_attack_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["ampeg_attackccN"] = make_opcode_spec(
    "ampeg_attackccN",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_decay"] = make_opcode_spec(
    "ampeg_decay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_decay_curveccN"] = make_opcode_spec(
    "ampeg_decay_curveccN",
    Aria,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["ampeg_decay_onccN"] = make_opcode_spec(
    "ampeg_decay_onccN",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_decay_shape"] = make_opcode_spec(
    "ampeg_decay_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["ampeg_decay_zero"] = make_opcode_spec(
    "ampeg_decay_zero",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["ampeg_decayccN"] = make_opcode_spec(
    "ampeg_decayccN",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_delay"] = make_opcode_spec(
    "ampeg_delay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_delay_onccN"] = make_opcode_spec(
    "ampeg_delay_onccN",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_delayccN"] = make_opcode_spec(
    "ampeg_delayccN",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_dynamic"] = make_opcode_spec(
    "ampeg_dynamic",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["ampeg_hold"] = make_opcode_spec(
    "ampeg_hold",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_hold_curveccN"] = make_opcode_spec(
    "ampeg_hold_curveccN",
    Aria,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["ampeg_hold_onccN"] = make_opcode_spec(
    "ampeg_hold_onccN",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_holdccN"] = make_opcode_spec(
    "ampeg_holdccN",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_release"] = make_opcode_spec(
    "ampeg_release",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_release_onccN"] = make_opcode_spec(
    "ampeg_release_onccN",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_release_shape"] = make_opcode_spec(
    "ampeg_release_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["ampeg_release_zero"] = make_opcode_spec(
    "ampeg_release_zero",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["ampeg_releaseccN"] = make_opcode_spec(
    "ampeg_releaseccN",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_start"] = make_opcode_spec(
    "ampeg_start",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_start_onccN"] = make_opcode_spec(
    "ampeg_start_onccN",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_startccN"] = make_opcode_spec(
    "ampeg_startccN",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_sustain"] = make_opcode_spec(
    "ampeg_sustain",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_sustain_curveccN"] = make_opcode_spec(
    "ampeg_sustain_curveccN",
    Aria,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["ampeg_sustain_onccN"] = make_opcode_spec(
    "ampeg_sustain_onccN",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_sustainccN"] = make_opcode_spec(
    "ampeg_sustainccN",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_vel2attack"] = make_opcode_spec(
    "ampeg_vel2attack",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_vel2decay"] = make_opcode_spec(
    "ampeg_vel2decay",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_vel2delay"] = make_opcode_spec(
    "ampeg_vel2delay",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_vel2hold"] = make_opcode_spec(
    "ampeg_vel2hold",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_vel2release"] = make_opcode_spec(
    "ampeg_vel2release",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["ampeg_vel2sustain"] = make_opcode_spec(
    "ampeg_vel2sustain",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["amplfo_delay"] = make_opcode_spec(
    "amplfo_delay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amplfo_depth"] = make_opcode_spec(
    "amplfo_depth",
    V1,
    Float,
    Some(-10.0),
    Some(10.0),
    [],
    false,
  )
  table["amplfo_depth_onccN"] = make_opcode_spec(
    "amplfo_depth_onccN",
    V2,
    Float,
    Some(-10.0),
    Some(10.0),
    [],
    false,
  )
  table["amplfo_depthccN"] = make_opcode_spec(
    "amplfo_depthccN",
    V1,
    Float,
    Some(-10.0),
    Some(10.0),
    [],
    false,
  )
  table["amplfo_depthchanaft"] = make_opcode_spec(
    "amplfo_depthchanaft",
    V1,
    Float,
    Some(-10.0),
    Some(10.0),
    [],
    false,
  )
  table["amplfo_depthpolyaft"] = make_opcode_spec(
    "amplfo_depthpolyaft",
    V1,
    Float,
    Some(-10.0),
    Some(10.0),
    [],
    false,
  )
  table["amplfo_fade"] = make_opcode_spec(
    "amplfo_fade",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amplfo_freq"] = make_opcode_spec(
    "amplfo_freq",
    V1,
    Float,
    Some(0.0),
    Some(20.0),
    [],
    false,
  )
  table["amplfo_freqccN"] = make_opcode_spec(
    "amplfo_freqccN",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["amplfo_freqchanaft"] = make_opcode_spec(
    "amplfo_freqchanaft",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["amplfo_freqpolyaft"] = make_opcode_spec(
    "amplfo_freqpolyaft",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["amplitude"] = make_opcode_spec(
    "amplitude",
    Aria,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amplitude_ccN"] = make_opcode_spec(
    "amplitude_ccN",
    Aria,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amplitude_curveccN"] = make_opcode_spec(
    "amplitude_curveccN",
    Aria,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["amplitude_onccN"] = make_opcode_spec(
    "amplitude_onccN",
    Aria,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["amplitude_smoothccN"] = make_opcode_spec(
    "amplitude_smoothccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["apan_depth"] = make_opcode_spec(
    "apan_depth",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["apan_depth_onccN"] = make_opcode_spec(
    "apan_depth_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["apan_dry"] = make_opcode_spec(
    "apan_dry",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["apan_dry_onccN"] = make_opcode_spec(
    "apan_dry_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["apan_freq"] = make_opcode_spec(
    "apan_freq",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["apan_freq_onccN"] = make_opcode_spec(
    "apan_freq_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["apan_phase"] = make_opcode_spec(
    "apan_phase",
    Cakewalk,
    Float,
    Some(0.0),
    Some(180.0),
    [],
    false,
  )
  table["apan_phase_onccN"] = make_opcode_spec(
    "apan_phase_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["apan_waveform"] = make_opcode_spec(
    "apan_waveform",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["apan_wet"] = make_opcode_spec(
    "apan_wet",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["apan_wet_onccN"] = make_opcode_spec(
    "apan_wet_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["bend_down"] = make_opcode_spec(
    "bend_down",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["bend_smooth"] = make_opcode_spec(
    "bend_smooth",
    V2,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["bend_step"] = make_opcode_spec(
    "bend_step",
    V1,
    Integer,
    Some(1.0),
    Some(1200.0),
    [],
    false,
  )
  table["bend_stepdown"] = make_opcode_spec(
    "bend_stepdown",
    V2,
    Integer,
    Some(1.0),
    Some(1200.0),
    [],
    false,
  )
  table["bend_stepup"] = make_opcode_spec(
    "bend_stepup",
    V2,
    Integer,
    Some(1.0),
    Some(1200.0),
    [],
    false,
  )
  table["bend_up"] = make_opcode_spec(
    "bend_up",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["benddown"] = make_opcode_spec(
    "benddown",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["bendstep"] = make_opcode_spec(
    "bendstep",
    V1,
    Integer,
    Some(1.0),
    Some(1200.0),
    [],
    false,
  )
  table["bendup"] = make_opcode_spec(
    "bendup",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["bitred"] = make_opcode_spec(
    "bitred",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["bitred_curveccN"] = make_opcode_spec(
    "bitred_curveccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["bitred_onccN"] = make_opcode_spec(
    "bitred_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["bitred_smoothccN"] = make_opcode_spec(
    "bitred_smoothccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["bitred_stepccN"] = make_opcode_spec(
    "bitred_stepccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["bus"] = make_opcode_spec(
    "bus",
    V2,
    Text,
    None,
    None,
    [
      "main", "aux1", "aux2", "aux3", "aux4", "aux5", "aux6", "aux7", "aux8", "fx1",
      "fx2", "fx3", "fx4", "midi",
    ],
    false,
  )
  table["bypass_onccN"] = make_opcode_spec(
    "bypass_onccN",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["comp_attack"] = make_opcode_spec(
    "comp_attack",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["comp_gain"] = make_opcode_spec(
    "comp_gain",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["comp_ratio"] = make_opcode_spec(
    "comp_ratio",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["comp_release"] = make_opcode_spec(
    "comp_release",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["comp_stlink"] = make_opcode_spec(
    "comp_stlink",
    Cakewalk,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["comp_threshold"] = make_opcode_spec(
    "comp_threshold",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["count"] = make_opcode_spec(
    "count",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["curve_index"] = make_opcode_spec(
    "curve_index",
    Aria,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["cutoff"] = make_opcode_spec(
    "cutoff",
    V1,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["cutoff2"] = make_opcode_spec(
    "cutoff2",
    V2,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["cutoff2_ccN"] = make_opcode_spec(
    "cutoff2_ccN",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["cutoff2_chanaft"] = make_opcode_spec(
    "cutoff2_chanaft",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["cutoff2_curveccN"] = make_opcode_spec(
    "cutoff2_curveccN",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["cutoff2_onccN"] = make_opcode_spec(
    "cutoff2_onccN",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["cutoff2_polyaft"] = make_opcode_spec(
    "cutoff2_polyaft",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["cutoff2_random"] = make_opcode_spec(
    "cutoff2_random",
    Aria,
    Integer,
    Some(0.0),
    Some(9600.0),
    [],
    false,
  )
  table["cutoff2_smoothccN"] = make_opcode_spec(
    "cutoff2_smoothccN",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["cutoff2_stepccN"] = make_opcode_spec(
    "cutoff2_stepccN",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["cutoff_ccN"] = make_opcode_spec(
    "cutoff_ccN",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["cutoff_chanaft"] = make_opcode_spec(
    "cutoff_chanaft",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["cutoff_curveccN"] = make_opcode_spec(
    "cutoff_curveccN",
    V2,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["cutoff_onccN"] = make_opcode_spec(
    "cutoff_onccN",
    V2,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["cutoff_polyaft"] = make_opcode_spec(
    "cutoff_polyaft",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["cutoff_random"] = make_opcode_spec(
    "cutoff_random",
    V2,
    Integer,
    Some(0.0),
    Some(9600.0),
    [],
    false,
  )
  table["cutoff_smoothccN"] = make_opcode_spec(
    "cutoff_smoothccN",
    V2,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["cutoff_stepccN"] = make_opcode_spec(
    "cutoff_stepccN",
    V2,
    Integer,
    Some(0.0),
    None,
    [],
    false,
  )
  table["decim"] = make_opcode_spec(
    "decim",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["decim_curveccN"] = make_opcode_spec(
    "decim_curveccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["decim_onccN"] = make_opcode_spec(
    "decim_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["decim_smoothccN"] = make_opcode_spec(
    "decim_smoothccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["decim_stepccN"] = make_opcode_spec(
    "decim_stepccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["default_path"] = make_opcode_spec(
    "default_path",
    V2,
    Text,
    None,
    None,
    [],
    false,
  )
  table["delay"] = make_opcode_spec(
    "delay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_beats"] = make_opcode_spec(
    "delay_beats",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["delay_beats_curveccN"] = make_opcode_spec(
    "delay_beats_curveccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_beats_onccN"] = make_opcode_spec(
    "delay_beats_onccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_beats_random"] = make_opcode_spec(
    "delay_beats_random",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["delay_ccN"] = make_opcode_spec(
    "delay_ccN",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_curveccN"] = make_opcode_spec(
    "delay_curveccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_cutoff"] = make_opcode_spec(
    "delay_cutoff",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["delay_cutoff_onccN"] = make_opcode_spec(
    "delay_cutoff_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_damphi"] = make_opcode_spec(
    "delay_damphi",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_damphi_onccN"] = make_opcode_spec(
    "delay_damphi_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_damplo"] = make_opcode_spec(
    "delay_damplo",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_damplo_onccN"] = make_opcode_spec(
    "delay_damplo_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_dry"] = make_opcode_spec(
    "delay_dry",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_dry_onccN"] = make_opcode_spec(
    "delay_dry_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_feedback"] = make_opcode_spec(
    "delay_feedback",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_feedback_onccN"] = make_opcode_spec(
    "delay_feedback_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_filter"] = make_opcode_spec(
    "delay_filter",
    Cakewalk,
    Text,
    None,
    None,
    [],
    false,
  )
  table["delay_input"] = make_opcode_spec(
    "delay_input",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_input_onccN"] = make_opcode_spec(
    "delay_input_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_levelc"] = make_opcode_spec(
    "delay_levelc",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_levell"] = make_opcode_spec(
    "delay_levell",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_levelr"] = make_opcode_spec(
    "delay_levelr",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_lfofreq"] = make_opcode_spec(
    "delay_lfofreq",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["delay_lfofreq_onccN"] = make_opcode_spec(
    "delay_lfofreq_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_moddepth"] = make_opcode_spec(
    "delay_moddepth",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_moddepth_onccN"] = make_opcode_spec(
    "delay_moddepth_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_mode"] = make_opcode_spec(
    "delay_mode",
    Cakewalk,
    Text,
    None,
    None,
    [
      "detune", "chorus", "cross", "flanger", "lrc", "mod", "multimod", "panning",
      "ping", "rlc", "stereo", "tlcr",
    ],
    false,
  )
  table["delay_onccN"] = make_opcode_spec(
    "delay_onccN",
    V2,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_panc"] = make_opcode_spec(
    "delay_panc",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_panc_onccN"] = make_opcode_spec(
    "delay_panc_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_panl"] = make_opcode_spec(
    "delay_panl",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_panl_onccN"] = make_opcode_spec(
    "delay_panl_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_panr"] = make_opcode_spec(
    "delay_panr",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_panr_onccN"] = make_opcode_spec(
    "delay_panr_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_random"] = make_opcode_spec(
    "delay_random",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_resonance"] = make_opcode_spec(
    "delay_resonance",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_resonance_onccN"] = make_opcode_spec(
    "delay_resonance_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_samples"] = make_opcode_spec(
    "delay_samples",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["delay_samples_onccN"] = make_opcode_spec(
    "delay_samples_onccN",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["delay_spread"] = make_opcode_spec(
    "delay_spread",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_spread_onccN"] = make_opcode_spec(
    "delay_spread_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_syncc_onccN"] = make_opcode_spec(
    "delay_syncc_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_syncl_onccN"] = make_opcode_spec(
    "delay_syncl_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_syncr_onccN"] = make_opcode_spec(
    "delay_syncr_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_time_tap"] = make_opcode_spec(
    "delay_time_tap",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_timec"] = make_opcode_spec(
    "delay_timec",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_timec_onccN"] = make_opcode_spec(
    "delay_timec_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_timel"] = make_opcode_spec(
    "delay_timel",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_timel_onccN"] = make_opcode_spec(
    "delay_timel_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_timer"] = make_opcode_spec(
    "delay_timer",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_timer_onccN"] = make_opcode_spec(
    "delay_timer_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["delay_wet"] = make_opcode_spec(
    "delay_wet",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["delay_wet_onccN"] = make_opcode_spec(
    "delay_wet_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["direction"] = make_opcode_spec(
    "direction",
    V2,
    Text,
    None,
    None,
    ["forward", "reverse"],
    false,
  )
  table["directtomain"] = make_opcode_spec(
    "directtomain",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["disto_depth"] = make_opcode_spec(
    "disto_depth",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["disto_depth_onccN"] = make_opcode_spec(
    "disto_depth_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["disto_dry"] = make_opcode_spec(
    "disto_dry",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["disto_dry_onccN"] = make_opcode_spec(
    "disto_dry_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["disto_stages"] = make_opcode_spec(
    "disto_stages",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["disto_tone"] = make_opcode_spec(
    "disto_tone",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["disto_tone_onccN"] = make_opcode_spec(
    "disto_tone_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["disto_wet"] = make_opcode_spec(
    "disto_wet",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["disto_wet_onccN"] = make_opcode_spec(
    "disto_wet_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["dsp_order"] = make_opcode_spec(
    "dsp_order",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(14.0),
    [],
    false,
  )
  table["effect1"] = make_opcode_spec(
    "effect1",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["effect2"] = make_opcode_spec(
    "effect2",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["effect3"] = make_opcode_spec(
    "effect3",
    V2,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["effect4"] = make_opcode_spec(
    "effect4",
    V2,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["egN_ampeg"] = make_opcode_spec(
    "egN_ampeg",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_amplitude"] = make_opcode_spec(
    "egN_amplitude",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_amplitude_onccX"] = make_opcode_spec(
    "egN_amplitude_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_bitred"] = make_opcode_spec(
    "egN_bitred",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_bitred_onccX"] = make_opcode_spec(
    "egN_bitred_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_curveX"] = make_opcode_spec(
    "egN_curveX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_cutoff"] = make_opcode_spec(
    "egN_cutoff",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_cutoff2"] = make_opcode_spec(
    "egN_cutoff2",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_cutoff2_onccX"] = make_opcode_spec(
    "egN_cutoff2_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_cutoff_onccX"] = make_opcode_spec(
    "egN_cutoff_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_decim"] = make_opcode_spec(
    "egN_decim",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_decim_onccX"] = make_opcode_spec(
    "egN_decim_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_depth_lfoX"] = make_opcode_spec(
    "egN_depth_lfoX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_depthadd_lfoX"] = make_opcode_spec(
    "egN_depthadd_lfoX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_driveshape"] = make_opcode_spec(
    "egN_driveshape",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_driveshape_onccX"] = make_opcode_spec(
    "egN_driveshape_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_eqXbw"] = make_opcode_spec(
    "egN_eqXbw",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_eqXbw_onccY"] = make_opcode_spec(
    "egN_eqXbw_onccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_eqXfreq"] = make_opcode_spec(
    "egN_eqXfreq",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_eqXfreq_onccY"] = make_opcode_spec(
    "egN_eqXfreq_onccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_eqXgain"] = make_opcode_spec(
    "egN_eqXgain",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_eqXgain_onccY"] = make_opcode_spec(
    "egN_eqXgain_onccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_freq_lfoX"] = make_opcode_spec(
    "egN_freq_lfoX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_levelX"] = make_opcode_spec(
    "egN_levelX",
    V2,
    Float,
    Some(-1.0),
    Some(1.0),
    [],
    false,
  )
  table["egN_levelX_onccY"] = make_opcode_spec(
    "egN_levelX_onccY",
    V2,
    Float,
    Some(-1.0),
    Some(1.0),
    [],
    false,
  )
  table["egN_loop"] = make_opcode_spec(
    "egN_loop",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_loop_count"] = make_opcode_spec(
    "egN_loop_count",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_noiselevel"] = make_opcode_spec(
    "egN_noiselevel",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_noiselevel_onccX"] = make_opcode_spec(
    "egN_noiselevel_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_noisestep"] = make_opcode_spec(
    "egN_noisestep",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_noisestep_onccX"] = make_opcode_spec(
    "egN_noisestep_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_noisetone"] = make_opcode_spec(
    "egN_noisetone",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_noisetone_onccX"] = make_opcode_spec(
    "egN_noisetone_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_pan"] = make_opcode_spec("egN_pan", V2, Any, None, None, [], false)
  table["egN_pan_curve"] = make_opcode_spec(
    "egN_pan_curve",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_pan_curveccX"] = make_opcode_spec(
    "egN_pan_curveccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_pan_onccX"] = make_opcode_spec(
    "egN_pan_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_pitch"] = make_opcode_spec(
    "egN_pitch",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_pitch_onccX"] = make_opcode_spec(
    "egN_pitch_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_points"] = make_opcode_spec(
    "egN_points",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_rectify"] = make_opcode_spec(
    "egN_rectify",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_rectify_onccX"] = make_opcode_spec(
    "egN_rectify_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_resonance"] = make_opcode_spec(
    "egN_resonance",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_resonance2"] = make_opcode_spec(
    "egN_resonance2",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_resonance2_onccX"] = make_opcode_spec(
    "egN_resonance2_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_resonance_onccX"] = make_opcode_spec(
    "egN_resonance_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_ringmod"] = make_opcode_spec(
    "egN_ringmod",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_ringmod_onccX"] = make_opcode_spec(
    "egN_ringmod_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_shapeX"] = make_opcode_spec(
    "egN_shapeX",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["egN_sustain"] = make_opcode_spec(
    "egN_sustain",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_timeX"] = make_opcode_spec(
    "egN_timeX",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["egN_timeX_onccY"] = make_opcode_spec(
    "egN_timeX_onccY",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["egN_volume"] = make_opcode_spec(
    "egN_volume",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_volume_onccX"] = make_opcode_spec(
    "egN_volume_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_width"] = make_opcode_spec(
    "egN_width",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["egN_width_onccX"] = make_opcode_spec(
    "egN_width_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["end"] = make_opcode_spec(
    "end",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["eqN_bw"] = make_opcode_spec(
    "eqN_bw",
    V1,
    Float,
    Some(0.001),
    Some(4.0),
    [],
    false,
  )
  table["eqN_bw_onccX"] = make_opcode_spec(
    "eqN_bw_onccX",
    V2,
    Float,
    Some(-4.0),
    Some(4.0),
    [],
    false,
  )
  table["eqN_bwccX"] = make_opcode_spec(
    "eqN_bwccX",
    V1,
    Float,
    Some(-4.0),
    Some(4.0),
    [],
    false,
  )
  table["eqN_dynamic"] = make_opcode_spec(
    "eqN_dynamic",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["eqN_freq"] = make_opcode_spec(
    "eqN_freq",
    V1,
    Float,
    Some(0.0),
    Some(30000.0),
    [],
    false,
  )
  table["eqN_freq_onccX"] = make_opcode_spec(
    "eqN_freq_onccX",
    V2,
    Float,
    Some(-30000.0),
    Some(30000.0),
    [],
    false,
  )
  table["eqN_freqccX"] = make_opcode_spec(
    "eqN_freqccX",
    V1,
    Float,
    Some(-30000.0),
    Some(30000.0),
    [],
    false,
  )
  table["eqN_gain"] = make_opcode_spec(
    "eqN_gain",
    V1,
    Float,
    Some(-96.0),
    Some(24.0),
    [],
    false,
  )
  table["eqN_gain_onccX"] = make_opcode_spec(
    "eqN_gain_onccX",
    V2,
    Float,
    Some(-96.0),
    Some(24.0),
    [],
    false,
  )
  table["eqN_gainccX"] = make_opcode_spec(
    "eqN_gainccX",
    V1,
    Float,
    Some(-96.0),
    Some(24.0),
    [],
    false,
  )
  table["eqN_type"] = make_opcode_spec(
    "eqN_type",
    V2,
    Text,
    None,
    None,
    ["peak", "lshelf", "hshelf"],
    false,
  )
  table["eqN_vel2freq"] = make_opcode_spec(
    "eqN_vel2freq",
    V1,
    Float,
    Some(-30000.0),
    Some(30000.0),
    [],
    false,
  )
  table["eqN_vel2gain"] = make_opcode_spec(
    "eqN_vel2gain",
    V1,
    Float,
    Some(-96.0),
    Some(24.0),
    [],
    false,
  )
  table["eq_bw"] = make_opcode_spec(
    "eq_bw",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["eq_bw_onccN"] = make_opcode_spec(
    "eq_bw_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["eq_freq"] = make_opcode_spec(
    "eq_freq",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["eq_freq_onccN"] = make_opcode_spec(
    "eq_freq_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["eq_gain"] = make_opcode_spec(
    "eq_gain",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["eq_gain_onccN"] = make_opcode_spec(
    "eq_gain_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["eq_type"] = make_opcode_spec(
    "eq_type",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["fil2_gain"] = make_opcode_spec(
    "fil2_gain",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["fil2_gain_onccN"] = make_opcode_spec(
    "fil2_gain_onccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["fil2_keycenter"] = make_opcode_spec(
    "fil2_keycenter",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["fil2_keytrack"] = make_opcode_spec(
    "fil2_keytrack",
    V2,
    Integer,
    Some(0.0),
    Some(1200.0),
    [],
    false,
  )
  table["fil2_type"] = make_opcode_spec(
    "fil2_type",
    V2,
    Text,
    None,
    None,
    [
      "lpf_1p", "hpf_1p", "lpf_2p", "hpf_2p", "bpf_2p", "brf_2p", "bpf_1p", "brf_1p",
      "apf_1p", "lpf_2p_sv", "hpf_2p_sv", "bpf_2p_sv", "brf_2p_sv", "pkf_2p", "lpf_4p",
      "hpf_4p", "lpf_6p", "hpf_6p", "comb", "pink", "lsh", "hsh", "peq",
    ],
    false,
  )
  table["fil2_veltrack"] = make_opcode_spec(
    "fil2_veltrack",
    V2,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["fil_attack"] = make_opcode_spec(
    "fil_attack",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_decay"] = make_opcode_spec(
    "fil_decay",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_delay"] = make_opcode_spec(
    "fil_delay",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_depth"] = make_opcode_spec(
    "fil_depth",
    Cakewalk,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["fil_gain"] = make_opcode_spec(
    "fil_gain",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["fil_gain_onccN"] = make_opcode_spec(
    "fil_gain_onccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["fil_hold"] = make_opcode_spec(
    "fil_hold",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_keycenter"] = make_opcode_spec(
    "fil_keycenter",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["fil_keytrack"] = make_opcode_spec(
    "fil_keytrack",
    V1,
    Integer,
    Some(0.0),
    Some(1200.0),
    [],
    false,
  )
  table["fil_random"] = make_opcode_spec(
    "fil_random",
    V1,
    Integer,
    Some(0.0),
    Some(9600.0),
    [],
    false,
  )
  table["fil_release"] = make_opcode_spec(
    "fil_release",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_sustain"] = make_opcode_spec(
    "fil_sustain",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_type"] = make_opcode_spec(
    "fil_type",
    V1,
    Text,
    None,
    None,
    [
      "lpf_1p", "hpf_1p", "lpf_2p", "hpf_2p", "bpf_2p", "brf_2p", "bpf_1p", "brf_1p",
      "apf_1p", "lpf_2p_sv", "hpf_2p_sv", "bpf_2p_sv", "brf_2p_sv", "pkf_2p", "lpf_4p",
      "hpf_4p", "lpf_6p", "hpf_6p", "comb", "pink", "lsh", "hsh", "peq",
    ],
    false,
  )
  table["fil_vel2attack"] = make_opcode_spec(
    "fil_vel2attack",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_vel2decay"] = make_opcode_spec(
    "fil_vel2decay",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_vel2delay"] = make_opcode_spec(
    "fil_vel2delay",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_vel2depth"] = make_opcode_spec(
    "fil_vel2depth",
    Cakewalk,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["fil_vel2hold"] = make_opcode_spec(
    "fil_vel2hold",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_vel2release"] = make_opcode_spec(
    "fil_vel2release",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_vel2sustain"] = make_opcode_spec(
    "fil_vel2sustain",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fil_veltrack"] = make_opcode_spec(
    "fil_veltrack",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["fileg_attack"] = make_opcode_spec(
    "fileg_attack",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_attack_onccN"] = make_opcode_spec(
    "fileg_attack_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_attack_shape"] = make_opcode_spec(
    "fileg_attack_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["fileg_attackccN"] = make_opcode_spec(
    "fileg_attackccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_decay"] = make_opcode_spec(
    "fileg_decay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_decay_onccN"] = make_opcode_spec(
    "fileg_decay_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_decay_shape"] = make_opcode_spec(
    "fileg_decay_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["fileg_decay_zero"] = make_opcode_spec(
    "fileg_decay_zero",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["fileg_decayccN"] = make_opcode_spec(
    "fileg_decayccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_delay"] = make_opcode_spec(
    "fileg_delay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_delay_onccN"] = make_opcode_spec(
    "fileg_delay_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_delayccN"] = make_opcode_spec(
    "fileg_delayccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_depth"] = make_opcode_spec(
    "fileg_depth",
    V1,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["fileg_depth_onccN"] = make_opcode_spec(
    "fileg_depth_onccN",
    Aria,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["fileg_depthccN"] = make_opcode_spec(
    "fileg_depthccN",
    Aria,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["fileg_dynamic"] = make_opcode_spec(
    "fileg_dynamic",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["fileg_hold"] = make_opcode_spec(
    "fileg_hold",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_hold_onccN"] = make_opcode_spec(
    "fileg_hold_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_holdccN"] = make_opcode_spec(
    "fileg_holdccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_release"] = make_opcode_spec(
    "fileg_release",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_release_onccN"] = make_opcode_spec(
    "fileg_release_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_release_shape"] = make_opcode_spec(
    "fileg_release_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["fileg_release_zero"] = make_opcode_spec(
    "fileg_release_zero",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["fileg_releaseccN"] = make_opcode_spec(
    "fileg_releaseccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_start"] = make_opcode_spec(
    "fileg_start",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_start_onccN"] = make_opcode_spec(
    "fileg_start_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_startccN"] = make_opcode_spec(
    "fileg_startccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_sustain"] = make_opcode_spec(
    "fileg_sustain",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_sustain_onccN"] = make_opcode_spec(
    "fileg_sustain_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_sustainccN"] = make_opcode_spec(
    "fileg_sustainccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_vel2attack"] = make_opcode_spec(
    "fileg_vel2attack",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_vel2decay"] = make_opcode_spec(
    "fileg_vel2decay",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_vel2delay"] = make_opcode_spec(
    "fileg_vel2delay",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_vel2depth"] = make_opcode_spec(
    "fileg_vel2depth",
    V1,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["fileg_vel2hold"] = make_opcode_spec(
    "fileg_vel2hold",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_vel2release"] = make_opcode_spec(
    "fileg_vel2release",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fileg_vel2sustain"] = make_opcode_spec(
    "fileg_vel2sustain",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["fillfo_delay"] = make_opcode_spec(
    "fillfo_delay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fillfo_depth"] = make_opcode_spec(
    "fillfo_depth",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["fillfo_depth_onccN"] = make_opcode_spec(
    "fillfo_depth_onccN",
    V2,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["fillfo_depthccN"] = make_opcode_spec(
    "fillfo_depthccN",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["fillfo_depthchanaft"] = make_opcode_spec(
    "fillfo_depthchanaft",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["fillfo_depthpolyaft"] = make_opcode_spec(
    "fillfo_depthpolyaft",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["fillfo_fade"] = make_opcode_spec(
    "fillfo_fade",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fillfo_freq"] = make_opcode_spec(
    "fillfo_freq",
    V1,
    Float,
    Some(0.0),
    Some(20.0),
    [],
    false,
  )
  table["fillfo_freqccN"] = make_opcode_spec(
    "fillfo_freqccN",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["fillfo_freqchanaft"] = make_opcode_spec(
    "fillfo_freqchanaft",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["fillfo_freqpolyaft"] = make_opcode_spec(
    "fillfo_freqpolyaft",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["filter_cutoff"] = make_opcode_spec(
    "filter_cutoff",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["filter_cutoff_onccN"] = make_opcode_spec(
    "filter_cutoff_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["filter_resonance"] = make_opcode_spec(
    "filter_resonance",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["filter_resonance_onccN"] = make_opcode_spec(
    "filter_resonance_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["filter_type"] = make_opcode_spec(
    "filter_type",
    Cakewalk,
    Text,
    None,
    None,
    [],
    false,
  )
  table["filtype"] = make_opcode_spec(
    "filtype",
    V1,
    Text,
    None,
    None,
    [
      "lpf_1p", "hpf_1p", "lpf_2p", "hpf_2p", "bpf_2p", "brf_2p", "bpf_1p", "brf_1p",
      "apf_1p", "lpf_2p_sv", "hpf_2p_sv", "bpf_2p_sv", "brf_2p_sv", "pkf_2p", "lpf_4p",
      "hpf_4p", "lpf_6p", "hpf_6p", "comb", "pink", "lsh", "hsh", "peq",
    ],
    false,
  )
  table["fxNtomain"] = make_opcode_spec(
    "fxNtomain",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["fxNtomix"] = make_opcode_spec(
    "fxNtomix",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["gain_ccN"] = make_opcode_spec(
    "gain_ccN",
    V1,
    Float,
    Some(-144.0),
    Some(48.0),
    [],
    false,
  )
  table["gain_onccN"] = make_opcode_spec(
    "gain_onccN",
    V2,
    Float,
    Some(-144.0),
    Some(48.0),
    [],
    false,
  )
  table["gain_random"] = make_opcode_spec(
    "gain_random",
    Cakewalk,
    Float,
    Some(0.0),
    Some(24.0),
    [],
    false,
  )
  table["gate_attack"] = make_opcode_spec(
    "gate_attack",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["gate_onccN"] = make_opcode_spec(
    "gate_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["gate_release"] = make_opcode_spec(
    "gate_release",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["gate_stlink"] = make_opcode_spec(
    "gate_stlink",
    Cakewalk,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["gate_threshold"] = make_opcode_spec(
    "gate_threshold",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["global_amplitude"] = make_opcode_spec(
    "global_amplitude",
    Aria,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["global_label"] = make_opcode_spec(
    "global_label",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["global_tune"] = make_opcode_spec(
    "global_tune",
    Aria,
    Integer,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["global_volume"] = make_opcode_spec(
    "global_volume",
    Aria,
    Float,
    Some(-144.0),
    Some(6.0),
    [],
    false,
  )
  table["group"] = make_opcode_spec(
    "group",
    V1,
    Integer,
    Some(-2147483648.0),
    Some(2147483647.0),
    [],
    false,
  )
  table["group_amplitude"] = make_opcode_spec(
    "group_amplitude",
    Aria,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["group_label"] = make_opcode_spec(
    "group_label",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["group_tune"] = make_opcode_spec(
    "group_tune",
    Aria,
    Integer,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["group_volume"] = make_opcode_spec(
    "group_volume",
    Aria,
    Float,
    Some(-144.0),
    Some(6.0),
    [],
    false,
  )
  table["hibend"] = make_opcode_spec(
    "hibend",
    V1,
    Integer,
    Some(-8192.0),
    Some(8192.0),
    [],
    false,
  )
  table["hibpm"] = make_opcode_spec(
    "hibpm",
    V1,
    Float,
    Some(0.0),
    Some(500.0),
    [],
    false,
  )
  table["hiccN"] = make_opcode_spec(
    "hiccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["hichan"] = make_opcode_spec(
    "hichan",
    V1,
    Integer,
    Some(1.0),
    Some(16.0),
    [],
    false,
  )
  table["hichanaft"] = make_opcode_spec(
    "hichanaft",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["hihdccN"] = make_opcode_spec(
    "hihdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["hikey"] = make_opcode_spec(
    "hikey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["hint_*"] = make_opcode_spec("hint_*", Aria, Any, None, None, [], false)
  table["hipolyaft"] = make_opcode_spec(
    "hipolyaft",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["hiprog"] = make_opcode_spec(
    "hiprog",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["hirand"] = make_opcode_spec(
    "hirand",
    V1,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["hitimer"] = make_opcode_spec(
    "hitimer",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["hivel"] = make_opcode_spec(
    "hivel",
    V1,
    Integer,
    Some(1.0),
    Some(127.0),
    [],
    false,
  )
  table["image"] = make_opcode_spec(
    "image",
    Cakewalk,
    Text,
    None,
    None,
    [],
    false,
  )
  table["internal"] = make_opcode_spec(
    "internal",
    Cakewalk,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["key"] = make_opcode_spec(
    "key",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["label_ccN"] = make_opcode_spec(
    "label_ccN",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["label_keyN"] = make_opcode_spec(
    "label_keyN",
    Sfizz,
    Text,
    None,
    None,
    [],
    false,
  )
  table["lfoN_amplitude"] = make_opcode_spec(
    "lfoN_amplitude",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_amplitude_onccX"] = make_opcode_spec(
    "lfoN_amplitude_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_amplitude_smoothccX"] = make_opcode_spec(
    "lfoN_amplitude_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_amplitude_stepccX"] = make_opcode_spec(
    "lfoN_amplitude_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_bitred"] = make_opcode_spec(
    "lfoN_bitred",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_bitred_onccX"] = make_opcode_spec(
    "lfoN_bitred_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_bitred_smoothccX"] = make_opcode_spec(
    "lfoN_bitred_smoothccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_bitred_stepccX"] = make_opcode_spec(
    "lfoN_bitred_stepccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_count"] = make_opcode_spec(
    "lfoN_count",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff"] = make_opcode_spec(
    "lfoN_cutoff",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff2"] = make_opcode_spec(
    "lfoN_cutoff2",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff2_onccX"] = make_opcode_spec(
    "lfoN_cutoff2_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff2_smoothccX"] = make_opcode_spec(
    "lfoN_cutoff2_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff2_stepccX"] = make_opcode_spec(
    "lfoN_cutoff2_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff_onccX"] = make_opcode_spec(
    "lfoN_cutoff_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff_smoothccX"] = make_opcode_spec(
    "lfoN_cutoff_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_cutoff_stepccX"] = make_opcode_spec(
    "lfoN_cutoff_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_decim"] = make_opcode_spec(
    "lfoN_decim",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_decim_onccX"] = make_opcode_spec(
    "lfoN_decim_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_decim_smoothccX"] = make_opcode_spec(
    "lfoN_decim_smoothccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_decim_stepccX"] = make_opcode_spec(
    "lfoN_decim_stepccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_delay"] = make_opcode_spec(
    "lfoN_delay",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_delay_onccX"] = make_opcode_spec(
    "lfoN_delay_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_depth_lfoX"] = make_opcode_spec(
    "lfoN_depth_lfoX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_depthadd_lfoX"] = make_opcode_spec(
    "lfoN_depthadd_lfoX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_drive"] = make_opcode_spec(
    "lfoN_drive",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_drive_onccX"] = make_opcode_spec(
    "lfoN_drive_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_drive_smoothccX"] = make_opcode_spec(
    "lfoN_drive_smoothccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_drive_stepccX"] = make_opcode_spec(
    "lfoN_drive_stepccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXbw"] = make_opcode_spec(
    "lfoN_eqXbw",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXbw_onccY"] = make_opcode_spec(
    "lfoN_eqXbw_onccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXbw_smoothccY"] = make_opcode_spec(
    "lfoN_eqXbw_smoothccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXbw_stepccY"] = make_opcode_spec(
    "lfoN_eqXbw_stepccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXfreq"] = make_opcode_spec(
    "lfoN_eqXfreq",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXfreq_onccY"] = make_opcode_spec(
    "lfoN_eqXfreq_onccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXfreq_smoothccY"] = make_opcode_spec(
    "lfoN_eqXfreq_smoothccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXfreq_stepccY"] = make_opcode_spec(
    "lfoN_eqXfreq_stepccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXgain"] = make_opcode_spec(
    "lfoN_eqXgain",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXgain_onccY"] = make_opcode_spec(
    "lfoN_eqXgain_onccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXgain_smoothccY"] = make_opcode_spec(
    "lfoN_eqXgain_smoothccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_eqXgain_stepccY"] = make_opcode_spec(
    "lfoN_eqXgain_stepccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_fade"] = make_opcode_spec(
    "lfoN_fade",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_fade_onccX"] = make_opcode_spec(
    "lfoN_fade_onccX",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_freq"] = make_opcode_spec(
    "lfoN_freq",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_freq_lfoX"] = make_opcode_spec(
    "lfoN_freq_lfoX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_freq_lfoX_onccY"] = make_opcode_spec(
    "lfoN_freq_lfoX_onccY",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_freq_onccX"] = make_opcode_spec(
    "lfoN_freq_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_freq_smoothccX"] = make_opcode_spec(
    "lfoN_freq_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_freq_stepccX"] = make_opcode_spec(
    "lfoN_freq_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noiselevel"] = make_opcode_spec(
    "lfoN_noiselevel",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noiselevel_onccX"] = make_opcode_spec(
    "lfoN_noiselevel_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noiselevel_smoothccX"] = make_opcode_spec(
    "lfoN_noiselevel_smoothccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noiselevel_stepccX"] = make_opcode_spec(
    "lfoN_noiselevel_stepccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisestep"] = make_opcode_spec(
    "lfoN_noisestep",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisestep_onccX"] = make_opcode_spec(
    "lfoN_noisestep_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisestep_smoothccX"] = make_opcode_spec(
    "lfoN_noisestep_smoothccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisestep_stepccX"] = make_opcode_spec(
    "lfoN_noisestep_stepccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisetone"] = make_opcode_spec(
    "lfoN_noisetone",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisetone_onccX"] = make_opcode_spec(
    "lfoN_noisetone_onccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisetone_smoothccX"] = make_opcode_spec(
    "lfoN_noisetone_smoothccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_noisetone_stepccX"] = make_opcode_spec(
    "lfoN_noisetone_stepccX",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_offset"] = make_opcode_spec(
    "lfoN_offset",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_offsetX"] = make_opcode_spec(
    "lfoN_offsetX",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pan"] = make_opcode_spec(
    "lfoN_pan",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pan_onccX"] = make_opcode_spec(
    "lfoN_pan_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pan_smoothccX"] = make_opcode_spec(
    "lfoN_pan_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pan_stepccX"] = make_opcode_spec(
    "lfoN_pan_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_phase"] = make_opcode_spec(
    "lfoN_phase",
    V2,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["lfoN_phase_onccX"] = make_opcode_spec(
    "lfoN_phase_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pitch"] = make_opcode_spec(
    "lfoN_pitch",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pitch_curveccX"] = make_opcode_spec(
    "lfoN_pitch_curveccX",
    V2,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["lfoN_pitch_onccX"] = make_opcode_spec(
    "lfoN_pitch_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pitch_smoothccX"] = make_opcode_spec(
    "lfoN_pitch_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_pitch_stepccX"] = make_opcode_spec(
    "lfoN_pitch_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_ratio"] = make_opcode_spec(
    "lfoN_ratio",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_ratioX"] = make_opcode_spec(
    "lfoN_ratioX",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance"] = make_opcode_spec(
    "lfoN_resonance",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance2"] = make_opcode_spec(
    "lfoN_resonance2",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance2_onccX"] = make_opcode_spec(
    "lfoN_resonance2_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance2_smoothccX"] = make_opcode_spec(
    "lfoN_resonance2_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance2_stepccX"] = make_opcode_spec(
    "lfoN_resonance2_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance_onccX"] = make_opcode_spec(
    "lfoN_resonance_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance_smoothccX"] = make_opcode_spec(
    "lfoN_resonance_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_resonance_stepccX"] = make_opcode_spec(
    "lfoN_resonance_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_scale"] = make_opcode_spec(
    "lfoN_scale",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_scaleX"] = make_opcode_spec(
    "lfoN_scaleX",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lfoN_smooth"] = make_opcode_spec(
    "lfoN_smooth",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_smooth_onccX"] = make_opcode_spec(
    "lfoN_smooth_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_stepX"] = make_opcode_spec(
    "lfoN_stepX",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["lfoN_stepX_onccY"] = make_opcode_spec(
    "lfoN_stepX_onccY",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_steps"] = make_opcode_spec(
    "lfoN_steps",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["lfoN_volume"] = make_opcode_spec(
    "lfoN_volume",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_volume_onccX"] = make_opcode_spec(
    "lfoN_volume_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_volume_smoothccX"] = make_opcode_spec(
    "lfoN_volume_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_volume_stepccX"] = make_opcode_spec(
    "lfoN_volume_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_wave"] = make_opcode_spec(
    "lfoN_wave",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["lfoN_waveX"] = make_opcode_spec(
    "lfoN_waveX",
    Aria,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["lfoN_wave_onccX"] = make_opcode_spec(
    "lfoN_wave_onccX",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_width"] = make_opcode_spec(
    "lfoN_width",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_width_onccX"] = make_opcode_spec(
    "lfoN_width_onccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_width_smoothccX"] = make_opcode_spec(
    "lfoN_width_smoothccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["lfoN_width_stepccX"] = make_opcode_spec(
    "lfoN_width_stepccX",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["load_end"] = make_opcode_spec(
    "load_end",
    Cakewalk,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["load_mode"] = make_opcode_spec(
    "load_mode",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["load_start"] = make_opcode_spec(
    "load_start",
    Cakewalk,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["lobend"] = make_opcode_spec(
    "lobend",
    V1,
    Integer,
    Some(-8192.0),
    Some(8192.0),
    [],
    false,
  )
  table["lobpm"] = make_opcode_spec(
    "lobpm",
    V1,
    Float,
    Some(0.0),
    Some(500.0),
    [],
    false,
  )
  table["loccN"] = make_opcode_spec(
    "loccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["lochan"] = make_opcode_spec(
    "lochan",
    V1,
    Integer,
    Some(1.0),
    Some(16.0),
    [],
    false,
  )
  table["lochanaft"] = make_opcode_spec(
    "lochanaft",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["lohdccN"] = make_opcode_spec(
    "lohdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["lokey"] = make_opcode_spec(
    "lokey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["loop_count"] = make_opcode_spec(
    "loop_count",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["loop_crossfade"] = make_opcode_spec(
    "loop_crossfade",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["loop_end"] = make_opcode_spec(
    "loop_end",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["loop_length_onccN"] = make_opcode_spec(
    "loop_length_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["loop_lengthccN"] = make_opcode_spec(
    "loop_lengthccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["loop_mode"] = make_opcode_spec(
    "loop_mode",
    V1,
    Text,
    None,
    None,
    ["no_loop", "one_shot", "loop_continuous", "loop_sustain"],
    false,
  )
  table["loop_start"] = make_opcode_spec(
    "loop_start",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["loop_start_onccN"] = make_opcode_spec(
    "loop_start_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["loop_startccN"] = make_opcode_spec(
    "loop_startccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["loop_tune"] = make_opcode_spec(
    "loop_tune",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["loop_type"] = make_opcode_spec(
    "loop_type",
    V2,
    Text,
    None,
    None,
    ["forward", "backward", "alternate"],
    false,
  )
  table["loopcount"] = make_opcode_spec(
    "loopcount",
    Aria,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["loopend"] = make_opcode_spec(
    "loopend",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["loopmode"] = make_opcode_spec(
    "loopmode",
    V1,
    Text,
    None,
    None,
    ["no_loop", "one_shot", "loop_continuous", "loop_sustain"],
    false,
  )
  table["loopstart"] = make_opcode_spec(
    "loopstart",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["looptune"] = make_opcode_spec(
    "looptune",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["looptype"] = make_opcode_spec(
    "looptype",
    Aria,
    Text,
    None,
    None,
    ["forward", "backward", "alternate"],
    false,
  )
  table["lopolyaft"] = make_opcode_spec(
    "lopolyaft",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["loprog"] = make_opcode_spec(
    "loprog",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["lorand"] = make_opcode_spec(
    "lorand",
    V1,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["lotimer"] = make_opcode_spec(
    "lotimer",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["lovel"] = make_opcode_spec(
    "lovel",
    V1,
    Integer,
    Some(1.0),
    Some(127.0),
    [],
    false,
  )
  table["master_amplitude"] = make_opcode_spec(
    "master_amplitude",
    Aria,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["master_label"] = make_opcode_spec(
    "master_label",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["master_tune"] = make_opcode_spec(
    "master_tune",
    Aria,
    Integer,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["master_volume"] = make_opcode_spec(
    "master_volume",
    Aria,
    Float,
    Some(-144.0),
    Some(6.0),
    [],
    false,
  )
  table["md5"] = make_opcode_spec("md5", V2, Text, None, None, [], false)
  table["noise_filter"] = make_opcode_spec(
    "noise_filter",
    Cakewalk,
    Text,
    None,
    None,
    [
      "on", "off", "lpf_1p", "hpf_1p", "bpf_1p", "brf_1p", "apf_1p", "lpf_2p", "hpf_2p",
      "bpf_2p", "brf_2p", "pkf_2p", "lpf_4p", "hpf_4p", "lpf_6p", "hpf_6p", "comb",
      "pink",
    ],
    false,
  )
  table["noise_level"] = make_opcode_spec(
    "noise_level",
    Cakewalk,
    Float,
    Some(-96.0),
    Some(24.0),
    [],
    false,
  )
  table["noise_level_onccN"] = make_opcode_spec(
    "noise_level_onccN",
    Cakewalk,
    Float,
    Some(-96.0),
    Some(24.0),
    [],
    false,
  )
  table["noise_level_smoothccN"] = make_opcode_spec(
    "noise_level_smoothccN",
    Cakewalk,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["noise_step"] = make_opcode_spec(
    "noise_step",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["noise_step_onccN"] = make_opcode_spec(
    "noise_step_onccN",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["noise_stereo"] = make_opcode_spec(
    "noise_stereo",
    Cakewalk,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["noise_tone"] = make_opcode_spec(
    "noise_tone",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["noise_tone_onccN"] = make_opcode_spec(
    "noise_tone_onccN",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["note_offset"] = make_opcode_spec(
    "note_offset",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["note_polyphony"] = make_opcode_spec(
    "note_polyphony",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["note_selfmask"] = make_opcode_spec(
    "note_selfmask",
    V2,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["octave_offset"] = make_opcode_spec(
    "octave_offset",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["off_by"] = make_opcode_spec(
    "off_by",
    V1,
    Integer,
    Some(-2147483648.0),
    Some(2147483647.0),
    [],
    false,
  )
  table["off_curve"] = make_opcode_spec(
    "off_curve",
    Aria,
    Integer,
    Some(-2.0),
    Some(10.0),
    ["-2", "-1", "0", "1", "2", "10"],
    false,
  )
  table["off_mode"] = make_opcode_spec(
    "off_mode",
    V1,
    Text,
    None,
    None,
    ["fast", "normal", "time"],
    false,
  )
  table["off_shape"] = make_opcode_spec(
    "off_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["off_time"] = make_opcode_spec(
    "off_time",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["offby"] = make_opcode_spec(
    "offby",
    V1,
    Integer,
    Some(-2147483648.0),
    Some(2147483647.0),
    [],
    false,
  )
  table["offset"] = make_opcode_spec(
    "offset",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["offset_ccN"] = make_opcode_spec(
    "offset_ccN",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["offset_onccN"] = make_opcode_spec(
    "offset_onccN",
    V2,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["offset_random"] = make_opcode_spec(
    "offset_random",
    V1,
    Integer,
    Some(0.0),
    Some(4294967296.0),
    [],
    false,
  )
  table["on_hiccN"] = make_opcode_spec(
    "on_hiccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["on_hihdccN"] = make_opcode_spec(
    "on_hihdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["on_loccN"] = make_opcode_spec(
    "on_loccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["on_lohdccN"] = make_opcode_spec(
    "on_lohdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["oscillator"] = make_opcode_spec(
    "oscillator",
    Cakewalk,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["oscillator_detune"] = make_opcode_spec(
    "oscillator_detune",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["oscillator_detune_onccN"] = make_opcode_spec(
    "oscillator_detune_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["oscillator_mod_depth"] = make_opcode_spec(
    "oscillator_mod_depth",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["oscillator_mod_depth_onccN"] = make_opcode_spec(
    "oscillator_mod_depth_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["oscillator_mod_smoothccN"] = make_opcode_spec(
    "oscillator_mod_smoothccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["oscillator_mode"] = make_opcode_spec(
    "oscillator_mode",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(2.0),
    [],
    false,
  )
  table["oscillator_multi"] = make_opcode_spec(
    "oscillator_multi",
    Cakewalk,
    Integer,
    Some(1.0),
    Some(9.0),
    [],
    false,
  )
  table["oscillator_phase"] = make_opcode_spec(
    "oscillator_phase",
    Cakewalk,
    Float,
    Some(-1.0),
    Some(360.0),
    [],
    false,
  )
  table["oscillator_quality"] = make_opcode_spec(
    "oscillator_quality",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(3.0),
    [],
    false,
  )
  table["oscillator_table_size"] = make_opcode_spec(
    "oscillator_table_size",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["output"] = make_opcode_spec(
    "output",
    V1,
    Integer,
    Some(0.0),
    Some(1024.0),
    [],
    false,
  )
  table["pan"] = make_opcode_spec(
    "pan",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pan_ccN"] = make_opcode_spec(
    "pan_ccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["pan_curveccN"] = make_opcode_spec(
    "pan_curveccN",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["pan_keycenter"] = make_opcode_spec(
    "pan_keycenter",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["pan_keytrack"] = make_opcode_spec(
    "pan_keytrack",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pan_law"] = make_opcode_spec(
    "pan_law",
    Aria,
    Text,
    None,
    None,
    ["mma", "balance"],
    false,
  )
  table["pan_onccN"] = make_opcode_spec(
    "pan_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["pan_random"] = make_opcode_spec(
    "pan_random",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pan_smoothccN"] = make_opcode_spec(
    "pan_smoothccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["pan_stepccN"] = make_opcode_spec(
    "pan_stepccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["pan_veltrack"] = make_opcode_spec(
    "pan_veltrack",
    V2,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["param_offset"] = make_opcode_spec(
    "param_offset",
    Aria,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["phase"] = make_opcode_spec(
    "phase",
    V2,
    Text,
    None,
    None,
    ["normal", "invert"],
    false,
  )
  table["phaser_depth"] = make_opcode_spec(
    "phaser_depth",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["phaser_depth_onccN"] = make_opcode_spec(
    "phaser_depth_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["phaser_feedback"] = make_opcode_spec(
    "phaser_feedback",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["phaser_feedback_onccN"] = make_opcode_spec(
    "phaser_feedback_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["phaser_freq"] = make_opcode_spec(
    "phaser_freq",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["phaser_freq_onccN"] = make_opcode_spec(
    "phaser_freq_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["phaser_phase_onccN"] = make_opcode_spec(
    "phaser_phase_onccN",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["phaser_stages"] = make_opcode_spec(
    "phaser_stages",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["phaser_waveform"] = make_opcode_spec(
    "phaser_waveform",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["phaser_wet"] = make_opcode_spec(
    "phaser_wet",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["phaser_wet_onccN"] = make_opcode_spec(
    "phaser_wet_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["pitch"] = make_opcode_spec(
    "pitch",
    Aria,
    Integer,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_attack"] = make_opcode_spec(
    "pitch_attack",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_curveccN"] = make_opcode_spec(
    "pitch_curveccN",
    V2,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["pitch_decay"] = make_opcode_spec(
    "pitch_decay",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_delay"] = make_opcode_spec(
    "pitch_delay",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_depth"] = make_opcode_spec(
    "pitch_depth",
    Cakewalk,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["pitch_hold"] = make_opcode_spec(
    "pitch_hold",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_keycenter"] = make_opcode_spec(
    "pitch_keycenter",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["pitch_keytrack"] = make_opcode_spec(
    "pitch_keytrack",
    V1,
    Integer,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["pitch_onccN"] = make_opcode_spec(
    "pitch_onccN",
    V2,
    Any,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["pitch_random"] = make_opcode_spec(
    "pitch_random",
    V1,
    Integer,
    Some(0.0),
    Some(9600.0),
    [],
    false,
  )
  table["pitch_release"] = make_opcode_spec(
    "pitch_release",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_smoothccN"] = make_opcode_spec(
    "pitch_smoothccN",
    V2,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["pitch_stepccN"] = make_opcode_spec(
    "pitch_stepccN",
    V2,
    Any,
    Some(0.0),
    None,
    [],
    false,
  )
  table["pitch_sustain"] = make_opcode_spec(
    "pitch_sustain",
    Cakewalk,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_vel2attack"] = make_opcode_spec(
    "pitch_vel2attack",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_vel2decay"] = make_opcode_spec(
    "pitch_vel2decay",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_vel2delay"] = make_opcode_spec(
    "pitch_vel2delay",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_vel2depth"] = make_opcode_spec(
    "pitch_vel2depth",
    Cakewalk,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["pitch_vel2hold"] = make_opcode_spec(
    "pitch_vel2hold",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_vel2release"] = make_opcode_spec(
    "pitch_vel2release",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_vel2sustain"] = make_opcode_spec(
    "pitch_vel2sustain",
    Cakewalk,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitch_veltrack"] = make_opcode_spec(
    "pitch_veltrack",
    V1,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["pitcheg_attack"] = make_opcode_spec(
    "pitcheg_attack",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_attack_onccN"] = make_opcode_spec(
    "pitcheg_attack_onccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["pitcheg_attack_shape"] = make_opcode_spec(
    "pitcheg_attack_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["pitcheg_decay"] = make_opcode_spec(
    "pitcheg_decay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_decay_onccN"] = make_opcode_spec(
    "pitcheg_decay_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_decay_shape"] = make_opcode_spec(
    "pitcheg_decay_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["pitcheg_decay_zero"] = make_opcode_spec(
    "pitcheg_decay_zero",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["pitcheg_delay"] = make_opcode_spec(
    "pitcheg_delay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_delay_onccN"] = make_opcode_spec(
    "pitcheg_delay_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_depth"] = make_opcode_spec(
    "pitcheg_depth",
    V1,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["pitcheg_depth_onccN"] = make_opcode_spec(
    "pitcheg_depth_onccN",
    Aria,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["pitcheg_depthccN"] = make_opcode_spec(
    "pitcheg_depthccN",
    Aria,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["pitcheg_dynamic"] = make_opcode_spec(
    "pitcheg_dynamic",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["pitcheg_hold"] = make_opcode_spec(
    "pitcheg_hold",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_hold_onccN"] = make_opcode_spec(
    "pitcheg_hold_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_release"] = make_opcode_spec(
    "pitcheg_release",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_release_onccN"] = make_opcode_spec(
    "pitcheg_release_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_release_shape"] = make_opcode_spec(
    "pitcheg_release_shape",
    Aria,
    Float,
    None,
    None,
    [],
    false,
  )
  table["pitcheg_release_zero"] = make_opcode_spec(
    "pitcheg_release_zero",
    Aria,
    Integer,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["pitcheg_start"] = make_opcode_spec(
    "pitcheg_start",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_start_onccN"] = make_opcode_spec(
    "pitcheg_start_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_sustain"] = make_opcode_spec(
    "pitcheg_sustain",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_sustain_onccN"] = make_opcode_spec(
    "pitcheg_sustain_onccN",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_vel2attack"] = make_opcode_spec(
    "pitcheg_vel2attack",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_vel2decay"] = make_opcode_spec(
    "pitcheg_vel2decay",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_vel2delay"] = make_opcode_spec(
    "pitcheg_vel2delay",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_vel2depth"] = make_opcode_spec(
    "pitcheg_vel2depth",
    V1,
    Integer,
    Some(-12000.0),
    Some(12000.0),
    [],
    false,
  )
  table["pitcheg_vel2hold"] = make_opcode_spec(
    "pitcheg_vel2hold",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_vel2release"] = make_opcode_spec(
    "pitcheg_vel2release",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitcheg_vel2sustain"] = make_opcode_spec(
    "pitcheg_vel2sustain",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["pitchlfo_delay"] = make_opcode_spec(
    "pitchlfo_delay",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitchlfo_depth"] = make_opcode_spec(
    "pitchlfo_depth",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["pitchlfo_depth_onccN"] = make_opcode_spec(
    "pitchlfo_depth_onccN",
    V2,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["pitchlfo_depthccN"] = make_opcode_spec(
    "pitchlfo_depthccN",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["pitchlfo_depthchanaft"] = make_opcode_spec(
    "pitchlfo_depthchanaft",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["pitchlfo_depthpolyaft"] = make_opcode_spec(
    "pitchlfo_depthpolyaft",
    V1,
    Float,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["pitchlfo_fade"] = make_opcode_spec(
    "pitchlfo_fade",
    V1,
    Float,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["pitchlfo_freq"] = make_opcode_spec(
    "pitchlfo_freq",
    V1,
    Float,
    Some(0.0),
    Some(20.0),
    [],
    false,
  )
  table["pitchlfo_freqccN"] = make_opcode_spec(
    "pitchlfo_freqccN",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["pitchlfo_freqchanaft"] = make_opcode_spec(
    "pitchlfo_freqchanaft",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["pitchlfo_freqpolyaft"] = make_opcode_spec(
    "pitchlfo_freqpolyaft",
    V1,
    Float,
    Some(-200.0),
    Some(200.0),
    [],
    false,
  )
  table["polyphony"] = make_opcode_spec(
    "polyphony",
    V2,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["polyphony_group"] = make_opcode_spec(
    "polyphony_group",
    Aria,
    Integer,
    Some(-2147483648.0),
    Some(2147483647.0),
    [],
    false,
  )
  table["polyphony_stealing"] = make_opcode_spec(
    "polyphony_stealing",
    Aria,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["position"] = make_opcode_spec(
    "position",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["position_curveccN"] = make_opcode_spec(
    "position_curveccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["position_keycenter"] = make_opcode_spec(
    "position_keycenter",
    Aria,
    Any,
    None,
    None,
    [],
    true,
  )
  table["position_keytrack"] = make_opcode_spec(
    "position_keytrack",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["position_onccN"] = make_opcode_spec(
    "position_onccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["position_random"] = make_opcode_spec(
    "position_random",
    Aria,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["position_smoothccN"] = make_opcode_spec(
    "position_smoothccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["position_stepccN"] = make_opcode_spec(
    "position_stepccN",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["position_veltrack"] = make_opcode_spec(
    "position_veltrack",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["region_label"] = make_opcode_spec(
    "region_label",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["resonance"] = make_opcode_spec(
    "resonance",
    V1,
    Float,
    Some(0.0),
    Some(40.0),
    [],
    false,
  )
  table["resonance2"] = make_opcode_spec(
    "resonance2",
    V2,
    Float,
    Some(0.0),
    Some(40.0),
    [],
    false,
  )
  table["resonance2_ccN"] = make_opcode_spec(
    "resonance2_ccN",
    V2,
    Float,
    Some(0.0),
    Some(40.0),
    [],
    false,
  )
  table["resonance2_curveccN"] = make_opcode_spec(
    "resonance2_curveccN",
    V2,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["resonance2_onccN"] = make_opcode_spec(
    "resonance2_onccN",
    V2,
    Float,
    Some(0.0),
    Some(40.0),
    [],
    false,
  )
  table["resonance2_smoothccN"] = make_opcode_spec(
    "resonance2_smoothccN",
    V2,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["resonance2_stepccN"] = make_opcode_spec(
    "resonance2_stepccN",
    V2,
    Integer,
    Some(0.0),
    None,
    [],
    false,
  )
  table["resonance_ccN"] = make_opcode_spec(
    "resonance_ccN",
    V2,
    Float,
    Some(0.0),
    Some(40.0),
    [],
    false,
  )
  table["resonance_curveccN"] = make_opcode_spec(
    "resonance_curveccN",
    V2,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["resonance_onccN"] = make_opcode_spec(
    "resonance_onccN",
    V2,
    Float,
    Some(0.0),
    Some(40.0),
    [],
    false,
  )
  table["resonance_random"] = make_opcode_spec(
    "resonance_random",
    Aria,
    Float,
    Some(0.0),
    Some(40.0),
    [],
    false,
  )
  table["resonance_smoothccN"] = make_opcode_spec(
    "resonance_smoothccN",
    V2,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["resonance_stepccN"] = make_opcode_spec(
    "resonance_stepccN",
    V2,
    Integer,
    Some(0.0),
    None,
    [],
    false,
  )
  table["reverb_damp"] = make_opcode_spec(
    "reverb_damp",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["reverb_damp_onccN"] = make_opcode_spec(
    "reverb_damp_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["reverb_dry"] = make_opcode_spec(
    "reverb_dry",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["reverb_dry_onccN"] = make_opcode_spec(
    "reverb_dry_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["reverb_input"] = make_opcode_spec(
    "reverb_input",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["reverb_input_onccN"] = make_opcode_spec(
    "reverb_input_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["reverb_predelay"] = make_opcode_spec(
    "reverb_predelay",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["reverb_predelay_onccN"] = make_opcode_spec(
    "reverb_predelay_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["reverb_size"] = make_opcode_spec(
    "reverb_size",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["reverb_size_onccN"] = make_opcode_spec(
    "reverb_size_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["reverb_tone"] = make_opcode_spec(
    "reverb_tone",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["reverb_tone_onccN"] = make_opcode_spec(
    "reverb_tone_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["reverb_type"] = make_opcode_spec(
    "reverb_type",
    Cakewalk,
    Text,
    None,
    None,
    [
      "chamber", "large_hall", "large_room", "mid_hall", "mid_room", "small_hall",
      "small_room",
    ],
    false,
  )
  table["reverb_wet"] = make_opcode_spec(
    "reverb_wet",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["reverb_wet_onccN"] = make_opcode_spec(
    "reverb_wet_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["reverse_hiccN"] = make_opcode_spec(
    "reverse_hiccN",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["reverse_loccN"] = make_opcode_spec(
    "reverse_loccN",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["rt_dead"] = make_opcode_spec(
    "rt_dead",
    V2,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["rt_decay"] = make_opcode_spec(
    "rt_decay",
    V1,
    Float,
    Some(0.0),
    Some(200.0),
    [],
    false,
  )
  table["sample"] = make_opcode_spec("sample", V1, Text, None, None, [], false)
  table["sample_fadeout"] = make_opcode_spec(
    "sample_fadeout",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["sample_quality"] = make_opcode_spec(
    "sample_quality",
    Cakewalk,
    Integer,
    Some(1.0),
    Some(10.0),
    [],
    false,
  )
  table["script"] = make_opcode_spec(
    "script",
    LinuxSampler,
    Text,
    None,
    None,
    [],
    false,
  )
  table["seq_length"] = make_opcode_spec(
    "seq_length",
    V1,
    Integer,
    Some(1.0),
    Some(100.0),
    [],
    false,
  )
  table["seq_position"] = make_opcode_spec(
    "seq_position",
    V1,
    Integer,
    Some(1.0),
    Some(100.0),
    [],
    false,
  )
  table["set_ccN"] = make_opcode_spec(
    "set_ccN",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["set_hdccN"] = make_opcode_spec(
    "set_hdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["set_realccN"] = make_opcode_spec(
    "set_realccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["sostenuto_cc"] = make_opcode_spec(
    "sostenuto_cc",
    Aria,
    Float,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["sostenuto_lo"] = make_opcode_spec(
    "sostenuto_lo",
    Aria,
    Float,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["sostenuto_sw"] = make_opcode_spec(
    "sostenuto_sw",
    V2,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["start_hiccN"] = make_opcode_spec(
    "start_hiccN",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["start_hihdccN"] = make_opcode_spec(
    "start_hihdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["start_loccN"] = make_opcode_spec(
    "start_loccN",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["start_lohdccN"] = make_opcode_spec(
    "start_lohdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["static_cyclic_level"] = make_opcode_spec(
    "static_cyclic_level",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["static_cyclic_time"] = make_opcode_spec(
    "static_cyclic_time",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["static_filter"] = make_opcode_spec(
    "static_filter",
    Cakewalk,
    Text,
    None,
    None,
    [],
    false,
  )
  table["static_level"] = make_opcode_spec(
    "static_level",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["static_level_onccN"] = make_opcode_spec(
    "static_level_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["static_random_level"] = make_opcode_spec(
    "static_random_level",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["static_random_maxtime"] = make_opcode_spec(
    "static_random_maxtime",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["static_random_mintime"] = make_opcode_spec(
    "static_random_mintime",
    Cakewalk,
    Float,
    None,
    None,
    [],
    false,
  )
  table["static_stereo"] = make_opcode_spec(
    "static_stereo",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["static_tone"] = make_opcode_spec(
    "static_tone",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["stop_beats"] = make_opcode_spec(
    "stop_beats",
    V2,
    Float,
    None,
    None,
    [],
    false,
  )
  table["stop_hiccN"] = make_opcode_spec(
    "stop_hiccN",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["stop_hihdccN"] = make_opcode_spec(
    "stop_hihdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["stop_loccN"] = make_opcode_spec(
    "stop_loccN",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["stop_lohdccN"] = make_opcode_spec(
    "stop_lohdccN",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["strings_number"] = make_opcode_spec(
    "strings_number",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["strings_wet_onccN"] = make_opcode_spec(
    "strings_wet_onccN",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["sustain_cc"] = make_opcode_spec(
    "sustain_cc",
    Aria,
    Float,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["sustain_lo"] = make_opcode_spec(
    "sustain_lo",
    Aria,
    Float,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["sustain_sw"] = make_opcode_spec(
    "sustain_sw",
    V2,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["sw_default"] = make_opcode_spec(
    "sw_default",
    V2,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_down"] = make_opcode_spec(
    "sw_down",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_hikey"] = make_opcode_spec(
    "sw_hikey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_hilast"] = make_opcode_spec(
    "sw_hilast",
    Aria,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_label"] = make_opcode_spec(
    "sw_label",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["sw_last"] = make_opcode_spec(
    "sw_last",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_lokey"] = make_opcode_spec(
    "sw_lokey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_lolast"] = make_opcode_spec(
    "sw_lolast",
    Aria,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_note_offset"] = make_opcode_spec(
    "sw_note_offset",
    Aria,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["sw_octave_offset"] = make_opcode_spec(
    "sw_octave_offset",
    Aria,
    Integer,
    None,
    None,
    [],
    false,
  )
  table["sw_previous"] = make_opcode_spec(
    "sw_previous",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_up"] = make_opcode_spec(
    "sw_up",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["sw_vel"] = make_opcode_spec(
    "sw_vel",
    V1,
    Text,
    None,
    None,
    ["current", "previous"],
    false,
  )
  table["sync_beats"] = make_opcode_spec(
    "sync_beats",
    V1,
    Float,
    Some(0.0),
    Some(32.0),
    [],
    false,
  )
  table["sync_offset"] = make_opcode_spec(
    "sync_offset",
    V1,
    Float,
    Some(0.0),
    Some(32.0),
    [],
    false,
  )
  table["tdfir_dry"] = make_opcode_spec(
    "tdfir_dry",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["tdfir_dry_onccN"] = make_opcode_spec(
    "tdfir_dry_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["tdfir_gain"] = make_opcode_spec(
    "tdfir_gain",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["tdfir_impulse"] = make_opcode_spec(
    "tdfir_impulse",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["tdfir_wet"] = make_opcode_spec(
    "tdfir_wet",
    Cakewalk,
    Any,
    Some(0.0),
    Some(100.0),
    [],
    false,
  )
  table["tdfir_wet_onccN"] = make_opcode_spec(
    "tdfir_wet_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["transpose"] = make_opcode_spec(
    "transpose",
    V1,
    Integer,
    Some(-127.0),
    Some(127.0),
    [],
    false,
  )
  table["trigger"] = make_opcode_spec(
    "trigger",
    V1,
    Text,
    None,
    None,
    ["attack", "release", "first", "legato", "release_key"],
    false,
  )
  table["tune"] = make_opcode_spec(
    "tune",
    V1,
    Integer,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["tune_ccN"] = make_opcode_spec(
    "tune_ccN",
    Aria,
    Any,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["tune_curveccN"] = make_opcode_spec(
    "tune_curveccN",
    Aria,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["tune_keytrack"] = make_opcode_spec(
    "tune_keytrack",
    Aria,
    Integer,
    Some(-1200.0),
    Some(1200.0),
    [],
    false,
  )
  table["tune_onccN"] = make_opcode_spec(
    "tune_onccN",
    Aria,
    Any,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["tune_random"] = make_opcode_spec(
    "tune_random",
    Aria,
    Integer,
    Some(0.0),
    Some(9600.0),
    [],
    false,
  )
  table["tune_smoothccN"] = make_opcode_spec(
    "tune_smoothccN",
    Aria,
    Float,
    Some(0.0),
    None,
    [],
    false,
  )
  table["tune_stepccN"] = make_opcode_spec(
    "tune_stepccN",
    Aria,
    Any,
    Some(0.0),
    None,
    [],
    false,
  )
  table["tune_veltrack"] = make_opcode_spec(
    "tune_veltrack",
    Aria,
    Integer,
    Some(-9600.0),
    Some(9600.0),
    [],
    false,
  )
  table["type"] = make_opcode_spec(
    "type",
    V2,
    Text,
    None,
    None,
    [
      "apan", "comp", "delay", "disto", "eq", "filter", "fverb", "gate", "limiter",
      "lofi", "mverb", "phaser", "static", "strings", "tdfir", "com.mda.Limiter",
      "com.mda.Overdrive", "com.mda.Leslie", "com.mda.RingMod", "com.mda.Delay",
      "com.mda.Bandisto", "com.mda.Ambience", "com.mda.DubDelay", "com.mda.Detune",
      "com.mda.Dither", "com.mda.Combo", "com.mda.Degrade", "com.mda.SubSynth", "com.mda.RezFilter",
    ],
    false,
  )
  table["vN"] = make_opcode_spec(
    "vN",
    V2,
    Float,
    Some(-1.0),
    Some(1.0),
    [],
    false,
  )
  table["varNN_*"] = make_opcode_spec(
    "varNN_*",
    Aria,
    Any,
    None,
    None,
    [],
    false,
  )
  table["varNN_curveccX"] = make_opcode_spec(
    "varNN_curveccX",
    Aria,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["varNN_mod"] = make_opcode_spec(
    "varNN_mod",
    Aria,
    Text,
    None,
    None,
    ["mult", "add"],
    false,
  )
  table["varNN_onccX"] = make_opcode_spec(
    "varNN_onccX",
    Aria,
    Float,
    Some(0.0),
    Some(1.0),
    [],
    false,
  )
  table["vendor_specific"] = make_opcode_spec(
    "vendor_specific",
    Aria,
    Text,
    None,
    None,
    [],
    false,
  )
  table["volume"] = make_opcode_spec(
    "volume",
    V1,
    Float,
    Some(-144.0),
    Some(6.0),
    [],
    false,
  )
  table["volume_curveccN"] = make_opcode_spec(
    "volume_curveccN",
    V2,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["volume_onccN"] = make_opcode_spec(
    "volume_onccN",
    V2,
    Float,
    Some(-144.0),
    Some(48.0),
    [],
    false,
  )
  table["volume_smoothccN"] = make_opcode_spec(
    "volume_smoothccN",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["volume_stepccN"] = make_opcode_spec(
    "volume_stepccN",
    V2,
    Any,
    None,
    None,
    [],
    false,
  )
  table["waveguide"] = make_opcode_spec(
    "waveguide",
    V2,
    Text,
    None,
    None,
    ["on", "off"],
    false,
  )
  table["width"] = make_opcode_spec(
    "width",
    V1,
    Float,
    Some(-100.0),
    Some(100.0),
    [],
    false,
  )
  table["width_curveccN"] = make_opcode_spec(
    "width_curveccN",
    Cakewalk,
    Integer,
    Some(0.0),
    Some(255.0),
    [],
    false,
  )
  table["width_onccN"] = make_opcode_spec(
    "width_onccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["width_smoothccN"] = make_opcode_spec(
    "width_smoothccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["width_stepccN"] = make_opcode_spec(
    "width_stepccN",
    Cakewalk,
    Any,
    None,
    None,
    [],
    false,
  )
  table["xf_cccurve"] = make_opcode_spec(
    "xf_cccurve",
    V1,
    Text,
    None,
    None,
    ["gain", "power"],
    false,
  )
  table["xf_keycurve"] = make_opcode_spec(
    "xf_keycurve",
    V1,
    Text,
    None,
    None,
    ["gain", "power"],
    false,
  )
  table["xf_velcurve"] = make_opcode_spec(
    "xf_velcurve",
    V1,
    Text,
    None,
    None,
    ["gain", "power"],
    false,
  )
  table["xfin_hiccN"] = make_opcode_spec(
    "xfin_hiccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["xfin_hikey"] = make_opcode_spec(
    "xfin_hikey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["xfin_hivel"] = make_opcode_spec(
    "xfin_hivel",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["xfin_loccN"] = make_opcode_spec(
    "xfin_loccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["xfin_lokey"] = make_opcode_spec(
    "xfin_lokey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["xfin_lovel"] = make_opcode_spec(
    "xfin_lovel",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["xfout_hiccN"] = make_opcode_spec(
    "xfout_hiccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["xfout_hikey"] = make_opcode_spec(
    "xfout_hikey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["xfout_hivel"] = make_opcode_spec(
    "xfout_hivel",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["xfout_loccN"] = make_opcode_spec(
    "xfout_loccN",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table["xfout_lokey"] = make_opcode_spec(
    "xfout_lokey",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    true,
  )
  table["xfout_lovel"] = make_opcode_spec(
    "xfout_lovel",
    V1,
    Integer,
    Some(0.0),
    Some(127.0),
    [],
    false,
  )
  table
}

///|
let opcode_specs_table : Map[String, OpcodeSpec] = build_opcode_specs_table()

///|
fn matches_text_at(
  chars : Array[Char],
  pos : Int32,
  needle : Array[Char],
) -> Bool {
  let n = chars.length()
  let m = needle.length()
  if pos + m > n {
    return false
  }
  for i = 0; i < m; i = i + 1 {
    if chars[pos + i] != needle[i] {
      return false
    }
  }
  true
}

///|
fn replace_all_text(
  text : String,
  old : String,
  replacement : String,
) -> String {
  let chars = text.to_array()
  let old_chars = old.to_array()
  let n = chars.length()
  let m = old_chars.length()
  let out = StringBuilder()
  let mut i = 0
  while i < n {
    if m > 0 && matches_text_at(chars, i, old_chars) {
      out.write_string(replacement)
      i = i + m
    } else {
      out.write_char(chars[i])
      i = i + 1
    }
  }
  out.to_string()
}

///|
fn lookup_cc_alias(
  pattern : String,
  table : Map[String, OpcodeSpec],
) -> OpcodeSpec? {
  let variants : Array[String] = ["_oncc", "_cc", "cc"]
  for variation in variants {
    if pattern.contains(variation) {
      for alternative in variants {
        if alternative != variation {
          let candidate = replace_all_text(pattern, variation, alternative)
          match table.get(candidate) {
            Some(spec) => return Some(spec)
            None => ()
          }
        }
      }
    }
  }
  None
}

///|
/// Look up the normalized opcode specification for a raw SFZ opcode name.
pub fn lookup_opcode_spec(raw_name : String) -> OpcodeSpec? {
  match opcode_specs_table.get(raw_name) {
    Some(spec) => return Some(spec)
    None => ()
  }
  let lowered = raw_name.to_lower()
  match opcode_specs_table.get(lowered) {
    Some(spec) => return Some(spec)
    None => ()
  }
  let normalized = normalize_opcode_name(raw_name)
  match opcode_specs_table.get(normalized.pattern) {
    Some(spec) => Some(spec)
    None =>
      if normalized.pattern.contains("cc") {
        lookup_cc_alias(normalized.pattern, opcode_specs_table)
      } else {
        None
      }
  }
}

///|
/// Map a section header kind to the SFZ specification version that defines it.
pub fn header_spec_version(kind : SfzHeaderKind) -> SfzSpecVersion? {
  match kind {
    Control => Some(V2)
    Global => Some(V2)
    Master => Some(Aria)
    Group => Some(V1)
    Region => Some(V1)
    Curve => Some(V2)
    Effect => Some(V2)
    Midi => Some(Aria)
    Sample => Some(Cakewalk)
    Custom(_) => None
  }
}

///|
/// Count opcode specification entries whose provenance matches `ver`.
pub fn count_standard_opcodes(ver : SfzSpecVersion) -> Int32 {
  let mut count = 0
  for _, spec in opcode_specs_table {
    if spec.version == ver {
      count = count + 1
    }
  }
  count
}

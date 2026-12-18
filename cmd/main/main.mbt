///|
fn main {
  let patch =
    #|// Velocity-layered piano with macro definitions & release sample
    #|#define $SPLIT_VEL 79
    #|#define $ROOT c4
    #|<control>
    #|default_path=samples\piano\
    #|
    #|<global>
    #|ampeg_release=0.45 loop_mode=no_loop
    #|
    #|<group>
    #|lokey=c3 hikey=c5 pitch_keycenter=$ROOT
    #|
    #|<region>
    #|lovel=1 hivel=$SPLIT_VEL volume=-2.5 sample=grand soft C4.wav
    #|
    #|<region>
    #|lovel=80 hivel=127 volume=0.0 sample=grand forte C4.wav
    #|
    #|<region>
    #|trigger=release volume=-12.0 sample=key_off C4.wav
  let doc = @sfz.parse_sfz(patch)
  let diags = @sfz.validate_sfz(doc)
  let regions = @sfz.resolve_regions(doc)
  println(
    "moonsfz — \{doc.sections.length()} sections, \{regions.length()} resolved regions, \{diags.length()} diagnostics",
  )
  for r in regions {
    let lo = @sfz.format_midi_note(r.lokey).unwrap_or("?")
    let hi = @sfz.format_midi_note(r.hikey).unwrap_or("?")
    println(
      "  [region #\{r.region_index}] \{lo}..\{hi} vel=\{r.lovel}..\{r.hivel} trigger=\{r.trigger} -> \{r.sample}",
    )
  }
  for vel in [48, 112] {
    let hits = @sfz.match_regions(doc, { key: 60, velocity: vel, })
    for hit in hits {
      println(
        "Note-On C4 (vel=\{vel}) -> region #\{hit.region_index}: \{hit.sample}",
      )
    }
  }
}

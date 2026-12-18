///|
fn main {
  let patch =
    #|// Two-layer velocity-switched piano demo
    #|<control>
    #|default_path=samples/piano/
    #|
    #|<global>
    #|ampeg_release=0.45
    #|
    #|<group>
    #|lokey=c3 hikey=c5 pitch_keycenter=c4
    #|
    #|<region>
    #|lovel=1 hivel=79 sample=grand soft C4.wav
    #|
    #|<region>
    #|lovel=80 hivel=127 sample=grand forte C4.wav
  let doc = @sfz.parse_sfz(patch)
  let diags = @sfz.validate_sfz(doc)
  println(
    "moonsfz v0.1.0 — parsed \{doc.sections.length()} sections, \{diags.length()} diagnostics",
  )
  let soft_hits = @sfz.match_regions(doc, { key: 60, velocity: 48, })
  for hit in soft_hits {
    println("Note C4 (vel=48)  -> region #\{hit.region_index}: \{hit.sample}")
  }
  let loud_hits = @sfz.match_regions(doc, { key: 60, velocity: 112, })
  for hit in loud_hits {
    println("Note C4 (vel=112) -> region #\{hit.region_index}: \{hit.sample}")
  }
}

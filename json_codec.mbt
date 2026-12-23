///|
fn json_object(pairs : Array[(String, Json)]) -> Json {
  let obj : Map[String, Json] = Map([])
  for pair in pairs {
    obj[pair.0] = pair.1
  }
  Json::object(obj)
}

///|
fn string_map_to_json(map : Map[String, String]) -> Json {
  let keys : Array[String] = []
  for key, _ in map {
    keys.push(key)
  }
  keys.sort_by(fn(a, b) { a.lexical_compare(b) })
  let pairs : Array[(String, Json)] = []
  for key in keys {
    match map.get(key) {
      Some(value) => pairs.push((key, Json::string(value)))
      None => ()
    }
  }
  json_object(pairs)
}

///|
fn header_kind_to_json_name(kind : SfzHeaderKind) -> String {
  match kind {
    Control => "control"
    Global => "global"
    Master => "master"
    Group => "group"
    Region => "region"
    Curve => "curve"
    Effect => "effect"
    Midi => "midi"
    Sample => "sample"
    Custom(_) => "custom"
  }
}

///|
fn header_kind_from_json_name(
  name : String,
  raw_header : String,
) -> SfzHeaderKind? {
  match name {
    "control" => Some(Control)
    "global" => Some(Global)
    "master" => Some(Master)
    "group" => Some(Group)
    "region" => Some(Region)
    "curve" => Some(Curve)
    "effect" => Some(Effect)
    "midi" => Some(Midi)
    "sample" => Some(Sample)
    "custom" => Some(Custom(raw_header.to_lower()))
    _ => None
  }
}

///|
fn severity_to_json_name(severity : DiagnosticSeverity) -> String {
  match severity {
    Error => "error"
    Warning => "warning"
  }
}

///|
fn severity_from_json_name(name : String) -> DiagnosticSeverity? {
  match name {
    "error" => Some(Error)
    "warning" => Some(Warning)
    _ => None
  }
}

///|
fn opcode_to_json(opcode : SfzOpcode) -> Json {
  json_object([
    ("column", Json::number(opcode.span.column.to_double())),
    ("line", Json::number(opcode.span.line.to_double())),
    ("name", Json::string(opcode.name)),
    ("raw_value", Json::string(opcode.raw_value)),
  ])
}

///|
fn section_to_json(section : SfzSection) -> Json {
  let opcodes : Array[Json] = []
  for opcode in section.opcodes {
    opcodes.push(opcode_to_json(opcode))
  }
  json_object([
    ("column", Json::number(section.span.column.to_double())),
    ("kind", Json::string(header_kind_to_json_name(section.kind))),
    ("line", Json::number(section.span.line.to_double())),
    ("opcodes", Json::array(opcodes)),
    ("raw_header", Json::string(section.raw_header)),
  ])
}

///|
fn diagnostic_to_json(diagnostic : SfzDiagnostic) -> Json {
  json_object([
    ("code", Json::string(diagnostic.code)),
    ("column", Json::number(diagnostic.span.column.to_double())),
    ("line", Json::number(diagnostic.span.line.to_double())),
    ("message", Json::string(diagnostic.message)),
    ("severity", Json::string(severity_to_json_name(diagnostic.severity))),
  ])
}

///|
/// Serialize a parsed `SfzDocument` to deterministic JSON with sorted map keys.
pub fn document_to_json(doc : SfzDocument) -> String {
  let sections : Array[Json] = []
  for section in doc.sections {
    sections.push(section_to_json(section))
  }
  let diagnostics : Array[Json] = []
  for diagnostic in doc.diagnostics {
    diagnostics.push(diagnostic_to_json(diagnostic))
  }
  let includes : Array[Json] = []
  for include_path in doc.includes {
    includes.push(Json::string(include_path))
  }
  let root = json_object([
    ("defines", string_map_to_json(doc.defines)),
    ("diagnostics", Json::array(diagnostics)),
    ("includes", Json::array(includes)),
    ("sections", Json::array(sections)),
  ])
  root.stringify()
}

///|
fn json_get_string(obj : Map[String, Json], key : String) -> String? {
  match obj.get(key) {
    Some(String(value)) => Some(value)
    _ => None
  }
}

///|
fn json_get_int(obj : Map[String, Json], key : String) -> Int32? {
  match obj.get(key) {
    Some(Number(value, ..)) => Some(value.to_int())
    _ => None
  }
}

///|
fn json_get_array(obj : Map[String, Json], key : String) -> Array[Json]? {
  match obj.get(key) {
    Some(Array(items)) => Some(items)
    _ => None
  }
}

///|
fn json_get_object(obj : Map[String, Json], key : String) -> Map[String, Json]? {
  match obj.get(key) {
    Some(Object(inner)) => Some(inner)
    _ => None
  }
}

///|
fn opcode_from_json(json : Json) -> Result[SfzOpcode, String] {
  match json {
    Object(obj) => {
      let name = match json_get_string(obj, "name") {
        Some(value) => value
        None => return Err("opcode missing string field `name`")
      }
      let raw_value = match json_get_string(obj, "raw_value") {
        Some(value) => value
        None => return Err("opcode missing string field `raw_value`")
      }
      let line = match json_get_int(obj, "line") {
        Some(value) => value
        None => return Err("opcode missing integer field `line`")
      }
      let column = match json_get_int(obj, "column") {
        Some(value) => value
        None => return Err("opcode missing integer field `column`")
      }
      Ok({ name, raw_value, span: { line, column, }, })
    }
    _ => Err("opcode must be a JSON object")
  }
}

///|
fn opcodes_from_json(json : Json) -> Result[Array[SfzOpcode], String] {
  match json {
    Array(items) => {
      let opcodes : Array[SfzOpcode] = []
      for item in items {
        match opcode_from_json(item) {
          Ok(opcode) => opcodes.push(opcode)
          Err(message) => return Err(message)
        }
      }
      Ok(opcodes)
    }
    _ => Err("opcodes must be a JSON array")
  }
}

///|
fn section_from_json(json : Json) -> Result[SfzSection, String] {
  match json {
    Object(obj) => {
      let raw_header = match json_get_string(obj, "raw_header") {
        Some(value) => value
        None => return Err("section missing string field `raw_header`")
      }
      let kind_name = match json_get_string(obj, "kind") {
        Some(value) => value
        None => return Err("section missing string field `kind`")
      }
      let kind = match header_kind_from_json_name(kind_name, raw_header) {
        Some(value) => value
        None => return Err("unknown section kind `\{kind_name}`")
      }
      let line = match json_get_int(obj, "line") {
        Some(value) => value
        None => return Err("section missing integer field `line`")
      }
      let column = match json_get_int(obj, "column") {
        Some(value) => value
        None => return Err("section missing integer field `column`")
      }
      let opcodes = match obj.get("opcodes") {
        Some(value) =>
          match opcodes_from_json(value) {
            Ok(items) => items
            Err(message) => return Err(message)
          }
        None => return Err("section missing field `opcodes`")
      }
      Ok({ kind, raw_header, opcodes, span: { line, column, }, })
    }
    _ => Err("section must be a JSON object")
  }
}

///|
fn sections_from_json(json : Json) -> Result[Array[SfzSection], String] {
  match json {
    Array(items) => {
      let sections : Array[SfzSection] = []
      for item in items {
        match section_from_json(item) {
          Ok(section) => sections.push(section)
          Err(message) => return Err(message)
        }
      }
      Ok(sections)
    }
    _ => Err("sections must be a JSON array")
  }
}

///|
fn diagnostic_from_json(json : Json) -> Result[SfzDiagnostic, String] {
  match json {
    Object(obj) => {
      let code = match json_get_string(obj, "code") {
        Some(value) => value
        None => return Err("diagnostic missing string field `code`")
      }
      let message = match json_get_string(obj, "message") {
        Some(value) => value
        None => return Err("diagnostic missing string field `message`")
      }
      let severity_name = match json_get_string(obj, "severity") {
        Some(value) => value
        None => return Err("diagnostic missing string field `severity`")
      }
      let severity = match severity_from_json_name(severity_name) {
        Some(value) => value
        None => return Err("unknown diagnostic severity `\{severity_name}`")
      }
      let line = match json_get_int(obj, "line") {
        Some(value) => value
        None => return Err("diagnostic missing integer field `line`")
      }
      let column = match json_get_int(obj, "column") {
        Some(value) => value
        None => return Err("diagnostic missing integer field `column`")
      }
      Ok({ code, severity, message, span: { line, column, }, })
    }
    _ => Err("diagnostic must be a JSON object")
  }
}

///|
fn diagnostics_from_json(json : Json) -> Result[Array[SfzDiagnostic], String] {
  match json {
    Array(items) => {
      let diagnostics : Array[SfzDiagnostic] = []
      for item in items {
        match diagnostic_from_json(item) {
          Ok(diagnostic) => diagnostics.push(diagnostic)
          Err(message) => return Err(message)
        }
      }
      Ok(diagnostics)
    }
    _ => Err("diagnostics must be a JSON array")
  }
}

///|
/// Parse a document previously produced by `document_to_json`.
pub fn document_from_json(raw : String) -> Result[SfzDocument, String] {
  let parsed = @json.parse(raw) catch {
    err => return Err("Invalid JSON: \{err}")
  }
  match parsed {
    Object(root) => {
      let sections = match root.get("sections") {
        Some(value) =>
          match sections_from_json(value) {
            Ok(items) => items
            Err(message) => return Err(message)
          }
        None => return Err("root missing field `sections`")
      }
      let defines : Map[String, String] = Map([])
      match json_get_object(root, "defines") {
        Some(obj) =>
          for key, value in obj {
            match value {
              String(text) => defines[key] = text
              _ => return Err("defines values must be strings")
            }
          }
        None => return Err("root missing object field `defines`")
      }
      let includes : Array[String] = []
      match json_get_array(root, "includes") {
        Some(items) =>
          for item in items {
            match item {
              String(text) => includes.push(text)
              _ => return Err("includes entries must be strings")
            }
          }
        None => return Err("root missing array field `includes`")
      }
      let diagnostics = match root.get("diagnostics") {
        Some(value) =>
          match diagnostics_from_json(value) {
            Ok(items) => items
            Err(message) => return Err(message)
          }
        None => return Err("root missing field `diagnostics`")
      }
      Ok({ sections, defines, includes, diagnostics, })
    }
    _ => Err("SFZ JSON root must be an object")
  }
}

///|
fn resolved_region_to_json(region : ResolvedRegion) -> Json {
  json_object([
    ("hikey", Json::number(region.hikey.to_double())),
    ("hivel", Json::number(region.hivel.to_double())),
    ("lokey", Json::number(region.lokey.to_double())),
    ("loop_mode", Json::string(region.loop_mode)),
    ("lovel", Json::number(region.lovel.to_double())),
    ("opcodes", string_map_to_json(region.opcodes)),
    ("pan", Json::number(region.pan)),
    ("pitch_keycenter", Json::number(region.pitch_keycenter.to_double())),
    ("region_index", Json::number(region.region_index.to_double())),
    ("sample", Json::string(region.sample)),
    ("transpose", Json::number(region.transpose.to_double())),
    ("trigger", Json::string(region.trigger)),
    ("tune", Json::number(region.tune.to_double())),
    ("volume", Json::number(region.volume)),
  ])
}

///|
/// Serialize resolved regions to deterministic JSON.
pub fn resolved_regions_to_json(regions : Array[ResolvedRegion]) -> String {
  let items : Array[Json] = []
  for region in regions {
    items.push(resolved_region_to_json(region))
  }
  Json::array(items).stringify()
}

# Builds Rex's Workspace.customThemes JSON from Ghostty theme files plus per-theme overrides.

const ghostty_themes = "/Applications/Ghostty.app/Contents/Resources/ghostty/themes"

def rgb [r: int, g: int, b: int] {
  { red: ($r / 255), green: ($g / 255), blue: ($b / 255), alpha: 1, colorSpace: "srgb" }
}

def color [hex: string] {
  let channel = {|i| $hex | str substring ($i * 2 + 1)..($i * 2 + 2) | into int --radix 16 }
  rgb (do $channel 0) (do $channel 1) (do $channel 2)
}

def xterm [i: int] {
  if $i >= 232 {
    let v = 8 + 10 * ($i - 232)
    return (rgb $v $v $v)
  }
  let n = $i - 16
  let level = {|v| if $v == 0 { 0 } else { 55 + 40 * $v } }
  rgb (do $level ($n // 36)) (do $level ($n // 6 mod 6)) (do $level ($n mod 6))
}

def parse-ghostty [name: string] {
  open --raw ($ghostty_themes | path join $name)
  | lines
  | where ($it | str contains "=")
  | parse "{key} = {value}"
  | reduce --fold {palette: {}} {|row, acc|
      if $row.key == "palette" {
        let p = $row.value | parse "{index}={hex}" | first
        $acc | upsert palette ($acc.palette | upsert $p.index $p.hex)
      } else {
        $acc | upsert $row.key $row.value
      }
    }
}

def build-theme [spec: record] {
  let base = parse-ghostty $spec.ghostty
  let overrides = $spec.overrides? | default {}
  let theme = $base | merge ($overrides | reject --optional palette) | upsert palette ($base.palette | merge ($overrides.palette? | default {}))
  {
    id: $spec.id
    name: $spec.name
    createdAt: $spec.createdAt
    source: (if ($overrides | is-empty) { {ghosttyFile: {fileName: $spec.ghostty}} } else { {manual: {}} })
    appearance: "dark"
    palette: {
      background: (color $theme.background)
      foreground: (color $theme.foreground)
      cursor: (color $theme.cursor-color)
      cursorText: (color $theme.cursor-text)
      selectionBackground: (color $theme.selection-background)
      selectionForeground: (color $theme.selection-foreground)
      ansi: (0..15 | each {|i| color ($theme.palette | get ($i | into string)) })
      paletteBase: (16..255 | reduce --fold {} {|i, acc| $acc | insert ($i | into string) (xterm $i) })
      paletteOverrides: {}
      paletteGenerate: false
      paletteHarmonious: false
    }
  }
}

def main [spec_path: path] {
  open $spec_path | each {|spec| build-theme $spec } | to json --raw
}

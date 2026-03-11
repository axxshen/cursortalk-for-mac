import Carbon.HIToolbox

func fourCharCode(_ string: String) -> OSType {
  string.utf8.reduce(0) { ($0 << 8) + OSType($1) }
}

/// Canonical form of a name for duplicate checks: trimmed, single spaces,
/// case-insensitive.
String normalizeName(String raw) =>
    raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

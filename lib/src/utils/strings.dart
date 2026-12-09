/// Case-style conversion helpers.
library;

/// Converts `snake_case` to `camelCase`.
String snakeToCamel(String input) {
  final parts = input.split('_');
  final buffer = StringBuffer(parts.first);
  for (final word in parts.skip(1)) {
    if (word.isEmpty) continue;
    buffer.write(word[0].toUpperCase() + word.substring(1));
  }
  return buffer.toString();
}

/// Converts `camelCase` to `snake_case`.
String camelToSnake(String input) {
  return input
      .replaceAllMapped(
        RegExp(r'([a-z0-9])([A-Z])'),
        (match) => '${match[1]}_${match[2]!.toLowerCase()}',
      )
      .toLowerCase();
}

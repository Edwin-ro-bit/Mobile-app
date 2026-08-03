import 'dart:io';

void main() {
  final root = Directory('lib');
  final pattern = RegExp(r'catch\s*\(\s*e\s*\)\s*\{');
  for (final entity in root.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('.dart')) {
      final text = entity.readAsStringSync();
      final matches = pattern.allMatches(text);
      for (final match in matches) {
        final start = match.end;
        var brace = 1;
        var i = start;
        while (i < text.length && brace > 0) {
          final c = text[i];
          if (c == '{') {
            brace++;
          } else if (c == '}') {
            brace--;
          }
          i++;
        }
        final body = text.substring(start, i - 1);
        if (!RegExp(r'\be\b').hasMatch(body)) {
          final line =
              '\n'.allMatches(text.substring(0, match.start)).length + 1;
          stdout.writeln('${entity.path}:$line');
          final lines = body.split('\n');
          for (var j = 0; j < lines.length && j < 5; j++) {
            stdout.writeln('  ${lines[j]}');
          }
          stdout.writeln('---');
        }
      }
    }
  }
}

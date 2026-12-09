import 'dart:io';

/// Reads a fixture file located under the project's `test/` directory.
///
/// Works whether the tests are started from the project root or from the
/// `test/` directory, on both POSIX (`/`) and Windows (`\`) path separators.
String readJson(String name) {
  var dir = Directory.current.path.replaceAll('\\', '/');
  if (dir.endsWith('/test')) {
    dir = dir.substring(0, dir.length - '/test'.length);
  }
  return File('$dir/test/$name').readAsStringSync();
}

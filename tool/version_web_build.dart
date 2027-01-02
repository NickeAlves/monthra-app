// Gives the files of a web build an address that changes with their content.
//
//   dart run tool/version_web_build.dart build/web
//
// Flutter 3.47 names carry no content hash, so nothing could be cached for
// long. This moves the build's files to static/<group>-<hash>/, which
// nginx serves as immutable (nginx/nginx.conf), and writes the new addresses
// in the files that stay (the pages, flutter_bootstrap.js), which it serves
// as no-cache. One hash per group, not per release: a deploy that only
// changes the app's code leaves CanvasKit and the fonts in the browser's
// cache. A path keeps its shape inside its group: canvaskit/canvaskit.wasm is
// static/engine-<hash>/canvaskit/canvaskit.wasm.
//
// Runs after tool/prune_web_fonts.dart and before the files are compressed.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// The groups, in order: a later one may name files of the earlier ones (the
/// public page's CSS names a font), so its hash follows theirs.
final Map<String, RegExp> groups = {
  'engine': RegExp('^canvaskit/'),
  'assets': RegExp('^assets/'),
  'app': RegExp(r'^main\.dart\.'),
  'shell': RegExp(r'^(boot\.js|splash\.css|splash/.+)$'),
  'landing': RegExp(r'^landing/[^/]+\.(js|css)$'),
};

/// A build without one of these is not the one this tool knows.
const List<String> requiredFiles = [
  'canvaskit/canvaskit.wasm',
  'canvaskit/skwasm.wasm',
  'assets/FontManifest.json',
  'main.dart.js',
  'main.dart.mjs',
  'main.dart.wasm',
  'boot.js',
  'splash.css',
  'landing/landing.css',
  'landing/landing.js',
  'index.html',
  'flutter_bootstrap.js',
];

/// What web/flutter_bootstrap.js holds in place of the addresses.
const String basesMarker = '{/* tool/version_web_build.dart */}';

/// A file named in quotes or in a CSS `url()`: `"boot.js"`, `(/assets/x.ttf)`.
final RegExp _reference = RegExp(
  r'''(?<=["'(])/?([\w%./-]+\.(?:js|mjs|wasm|json|css|svg|png|ttf|otf))(?=["')])''',
);

/// Moves the files of [build] and returns each group's folder
/// (`/static/app-<hash>/`). Throws a [StateError] when the build is not as
/// expected, a file is named that does not exist included.
Map<String, String> versionWebBuild(Directory build) {
  final root = build.path;
  for (final path in requiredFiles) {
    if (!File('$root/$path').existsSync()) {
      throw StateError('$path is not in $root');
    }
  }
  final files = [
    for (final file in build.listSync(recursive: true).whereType<File>())
      file.path.substring(root.length + 1).replaceAll(r'\', '/'),
  ]..sort();

  final folders = <String, String>{};
  final moved = <String, String>{};
  for (final MapEntry(key: group, value: pattern) in groups.entries) {
    final members = files.where(pattern.hasMatch).toList();
    if (group == 'landing') {
      for (final path in members) {
        _rewrite(File('$root/$path'), moved);
      }
    }
    final folder = '/static/$group-${_hash(root, members)}/';
    folders[group] = folder;
    for (final path in members) {
      final target = File('$root$folder$path');
      target.parent.createSync(recursive: true);
      File('$root/$path').renameSync(target.path);
      moved[path] = '$folder$path';
    }
  }
  for (final name in ['assets', 'canvaskit', 'splash']) {
    final left = Directory('$root/$name');
    if (left.existsSync()) left.deleteSync(recursive: true);
  }

  final pages = files.where(
    (path) =>
        path == 'index.html' || RegExp(r'^landing/.+\.html$').hasMatch(path),
  );
  for (final path in pages) {
    _rewrite(File('$root/$path'), moved);
  }
  _writeBases(File('$root/flutter_bootstrap.js'), folders);

  for (final path in [
    ...pages,
    for (final MapEntry(:key, :value) in moved.entries)
      if (groups['landing']!.hasMatch(key) || groups['shell']!.hasMatch(key))
        value.substring(1),
  ]) {
    _checkReferences(root, path);
  }
  return folders;
}

/// 12 hex digits over the paths and the contents of [paths] (sorted).
String _hash(String root, List<String> paths) {
  final lines = [
    for (final path in paths)
      '$path ${sha256.convert(File('$root/$path').readAsBytesSync())}\n',
  ];
  return sha256.convert(utf8.encode(lines.join())).toString().substring(0, 12);
}

void _rewrite(File file, Map<String, String> moved) {
  final text = file.readAsStringSync();
  file.writeAsStringSync(
    text.replaceAllMapped(_reference, (m) => moved[m[1]] ?? m[0]!),
  );
}

void _writeBases(File bootstrap, Map<String, String> folders) {
  final parts = bootstrap.readAsStringSync().split(basesMarker);
  if (parts.length != 2) {
    throw StateError('flutter_bootstrap.js must hold $basesMarker once');
  }
  final bases = jsonEncode({
    'entrypointBaseUrl': folders['app'],
    'canvasKitBaseUrl': '${folders['engine']}canvaskit/',
    'assetBase': folders['assets'],
  });
  bootstrap.writeAsStringSync(parts.join(bases));
}

/// Every file that [path] names must exist, from the root or beside it.
void _checkReferences(String root, String path) {
  if (!RegExp(r'\.(html|js|css)$').hasMatch(path)) return;
  final folder = File('$root/$path').parent.path;
  for (final m in _reference.allMatches(
    File('$root/$path').readAsStringSync(),
  )) {
    final name = m[1]!;
    if (name.startsWith('__PUBLIC_ORIGIN__')) continue;
    final beside = !m[0]!.startsWith('/') && File('$folder/$name').existsSync();
    if (!beside && !File('$root/$name').existsSync()) {
      throw StateError('$path names ${m[0]}, which is not in the build');
    }
  }
}

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln(
      'usage: dart run tool/version_web_build.dart <web build dir>',
    );
    exit(64);
  }
  versionWebBuild(Directory(args.single)).values.forEach(stdout.writeln);
}

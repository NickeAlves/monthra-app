import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/version_web_build.dart';

/// A small web build, with the references the real one has.
Directory fakeBuild([Map<String, String> changes = const {}]) {
  final build = Directory.systemTemp.createTempSync('web_build');
  addTearDown(() => build.deleteSync(recursive: true));
  final files = {
    'canvaskit/canvaskit.wasm': 'canvaskit',
    'canvaskit/skwasm.wasm': 'skwasm',
    'assets/FontManifest.json': '[]',
    'assets/assets/fonts/inter/Inter-Regular.ttf': 'inter',
    'main.dart.js': 'code',
    'main.dart.js_1.part.js': 'part',
    'main.dart.mjs': 'glue',
    'main.dart.wasm': 'wasm',
    'boot.js': '// boot',
    'splash.css': 'a { background: url("splash/symbol.svg"); }',
    'splash/symbol.svg': '<svg/>',
    'favicon.svg': '<svg/>',
    'manifest.json': '{}',
    'index.html':
        '<link rel="icon" href="favicon.svg">\n'
        '<script src="boot.js" nonce="n"></script>\n'
        '<link rel="stylesheet" href="splash.css">\n'
        '<script src="flutter_bootstrap.js"></script>',
    'flutter_bootstrap.js': 'const bases = $basesMarker;',
    'landing/landing.css': '@font-face { src: url(/assets/assets/fonts/inter/Inter-Regular.ttf); }',
    'landing/landing.js': "fetch('/main.dart.wasm');",
    'landing/og-pt.png': 'image',
    'landing/pt.html':
        '<meta content="__PUBLIC_ORIGIN__/landing/og-pt.png">\n'
        '<link rel="stylesheet" href="/landing/landing.css">\n'
        '<script src="/landing/landing.js" defer></script>',
    ...changes,
  };
  for (final MapEntry(:key, :value) in files.entries) {
    File('${build.path}/$key')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(value);
  }
  return build;
}

void main() {
  test('moves the files and rewrites every reference to them', () {
    final build = fakeBuild();
    final folders = versionWebBuild(build);
    String read(String path) => File('${build.path}/$path').readAsStringSync();

    expect(folders.keys, groups.keys);
    for (final MapEntry(:key, :value) in folders.entries) {
      expect(value, matches('^/static/$key-[0-9a-f]{12}/\$'));
    }
    // The parts load from beside main.dart.js, the symbol from beside the CSS.
    expect(read('${folders['app']}main.dart.js_1.part.js'), 'part');
    expect(read('${folders['shell']}splash/symbol.svg'), '<svg/>');
    expect(
      read('index.html'),
      '<link rel="icon" href="favicon.svg">\n'
      '<script src="${folders['shell']}boot.js" nonce="n"></script>\n'
      '<link rel="stylesheet" href="${folders['shell']}splash.css">\n'
      '<script src="flutter_bootstrap.js"></script>',
    );
    expect(
      read('landing/pt.html'),
      '<meta content="__PUBLIC_ORIGIN__/landing/og-pt.png">\n'
      '<link rel="stylesheet" href="${folders['landing']}landing/landing.css">\n'
      '<script src="${folders['landing']}landing/landing.js" defer></script>',
    );
    expect(
      read('${folders['landing']}landing/landing.css'),
      contains('url(${folders['assets']}assets/assets/fonts/inter/'),
    );
    expect(
      read('${folders['landing']}landing/landing.js'),
      "fetch('${folders['app']}main.dart.wasm');",
    );
    final bases = {
      'entrypointBaseUrl': folders['app'],
      'canvasKitBaseUrl': '${folders['engine']}canvaskit/',
      'assetBase': folders['assets'],
    };
    expect(read('flutter_bootstrap.js'), 'const bases = ${jsonEncode(bases)};');
    for (final old in ['canvaskit', 'assets', 'splash']) {
      expect(Directory('${build.path}/$old').existsSync(), isFalse);
    }
    for (final fixed in ['favicon.svg', 'manifest.json', 'landing/og-pt.png']) {
      expect(File('${build.path}/$fixed').existsSync(), isTrue);
    }
  });

  test('a group changes address with its content, and only then', () {
    final before = versionWebBuild(fakeBuild());
    expect(versionWebBuild(fakeBuild()), before);

    Set<String> changedBy(String path) {
      final after = versionWebBuild(fakeBuild({path: 'new'}));
      return {
        for (final group in groups.keys)
          if (after[group] != before[group]) group,
      };
    }

    // The public page names the code (it downloads it ahead) and a font.
    expect(changedBy('main.dart.js'), {'app', 'landing'});
    expect(changedBy('assets/assets/fonts/inter/Inter-Regular.ttf'), {
      'assets',
      'landing',
    });
    expect(changedBy('canvaskit/skwasm.wasm'), {'engine'});
    expect(changedBy('splash/symbol.svg'), {'shell'});
  });

  test('refuses a build it does not know', () {
    Matcher failsOn(String words) => throwsA(
      isA<StateError>().having((e) => e.message, 'message', contains(words)),
    );
    expect(
      () => versionWebBuild(fakeBuild({'flutter_bootstrap.js': 'no marker'})),
      failsOn('flutter_bootstrap.js must hold'),
    );
    expect(
      () => versionWebBuild(
        fakeBuild({'index.html': '<script src="gone.js"></script>'}),
      ),
      failsOn('gone.js'),
    );
    final build = fakeBuild();
    File('${build.path}/main.dart.wasm').deleteSync();
    expect(() => versionWebBuild(build), failsOn('main.dart.wasm'));
  });

  test('web/flutter_bootstrap.js has the place for the addresses', () {
    final source = File('web/flutter_bootstrap.js').readAsStringSync();
    expect(basesMarker.allMatches(source), hasLength(1));
    expect(source, contains('...bases,'));
  });
}

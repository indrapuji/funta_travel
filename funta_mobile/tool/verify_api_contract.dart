import 'dart:io';

/// Verifies that [FuntaApiEndpoints.catalog] in `lib/config/api_endpoints.dart`
/// and `docs/openapi.yaml` stay 100% synchronized, and checks that static
/// paths exist in `lib/network/mock_rest_server.dart`.
///
/// Run from `flutter_app/`:
/// ```bash
/// dart run tool/verify_api_contract.dart
/// ```
void main() {
  final root = _resolveFlutterRoot();
  final endpointsFile = File('${root.path}/lib/config/api_endpoints.dart');
  final openApiFile = File('${root.path}/docs/openapi.yaml');
  final mockServerFile = File('${root.path}/lib/network/mock_rest_server.dart');

  for (final file in [endpointsFile, openApiFile, mockServerFile]) {
    if (!file.existsSync()) {
      stderr.writeln('ERROR: Required contract file missing: ${file.path}');
      exit(1);
    }
  }

  final endpointsSource = endpointsFile.readAsStringSync();
  final catalogEntries = _parseCatalogEndpoints(endpointsSource);
  final pathToConstName = _parseConstPathNames(endpointsSource);
  final openApiEntries = _parseOpenApiEndpoints(openApiFile.readAsStringSync());
  final mockSource = mockServerFile.readAsStringSync();

  final missingInOpenApi = catalogEntries.difference(openApiEntries);
  final extraInOpenApi = openApiEntries.difference(catalogEntries);

  var hasErrors = false;
  if (missingInOpenApi.isNotEmpty) {
    hasErrors = true;
    stderr.writeln('Endpoints in FuntaApiEndpoints.catalog missing from docs/openapi.yaml:');
    for (final e in missingInOpenApi.toList()..sort()) {
      stderr.writeln('  - $e');
    }
  }

  if (extraInOpenApi.isNotEmpty) {
    hasErrors = true;
    stderr.writeln('Endpoints in docs/openapi.yaml missing from FuntaApiEndpoints.catalog:');
    for (final e in extraInOpenApi.toList()..sort()) {
      stderr.writeln('  - $e');
    }
  }

  // Verify static endpoint paths are handled by MockRestServer.
  final staticPaths = catalogEntries
      .map((entry) => entry.split(' ').sublist(1).join(' '))
      .where((path) => !path.contains('{'))
      .toSet();
  for (final path in staticPaths) {
    final constName = pathToConstName[path];
    final hasRoute = mockSource.contains("'$path'") ||
        (constName != null &&
            mockSource.contains('FuntaApiEndpoints.$constName'));
    if (!hasRoute) {
      hasErrors = true;
      stderr.writeln('Static path not found in MockRestServer: $path');
    }
  }

  if (hasErrors) {
    exit(1);
  }

  stdout.writeln(
    'API Contract OK: ${catalogEntries.length} endpoints verified in sync between '
    'lib/config/api_endpoints.dart and docs/openapi.yaml.',
  );
}

Directory _resolveFlutterRoot() {
  if (File('lib/config/api_endpoints.dart').existsSync()) {
    return Directory.current;
  }
  if (File('flutter_app/lib/config/api_endpoints.dart').existsSync()) {
    return Directory('flutter_app');
  }
  return Directory.current;
}

Map<String, String> _parseConstPathNames(String source) {
  final result = <String, String>{};
  final constMatchRegex = RegExp(
    r"static\s+const\s+String\s+([a-zA-Z0-9_]+)\s*=\s*'([^']+)'",
  );
  for (final match in constMatchRegex.allMatches(source)) {
    result[match.group(2)!] = match.group(1)!;
  }
  return result;
}

Set<String> _parseCatalogEndpoints(String source) {
  final constStrings = <String, String>{};
  final constMatchRegex = RegExp(
    r"static\s+const\s+String\s+([a-zA-Z0-9_]+)\s*=\s*'([^']+)'",
  );
  for (final match in constMatchRegex.allMatches(source)) {
    constStrings[match.group(1)!] = match.group(2)!;
  }

  final catalogStart = source.indexOf('catalog = [');
  if (catalogStart < 0) return const {};
  final catalogSection = source.substring(catalogStart);

  final result = <String>{};
  final entryRegex = RegExp(
    r"FuntaEndpointDescriptor\s*\(([\s\S]*?)\)\s*,",
  );
  final methodRegex = RegExp(r"method:\s*'([A-Z]+)'");
  final pathLiteralRegex = RegExp(r"path:\s*'([^']+)'");
  final pathIdentRegex = RegExp(r"path:\s*([a-zA-Z0-9_]+)");

  for (final match in entryRegex.allMatches(catalogSection)) {
    final block = match.group(1)!;
    final method = methodRegex.firstMatch(block)?.group(1);
    String? path = pathLiteralRegex.firstMatch(block)?.group(1);
    if (path == null) {
      final ident = pathIdentRegex.firstMatch(block)?.group(1);
      if (ident != null) {
        path = constStrings[ident];
      }
    }
    if (method != null && path != null) {
      result.add('$method $path');
    }
  }
  return result;
}

Set<String> _parseOpenApiEndpoints(String yaml) {
  final lines = yaml.split(RegExp(r'\r?\n'));
  final result = <String>{};
  var inPaths = false;
  String? currentPath;

  for (final line in lines) {
    if (line.trim() == 'paths:') {
      inPaths = true;
      currentPath = null;
      continue;
    }
    if (!inPaths) continue;

    // Top-level YAML section ends `paths:`.
    if (line.isNotEmpty && !line.startsWith(' ') && !line.startsWith('#')) {
      break;
    }

    final pathMatch = RegExp(r'^  (/[^:\s]+):\s*$').firstMatch(line);
    if (pathMatch != null) {
      currentPath = pathMatch.group(1);
      continue;
    }

    if (currentPath != null) {
      final methodMatch =
          RegExp(r'^    (get|post|put|patch|delete|head|options):\s*$')
              .firstMatch(line);
      if (methodMatch != null) {
        result.add('${methodMatch.group(1)!.toUpperCase()} $currentPath');
      }
    }
  }
  return result;
}

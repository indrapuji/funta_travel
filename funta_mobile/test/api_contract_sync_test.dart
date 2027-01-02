import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:funta/config/api_endpoints.dart';

File _resolveRepoFile(String relativePath) {
  final direct = File(relativePath);
  if (direct.existsSync()) return direct;
  final nested = File('flutter_app/$relativePath');
  if (nested.existsSync()) return nested;
  return direct;
}

Set<String> _extractOpenApiOperations(String yaml) {
  final lines = yaml.split(RegExp(r'\r?\n'));
  final operations = <String>{};
  var inPaths = false;
  String? currentPath;

  for (final line in lines) {
    if (line.trim() == 'paths:') {
      inPaths = true;
      currentPath = null;
      continue;
    }
    if (!inPaths) continue;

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
        operations.add('${methodMatch.group(1)!.toUpperCase()} $currentPath');
      }
    }
  }
  return operations;
}

void main() {
  group('API contract CI synchronization', () {
    test('FuntaApiEndpoints.catalog and docs/openapi.yaml match 1-to-1', () {
      final openApiFile = _resolveRepoFile('docs/openapi.yaml');
      expect(
        openApiFile.existsSync(),
        isTrue,
        reason: 'docs/openapi.yaml must exist for API contract verification',
      );

      final openApiOps =
          _extractOpenApiOperations(openApiFile.readAsStringSync());
      final catalogOps = FuntaApiEndpoints.catalog
          .map((e) => '${e.method.toUpperCase()} ${e.path}')
          .toSet();

      expect(
        catalogOps.difference(openApiOps),
        isEmpty,
        reason:
            'Every endpoint in FuntaApiEndpoints.catalog must be documented in docs/openapi.yaml',
      );
      expect(
        openApiOps.difference(catalogOps),
        isEmpty,
        reason:
            'Every operation in docs/openapi.yaml must be registered in FuntaApiEndpoints.catalog',
      );
      expect(catalogOps.length, FuntaApiEndpoints.catalog.length);
    });

    test('MockRestServer covers every static endpoint path in catalog', () {
      final mockFile = _resolveRepoFile('lib/network/mock_rest_server.dart');
      final endpointsFile = _resolveRepoFile('lib/config/api_endpoints.dart');
      expect(mockFile.existsSync(), isTrue);
      expect(endpointsFile.existsSync(), isTrue);

      final mockSource = mockFile.readAsStringSync();
      final endpointsSource = endpointsFile.readAsStringSync();
      final pathToConstName = <String, String>{};
      for (final match in RegExp(
        r"static\s+const\s+String\s+([a-zA-Z0-9_]+)\s*=\s*'([^']+)'",
      ).allMatches(endpointsSource)) {
        pathToConstName[match.group(2)!] = match.group(1)!;
      }

      final staticPaths = FuntaApiEndpoints.catalog
          .map((e) => e.path)
          .where((p) => !p.contains('{'))
          .toSet();

      for (final path in staticPaths) {
        final constName = pathToConstName[path];
        final hasLiteralOrConstant = mockSource.contains("'$path'") ||
            (constName != null &&
                mockSource.contains('FuntaApiEndpoints.$constName'));
        expect(
          hasLiteralOrConstant,
          isTrue,
          reason: 'Expected MockRestServer to route $path',
        );
      }
    });
  });
}

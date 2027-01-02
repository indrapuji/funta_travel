import 'dart:convert';
import 'dart:io';

const String _kCompressedPrefix = 'gz1:';
const int _kCompressionThresholdChars = 384;

/// Compresses serialized JSON strings with gzip when running on VM / mobile
/// platforms and when compression reduces total byte length.
String compressCacheValue(String raw) {
  if (raw.length < _kCompressionThresholdChars) return raw;
  try {
    final encodedBytes = utf8.encode(raw);
    final compressedBytes = gzip.encode(encodedBytes);
    final candidate = '$_kCompressedPrefix${base64Encode(compressedBytes)}';
    return candidate.length < raw.length ? candidate : raw;
  } catch (_) {
    return raw;
  }
}

/// Decompresses gzip-compressed cache entries created by [compressCacheValue].
/// Uncompressed legacy strings pass through unchanged.
String decompressCacheValue(String stored) {
  if (!stored.startsWith(_kCompressedPrefix)) return stored;
  try {
    final rawBase64 = stored.substring(_kCompressedPrefix.length);
    final bytes = gzip.decode(base64Decode(rawBase64));
    return utf8.decode(bytes);
  } catch (_) {
    return stored;
  }
}

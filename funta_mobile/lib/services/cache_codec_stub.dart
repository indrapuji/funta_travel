/// Web-safe no-op cache codec fallback where `dart:io` gzip is unavailable.
String compressCacheValue(String raw) => raw;

/// Web-safe no-op cache decompression fallback.
String decompressCacheValue(String stored) => stored;

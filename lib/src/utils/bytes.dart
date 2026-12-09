import 'dart:convert';
import 'dart:typed_data';

/// Decodes a JSON value into raw bytes. Accepts a JSON array of byte ints,
/// a base64-encoded string, or null.
Uint8List? decodeBytes(dynamic value) {
  if (value == null) return null;
  if (value is String) return base64Decode(value);
  if (value is List) return Uint8List.fromList(value.cast<int>());
  return null;
}

/// Formats a byte count with binary units.
///
/// Values below 1 KB stay whole bytes; larger values use [decimals] places.
String formatBytes(int bytes, {int decimals = 1}) {
  if (bytes < 1024) return '$bytes B';

  const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
  var size = bytes.toDouble();
  var i = 0;
  while (size >= 1024 && i < suffixes.length - 1) {
    size /= 1024;
    i++;
  }
  return '${size.toStringAsFixed(decimals)} ${suffixes[i]}';
}

/// Formats a transfer rate with binary units.
String formatSpeed(double bytesPerSec, {int decimals = 1}) {
  const suffixes = ['B/s', 'KB/s', 'MB/s', 'GB/s'];
  var size = bytesPerSec;
  var i = 0;
  while (size >= 1024 && i < suffixes.length - 1) {
    size /= 1024;
    i++;
  }
  return '${size.toStringAsFixed(decimals)} ${suffixes[i]}';
}

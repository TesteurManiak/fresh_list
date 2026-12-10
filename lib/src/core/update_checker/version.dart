import 'package:flutter/foundation.dart';

/// Representation of a version string in the format
/// `major.minor.patch[+build]` (with an optional leading `v`).
@immutable
class const Version({
  required final int major,
  required final int minor,
  required final int patch,
  final int build = 0,
}) implements Comparable<Version> {
  this
    : assert(major >= 0),
      assert(minor >= 0),
      assert(patch >= 0),
      assert(build >= 0);

  factory parse(String version) {
    final match = _versionPattern.firstMatch(version.trim());
    if (match == null) {
      throw FormatException('Invalid version format', version);
    }

    return Version(
      major: int.parse(match.group(1)!),
      minor: int.parse(match.group(2)!),
      patch: int.parse(match.group(3)!),
      build: match.group(4) != null ? int.parse(match.group(4)!) : 0,
    );
  }

  static final RegExp _versionPattern = RegExp(
    r'^[vV]?(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?$',
  );

  static Version? tryParse(String version) {
    try {
      return Version.parse(version);
    } on FormatException {
      return null;
    }
  }

  @override
  int compareTo(Version other) {
    final majorCmp = major.compareTo(other.major);
    if (majorCmp != 0) return majorCmp;
    final minorCmp = minor.compareTo(other.minor);
    if (minorCmp != 0) return minorCmp;
    final patchCmp = patch.compareTo(other.patch);
    if (patchCmp != 0) return patchCmp;
    return build.compareTo(other.build);
  }

  bool operator >(Version other) => compareTo(other) > 0;
  bool operator >=(Version other) => compareTo(other) >= 0;
  bool operator <(Version other) => compareTo(other) < 0;
  bool operator <=(Version other) => compareTo(other) <= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Version &&
          major == other.major &&
          minor == other.minor &&
          patch == other.patch &&
          build == other.build;

  @override
  int get hashCode => Object.hash(major, minor, patch, build);

  @override
  String toString() => '$major.$minor.$patch+$build';
}

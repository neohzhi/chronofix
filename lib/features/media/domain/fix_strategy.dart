enum FixStrategy {
  metadataThenFilename('Auto fix'),
  metadataOnly('Photo info'),
  filenameOnly('File name'),
  googleTakeout('Google Takeout'),
  metaExport('Facebook and Instagram'),
  manual('Manual edit');

  const FixStrategy(this.label);

  final String label;

  /// Label for a stored strategy name; unknown names are shown as stored.
  static String labelFor(String name) {
    for (final s in values) {
      if (s.name == name) return s.label;
    }
    return name;
  }
}

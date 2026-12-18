/// Build flavor selected with `--dart-define=FLAVOR=dev|stage|prod`.
///
/// Always pass the flag together with Gradle's `--flavor`:
/// `flutter run --flavor stage --dart-define=FLAVOR=stage`.
enum Flavor {
  dev,
  stage,
  prod;

  /// The flavor this build runs under. Defaults to [Flavor.dev] so a bare
  /// `flutter run` keeps working; CI and release builds pass the flag.
  static final Flavor current = Flavor.values.firstWhere(
    (flavor) =>
        flavor.name ==
        const String.fromEnvironment('FLAVOR', defaultValue: 'dev'),
    orElse: () => Flavor.dev,
  );
}

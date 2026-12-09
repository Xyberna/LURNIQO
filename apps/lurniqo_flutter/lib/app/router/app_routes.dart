/// Stable route paths and names.
abstract final class AppRoutes {
  static const home = '/';
  static const homeName = 'home';

  static const catalogue = '/catalogue';
  static const catalogueName = 'catalogue';

  static const catalogueItem = '/catalogue/:id';
  static const catalogueItemName = 'catalogueItem';

  static const profile = '/profile';
  static const profileName = 'profile';

  /// Builds the detail path for a catalogue item id.
  static String catalogueItemPath(String id) => '/catalogue/$id';

  const AppRoutes._();
}

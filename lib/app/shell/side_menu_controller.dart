import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the side-menu collapsed/expanded choice is saved.
abstract interface class SideMenuStore {
  /// The saved choice, or null if none was saved yet.
  bool? readCollapsed();

  Future<void> writeCollapsed({required bool collapsed});
}

/// Saves the choice on this device with shared_preferences.
class SharedPrefsSideMenuStore implements SideMenuStore {
  SharedPrefsSideMenuStore._(this._prefs);

  static const String _key = 'side_menu_collapsed';

  final SharedPreferencesWithCache _prefs;

  static Future<SharedPrefsSideMenuStore> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {_key}),
    );
    return SharedPrefsSideMenuStore._(prefs);
  }

  @override
  bool? readCollapsed() => _prefs.getBool(_key);

  @override
  Future<void> writeCollapsed({required bool collapsed}) =>
      _prefs.setBool(_key, collapsed);
}

/// Keeps the choice in memory only. Used in tests.
class InMemorySideMenuStore implements SideMenuStore {
  InMemorySideMenuStore({this.collapsed});

  bool? collapsed;

  @override
  bool? readCollapsed() => collapsed;

  @override
  Future<void> writeCollapsed({required bool collapsed}) async {
    this.collapsed = collapsed;
  }
}

/// Whether the wide-screen side menu is collapsed to an icon rail.
class SideMenuController extends ChangeNotifier {
  SideMenuController(this._store)
    : _collapsed = _store.readCollapsed() ?? false;

  final SideMenuStore _store;
  bool _collapsed;

  bool get collapsed => _collapsed;

  void toggle() {
    _collapsed = !_collapsed;
    notifyListeners();
    _store.writeCollapsed(collapsed: _collapsed);
  }
}

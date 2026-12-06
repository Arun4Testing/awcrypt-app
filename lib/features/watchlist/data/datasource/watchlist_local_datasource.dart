// ============================================================================
// File    : watchlist_local_datasource.dart
// Layer   : Data / Datasource
// Feature : Watchlist
// Purpose : Stores the watchlist directly in SharedPreferences as an ordered
//           list of Binance pair symbols (newest first), e.g. ['SOLUSDT','BTCUSDT'].
// ============================================================================

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failure.dart';

/// Contract for the local watchlist storage.
abstract class WatchlistLocalDataSource {
  Future<List<String>> getIds();

  Future<void> add(String coinId);

  Future<void> remove(String coinId);
}

/// [WatchlistLocalDataSource] backed by [SharedPreferences].
class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  WatchlistLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  List<String> _read() => List<String>.of(
      _prefs.getStringList(AppConstants.watchlistKey) ?? const <String>[]);

  @override
  Future<List<String>> getIds() async => _read();

  /// Saves [ids]; any storage problem becomes a [Failure] so the bloc can roll back.
  Future<void> _write(List<String> ids) async {
    try {
      final ok = await _prefs.setStringList(AppConstants.watchlistKey, ids);
      if (!ok) throw const UnknownFailure('Could not save your watchlist.');
    } on Failure {
      rethrow;
    } catch (_) {
      throw const UnknownFailure('Could not save your watchlist.');
    }
  }

  @override
  Future<void> add(String coinId) async {
    final ids = _read()..remove(coinId);
    await _write([coinId, ...ids]);
  }

  @override
  Future<void> remove(String coinId) async {
    final ids = _read()..remove(coinId);
    await _write(ids);
  }
}

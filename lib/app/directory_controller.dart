import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:om_offline_sync/om_offline_sync.dart';

/// Keeps the [WmsDirectory] (names of locations, SKUs, warehouses, lots) in
/// memory so that screens can show codes synchronously.
class DirectoryController extends ChangeNotifier {
  DirectoryController(WmsQueries queries) {
    _sub = queries.watchDirectory().listen((d) {
      _directory = d;
      notifyListeners();
    });
  }

  late final StreamSubscription<WmsDirectory> _sub;
  WmsDirectory _directory = WmsDirectory();

  WmsDirectory get directory => _directory;

  /// Warehouses are only worth showing when there is more than one.
  bool get multiWarehouse => _directory.warehouses.length > 1;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

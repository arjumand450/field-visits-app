import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../models/visit.dart';

class SyncService extends ChangeNotifier {
  static const _endpoint = 'https://jsonplaceholder.typicode.com/posts';
  static const _maxAttempts = 3; 
  static const _interval = Duration(minutes: 5);

  final Box<Visit> _visits;
  SyncService(this._visits);

  StreamSubscription<List<ConnectivityResult>>? _connSub;
  Timer? _timer;
  bool _online = false;
  bool isSyncing = false;

  bool get isOnline => _online;
  int get pendingCount => _visits.values.where((v) => !v.synced).length;

  bool _hasNetwork(List<ConnectivityResult> r) =>
      r.any((e) => e != ConnectivityResult.none);

  Future<void> start() async {
    _online = _hasNetwork(await Connectivity().checkConnectivity());
    debugPrint('[Sync] started, online=$_online, pending=$pendingCount');

    _connSub = Connectivity().onConnectivityChanged.listen((r) {
      final nowOnline = _hasNetwork(r);
      final cameOnline = nowOnline && !_online;
      _online = nowOnline;
      debugPrint('[Sync] connectivity changed, online=$_online');
      notifyListeners();
      if (cameOnline) syncNow();
    });

    
    _timer = Timer.periodic(_interval, (_) => syncNow());
    syncNow();
  }

  Future<void> syncNow() async {
    if (isSyncing) return;
    if (!_online) {
      debugPrint('[Sync] offline, skipping. pending=$pendingCount');
      return;
    }
    final pending = _visits.values.where((v) => !v.synced).toList();
    if (pending.isEmpty) {
      debugPrint('[Sync] nothing to sync');
      return;
    }

    isSyncing = true;
    notifyListeners();
    debugPrint('[Sync] syncing ${pending.length} visits...');

    for (final v in pending) {
      final ok = await _sendWithBackoff(v);
      if (ok) {
        
        await _visits.put(
          v.key,
          Visit(
            id: v.id,
            householdId: v.householdId,
            visitDate: v.visitDate,
            notes: v.notes,
            synced: true,
            photoPath: v.photoPath,
          ),
        );
        notifyListeners(); 
      }
    }

    isSyncing = false;
    debugPrint('[Sync] run finished, still pending=$pendingCount');
    notifyListeners();
  }

  
  Future<bool> _sendWithBackoff(Visit v) async {
    for (int attempt = 1; attempt <= _maxAttempts; attempt++) {
      debugPrint('[Sync] POST visit ${v.id}, attempt $attempt/$_maxAttempts');
      try {
        final res = await http
            .post(
              Uri.parse(_endpoint),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'id': v.id,
                'householdId': v.householdId,
                'visitDate': v.visitDate.toIso8601String(),
                'notes': v.notes,
                'photoPath': v.photoPath,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (res.statusCode == 200 || res.statusCode == 201) {
          debugPrint('[Sync] SUCCESS visit ${v.id} (${res.statusCode})');
          return true;
        }
        debugPrint('[Sync] FAILED visit ${v.id}, status ${res.statusCode}');
      } catch (e) {
        debugPrint('[Sync] FAILED visit ${v.id}, error: $e');
      }
      if (attempt < _maxAttempts) {
        final wait = Duration(seconds: 1 << attempt); // 2 s, 4 s
        debugPrint('[Sync] retrying visit ${v.id} in ${wait.inSeconds}s');
        await Future.delayed(wait);
      }
    }
    debugPrint('[Sync] giving up on ${v.id} for now, next run in 5 min');
    return false;
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _timer?.cancel();
    super.dispose();
  }
}
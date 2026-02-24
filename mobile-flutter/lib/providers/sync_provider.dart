import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/database_service.dart';
import '../services/api_service.dart';

class SyncProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  final ApiService _apiService = ApiService.instance;
  
  bool _isSyncing = false;
  DateTime? _lastSync;
  int _pendingCount = 0;
  String? _error;

  bool get isSyncing => _isSyncing;
  DateTime? get lastSync => _lastSync;
  int get pendingCount => _pendingCount;
  String? get error => _error;

  Future<void> checkPendingSync() async {
    final unsynced = await _dbService.getUnsyncedReports();
    _pendingCount = unsynced.length;
    notifyListeners();
  }

  Future<bool> hasInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Future<void> syncData() async {
    if (_isSyncing) return;

    _isSyncing = true;
    _error = null;
    notifyListeners();

    try {
      // Verificar conexión
      if (!await hasInternetConnection()) {
        throw Exception('No hay conexión a internet');
      }

      // Obtener reportes no sincronizados
      final unsyncedReports = await _dbService.getUnsyncedReports();
      
      if (unsyncedReports.isEmpty) {
        _lastSync = DateTime.now();
        _pendingCount = 0;
        _isSyncing = false;
        notifyListeners();
        return;
      }

      // Preparar datos para sincronización
      final reportsToSync = unsyncedReports.map((report) {
        return {
          'client_id': report['client_id'],
          'title': report['title'],
          'description': report['description'],
          'latitude': report['latitude'],
          'longitude': report['longitude'],
          'location_name': report['location_name'],
        };
      }).toList();

      final syncData = {
        'last_sync': _lastSync?.toIso8601String(),
        'reports': reportsToSync,
      };

      // Enviar al servidor
      final response = await _apiService.syncReports(syncData);

      // Marcar reportes como sincronizados
      final syncedReports = response['synced_reports'] as List;
      for (var i = 0; i < unsyncedReports.length; i++) {
        if (i < syncedReports.length) {
          final serverId = syncedReports[i]['id'];
          await _dbService.markReportAsSynced(
            unsyncedReports[i]['id'],
            serverId,
          );
        }
      }

      _lastSync = DateTime.now();
      _pendingCount = 0;
      _isSyncing = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> autoSync() async {
    if (await hasInternetConnection()) {
      await syncData();
    }
  }
}

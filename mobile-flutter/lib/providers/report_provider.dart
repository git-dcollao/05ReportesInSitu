import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/api_service.dart';
import 'package:uuid/uuid.dart';

class ReportProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  final ApiService _apiService = ApiService.instance;
  
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadReports() async {
    _isLoading = true;
    notifyListeners();

    try {
      _reports = await _dbService.getAllReports();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> createReport({
    required String title,
    String? description,
    String? latitude,
    String? longitude,
    String? locationName,
  }) async {
    final now = DateTime.now().toIso8601String();
    final clientId = const Uuid().v4();

    final report = {
      'client_id': clientId,
      'user_id': 1, // TODO: Obtener del AuthProvider
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
      'status': 'draft',
      'created_at': now,
      'updated_at': now,
      'synced': 0,
    };

    final id = await _dbService.createReport(report);
    await loadReports();
    return id;
  }

  Future<void> updateReport(int id, Map<String, dynamic> updates) async {
    updates['updated_at'] = DateTime.now().toIso8601String();
    updates['synced'] = 0; // Marcar como no sincronizado
    await _dbService.updateReport(id, updates);
    await loadReports();
  }

  Future<void> deleteReport(int id) async {
    await _dbService.deleteReport(id);
    await loadReports();
  }

  Future<Map<String, dynamic>?> getReport(int id) async {
    return await _dbService.getReport(id);
  }

  Future<List<Map<String, dynamic>>> getReportImages(int reportId) async {
    return await _dbService.getReportImages(reportId);
  }

  Future<List<Map<String, dynamic>>> getReportAudios(int reportId) async {
    return await _dbService.getReportAudios(reportId);
  }

  Future<int> addImage({
    required int reportId,
    required String filename,
    required String filePath,
    int? fileSize,
    String? description,
  }) async {
    final now = DateTime.now().toIso8601String();
    final image = {
      'report_id': reportId,
      'filename': filename,
      'file_path': filePath,
      'file_size': fileSize,
      'description': description,
      'created_at': now,
      'synced': 0,
    };

    return await _dbService.createImage(image);
  }

  Future<int> addAudio({
    required int reportId,
    required String filename,
    required String filePath,
    int? fileSize,
    int? duration,
  }) async {
    final now = DateTime.now().toIso8601String();
    final audio = {
      'report_id': reportId,
      'filename': filename,
      'file_path': filePath,
      'file_size': fileSize,
      'duration': duration,
      'created_at': now,
      'synced': 0,
    };

    return await _dbService.createAudio(audio);
  }
}

class ApiConfig {
  // Para emulador Android usar: 'http://10.0.2.2:8888/api'
  // Para dispositivo físico en misma red: 'http://TU_IP:8888/api'
  // Para iOS Simulator: 'http://localhost:8888/api'
  static const String baseUrl = 'http://10.0.2.2:8888/api';
  
  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';
  static const String reports = '/reports';
  static const String sync = '/sync';
  static const String uploadImage = '/files/upload-image';
  static const String uploadAudio = '/files/upload-audio';
  
  // Configuración
  static const int connectionTimeout = 30000; // 30 segundos
  static const int receiveTimeout = 30000;
}

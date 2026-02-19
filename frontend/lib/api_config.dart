class ApiConfig {
  // For Android Emulator, use 'http://10.0.2.2'
  // For Android Emulator, use 'http://10.0.2.2'
  // For iOS Simulator, Web, or Windows, use 'http://localhost'
  static const String baseUrl = 'http://localhost';
  
  static const String USER_SERVICE = '$baseUrl:8000';
  static const String PRODUCT_SERVICE = '$baseUrl:8000';
  static const String CART_SERVICE = '$baseUrl:8000';
  static const String DELIVERY_SERVICE = '$baseUrl:8000';
}

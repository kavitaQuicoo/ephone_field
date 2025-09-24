class ServerException implements Exception {
  final String type;
  final int code;
  final String? serverMessage;

  ServerException({required this.type, required this.code, this.serverMessage});

  @override
  String toString() => 'ServerException($code): $type';
}
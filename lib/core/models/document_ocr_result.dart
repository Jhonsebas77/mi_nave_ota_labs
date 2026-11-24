part of 'models.dart';

class DocumentOcrResult {
  const DocumentOcrResult({
    required this.entityName,
    required this.expirationDate,
  });
  final String entityName;
  final DateTime expirationDate;
}

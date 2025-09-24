// enum DocumentStatus {
//   pending('Pending'),
//   verified('Verified'),
//   rejected('Rejected');

//   final String title;

//   const DocumentStatus(this.title);
// }

class DocumentStatus {
  final String title;
  final String text;

  const DocumentStatus._(this.title, this.text);

  static const DocumentStatus pending = DocumentStatus._('Pending', "In Review");
  static const DocumentStatus verified = DocumentStatus._('Verified', "Verified");
  static const DocumentStatus rejected = DocumentStatus._('Rejected', "Rejected");

  static const List<DocumentStatus> values = [pending, verified, rejected];

  static DocumentStatus? get(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return pending;
      case 'verified':
        return verified;
      case 'rejected':
        return rejected;
      default:
        return null;
    }
  }

  @override
  String toString() => title;

  @override
  bool operator ==(Object other) =>
      other is DocumentStatus && other.title == title;

  @override
  int get hashCode => title.hashCode;
}

class DocumentItem {
  final String title;
  final String subtitle;
  DocumentStatus? status;
  final String pathName;

  DocumentItem({
    required this.title,
    required this.subtitle,
    this.status,
    required this.pathName,
  });

  void updateDocumentStatus(DocumentStatus? status) {
    this.status = status;
  }
}

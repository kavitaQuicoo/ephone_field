class DriverDocument {
  final int id;
  final String name;
  bool isAccept;

  DriverDocument({required this.id, required this.name, this.isAccept = false});

  void updateDocumentAcceptance(bool value) {
    isAccept = value;
  }
}

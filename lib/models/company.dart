enum CompanyStatus {
  unknown,
  interested,
  notInterested,
}

class Company {
  final String id;
  final String name;
  String? note;
  CompanyStatus status;

  Company({
    required this.id,
    required this.name,
    this.note,
    this.status = CompanyStatus.unknown,
  });

  // Factory to create from rough parsed text
  factory Company.fromName(String name) {
    return Company(
      id: DateTime.now().microsecondsSinceEpoch.toString() + name.hashCode.toString(),
      name: name.trim(),
    );
  }
}

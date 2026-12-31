class Student {
  const Student({required this.name, required this.email, this.phone});

  factory Student.fromEmail(String email) {
    final parts = email
        .split('@')
        .first
        .split('.')
        .where((part) => part.isNotEmpty && !part.contains(RegExp(r'\d')))
        .map((part) => part[0].toUpperCase() + part.substring(1).toLowerCase());
    return Student(
      name: parts.isEmpty ? 'NSUT Student' : parts.join(' '),
      email: email,
    );
  }

  final String name;
  final String email;
  final String? phone;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

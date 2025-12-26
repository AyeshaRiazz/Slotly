// lib/models/doctor.dart
class Doctor {
  final String id;
  final String name;
  final String department;
  final String specialist;
  final String education;
  final String phone;
  final int fees;
  final List<String> timeSlots;
  final String status;
  final String registeredBy;
  final String createdAt;

  Doctor({
    required this.id,
    required this.name,
    required this.department,
    required this.specialist,
    required this.education,
    required this.phone,
    required this.fees,
    required this.timeSlots,
    required this.status,
    required this.registeredBy,
    required this.createdAt,
  });

  factory Doctor.fromFirestore(Map<String, dynamic> data, String docId) {
    // Parse Firestore REST API response format
    final fields = data['fields'] ?? {};

    // Helper function to extract values from Firestore format
    dynamic extractField(String fieldName) {
      final field = fields[fieldName];
      if (field == null) return null;

      if (field.containsKey('stringValue')) return field['stringValue'];
      if (field.containsKey('integerValue')) return int.tryParse(field['integerValue']);
      if (field.containsKey('arrayValue')) {
        final values = field['arrayValue']['values'] as List?;
        return values?.map((v) => v['stringValue'] as String).toList() ?? [];
      }
      return null;
    }

    return Doctor(
      id: docId,
      name: extractField('name') as String? ?? '',
      department: extractField('department') as String? ?? '',
      specialist: extractField('specialist') as String? ?? '',
      education: extractField('education') as String? ?? '',
      phone: extractField('phone') as String? ?? '',
      fees: (extractField('fees') as int?) ?? 0,
      timeSlots: (extractField('timeSlots') as List<String>?) ?? [],
      status: extractField('status') as String? ?? 'active',
      registeredBy: extractField('registeredBy') as String? ?? '',
      createdAt: extractField('createdAt') as String? ?? '',
    );
  }
}
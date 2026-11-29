// models.dart – data classes for LegalNepal frontend

class User {
  final String id;
  final String fullName;
  final String emailOrPhone;
  final String role; // 'client' or 'lawyer'
  User({
    required this.id,
    required this.fullName,
    required this.emailOrPhone,
    required this.role,
  });
}

class Category {
  final String id;
  final String title;
  final String? description;
  const Category({required this.id, required this.title, this.description});

  factory Category.fromApi(Map<String, dynamic> json) => Category(
        id: json['slug']?.toString() ?? json['id'].toString(),
        title: json['name']?.toString() ?? '',
        description: json['description']?.toString(),
      );
}

class Lawyer {
  final String id;
  final String userId;
  final String name;
  final String specialization;
  final int experienceYears;
  final String location;
  final List<String> languages;
  final double? fee; // per consultation
  final bool verified;
  final String avatarUrl;
  Lawyer({
    required this.id,
    this.userId = '',
    required this.name,
    required this.specialization,
    required this.experienceYears,
    required this.location,
    required this.languages,
    this.fee,
    this.verified = false,
    required this.avatarUrl,
  });

  factory Lawyer.fromApi(Map<String, dynamic> json) {
    final specializations =
        (json['specializations'] as List<dynamic>? ?? const [])
            .map((item) => item.toString())
            .toList();
    final apiName = (json['name'] as String?)?.trim();
    return Lawyer(
      id: json['id'].toString(),
      userId: json['user'].toString(),
      name: apiName == null || apiName.isEmpty ? 'Lawyer' : apiName,
      specialization: specializations.isEmpty
          ? 'General Practice'
          : specializations.join(', '),
      experienceYears: (json['years_experience'] as num?)?.toInt() ?? 0,
      location: (json['city'] as String?) ?? '',
      languages: const [],
      fee: double.tryParse(json['consultation_fee']?.toString() ?? ''),
      verified: json['is_verified'] as bool? ?? false,
      avatarUrl: '',
    );
  }
}

class Guide {
  final String id;
  final String slug;
  final String title;
  final String category;
  final String summary;
  final int readingTimeMins;
  final String content; // full article markdown/plain text
  Guide({
    required this.id,
    required this.slug,
    required this.title,
    required this.category,
    required this.summary,
    required this.readingTimeMins,
    required this.content,
  });

  factory Guide.fromApi(Map<String, dynamic> json) => Guide(
        id: json['id'].toString(),
        slug: json['slug']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        category: json['category_name']?.toString() ?? '',
        summary: json['summary']?.toString() ?? '',
        readingTimeMins:
            ((json['content']?.toString().split(RegExp(r'\s+')).length ?? 0) /
                    200)
                .ceil(),
        content: json['content']?.toString() ?? '',
      );
}

class Consultation {
  final String id;
  final String clientId;
  final String lawyerId;
  final String category;
  final DateTime preferredDate;
  final String method; // 'in-person' or 'online'
  final String status; // 'pending', 'accepted', 'completed', 'cancelled'
  final String? notes;
  Consultation({
    required this.id,
    required this.clientId,
    required this.lawyerId,
    required this.category,
    required this.preferredDate,
    required this.method,
    required this.status,
    this.notes,
  });
}

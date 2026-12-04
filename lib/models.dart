// models.dart – data classes for LegalNepal frontend

import 'package:flutter/material.dart';

class User {
  final String id;
  final String fullName;
  final String emailOrPhone;
  final String role; // 'client' or 'lawyer'
  final String? avatarUrl;
  final String? bio;
  final String? location;
  final List<String>? languages;
  final int? experienceYears;
  final bool verified;

  User({
    required this.id,
    required this.fullName,
    required this.emailOrPhone,
    required this.role,
    this.avatarUrl,
    this.bio,
    this.location,
    this.languages,
    this.experienceYears,
    this.verified = false,
  });

  User copyWith({
    String? id,
    String? fullName,
    String? emailOrPhone,
    String? role,
    String? avatarUrl,
    String? bio,
    String? location,
    List<String>? languages,
    int? experienceYears,
    bool? verified,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      emailOrPhone: emailOrPhone ?? this.emailOrPhone,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      languages: languages ?? this.languages,
      experienceYears: experienceYears ?? this.experienceYears,
      verified: verified ?? this.verified,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final firstName = json['first_name']?.toString() ?? '';
    final lastName = json['last_name']?.toString() ?? '';
    final combinedName = '$firstName $lastName'.trim();
    return User(
      id: json['id']?.toString() ?? '',
      fullName: json['full_name'] ?? json['name'] ?? combinedName,
      emailOrPhone:
          json['email_or_phone'] ?? json['phone'] ?? json['email'] ?? '',
      role: json['role'] ?? 'client',
      avatarUrl: json['avatar_url'],
      bio: json['bio'],
      location: json['location'],
      languages: json['languages'] != null
          ? List<String>.from(json['languages'])
          : null,
      experienceYears: json['experience_years'],
      verified: json['verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email_or_phone': emailOrPhone,
      'role': role,
      'avatar_url': avatarUrl,
      'bio': bio,
      'location': location,
      'languages': languages,
      'experience_years': experienceYears,
      'verified': verified,
    };
  }
}

class Category {
  final String id;
  final String title;
  final String? description;
  final String? iconName;

  const Category({
    required this.id,
    required this.title,
    this.description,
    this.iconName,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? json['name'] ?? '',
      description: json['description'],
      iconName: json['icon_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon_name': iconName,
    };
  }
}

class Lawyer {
  final String id; // LawyerProfile ID
  final String userId; // User ID (required for booking consultations)
  final String name;
  final String specialization;
  final int experienceYears;
  final String location;
  final List<String> languages;
  final double? fee; // per consultation
  final bool verified;
  final String avatarUrl;
  final double? rating;
  final int? reviewCount;
  final bool isDemo;
  final String? bio;
  final List<String>? practiceAreas;
  final String? education;
  final String? barNumber;

  Lawyer({
    required this.id,
    required this.userId,
    required this.name,
    required this.specialization,
    required this.experienceYears,
    required this.location,
    required this.languages,
    this.fee,
    this.verified = false,
    required this.avatarUrl,
    this.rating,
    this.reviewCount,
    this.isDemo = false,
    this.bio,
    this.practiceAreas,
    this.education,
    this.barNumber,
  });

  Lawyer copyWith({
    String? id,
    String? userId,
    String? name,
    String? specialization,
    int? experienceYears,
    String? location,
    List<String>? languages,
    double? fee,
    bool? verified,
    String? avatarUrl,
    double? rating,
    int? reviewCount,
    bool? isDemo,
    String? bio,
    List<String>? practiceAreas,
    String? education,
    String? barNumber,
  }) {
    return Lawyer(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      specialization: specialization ?? this.specialization,
      experienceYears: experienceYears ?? this.experienceYears,
      location: location ?? this.location,
      languages: languages ?? this.languages,
      fee: fee ?? this.fee,
      verified: verified ?? this.verified,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isDemo: isDemo ?? this.isDemo,
      bio: bio ?? this.bio,
      practiceAreas: practiceAreas ?? this.practiceAreas,
      education: education ?? this.education,
      barNumber: barNumber ?? this.barNumber,
    );
  }

  factory Lawyer.fromJson(Map<String, dynamic> json) {
    final spec = json['specialization'] ??
        (json['specializations'] is List &&
                (json['specializations'] as List).isNotEmpty
            ? (json['specializations'] as List).first.toString()
            : (json['specializations']?.toString() ?? 'General Practice'));
    final loc =
        json['location'] ?? json['city'] ?? json['office_address'] ?? 'Nepal';
    final feeVal = json['fee'] ?? json['consultation_fee'];
    final feeDouble = feeVal is num
        ? feeVal.toDouble()
        : double.tryParse(feeVal?.toString() ?? '');
    final ratingVal = json['rating'];
    final ratingDouble = ratingVal is num
        ? ratingVal.toDouble()
        : double.tryParse(ratingVal?.toString() ?? '');
    final expYears = json['experience_years'] ?? json['years_experience'] ?? 0;
    final isVer = json['verified'] ?? json['is_verified'] ?? false;
    List<String>? practiceList;
    if (json['practice_areas'] != null) {
      practiceList = List<String>.from(json['practice_areas']);
    } else if (json['specializations'] is List) {
      practiceList =
          (json['specializations'] as List).map((e) => e.toString()).toList();
    }

    // Get user ID from various possible fields
    final userId = json['user']?.toString() ??
        json['user_id']?.toString() ??
        json['lawyer_user_id']?.toString() ??
        '';

    return Lawyer(
      id: json['id']?.toString() ?? '',
      userId: userId,
      name: json['name'] ?? json['user_name'] ?? 'Lawyer',
      specialization: spec,
      experienceYears:
          expYears is int ? expYears : int.tryParse(expYears.toString()) ?? 0,
      location: loc,
      languages: json['languages'] != null
          ? List<String>.from(json['languages'])
          : ['Nepali', 'English'],
      fee: feeDouble,
      verified: isVer == true || isVer == 'true',
      avatarUrl: json['avatar_url'] ?? '',
      rating: ratingDouble,
      reviewCount: json['review_count'],
      isDemo: json['is_demo'] == true,
      bio: json['bio'],
      practiceAreas: practiceList,
      education: json['education'],
      barNumber: json['bar_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'specialization': specialization,
      'experience_years': experienceYears,
      'location': location,
      'languages': languages,
      'fee': fee,
      'verified': verified,
      'avatar_url': avatarUrl,
      'rating': rating,
      'review_count': reviewCount,
      'is_demo': isDemo,
      'bio': bio,
      'practice_areas': practiceAreas,
      'education': education,
      'bar_number': barNumber,
    };
  }
}

class Guide {
  final String id;
  final String title;
  final String category;
  final String summary;
  final int readingTimeMins;
  final String content; // full article markdown/plain text
  final String? coverImageUrl;
  final DateTime? publishedAt;
  final String? authorName;
  final String? sourceUrl;

  Guide({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.readingTimeMins,
    required this.content,
    this.coverImageUrl,
    this.publishedAt,
    this.authorName,
    this.sourceUrl,
  });

  factory Guide.fromJson(Map<String, dynamic> json) {
    final content = json['content']?.toString() ?? '';
    final readingMinutes =
        ((content.trim().split(RegExp(r'\s+')).length) / 200).ceil();
    return Guide(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category_name']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      readingTimeMins: readingMinutes,
      content: content,
      publishedAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      authorName: json['author_name'],
      sourceUrl: json['source_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'summary': summary,
      'reading_time_mins': readingTimeMins,
      'content': content,
      'cover_image_url': coverImageUrl,
      'published_at': publishedAt?.toIso8601String(),
      'author_name': authorName,
      'source_url': sourceUrl,
    };
  }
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
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Lawyer? lawyer;
  final String? meetingLink;
  final String? address;
  final bool hasReview;
  final String? clientName;
  final String? lawyerName;

  Consultation({
    required this.id,
    required this.clientId,
    required this.lawyerId,
    required this.category,
    required this.preferredDate,
    required this.method,
    required this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.lawyer,
    this.meetingLink,
    this.address,
    this.hasReview = false,
    this.clientName,
    this.lawyerName,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    final rawDate = json['preferred_date'] ?? json['scheduled_at'];
    final parsedDate = rawDate != null
        ? (DateTime.tryParse(rawDate.toString()) ?? DateTime.now())
        : DateTime.now();

    Lawyer? lawyerObj;
    if (json['lawyer'] is Map) {
      lawyerObj = Lawyer.fromJson(Map<String, dynamic>.from(json['lawyer']));
    } else if (json['lawyer_details'] is Map) {
      lawyerObj =
          Lawyer.fromJson(Map<String, dynamic>.from(json['lawyer_details']));
    } else if (json['lawyer_name'] != null) {
      lawyerObj = Lawyer(
        id: json['lawyer']?.toString() ?? json['lawyer_id']?.toString() ?? '',
        userId:
            json['lawyer']?.toString() ?? json['lawyer_id']?.toString() ?? '',
        name: json['lawyer_name'],
        specialization: json['subject'] ?? json['category'] ?? 'General Law',
        experienceYears: 0,
        location: 'Kathmandu',
        languages: const ['Nepali', 'English'],
        avatarUrl: '',
      );
    }

    final rawLawyerId = json['lawyer_id'] ??
        (json['lawyer'] is Map ? json['lawyer']['id'] : json['lawyer']);
    final rawClientId = json['client_id'] ??
        (json['client'] is Map ? json['client']['id'] : json['client']);

    final rawStatus = json['status']?.toString() ?? 'pending';

    return Consultation(
      id: json['id']?.toString() ?? '',
      clientId: rawClientId?.toString() ?? '',
      lawyerId: rawLawyerId?.toString() ?? '',
      category: json['category'] ?? json['subject'] ?? 'General Law',
      preferredDate: parsedDate,
      method: json['method'] ?? 'online',
      status: rawStatus == 'requested' ? 'pending' : rawStatus,
      notes: json['notes'] ?? json['description'] ?? json['lawyer_notes'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      lawyer: lawyerObj,
      meetingLink: json['meeting_link'],
      address: json['address'],
      hasReview: json['has_review'] == true,
      clientName: json['client_name']?.toString(),
      lawyerName: json['lawyer_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'lawyer_id': lawyerId,
      'category': category,
      'preferred_date': preferredDate.toIso8601String(),
      'method': method,
      'status': status,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'lawyer': lawyer?.toJson(),
      'meeting_link': meetingLink,
      'address': address,
      'has_review': hasReview,
      'client_name': clientName,
      'lawyer_name': lawyerName,
    };
  }

  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'accepted':
        return const Color(0xFF10B981);
      case 'completed':
        return const Color(0xFF6366F1);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String getStatusLabel() {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'accepted':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.capitalize();
    }
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String body;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.body,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id']?.toString() ?? '',
        senderId: json['sender']?.toString() ?? '',
        senderName: json['sender_name']?.toString() ?? 'Participant',
        body: json['body']?.toString() ?? '',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')
                ?.toLocal() ??
            DateTime.now(),
      );
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

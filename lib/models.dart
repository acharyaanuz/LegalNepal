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
      emailOrPhone: json['email_or_phone'] ?? json['phone'] ?? json['email'] ?? '',
      role: json['role'] ?? 'client',
      avatarUrl: json['avatar_url'],
      bio: json['bio'],
      location: json['location'],
      languages: json['languages'] != null ? List<String>.from(json['languages']) : null,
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
      title: json['title'] ?? '',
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
  final String id;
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
  final String? bio;
  final List<String>? practiceAreas;
  final String? education;
  final String? barNumber;

  Lawyer({
    required this.id,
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
    this.bio,
    this.practiceAreas,
    this.education,
    this.barNumber,
  });

  Lawyer copyWith({
    String? id,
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
    String? bio,
    List<String>? practiceAreas,
    String? education,
    String? barNumber,
  }) {
    return Lawyer(
      id: id ?? this.id,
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
      bio: bio ?? this.bio,
      practiceAreas: practiceAreas ?? this.practiceAreas,
      education: education ?? this.education,
      barNumber: barNumber ?? this.barNumber,
    );
  }

  factory Lawyer.fromJson(Map<String, dynamic> json) {
    return Lawyer(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      specialization: json['specialization'] ?? '',
      experienceYears: json['experience_years'] ?? 0,
      location: json['location'] ?? '',
      languages: json['languages'] != null ? List<String>.from(json['languages']) : [],
      fee: json['fee']?.toDouble(),
      verified: json['verified'] ?? false,
      avatarUrl: json['avatar_url'] ?? '',
      rating: json['rating']?.toDouble(),
      reviewCount: json['review_count'],
      bio: json['bio'],
      practiceAreas: json['practice_areas'] != null ? List<String>.from(json['practice_areas']) : null,
      education: json['education'],
      barNumber: json['bar_number'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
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
  });

  factory Guide.fromJson(Map<String, dynamic> json) {
    return Guide(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? '',
      summary: json['summary'] ?? '',
      readingTimeMins: json['reading_time_mins'] ?? 0,
      content: json['content'] ?? '',
      coverImageUrl: json['cover_image_url'],
      publishedAt: json['published_at'] != null ? DateTime.parse(json['published_at']) : null,
      authorName: json['author_name'],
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
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    return Consultation(
      id: json['id']?.toString() ?? '',
      clientId: json['client_id']?.toString() ?? '',
      lawyerId: json['lawyer_id']?.toString() ?? '',
      category: json['category'] ?? '',
      preferredDate: json['preferred_date'] != null ? DateTime.parse(json['preferred_date']) : DateTime.now(),
      method: json['method'] ?? 'online',
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      lawyer: json['lawyer'] != null ? Lawyer.fromJson(json['lawyer']) : null,
      meetingLink: json['meeting_link'],
      address: json['address'],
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

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
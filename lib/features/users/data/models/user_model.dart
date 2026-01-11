import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String firstName;
  @HiveField(3)
  final String lastName;
  @HiveField(4)
  final String avatar;

  UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      avatar: json['avatar'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'avatar': avatar,
    };
  }

  String get fullName => '$firstName $lastName';
}

@HiveType(typeId: 1)
class UserListResponse {
  @HiveField(0)
  final int page;
  @HiveField(1)
  final int perPage;
  @HiveField(2)
  final int total;
  @HiveField(3)
  final int totalPages;
  @HiveField(4)
  final List<UserModel> users;
  @HiveField(5)
  final Support? support;
  @HiveField(6)
  final Meta? meta;

  UserListResponse({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
    required this.users,
    this.support,
    this.meta,
  });

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    return UserListResponse(
      page: json['page'] ?? 1,
      perPage: json['per_page'] ?? 12,
      total: json['total'] ?? 0,
      totalPages: json['total_pages'] ?? 1,
      users: (json['data'] as List).map((userJson) => UserModel.fromJson(userJson)).toList(),
      support: json['support'] != null ? Support.fromJson(json['support']) : null,
      meta: json['_meta'] != null ? Meta.fromJson(json['_meta']) : null,
    );
  }
}

@HiveType(typeId: 2)
class Support {
  @HiveField(0)
  final String url;
  @HiveField(1)
  final String text;

  Support({
    required this.url,
    required this.text,
  });

  factory Support.fromJson(Map<String, dynamic> json) {
    return Support(
      url: json['url'] ?? '',
      text: json['text'] ?? '',
    );
  }
}

@HiveType(typeId: 3)
class Meta {
  @HiveField(0)
  final String poweredBy;
  @HiveField(1)
  final String docsUrl;
  @HiveField(2)
  final String upgradeUrl;
  @HiveField(3)
  final String exampleUrl;
  @HiveField(4)
  final String variant;
  @HiveField(5)
  final String message;
  @HiveField(6)
  final Cta? cta;

  Meta({
    required this.poweredBy,
    required this.docsUrl,
    required this.upgradeUrl,
    required this.exampleUrl,
    required this.variant,
    required this.message,
    this.cta,
  });

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      poweredBy: json['powered_by'] ?? '',
      docsUrl: json['docs_url'] ?? '',
      upgradeUrl: json['upgrade_url'] ?? '',
      exampleUrl: json['example_url'] ?? '',
      variant: json['variant'] ?? '',
      message: json['message'] ?? '',
      cta: json['cta'] != null ? Cta.fromJson(json['cta']) : null,
    );
  }
}

@HiveType(typeId: 4)
class Cta {
  @HiveField(0)
  final String label;
  @HiveField(1)
  final String url;

  Cta({
    required this.label,
    required this.url,
  });

  factory Cta.fromJson(Map<String, dynamic> json) {
    return Cta(
      label: json['label'] ?? '',
      url: json['url'] ?? '',
    );
  }
}

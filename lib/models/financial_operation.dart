import 'package:uuid/uuid.dart';

class Expense {
  Expense({
    String? id,
    required this.title,
    required this.category,
    required this.amount,
    required this.owner,
    this.ownerId,
    required this.date,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final String category;
  final double amount;
  final String owner;
  final String? ownerId;
  final DateTime date;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'owner': owner,
        'ownerId': ownerId,
        'date': date.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String?,
        title: json['title'] as String,
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        owner: json['owner'] as String,
        ownerId: json['ownerId'] as String?,
        date: DateTime.parse(json['date'] as String),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
}

class Income {
  Income({
    String? id,
    required this.title,
    required this.amount,
    required this.owner,
    this.ownerId,
    required this.date,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final double amount;
  final String owner;
  final String? ownerId;
  final DateTime date;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'owner': owner,
        'ownerId': ownerId,
        'date': date.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Income.fromJson(Map<String, dynamic> json) => Income(
        id: json['id'] as String?,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        owner: json['owner'] as String,
        ownerId: json['ownerId'] as String?,
        date: DateTime.parse(json['date'] as String),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
}

class Transfer {
  Transfer({
    String? id,
    this.title = '',
    required this.amount,
    required this.fromOwner,
    this.fromOwnerId,
    required this.toOwner,
    this.toOwnerId,
    required this.date,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final double amount;
  final String fromOwner;
  final String? fromOwnerId;
  final String toOwner;
  final String? toOwnerId;
  final DateTime date;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'fromOwner': fromOwner,
        'fromOwnerId': fromOwnerId,
        'toOwner': toOwner,
        'toOwnerId': toOwnerId,
        'date': date.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Transfer.fromJson(Map<String, dynamic> json) => Transfer(
        id: json['id'] as String?,
        title: json['title'] as String? ?? '',
        amount: (json['amount'] as num).toDouble(),
        fromOwner: json['fromOwner'] as String,
        fromOwnerId: json['fromOwnerId'] as String?,
        toOwner: json['toOwner'] as String,
        toOwnerId: json['toOwnerId'] as String?,
        date: DateTime.parse(json['date'] as String),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
}

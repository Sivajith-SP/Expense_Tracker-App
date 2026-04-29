import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id;
  final double amount;
  final String categoryName;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  ExpenseModel({
    required this.id,
    required this.amount,
    required this.categoryName,
    this.note,
    required this.date,
    required this.createdAt,
  });

  static DateTime _parse(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map, String docId) {
    return ExpenseModel(
      id: docId,
      amount: (map["amount"] as num).toDouble(),
      categoryName: map["categoryName"] ?? "",
      note: map["note"] ?? "",
      date: _parse(map["date"]),
      createdAt: _parse(map["createdAt"]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "amount": amount,
      "categoryName": categoryName,
      "note": note ?? "",
      "date": Timestamp.fromDate(date),
      "createdAt": Timestamp.now(),
    };
  }
}
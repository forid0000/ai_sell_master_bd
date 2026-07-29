import 'package:equatable/equatable.dart';

enum ExpenseCategory { rent, salary, electricity, transport, internet, marketing, misc }

class ExpenseModel extends Equatable {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;
  final String? receiptImageUrl;

  const ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
    this.receiptImageUrl,
  });

  @override
  List<Object?> get props => [id, title, amount, category, date, note, receiptImageUrl];
}

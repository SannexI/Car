import '../../domain/entities/expense_summary.dart';

class ExpenseSummaryModel extends ExpenseSummary {
  const ExpenseSummaryModel({
    required super.totalAmount, 
    required super.periodLabel,
  });

  factory ExpenseSummaryModel.fromMap(Map<String, dynamic> map) {
    return ExpenseSummaryModel(
      totalAmount: (map['totalAmount'] as num).toDouble(), 
      periodLabel: map['periodLabel'] as String,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'totalAmount':totalAmount,
      'periodLabel':periodLabel,
    };
  }
}
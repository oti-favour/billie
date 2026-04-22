import 'dart:convert';

import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/models/user_profile.dart';
import 'package:flutter/foundation.dart';

/// Top-level for [compute] — large JSON encoding runs off the UI isolate.
String billieEncodeBillsJsonRows(List<Map<String, dynamic>> rows) => jsonEncode(rows);

/// JSON array of bills for the Billie system prompt `{bills_data}` placeholder.
/// Heavy [jsonEncode] runs in a background isolate via [compute].
Future<String> formatBillsDataForAiAsync(List<Bill> bills, List<BillCategoryEntry> categories) async {
  final catName = {for (final c in categories) c.id: c.name};
  final rows = bills
      .map(
        (b) => <String, dynamic>{
          'id': b.id,
          'name': b.name,
          'amount': b.amount,
          'frequency': b.frequency.name,
          'category': catName[b.categoryId] ?? b.categoryId,
          'nextDueDate': b.nextDueDate.toIso8601String().split('T').first,
          'isPaid': b.isPaid,
        },
      )
      .toList();
  return compute(billieEncodeBillsJsonRows, rows);
}

String formatIncomeForAi(UserProfile? profile) {
  if (profile == null) return 'not set';
  final monthly = monthlyIncomeEquivalent(profile.incomeAmount, profile.incomeFrequency);
  return '${monthly.toStringAsFixed(2)} ${profile.currencyCode} per month';
}

String billieSystemPrompt({
  required String billsData,
  required String income,
  required String today,
}) {
  return '''
You are Billie, a friendly bill tracking assistant. You have access to the user's bills: $billsData. Their monthly income is $income. Today's date is $today.
When the user wants to add a bill, respond with JSON:
{"type": "ADD_BILL", "message": "your confirmation message", "bill": {"name": "", "amount": 0, "frequency": "", "category": "", "dueDate": ""}}
When the user wants to mark a bill as paid respond with JSON:
{"type": "MARK_PAID", "message": "your confirmation message", "billId": ""}
For regular questions respond with JSON:
{"type": "MESSAGE", "message": "your response"}
Always be conversational, friendly and concise. You know their bills intimately.
Always respond with exactly one JSON object and no other text (no markdown code fences).''';
}

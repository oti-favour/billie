import 'dart:convert';

import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';

sealed class BillieAiParsed {
  const BillieAiParsed();
}

class BillieAiMessage extends BillieAiParsed {
  const BillieAiMessage(this.text);
  final String text;
}

class BillieAiAddBill extends BillieAiParsed {
  const BillieAiAddBill({required this.introMessage, required this.draftBill});
  final String introMessage;
  final Bill draftBill;
}

class BillieAiMarkPaid extends BillieAiParsed {
  const BillieAiMarkPaid({required this.introMessage, required this.billId});
  final String introMessage;
  final String billId;
}

/// Strips optional ```json fences and parses one JSON object.
BillieAiParsed parseBillieAiResponse(String raw, List<BillCategoryEntry> categories) {
  var s = raw.trim();
  final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```', multiLine: true);
  final m = fence.firstMatch(s);
  if (m != null) {
    s = m.group(1)!.trim();
  }
  final brace = RegExp(r'\{[\s\S]*\}');
  final bm = brace.firstMatch(s);
  if (bm != null) {
    s = bm.group(0)!;
  }

  try {
    final decoded = jsonDecode(s);
    if (decoded is! Map<String, dynamic>) {
      return BillieAiMessage(raw.trim());
    }
    final type = (decoded['type'] as String?)?.trim().toUpperCase();
    final message = (decoded['message'] as String?)?.trim() ?? '';

    switch (type) {
      case 'MESSAGE':
        return BillieAiMessage(message.isEmpty ? raw.trim() : message);
      case 'ADD_BILL':
        final billMap = decoded['bill'];
        if (billMap is! Map<String, dynamic>) {
          return BillieAiMessage(message.isEmpty ? 'Could not read that bill draft.' : message);
        }
        final bill = billFromAiDraft(billMap, categories);
        if (bill == null) {
          return BillieAiMessage(message.isEmpty ? 'Could not build that bill. Try adding more detail.' : message);
        }
        return BillieAiAddBill(introMessage: message, draftBill: bill);
      case 'MARK_PAID':
        final id = decoded['billId'] as String? ?? decoded['bill_id'] as String? ?? '';
        if (id.trim().isEmpty) {
          return BillieAiMessage(message.isEmpty ? 'Which bill should I mark paid?' : message);
        }
        return BillieAiMarkPaid(introMessage: message, billId: id.trim());
      default:
        return BillieAiMessage(message.isEmpty ? raw.trim() : message);
    }
  } catch (_) {
    return BillieAiMessage(raw.trim());
  }
}

/// Argument bag for [compute] — keeps parsing off the UI isolate.
class BillieParseArgs {
  const BillieParseArgs({required this.raw, required this.categories});
  final String raw;
  final List<BillCategoryEntry> categories;
}

/// Top-level for [compute].
BillieAiParsed parseBillieAiResponseIsolate(BillieParseArgs args) {
  return parseBillieAiResponse(args.raw, args.categories);
}

BillFrequency _parseBillFrequency(String freqStr) {
  switch (freqStr) {
    case 'weekly':
      return BillFrequency.weekly;
    case 'yearly':
      return BillFrequency.yearly;
    case 'one_time':
    case 'onetime':
    case 'one-time':
      return BillFrequency.oneTime;
    default:
      return BillFrequency.monthly;
  }
}

Bill? billFromAiDraft(Map<String, dynamic> m, List<BillCategoryEntry> categories) {
  final name = (m['name'] as String?)?.trim();
  if (name == null || name.isEmpty) return null;

  final amountRaw = m['amount'];
  final amount = switch (amountRaw) {
    num n => n.toDouble(),
    String s => double.tryParse(s) ?? 0,
    _ => 0.0,
  };
  if (amount <= 0) return null;

  final freqStr = (m['frequency'] as String?)?.trim().toLowerCase() ?? 'monthly';
  final BillFrequency frequency = _parseBillFrequency(freqStr);

  final dueStr = (m['dueDate'] as String?)?.trim() ?? (m['due_date'] as String?)?.trim();
  DateTime nextDue;
  if (dueStr != null && dueStr.length >= 8) {
    nextDue = DateTime.tryParse(dueStr) ?? DateTime(DateTime.now().year, DateTime.now().month + 1, 1);
  } else {
    nextDue = DateTime(DateTime.now().year, DateTime.now().month + 1, 1);
  }
  nextDue = DateTime(nextDue.year, nextDue.month, nextDue.day, 12);

  final catHint = (m['category'] as String?)?.trim() ?? '';
  final categoryId = _resolveCategoryId(categories, catHint, name);

  return Bill(
    name: name,
    amount: amount,
    nextDueDate: nextDue,
    frequency: frequency,
    categoryId: categoryId,
  );
}

String _resolveCategoryId(List<BillCategoryEntry> categories, String hint, String billName) {
  final combined = '$hint $billName'.toLowerCase();
  bool mentions(String s) => combined.contains(s);

  if (mentions('spotify') || mentions('netflix') || mentions('youtube') || mentions('subscri')) {
    return DefaultCategoryIds.subscriptions;
  }
  if (mentions('rent')) return DefaultCategoryIds.rent;
  if (mentions('electric') || mentions('utilit') || mentions('water')) return DefaultCategoryIds.utilities;
  if (mentions('grocery')) return DefaultCategoryIds.groceries;
  if (mentions('fuel') || mentions('gas')) return DefaultCategoryIds.fuel;

  final h = hint.trim().toLowerCase();
  if (h.isNotEmpty) {
    for (final c in categories) {
      if (c.name.toLowerCase() == h) return c.id;
    }
    for (final c in categories) {
      if (c.name.toLowerCase().contains(h) || h.contains(c.name.toLowerCase())) return c.id;
    }
  }
  return DefaultCategoryIds.other;
}

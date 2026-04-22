import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/models/user_profile.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/services/billie_ai_context.dart';
import 'package:billtracker/services/billie_ai_response_parser.dart';
import 'package:billtracker/services/openai_chat_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

final openAiChatServiceProvider = Provider<OpenAiChatService>((ref) {
  final s = OpenAiChatService();
  ref.onDispose(s.close);
  return s;
});

/// OpenAI API key loaded **once** in [main] and overridden here (never re-reads [secrets.json] per message).
/// Default `''` supports tests that omit an override until the Ask Billie screen is used.
final openAiApiKeyCachedProvider = Provider<String>((ref) => '');

final hasOpenAiApiKeyProvider = Provider<bool>((ref) {
  return ref.watch(openAiApiKeyCachedProvider).trim().isNotEmpty;
});

final askBillieChatProvider = StateNotifierProvider<AskBillieChatNotifier, AskBillieChatState>((ref) {
  return AskBillieChatNotifier(ref);
});

enum AskBillieBlockKind { user, assistantText, draftBill }

class AskBillieBlock {
  const AskBillieBlock._(this.id, this.kind, {this.text, this.draftIntro, this.draftBill});

  factory AskBillieBlock.user(String id, String text) =>
      AskBillieBlock._(id, AskBillieBlockKind.user, text: text);

  factory AskBillieBlock.assistant(String id, String text) =>
      AskBillieBlock._(id, AskBillieBlockKind.assistantText, text: text);

  factory AskBillieBlock.draftBill(String id, String intro, Bill bill) =>
      AskBillieBlock._(id, AskBillieBlockKind.draftBill, draftIntro: intro, draftBill: bill);

  final String id;
  final AskBillieBlockKind kind;
  final String? text;
  final String? draftIntro;
  final Bill? draftBill;
}

class AskBillieChatState {
  const AskBillieChatState({
    this.blocks = const [],
    this.isSending = false,
    this.lastError,
  });

  final List<AskBillieBlock> blocks;
  final bool isSending;
  final String? lastError;
}

class AskBillieChatNotifier extends StateNotifier<AskBillieChatState> {
  AskBillieChatNotifier(this._ref) : super(const AskBillieChatState());

  final Ref _ref;
  static const _maxBlocks = 40;

  Future<void> sendUserMessage(String raw) async {
    try {
      await _sendUserMessageImpl(raw);
    } catch (e, st) {
      debugPrint('[AskBillie] sendUserMessage FATAL: $e\n$st');
      _appendErrorBubble('Something went wrong: $e');
    }
  }

  Future<void> _sendUserMessageImpl(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.isSending) return;

    final uid = const Uuid().v4();
    var blocks = [...state.blocks, AskBillieBlock.user(uid, text)];
    blocks = _trim(blocks);
    state = AskBillieChatState(blocks: blocks, isSending: true, lastError: null);
    debugPrint('[AskBillie] User message appended, isSending=true');

    // Let the next frame paint the "thinking" row before heavier work continues.
    await SchedulerBinding.instance.endOfFrame;

    final apiKey = _ref.read(openAiApiKeyCachedProvider);
    if (apiKey.trim().isEmpty) {
      debugPrint('[AskBillie] API key empty after load');
      _appendErrorBubble(
        'No OpenAI API key found. Use --dart-define=OPENAI_API_KEY=..., '
        '--dart-define-from-file=secrets.json, or add secrets.json as a Flutter asset (see README).',
      );
      return;
    }

    List<Bill> bills;
    List<BillCategoryEntry> categories;
    try {
      debugPrint('[AskBillie] Reading bills + categories from providers (Hive-backed)...');
      bills = _ref.read(billsProvider);
      categories = _ref.read(categoriesProvider);
      debugPrint('[AskBillie] bills=${bills.length} categories=${categories.length}');
    } catch (e, st) {
      debugPrint('[AskBillie] bills/categories read failed: $e\n$st');
      _appendErrorBubble('Could not read bills from storage: $e');
      return;
    }

    UserProfile? profile;
    try {
      profile = _ref.read(userProfileProvider);
    } catch (e, st) {
      debugPrint('[AskBillie] profile read failed: $e\n$st');
      profile = null;
    }

    String billsData;
    String income;
    String today;
    String systemContent;
    try {
      billsData = await formatBillsDataForAiAsync(bills, categories);
      income = formatIncomeForAi(profile);
      today = DateFormat.yMMMMEEEEd().format(DateTime.now());
      systemContent = billieSystemPrompt(billsData: billsData, income: income, today: today);
      debugPrint('[AskBillie] System prompt built (today=$today, billsData length=${billsData.length})');
    } catch (e, st) {
      debugPrint('[AskBillie] Building context/prompt failed: $e\n$st');
      _appendErrorBubble('Could not build bill context: $e');
      return;
    }

    final apiMessages = <Map<String, dynamic>>[
      {'role': 'system', 'content': systemContent},
      ..._blocksToApiMessages(state.blocks),
    ];

    String rawReply;
    try {
      final service = _ref.read(openAiChatServiceProvider);
      debugPrint('[AskBillie] Calling OpenAI chatCompletion...');
      rawReply = await service.chatCompletion(messages: apiMessages, apiKey: apiKey);
      debugPrint('[AskBillie] OpenAI returned, raw length=${rawReply.length}');
    } on OpenAiChatException catch (e, st) {
      debugPrint('[AskBillie] OpenAiChatException: ${e.message}\n$st');
      _appendErrorBubble(e.message);
      return;
    } catch (e, st) {
      debugPrint('[AskBillie] OpenAI call failed: $e\n$st');
      _appendErrorBubble('Network or API error: $e');
      return;
    }

    BillieAiParsed parsed;
    try {
      debugPrint('[AskBillie] Parsing JSON response (isolate)...');
      parsed = await compute(
        parseBillieAiResponseIsolate,
        BillieParseArgs(raw: rawReply, categories: categories),
      );
      debugPrint('[AskBillie] Parse done: ${parsed.runtimeType}');
    } catch (e, st) {
      debugPrint('[AskBillie] JSON parse failed: $e\n$st');
      _appendErrorBubble('Could not parse assistant reply: $e');
      return;
    }

    final List<AskBillieBlock> updatedBlocks;
    try {
      switch (parsed) {
        case BillieAiMessage(:final text):
          final aid = const Uuid().v4();
          updatedBlocks = [...state.blocks, AskBillieBlock.assistant(aid, text)];
        case BillieAiAddBill(:final introMessage, :final draftBill):
          final did = const Uuid().v4();
          updatedBlocks = [...state.blocks, AskBillieBlock.draftBill(did, introMessage, draftBill)];
        case BillieAiMarkPaid(:final introMessage, :final billId):
          final found = bills.any((b) => b.id == billId);
          if (found) {
            try {
              await _ref.read(billsProvider.notifier).markPaid(billId);
              debugPrint('[AskBillie] markPaid ok for $billId');
            } catch (e, st) {
              debugPrint('[AskBillie] markPaid failed: $e\n$st');
              _appendErrorBubble('Could not mark bill paid: $e');
              return;
            }
          }
          final mid = const Uuid().v4();
          final confirm = found
              ? (introMessage.isEmpty ? 'Marked that bill as paid.' : introMessage)
              : (introMessage.isEmpty ? 'I could not find that bill in your list.' : introMessage);
          updatedBlocks = [...state.blocks, AskBillieBlock.assistant(mid, confirm)];
      }
    } catch (e, st) {
      debugPrint('[AskBillie] Applying parsed result failed: $e\n$st');
      _appendErrorBubble('Could not apply result: $e');
      return;
    }

    state = AskBillieChatState(blocks: _trim(updatedBlocks), isSending: false, lastError: null);
    debugPrint('[AskBillie] send complete, blocks=${state.blocks.length}');
  }

  void _appendErrorBubble(String message) {
    final id = const Uuid().v4();
    state = AskBillieChatState(
      blocks: _trim([...state.blocks, AskBillieBlock.assistant(id, message)]),
      isSending: false,
      lastError: null,
    );
  }

  List<Map<String, dynamic>> _blocksToApiMessages(List<AskBillieBlock> blocks) {
    final out = <Map<String, dynamic>>[];
    for (final b in blocks) {
      switch (b.kind) {
        case AskBillieBlockKind.user:
          if ((b.text ?? '').isNotEmpty) {
            out.add({'role': 'user', 'content': b.text});
          }
        case AskBillieBlockKind.assistantText:
          if ((b.text ?? '').isNotEmpty) {
            out.add({'role': 'assistant', 'content': b.text});
          }
        case AskBillieBlockKind.draftBill:
          out.add({
            'role': 'assistant',
            'content': b.draftIntro?.trim().isNotEmpty == true
                ? b.draftIntro!.trim()
                : 'I prepared a draft bill in the app for you to confirm.',
          });
      }
    }
    return out;
  }

  List<AskBillieBlock> _trim(List<AskBillieBlock> blocks) {
    if (blocks.length <= _maxBlocks) return blocks;
    return blocks.sublist(blocks.length - _maxBlocks);
  }

  Future<void> confirmDraftBill(String blockId) async {
    try {
      final idx = state.blocks.indexWhere((b) => b.id == blockId);
      if (idx < 0) return;
      final b = state.blocks[idx];
      if (b.kind != AskBillieBlockKind.draftBill || b.draftBill == null) return;

      debugPrint('[AskBillie] confirmDraftBill: persisting ${b.draftBill!.name}');
      await _ref.read(billsProvider.notifier).addBill(b.draftBill!);
      final next = [
        ...state.blocks.sublist(0, idx),
        AskBillieBlock.assistant(const Uuid().v4(), 'Added ${b.draftBill!.name} to your bills.'),
        ...state.blocks.sublist(idx + 1),
      ];
      state = AskBillieChatState(blocks: next, isSending: false, lastError: null);
    } catch (e, st) {
      debugPrint('[AskBillie] confirmDraftBill error: $e\n$st');
      _appendErrorBubble('Could not save bill: $e');
    }
  }

  void updateDraftBill(String blockId, Bill updated) {
    try {
      final idx = state.blocks.indexWhere((b) => b.id == blockId);
      if (idx < 0) return;
      final b = state.blocks[idx];
      if (b.kind != AskBillieBlockKind.draftBill) return;
      final intro = b.draftIntro ?? 'Updated draft:';
      final next = [...state.blocks];
      next[idx] = AskBillieBlock.draftBill(blockId, intro, updated);
      state = AskBillieChatState(blocks: next, isSending: false, lastError: null);
    } catch (e, st) {
      debugPrint('[AskBillie] updateDraftBill error: $e\n$st');
      _appendErrorBubble('Could not update draft: $e');
    }
  }

  void clearThread() {
    state = const AskBillieChatState();
  }
}

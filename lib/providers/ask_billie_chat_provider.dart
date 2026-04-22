import 'package:billtracker/models/bill.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/services/billie_ai_context.dart';
import 'package:billtracker/services/billie_ai_response_parser.dart';
import 'package:billtracker/services/openai_api_key.dart';
import 'package:billtracker/services/openai_chat_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

final openAiChatServiceProvider = Provider<OpenAiChatService>((ref) {
  final s = OpenAiChatService();
  ref.onDispose(s.close);
  return s;
});

final hasOpenAiApiKeyProvider = Provider<bool>((ref) => hasOpenAiApiKeyFromDefine);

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
    final text = raw.trim();
    if (text.isEmpty || state.isSending) return;

    if (!hasOpenAiApiKeyFromDefine) {
      final id = const Uuid().v4();
      final next = [...state.blocks, AskBillieBlock.user(id, text)];
      state = AskBillieChatState(
        blocks: _trim(next),
        lastError: 'Add your OpenAI API key with --dart-define or --dart-define-from-file (see README).',
      );
      return;
    }

    final uid = const Uuid().v4();
    var blocks = [...state.blocks, AskBillieBlock.user(uid, text)];
    blocks = _trim(blocks);
    state = AskBillieChatState(blocks: blocks, isSending: true, lastError: null);

    final bills = _ref.read(billsProvider);
    final categories = _ref.read(categoriesProvider);
    final profile = _ref.read(userProfileProvider);
    final billsData = formatBillsDataForAi(bills, categories);
    final income = formatIncomeForAi(profile);
    final today = DateFormat.yMMMMEEEEd().format(DateTime.now());
    final systemContent = billieSystemPrompt(billsData: billsData, income: income, today: today);

    final apiMessages = <Map<String, dynamic>>[
      {'role': 'system', 'content': systemContent},
      ..._blocksToApiMessages(state.blocks),
    ];

    try {
      final service = _ref.read(openAiChatServiceProvider);
      final rawReply = await service.chatCompletion(messages: apiMessages);
      final parsed = parseBillieAiResponse(rawReply, categories);
      final List<AskBillieBlock> updatedBlocks;

      if (parsed is BillieAiMessage) {
        final aid = const Uuid().v4();
        updatedBlocks = [...state.blocks, AskBillieBlock.assistant(aid, parsed.text)];
      } else if (parsed is BillieAiAddBill) {
        final did = const Uuid().v4();
        updatedBlocks = [...state.blocks, AskBillieBlock.draftBill(did, parsed.introMessage, parsed.draftBill)];
      } else if (parsed is BillieAiMarkPaid) {
        final found = bills.any((b) => b.id == parsed.billId);
        if (found) {
          await _ref.read(billsProvider.notifier).markPaid(parsed.billId);
        }
        final mid = const Uuid().v4();
        final confirm = found
            ? (parsed.introMessage.isEmpty ? 'Marked that bill as paid.' : parsed.introMessage)
            : (parsed.introMessage.isEmpty ? 'I could not find that bill in your list.' : parsed.introMessage);
        updatedBlocks = [...state.blocks, AskBillieBlock.assistant(mid, confirm)];
      } else {
        updatedBlocks = [...state.blocks];
      }

      state = AskBillieChatState(blocks: _trim(updatedBlocks), isSending: false, lastError: null);
    } on OpenAiChatException catch (e) {
      state = AskBillieChatState(
        blocks: state.blocks,
        isSending: false,
        lastError: e.message,
      );
    } catch (e) {
      state = AskBillieChatState(
        blocks: state.blocks,
        isSending: false,
        lastError: e.toString(),
      );
    }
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

  /// Persists draft and replaces it with a short assistant confirmation.
  Future<void> confirmDraftBill(String blockId) async {
    final idx = state.blocks.indexWhere((b) => b.id == blockId);
    if (idx < 0) return;
    final b = state.blocks[idx];
    if (b.kind != AskBillieBlockKind.draftBill || b.draftBill == null) return;

    await _ref.read(billsProvider.notifier).addBill(b.draftBill!);
    final next = [
      ...state.blocks.sublist(0, idx),
      AskBillieBlock.assistant(const Uuid().v4(), 'Added ${b.draftBill!.name} to your bills.'),
      ...state.blocks.sublist(idx + 1),
    ];
    state = AskBillieChatState(blocks: next, isSending: false, lastError: null);
  }

  void updateDraftBill(String blockId, Bill updated) {
    final idx = state.blocks.indexWhere((b) => b.id == blockId);
    if (idx < 0) return;
    final b = state.blocks[idx];
    if (b.kind != AskBillieBlockKind.draftBill) return;
    final intro = b.draftIntro ?? 'Updated draft:';
    final next = [...state.blocks];
    next[idx] = AskBillieBlock.draftBill(blockId, intro, updated);
    state = AskBillieChatState(blocks: next, isSending: false, lastError: null);
  }

  void clearThread() {
    state = const AskBillieChatState();
  }
}

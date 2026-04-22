import 'package:billtracker/models/bill.dart';
import 'package:billtracker/providers/ask_billie_chat_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/billr_theme.dart';
import 'package:billtracker/utils/money_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Full-screen AI assistant (OpenAI) grounded in local bill data.
class AskBillieScreen extends ConsumerStatefulWidget {
  const AskBillieScreen({super.key});

  @override
  ConsumerState<AskBillieScreen> createState() => _AskBillieScreenState();
}

class _AskBillieScreenState extends ConsumerState<AskBillieScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _focusNode = FocusNode();
  ProviderSubscription<AskBillieChatState>? _chatListen;

  @override
  void initState() {
    super.initState();
    _chatListen = ref.listenManual(askBillieChatProvider, (prev, next) {
      if (prev?.blocks.length != next.blocks.length || prev?.isSending != next.isSending) {
        _scrollToEnd();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint(
        '[AskBillie] Screen loaded (first frame); key cached=${ref.read(openAiApiKeyCachedProvider).trim().isNotEmpty}',
      );
    });
  }

  @override
  void dispose() {
    _chatListen?.close();
    _controller.dispose();
    _scroll.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _send(String text) async {
    try {
      FocusScope.of(context).unfocus();
      _controller.clear();
      debugPrint('[AskBillie] _send: dispatching message (${text.length} chars)');
      await ref.read(askBillieChatProvider.notifier).sendUserMessage(text);
      if (!mounted) return;
      _scrollToEnd();
    } catch (e, st) {
      debugPrint('[AskBillie] _send error: $e\n$st');
    }
  }

  void _prefillSuggestion(String s) {
    HapticFeedback.selectionClick();
    _controller.text = s;
    _controller.selection = TextSelection.collapsed(offset: s.length);
    _focusNode.requestFocus();
  }

  String _greetingFirstName(WidgetRef ref) {
    final raw = ref.watch(userProfileProvider)?.firstName.trim() ?? '';
    if (raw.isEmpty) return 'there';
    final first = raw.split(RegExp(r'\s+')).first.trim();
    return first.isEmpty ? 'there' : first;
  }

  @override
  Widget build(BuildContext context) {
    try {
      return _buildScreen(context);
    } catch (e, st) {
      debugPrint('[AskBillie] build() error: $e\n$st');
      return Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SelectableText(
                'Ask Billie hit a UI error.\n\n$e',
                style: AppText.body.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildScreen(BuildContext context) {
    final state = ref.watch(askBillieChatProvider);
    final hasApiKey = ref.watch(hasOpenAiApiKeyProvider);

    final name = _greetingFirstName(ref);
    final itemCount = state.blocks.length + (state.isSending ? 1 : 0);
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        top: true,
        left: true,
        right: true,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).maybePop();
                    },
                    icon: const Icon(LucideIcons.chevronLeft, color: AppColors.textPrimary),
                    style: IconButton.styleFrom(backgroundColor: AppColors.card, shape: const CircleBorder()),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppColors.purpleDeepGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6)),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(LucideIcons.messagesSquare, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text('Ask Billie', style: AppText.title.copyWith(fontSize: 17)),
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                            ),
                          ],
                        ),
                        Text(
                          state.isSending ? 'Thinking · reading bills context' : 'Powered by your bills.',
                          style: AppText.caption.copyWith(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.background,
                child: state.blocks.isEmpty
                    ? _EmptyBody(
                        displayName: name,
                        onSuggestion: _prefillSuggestion,
                        hasApiKey: hasApiKey,
                      )
                    : ListView.builder(
                        controller: _scroll,
                        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: itemCount,
                        itemBuilder: (context, i) {
                          if (state.isSending && i == state.blocks.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 8),
                              child: Row(
                                children: [
                                  _billieChatAvatar(),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Thinking · reading bills context',
                                      style: AppText.body.copyWith(color: AppColors.textMuted),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          final b = state.blocks[i];
                          return Padding(
                            key: ValueKey(b.id),
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _BlockWidget(
                              block: b,
                              onEditDraft: (blockId, bill) => _showEditDraft(context, blockId, bill),
                              onConfirmDraft: (blockId) async {
                                await ref.read(askBillieChatProvider.notifier).confirmDraftBill(blockId);
                                if (context.mounted) _scrollToEnd();
                              },
                            ),
                          );
                        },
                      ),
              ),
            ),
            if (state.lastError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    state.lastError!,
                    style: AppText.body.copyWith(fontSize: 13, color: AppColors.danger, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            // Bottom of [Column]: stays above the keyboard via [resizeToAvoidBottomInset]; no overlay.
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomSafe),
              child: _Composer(
                controller: _controller,
                focusNode: _focusNode,
                enabled: !state.isSending,
                onSend: () => _send(_controller.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditDraft(BuildContext context, String blockId, Bill bill) async {
    final edited = await showModalBottomSheet<Bill>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _EditDraftBillSheet(initial: bill),
    );
    if (edited != null && context.mounted) {
      ref.read(askBillieChatProvider.notifier).updateDraftBill(blockId, edited);
    }
  }
}

class _BlockWidget extends ConsumerWidget {
  const _BlockWidget({
    required this.block,
    required this.onEditDraft,
    required this.onConfirmDraft,
  });

  final AskBillieBlock block;
  final void Function(String blockId, Bill bill) onEditDraft;
  final void Function(String blockId) onConfirmDraft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (block.kind) {
      case AskBillieBlockKind.user:
        return _UserBubble(text: block.text ?? '');
      case AskBillieBlockKind.assistantText:
        return _AssistantBubble(text: block.text ?? '');
      case AskBillieBlockKind.draftBill:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if ((block.draftIntro ?? '').trim().isNotEmpty) ...[
              _AssistantBubble(text: block.draftIntro!.trim()),
              const SizedBox(height: 10),
            ],
            if (block.draftBill != null)
              _DraftBillCard(
                bill: block.draftBill!,
                onEdit: () => onEditDraft(block.id, block.draftBill!),
                onAdd: () => onConfirmDraft(block.id),
              ),
          ],
        );
    }
  }
}

Widget _billieChatAvatar() {
  return Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: AppColors.purpleDeepGradient,
      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 8)],
    ),
    alignment: Alignment.center,
    child: const Icon(LucideIcons.messagesSquare, size: 14, color: Colors.white),
  );
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(6),
          ),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Text(text, style: AppText.body.copyWith(color: Colors.white, height: 1.35)),
      ),
    );
  }
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _billieChatAvatar(),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.2)),
            ),
            child: SelectableText(text, style: AppText.body.copyWith(color: AppColors.textPrimary, height: 1.35)),
          ),
        ),
      ],
    );
  }
}

class _DraftBillCard extends ConsumerWidget {
  const _DraftBillCard({
    required this.bill,
    required this.onEdit,
    required this.onAdd,
  });

  final Bill bill;
  final VoidCallback onEdit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(userProfileProvider)?.currencyCode ?? 'USD';
    final cat = ref.watch(categoriesProvider.notifier).byId(bill.categoryId);
    final catLabel = cat?.name ?? 'Category';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _billieChatAvatar(),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: AppColors.cardElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.messagesSquare, size: 14, color: AppColors.primaryLight),
                    const SizedBox(width: 6),
                    Text('DRAFT BILL', style: AppText.kicker.copyWith(fontSize: 10, letterSpacing: 1.2)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(bill.name, style: AppText.title.copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text('$catLabel · ${bill.frequency.name}', style: AppText.caption.copyWith(fontSize: 12)),
                const SizedBox(height: 8),
                Text(formatMoneyAdaptive(currency, bill.amount), style: AppText.h2.copyWith(fontSize: 22)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStat(label: 'NEXT DUE', value: DateFormat.yMMMd().format(bill.nextDueDate)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniStat(label: 'REMINDER', value: bill.reminderDaysBeforeDue == null ? 'None' : '${bill.reminderDaysBeforeDue}d before'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onEdit,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryLight,
                          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text('Edit', style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onAdd,
                          borderRadius: BorderRadius.circular(14),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(LucideIcons.check, color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Text('Add bill', style: AppText.body.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption.copyWith(fontSize: 10, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text(value, style: AppText.body.copyWith(fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _EditDraftBillSheet extends ConsumerStatefulWidget {
  const _EditDraftBillSheet({required this.initial});
  final Bill initial;

  @override
  ConsumerState<_EditDraftBillSheet> createState() => _EditDraftBillSheetState();
}

class _EditDraftBillSheetState extends ConsumerState<_EditDraftBillSheet> {
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late BillFrequency _freq;
  late String _categoryId;
  late DateTime _due;

  @override
  void initState() {
    super.initState();
    final b = widget.initial;
    _name = TextEditingController(text: b.name);
    _amount = TextEditingController(text: b.amount == b.amount.roundToDouble() ? '${b.amount.round()}' : '${b.amount}');
    _freq = b.frequency;
    _categoryId = b.categoryId;
    _due = b.nextDueDate;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Edit draft', style: AppText.h2.copyWith(fontSize: 20)),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              style: AppText.body,
              decoration: InputDecoration(labelText: 'Name', labelStyle: AppText.caption, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: AppText.body,
              decoration: InputDecoration(labelText: 'Amount', labelStyle: AppText.caption, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<BillFrequency>(
              // ignore: deprecated_member_use — controlled sheet state; initialValue resets incorrectly here.
              value: _freq,
              decoration: InputDecoration(labelText: 'Frequency', labelStyle: AppText.caption, border: const OutlineInputBorder()),
              items: BillFrequency.values
                  .map((f) => DropdownMenuItem(value: f, child: Text(f.name, style: AppText.body)))
                  .toList(),
              onChanged: (v) => setState(() => _freq = v ?? _freq),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              // ignore: deprecated_member_use — controlled sheet state; initialValue resets incorrectly here.
              value: cats.any((c) => c.id == _categoryId) ? _categoryId : cats.first.id,
              decoration: InputDecoration(labelText: 'Category', labelStyle: AppText.caption, border: const OutlineInputBorder()),
              items: cats
                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: AppText.body)))
                  .toList(),
              onChanged: (v) => setState(() => _categoryId = v ?? _categoryId),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: Text('Next due', style: AppText.caption),
              subtitle: Text(DateFormat.yMMMd().format(_due), style: AppText.body),
              trailing: const Icon(LucideIcons.calendar),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _due,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _due = DateTime(picked.year, picked.month, picked.day, 12));
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                final amt = double.tryParse(_amount.text.trim());
                if (amt == null || amt <= 0) return;
                final n = _name.text.trim();
                if (n.isEmpty) return;
                final bill = widget.initial.copyWith(
                  name: n,
                  amount: amt,
                  frequency: _freq,
                  categoryId: _categoryId,
                  nextDueDate: _due,
                );
                Navigator.pop(context, bill);
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
              child: Text('Save draft', style: AppText.body.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.displayName,
    required this.onSuggestion,
    required this.hasApiKey,
  });

  final String displayName;
  final void Function(String) onSuggestion;
  final bool hasApiKey;

  static final _suggestions = <(IconData, String)>[
    (LucideIcons.lineChart, "What's due this week?"),
    (LucideIcons.zap, 'Utilities spend this month'),
    (LucideIcons.plus, r'Add Spotify $9.99 monthly'),
    (LucideIcons.home, 'Can I afford to eat out tonight?'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Center(
          child: SizedBox(
            width: 168,
            height: 168,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                IgnorePointer(
                  child: Container(
                    width: 168,
                    height: 168,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.14),
                          AppColors.primary.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.42, 1.0],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: AppColors.purpleDeepGradient,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 24, offset: const Offset(0, 10)),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(LucideIcons.messagesSquare, color: Colors.white, size: 40),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          displayName == 'there' ? "Hey, what's up?" : "Hey $displayName, what's up?",
          textAlign: TextAlign.center,
          style: AppText.h2.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 12),
        Text(
          'I know all your bills — ask me anything, add new ones in Bills, or just vent.',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500, height: 1.45),
        ),
        if (!hasApiKey) ...[
          const SizedBox(height: 16),
          Text(
            'Tip: run the app with your OpenAI API key (see README) to enable replies.',
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.warning, fontSize: 12),
          ),
        ],
        const SizedBox(height: 28),
        ..._suggestions.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSuggestion(s.$2),
                child: Ink(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Icon(s.$1, size: 20, color: AppColors.primaryLight),
                      const SizedBox(width: 14),
                      Expanded(child: Text(s.$2, style: AppText.body.copyWith(fontWeight: FontWeight.w600))),
                      const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final transparentField = Theme.of(context).copyWith(
      inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
            filled: true,
            fillColor: Colors.transparent,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
          ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Theme(
              data: transparentField,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                minLines: 1,
                maxLines: 4,
                style: AppText.body.copyWith(color: AppColors.textPrimary),
                cursorColor: AppColors.primaryLight,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: Colors.transparent,
                  border: InputBorder.none,
                  hintText: 'Ask about your bills, add one, or vent…',
                  hintStyle: AppText.body.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w500),
                  contentPadding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: enabled ? (_) => onSend() : null,
              ),
            ),
          ),
          IconButton(
            onPressed: null,
            icon: Icon(LucideIcons.mic, size: 20, color: AppColors.textMuted.withValues(alpha: 0.45)),
            tooltip: 'Voice (coming soon)',
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: enabled ? onSend : null,
              customBorder: const CircleBorder(),
              child: Ink(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: enabled ? AppColors.primaryGradient : null,
                  color: enabled ? null : AppColors.textMuted.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.send, size: 18, color: enabled ? Colors.white : AppColors.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

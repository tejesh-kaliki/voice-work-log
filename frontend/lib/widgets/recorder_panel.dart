import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../auth/auth_controller.dart';
import '../theme/app_theme.dart';
import '../voice/log_entry.dart';
import '../voice/log_store.dart';
import '../voice/recorder_controller.dart';
import 'instrument_dialog.dart';
import 'mic_button.dart';
import 'window_controls.dart';

/// The whole widget: a draggable recorder pill that expands into a log panel.
class RecorderPanel extends ConsumerStatefulWidget {
  const RecorderPanel({super.key});

  @override
  ConsumerState<RecorderPanel> createState() => _RecorderPanelState();
}

class _RecorderPanelState extends ConsumerState<RecorderPanel> {
  bool _expanded = false;

  Future<void> _toggleExpanded() async {
    setState(() => _expanded = !_expanded);
    await windowManager.setSize(Size(
      WindowSpec.width,
      _expanded ? WindowSpec.expandedHeight : WindowSpec.collapsedHeight,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final rec = ref.watch(recorderControllerProvider);
    final entriesAsync = ref.watch(logStoreProvider);
    final entries = entriesAsync.valueOrNull ?? const <LogEntry>[];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.panelEdge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            rec: rec,
            expanded: _expanded,
            entryCount: entries.length,
            onMic: () => ref.read(recorderControllerProvider.notifier).toggle(),
            onToggleExpand: _toggleExpanded,
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: AppColors.panelEdge),
            Expanded(
              child: entriesAsync.isLoading && entries.isEmpty
                  ? const Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.muted),
                      ),
                    )
                  : _LogList(entries: entries),
            ),
            const Divider(height: 1, color: AppColors.panelEdge),
            _Footer(onSignOut: () => ref.read(authControllerProvider.notifier).logout()),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.rec,
    required this.expanded,
    required this.entryCount,
    required this.onMic,
    required this.onToggleExpand,
  });

  final RecorderState rec;
  final bool expanded;
  final int entryCount;
  final VoidCallback onMic;
  final VoidCallback onToggleExpand;

  @override
  Widget build(BuildContext context) {
    return DragToMoveArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            MicButton(
              phase: rec.phase,
              amplitude: rec.amplitude,
              onTap: onMic,
            ),
            const SizedBox(width: 12),
            Expanded(child: _Readout(rec: rec, entryCount: entryCount)),
            IconButton(
              onPressed: onToggleExpand,
              iconSize: 20,
              color: AppColors.muted,
              icon: Icon(expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded),
              tooltip: expanded ? 'Collapse' : 'Show log',
            ),
            const WindowControls(),
          ],
        ),
      ),
    );
  }
}

/// The instrument readout: a status line plus a secondary line (timer / hint).
class _Readout extends StatelessWidget {
  const _Readout({required this.rec, required this.entryCount});

  final RecorderState rec;
  final int entryCount;

  ({String status, Color color}) get _status {
    switch (rec.phase) {
      case RecorderPhase.idle:
        return (status: 'READY', color: AppColors.face);
      case RecorderPhase.recording:
        return (status: '● REC', color: AppColors.live);
      case RecorderPhase.processing:
        return (status: 'TRANSCRIBING', color: AppColors.signal);
      case RecorderPhase.success:
        return (status: 'SAVED', color: AppColors.good);
      case RecorderPhase.error:
        return (status: 'ERROR', color: AppColors.live);
    }
  }

  String get _secondary {
    switch (rec.phase) {
      case RecorderPhase.idle:
        return entryCount == 0
            ? 'tap to record'
            : '$entryCount note${entryCount == 1 ? '' : 's'}';
      case RecorderPhase.recording:
        return _fmt(rec.elapsed);
      case RecorderPhase.processing:
        return 'sending to speaches';
      case RecorderPhase.success:
        return 'transcript captured';
      case RecorderPhase.error:
        return rec.errorMessage ?? 'try again';
    }
  }

  static String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final s = _status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(s.status, style: AppType.readout(size: 13, color: s.color, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          _secondary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppType.readout(size: 11, color: AppColors.muted, spacing: 0.5),
        ),
      ],
    );
  }
}

/// Thin sign-out affordance, shown only in the expanded log panel so the
/// collapsed 96px pill stays uncluttered.
class _Footer extends StatelessWidget {
  const _Footer({required this.onSignOut});
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSignOut,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.logout_rounded, size: 13, color: AppColors.muted),
            const SizedBox(width: 6),
            Text('Sign out', style: AppType.readout(size: 10, color: AppColors.muted, spacing: 0.5)),
          ],
        ),
      ),
    );
  }
}

/// Notes span today and history, so the list is grouped under a date header
/// per day (entries already arrive newest-first from the backend).
class _LogList extends StatelessWidget {
  const _LogList({required this.entries});
  final List<LogEntry> entries;

  static String _dayLabel(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    return '${months[t.month - 1]} ${t.day}';
  }

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Text(
          'No notes yet.\nHold a thought, tap the mic.',
          textAlign: TextAlign.center,
          style: AppType.body(size: 12, color: AppColors.muted),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final entry = entries[i];
        final showHeader =
            i == 0 || _dayLabel(entries[i - 1].capturedAt) != _dayLabel(entry.capturedAt);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHeader)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  child: Text(
                    _dayLabel(entry.capturedAt),
                    style: AppType.readout(size: 10, color: AppColors.signal, spacing: 1, weight: FontWeight.w700)
                        .copyWith(height: 1),
                  ),
                ),
              ),
            const Divider(height: 1, color: AppColors.panelEdge),
            _LogRow(entry: entry),
          ],
        );
      },
    );
  }
}

/// A single log line. Tap copies the transcript; the overflow menu edits or
/// deletes the note (it's a manual STT override/cleanup, not just a viewer).
class _LogRow extends ConsumerStatefulWidget {
  const _LogRow({required this.entry});
  final LogEntry entry;

  @override
  ConsumerState<_LogRow> createState() => _LogRowState();
}

class _LogRowState extends ConsumerState<_LogRow> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.entry.transcript));
    setState(() => _copied = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Future<void> _edit() async {
    final controller = TextEditingController(text: widget.entry.transcript);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => InstrumentDialog(
        eyebrow: 'EDIT NOTE',
        body: InsetTextField(controller: controller, maxLines: 5, minLines: 3),
        actions: [
          DialogAction(label: 'CANCEL', onTap: () => Navigator.of(context).pop()),
          DialogAction(
            label: 'SAVE',
            color: AppColors.signal,
            onTap: () => Navigator.of(context).pop(controller.text.trim()),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty && result != widget.entry.transcript) {
      await ref.read(logStoreProvider.notifier).updateTranscript(widget.entry.id, result);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => InstrumentDialog(
        eyebrow: 'DELETE NOTE',
        body: Text(
          'This removes it permanently. There is no undo.',
          style: AppType.body(size: 13, color: AppColors.muted),
        ),
        actions: [
          DialogAction(label: 'CANCEL', onTap: () => Navigator.of(context).pop(false)),
          DialogAction(
            label: 'DELETE',
            color: AppColors.live,
            onTap: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(logStoreProvider.notifier).remove(widget.entry.id);
    }
  }

  static String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _copy,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(_time(widget.entry.capturedAt),
                style: AppType.readout(size: 11, color: AppColors.signal, spacing: 0.5)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(widget.entry.transcript, style: AppType.body(size: 13)),
            ),
            const SizedBox(width: 4),
            Icon(
              _copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 15,
              color: _copied ? AppColors.good : AppColors.muted,
            ),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              color: AppColors.panel,
              onSelected: (value) {
                if (value == 'edit') _edit();
                if (value == 'delete') _delete();
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text('Edit', style: AppType.body(size: 13))),
                PopupMenuItem(value: 'delete', child: Text('Delete', style: AppType.body(size: 13))),
              ],
              // `child`, not `icon`: `icon` wraps it in a full-size IconButton
              // (48px min tap target) whose extra vertical padding is what was
              // throwing the ⋮ out of line with the copy icon beside it.
              child: const SizedBox(
                width: 20,
                height: 20,
                child: Icon(Icons.more_vert_rounded, size: 16, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dialog chrome (InstrumentDialog/DialogAction/InsetTextField) lives in
// widgets/instrument_dialog.dart, shared with the server-host dialog on the
// auth screens.

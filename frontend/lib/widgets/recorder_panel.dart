import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../theme/app_theme.dart';
import '../voice/log_entry.dart';
import '../voice/log_store.dart';
import '../voice/recorder_controller.dart';
import 'mic_button.dart';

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
    final entries = ref.watch(logStoreProvider);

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
            Expanded(child: _LogList(entries: entries)),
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
            : '$entryCount note${entryCount == 1 ? '' : 's'} today';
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

class _LogList extends StatelessWidget {
  const _LogList({required this.entries});
  final List<LogEntry> entries;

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
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: entries.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.panelEdge),
      itemBuilder: (_, i) => _LogRow(entry: entries[i]),
    );
  }
}

/// A single log line. Tapping copies the transcript and briefly confirms.
class _LogRow extends StatefulWidget {
  const _LogRow({required this.entry});
  final LogEntry entry;

  @override
  State<_LogRow> createState() => _LogRowState();
}

class _LogRowState extends State<_LogRow> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.entry.transcript));
    setState(() => _copied = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  static String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _copy,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(_time(widget.entry.capturedAt),
                  style: AppType.readout(size: 11, color: AppColors.signal, spacing: 0.5)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(widget.entry.transcript, style: AppType.body(size: 13)),
            ),
            const SizedBox(width: 8),
            Icon(
              _copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 15,
              color: _copied ? AppColors.good : AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

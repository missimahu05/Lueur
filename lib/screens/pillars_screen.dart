import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/momentum_models.dart';
import '../state/momentum_store.dart';
import '../theme/momentum_theme.dart';

class PillarsScreen extends StatefulWidget {
  const PillarsScreen({super.key});

  @override
  State<PillarsScreen> createState() => _PillarsScreenState();
}

class _PillarsScreenState extends State<PillarsScreen> {
  MotivationPillar _selected = MotivationPillar.habits;

  static const _orderedPillars = [
    MotivationPillar.habits,
    MotivationPillar.productivity,
    MotivationPillar.mental,
    MotivationPillar.sport,
  ];

  String _formattedDate() {
    final raw = DateFormat('EEEE d MMMM', 'fr_FR').format(DateTime.now());
    if (raw.isEmpty) return raw;
    return raw[0].toUpperCase() + raw.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MomentumStore>();
    final tokens = context.lueur;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formattedDate().toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                  color: tokens.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Aujourd’hui',
                                style: MomentumTheme.displayTitle(context),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${store.completedHabitsToday}/${store.habits.length}',
                          style: MomentumTheme.monoStat(
                            context,
                            size: 15,
                            color: tokens.accent,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Tactile segmented control — zero bordered boxes
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: tokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: _orderedPillars.map((pillar) {
                          final active = _selected == pillar;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (_selected == pillar) return;
                                HapticFeedback.selectionClick();
                                setState(() => _selected = pillar);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: active
                                      ? tokens.surface
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: active
                                      ? [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.06),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  pillar.shortLabel,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: active
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: active ? tokens.ink : tokens.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  _buildPillarContent(context, store),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPillarContent(BuildContext context, MomentumStore store) {
    switch (_selected) {
      case MotivationPillar.habits:
        return [
          _HabitsView(
            store: store,
            onAddHabit: () => _showAddHabitSheet(context, store),
          ),
        ];
      case MotivationPillar.productivity:
        return [
          _PomodoroSanctuary(store: store),
          const SizedBox(height: 24),
          _FocusTasksSection(
            store: store,
            onAddTask: () => _showAddTaskSheet(context, store),
          ),
          const SizedBox(height: 24),
          _CountdownsSection(
            store: store,
            onAddCountdown: () => _showAddCountdownSheet(context, store),
          ),
        ];
      case MotivationPillar.mental:
        return [
          const _BreathingSanctuary(),
          const SizedBox(height: 24),
          _MoodJournalSection(store: store),
          const SizedBox(height: 24),
          _MoodHistorySection(entries: store.moodHistory),
        ];
      case MotivationPillar.sport:
        return [
          _BodyMetricsStrip(store: store),
          const SizedBox(height: 24),
          _ProgressGoalsSection(
            store: store,
            onAddGoal: () => _showAddGoalSheet(context, store),
          ),
        ];
    }
  }

  void _showAddHabitSheet(BuildContext context, MomentumStore store) {
    final titleCtrl = TextEditingController();
    MotivationPillar pillar = MotivationPillar.habits;
    TimeSlot slot = TimeSlot.morning;
    bool isAbstinence = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final tokens = ctx.lueur;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                4,
                24,
                MediaQuery.viewInsetsOf(ctx).bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nouvelle habitude',
                      style: MomentumTheme.sectionTitle(ctx, size: 22),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Ex. Lire 15 minutes avant de dormir',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'MOMENT DE LA JOURNÉE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: const [
                        TimeSlot.morning,
                        TimeSlot.afternoon,
                        TimeSlot.evening,
                      ].map((s) {
                        final selected = slot == s;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _SelectablePill(
                              label: s.label,
                              selected: selected,
                              onTap: () => setModalState(() => slot = s),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'DOMAINE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MotivationPillar.values.map((p) {
                        return _SelectablePill(
                          label: p.shortLabel,
                          selected: pillar == p,
                          onTap: () => setModalState(() => pillar = p),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Compteur d’abstinence',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      subtitle: Text(
                        'Compte les jours écoulés sans cette habitude',
                        style: TextStyle(fontSize: 12.5, color: tokens.inkMuted),
                      ),
                      value: isAbstinence,
                      onChanged: (v) => setModalState(() => isAbstinence = v),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty) return;
                          store.addHabit(
                            title: titleCtrl.text,
                            pillar: pillar,
                            routineSlot: slot,
                            isAbstinence: isAbstinence,
                          );
                          Navigator.pop(ctx);
                        },
                        child: const Text('Ajouter'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddGoalSheet(BuildContext context, MomentumStore store) {
    final titleCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'pages');
    final targetCtrl = TextEditingController(text: '20');
    final stepCtrl = TextEditingController(text: '5');
    MotivationPillar pillar = MotivationPillar.sport;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              4,
              24,
              MediaQuery.viewInsetsOf(ctx).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nouvel objectif',
                    style: MomentumTheme.sectionTitle(ctx, size: 22),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Ex. Boire 2,5 L d’eau, 50 squats…',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: targetCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(labelText: 'Cible'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: unitCtrl,
                          decoration: const InputDecoration(labelText: 'Unité'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: stepCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(labelText: 'Pas (+)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: MotivationPillar.values.map((p) {
                      return _SelectablePill(
                        label: p.shortLabel,
                        selected: pillar == p,
                        onTap: () => setModalState(() => pillar = p),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final target = double.tryParse(
                                targetCtrl.text.replaceAll(',', '.')) ??
                            0;
                        final step = double.tryParse(
                                stepCtrl.text.replaceAll(',', '.')) ??
                            1;
                        if (titleCtrl.text.trim().isEmpty || target <= 0) return;
                        store.addProgressGoal(
                          title: titleCtrl.text,
                          unit: unitCtrl.text,
                          targetValue: target,
                          stepIncrement: step,
                          pillar: pillar,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Créer l’objectif'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context, MomentumStore store) {
    final ctrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            4,
            24,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Priorité du jour',
                style: MomentumTheme.sectionTitle(ctx, size: 22),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ex. Terminer le chapitre 3',
                ),
                onSubmitted: (_) {
                  if (ctrl.text.trim().isNotEmpty) {
                    store.addFocusTask(ctrl.text);
                    Navigator.pop(ctx);
                  }
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (ctrl.text.trim().isNotEmpty) {
                      store.addFocusTask(ctrl.text);
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text('Ajouter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddCountdownSheet(BuildContext context, MomentumStore store) {
    final titleCtrl = TextEditingController();
    final daysCtrl = TextEditingController(text: '30');
    bool isElapsed = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              4,
              24,
              MediaQuery.viewInsetsOf(ctx).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nouveau jalon',
                    style: MomentumTheme.sectionTitle(ctx, size: 22),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Nom de l’échéance ou du défi',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: daysCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isElapsed
                          ? 'Jours déjà écoulés'
                          : 'Jours restants',
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Compter les jours écoulés (J+)',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    value: isElapsed,
                    onChanged: (v) => setModalState(() => isElapsed = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final days = int.tryParse(daysCtrl.text) ?? 30;
                        if (titleCtrl.text.trim().isEmpty) return;
                        final now = DateTime.now();
                        final target = isElapsed
                            ? now.subtract(Duration(days: days))
                            : now.add(Duration(days: days));
                        store.addCountdown(
                          title: titleCtrl.text,
                          targetDate: target,
                          isElapsedMode: isElapsed,
                          pillar: MotivationPillar.productivity,
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SelectablePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    return Material(
      color: selected ? tokens.ink : tokens.surfaceMuted,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? tokens.canvas : tokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// HABITUDES — Clean unified editorial checklist (zero card-soup)
// ============================================================================
class _HabitsView extends StatelessWidget {
  final MomentumStore store;
  final VoidCallback onAddHabit;

  const _HabitsView({required this.store, required this.onAddHabit});

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    final total = store.habits.length;
    final done = store.completedHabitsToday;
    final ratio = total == 0 ? 0.0 : done / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quiet progress summary
        Row(
          children: [
            Expanded(
              child: Text(
                done == total && total > 0
                    ? 'Toutes vos routines sont tenues.'
                    : '$done sur $total routines accomplies',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: tokens.inkMuted,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAddHabit,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 4,
            color: tokens.accent,
            backgroundColor: tokens.surfaceMuted,
          ),
        ),
        const SizedBox(height: 18),

        // Single unified surface with hairline dividers
        Container(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.hairline, width: 0.75),
          ),
          child: store.habits.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(28),
                  child: Center(
                    child: Text(
                      'Aucune habitude pour le moment.',
                      style: TextStyle(color: tokens.inkMuted),
                    ),
                  ),
                )
              : Column(
                  children: List.generate(store.habits.length, (i) {
                    final habit = store.habits[i];
                    return Column(
                      children: [
                        Dismissible(
                          key: ValueKey(habit.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC24A42)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.vertical(
                                top: i == 0
                                    ? const Radius.circular(20)
                                    : Radius.zero,
                                bottom: i == store.habits.length - 1
                                    ? const Radius.circular(20)
                                    : Radius.zero,
                              ),
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFC24A42),
                              size: 20,
                            ),
                          ),
                          onDismissed: (_) => store.deleteHabit(habit.id),
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              store.toggleHabit(habit.id);
                            },
                            borderRadius: BorderRadius.vertical(
                              top: i == 0
                                  ? const Radius.circular(20)
                                  : Radius.zero,
                              bottom: i == store.habits.length - 1
                                  ? const Radius.circular(20)
                                  : Radius.zero,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 16,
                              ),
                              child: Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: habit.completedToday
                                          ? tokens.accent
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: habit.completedToday
                                            ? tokens.accent
                                            : tokens.inkSubtle
                                                .withValues(alpha: 0.6),
                                        width: 1.6,
                                      ),
                                    ),
                                    child: habit.completedToday
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 15,
                                            color: tokens.onAccent,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          habit.title,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            color: habit.completedToday
                                                ? tokens.inkMuted
                                                : tokens.ink,
                                            decoration: habit.completedToday
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          habit.isAbstinence
                                              ? 'Abstinence · ${habit.abstinenceDays} jours'
                                              : '${habit.routineSlot.label} · Record ${habit.bestStreak} j',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: tokens.inkSubtle,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${habit.streak}j',
                                    style: MomentumTheme.monoStat(
                                      context,
                                      size: 13,
                                      color: habit.completedToday
                                          ? tokens.accent
                                          : tokens.inkMuted,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (i < store.habits.length - 1)
                          Divider(
                            height: 1,
                            indent: 56,
                            color: tokens.hairline,
                          ),
                      ],
                    );
                  }),
                ),
        ),
        const SizedBox(height: 12),
        Text(
          'Glissez une ligne vers la gauche pour la retirer. Les trois premières habitudes apparaissent sur votre widget.',
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: tokens.inkSubtle,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// FOCUS — Precision Pomodoro Ring + Unified Priorities & Countdowns
// ============================================================================
class _PomodoroSanctuary extends StatelessWidget {
  final MomentumStore store;
  const _PomodoroSanctuary({required this.store});

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    final progress = store.pomodoroDurationSeconds <= 0
        ? 0.0
        : 1 - (store.pomodoroRemainingSeconds / store.pomodoroDurationSeconds);

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline, width: 0.75),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Session focus',
                  style: MomentumTheme.sectionTitle(context, size: 18),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${store.pomodoroCompletedSessions} accomplies',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: tokens.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: 196,
            height: 196,
            child: CustomPaint(
              painter: _PrecisionRingPainter(
                progress: progress.clamp(0.0, 1.0),
                trackColor: tokens.surfaceMuted,
                activeColor: tokens.accent,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      store.formattedPomodoro,
                      style: MomentumTheme.monoStat(
                        context,
                        size: 38,
                        weight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.pomodoroRunning ? 'EN COURS' : 'PRÊT',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.6,
                        color: store.pomodoroRunning
                            ? tokens.accent
                            : tokens.inkSubtle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [15, 25, 45].map((mins) {
              final active = store.pomodoroDurationSeconds == mins * 60;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: _SelectablePill(
                  label: '$mins min',
                  selected: active,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    store.setPomodoroMinutes(mins);
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    store.togglePomodoro();
                  },
                  icon: Icon(
                    store.pomodoroRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 20,
                  ),
                  label: Text(store.pomodoroRunning ? 'Pause' : 'Démarrer'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  store.resetPomodoro();
                },
                child: const Text('Réinitialiser'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrecisionRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color activeColor;

  _PrecisionRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 10) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.5;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0.001) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PrecisionRingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.activeColor != activeColor;
}

class _FocusTasksSection extends StatelessWidget {
  final MomentumStore store;
  final VoidCallback onAddTask;

  const _FocusTasksSection({required this.store, required this.onAddTask});

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Priorités du jour',
                style: MomentumTheme.sectionTitle(context),
              ),
            ),
            TextButton.icon(
              onPressed: onAddTask,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.hairline, width: 0.75),
          ),
          child: Column(
            children: List.generate(store.focusTasks.length, (i) {
              final task = store.focusTasks[i];
              return Column(
                children: [
                  InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      store.toggleFocusTask(task.id);
                    },
                    borderRadius: BorderRadius.vertical(
                      top: i == 0 ? const Radius.circular(20) : Radius.zero,
                      bottom: i == store.focusTasks.length - 1
                          ? const Radius.circular(20)
                          : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            task.completed
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 21,
                            color: task.completed
                                ? tokens.accent
                                : tokens.inkSubtle,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: task.completed
                                    ? tokens.inkMuted
                                    : tokens.ink,
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < store.focusTasks.length - 1)
                    Divider(height: 1, indent: 52, color: tokens.hairline),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _CountdownsSection extends StatelessWidget {
  final MomentumStore store;
  final VoidCallback onAddCountdown;

  const _CountdownsSection({
    required this.store,
    required this.onAddCountdown,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Jalons & repères',
                style: MomentumTheme.sectionTitle(context),
              ),
            ),
            TextButton.icon(
              onPressed: onAddCountdown,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.hairline, width: 0.75),
          ),
          child: Column(
            children: List.generate(store.countdowns.length, (i) {
              final c = store.countdowns[i];
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.title,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                c.subtitleText,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          c.badgeText,
                          style: MomentumTheme.monoStat(
                            context,
                            size: 16,
                            color: tokens.accent,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < store.countdowns.length - 1)
                    Divider(height: 1, indent: 18, color: tokens.hairline),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// MENTAL — Organic Breathing Sanctuary + Mood Check-in + Journal
// ============================================================================
class _BreathingSanctuary extends StatefulWidget {
  const _BreathingSanctuary();

  @override
  State<_BreathingSanctuary> createState() => _BreathingSanctuaryState();
}

class _BreathingSanctuaryState extends State<_BreathingSanctuary>
    with SingleTickerProviderStateMixin {
  static const _phases = ['Inspirer', 'Retenir', 'Expirer', 'Pause'];
  late final AnimationController _breathCtrl;
  Timer? _timer;
  bool _running = false;
  int _phaseIndex = 0;
  int _secondsLeft = 4;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    if (_running) {
      _timer?.cancel();
      _breathCtrl.stop();
      _breathCtrl.value = 0;
      setState(() {
        _running = false;
        _phaseIndex = 0;
        _secondsLeft = 4;
      });
      return;
    }
    setState(() {
      _running = true;
      _phaseIndex = 0;
      _secondsLeft = 4;
    });
    _animateCurrentPhase();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft -= 1;
        } else {
          _phaseIndex = (_phaseIndex + 1) % _phases.length;
          _secondsLeft = 4;
          _animateCurrentPhase();
        }
      });
    });
  }

  void _animateCurrentPhase() {
    if (_phaseIndex == 0) {
      _breathCtrl.forward(from: 0);
    } else if (_phaseIndex == 2) {
      _breathCtrl.reverse(from: 1);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline, width: 0.75),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _breathCtrl,
            builder: (context, _) {
              final t = reducedMotion ? 0.5 : Curves.easeInOut.transform(_breathCtrl.value);
              final innerSize = _running ? 46 + (26 * t) : 54.0;
              return SizedBox(
                width: 82,
                height: 82,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: MomentumTheme.slateBlue.withValues(alpha: 0.08),
                      ),
                    ),
                    Container(
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: MomentumTheme.slateBlue.withValues(
                          alpha: _running ? 0.18 + (0.14 * t) : 0.14,
                        ),
                      ),
                    ),
                    Text(
                      _running ? '${_secondsLeft}s' : '4·4',
                      style: MomentumTheme.monoStat(
                        context,
                        size: 14,
                        color: MomentumTheme.slateBlue,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Respiration carrée',
                  style: MomentumTheme.sectionTitle(context, size: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  _running
                      ? _phases[_phaseIndex]
                      : 'Apaiser le rythme en quatre temps.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: _running ? MomentumTheme.slateBlue : tokens.inkMuted,
                    fontWeight: _running ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _toggle,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(_running ? 'Arrêter' : 'Commencer'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodJournalSection extends StatefulWidget {
  final MomentumStore store;
  const _MoodJournalSection({required this.store});

  @override
  State<_MoodJournalSection> createState() => _MoodJournalSectionState();
}

class _MoodJournalSectionState extends State<_MoodJournalSection> {
  final _gratitudeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _gratitudeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final mood = store.currentMood;
    final tokens = context.lueur;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline, width: 0.75),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'État d’esprit',
            style: MomentumTheme.sectionTitle(context, size: 18),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: UserMood.values.map((m) {
              final active = m == mood;
              return _SelectablePill(
                label: m.label,
                selected: active,
                onTap: () {
                  HapticFeedback.selectionClick();
                  store.logMoodCheckIn(
                    mood: m,
                    note: _noteCtrl.text,
                    gratitude: _gratitudeCtrl.text,
                  );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            mood.adaptiveAdvice,
            style: TextStyle(
              fontFamily: MomentumTheme.fontSerif,
              fontStyle: FontStyle.italic,
              fontSize: 14,
              height: 1.45,
              color: tokens.inkMuted,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _gratitudeCtrl,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Une gratitude aujourd’hui…',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteCtrl,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Note libre (facultatif)…',
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                store.logMoodCheckIn(
                  mood: mood,
                  note: _noteCtrl.text,
                  gratitude: _gratitudeCtrl.text,
                );
                _gratitudeCtrl.clear();
                _noteCtrl.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bilan enregistré dans votre carnet.')),
                );
              },
              child: const Text('Enregistrer dans le carnet'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodHistorySection extends StatelessWidget {
  final List<MoodEntry> entries;
  const _MoodHistorySection({required this.entries});

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Carnet récent',
          style: MomentumTheme.sectionTitle(context),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.hairline, width: 0.75),
          ),
          child: Column(
            children: List.generate(
              entries.take(4).length,
              (i) {
                final e = entries[i];
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              e.mood.icon,
                              size: 18,
                              color: e.mood.color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.mood.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                if (e.gratitude.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    e.gratitude,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.4,
                                      color: tokens.ink,
                                    ),
                                  ),
                                ],
                                if (e.note.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    e.note,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: tokens.inkMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < entries.take(4).length - 1)
                      Divider(height: 1, indent: 48, color: tokens.hairline),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// CORPS — Editorial Typographic Metrics Strip + Measurable Goals
// ============================================================================
class _BodyMetricsStrip extends StatelessWidget {
  final MomentumStore store;
  const _BodyMetricsStrip({required this.store});

  @override
  Widget build(BuildContext context) {
    final h = store.health;
    final tokens = context.lueur;
    final stepsRatio = (h.steps / h.stepsGoal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline, width: 0.75),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mouvement du jour',
                      style: MomentumTheme.sectionTitle(context, size: 18),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      h.healthConnectEnabled
                          ? 'Synchronisé avec Santé'
                          : 'Suivi manuel',
                      style: TextStyle(fontSize: 12.5, color: tokens.inkMuted),
                    ),
                  ],
                ),
              ),
              Switch(
                value: h.healthConnectEnabled,
                onChanged: store.toggleHealthConnect,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Clean side-by-side typographic metrics — ZERO colored mini-boxes
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _EditorialMetric(
                    value: '${h.steps}',
                    label: 'Pas',
                    sub: 'sur ${h.stepsGoal}',
                  ),
                ),
                VerticalDivider(color: tokens.hairline, width: 24),
                Expanded(
                  child: _EditorialMetric(
                    value: '${h.workoutMinutes}m',
                    label: 'Effort',
                    sub: 'actif',
                  ),
                ),
                VerticalDivider(color: tokens.hairline, width: 24),
                Expanded(
                  child: _EditorialMetric(
                    value: '${h.sleepHours}h',
                    label: 'Sommeil',
                    sub: 'nuit',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: stepsRatio,
              minHeight: 4,
              color: MomentumTheme.sage,
              backgroundColor: tokens.surfaceMuted,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    store.logSteps(500);
                  },
                  child: const Text('+500 pas'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    store.logWorkoutMinutes(15);
                  },
                  child: const Text('+15 min'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditorialMetric extends StatelessWidget {
  final String value;
  final String label;
  final String sub;

  const _EditorialMetric({
    required this.value,
    required this.label,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.9,
            color: tokens.inkSubtle,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: MomentumTheme.monoStat(
            context,
            size: 20,
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: TextStyle(fontSize: 11.5, color: tokens.inkMuted),
        ),
      ],
    );
  }
}

class _ProgressGoalsSection extends StatelessWidget {
  final MomentumStore store;
  final VoidCallback onAddGoal;

  const _ProgressGoalsSection({
    required this.store,
    required this.onAddGoal,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Objectifs mesurables',
                style: MomentumTheme.sectionTitle(context),
              ),
            ),
            TextButton.icon(
              onPressed: onAddGoal,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Créer'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.hairline, width: 0.75),
          ),
          child: Column(
            children: List.generate(store.goals.length, (idx) {
              final goal = store.goals[idx];
              final isOnWidget = idx == store.activeGoalIndex;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          goal.title,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (isOnWidget) ...[
                                        const SizedBox(width: 8),
                                        Icon(
                                          Icons.push_pin_rounded,
                                          size: 13,
                                          color: tokens.accent,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${goal.formattedCurrent} / ${goal.formattedTarget} ${goal.unit} · ${goal.percent} %',
                                    style: MomentumTheme.monoStat(
                                      context,
                                      size: 12.5,
                                      color: tokens.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isOnWidget)
                              IconButton(
                                tooltip: 'Afficher sur le widget',
                                icon: Icon(
                                  Icons.push_pin_outlined,
                                  size: 18,
                                  color: tokens.inkSubtle,
                                ),
                                onPressed: () => store.selectActiveGoal(idx),
                              ),
                            Material(
                              color: tokens.ink,
                              borderRadius: BorderRadius.circular(22),
                              child: InkWell(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  store.incrementGoal(goal.id);
                                },
                                onLongPress: () {
                                  HapticFeedback.mediumImpact();
                                  store.resetGoal(goal.id);
                                },
                                borderRadius: BorderRadius.circular(22),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    '+${goal.formattedStep}',
                                    style: MomentumTheme.monoStat(
                                      context,
                                      size: 12.5,
                                      color: tokens.canvas,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: goal.progress,
                            minHeight: 4,
                            color: tokens.accent,
                            backgroundColor: tokens.surfaceMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (idx < store.goals.length - 1)
                    Divider(height: 1, indent: 18, color: tokens.hairline),
                ],
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Appui long sur le bouton + pour remettre un objectif à zéro.',
          style: TextStyle(fontSize: 12, color: tokens.inkSubtle),
        ),
      ],
    );
  }
}

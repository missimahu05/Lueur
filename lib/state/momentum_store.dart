import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/seed_content.dart';
import '../models/momentum_models.dart';
import '../services/sync_service.dart';
import '../services/widget_bridge_service.dart';
import '../theme/momentum_theme.dart';

class MomentumStore extends ChangeNotifier {
  final MomentumPersistenceService _persistence;
  final WidgetBridgeService _widgetBridge;
  final Uuid _uuid = const Uuid();

  bool _initialized = false;
  bool _isDarkMode = false;
  String _userName = 'Vous';
  bool _dailyRemindersEnabled = true;
  int _reminderHour = 8;

  UserMood _currentMood = UserMood.determined;
  MotivationPillar? _activePillarFilter;
  int _currentQuoteIndex = 0;

  List<QuoteItem> _quotes = [];
  List<HabitItem> _habits = [];
  List<ProgressGoal> _goals = [];
  int _activeGoalIndex = 0;
  List<CountdownItem> _countdowns = [];
  List<FocusTask> _focusTasks = [];
  List<MoodEntry> _moodHistory = [];
  List<ChallengeItem> _challenges = [];
  List<SocialChallenge> _socialChallenges = [];
  List<TimeCapsule> _capsules = [];
  WidgetStyleConfig _widgetStyle = const WidgetStyleConfig();
  HealthSnapshot _health = const HealthSnapshot();

  // Pomodoro state
  int _pomodoroDurationSeconds = 25 * 60;
  int _pomodoroRemainingSeconds = 25 * 60;
  bool _pomodoroRunning = false;
  int _pomodoroCompletedSessions = 2;
  Timer? _pomodoroTimer;
  bool _widgetPinSupported = false;

  MomentumStore({
    MomentumPersistenceService? persistence,
    WidgetBridgeService? widgetBridge,
  })  : _persistence = persistence ?? MomentumPersistenceService(),
        _widgetBridge = widgetBridge ?? WidgetBridgeService();

  // Getters
  bool get initialized => _initialized;
  bool get isDarkMode => _isDarkMode;
  String get userName => _userName;
  bool get dailyRemindersEnabled => _dailyRemindersEnabled;
  int get reminderHour => _reminderHour;
  UserMood get currentMood => _currentMood;
  MotivationPillar? get activePillarFilter => _activePillarFilter;
  int get currentQuoteIndex => _currentQuoteIndex;
  List<QuoteItem> get quotes => List.unmodifiable(_quotes);
  List<HabitItem> get habits => List.unmodifiable(_habits);
  List<ProgressGoal> get goals => List.unmodifiable(_goals);
  int get activeGoalIndex => _activeGoalIndex;
  List<CountdownItem> get countdowns => List.unmodifiable(_countdowns);
  List<FocusTask> get focusTasks => List.unmodifiable(_focusTasks);
  List<MoodEntry> get moodHistory => List.unmodifiable(_moodHistory);
  List<ChallengeItem> get challenges => List.unmodifiable(_challenges);
  List<SocialChallenge> get socialChallenges =>
      List.unmodifiable(_socialChallenges);
  List<TimeCapsule> get capsules => List.unmodifiable(_capsules);
  WidgetStyleConfig get widgetStyle => _widgetStyle;
  HealthSnapshot get health => _health;
  bool get widgetPinSupported => _widgetPinSupported;
  String get syncProviderLabel => _persistence.cloudSync.providerName;

  int get pomodoroDurationSeconds => _pomodoroDurationSeconds;
  int get pomodoroRemainingSeconds => _pomodoroRemainingSeconds;
  bool get pomodoroRunning => _pomodoroRunning;
  int get pomodoroCompletedSessions => _pomodoroCompletedSessions;

  String get formattedPomodoro {
    final m = (_pomodoroRemainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_pomodoroRemainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  List<QuoteItem> get filteredQuotes {
    var list = _quotes;
    if (_activePillarFilter != null) {
      list = list.where((q) => q.pillar == _activePillarFilter).toList();
    }
    if (list.isEmpty) return _quotes;
    return list;
  }

  List<QuoteItem> get favoriteQuotes =>
      _quotes.where((q) => q.isFavorite).toList();

  QuoteItem get activeQuote {
    if (_quotes.isEmpty) {
      return const QuoteItem(
        id: 'fallback',
        text: 'Chaque action régulière crée votre élan.',
        author: 'Lueur',
        pillar: MotivationPillar.habits,
      );
    }
    return _quotes[_currentQuoteIndex % _quotes.length];
  }

  ProgressGoal get activeGoal {
    if (_goals.isEmpty) {
      return const ProgressGoal(
        id: 'fallback_goal',
        title: 'Hydratation',
        unit: 'L',
        currentValue: 1,
        targetValue: 2,
        stepIncrement: 0.25,
        pillar: MotivationPillar.sport,
      );
    }
    return _goals[_activeGoalIndex % _goals.length];
  }

  int get completedHabitsToday =>
      _habits.where((h) => h.completedToday).length;

  int get totalEarnedBadges =>
      _challenges.where((c) => c.isCompleted).length;

  TimeCapsule? get pinnedUnlockedCapsule {
    for (final c in _capsules) {
      if (c.pinExcerptToWidget && c.isUnlocked) return c;
    }
    return null;
  }

  String get smartContextualHeadline {
    final slot = TimeSlotX.current();
    if (pinnedUnlockedCapsule != null && slot == TimeSlot.evening) {
      return 'Capsule temporelle';
    }
    switch (slot) {
      case TimeSlot.morning:
        return 'Matin';
      case TimeSlot.afternoon:
        return 'Après-midi';
      case TimeSlot.evening:
        return 'Soir';
      case TimeSlot.any:
        return 'Aujourd’hui';
    }
  }

  String get smartContextualSubtext {
    final slot = TimeSlotX.current();
    final capsule = pinnedUnlockedCapsule;
    if (capsule != null && slot == TimeSlot.evening) {
      return capsule.excerpt;
    }
    switch (slot) {
      case TimeSlot.morning:
        final nextHabit = _habits.firstWhere(
          (h) => !h.completedToday,
          orElse: () => _habits.first,
        );
        return 'Routine : ${nextHabit.title}';
      case TimeSlot.afternoon:
        final nextTask = _focusTasks.firstWhere(
          (t) => !t.completed,
          orElse: () => const FocusTask(id: 'done', title: 'Bloc focus de 25 min'),
        );
        return 'Priorité : ${nextTask.title}';
      case TimeSlot.evening:
        return 'Prenez un instant pour noter une gratitude du jour.';
      case TimeSlot.any:
        return _currentMood.adaptiveAdvice;
    }
  }

  Future<void> initialize() async {
    final saved = await _persistence.loadState();
    if (saved != null) {
      _hydrateFromJson(saved);
    } else {
      _seedDefaults();
    }
    _widgetPinSupported = await _widgetBridge.isPinSupported();
    await pullFromHomeWidgets();
    _initialized = true;
    notifyListeners();
    await _persistAndSyncWidgets();
  }

  void _seedDefaults() {
    _quotes = List.of(SeedContent.initialQuotes());
    _habits = List.of(SeedContent.initialHabits());
    _goals = List.of(SeedContent.initialGoals());
    _countdowns = List.of(SeedContent.initialCountdowns());
    _focusTasks = List.of(SeedContent.initialFocusTasks());
    _challenges = List.of(SeedContent.initialChallenges());
    _socialChallenges = List.of(SeedContent.initialSocialChallenges());
    _capsules = List.of(SeedContent.initialCapsules());
    _moodHistory = [
      MoodEntry(
        id: 'm1',
        mood: UserMood.determined,
        note: 'Cap clair pour la semaine.',
        gratitude: 'Reconnaissant pour mon énergie ce matin.',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      ),
    ];
  }

  void _hydrateFromJson(Map<String, dynamic> json) {
    _isDarkMode = json['isDarkMode'] as bool? ?? false;
    _userName = json['userName'] as String? ?? 'Vous';
    _dailyRemindersEnabled = json['dailyRemindersEnabled'] as bool? ?? true;
    _reminderHour = json['reminderHour'] as int? ?? 8;
    _currentMood = UserMoodX.fromKey(json['currentMood'] as String?);
    _currentQuoteIndex = json['currentQuoteIndex'] as int? ?? 0;
    _activeGoalIndex = json['activeGoalIndex'] as int? ?? 0;
    _pomodoroCompletedSessions =
        json['pomodoroCompletedSessions'] as int? ?? 2;

    _quotes = ((json['quotes'] as List?) ?? [])
        .map((e) => QuoteItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_quotes.isEmpty) _quotes = List.of(SeedContent.initialQuotes());

    _habits = ((json['habits'] as List?) ?? [])
        .map((e) => HabitItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_habits.isEmpty) _habits = List.of(SeedContent.initialHabits());

    _goals = ((json['goals'] as List?) ?? [])
        .map((e) => ProgressGoal.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_goals.isEmpty) _goals = List.of(SeedContent.initialGoals());

    _countdowns = ((json['countdowns'] as List?) ?? [])
        .map((e) => CountdownItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_countdowns.isEmpty) {
      _countdowns = List.of(SeedContent.initialCountdowns());
    }

    _focusTasks = ((json['focusTasks'] as List?) ?? [])
        .map((e) => FocusTask.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_focusTasks.isEmpty) {
      _focusTasks = List.of(SeedContent.initialFocusTasks());
    }

    _moodHistory = ((json['moodHistory'] as List?) ?? [])
        .map((e) => MoodEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    _challenges = ((json['challenges'] as List?) ?? [])
        .map((e) => ChallengeItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_challenges.isEmpty) {
      _challenges = List.of(SeedContent.initialChallenges());
    }

    _socialChallenges = ((json['socialChallenges'] as List?) ?? [])
        .map((e) => SocialChallenge.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_socialChallenges.isEmpty) {
      _socialChallenges = List.of(SeedContent.initialSocialChallenges());
    }

    _capsules = ((json['capsules'] as List?) ?? [])
        .map((e) => TimeCapsule.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_capsules.isEmpty) _capsules = List.of(SeedContent.initialCapsules());

    if (json['widgetStyle'] is Map<String, dynamic>) {
      _widgetStyle =
          WidgetStyleConfig.fromJson(json['widgetStyle'] as Map<String, dynamic>);
    }
    if (json['health'] is Map<String, dynamic>) {
      _health = HealthSnapshot.fromJson(json['health'] as Map<String, dynamic>);
    }
  }

  Map<String, dynamic> _toJson() => {
        'isDarkMode': _isDarkMode,
        'userName': _userName,
        'dailyRemindersEnabled': _dailyRemindersEnabled,
        'reminderHour': _reminderHour,
        'currentMood': _currentMood.name,
        'currentQuoteIndex': _currentQuoteIndex,
        'activeGoalIndex': _activeGoalIndex,
        'pomodoroCompletedSessions': _pomodoroCompletedSessions,
        'quotes': _quotes.map((e) => e.toJson()).toList(),
        'habits': _habits.map((e) => e.toJson()).toList(),
        'goals': _goals.map((e) => e.toJson()).toList(),
        'countdowns': _countdowns.map((e) => e.toJson()).toList(),
        'focusTasks': _focusTasks.map((e) => e.toJson()).toList(),
        'moodHistory': _moodHistory.map((e) => e.toJson()).toList(),
        'challenges': _challenges.map((e) => e.toJson()).toList(),
        'socialChallenges': _socialChallenges.map((e) => e.toJson()).toList(),
        'capsules': _capsules.map((e) => e.toJson()).toList(),
        'widgetStyle': _widgetStyle.toJson(),
        'health': _health.toJson(),
      };

  /// Merges any direct interactions performed on Android home screen widgets.
  Future<void> pullFromHomeWidgets() async {
    final mutations = await _widgetBridge.pullWidgetMutations();
    if (mutations == null || mutations.isEmpty) return;

    bool changed = false;

    final quoteIdx = mutations['quote_index'];
    if (quoteIdx is int && _quotes.isNotEmpty) {
      final normalized = quoteIdx % _quotes.length;
      if (normalized != _currentQuoteIndex) {
        _currentQuoteIndex = normalized;
        changed = true;
      }
    }

    final favQuoteId = mutations['quote_fav_toggled_id'] as String?;
    final favQuoteVal = mutations['quote_fav_toggled_val'] as bool?;
    if (favQuoteId != null && favQuoteVal != null) {
      final idx = _quotes.indexWhere((q) => q.id == favQuoteId);
      if (idx != -1 && _quotes[idx].isFavorite != favQuoteVal) {
        _quotes[idx] = _quotes[idx].copyWith(isFavorite: favQuoteVal);
        changed = true;
      }
    }

    final habitStates = mutations['habit_states'];
    if (habitStates is List) {
      for (final item in habitStates) {
        if (item is Map) {
          final id = item['id'] as String?;
          final done = item['completed'] as bool?;
          final streak = item['streak'] as int?;
          final idx = _habits.indexWhere((h) => h.id == id);
          if (idx != -1 && done != null && streak != null) {
            if (_habits[idx].completedToday != done ||
                _habits[idx].streak != streak) {
              _habits[idx] = _habits[idx].copyWith(
                completedToday: done,
                streak: streak,
                bestStreak:
                    streak > _habits[idx].bestStreak ? streak : _habits[idx].bestStreak,
              );
              changed = true;
            }
          }
        }
      }
    }

    final goalId = mutations['active_goal_id'] as String?;
    final goalCurrent = mutations['active_goal_current'];
    if (goalId != null && goalCurrent is num) {
      final idx = _goals.indexWhere((g) => g.id == goalId);
      if (idx != -1) {
        _activeGoalIndex = idx;
        if ((_goals[idx].currentValue - goalCurrent.toDouble()).abs() > 0.001) {
          _goals[idx] = _goals[idx].copyWith(currentValue: goalCurrent.toDouble());
          changed = true;
        }
      }
    }

    final socialBoostDelta = mutations['social_boost_delta'];
    if (socialBoostDelta is int && socialBoostDelta > 0 && _socialChallenges.isNotEmpty) {
      final first = _socialChallenges.first;
      final updated = first.participants.map((p) {
        if (p.isCurrentUser) {
          return p.copyWith(score: p.score + socialBoostDelta);
        }
        return p;
      }).toList();
      _socialChallenges[0] = first.copyWith(participants: updated);
      changed = true;
    }

    if (changed) {
      notifyListeners();
      await _persistence.saveState(_toJson());
    }
  }

  Map<String, dynamic> _buildWidgetPayload() {
    final palette = MomentumTheme.paletteById(_widgetStyle.paletteId);
    final topHabits = _habits.take(3).map((h) => {
          'id': h.id,
          'title': h.title,
          'streak': h.streak,
          'completed': h.completedToday,
        }).toList();

    final primaryGoal = activeGoal;
    final allGoals = _goals
        .map((g) => {
              'id': g.id,
              'title': g.title,
              'unit': g.unit,
              'current': g.currentValue,
              'target': g.targetValue,
              'step': g.stepIncrement,
            })
        .toList();

    final primaryCountdown = _countdowns.isNotEmpty
        ? _countdowns.first
        : CountdownItem(
            id: 'default_cd',
            title: 'Objectif 30 jours',
            targetDate: DateTime.now().add(const Duration(days: 30)),
            pillar: MotivationPillar.habits,
          );

    final primarySocial =
        _socialChallenges.isNotEmpty ? _socialChallenges.first : null;
    final ranked = primarySocial?.rankedParticipants ?? [];

    final capsule = pinnedUnlockedCapsule;

    return {
      'style': {
        'paletteId': palette.id,
        'bgColor': palette.background.toARGB32(),
        'surfaceColor': palette.surface.toARGB32(),
        'accentColor': palette.accent.toARGB32(),
        'textPrimary': palette.textPrimary.toARGB32(),
        'textSecondary': palette.textSecondary.toARGB32(),
        'fontStyle': _widgetStyle.fontStyle,
        'opacity': _widgetStyle.opacity,
        'cornerRadius': _widgetStyle.cornerRadius,
        'smartContextual': _widgetStyle.smartContextualEnabled,
        'showAuthor': _widgetStyle.showAuthor,
        'photoPath': _widgetStyle.photoPath ?? '',
        'photoMantra': _widgetStyle.photoMantra,
        'photoScrimOpacity': _widgetStyle.photoScrimOpacity,
      },
      'context': {
        'moodLabel': _currentMood.label,
        'headline': smartContextualHeadline,
        'subtext': smartContextualSubtext,
        'capsuleExcerpt': capsule?.excerpt ?? '',
      },
      'quotes': _quotes
          .map((q) => {
                'id': q.id,
                'text': q.text,
                'author': q.author,
                'pillar': q.pillar.shortLabel,
                'isFavorite': q.isFavorite,
              })
          .toList(),
      'currentQuoteIndex': _currentQuoteIndex,
      'habits': topHabits,
      'habitsCompletedCount': completedHabitsToday,
      'habitsTotalCount': _habits.length,
      'goals': allGoals,
      'activeGoalIndex': _activeGoalIndex,
      'activeGoal': {
        'id': primaryGoal.id,
        'title': primaryGoal.title,
        'unit': primaryGoal.unit,
        'current': primaryGoal.currentValue,
        'target': primaryGoal.targetValue,
        'step': primaryGoal.stepIncrement,
        'percent': primaryGoal.percent,
      },
      'countdown': {
        'title': primaryCountdown.title,
        'badge': primaryCountdown.badgeText,
        'subtitle': primaryCountdown.subtitleText,
      },
      'pomodoro': {
        'formatted': formattedPomodoro,
        'remainingSeconds': _pomodoroRemainingSeconds,
        'durationSeconds': _pomodoroDurationSeconds,
        'running': _pomodoroRunning,
        'sessions': _pomodoroCompletedSessions,
      },
      'social': primarySocial == null
          ? {}
          : {
              'title': primarySocial.title,
              'unit': primarySocial.unit,
              'target': primarySocial.targetScore,
              'stepBoost': primarySocial.stepBoost,
              'userRank': primarySocial.currentUserRank,
              'top3': ranked
                  .take(3)
                  .map((p) => {
                        'name': p.name,
                        'score': p.score,
                        'isUser': p.isCurrentUser,
                      })
                  .toList(),
            },
    };
  }

  Future<void> _persistAndSyncWidgets() async {
    await _persistence.saveState(_toJson());
    await _widgetBridge.syncAllWidgets(_buildWidgetPayload());
  }

  // Theme & Settings
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void updateUserName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _userName = trimmed;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void setDailyReminders({bool? enabled, int? hour}) {
    if (enabled != null) _dailyRemindersEnabled = enabled;
    if (hour != null) _reminderHour = hour.clamp(5, 22);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Quotes & Feed
  void setPillarFilter(MotivationPillar? pillar) {
    _activePillarFilter = pillar;
    notifyListeners();
  }

  void setCurrentQuoteById(String quoteId) {
    final idx = _quotes.indexWhere((q) => q.id == quoteId);
    if (idx != -1) {
      _currentQuoteIndex = idx;
      notifyListeners();
      _persistAndSyncWidgets();
    }
  }

  void toggleFavoriteQuote(String quoteId) {
    final idx = _quotes.indexWhere((q) => q.id == quoteId);
    if (idx == -1) return;
    _quotes[idx] = _quotes[idx].copyWith(isFavorite: !_quotes[idx].isFavorite);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void addCustomQuote({
    required String text,
    required String author,
    required MotivationPillar pillar,
  }) {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;
    final quote = QuoteItem(
      id: _uuid.v4(),
      text: cleanText,
      author: author.trim().isEmpty ? _userName : author.trim(),
      pillar: pillar,
      moods: [_currentMood],
      timeSlot: TimeSlot.any,
      isFavorite: true,
      isCustom: true,
    );
    _quotes.insert(0, quote);
    _currentQuoteIndex = 0;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Mood & Journaling
  void logMoodCheckIn({
    required UserMood mood,
    required String note,
    required String gratitude,
  }) {
    _currentMood = mood;
    _moodHistory.insert(
      0,
      MoodEntry(
        id: _uuid.v4(),
        mood: mood,
        note: note.trim(),
        gratitude: gratitude.trim(),
        timestamp: DateTime.now(),
      ),
    );
    // Align active quote with selected mood
    final matchingIdx = _quotes.indexWhere((q) => q.moods.contains(mood));
    if (matchingIdx != -1) {
      _currentQuoteIndex = matchingIdx;
    }
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Habits & Streaks
  void toggleHabit(String habitId) {
    final idx = _habits.indexWhere((h) => h.id == habitId);
    if (idx == -1) return;
    final h = _habits[idx];
    final nextDone = !h.completedToday;
    final nextStreak = nextDone ? h.streak + 1 : (h.streak - 1).clamp(0, 9999);
    _habits[idx] = h.copyWith(
      completedToday: nextDone,
      streak: nextStreak,
      bestStreak: nextStreak > h.bestStreak ? nextStreak : h.bestStreak,
    );
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void addHabit({
    required String title,
    required MotivationPillar pillar,
    required TimeSlot routineSlot,
    bool isAbstinence = false,
  }) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    _habits.insert(
      0,
      HabitItem(
        id: _uuid.v4(),
        title: clean,
        pillar: pillar,
        routineSlot: routineSlot,
        isAbstinence: isAbstinence,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((h) => h.id == habitId);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Progress Goals
  void incrementGoal(String goalId, {double? customDelta}) {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx == -1) return;
    final g = _goals[idx];
    final delta = customDelta ?? g.stepIncrement;
    final nextVal = (g.currentValue + delta).clamp(0.0, g.targetValue * 2);
    _goals[idx] = g.copyWith(currentValue: nextVal);
    _activeGoalIndex = idx;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void resetGoal(String goalId) {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx == -1) return;
    _goals[idx] = _goals[idx].copyWith(currentValue: 0);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void selectActiveGoal(int index) {
    if (index < 0 || index >= _goals.length) return;
    _activeGoalIndex = index;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void addProgressGoal({
    required String title,
    required String unit,
    required double targetValue,
    required double stepIncrement,
    required MotivationPillar pillar,
  }) {
    if (title.trim().isEmpty || targetValue <= 0) return;
    _goals.add(
      ProgressGoal(
        id: _uuid.v4(),
        title: title.trim(),
        unit: unit.trim().isEmpty ? 'unites' : unit.trim(),
        currentValue: 0,
        targetValue: targetValue,
        stepIncrement: stepIncrement > 0 ? stepIncrement : 1,
        pillar: pillar,
      ),
    );
    _activeGoalIndex = _goals.length - 1;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Countdowns
  void addCountdown({
    required String title,
    required DateTime targetDate,
    required bool isElapsedMode,
    required MotivationPillar pillar,
  }) {
    if (title.trim().isEmpty) return;
    _countdowns.insert(
      0,
      CountdownItem(
        id: _uuid.v4(),
        title: title.trim(),
        targetDate: targetDate,
        isElapsedMode: isElapsedMode,
        pillar: pillar,
      ),
    );
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Focus Tasks & Pomodoro
  void toggleFocusTask(String taskId) {
    final idx = _focusTasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    _focusTasks[idx] =
        _focusTasks[idx].copyWith(completed: !_focusTasks[idx].completed);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void addFocusTask(String title) {
    if (title.trim().isEmpty) return;
    _focusTasks.add(FocusTask(id: _uuid.v4(), title: title.trim()));
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void setPomodoroMinutes(int minutes) {
    _pomodoroTimer?.cancel();
    _pomodoroRunning = false;
    _pomodoroDurationSeconds = minutes * 60;
    _pomodoroRemainingSeconds = minutes * 60;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void togglePomodoro() {
    if (_pomodoroRunning) {
      _pomodoroTimer?.cancel();
      _pomodoroRunning = false;
      notifyListeners();
      _persistAndSyncWidgets();
      return;
    }
    _pomodoroRunning = true;
    notifyListeners();
    _persistAndSyncWidgets();
    _pomodoroTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_pomodoroRemainingSeconds <= 1) {
        timer.cancel();
        _pomodoroRunning = false;
        _pomodoroCompletedSessions += 1;
        _pomodoroRemainingSeconds = _pomodoroDurationSeconds;
        notifyListeners();
        _persistAndSyncWidgets();
      } else {
        _pomodoroRemainingSeconds -= 1;
        notifyListeners();
      }
    });
  }

  void resetPomodoro() {
    _pomodoroTimer?.cancel();
    _pomodoroRunning = false;
    _pomodoroRemainingSeconds = _pomodoroDurationSeconds;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Health
  void logSteps(int delta) {
    _health = _health.copyWith(steps: (_health.steps + delta).clamp(0, 100000));
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void logWorkoutMinutes(int minutes) {
    _health = _health.copyWith(
      workoutMinutes: (_health.workoutMinutes + minutes).clamp(0, 600),
    );
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void toggleHealthConnect(bool enabled) {
    _health = _health.copyWith(healthConnectEnabled: enabled);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Challenges & Social
  void toggleJoinChallenge(String id) {
    final idx = _challenges.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    _challenges[idx] = _challenges[idx].copyWith(joined: !_challenges[idx].joined);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void logChallengeDay(String id) {
    final idx = _challenges.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final c = _challenges[idx];
    if (c.isCompleted) return;
    _challenges[idx] = c.copyWith(
      joined: true,
      completedDays: (c.completedDays + 1).clamp(0, c.durationDays),
    );
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void addCustomChallenge({
    required String title,
    required String description,
    required MotivationPillar pillar,
    required int durationDays,
    required String badgeTitle,
  }) {
    if (title.trim().isEmpty) return;
    _challenges.insert(
      0,
      ChallengeItem(
        id: _uuid.v4(),
        title: title.trim(),
        description: description.trim().isEmpty
            ? 'Defi personnalise sur $durationDays jours.'
            : description.trim(),
        pillar: pillar,
        durationDays: durationDays.clamp(3, 365),
        badgeTitle:
            badgeTitle.trim().isEmpty ? 'Champion Perso' : badgeTitle.trim(),
        joined: true,
        isCustom: true,
      ),
    );
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void boostSocialChallenge(String challengeId) {
    final idx = _socialChallenges.indexWhere((s) => s.id == challengeId);
    if (idx == -1) return;
    final sc = _socialChallenges[idx];
    final updated = sc.participants.map((p) {
      if (p.isCurrentUser) {
        return p.copyWith(score: p.score + sc.stepBoost);
      }
      return p;
    }).toList();
    _socialChallenges[idx] = sc.copyWith(participants: updated);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void sendEncouragement(String challengeId, String participantId) {
    final idx = _socialChallenges.indexWhere((s) => s.id == challengeId);
    if (idx == -1) return;
    final sc = _socialChallenges[idx];
    final updated = sc.participants.map((p) {
      if (p.id == participantId) {
        return p.copyWith(encouragements: p.encouragements + 1);
      }
      return p;
    }).toList();
    _socialChallenges[idx] = sc.copyWith(participants: updated);
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Time Capsules
  void addTimeCapsule({
    required String title,
    required String message,
    required String excerpt,
    required DateTime unlockDate,
    required bool pinToWidget,
  }) {
    if (title.trim().isEmpty || message.trim().isEmpty) return;
    if (pinToWidget) {
      _capsules = _capsules
          .map((c) => c.copyWith(pinExcerptToWidget: false))
          .toList();
    }
    final cleanExcerpt = excerpt.trim().isNotEmpty
        ? excerpt.trim()
        : (message.trim().length > 88
            ? '${message.trim().substring(0, 85)}...'
            : message.trim());
    _capsules.insert(
      0,
      TimeCapsule(
        id: _uuid.v4(),
        title: title.trim(),
        message: message.trim(),
        excerpt: cleanExcerpt,
        createdAt: DateTime.now(),
        unlockDate: unlockDate,
        pinExcerptToWidget: pinToWidget,
      ),
    );
    notifyListeners();
    _persistAndSyncWidgets();
  }

  void toggleCapsulePin(String capsuleId) {
    _capsules = _capsules.map((c) {
      if (c.id == capsuleId) {
        return c.copyWith(pinExcerptToWidget: !c.pinExcerptToWidget);
      }
      return c.copyWith(pinExcerptToWidget: false);
    }).toList();
    notifyListeners();
    _persistAndSyncWidgets();
  }

  // Widget Studio customization
  void updateWidgetStyle(WidgetStyleConfig next) {
    _widgetStyle = next;
    notifyListeners();
    _persistAndSyncWidgets();
  }

  Future<bool> pinWidgetToHomeScreen(HomeWidgetType type) async {
    await _persistAndSyncWidgets();
    return _widgetBridge.requestPinWidget(type);
  }

  Future<void> forceSyncWidgets() async {
    await _persistAndSyncWidgets();
  }

  @override
  void dispose() {
    _pomodoroTimer?.cancel();
    super.dispose();
  }
}

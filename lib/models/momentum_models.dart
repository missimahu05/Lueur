import 'package:flutter/material.dart';
import '../theme/momentum_theme.dart';

enum UserMood {
  determined,
  focused,
  energized,
  calm,
  tired,
  stressed,
}

extension UserMoodX on UserMood {
  String get label {
    switch (this) {
      case UserMood.determined:
        return 'Déterminé';
      case UserMood.focused:
        return 'Concentré';
      case UserMood.energized:
        return 'Énergique';
      case UserMood.calm:
        return 'Serein';
      case UserMood.tired:
        return 'Fatigué';
      case UserMood.stressed:
        return 'Sous pression';
    }
  }

  String get adaptiveAdvice {
    switch (this) {
      case UserMood.determined:
        return 'Cap sur votre priorité du matin : un bloc de 25 minutes sans distraction.';
      case UserMood.focused:
        return 'Protégez cet élan : achevez vos deux tâches clés avant de lever la tête.';
      case UserMood.energized:
        return 'Profitez de cette énergie pour un entraînement ou un défi exigeant.';
      case UserMood.calm:
        return 'Instant propice à la lecture, au recul ou à une lettre dans vos capsules.';
      case UserMood.tired:
        return 'Rythme doux aujourd’hui : un verre d’eau, quelques respirations et l’essentiel.';
      case UserMood.stressed:
        return 'Ralentissez : quatre cycles de respiration carrée, puis une seule action concrète.';
    }
  }

  IconData get icon {
    switch (this) {
      case UserMood.determined:
        return Icons.local_fire_department_outlined;
      case UserMood.focused:
        return Icons.center_focus_strong_outlined;
      case UserMood.energized:
        return Icons.bolt_rounded;
      case UserMood.calm:
        return Icons.spa_outlined;
      case UserMood.tired:
        return Icons.bedtime_outlined;
      case UserMood.stressed:
        return Icons.air_rounded;
    }
  }

  Color get color {
    switch (this) {
      case UserMood.determined:
        return const Color(0xFFC2592B);
      case UserMood.focused:
        return const Color(0xFF476C80);
      case UserMood.energized:
        return const Color(0xFF3E7A5E);
      case UserMood.calm:
        return const Color(0xFF4F8778);
      case UserMood.tired:
        return const Color(0xFF837364);
      case UserMood.stressed:
        return const Color(0xFFB85A52);
    }
  }

  static UserMood fromKey(String? key) {
    return UserMood.values.firstWhere(
      (e) => e.name == key,
      orElse: () => UserMood.determined,
    );
  }
}

enum TimeSlot {
  morning,
  afternoon,
  evening,
  any,
}

extension TimeSlotX on TimeSlot {
  String get label {
    switch (this) {
      case TimeSlot.morning:
        return 'Matin';
      case TimeSlot.afternoon:
        return 'Après-midi';
      case TimeSlot.evening:
        return 'Soir';
      case TimeSlot.any:
        return 'Toute la journée';
    }
  }

  static TimeSlot current([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour >= 5 && hour < 12) return TimeSlot.morning;
    if (hour >= 12 && hour < 18) return TimeSlot.afternoon;
    return TimeSlot.evening;
  }

  static TimeSlot fromKey(String? key) {
    return TimeSlot.values.firstWhere(
      (e) => e.name == key,
      orElse: () => TimeSlot.any,
    );
  }
}

class QuoteItem {
  final String id;
  final String text;
  final String author;
  final MotivationPillar pillar;
  final List<UserMood> moods;
  final TimeSlot timeSlot;
  final bool isFavorite;
  final bool isCustom;

  const QuoteItem({
    required this.id,
    required this.text,
    required this.author,
    required this.pillar,
    this.moods = const [],
    this.timeSlot = TimeSlot.any,
    this.isFavorite = false,
    this.isCustom = false,
  });

  QuoteItem copyWith({
    String? text,
    String? author,
    MotivationPillar? pillar,
    List<UserMood>? moods,
    TimeSlot? timeSlot,
    bool? isFavorite,
    bool? isCustom,
  }) {
    return QuoteItem(
      id: id,
      text: text ?? this.text,
      author: author ?? this.author,
      pillar: pillar ?? this.pillar,
      moods: moods ?? this.moods,
      timeSlot: timeSlot ?? this.timeSlot,
      isFavorite: isFavorite ?? this.isFavorite,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'author': author,
        'pillar': pillar.key,
        'moods': moods.map((m) => m.name).toList(),
        'timeSlot': timeSlot.name,
        'isFavorite': isFavorite,
        'isCustom': isCustom,
      };

  factory QuoteItem.fromJson(Map<String, dynamic> json) => QuoteItem(
        id: json['id'] as String,
        text: json['text'] as String,
        author: json['author'] as String? ?? 'Lueur',
        pillar: MotivationPillarX.fromKey(json['pillar'] as String?),
        moods: ((json['moods'] as List?) ?? [])
            .map((e) => UserMoodX.fromKey(e as String?))
            .toList(),
        timeSlot: TimeSlotX.fromKey(json['timeSlot'] as String?),
        isFavorite: json['isFavorite'] as bool? ?? false,
        isCustom: json['isCustom'] as bool? ?? false,
      );
}

class HabitItem {
  final String id;
  final String title;
  final MotivationPillar pillar;
  final TimeSlot routineSlot;
  final int streak;
  final int bestStreak;
  final bool completedToday;
  final bool isAbstinence;
  final DateTime createdAt;

  const HabitItem({
    required this.id,
    required this.title,
    required this.pillar,
    this.routineSlot = TimeSlot.morning,
    this.streak = 0,
    this.bestStreak = 0,
    this.completedToday = false,
    this.isAbstinence = false,
    required this.createdAt,
  });

  int get abstinenceDays =>
      DateTime.now().difference(createdAt).inDays.clamp(0, 9999);

  HabitItem copyWith({
    String? title,
    MotivationPillar? pillar,
    TimeSlot? routineSlot,
    int? streak,
    int? bestStreak,
    bool? completedToday,
    bool? isAbstinence,
    DateTime? createdAt,
  }) {
    return HabitItem(
      id: id,
      title: title ?? this.title,
      pillar: pillar ?? this.pillar,
      routineSlot: routineSlot ?? this.routineSlot,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      completedToday: completedToday ?? this.completedToday,
      isAbstinence: isAbstinence ?? this.isAbstinence,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'pillar': pillar.key,
        'routineSlot': routineSlot.name,
        'streak': streak,
        'bestStreak': bestStreak,
        'completedToday': completedToday,
        'isAbstinence': isAbstinence,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HabitItem.fromJson(Map<String, dynamic> json) => HabitItem(
        id: json['id'] as String,
        title: json['title'] as String,
        pillar: MotivationPillarX.fromKey(json['pillar'] as String?),
        routineSlot: TimeSlotX.fromKey(json['routineSlot'] as String?),
        streak: json['streak'] as int? ?? 0,
        bestStreak: json['bestStreak'] as int? ?? 0,
        completedToday: json['completedToday'] as bool? ?? false,
        isAbstinence: json['isAbstinence'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class ProgressGoal {
  final String id;
  final String title;
  final String unit;
  final double currentValue;
  final double targetValue;
  final double stepIncrement;
  final MotivationPillar pillar;

  const ProgressGoal({
    required this.id,
    required this.title,
    required this.unit,
    required this.currentValue,
    required this.targetValue,
    required this.stepIncrement,
    required this.pillar,
  });

  double get progress =>
      targetValue <= 0 ? 0 : (currentValue / targetValue).clamp(0.0, 1.0);

  int get percent => (progress * 100).round();

  String get formattedCurrent => currentValue == currentValue.roundToDouble()
      ? currentValue.toInt().toString()
      : currentValue.toStringAsFixed(1);

  String get formattedTarget => targetValue == targetValue.roundToDouble()
      ? targetValue.toInt().toString()
      : targetValue.toStringAsFixed(1);

  String get formattedStep => stepIncrement == stepIncrement.roundToDouble()
      ? stepIncrement.toInt().toString()
      : stepIncrement.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');

  ProgressGoal copyWith({
    String? title,
    String? unit,
    double? currentValue,
    double? targetValue,
    double? stepIncrement,
    MotivationPillar? pillar,
  }) {
    return ProgressGoal(
      id: id,
      title: title ?? this.title,
      unit: unit ?? this.unit,
      currentValue: currentValue ?? this.currentValue,
      targetValue: targetValue ?? this.targetValue,
      stepIncrement: stepIncrement ?? this.stepIncrement,
      pillar: pillar ?? this.pillar,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'unit': unit,
        'currentValue': currentValue,
        'targetValue': targetValue,
        'stepIncrement': stepIncrement,
        'pillar': pillar.key,
      };

  factory ProgressGoal.fromJson(Map<String, dynamic> json) => ProgressGoal(
        id: json['id'] as String,
        title: json['title'] as String,
        unit: json['unit'] as String,
        currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0,
        targetValue: (json['targetValue'] as num?)?.toDouble() ?? 100,
        stepIncrement: (json['stepIncrement'] as num?)?.toDouble() ?? 1,
        pillar: MotivationPillarX.fromKey(json['pillar'] as String?),
      );
}

class CountdownItem {
  final String id;
  final String title;
  final DateTime targetDate;
  final bool isElapsedMode;
  final MotivationPillar pillar;

  const CountdownItem({
    required this.id,
    required this.title,
    required this.targetDate,
    this.isElapsedMode = false,
    required this.pillar,
  });

  int get daysDelta {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(targetDate.year, targetDate.month, targetDate.day);
    if (isElapsedMode) {
      return today.difference(target).inDays.clamp(0, 99999);
    }
    return target.difference(today).inDays.clamp(0, 99999);
  }

  String get badgeText => isElapsedMode ? 'J+$daysDelta' : 'J-$daysDelta';

  String get subtitleText => isElapsedMode
      ? '$daysDelta jours écoulés depuis le début'
      : '$daysDelta jours restants';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'targetDate': targetDate.toIso8601String(),
        'isElapsedMode': isElapsedMode,
        'pillar': pillar.key,
      };

  factory CountdownItem.fromJson(Map<String, dynamic> json) => CountdownItem(
        id: json['id'] as String,
        title: json['title'] as String,
        targetDate: DateTime.tryParse(json['targetDate'] as String? ?? '') ??
            DateTime.now().add(const Duration(days: 30)),
        isElapsedMode: json['isElapsedMode'] as bool? ?? false,
        pillar: MotivationPillarX.fromKey(json['pillar'] as String?),
      );
}

class FocusTask {
  final String id;
  final String title;
  final bool completed;

  const FocusTask({
    required this.id,
    required this.title,
    this.completed = false,
  });

  FocusTask copyWith({String? title, bool? completed}) => FocusTask(
        id: id,
        title: title ?? this.title,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'completed': completed,
      };

  factory FocusTask.fromJson(Map<String, dynamic> json) => FocusTask(
        id: json['id'] as String,
        title: json['title'] as String,
        completed: json['completed'] as bool? ?? false,
      );
}

class MoodEntry {
  final String id;
  final UserMood mood;
  final String note;
  final String gratitude;
  final DateTime timestamp;

  const MoodEntry({
    required this.id,
    required this.mood,
    required this.note,
    required this.gratitude,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'mood': mood.name,
        'note': note,
        'gratitude': gratitude,
        'timestamp': timestamp.toIso8601String(),
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        id: json['id'] as String,
        mood: UserMoodX.fromKey(json['mood'] as String?),
        note: json['note'] as String? ?? '',
        gratitude: json['gratitude'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );
}

class ChallengeItem {
  final String id;
  final String title;
  final String description;
  final MotivationPillar pillar;
  final int durationDays;
  final int completedDays;
  final String badgeTitle;
  final bool joined;
  final bool isCustom;

  const ChallengeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.pillar,
    required this.durationDays,
    this.completedDays = 0,
    required this.badgeTitle,
    this.joined = false,
    this.isCustom = false,
  });

  double get progress =>
      durationDays <= 0 ? 0 : (completedDays / durationDays).clamp(0.0, 1.0);

  bool get isCompleted => completedDays >= durationDays;

  ChallengeItem copyWith({
    int? completedDays,
    bool? joined,
  }) =>
      ChallengeItem(
        id: id,
        title: title,
        description: description,
        pillar: pillar,
        durationDays: durationDays,
        completedDays: completedDays ?? this.completedDays,
        badgeTitle: badgeTitle,
        joined: joined ?? this.joined,
        isCustom: isCustom,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'pillar': pillar.key,
        'durationDays': durationDays,
        'completedDays': completedDays,
        'badgeTitle': badgeTitle,
        'joined': joined,
        'isCustom': isCustom,
      };

  factory ChallengeItem.fromJson(Map<String, dynamic> json) => ChallengeItem(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        pillar: MotivationPillarX.fromKey(json['pillar'] as String?),
        durationDays: json['durationDays'] as int? ?? 14,
        completedDays: json['completedDays'] as int? ?? 0,
        badgeTitle: json['badgeTitle'] as String? ?? 'Accompli',
        joined: json['joined'] as bool? ?? false,
        isCustom: json['isCustom'] as bool? ?? false,
      );
}

class SocialParticipant {
  final String id;
  final String name;
  final int score;
  final bool isCurrentUser;
  final int encouragements;

  const SocialParticipant({
    required this.id,
    required this.name,
    required this.score,
    this.isCurrentUser = false,
    this.encouragements = 0,
  });

  SocialParticipant copyWith({int? score, int? encouragements}) =>
      SocialParticipant(
        id: id,
        name: name,
        score: score ?? this.score,
        isCurrentUser: isCurrentUser,
        encouragements: encouragements ?? this.encouragements,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'score': score,
        'isCurrentUser': isCurrentUser,
        'encouragements': encouragements,
      };

  factory SocialParticipant.fromJson(Map<String, dynamic> json) =>
      SocialParticipant(
        id: json['id'] as String,
        name: json['name'] as String,
        score: json['score'] as int? ?? 0,
        isCurrentUser: json['isCurrentUser'] as bool? ?? false,
        encouragements: json['encouragements'] as int? ?? 0,
      );
}

class SocialChallenge {
  final String id;
  final String title;
  final String unit;
  final int targetScore;
  final int stepBoost;
  final List<SocialParticipant> participants;

  const SocialChallenge({
    required this.id,
    required this.title,
    required this.unit,
    required this.targetScore,
    required this.stepBoost,
    required this.participants,
  });

  List<SocialParticipant> get rankedParticipants {
    final copy = [...participants];
    copy.sort((a, b) => b.score.compareTo(a.score));
    return copy;
  }

  int get currentUserRank {
    final ranked = rankedParticipants;
    final idx = ranked.indexWhere((p) => p.isCurrentUser);
    return idx == -1 ? ranked.length : idx + 1;
  }

  SocialChallenge copyWith({List<SocialParticipant>? participants}) =>
      SocialChallenge(
        id: id,
        title: title,
        unit: unit,
        targetScore: targetScore,
        stepBoost: stepBoost,
        participants: participants ?? this.participants,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'unit': unit,
        'targetScore': targetScore,
        'stepBoost': stepBoost,
        'participants': participants.map((e) => e.toJson()).toList(),
      };

  factory SocialChallenge.fromJson(Map<String, dynamic> json) =>
      SocialChallenge(
        id: json['id'] as String,
        title: json['title'] as String,
        unit: json['unit'] as String? ?? 'pts',
        targetScore: json['targetScore'] as int? ?? 50000,
        stepBoost: json['stepBoost'] as int? ?? 500,
        participants: ((json['participants'] as List?) ?? [])
            .map((e) => SocialParticipant.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class TimeCapsule {
  final String id;
  final String title;
  final String message;
  final String excerpt;
  final DateTime createdAt;
  final DateTime unlockDate;
  final bool pinExcerptToWidget;

  const TimeCapsule({
    required this.id,
    required this.title,
    required this.message,
    required this.excerpt,
    required this.createdAt,
    required this.unlockDate,
    this.pinExcerptToWidget = false,
  });

  bool get isUnlocked => !DateTime.now().isBefore(unlockDate);

  int get daysUntilUnlock =>
      unlockDate.difference(DateTime.now()).inDays.clamp(0, 9999);

  TimeCapsule copyWith({bool? pinExcerptToWidget}) => TimeCapsule(
        id: id,
        title: title,
        message: message,
        excerpt: excerpt,
        createdAt: createdAt,
        unlockDate: unlockDate,
        pinExcerptToWidget: pinExcerptToWidget ?? this.pinExcerptToWidget,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'excerpt': excerpt,
        'createdAt': createdAt.toIso8601String(),
        'unlockDate': unlockDate.toIso8601String(),
        'pinExcerptToWidget': pinExcerptToWidget,
      };

  factory TimeCapsule.fromJson(Map<String, dynamic> json) => TimeCapsule(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        excerpt: json['excerpt'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        unlockDate: DateTime.tryParse(json['unlockDate'] as String? ?? '') ??
            DateTime.now().add(const Duration(days: 30)),
        pinExcerptToWidget: json['pinExcerptToWidget'] as bool? ?? false,
      );
}

enum HomeWidgetType {
  quote,
  habits,
  progress,
  countdownFocus,
  social,
  photoWhy,
}

extension HomeWidgetTypeX on HomeWidgetType {
  String get title {
    switch (this) {
      case HomeWidgetType.quote:
        return 'Citation';
      case HomeWidgetType.habits:
        return 'Habitudes';
      case HomeWidgetType.progress:
        return 'Objectif';
      case HomeWidgetType.countdownFocus:
        return 'Focus & Jalon';
      case HomeWidgetType.social:
        return 'Classement';
      case HomeWidgetType.photoWhy:
        return 'Photo & Mantra';
    }
  }

  String get subtitle {
    switch (this) {
      case HomeWidgetType.quote:
        return 'Une pensée choisie selon l’heure, votre humeur et vos capsules.';
      case HomeWidgetType.habits:
        return 'Cochez vos trois routines essentielles sans ouvrir l’application.';
      case HomeWidgetType.progress:
        return 'Suivez et avancez sur votre hydratation, lecture ou entraînement.';
      case HomeWidgetType.countdownFocus:
        return 'Lancez un minuteur Pomodoro ou suivez votre prochain jalon.';
      case HomeWidgetType.social:
        return 'Gardez un œil sur votre défi de groupe et ajoutez vos points.';
      case HomeWidgetType.photoWhy:
        return 'Une image personnelle habillée de votre mantra quotidien.';
    }
  }

  IconData get icon {
    switch (this) {
      case HomeWidgetType.quote:
        return Icons.format_quote_rounded;
      case HomeWidgetType.habits:
        return Icons.check_circle_outline_rounded;
      case HomeWidgetType.progress:
        return Icons.donut_large_rounded;
      case HomeWidgetType.countdownFocus:
        return Icons.timelapse_rounded;
      case HomeWidgetType.social:
        return Icons.groups_outlined;
      case HomeWidgetType.photoWhy:
        return Icons.photo_outlined;
    }
  }

  String get androidProviderKey {
    switch (this) {
      case HomeWidgetType.quote:
        return 'quote';
      case HomeWidgetType.habits:
        return 'habits';
      case HomeWidgetType.progress:
        return 'progress';
      case HomeWidgetType.countdownFocus:
        return 'countdown_focus';
      case HomeWidgetType.social:
        return 'social';
      case HomeWidgetType.photoWhy:
        return 'photo_why';
    }
  }
}

class WidgetStyleConfig {
  final String paletteId;
  final String fontStyle; // serif, sans, mono
  final double opacity; // 0.55 - 1.0
  final double cornerRadius; // 8 - 28
  final bool smartContextualEnabled;
  final bool showAuthor;
  final String? photoPath;
  final String photoMantra;
  final double photoScrimOpacity; // 0.25 - 0.85

  const WidgetStyleConfig({
    this.paletteId = 'ivory_editorial',
    this.fontStyle = 'serif',
    this.opacity = 0.98,
    this.cornerRadius = 22,
    this.smartContextualEnabled = true,
    this.showAuthor = true,
    this.photoPath,
    this.photoMantra =
        'Chaque effort silencieux façonne la personne que je deviens.',
    this.photoScrimOpacity = 0.48,
  });

  WidgetStyleConfig copyWith({
    String? paletteId,
    String? fontStyle,
    double? opacity,
    double? cornerRadius,
    bool? smartContextualEnabled,
    bool? showAuthor,
    String? photoPath,
    bool clearPhoto = false,
    String? photoMantra,
    double? photoScrimOpacity,
  }) {
    return WidgetStyleConfig(
      paletteId: paletteId ?? this.paletteId,
      fontStyle: fontStyle ?? this.fontStyle,
      opacity: opacity ?? this.opacity,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      smartContextualEnabled:
          smartContextualEnabled ?? this.smartContextualEnabled,
      showAuthor: showAuthor ?? this.showAuthor,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      photoMantra: photoMantra ?? this.photoMantra,
      photoScrimOpacity: photoScrimOpacity ?? this.photoScrimOpacity,
    );
  }

  Map<String, dynamic> toJson() => {
        'paletteId': paletteId,
        'fontStyle': fontStyle,
        'opacity': opacity,
        'cornerRadius': cornerRadius,
        'smartContextualEnabled': smartContextualEnabled,
        'showAuthor': showAuthor,
        'photoPath': photoPath,
        'photoMantra': photoMantra,
        'photoScrimOpacity': photoScrimOpacity,
      };

  factory WidgetStyleConfig.fromJson(Map<String, dynamic> json) =>
      WidgetStyleConfig(
        paletteId: json['paletteId'] as String? ?? 'ivory_editorial',
        fontStyle: json['fontStyle'] as String? ?? 'serif',
        opacity: (json['opacity'] as num?)?.toDouble() ?? 0.98,
        cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 22,
        smartContextualEnabled: json['smartContextualEnabled'] as bool? ?? true,
        showAuthor: json['showAuthor'] as bool? ?? true,
        photoPath: json['photoPath'] as String?,
        photoMantra: json['photoMantra'] as String? ??
            'Chaque effort silencieux façonne la personne que je deviens.',
        photoScrimOpacity:
            (json['photoScrimOpacity'] as num?)?.toDouble() ?? 0.48,
      );
}

class HealthSnapshot {
  final int steps;
  final int stepsGoal;
  final int workoutMinutes;
  final double sleepHours;
  final bool healthConnectEnabled;

  const HealthSnapshot({
    this.steps = 6450,
    this.stepsGoal = 10000,
    this.workoutMinutes = 35,
    this.sleepHours = 7.4,
    this.healthConnectEnabled = false,
  });

  HealthSnapshot copyWith({
    int? steps,
    int? stepsGoal,
    int? workoutMinutes,
    double? sleepHours,
    bool? healthConnectEnabled,
  }) {
    return HealthSnapshot(
      steps: steps ?? this.steps,
      stepsGoal: stepsGoal ?? this.stepsGoal,
      workoutMinutes: workoutMinutes ?? this.workoutMinutes,
      sleepHours: sleepHours ?? this.sleepHours,
      healthConnectEnabled: healthConnectEnabled ?? this.healthConnectEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'steps': steps,
        'stepsGoal': stepsGoal,
        'workoutMinutes': workoutMinutes,
        'sleepHours': sleepHours,
        'healthConnectEnabled': healthConnectEnabled,
      };

  factory HealthSnapshot.fromJson(Map<String, dynamic> json) => HealthSnapshot(
        steps: json['steps'] as int? ?? 6450,
        stepsGoal: json['stepsGoal'] as int? ?? 10000,
        workoutMinutes: json['workoutMinutes'] as int? ?? 35,
        sleepHours: (json['sleepHours'] as num?)?.toDouble() ?? 7.4,
        healthConnectEnabled: json['healthConnectEnabled'] as bool? ?? false,
      );
}

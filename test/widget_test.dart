import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:lueur/main.dart';
import 'package:lueur/models/momentum_models.dart';
import 'package:lueur/state/momentum_store.dart';
import 'package:lueur/theme/momentum_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('MomentumStore initializes and mutates all 4 pillars safely', () async {
    final store = MomentumStore();
    await store.initialize();

    expect(store.initialized, isTrue);
    expect(store.isDarkMode, isFalse);
    expect(store.quotes.length, greaterThanOrEqualTo(20));
    expect(store.habits.length, greaterThanOrEqualTo(4));
    expect(store.goals.length, greaterThanOrEqualTo(3));
    expect(store.challenges.length, greaterThanOrEqualTo(3));
    expect(store.socialChallenges.isNotEmpty, isTrue);
    expect(store.capsules.isNotEmpty, isTrue);

    // Toggle habit updates streak
    final firstHabit = store.habits.first;
    final initialStreak = firstHabit.streak;
    final initialDone = firstHabit.completedToday;
    store.toggleHabit(firstHabit.id);
    expect(store.habits.first.completedToday, equals(!initialDone));
    expect(
      store.habits.first.streak,
      equals(initialDone ? initialStreak - 1 : initialStreak + 1),
    );

    // Increment & add progress goal
    final firstGoal = store.goals.first;
    final prevVal = firstGoal.currentValue;
    store.incrementGoal(firstGoal.id);
    expect(store.goals.first.currentValue, greaterThan(prevVal));
    store.addProgressGoal(
      title: 'Squats',
      unit: 'rép.',
      targetValue: 60,
      stepIncrement: 10,
      pillar: MotivationPillar.sport,
    );
    expect(store.goals.any((g) => g.title == 'Squats'), isTrue);

    // Toggle favorite quote & add custom quote
    final firstQuote = store.quotes.first;
    store.toggleFavoriteQuote(firstQuote.id);
    expect(store.quotes.first.isFavorite, isTrue);
    store.addCustomQuote(
      text: 'La constance gagne toujours.',
      author: 'Test',
      pillar: MotivationPillar.habits,
    );
    expect(store.activeQuote.text, equals('La constance gagne toujours.'));

    // Toggle focus task & challenge & social boost
    store.toggleFocusTask(store.focusTasks.first.id);
    final prevDays = store.challenges.first.completedDays;
    store.logChallengeDay(store.challenges.first.id);
    expect(store.challenges.first.completedDays, equals(prevDays + 1));

    final socialBefore = store.socialChallenges.first.participants
        .firstWhere((p) => p.isCurrentUser)
        .score;
    store.boostSocialChallenge(store.socialChallenges.first.id);
    final socialAfter = store.socialChallenges.first.participants
        .firstWhere((p) => p.isCurrentUser)
        .score;
    expect(socialAfter, greaterThan(socialBefore));

    // Log mood adapts quote & records history
    store.logMoodCheckIn(
      mood: UserMood.calm,
      note: 'Calme et aligné',
      gratitude: 'Temps de qualité',
    );
    expect(store.currentMood, equals(UserMood.calm));
    expect(store.moodHistory.first.gratitude, equals('Temps de qualité'));

    // Add Time Capsule
    final prevCapsules = store.capsules.length;
    store.addTimeCapsule(
      title: 'Cap 60 jours',
      message: 'Continue de protéger ta discipline chaque matin.',
      excerpt: 'Protège ta discipline chaque matin.',
      unlockDate: DateTime.now().subtract(const Duration(minutes: 1)),
      pinToWidget: true,
    );
    expect(store.capsules.length, equals(prevCapsules + 1));
    expect(store.pinnedUnlockedCapsule?.title, equals('Cap 60 jours'));
  });

  testWidgets(
      'Lueur renders all 5 tabs cleanly on 375px viewport in light and dark modes',
      (tester) async {
    tester.view.physicalSize = const Size(375 * 2, 760 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = MomentumStore();
    await tester.runAsync(() async {
      await store.initialize();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: store,
        child: const MomentumApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lueur'), findsOneWidget);
    expect(find.text('Flux'), findsOneWidget);
    expect(find.text('Aujourd’hui'), findsOneWidget);
    expect(find.text('Widgets'), findsOneWidget);
    expect(find.text('Défis'), findsOneWidget);
    expect(find.text('Moi'), findsOneWidget);

    await tester.tap(find.text('Aujourd’hui'));
    await tester.pumpAndSettle();
    expect(find.text('Aujourd’hui'), findsWidgets);

    await tester.tap(find.text('Widgets'));
    await tester.pumpAndSettle();
    expect(find.text('Studio Widgets'), findsOneWidget);

    await tester.tap(find.text('Défis'));
    await tester.pumpAndSettle();
    expect(find.text('Défis personnels'), findsOneWidget);

    await tester.tap(find.text('Moi'));
    await tester.pumpAndSettle();
    expect(find.text('Capsules temporelles'), findsOneWidget);

    // Verify Dark Mode renders cleanly without overflow or errors
    store.toggleDarkMode();
    await tester.pumpAndSettle();
    expect(store.isDarkMode, isTrue);
  });
}

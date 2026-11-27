import '../models/momentum_models.dart';
import '../theme/momentum_theme.dart';

class SeedContent {
  static List<QuoteItem> initialQuotes() => const [
        // Mental & Clarté
        QuoteItem(
          id: 'q1',
          text:
              'La clarté ne naît pas d’une attente parfaite, mais du premier pas posé dans le calme.',
          author: 'Sénèque',
          pillar: MotivationPillar.mental,
          moods: [UserMood.calm, UserMood.stressed],
          timeSlot: TimeSlot.morning,
        ),
        QuoteItem(
          id: 'q2',
          text:
              'Ce qui trouble les hommes, ce ne sont pas les choses, mais les jugements qu’ils portent sur elles.',
          author: 'Épictète',
          pillar: MotivationPillar.mental,
          moods: [UserMood.stressed, UserMood.calm],
          timeSlot: TimeSlot.any,
        ),
        QuoteItem(
          id: 'q3',
          text:
              'Prendre soin de son calme aujourd’hui, c’est offrir à demain la force d’avancer.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.mental,
          moods: [UserMood.tired, UserMood.calm],
          timeSlot: TimeSlot.evening,
        ),
        QuoteItem(
          id: 'q4',
          text:
              'Tu as du pouvoir sur ton esprit, non sur les événements extérieurs. Comprends cela, et tu trouveras la force.',
          author: 'Marc Aurèle',
          pillar: MotivationPillar.mental,
          moods: [UserMood.calm, UserMood.stressed],
          timeSlot: TimeSlot.evening,
        ),
        QuoteItem(
          id: 'q5',
          text:
              'Respire lentement. Tu n’as pas besoin de tout résoudre aujourd’hui, seulement ce qui se tient devant toi.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.mental,
          moods: [UserMood.stressed, UserMood.tired],
          timeSlot: TimeSlot.afternoon,
        ),
        QuoteItem(
          id: 'q6',
          text:
              'Entre le stimulus et la réponse, il existe un espace. Dans cet espace réside notre liberté.',
          author: 'Viktor Frankl',
          pillar: MotivationPillar.mental,
          moods: [UserMood.stressed, UserMood.focused],
          timeSlot: TimeSlot.morning,
        ),

        // Sport & Santé
        QuoteItem(
          id: 'q7',
          text:
              'Un corps en mouvement éclaire l’esprit. Même quinze minutes transforment le reste de la journée.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.sport,
          moods: [UserMood.energized, UserMood.determined],
          timeSlot: TimeSlot.morning,
        ),
        QuoteItem(
          id: 'q8',
          text:
              'Nous devons tous souffrir l’une de ces deux douleurs : celle de la discipline ou celle du regret.',
          author: 'Jim Rohn',
          pillar: MotivationPillar.sport,
          moods: [UserMood.determined, UserMood.energized],
          timeSlot: TimeSlot.any,
        ),
        QuoteItem(
          id: 'q9',
          text:
              'Le repos fait partie intégrante de l’effort. Hydrate-toi, dors bien, reviens plus solide.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.sport,
          moods: [UserMood.tired, UserMood.calm],
          timeSlot: TimeSlot.evening,
        ),
        QuoteItem(
          id: 'q10',
          text:
              'Seule la discipline libère. Si tu restes régulier, les limites reculent d’elles-mêmes.',
          author: 'Eliud Kipchoge',
          pillar: MotivationPillar.sport,
          moods: [UserMood.determined, UserMood.energized],
          timeSlot: TimeSlot.morning,
        ),
        QuoteItem(
          id: 'q11',
          text:
              'Les séances accomplies les jours sans envie sont celles qui forgent le plus la confiance.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.sport,
          moods: [UserMood.determined, UserMood.tired],
          timeSlot: TimeSlot.afternoon,
        ),
        QuoteItem(
          id: 'q12',
          text:
              'La régularité physique bâtit une endurance silencieuse que rien ne peut improviser.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.sport,
          moods: [UserMood.energized, UserMood.focused],
          timeSlot: TimeSlot.any,
        ),

        // Productivité & Focus
        QuoteItem(
          id: 'q13',
          text:
              'Une heure d’attention profonde accomplit davantage qu’une journée dispersée en notifications.',
          author: 'Cal Newport',
          pillar: MotivationPillar.productivity,
          moods: [UserMood.focused, UserMood.determined],
          timeSlot: TimeSlot.afternoon,
        ),
        QuoteItem(
          id: 'q14',
          text:
              'Choisis une seule chose essentielle avant midi et protège-la comme un rendez-vous précieux.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.productivity,
          moods: [UserMood.focused, UserMood.determined],
          timeSlot: TimeSlot.morning,
        ),
        QuoteItem(
          id: 'q15',
          text:
              'Nous sommes ce que nous répétons chaque jour. L’excellence n’est pas un acte, mais une habitude.',
          author: 'Aristote',
          pillar: MotivationPillar.productivity,
          moods: [UserMood.focused, UserMood.calm],
          timeSlot: TimeSlot.any,
        ),
        QuoteItem(
          id: 'q16',
          text:
              'Achève ce qui compte avant d’ouvrir ce qui distrait. L’élan se nourrit de ce que l’on termine.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.productivity,
          moods: [UserMood.focused, UserMood.energized],
          timeSlot: TimeSlot.afternoon,
        ),
        QuoteItem(
          id: 'q17',
          text:
              'Vingt pages par soir, c’est une bibliothèque entière assimilée sans jamais se presser.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.productivity,
          moods: [UserMood.calm, UserMood.focused],
          timeSlot: TimeSlot.evening,
        ),
        QuoteItem(
          id: 'q18',
          text:
              'La simplicité est la sophistication suprême. Retire le bruit, garde l’essentiel.',
          author: 'Léonard de Vinci',
          pillar: MotivationPillar.productivity,
          moods: [UserMood.stressed, UserMood.focused],
          timeSlot: TimeSlot.afternoon,
        ),

        // Habitudes & Discipline
        QuoteItem(
          id: 'q19',
          text:
              'Nous ne nous élevons pas au niveau de nos objectifs, nous retombons au niveau de nos systèmes.',
          author: 'James Clear',
          pillar: MotivationPillar.habits,
          moods: [UserMood.determined, UserMood.focused],
          timeSlot: TimeSlot.morning,
        ),
        QuoteItem(
          id: 'q20',
          text:
              'Ne manque jamais deux jours de suite. Une reprise simple vaut mieux qu’une perfection fragile.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.habits,
          moods: [UserMood.tired, UserMood.determined],
          timeSlot: TimeSlot.any,
        ),
        QuoteItem(
          id: 'q21',
          text:
              'Les petits gestes tenus chaque matin finissent, au bout d’une saison, par dessiner une vie nouvelle.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.habits,
          moods: [UserMood.energized, UserMood.determined],
          timeSlot: TimeSlot.morning,
        ),
        QuoteItem(
          id: 'q22',
          text:
              'Dire non à une impulsion passagère, c’est dire oui à la liberté de demain.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.habits,
          moods: [UserMood.determined, UserMood.stressed],
          timeSlot: TimeSlot.evening,
        ),
        QuoteItem(
          id: 'q23',
          text:
              'La constance est la forme la plus sincère de respect envers tes propres promesses.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.habits,
          moods: [UserMood.determined, UserMood.focused],
          timeSlot: TimeSlot.any,
        ),
        QuoteItem(
          id: 'q24',
          text:
              'Prépare ta soirée pour alléger ton matin : la bonne habitude s’installe quand la friction disparaît.',
          author: 'Carnet Lueur',
          pillar: MotivationPillar.habits,
          moods: [UserMood.calm, UserMood.tired],
          timeSlot: TimeSlot.evening,
        ),
      ];

  static List<HabitItem> initialHabits() {
    final now = DateTime.now();
    return [
      HabitItem(
        id: 'h1',
        title: 'Boire 500 ml d’eau au réveil',
        pillar: MotivationPillar.sport,
        routineSlot: TimeSlot.morning,
        streak: 12,
        bestStreak: 19,
        completedToday: true,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      HabitItem(
        id: 'h2',
        title: 'Lire 20 pages sans téléphone',
        pillar: MotivationPillar.productivity,
        routineSlot: TimeSlot.evening,
        streak: 8,
        bestStreak: 14,
        completedToday: false,
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      HabitItem(
        id: 'h3',
        title: '10 minutes de respiration calme',
        pillar: MotivationPillar.mental,
        routineSlot: TimeSlot.morning,
        streak: 6,
        bestStreak: 11,
        completedToday: false,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      HabitItem(
        id: 'h4',
        title: 'Sans réseaux sociaux avant 10h',
        pillar: MotivationPillar.habits,
        routineSlot: TimeSlot.morning,
        streak: 14,
        bestStreak: 14,
        completedToday: true,
        isAbstinence: true,
        createdAt: now.subtract(const Duration(days: 14)),
      ),
      HabitItem(
        id: 'h5',
        title: 'Écrire une gratitude le soir',
        pillar: MotivationPillar.mental,
        routineSlot: TimeSlot.evening,
        streak: 5,
        bestStreak: 9,
        completedToday: false,
        createdAt: now.subtract(const Duration(days: 9)),
      ),
    ];
  }

  static List<ProgressGoal> initialGoals() => const [
        ProgressGoal(
          id: 'g1',
          title: 'Hydratation',
          unit: 'L',
          currentValue: 1.5,
          targetValue: 2.5,
          stepIncrement: 0.25,
          pillar: MotivationPillar.sport,
        ),
        ProgressGoal(
          id: 'g2',
          title: 'Lecture quotidienne',
          unit: 'pages',
          currentValue: 12,
          targetValue: 20,
          stepIncrement: 5,
          pillar: MotivationPillar.productivity,
        ),
        ProgressGoal(
          id: 'g3',
          title: 'Pompes du matin',
          unit: 'rép.',
          currentValue: 30,
          targetValue: 50,
          stepIncrement: 10,
          pillar: MotivationPillar.sport,
        ),
        ProgressGoal(
          id: 'g4',
          title: 'Sessions de travail profond',
          unit: 'blocs',
          currentValue: 2,
          targetValue: 4,
          stepIncrement: 1,
          pillar: MotivationPillar.productivity,
        ),
      ];

  static List<CountdownItem> initialCountdowns() {
    final now = DateTime.now();
    return [
      CountdownItem(
        id: 'c1',
        title: 'Semi-marathon d’automne',
        targetDate: now.add(const Duration(days: 42)),
        isElapsedMode: false,
        pillar: MotivationPillar.sport,
      ),
      CountdownItem(
        id: 'c2',
        title: 'Sans sucre ajouté',
        targetDate: now.subtract(const Duration(days: 14)),
        isElapsedMode: true,
        pillar: MotivationPillar.habits,
      ),
      CountdownItem(
        id: 'c3',
        title: 'Lancement du projet personnel',
        targetDate: now.add(const Duration(days: 18)),
        isElapsedMode: false,
        pillar: MotivationPillar.productivity,
      ),
    ];
  }

  static List<FocusTask> initialFocusTasks() => const [
        FocusTask(
          id: 't1',
          title: 'Boucler la tâche prioritaire du matin',
          completed: true,
        ),
        FocusTask(
          id: 't2',
          title: 'Deux blocs Pomodoro sans téléphone',
          completed: false,
        ),
        FocusTask(
          id: 't3',
          title: 'Préparer les trois priorités de demain',
          completed: false,
        ),
      ];

  static List<ChallengeItem> initialChallenges() => const [
        ChallengeItem(
          id: 'ch1',
          title: '30 jours de clarté mentale',
          description:
              'Cinq minutes de respiration calme et une ligne de gratitude chaque soir.',
          pillar: MotivationPillar.mental,
          durationDays: 30,
          completedDays: 9,
          badgeTitle: 'Esprit clair',
          joined: true,
        ),
        ChallengeItem(
          id: 'ch2',
          title: '21 jours de réveil actif',
          description:
              'Une série de pompes ou d’étirements avant le petit-déjeuner.',
          pillar: MotivationPillar.sport,
          durationDays: 21,
          completedDays: 6,
          badgeTitle: 'Élan matinal',
          joined: true,
        ),
        ChallengeItem(
          id: 'ch3',
          title: '14 jours de travail profond',
          description:
              'Deux sessions de 25 minutes sans aucune notification.',
          pillar: MotivationPillar.productivity,
          durationDays: 14,
          completedDays: 0,
          badgeTitle: 'Attention pleine',
          joined: false,
        ),
        ChallengeItem(
          id: 'ch4',
          title: '7 jours de constance',
          description:
              'Tenir toutes ses routines du matin et du soir une semaine entière.',
          pillar: MotivationPillar.habits,
          durationDays: 7,
          completedDays: 7,
          badgeTitle: 'Semaine tenue',
          joined: true,
        ),
      ];

  static List<SocialChallenge> initialSocialChallenges() => const [
        SocialChallenge(
          id: 'sc1',
          title: 'Marche de la semaine',
          unit: 'pas',
          targetScore: 50000,
          stepBoost: 1000,
          participants: [
            SocialParticipant(
              id: 'p1',
              name: 'Vous',
              score: 34200,
              isCurrentUser: true,
              encouragements: 4,
            ),
            SocialParticipant(
              id: 'p2',
              name: 'Amina',
              score: 38900,
              encouragements: 6,
            ),
            SocialParticipant(
              id: 'p3',
              name: 'Lucas',
              score: 31400,
              encouragements: 3,
            ),
            SocialParticipant(
              id: 'p4',
              name: 'Koffi',
              score: 27800,
              encouragements: 2,
            ),
          ],
        ),
        SocialChallenge(
          id: 'sc2',
          title: 'Cercle lecture · 300 pages',
          unit: 'pages',
          targetScore: 300,
          stepBoost: 15,
          participants: [
            SocialParticipant(
              id: 'p5',
              name: 'Vous',
              score: 165,
              isCurrentUser: true,
              encouragements: 2,
            ),
            SocialParticipant(
              id: 'p6',
              name: 'Sarah',
              score: 190,
              encouragements: 5,
            ),
            SocialParticipant(
              id: 'p7',
              name: 'Yanis',
              score: 140,
              encouragements: 1,
            ),
          ],
        ),
      ];

  static List<TimeCapsule> initialCapsules() {
    final now = DateTime.now();
    return [
      TimeCapsule(
        id: 'cap1',
        title: 'Pourquoi j’ai commencé',
        message:
            'Souviens-toi de cet élan aujourd’hui. Tu as choisi la constance tranquille plutôt que les excuses. Regarde déjà le chemin parcouru et poursuis sans bruit.',
        excerpt: 'Tu as choisi la constance tranquille plutôt que les excuses.',
        createdAt: now.subtract(const Duration(days: 10)),
        unlockDate: now.subtract(const Duration(days: 1)),
        pinExcerptToWidget: true,
      ),
      TimeCapsule(
        id: 'cap2',
        title: 'Lettre pour dans 90 jours',
        message:
            'Dans trois mois, je veux relire ces lignes avec fierté : un corps plus endurant, un esprit plus clair et un projet mené à terme.',
        excerpt:
            'Dans trois mois, la régularité aura silencieusement tout changé.',
        createdAt: now,
        unlockDate: now.add(const Duration(days: 90)),
        pinExcerptToWidget: false,
      ),
    ];
  }
}

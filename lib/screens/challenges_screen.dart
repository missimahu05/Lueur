import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../state/momentum_store.dart';
import '../theme/momentum_theme.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MomentumStore>();
    final tokens = context.lueur;
    final unlockedCount = store.challenges.where((c) => c.isCompleted).length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROGRESSION',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Défis',
                            style: MomentumTheme.displayTitle(context),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _showCreateChallengeSheet(context, store),
                      icon: const Icon(Icons.add_rounded, size: 19),
                      label: const Text('Nouveau'),
                    ),
                  ],
                ),
              ),
            ),

            // Horizontal circular medallions strip (zero rectangular badge boxes)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Repères débloqués',
                              style: MomentumTheme.sectionTitle(context),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$unlockedCount / ${store.challenges.length}',
                            style: MomentumTheme.monoStat(
                              context,
                              size: 13,
                              color: tokens.accent,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        scrollDirection: Axis.horizontal,
                        itemCount: store.challenges.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 16),
                        itemBuilder: (ctx, i) {
                          final c = store.challenges[i];
                          final unlocked = c.isCompleted;
                          return SizedBox(
                            width: 78,
                            child: Column(
                              children: [
                                Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: unlocked
                                        ? tokens.ink
                                        : tokens.surface,
                                    border: Border.all(
                                      color: unlocked
                                          ? tokens.ink
                                          : tokens.hairline,
                                      width: 1,
                                    ),
                                  ),
                                  child: Icon(
                                    unlocked
                                        ? Icons.verified_outlined
                                        : c.pillar.icon,
                                    size: 22,
                                    color: unlocked
                                        ? tokens.canvas
                                        : tokens.inkSubtle,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  c.badgeTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: unlocked
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: unlocked
                                        ? tokens.ink
                                        : tokens.inkSubtle,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'Défis personnels',
                    style: MomentumTheme.sectionTitle(context),
                  ),
                  const SizedBox(height: 12),
                  ...store.challenges.map(
                    (challenge) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: tokens.hairline, width: 0.75),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        challenge.pillar.shortLabel
                                            .toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 1.1,
                                          color: tokens.inkSubtle,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        challenge.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${challenge.completedDays}/${challenge.durationDays}j',
                                  style: MomentumTheme.monoStat(
                                    context,
                                    size: 14,
                                    color: challenge.isCompleted
                                        ? MomentumTheme.sage
                                        : tokens.accent,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              challenge.description,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: tokens.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: challenge.progress,
                                minHeight: 4,
                                color: challenge.isCompleted
                                    ? MomentumTheme.sage
                                    : tokens.accent,
                                backgroundColor: tokens.surfaceMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (challenge.isCompleted)
                              Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: MomentumTheme.sage,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'Défi accompli · ${challenge.badgeTitle}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: MomentumTheme.sage,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        HapticFeedback.lightImpact();
                                        store.logChallengeDay(challenge.id);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Jour validé pour « ${challenge.title} ».',
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 42),
                                      ),
                                      child: const Text('Valider aujourd’hui'),
                                    ),
                                  ),
                                  if (!challenge.joined) ...[
                                    const SizedBox(width: 10),
                                    OutlinedButton(
                                      onPressed: () => store
                                          .toggleJoinChallenge(challenge.id),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 42),
                                      ),
                                      child: const Text('Rejoindre'),
                                    ),
                                  ],
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'Défis de groupe',
                    style: MomentumTheme.sectionTitle(context),
                  ),
                  const SizedBox(height: 12),
                  ...store.socialChallenges.map(
                    (social) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: tokens.hairline, width: 0.75),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    social.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Rang #${social.currentUserRank}',
                                  style: MomentumTheme.monoStat(
                                    context,
                                    size: 13,
                                    color: tokens.accent,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...social.rankedParticipants
                                .asMap()
                                .entries
                                .map((entry) {
                              final rank = entry.key + 1;
                              final p = entry.value;
                              final ratio = (p.score / social.targetScore)
                                  .clamp(0.0, 1.0);
                              final initial = p.name.isNotEmpty
                                  ? p.name[0].toUpperCase()
                                  : '?';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          child: Text(
                                            '$rank',
                                            style: MomentumTheme.monoStat(
                                              context,
                                              size: 12.5,
                                              color: p.isCurrentUser
                                                  ? tokens.accent
                                                  : tokens.inkSubtle,
                                              weight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          width: 28,
                                          height: 28,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: p.isCurrentUser
                                                ? tokens.ink
                                                : tokens.surfaceMuted,
                                          ),
                                          child: Text(
                                            initial,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: p.isCurrentUser
                                                  ? tokens.canvas
                                                  : tokens.ink,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            p.name,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: p.isCurrentUser
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${p.score} ${social.unit}',
                                          style: MomentumTheme.monoStat(
                                            context,
                                            size: 12.5,
                                            color: tokens.inkMuted,
                                          ),
                                        ),
                                        if (!p.isCurrentUser) ...[
                                          const SizedBox(width: 8),
                                          InkWell(
                                            onTap: () {
                                              HapticFeedback.selectionClick();
                                              store.sendEncouragement(
                                                social.id,
                                                p.id,
                                              );
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Encouragement envoyé à ${p.name}.',
                                                  ),
                                                  duration: const Duration(
                                                    seconds: 1,
                                                  ),
                                                ),
                                              );
                                            },
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.thumb_up_alt_outlined,
                                                    size: 14,
                                                    color: tokens.inkMuted,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '${p.encouragements}',
                                                    style:
                                                        MomentumTheme.monoStat(
                                                      context,
                                                      size: 11.5,
                                                      color: tokens.inkMuted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 3.5,
                                        color: p.isCurrentUser
                                            ? tokens.accent
                                            : tokens.inkSubtle
                                                .withValues(alpha: 0.45),
                                        backgroundColor: tokens.surfaceMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  store.boostSocialChallenge(social.id);
                                },
                                child: Text(
                                  'Ajouter +${social.stepBoost} ${social.unit}',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateChallengeSheet(BuildContext context, MomentumStore store) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final daysCtrl = TextEditingController(text: '21');
    final badgeCtrl = TextEditingController();
    MotivationPillar pillar = MotivationPillar.habits;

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
                      'Nouveau défi personnel',
                      style: MomentumTheme.sectionTitle(ctx, size: 22),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Ex. 30 jours sans sucre ajouté',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Règle quotidienne…',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: daysCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Durée (jours)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: badgeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Nom du repère',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MotivationPillar.values.map((p) {
                        final selected = pillar == p;
                        return Material(
                          color: selected ? tokens.ink : tokens.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            onTap: () => setModalState(() => pillar = p),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              child: Text(
                                p.shortLabel,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected ? tokens.canvas : tokens.ink,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty) return;
                          store.addCustomChallenge(
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            pillar: pillar,
                            durationDays: int.tryParse(daysCtrl.text) ?? 21,
                            badgeTitle: badgeCtrl.text,
                          );
                          Navigator.pop(ctx);
                        },
                        child: const Text('Lancer le défi'),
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
}

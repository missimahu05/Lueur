import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../state/momentum_store.dart';
import '../theme/momentum_theme.dart';

class CapsulesSettingsScreen extends StatelessWidget {
  const CapsulesSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MomentumStore>();
    final tokens = context.lueur;
    final dateFmt = DateFormat('d MMMM yyyy', 'fr_FR');

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/logo/lueur_icon_1024.png',
                        width: 42,
                        height: 42,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MON ESPACE',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            store.userName == 'Vous'
                                ? 'Capsules & Profil'
                                : store.userName,
                            style: MomentumTheme.displayTitle(context, size: 26),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: store.isDarkMode ? 'Mode clair' : 'Mode sombre',
                      icon: Icon(
                        store.isDarkMode
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: tokens.ink,
                        size: 22,
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        store.toggleDarkMode();
                      },
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Time Capsules editorial header
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Capsules temporelles',
                          style: MomentumTheme.sectionTitle(context),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showCreateCapsuleSheet(context, store),
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Écrire'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Des lettres adressées à votre futur vous. Une fois ouvertes, leurs extraits peuvent apparaître le soir sur votre écran d’accueil.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: tokens.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Letter-style capsules
                  ...store.capsules.map(
                    (capsule) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: tokens.hairline, width: 0.75),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  capsule.isUnlocked
                                      ? Icons.drafts_outlined
                                      : Icons.mail_lock_outlined,
                                  size: 18,
                                  color: capsule.isUnlocked
                                      ? MomentumTheme.sage
                                      : tokens.accent,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    capsule.title,
                                    style: MomentumTheme.sectionTitle(
                                      context,
                                      size: 17,
                                    ),
                                  ),
                                ),
                                Text(
                                  capsule.isUnlocked
                                      ? 'Ouverte'
                                      : 'J-${capsule.daysUntilUnlock}',
                                  style: MomentumTheme.monoStat(
                                    context,
                                    size: 12,
                                    color: capsule.isUnlocked
                                        ? MomentumTheme.sage
                                        : tokens.accent,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (capsule.isUnlocked) ...[
                              Text(
                                capsule.message,
                                style: TextStyle(
                                  fontFamily: MomentumTheme.fontSerif,
                                  fontSize: 14.5,
                                  height: 1.55,
                                  color: tokens.ink,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  10,
                                  14,
                                  10,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: tokens.accent,
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  '« ${capsule.excerpt} »',
                                  style: TextStyle(
                                    fontFamily: MomentumTheme.fontSerif,
                                    fontStyle: FontStyle.italic,
                                    fontSize: 13.5,
                                    color: tokens.inkMuted,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  store.toggleCapsulePin(capsule.id);
                                },
                                icon: Icon(
                                  capsule.pinExcerptToWidget
                                      ? Icons.push_pin_rounded
                                      : Icons.push_pin_outlined,
                                  size: 16,
                                  color: capsule.pinExcerptToWidget
                                      ? tokens.accent
                                      : tokens.ink,
                                ),
                                label: Text(
                                  capsule.pinExcerptToWidget
                                      ? 'Épinglée sur le widget'
                                      : 'Épingler sur le widget',
                                ),
                              ),
                            ] else
                              Text(
                                'Scellée jusqu’au ${dateFmt.format(capsule.unlockDate)}. Revenez à cette date pour l’ouvrir.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.45,
                                  color: tokens.inkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Text(
                    'Préférences',
                    style: MomentumTheme.sectionTitle(context),
                  ),
                  const SizedBox(height: 12),

                  // Unified grouped settings surface
                  Material(
                    color: tokens.surface,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: tokens.hairline, width: 0.75),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          leading: Icon(
                            Icons.person_outline_rounded,
                            color: tokens.inkMuted,
                            size: 21,
                          ),
                          title: const Text(
                            'Prénom ou signature',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            store.userName,
                            style: TextStyle(
                              fontSize: 13,
                              color: tokens.inkMuted,
                            ),
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: tokens.inkSubtle,
                          ),
                          onTap: () => _showEditNameSheet(context, store),
                        ),
                        Divider(height: 1, indent: 56, color: tokens.hairline),
                        SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          secondary: Icon(
                            Icons.dark_mode_outlined,
                            color: tokens.inkMuted,
                            size: 21,
                          ),
                          title: const Text(
                            'Apparence sombre',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          value: store.isDarkMode,
                          onChanged: (_) {
                            HapticFeedback.selectionClick();
                            store.toggleDarkMode();
                          },
                        ),
                        Divider(height: 1, indent: 56, color: tokens.hairline),
                        SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          secondary: Icon(
                            Icons.notifications_none_rounded,
                            color: tokens.inkMuted,
                            size: 21,
                          ),
                          title: const Text(
                            'Rappel matinal',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            'Chaque jour à ${store.reminderHour.toString().padLeft(2, '0')}h00',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: tokens.inkMuted,
                            ),
                          ),
                          value: store.dailyRemindersEnabled,
                          onChanged: (v) => store.setDailyReminders(enabled: v),
                        ),
                        Divider(height: 1, indent: 56, color: tokens.hairline),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          leading: Icon(
                            Icons.sync_rounded,
                            color: tokens.inkMuted,
                            size: 21,
                          ),
                          title: const Text(
                            'Widgets d’écran d’accueil',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            'Synchronisation locale instantanée',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: tokens.inkMuted,
                            ),
                          ),
                          trailing: TextButton(
                            onPressed: () async {
                              HapticFeedback.selectionClick();
                              await store.forceSyncWidgets();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Widgets synchronisés.'),
                                  ),
                                );
                              }
                            },
                            child: const Text('Actualiser'),
                          ),
                        ),
                      ],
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

  void _showCreateCapsuleSheet(BuildContext context, MomentumStore store) {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    final excerptCtrl = TextEditingController();
    int unlockDays = 30;
    bool pin = true;

    const durations = [
      (days: 0, label: 'Aujourd’hui'),
      (days: 7, label: '7 jours'),
      (days: 30, label: '30 jours'),
      (days: 90, label: '3 mois'),
      (days: 365, label: '1 an'),
    ];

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
                      'Nouvelle capsule',
                      style: MomentumTheme.sectionTitle(ctx, size: 22),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Titre · Ex. Dans trois mois…',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: msgCtrl,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Écrivez votre lettre à votre futur vous…',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: excerptCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Extrait court pour le widget (facultatif)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'OUVERTURE',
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
                      children: durations.map((d) {
                        final selected = unlockDays == d.days;
                        return Material(
                          color: selected ? tokens.ink : tokens.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            onTap: () =>
                                setModalState(() => unlockDays = d.days),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              child: Text(
                                d.label,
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
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Épingler l’extrait sur le widget',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: pin,
                      onChanged: (v) => setModalState(() => pin = v),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty ||
                              msgCtrl.text.trim().isEmpty) {
                            return;
                          }
                          store.addTimeCapsule(
                            title: titleCtrl.text,
                            message: msgCtrl.text,
                            excerpt: excerptCtrl.text,
                            unlockDate:
                                DateTime.now().add(Duration(days: unlockDays)),
                            pinToWidget: pin,
                          );
                          Navigator.pop(ctx);
                        },
                        child: const Text('Sceller la capsule'),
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

  void _showEditNameSheet(BuildContext context, MomentumStore store) {
    final ctrl = TextEditingController(
      text: store.userName == 'Vous' ? '' : store.userName,
    );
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
                'Votre prénom',
                style: MomentumTheme.sectionTitle(ctx, size: 22),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Ex. Jolidon'),
                onSubmitted: (_) {
                  store.updateUserName(ctrl.text);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    store.updateUserName(ctrl.text);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Enregistrer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

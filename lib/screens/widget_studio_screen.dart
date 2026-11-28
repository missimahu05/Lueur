import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../models/momentum_models.dart';
import '../state/momentum_store.dart';
import '../theme/momentum_theme.dart';

class WidgetStudioScreen extends StatefulWidget {
  const WidgetStudioScreen({super.key});

  @override
  State<WidgetStudioScreen> createState() => _WidgetStudioScreenState();
}

class _WidgetStudioScreenState extends State<WidgetStudioScreen> {
  HomeWidgetType _selectedType = HomeWidgetType.quote;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickWhyPhoto(MomentumStore store) async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (picked == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final target = File('${dir.path}/lueur_why_photo.jpg');
      await File(picked.path).copy(target.path);
      store.updateWidgetStyle(
        store.widgetStyle.copyWith(photoPath: target.path),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo enregistrée et envoyée au widget.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d’importer la photo : $e')),
        );
      }
    }
  }

  Future<void> _pinSelectedWidget(MomentumStore store) async {
    HapticFeedback.lightImpact();
    final pinned = await store.pinWidgetToHomeScreen(_selectedType);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pinned
              ? 'Demande d’ajout envoyée pour « ${_selectedType.title} ».'
              : 'Appui long sur l’écran d’accueil › Widgets › Lueur pour placer « ${_selectedType.title} ».',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MomentumStore>();
    final style = store.widgetStyle;
    final palette = MomentumTheme.paletteById(style.paletteId);
    final tokens = context.lueur;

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
                            'ÉCRAN D’ACCUEIL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                              color: tokens.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Studio Widgets',
                            style: MomentumTheme.displayTitle(context),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Actualiser les widgets',
                      icon: Icon(Icons.sync_rounded, color: tokens.ink, size: 22),
                      onPressed: () async {
                        HapticFeedback.selectionClick();
                        await store.forceSyncWidgets();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Widgets actualisés.'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Clean horizontal widget type selector pills (no bulky boxes)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 18),
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    scrollDirection: Axis.horizontal,
                    itemCount: HomeWidgetType.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) {
                      final type = HomeWidgetType.values[i];
                      final active = type == _selectedType;
                      return Material(
                        color: active ? tokens.ink : tokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(22),
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedType = type);
                          },
                          borderRadius: BorderRadius.circular(22),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  type.icon,
                                  size: 16,
                                  color: active ? tokens.canvas : tokens.inkMuted,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  type.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: active ? tokens.canvas : tokens.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Realistic minimalist phone wallpaper stage
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFDCD3C5),
                          Color(0xFFCBBBA5),
                          Color(0xFF9F8F7D),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        // Minimal phone clock header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '09:41',
                              style: MomentumTheme.monoStat(
                                context,
                                size: 12,
                                color: const Color(0xFF2B251F)
                                    .withValues(alpha: 0.72),
                                weight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'APERÇU INTERACTIF',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: const Color(0xFF2B251F)
                                    .withValues(alpha: 0.58),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _LiveWidgetPreview(
                          type: _selectedType,
                          store: store,
                          palette: palette,
                          style: style,
                        ),
                        const SizedBox(height: 18),
                        // Subtle home screen app icon row silhouette for scale context
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            4,
                            (_) => Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Text(
                    _selectedType.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: tokens.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _pinSelectedWidget(store),
                      icon: const Icon(
                        Icons.add_to_home_screen_rounded,
                        size: 19,
                      ),
                      label: Text('Épingler « ${_selectedType.title} »'),
                    ),
                  ),

                  // Photo & Mantra controls when Photo widget is selected
                  if (_selectedType == HomeWidgetType.photoWhy) ...[
                    const SizedBox(height: 26),
                    Text(
                      'Image & mantra',
                      style: MomentumTheme.sectionTitle(context),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: tokens.hairline, width: 0.75),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _pickWhyPhoto(store),
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    style.photoPath == null
                                        ? 'Choisir une photo'
                                        : 'Changer la photo',
                                  ),
                                ),
                              ),
                              if (style.photoPath != null) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  tooltip: 'Retirer la photo',
                                  icon: const Icon(Icons.delete_outline_rounded),
                                  onPressed: () => store.updateWidgetStyle(
                                    style.copyWith(clearPhoto: true),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            initialValue: style.photoMantra,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              hintText: 'Votre phrase personnelle…',
                            ),
                            onChanged: (val) => store.updateWidgetStyle(
                              style.copyWith(photoMantra: val),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _SliderRow(
                            label: 'Voile sombre',
                            valueLabel:
                                '${(style.photoScrimOpacity * 100).round()} %',
                            value: style.photoScrimOpacity,
                            min: 0.25,
                            max: 0.85,
                            onChanged: (v) => store.updateWidgetStyle(
                              style.copyWith(photoScrimOpacity: v),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Horizontal circular palette medallions (no grid of tiny boxes)
                  const SizedBox(height: 28),
                  Text(
                    'Atmosphère',
                    style: MomentumTheme.sectionTitle(context),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 92,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: MomentumTheme.widgetPalettes.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (ctx, i) {
                        final p = MomentumTheme.widgetPalettes[i];
                        final selected = p.id == style.paletteId;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            store.updateWidgetStyle(
                              style.copyWith(paletteId: p.id),
                            );
                          },
                          child: SizedBox(
                            width: 70,
                            child: Column(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 54,
                                  height: 54,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? tokens.accent
                                          : tokens.hairline,
                                      width: selected ? 2.2 : 1,
                                    ),
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: p.background,
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: p.accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  p.name.split(' ').first,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color:
                                        selected ? tokens.ink : tokens.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Typography specimen picker
                  const SizedBox(height: 22),
                  Text(
                    'Typographie',
                    style: MomentumTheme.sectionTitle(context),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _FontSpecimenTile(
                        title: 'Éditorial',
                        fontFamily: MomentumTheme.fontSerif,
                        selected: style.fontStyle == 'serif',
                        onTap: () {
                          HapticFeedback.selectionClick();
                          store.updateWidgetStyle(
                            style.copyWith(fontStyle: 'serif'),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _FontSpecimenTile(
                        title: 'Moderne',
                        fontFamily: MomentumTheme.fontSans,
                        selected: style.fontStyle == 'sans',
                        onTap: () {
                          HapticFeedback.selectionClick();
                          store.updateWidgetStyle(
                            style.copyWith(fontStyle: 'sans'),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _FontSpecimenTile(
                        title: 'Mono',
                        fontFamily: MomentumTheme.fontMono,
                        selected: style.fontStyle == 'mono',
                        onTap: () {
                          HapticFeedback.selectionClick();
                          store.updateWidgetStyle(
                            style.copyWith(fontStyle: 'mono'),
                          );
                        },
                      ),
                    ],
                  ),

                  // Unified settings card for opacity, corner radius & smart switches
                  const SizedBox(height: 24),
                  Material(
                    color: tokens.surface,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: tokens.hairline, width: 0.75),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                      child: Column(
                      children: [
                        _SliderRow(
                          label: 'Opacité',
                          valueLabel: '${(style.opacity * 100).round()} %',
                          value: style.opacity,
                          min: 0.55,
                          max: 1.0,
                          onChanged: (v) => store.updateWidgetStyle(
                            style.copyWith(opacity: v),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _SliderRow(
                          label: 'Arrondi',
                          valueLabel: '${style.cornerRadius.round()} px',
                          value: style.cornerRadius,
                          min: 10,
                          max: 28,
                          onChanged: (v) => store.updateWidgetStyle(
                            style.copyWith(cornerRadius: v),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Divider(color: tokens.hairline),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Adaptation selon l’heure',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            'Matin : routine · Après-midi : focus · Soir : capsule',
                            style: TextStyle(
                              fontSize: 12,
                              color: tokens.inkMuted,
                            ),
                          ),
                          value: style.smartContextualEnabled,
                          onChanged: (v) => store.updateWidgetStyle(
                            style.copyWith(smartContextualEnabled: v),
                          ),
                        ),
                        Divider(color: tokens.hairline),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Afficher l’auteur',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          value: style.showAuthor,
                          onChanged: (v) => store.updateWidgetStyle(
                            style.copyWith(showAuthor: v),
                          ),
                        ),
                      ],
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
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    return Row(
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 46,
          child: Text(
            valueLabel,
            textAlign: TextAlign.end,
            style: MomentumTheme.monoStat(
              context,
              size: 12,
              color: tokens.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _FontSpecimenTile extends StatelessWidget {
  final String title;
  final String fontFamily;
  final bool selected;
  final VoidCallback onTap;

  const _FontSpecimenTile({
    required this.title,
    required this.fontFamily,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.lueur;
    return Expanded(
      child: Material(
        color: selected ? tokens.ink : tokens.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? tokens.ink : tokens.hairline,
                width: 0.75,
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Aa',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: selected ? tokens.canvas : tokens.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: selected
                        ? tokens.canvas.withValues(alpha: 0.78)
                        : tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveWidgetPreview extends StatelessWidget {
  final HomeWidgetType type;
  final MomentumStore store;
  final WidgetPalette palette;
  final WidgetStyleConfig style;

  const _LiveWidgetPreview({
    required this.type,
    required this.store,
    required this.palette,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final fontFamily = MomentumTheme.fontFamilyFor(style.fontStyle);
    final bgColor = palette.background.withValues(alpha: style.opacity);

    if (type == HomeWidgetType.photoWhy) {
      final hasPhoto =
          style.photoPath != null && File(style.photoPath!).existsSync();
      return ClipRRect(
        borderRadius: BorderRadius.circular(style.cornerRadius),
        child: SizedBox(
          height: 174,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasPhoto)
                Image.file(File(style.photoPath!), fit: BoxFit.cover)
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [palette.background, palette.surface],
                    ),
                  ),
                ),
              Container(
                color: Colors.black.withValues(alpha: style.photoScrimOpacity),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MON POURQUOI',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      style.photoMantra,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(style.cornerRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: _buildBody(fontFamily),
    );
  }

  Widget _buildBody(String fontFamily) {
    switch (type) {
      case HomeWidgetType.quote:
        final quote = store.activeQuote;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    (style.smartContextualEnabled
                            ? store.smartContextualHeadline
                            : quote.pillar.shortLabel)
                        .toUpperCase(),
                    style: TextStyle(
                      color: palette.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    store.toggleFavoriteQuote(quote.id);
                  },
                  child: Icon(
                    quote.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '« ${quote.text} »',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: fontFamily,
                color: palette.textPrimary,
                fontSize: 15.5,
                fontWeight: FontWeight.w500,
                height: 1.42,
              ),
            ),
            if (style.showAuthor) ...[
              const SizedBox(height: 10),
              Text(
                '— ${quote.author}',
                style: TextStyle(
                  fontFamily: MomentumTheme.fontSerif,
                  fontStyle: FontStyle.italic,
                  color: palette.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        );

      case HomeWidgetType.habits:
        final top3 = store.habits.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'HABITUDES',
                    style: TextStyle(
                      color: palette.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                Text(
                  '${store.completedHabitsToday}/${store.habits.length}',
                  style: TextStyle(
                    fontFamily: MomentumTheme.fontMono,
                    color: palette.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...top3.map(
              (h) => InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  store.toggleHabit(h.id);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(
                        h.completedToday
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: h.completedToday
                            ? palette.accent
                            : palette.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          h.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            color: h.completedToday
                                ? palette.textSecondary
                                : palette.textPrimary,
                            fontSize: 13.5,
                            decoration: h.completedToday
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      Text(
                        '${h.streak}j',
                        style: TextStyle(
                          fontFamily: MomentumTheme.fontMono,
                          color: palette.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );

      case HomeWidgetType.progress:
        final goal = store.activeGoal;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: palette.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${goal.percent} %',
                  style: TextStyle(
                    fontFamily: MomentumTheme.fontMono,
                    color: palette.accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 5,
                color: palette.accent,
                backgroundColor: palette.surface,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${goal.formattedCurrent} / ${goal.formattedTarget} ${goal.unit}',
                  style: TextStyle(
                    fontFamily: MomentumTheme.fontMono,
                    color: palette.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    store.incrementGoal(goal.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '+${goal.formattedStep}',
                      style: TextStyle(
                        fontFamily: MomentumTheme.fontMono,
                        color: palette.background,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

      case HomeWidgetType.countdownFocus:
        final cd = store.countdowns.first;
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FOCUS',
                    style: TextStyle(
                      color: palette.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    store.formattedPomodoro,
                    style: TextStyle(
                      fontFamily: MomentumTheme.fontMono,
                      color: palette.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${cd.badgeText} · ${cd.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                store.togglePomodoro();
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  store.pomodoroRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: palette.background,
                  size: 22,
                ),
              ),
            ),
          ],
        );

      case HomeWidgetType.social:
        final sc = store.socialChallenges.first;
        final top3 = sc.rankedParticipants.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    sc.title,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      color: palette.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  'Rang #${sc.currentUserRank}',
                  style: TextStyle(
                    fontFamily: MomentumTheme.fontMono,
                    color: palette.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...top3.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            '#${e.key + 1}',
                            style: TextStyle(
                              fontFamily: MomentumTheme.fontMono,
                              color: palette.accent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            e.value.name,
                            style: TextStyle(
                              color: palette.textPrimary,
                              fontSize: 13,
                              fontWeight: e.value.isCurrentUser
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '${e.value.score} ${sc.unit}',
                          style: TextStyle(
                            fontFamily: MomentumTheme.fontMono,
                            color: palette.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );

      case HomeWidgetType.photoWhy:
        return const SizedBox.shrink();
    }
  }
}

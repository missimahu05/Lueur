import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/momentum_models.dart';
import '../state/momentum_store.dart';
import '../theme/momentum_theme.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late final PageController _pageController;
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _resetFeedPosition() {
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MomentumStore>();
    final palette = MomentumTheme.paletteById(store.widgetStyle.paletteId);
    final quotes = _favoritesOnly ? store.favoriteQuotes : store.filteredQuotes;
    final quoteFont = MomentumTheme.fontFamilyFor(store.widgetStyle.fontStyle);

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          // Quiet full-bleed paper/ink backdrop (subtle tonal drift, zero neon glow)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.background,
                    Color.lerp(palette.background, palette.surface, 0.35)!,
                  ],
                ),
              ),
            ),
          ),

          // Full-screen vertical quote reader
          if (quotes.isEmpty)
            _EmptyFavoritesState(
              palette: palette,
              onShowAll: () => setState(() => _favoritesOnly = false),
            )
          else
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              physics: const BouncingScrollPhysics(),
              itemCount: quotes.length,
              onPageChanged: (idx) {
                HapticFeedback.selectionClick();
                store.setCurrentQuoteById(quotes[idx].id);
              },
              itemBuilder: (context, index) {
                final quote = quotes[index];
                return _EditorialQuotePage(
                  quote: quote,
                  palette: palette,
                  quoteFont: quoteFont,
                  smartSubtext: store.widgetStyle.smartContextualEnabled
                      ? store.smartContextualSubtext
                      : null,
                  onToggleFavorite: () {
                    HapticFeedback.lightImpact();
                    store.toggleFavoriteQuote(quote.id);
                  },
                  onShare: () {
                    HapticFeedback.selectionClick();
                    SharePlus.instance.share(
                      ShareParams(
                        text: '« ${quote.text} »\n— ${quote.author}',
                      ),
                    );
                  },
                  onPinToWidget: () {
                    HapticFeedback.lightImpact();
                    store.setCurrentQuoteById(quote.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Affichée sur votre widget Citation.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                );
              },
            ),

          // Minimal top bar: clean wordmark + quiet icon triggers + typographic filter line
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        'Lueur',
                        style: TextStyle(
                          fontFamily: MomentumTheme.fontSerif,
                          color: palette.textPrimary,
                          fontSize: 23,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Spacer(),
                      _QuietIconButton(
                        icon: store.currentMood.icon,
                        tooltip: 'Humeur : ${store.currentMood.label}',
                        color: palette.textPrimary,
                        onTap: () => _showMoodSheet(context, store),
                      ),
                      _QuietIconButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Écrire une citation',
                        color: palette.textPrimary,
                        onTap: () => _showAddQuoteSheet(context, store),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _EditorialFilterTab(
                          label: 'Tous',
                          selected:
                              !_favoritesOnly && store.activePillarFilter == null,
                          palette: palette,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _favoritesOnly = false);
                            store.setPillarFilter(null);
                            _resetFeedPosition();
                          },
                        ),
                        ...MotivationPillar.values.map(
                          (pillar) => _EditorialFilterTab(
                            label: pillar.shortLabel,
                            selected: !_favoritesOnly &&
                                store.activePillarFilter == pillar,
                            palette: palette,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _favoritesOnly = false);
                              store.setPillarFilter(pillar);
                              _resetFeedPosition();
                            },
                          ),
                        ),
                        _EditorialFilterTab(
                          label: 'Favoris',
                          selected: _favoritesOnly,
                          palette: palette,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _favoritesOnly = true);
                            _resetFeedPosition();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMoodSheet(BuildContext context, MomentumStore store) {
    final tokens = context.lueur;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Comment vous sentez-vous ?',
                  style: MomentumTheme.sectionTitle(ctx, size: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  'Le flux et vos widgets s’accordent à votre rythme du moment.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: tokens.inkMuted,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: UserMood.values.map((mood) {
                    final selected = store.currentMood == mood;
                    return Material(
                      color: selected ? tokens.ink : tokens.surfaceMuted,
                      borderRadius: BorderRadius.circular(24),
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          store.logMoodCheckIn(
                            mood: mood,
                            note: '',
                            gratitude: '',
                          );
                          Navigator.pop(ctx);
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                mood.icon,
                                size: 17,
                                color: selected ? tokens.canvas : tokens.ink,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                mood.label,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: selected ? tokens.canvas : tokens.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddQuoteSheet(BuildContext context, MomentumStore store) {
    final textController = TextEditingController();
    final authorController = TextEditingController();
    MotivationPillar selectedPillar = MotivationPillar.mental;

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
                      'Votre citation',
                      style: MomentumTheme.sectionTitle(ctx, size: 22),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: textController,
                      maxLines: 3,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Écrivez la phrase que vous voulez garder près de vous…',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: authorController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Auteur (facultatif)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'THÈME',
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
                        final selected = selectedPillar == p;
                        return Material(
                          color: selected ? tokens.ink : tokens.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            onTap: () => setModalState(() => selectedPillar = p),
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
                          if (textController.text.trim().isEmpty) return;
                          store.addCustomQuote(
                            text: textController.text,
                            author: authorController.text,
                            pillar: selectedPillar,
                          );
                          Navigator.pop(ctx);
                          setState(() => _favoritesOnly = false);
                          _resetFeedPosition();
                        },
                        child: const Text('Enregistrer'),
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

class _EditorialQuotePage extends StatelessWidget {
  final QuoteItem quote;
  final WidgetPalette palette;
  final String quoteFont;
  final String? smartSubtext;
  final VoidCallback onToggleFavorite;
  final VoidCallback onShare;
  final VoidCallback onPinToWidget;

  const _EditorialQuotePage({
    required this.quote,
    required this.palette,
    required this.quoteFont,
    required this.smartSubtext,
    required this.onToggleFavorite,
    required this.onShare,
    required this.onPinToWidget,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 108, 32, 24),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        quote.pillar.shortLabel.toUpperCase(),
                        style: TextStyle(
                          fontFamily: MomentumTheme.fontSans,
                          color: palette.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        '« ${quote.text} »',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: quoteFont,
                          color: palette.textPrimary,
                          fontSize: quoteFont == MomentumTheme.fontMono ? 20 : 26,
                          height: 1.46,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        '— ${quote.author}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: MomentumTheme.fontSerif,
                          fontStyle: FontStyle.italic,
                          color: palette.textSecondary,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (smartSubtext != null) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Text(
                  smartSubtext!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: MomentumTheme.fontSans,
                    color: palette.textSecondary.withValues(alpha: 0.78),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            // Thumb-zone minimal circular actions — zero borders, zero clutter
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ThumbActionCircle(
                  icon: quote.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  tooltip: quote.isFavorite ? 'Retirer des favoris' : 'Aimer',
                  active: quote.isFavorite,
                  palette: palette,
                  onTap: onToggleFavorite,
                ),
                const SizedBox(width: 20),
                _ThumbActionCircle(
                  icon: Icons.push_pin_outlined,
                  tooltip: 'Afficher sur le widget',
                  active: false,
                  palette: palette,
                  onTap: onPinToWidget,
                ),
                const SizedBox(width: 20),
                _ThumbActionCircle(
                  icon: Icons.ios_share_rounded,
                  tooltip: 'Partager',
                  active: false,
                  palette: palette,
                  onTap: onShare,
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

class _EmptyFavoritesState extends StatelessWidget {
  final WidgetPalette palette;
  final VoidCallback onShowAll;

  const _EmptyFavoritesState({
    required this.palette,
    required this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 32,
              color: palette.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun favori pour l’instant',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: MomentumTheme.fontSerif,
                color: palette.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Touchez le cœur sur une citation qui vous parle pour la retrouver ici.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: onShowAll,
              child: Text(
                'Revenir au flux complet',
                style: TextStyle(color: palette.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuietIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _QuietIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 22, color: color),
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        splashRadius: 22,
      ),
    );
  }
}

class _EditorialFilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final WidgetPalette palette;
  final VoidCallback onTap;

  const _EditorialFilterTab({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: MomentumTheme.fontSans,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? palette.textPrimary
                    : palette.textSecondary.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: selected ? 16 : 0,
              height: 2,
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThumbActionCircle extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool active;
  final WidgetPalette palette;
  final VoidCallback onTap;

  const _ThumbActionCircle({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active
            ? palette.accent.withValues(alpha: 0.14)
            : palette.surface.withValues(alpha: 0.85),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(
              icon,
              size: 21,
              color: active ? palette.accent : palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/settings.dart';
import 'about_page.dart';
import 'icons.dart';
import 'l10n.dart';
import 'tokens.dart';
import 'widgets.dart';

/// Theme, language and data settings.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _options = [
    (AppThemeMode.system, AppIcons.themeSystem),
    (AppThemeMode.light, AppIcons.themeLight),
    (AppThemeMode.dark, AppIcons.themeDark),
    (AppThemeMode.oled, AppIcons.themeOled),
  ];

  static (String, String) _themeTexts(AppLocalizations l, AppThemeMode m) => switch (m) {
        AppThemeMode.system => (l.themeSystem, l.themeSystemHint),
        AppThemeMode.light => (l.themeLight, l.themeLightHint),
        AppThemeMode.dark => (l.themeDark, l.themeDarkHint),
        AppThemeMode.oled => (l.themeOled, l.themeOledHint),
      };

  static String _glossSubtitle(AppLocalizations l, GlossLang g) => switch (g) {
        GlossLang.en => l.glossEnHint,
        GlossLang.de => l.glossDeHint,
        GlossLang.ru => l.glossRuHint,
      };

  Future<void> _confirmReinstall(BuildContext context, VoidCallback reinstall) async {
    final ok = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle(duration: context.dur(), reverseDuration: context.dur(Dur.fast)),
      builder: (c) => AlertDialog(
        title: Text(c.l10n.reinstallQuestion),
        content: Text(c.l10n.reinstallBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(c.l10n.reinstall)),
        ],
      ),
    );
    if (ok == true && context.mounted) reinstall();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final l = context.l10n;
    final theme = Theme.of(context);
    final noteStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    Widget note(String s) => Padding(
          padding: const EdgeInsets.only(bottom: Gap.md),
          child: Text(s, style: noteStyle),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ContentColumn(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, Gap.xxl),
          children: [
            SectionHeader(l.theme),
            for (final (mode, icon) in _options)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: _ThemeOption(
                  key: ValueKey('theme-${mode.name}'),
                  icon: icon,
                  title: _themeTexts(l, mode).$1,
                  subtitle: _themeTexts(l, mode).$2,
                  selected: settings.themeMode == mode,
                  onTap: () => settings.themeMode = mode,
                ),
              ),
            SectionHeader(l.interfaceLanguage),
            note(l.interfaceLanguageNote),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final u in UiLang.values)
                  ChoiceChip(
                    key: ValueKey('ui-${u.name}'),
                    label: Text(u.label),
                    selected: settings.uiLang == u,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    chipAnimationStyle: ChipAnimationStyle(selectAnimation: AnimationStyle(duration: context.dur(Dur.fast))),
                    onSelected: (_) => settings.uiLang = u,
                  ),
              ],
            ),
            SectionHeader(l.meaningLanguage),
            for (final lang in GlossLang.values)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: _ThemeOption(
                  key: ValueKey('gloss-${lang.name}'),
                  icon: AppIcons.language,
                  title: lang.label,
                  subtitle: _glossSubtitle(l, lang),
                  selected: settings.glossLangs.contains(lang),
                  exclusive: false,
                  onTap: () => settings.toggleGloss(lang),
                ),
              ),
            note(l.meaningLanguageNote),
            SectionHeader(l.examples),
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.sm),
              child: _ThemeOption(
                key: const ValueKey('ex-readings'),
                icon: AppIcons.language,
                title: l.showReadings,
                subtitle: l.showReadingsHint,
                selected: settings.showExampleReadings,
                exclusive: false,
                onTap: () => settings.showExampleReadings = !settings.showExampleReadings,
              ),
            ),
            if (settings.reinstallDictionary != null) ...[
              SectionHeader(l.dataHeader),
              Card(
                child: ListTile(
                  leading: const Icon(AppIcons.info),
                  title: Text(l.reinstallData),
                  subtitle: Text(l.reinstallDataHint),
                  onTap: () => _confirmReinstall(context, settings.reinstallDictionary!),
                ),
              ),
            ],
            SectionHeader(l.about),
            Card(
              child: ListTile(
                leading: const Icon(AppIcons.info),
                title: Text(l.aboutTile),
                trailing: const Icon(AppIcons.chevron),
                onTap: () => Navigator.of(context).push(appRoute<void>((_) => const AboutPage())),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.exclusive = true,
  });
  final bool exclusive;
  final IconData icon;
  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: exclusive,
      button: true,
      child: AnimatedContainer(
        duration: context.dur(Dur.fast),
        decoration: BoxDecoration(
          borderRadius: Rad.lgAll,
          border: Border.all(color: selected ? s.primary : s.outlineVariant, width: selected ? 2 : Layout.outline),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: Rad.lgAll,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.md),
                child: Row(
                  children: [
                    Icon(icon, color: selected ? s.primary : s.onSurfaceVariant),
                    const SizedBox(width: Gap.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleMedium),
                          Text(subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    AnimatedOpacity(
                      duration: context.dur(Dur.fast),
                      opacity: selected ? 1 : 0,
                      child: Icon(AppIcons.check, color: s.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

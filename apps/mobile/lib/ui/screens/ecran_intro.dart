import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../preferences/preferences.dart';

/// Introduction en trois écrans, seulement au premier lancement (LUM-102).
class EcranIntro extends ConsumerStatefulWidget {
  const EcranIntro({super.key});

  @override
  ConsumerState<EcranIntro> createState() => _EcranIntroState();
}

class _EcranIntroState extends ConsumerState<EcranIntro> {
  final _page = PageController();
  var _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _suite(int pages) async {
    if (_index < pages - 1) {
      await _page.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
      return;
    }
    await ref.read(preferencesProvider.notifier).introVue();
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [l10n.introPrincipe, l10n.introRevision, l10n.introCompte];
    final dernier = _index == pages.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.introTitre)),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _page,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                for (final texte in pages)
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      texte,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () => _suite(pages.length),
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
              ),
              child: Text(dernier ? l10n.introCommencer : l10n.introSuivant),
            ),
          ),
        ],
      ),
    );
  }
}

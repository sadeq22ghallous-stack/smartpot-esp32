import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/esp32_smart_pot_repository.dart';
import '../../../providers/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/pot_text.dart';

class ConnectionCard extends ConsumerWidget {
  const ConnectionCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    if (repo is! Esp32SmartPotRepository) return const SizedBox.shrink();
    final state = ref.watch(connectionProvider).asData?.value ?? repo.state;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bluetooth,
                  color: state.live
                      ? Theme.of(context).colorScheme.primary
                      : Colors.orange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    PotText.connection(l10n, state),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Plain-language hint; sensor models and packet details live in
            // Settings → Device.
            Text(state.live ? l10n.bleLiveInfo : l10n.bleHint),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: state.busy ? null : () => repo.connect(),
                  icon: const Icon(Icons.bluetooth_searching),
                  label: Text(l10n.connectEsp32),
                ),
                if (state.live)
                  TextButton(
                    onPressed: () => repo.disconnect(),
                    child: Text(l10n.stop),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reception_workforce_scheduler/core/providers.dart';
import 'package:reception_workforce_scheduler/core/session_providers.dart';
import 'package:reception_workforce_scheduler/features/leaves/data/leaves_repository.dart';
import 'package:reception_workforce_scheduler/features/settings/data/system_settings_repository.dart';
import 'package:reception_workforce_scheduler/features/swaps/data/swaps_repository.dart';

/// F26: pages must never stay stuck on the previous user's
/// permission-denied after signing out and in again.
void main() {
  test('Firestore-backed providers are rebuilt when the user changes',
      () async {
    final container = ProviderContainer(overrides: [
      firebaseFirestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    addTearDown(container.dispose);

    final leaves = [
      container.read(adminLeavesViewModelProvider.notifier),
    ];
    final swaps = [container.read(adminSwapsViewModelProvider.notifier)];
    final settings = [container.read(systemSettingsViewModelProvider.notifier)];

    // Sign out, then the same admin signs in again (the uid is unchanged,
    // which is exactly the case that used to stay stuck).
    container.read(authEpochProvider.notifier).state++;
    container.read(authEpochProvider.notifier).state++;
    await Future<void>.delayed(Duration.zero);

    leaves.add(container.read(adminLeavesViewModelProvider.notifier));
    swaps.add(container.read(adminSwapsViewModelProvider.notifier));
    settings.add(container.read(systemSettingsViewModelProvider.notifier));

    expect(identical(leaves[0], leaves[1]), isFalse);
    expect(identical(swaps[0], swaps[1]), isFalse);
    expect(identical(settings[0], settings[1]), isFalse);
    expect(leaves[0].mounted, isFalse, reason: 'old listener is closed');
    expect(swaps[0].mounted, isFalse);
  });
}

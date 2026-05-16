import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

/// Customer-facing projection of the shopkeeper presence fields on Shop.
class CustomerPresenceState {
  /// Creates a customer-facing shopkeeper presence state.
  const CustomerPresenceState({
    required this.status,
    required this.message,
    required this.returnTime,
    required this.absenceVoiceNoteRef,
    required this.absenceVoiceNoteDuration,
  });

  /// Shopkeeper availability status.
  final String status;

  /// Human-readable status message set by the shopkeeper app.
  final String message;

  /// Optional expected return time text.
  final String returnTime;

  /// Firebase Storage path for the absence voice note, if available.
  final String? absenceVoiceNoteRef;

  /// Duration of the absence voice note in seconds.
  final int absenceVoiceNoteDuration;

  /// Whether an absence voice note can be played.
  bool get hasAbsenceVoiceNote =>
      absenceVoiceNoteRef != null && absenceVoiceNoteRef!.isNotEmpty;

  /// Default state when the shopkeeper is available or data is missing.
  static const available = CustomerPresenceState(
    status: 'available',
    message: '',
    returnTime: '',
    absenceVoiceNoteRef: null,
    absenceVoiceNoteDuration: 0,
  );
}

/// Streams the current shopkeeper presence state for customer UI surfaces.
final customerPresenceProvider =
    StreamProvider.autoDispose<CustomerPresenceState>((ref) {
  final shopId = ref.read(shopIdProviderProvider).shopId;

  return FirebaseFirestore.instance
      .collection('shops')
      .doc(shopId)
      .snapshots()
      .map((snap) {
    final data = snap.data();
    if (data == null) return CustomerPresenceState.available;

    final status = data['presenceStatus'] as String? ?? 'available';
    if (status.isEmpty || status == 'available') {
      return CustomerPresenceState.available;
    }

    // Absence voice notes are only meaningful for statuses that represent a
    // genuine absence — 'away' and 'event_today'. 'busyWithCustomer' is a
    // transient in-shop state; exposing a stale absence ref recorded from a
    // prior away session would play misleading audio under the busy banner.
    // Values must match the shopkeeper-side presenceStatus enum member names.
    // The shopkeeper enum uses 'atEvent' (Dart enum name convention),
    // not 'event_today'; using the wrong key silently suppressed event-day
    // absence voice notes for customers.
    const absenceStatuses = {'away', 'atEvent'};
    final supportsAbsenceNote = absenceStatuses.contains(status);

    return CustomerPresenceState(
      status: status,
      message: data['presenceMessage'] as String? ?? '',
      returnTime: data['presenceReturnTime'] as String? ?? '',
      absenceVoiceNoteRef: supportsAbsenceNote
          ? data['absenceVoiceNoteRef'] as String?
          : null,
      absenceVoiceNoteDuration: supportsAbsenceNote
          ? (data['absenceVoiceNoteDuration'] as num?)?.toInt() ?? 0
          : 0,
    );
  });
});

import '../../../core/services/api_exception.dart';

/// In-memory store used only by repositories selected with USE_STATIC_DATA.
/// It is deliberately not persistent and is never used by API repositories.
class StaticDataStore {
  StaticDataStore._() {
    _seedIncomingInterest();
  }

  static final instance = StaticDataStore._();

  final List<Map<String, dynamic>> _interests = [];
  final List<Map<String, dynamic>> _notifications = [];
  final Set<String> _sentReceiverIds = {};
  bool legalNoticeAccepted = false;
  bool termsAccepted = false;
  List<String> selectedGotras = const [];

  void _seedIncomingInterest() {
    _interests.add({
      'id': 'static-interest-incoming-1',
      'profileId': 'C-71520',
      'profileName': 'Anjali Verma',
      'city': 'Ujjain',
      'status': 'pending',
      'direction': 'received',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  List<Map<String, dynamic>> get interests =>
      _interests.map(Map<String, dynamic>.from).toList(growable: false);

  List<Map<String, dynamic>> get notifications =>
      _notifications.map(Map<String, dynamic>.from).toList(growable: false);

  Map<String, dynamic> sendInterest(
    String receiverId, {
    required String receiverName,
  }) {
    final id = receiverId.trim();
    if (id.isEmpty) throw const ApiException('Profile ID is missing.');
    if (!_sentReceiverIds.add(id)) {
      throw const ApiException('An interest was already sent in this session.');
    }
    final request = <String, dynamic>{
      'id': 'static-interest-$id',
      'profileId': id,
      'profileName': receiverName,
      'status': 'pending',
      'direction': 'sent',
      'createdAt': DateTime.now().toIso8601String(),
    };
    _interests.insert(0, request);
    return Map<String, dynamic>.from(request);
  }

  Map<String, dynamic> respond(String interestId, String status) {
    if (status != 'accepted' && status != 'rejected') {
      throw const ApiException('Unsupported interest response.');
    }
    final index = _interests.indexWhere((item) => item['id'] == interestId);
    if (index < 0 || _interests[index]['direction'] == 'sent') {
      throw const ApiException('This interest request cannot be updated.');
    }
    final updated = Map<String, dynamic>.from(_interests[index]);
    updated['status'] = status;
    _interests[index] = updated;
    return Map<String, dynamic>.from(updated);
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((item) => item['id'] == id);
    if (index < 0) throw const ApiException('Notification was not found.');
    _notifications[index] = {
      ..._notifications[index],
      'isRead': true,
    };
  }

  void acceptLegalNotice() => legalNoticeAccepted = true;

  void acceptTerms() => termsAccepted = true;

  void saveGotraSelection(List<String> gotras) {
    if (gotras.length != 2 || gotras.any((value) => value.trim().isEmpty)) {
      throw const ApiException('Two non-empty Gotra values are required.');
    }
    selectedGotras = List.unmodifiable(gotras.map((value) => value.trim()));
  }

  /// Reset local session data. Intended for deterministic tests only.
  void reset() {
    _interests.clear();
    _notifications.clear();
    _sentReceiverIds.clear();
    legalNoticeAccepted = false;
    termsAccepted = false;
    selectedGotras = const [];
    _seedIncomingInterest();
  }
}

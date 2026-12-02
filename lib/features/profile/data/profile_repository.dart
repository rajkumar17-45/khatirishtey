import '../../../core/services/api_client.dart';
import '../../../core/services/api_exception.dart';
import '../domain/profile_models.dart';

abstract class ProfileRepository {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile(Map<String, dynamic> changes);
  Future<void> completeRelationship(bool completed);
  Future<List<String>> getBlocklist();
  Future<List<String>> updateBlocklist(List<String> profileIds);
  Future<Map<String, dynamic>> getMembershipStatus();
  Future<ProfileModel> setProfileHidden(bool hidden);
  Future<List<ProfileModel>> getAssociatedProfiles();
  Future<ProfileModel> switchProfile(String profileId);
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this.api);
  final ApiClient api;

  @override
  Future<ProfileModel> getProfile() async {
    final response = await api.get('/profiles/me');
    final data = Map<String, dynamic>.from(response.data as Map);
    return ProfileModel(
      id: data['id'] as String,
      name: data['name'] as String? ?? '',
      gender: data['gender'] as String? ?? '',
      birthDate: DateTime.parse(data['birthDate'] as String),
      category: data['category'] as String? ?? '',
      maritalStatus: data['maritalStatus'] as String? ?? '',
      manglik: data['manglik'] as String? ?? '',
      village: data['village'] as String? ?? '',
      city: data['city'] as String?,
      gotras: List<String>.from(data['gotras'] as List? ?? const []),
      nearbyCities: List<String>.from(
        data['nearbyCities'] as List? ?? const [],
      ),
      registrationCode: data['registrationCode'] as String?,
      relationshipCompleted: data['relationshipCompleted'] as bool? ?? false,
      hidden: data['hidden'] as bool? ?? false,
      profileEditAt: DateTime.tryParse(data['profileEditAt']?.toString() ?? ''),
      membershipEnd: DateTime.tryParse(data['membershipEnd']?.toString() ?? ''),
      refundEligible: data['refundEligible'] as bool? ?? false,
      tehsil: data['tehsil'] as String?,
      district: data['district'] as String?,
      pinCode: data['pinCode'] as String?,
      occupationType: data['occupationType'] as String?,
      height: data['height'] as String?,
      education: data['education'] as String?,
      occupation: data['occupation'] as String?,
    );
  }

  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> changes) async {
    await api.put('/profiles/me', data: changes);
    return getProfile();
  }

  @override
  Future<void> completeRelationship(bool completed) async {
    await api.patch(
      '/profiles/me/relationship',
      data: {'completed': completed},
    );
  }

  @override
  Future<List<String>> getBlocklist() async {
    final response = await api.get('/blocklist');
    final data = Map<String, dynamic>.from(response.data as Map);
    return List<String>.from(data['blockedProfileIds'] as List? ?? const []);
  }

  @override
  Future<List<String>> updateBlocklist(List<String> profileIds) async {
    final response = await api.put(
      '/blocklist',
      data: {'blockedProfileIds': profileIds},
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    return List<String>.from(data['blockedProfileIds'] as List? ?? const []);
  }

  @override
  Future<Map<String, dynamic>> getMembershipStatus() async {
    final response = await api.get('/membership/status');
    return Map<String, dynamic>.from(response.data as Map);
  }

  @override
  Future<ProfileModel> setProfileHidden(bool hidden) async {
    await api.patch('/profiles/me/visibility', data: {'hidden': hidden});
    return getProfile();
  }

  @override
  Future<List<ProfileModel>> getAssociatedProfiles() async {
    final response = await api.get('/profiles/associated');
    final list = response.data is List ? response.data as List : const [];
    return list.map((item) {
      final data = Map<String, dynamic>.from(item as Map);
      return ProfileModel(
        id: data['id'] as String,
        name: data['name'] as String? ?? '',
        gender: data['gender'] as String? ?? '',
        birthDate:
            DateTime.parse(data['birthDate']?.toString() ?? ''),
        category: data['category'] as String? ?? '',
        maritalStatus: data['maritalStatus'] as String? ?? '',
        manglik: data['manglik'] as String? ?? '',
        village: data['village'] as String? ?? '',
        registrationCode: data['registrationCode'] as String?,
      );
    }).toList();
  }

  @override
  Future<ProfileModel> switchProfile(String profileId) async {
    await api.post('/profiles/switch', data: {'profileId': profileId});
    return getProfile();
  }
}

class StaticProfileRepository implements ProfileRepository {
  const StaticProfileRepository();

  static final _initialProfile = ProfileModel(
    id: 'static-profile',
    name: 'Parent Profile',
    gender: 'male',
    birthDate: DateTime(1998),
    category: 'C',
    maritalStatus: 'engagement',
    manglik: 'no',
    village: 'Sanwer',
    registrationCode: 'C-48291',
  );

  static ProfileModel _profile = _initialProfile;
  static final List<String> _blockedProfileIds = [];

  static void resetForTest() {
    _profile = _initialProfile;
    _blockedProfileIds.clear();
  }

  static ProfileModel _copyProfile({
    String? name,
    String? village,
    String? city,
    String? height,
    String? education,
    String? occupation,
    bool? relationshipCompleted,
    bool? hidden,
    DateTime? profileEditAt,
  }) {
    final current = _profile;
    return ProfileModel(
      id: current.id,
      name: name ?? current.name,
      gender: current.gender,
      birthDate: current.birthDate,
      category: current.category,
      maritalStatus: current.maritalStatus,
      manglik: current.manglik,
      village: village ?? current.village,
      city: city ?? current.city,
      gotras: current.gotras,
      nearbyCities: current.nearbyCities,
      registrationCode: current.registrationCode,
      relationshipCompleted:
          relationshipCompleted ?? current.relationshipCompleted,
      height: height ?? current.height,
      education: education ?? current.education,
      occupation: occupation ?? current.occupation,
      hidden: hidden ?? current.hidden,
      profileEditAt: profileEditAt ?? current.profileEditAt,
      membershipEnd: current.membershipEnd,
      refundEligible: current.refundEligible,
      tehsil: current.tehsil,
      district: current.district,
      pinCode: current.pinCode,
      occupationType: current.occupationType,
      governmentJob: current.governmentJob,
      farming: current.farming,
      business: current.business,
    );
  }

  @override
  Future<ProfileModel> getProfile() async => _profile;

  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> changes) async {
    String? stringChange(String key) => changes[key]?.toString();
    _profile = _copyProfile(
      name: stringChange('name'),
      village: stringChange('village'),
      city: stringChange('city'),
      height: stringChange('height'),
      education: stringChange('education'),
      occupation: stringChange('occupation'),
      profileEditAt: DateTime.now(),
    );
    return _profile;
  }

  @override
  Future<void> completeRelationship(bool completed) async {
    _profile = _copyProfile(relationshipCompleted: completed);
  }

  @override
  Future<List<String>> getBlocklist() async =>
      List.unmodifiable(_blockedProfileIds);

  @override
  Future<List<String>> updateBlocklist(List<String> profileIds) async {
    _blockedProfileIds
      ..clear()
      ..addAll(profileIds.map((id) => id.trim()).where((id) => id.isNotEmpty).toSet());
    return List.unmodifiable(_blockedProfileIds);
  }

  @override
  Future<Map<String, dynamic>> getMembershipStatus() async =>
      throw const ApiException(
        'Membership service is unavailable in static-data mode.',
      );

  @override
  Future<ProfileModel> setProfileHidden(bool hidden) async {
    _profile = _copyProfile(hidden: hidden);
    return _profile;
  }

  @override
  Future<List<ProfileModel>> getAssociatedProfiles() async => const [];

  @override
  Future<ProfileModel> switchProfile(String profileId) async {
    if (profileId != _profile.id) {
      throw const ApiException('Linked profile is not available in static data.');
    }
    return _profile;
  }
}

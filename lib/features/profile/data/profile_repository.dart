import '../../../core/services/api_client.dart';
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
      category: data['category'] as String? ?? 'E',
      maritalStatus: data['maritalStatus'] as String? ?? 'engagement',
      manglik: data['manglik'] as String? ?? 'no',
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
            DateTime.tryParse(data['birthDate']?.toString() ?? '') ??
            DateTime(2000),
        category: data['category'] as String? ?? 'E',
        maritalStatus: data['maritalStatus'] as String? ?? 'engagement',
        manglik: data['manglik'] as String? ?? 'no',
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
  @override
  Future<ProfileModel> getProfile() async => ProfileModel(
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
  @override
  Future<ProfileModel> updateProfile(Map<String, dynamic> changes) async {
    final profile = await getProfile();
    return ProfileModel(
      id: profile.id,
      name: changes['name']?.toString() ?? profile.name,
      gender: profile.gender,
      birthDate: profile.birthDate,
      category: profile.category,
      maritalStatus: profile.maritalStatus,
      manglik: profile.manglik,
      village: changes['village']?.toString() ?? profile.village,
      city: changes['city']?.toString() ?? profile.city,
      gotras: profile.gotras,
      nearbyCities: profile.nearbyCities,
      registrationCode: profile.registrationCode,
      relationshipCompleted: profile.relationshipCompleted,
      height: changes['height']?.toString() ?? profile.height,
      education: changes['education']?.toString() ?? profile.education,
      occupation: changes['occupation']?.toString() ?? profile.occupation,
    );
  }

  @override
  Future<void> completeRelationship(bool completed) async {}
  @override
  Future<List<String>> getBlocklist() async => const [
    'prohibited-gotra-profile',
  ];
  @override
  Future<List<String>> updateBlocklist(List<String> profileIds) async =>
      profileIds;
  @override
  Future<Map<String, dynamic>> getMembershipStatus() async => {
    'active': true,
    'matchingAvailable': true,
    'membershipEnd': '2027-12-31',
    'refundEligible': false,
  };

  @override
  Future<ProfileModel> setProfileHidden(bool hidden) async {
    final profile = await getProfile();
    return ProfileModel(
      id: profile.id,
      name: profile.name,
      gender: profile.gender,
      birthDate: profile.birthDate,
      category: profile.category,
      maritalStatus: profile.maritalStatus,
      manglik: profile.manglik,
      village: profile.village,
      hidden: hidden,
      registrationCode: profile.registrationCode,
    );
  }

  @override
  Future<List<ProfileModel>> getAssociatedProfiles() async => [
    await getProfile(),
  ];

  @override
  Future<ProfileModel> switchProfile(String profileId) async => getProfile();
}

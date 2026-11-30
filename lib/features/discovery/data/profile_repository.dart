import '../../../core/services/api_client.dart';
import '../../profile/domain/profile_models.dart';

abstract class MatchRepository {
  Future<List<ProfileModel>> getMatches();
  Future<ProfileModel?> getProfileDetail(String profileId);
  Future<void> sendInterest(String receiverId);
}

class StaticMatchRepository implements MatchRepository {
  const StaticMatchRepository();

  @override
  Future<List<ProfileModel>> getMatches() async => [
    ProfileModel(
      id: 'C-48291',
      name: 'Aarav Mehta',
      gender: 'male',
      birthDate: DateTime(1998, 4, 12),
      category: 'C',
      maritalStatus: 'engagement',
      manglik: 'no',
      village: 'Sanwer',
      city: 'Indore',
      gotras: const ['Gahlot'],
      nearbyCities: const ['Indore', 'Dewas', 'Ujjain'],
      registrationCode: 'C-48291',
      height: '5 ft 10 in',
      weight: '72 kg',
      education: 'Bachelor of Engineering',
      occupation: 'Software Engineer',
      complexion: 'Wheatish',
      disability: 'None',
      birthPlace: 'Indore, Madhya Pradesh',
      birthTime: '10:35 AM',
      fatherName: 'Mahendra Mehta',
      guardianName: 'Mahendra Mehta',
      paternalGotra: 'Gahlot',
      maternalGotra: 'Solanki',
    ),
    ProfileModel(
      id: 'C-71520',
      name: 'Rohan Shah',
      gender: 'male',
      birthDate: DateTime(1996, 7, 22),
      category: 'C',
      maritalStatus: 'engagement',
      manglik: 'no',
      village: 'Bherugarh',
      city: 'Ujjain',
      gotras: const ['Rawal'],
      nearbyCities: const ['Indore', 'Dewas', 'Ujjain'],
      registrationCode: 'C-71520',
      height: '5 ft 9 in',
      weight: '68 kg',
      education: 'Bachelor of Architecture',
      occupation: 'Architect',
      complexion: 'Fair',
      disability: 'None',
      birthPlace: 'Ujjain, Madhya Pradesh',
      birthTime: '08:20 AM',
      fatherName: 'Rajesh Shah',
      guardianName: 'Rajesh Shah',
      paternalGotra: 'Rawal',
      maternalGotra: 'Parmar',
    ),
    ProfileModel(
      id: 'E-13984',
      name: 'Karan Patel',
      gender: 'male',
      birthDate: DateTime(1999, 1, 8),
      category: 'E',
      maritalStatus: 'engagement',
      manglik: 'yes',
      village: 'Sujalpur',
      city: 'Dewas',
      gotras: const ['Chauhan'],
      nearbyCities: const ['Indore', 'Dewas', 'Ujjain'],
      registrationCode: 'E-13984',
      height: '6 ft 0 in',
      weight: '74 kg',
      education: 'Master of Business Administration',
      occupation: 'Entrepreneur',
      complexion: 'Wheatish',
      disability: 'Mobility support',
      birthPlace: 'Dewas, Madhya Pradesh',
      birthTime: '02:15 PM',
      fatherName: 'Dinesh Patel',
      guardianName: 'Dinesh Patel',
      paternalGotra: 'Chauhan',
      maternalGotra: 'Gehlot',
    ),
  ];

  @override
  Future<void> sendInterest(String receiverId) async {}

  @override
  Future<ProfileModel?> getProfileDetail(String profileId) async {
    final matches = await getMatches();
    for (final profile in matches) {
      if (profile.id == profileId) return profile;
    }
    return null;
  }
}

class ApiMatchRepository implements MatchRepository {
  ApiMatchRepository(this.api);
  final ApiClient api;

  @override
  Future<List<ProfileModel>> getMatches() async {
    final response = await api.get('/matches');
    return (response.data as List).map((item) {
      final data = Map<String, dynamic>.from(item as Map);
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
        height: data['height'] as String?,
        weight: data['weight'] as String?,
        education: data['education'] as String?,
        occupation: data['occupation'] as String?,
        complexion: data['complexion'] as String?,
        disability: data['disability'] as String?,
        birthPlace: data['birthPlace'] as String?,
        birthTime: data['birthTime'] as String?,
        fatherName: data['fatherName'] as String?,
        guardianName: data['guardianName'] as String?,
        paternalGotra: data['paternalGotra'] as String?,
        maternalGotra: data['maternalGotra'] as String?,
      );
    }).toList();
  }

  @override
  Future<ProfileModel?> getProfileDetail(String profileId) async {
    final response = await api.get('/profiles/$profileId');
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
      height: data['height'] as String?,
      weight: data['weight'] as String?,
      education: data['education'] as String?,
      occupation: data['occupation'] as String?,
      complexion: data['complexion'] as String?,
      disability: data['disability'] as String?,
      birthPlace: data['birthPlace'] as String?,
      birthTime: data['birthTime'] as String?,
      fatherName: data['fatherName'] as String?,
      guardianName: data['guardianName'] as String?,
      paternalGotra: data['paternalGotra'] as String?,
      maternalGotra: data['maternalGotra'] as String?,
    );
  }

  @override
  Future<void> sendInterest(String receiverId) async {
    await api.post('/interests', data: {'receiverId': receiverId});
  }
}

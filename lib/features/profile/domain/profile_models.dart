class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.name,
    required this.gender,
    required this.birthDate,
    required this.category,
    required this.maritalStatus,
    required this.manglik,
    required this.village,
    this.city,
    this.gotras = const [],
    this.nearbyCities = const [],
    this.registrationCode,
    this.relationshipCompleted = false,
    this.height,
    this.weight,
    this.education,
    this.occupation,
    this.complexion,
    this.disability,
    this.birthPlace,
    this.birthTime,
    this.fatherName,
    this.guardianName,
    this.paternalGotra,
    this.maternalGotra,
    this.hidden = false,
    this.profileEditAt,
    this.membershipEnd,
    this.refundEligible = false,
    this.tehsil,
    this.district,
    this.pinCode,
    this.occupationType,
    this.governmentJob = false,
    this.farming = false,
    this.business = false,
  });

  final String id;
  final String name;
  final String gender;
  final DateTime birthDate;
  final String category;
  final String maritalStatus;
  final String manglik;
  final String village;
  final String? city;
  final List<String> gotras;
  final List<String> nearbyCities;
  final String? registrationCode;
  final bool relationshipCompleted;
  final String? height;
  final String? weight;
  final String? education;
  final String? occupation;
  final String? complexion;
  final String? disability;
  final String? birthPlace;
  final String? birthTime;
  final String? fatherName;
  final String? guardianName;
  final String? paternalGotra;
  final String? maternalGotra;
  final bool hidden;
  final DateTime? profileEditAt;
  final DateTime? membershipEnd;
  final bool refundEligible;
  final String? tehsil;
  final String? district;
  final String? pinCode;
  final String? occupationType;
  final bool governmentJob;
  final bool farming;
  final bool business;
}

class InterestRequestModel {
  const InterestRequestModel({
    required this.id,
    required this.profileName,
    required this.status,
  });

  final String id;
  final String profileName;
  final String status;
}

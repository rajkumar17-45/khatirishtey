// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
//
// class RegistrationController extends ChangeNotifier {
//   final formKey = GlobalKey<FormState>();
//
//   int step = 0;
//   String? maritalStatus;
//   String? gender;
//   String manglik = 'no';
//   String state = 'Madhya Pradesh (M.P.)';
//   String? tehsil;
//   String? district;
//   String? religion = 'hindu';
//   String? caste = 'khati';
//   String? disabilityCategory;
//   String? color;
//   DateTime? birthDate;
//   TimeOfDay? birthTime;
//   String? heightFeet;
//   String? heightInches;
//
//   XFile? passportPhoto;
//   XFile? fullPhoto;
//   XFile? candidateAadhaar;
//   XFile? guardianAadhaar;
//
//   final name = TextEditingController();
//   final fatherName = TextEditingController();
//   final grandfatherName = TextEditingController();
//   final address = TextEditingController();
//   final pinCode = TextEditingController();
//   final financialStatus = TextEditingController();
//   final gotra = TextEditingController();
//   final birthPlace = TextEditingController();
//   final parentOccupation = TextEditingController();
//   final education = TextEditingController();
//   final weight = TextEditingController();
//   final maternalAddress = TextEditingController();
//   final maternalGrandfatherName = TextEditingController();
//   final maternalUncleName = TextEditingController();
//   final mobile = TextEditingController();
//   final candidateAadhaarNumber = TextEditingController();
//   final guardianName = TextEditingController();
//   final guardianAadhaarNumber = TextEditingController();
//   final guardianRelation = TextEditingController();
//   final disabilityDetails = TextEditingController();
//
//   bool get isAdult {
//     if (birthDate == null) return false;
//     final now = DateTime.now();
//     var age = now.year - birthDate!.year;
//     if (now.month < birthDate!.month ||
//         (now.month == birthDate!.month && now.day < birthDate!.day)) {
//       age--;
//     }
//     return age >= 21;
//   }
//
//   bool next() {
//     if (!validateCurrentStep()) return false;
//     if (step < 4) {
//       step++;
//       notifyListeners();
//       return false;
//     }
//     notifyListeners();
//     return true;
//   }
//
//   void previous() {
//     if (step > 0) {
//       step--;
//       notifyListeners();
//     }
//   }
//
//   bool validateCurrentStep() {
//     stepError = null;
//     stepErrorKey = null;
//     birthDateError = null;
//     documentError = null;
//
//     final valid = formKey.currentState?.validate() ?? false;
//     if (!valid) {
//       stepErrorKey = 'required_fields_error';
//       notifyListeners();
//       return false;
//     }
//
//     if (step == 0) {
//       if (maritalStatus == null) {
//         stepErrorKey = 'marital_status_error';
//       } else if (gender == null) {
//         stepErrorKey = 'gender_error';
//       }
//     } else if (step == 1) {
//       if (tehsil == null) {
//         stepErrorKey = 'select_tehsil';
//       } else if (district == null) {
//         stepErrorKey = 'select_district';
//       }
//     } else if (step == 2) {
//       if (birthDate == null) {
//         stepErrorKey = 'birth_date_error';
//       } else if (!isAdult) {
//         birthDateErrorKey = 'adult_error';
//         birthDateError = birthDateErrorKey;
//         stepErrorKey = birthDateErrorKey;
//       } else if (birthTime == null) {
//         stepErrorKey = 'birth_time_error';
//       } else if (religion == null) {
//         stepErrorKey = 'select_religion';
//       } else if (caste == null) {
//         stepErrorKey = 'select_caste';
//       }
//     } else if (step == 3) {
//       if (heightFeet == null) {
//         stepErrorKey = 'height_feet_error';
//       } else if (heightInches == null) {
//         stepErrorKey = 'height_inches_error';
//       }
//     } else if (step == 4) {
//       if (candidateAadhaarNumber.text.trim().length != 12) {
//         stepErrorKey = 'candidate_aadhaar_error';
//       } else if (guardianName.text.trim().isEmpty) {
//         stepErrorKey = 'guardian_name_error';
//       } else if (guardianAadhaarNumber.text.trim().length != 12) {
//         stepErrorKey = 'guardian_aadhaar_error';
//       } else if (candidateAadhaar == null || guardianAadhaar == null) {
//         documentErrorKey = 'document_error';
//         stepErrorKey = documentErrorKey;
//       }
//     }
//
//     if (stepErrorKey != null) {
//       notifyListeners();
//       return false;
//     }
//     notifyListeners();
//     return true;
//   }
//
//   String? stepError;
//   String? stepErrorKey;
//   String? birthDateErrorKey;
//   String? documentErrorKey;
//   String? birthDateError;
//   String? documentError;
//
//   Future<void> pickPhoto(bool passport, ImageSource source) async {
//     final file = await ImagePicker().pickImage(
//       source: source,
//       imageQuality: 85,
//       maxWidth: 1600,
//     );
//     if (file == null) return;
//     if (passport) {
//       passportPhoto = file;
//     } else {
//       fullPhoto = file;
//     }
//     notifyListeners();
//   }
//
//   Future<void> pickDocument(bool candidate, ImageSource source) async {
//     final file = await ImagePicker().pickImage(
//       source: source,
//       imageQuality: 90,
//     );
//     if (file == null) return;
//     if (candidate) {
//       candidateAadhaar = file;
//     } else {
//       guardianAadhaar = file;
//     }
//     documentError = null;
//     notifyListeners();
//   }
//
//   void setMaritalStatus(String value) {
//     maritalStatus = value;
//     notifyListeners();
//   }
//
//   void setGender(String value) {
//     gender = value;
//     notifyListeners();
//   }
//
//   void setTehsil(String? value) {
//     tehsil = value;
//     notifyListeners();
//   }
//
//   void setDistrict(String? value) {
//     district = value;
//     notifyListeners();
//   }
//
//   void setReligion(String? value) {
//     religion = value;
//     notifyListeners();
//   }
//
//   void setCaste(String? value) {
//     caste = value;
//     notifyListeners();
//   }
//
//   void setHeightFeet(String? value) {
//     heightFeet = value;
//     notifyListeners();
//   }
//
//   void setHeightInches(String? value) {
//     heightInches = value;
//     notifyListeners();
//   }
//
//   void setManglik(String value) {
//     manglik = value;
//     notifyListeners();
//   }
//
//   void setColor(String value) {
//     color = value;
//     notifyListeners();
//   }
//
//   void setDisabilityCategory(String value) {
//     disabilityCategory = value;
//     notifyListeners();
//   }
//
//   void setBirthDate(DateTime value) {
//     birthDate = value;
//     birthDateError = null;
//     notifyListeners();
//   }
//
//   void setBirthTime(TimeOfDay value) {
//     birthTime = value;
//     notifyListeners();
//   }
//
//   Map<String, dynamic> toJson() => {
//     'maritalStatus': maritalStatus,
//     'gender': gender,
//     'manglik': manglik,
//     'name': name.text,
//     'fatherName': fatherName.text,
//     'grandfatherName': grandfatherName.text,
//     'address': address.text,
//     'pinCode': pinCode.text,
//     'tehsil': tehsil,
//     'district': district,
//     'state': state,
//     'financialStatus': financialStatus.text,
//     'religion': religion,
//     'caste': caste,
//     'gotra': gotra.text,
//     'birthDate': birthDate?.toIso8601String(),
//     'birthPlace': birthPlace.text,
//     'birthTime': birthTime == null
//         ? null
//         : '${birthTime!.hour.toString().padLeft(2, '0')}:${birthTime!.minute.toString().padLeft(2, '0')}',
//     'parentOccupation': parentOccupation.text,
//     'education': education.text,
//     'height': '${heightFeet ?? ''} ft ${heightInches ?? ''} in',
//     'weight': '${weight.text} kg',
//     'color': color,
//     'maternalAddress': maternalAddress.text,
//     'maternalGrandfatherName': maternalGrandfatherName.text,
//     'maternalUncleName': maternalUncleName.text,
//     'mobile': mobile.text,
//     'candidateAadhaar': candidateAadhaarNumber.text,
//     'guardian': guardianName.text,
//     'guardianRelation': guardianRelation.text,
//     'guardianAadhaar': guardianAadhaarNumber.text,
//     'disabilityCategory': disabilityCategory,
//     'disabilityDetails': disabilityDetails.text,
//   };
//
//   @override
//   void dispose() {
//     for (final controller in [
//       name,
//       fatherName,
//       grandfatherName,
//       address,
//       pinCode,
//       financialStatus,
//       gotra,
//       birthPlace,
//       parentOccupation,
//       education,
//       weight,
//       maternalAddress,
//       maternalGrandfatherName,
//       maternalUncleName,
//       mobile,
//       candidateAadhaarNumber,
//       guardianName,
//       guardianAadhaarNumber,
//       guardianRelation,
//       disabilityDetails,
//     ]) {
//       controller.dispose();
//     }
//     super.dispose();
//   }
// }
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/business/matching_rules.dart';

class RegistrationController extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  int step = 0;

  // Common
  String? maritalStatus; // 'engagement' | 'remarriage'
  String? gender;
  String manglik = 'no';
  String state = 'Madhya Pradesh (M.P.)';
  String? tehsil;
  String? district;
  String? religion = 'hindu';
  String? caste = 'khati';
  String? disabilityCategory;
  String? color;
  DateTime? birthDate;
  TimeOfDay? birthTime;
  String? heightFeet;
  String? heightInches;
  String? occupationType; // only for remarriage

  XFile? passportPhoto;
  XFile? fullPhoto;
  XFile? candidateAadhaar;
  XFile? guardianAadhaar;

  // Text controllers
  final name = TextEditingController();
  final fatherName = TextEditingController();
  final grandfatherName = TextEditingController();
  final address = TextEditingController();
  final pinCode = TextEditingController();
  final financialStatus = TextEditingController();
  final gotra = TextEditingController(); // paternal
  final maternalGotra = TextEditingController(); // maternal
  final birthPlace = TextEditingController();
  final parentOccupation = TextEditingController();
  final education = TextEditingController();
  final weight = TextEditingController();
  final maternalAddress = TextEditingController();
  final maternalGrandfatherName = TextEditingController();
  final maternalUncleName = TextEditingController();
  final mobile = TextEditingController();
  final candidateAadhaarNumber = TextEditingController();
  final guardianName = TextEditingController();
  final guardianAadhaarNumber = TextEditingController();
  final guardianRelation = TextEditingController();
  final disabilityDetails = TextEditingController();
  final sons = TextEditingController(text: '0');
  final daughters = TextEditingController(text: '0');

  bool get isEngagement => maritalStatus == 'engagement';
  bool get isRemarriage => maritalStatus == 'remarriage';

  bool get isAdult {
    if (birthDate == null) return false;
    return MatchingRules.isRegistrationAgeValid(birthDate!);
  }

  bool get isBelow14 {
    if (birthDate == null) return false;
    return MatchingRules.age(birthDate!) < 14;
  }

  bool next() {
    if (!validateCurrentStep()) return false;
    if (step < 4) {
      step++;
      notifyListeners();
      return false;
    }
    notifyListeners();
    return true;
  }

  void previous() {
    if (step > 0) {
      step--;
      notifyListeners();
    }
  }

  bool validateCurrentStep() {
    stepError = null;
    stepErrorKey = null;
    birthDateError = null;
    documentError = null;

    final valid = formKey.currentState?.validate() ?? false;
    if (!valid) {
      stepErrorKey = 'required_fields_error';
      notifyListeners();
      return false;
    }

    if (step == 0) {
      if (maritalStatus == null) {
        stepErrorKey = 'marital_status_error';
      } else if (gender == null) {
        stepErrorKey = 'gender_error';
      }
    } else if (step == 1) {
      if (tehsil == null) {
        stepErrorKey = 'select_tehsil';
      } else if (district == null) {
        stepErrorKey = 'select_district';
      }
    } else if (step == 2) {
      if (birthDate == null) {
        stepErrorKey = 'birth_date_error';
      } else if (isBelow14) {
        birthDateErrorKey = 'child_registration_error';
        birthDateError = birthDateErrorKey;
        stepErrorKey = birthDateErrorKey;
      } else if (!isAdult) {
        birthDateErrorKey = 'adult_error';
        birthDateError = birthDateErrorKey;
        stepErrorKey = birthDateErrorKey;
      } else if (isEngagement && birthTime == null) {
        stepErrorKey = 'birth_time_error';
      } else if (religion == null) {
        stepErrorKey = 'select_religion';
      } else if (caste == null) {
        stepErrorKey = 'select_caste';
      }
    } else if (step == 3) {
      if (heightFeet == null) {
        stepErrorKey = 'height_feet_error';
      } else if (heightInches == null) {
        stepErrorKey = 'height_inches_error';
      }
    } else if (step == 4) {
      if (candidateAadhaarNumber.text.trim().length != 12) {
        stepErrorKey = 'candidate_aadhaar_error';
      } else if (isEngagement) {
        if (guardianName.text.trim().isEmpty) {
          stepErrorKey = 'guardian_name_error';
        } else if (guardianAadhaarNumber.text.trim().length != 12) {
          stepErrorKey = 'guardian_aadhaar_error';
        } else if (candidateAadhaar == null || guardianAadhaar == null) {
          documentErrorKey = 'document_error';
          stepErrorKey = documentErrorKey;
        }
      } else {
        // remarriage – only candidate aadhaar required
        if (candidateAadhaar == null) {
          documentErrorKey = 'document_error';
          stepErrorKey = documentErrorKey;
        }
      }
    }

    if (stepErrorKey != null) {
      notifyListeners();
      return false;
    }
    notifyListeners();
    return true;
  }

  String? stepError;
  String? stepErrorKey;
  String? birthDateErrorKey;
  String? documentErrorKey;
  String? birthDateError;
  String? documentError;

  Future<void> pickPhoto(bool passport, ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (file == null) return;
    if (passport) {
      passportPhoto = file;
    } else {
      fullPhoto = file;
    }
    notifyListeners();
  }

  Future<void> pickDocument(bool candidate, ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 90,
    );
    if (file == null) return;
    if (candidate) {
      candidateAadhaar = file;
    } else {
      guardianAadhaar = file;
    }
    documentError = null;
    notifyListeners();
  }

  void setMaritalStatus(String value) {
    maritalStatus = value;
    notifyListeners();
  }

  void setGender(String value) {
    gender = value;
    notifyListeners();
  }

  void setTehsil(String? value) {
    tehsil = value;
    notifyListeners();
  }

  void setDistrict(String? value) {
    district = value;
    notifyListeners();
  }

  void setReligion(String? value) {
    religion = value;
    notifyListeners();
  }

  void setCaste(String? value) {
    caste = value;
    notifyListeners();
  }

  void setHeightFeet(String? value) {
    heightFeet = value;
    notifyListeners();
  }

  void setHeightInches(String? value) {
    heightInches = value;
    notifyListeners();
  }

  void setManglik(String value) {
    manglik = value;
    notifyListeners();
  }

  void setColor(String value) {
    color = value;
    notifyListeners();
  }

  void setDisabilityCategory(String value) {
    disabilityCategory = value;
    notifyListeners();
  }

  void setBirthDate(DateTime value) {
    birthDate = value;
    birthDateError = null;
    notifyListeners();
  }

  void setBirthTime(TimeOfDay value) {
    birthTime = value;
    notifyListeners();
  }

  void setOccupationType(String value) {
    occupationType = value;
    notifyListeners();
  }

  Map<String, dynamic> toJson() => {
    'maritalStatus': maritalStatus,
    'gender': gender,
    'manglik': manglik,
    'name': name.text,
    'fatherName': fatherName.text,
    'grandfatherName': grandfatherName.text,
    'address': address.text,
    'pinCode': pinCode.text,
    'tehsil': tehsil,
    'district': district,
    'state': state,
    'financialStatus': financialStatus.text,
    'religion': religion,
    'caste': caste,
    'gotra': gotra.text,
    'maternalGotra': maternalGotra.text,
    'birthDate': birthDate?.toIso8601String(),
    'birthPlace': birthPlace.text,
    'birthTime': birthTime == null
        ? null
        : '${birthTime!.hour.toString().padLeft(2, '0')}:${birthTime!.minute.toString().padLeft(2, '0')}',
    'parentOccupation': parentOccupation.text,
    'education': education.text,
    'height': '${heightFeet ?? ''} ft ${heightInches ?? ''} in',
    'weight': '${weight.text} kg',
    'color': color,
    'maternalAddress': maternalAddress.text,
    'maternalGrandfatherName': maternalGrandfatherName.text,
    'maternalUncleName': maternalUncleName.text,
    'mobile': mobile.text,
    'candidateAadhaar': candidateAadhaarNumber.text,
    'guardian': guardianName.text,
    'guardianRelation': guardianRelation.text,
    'guardianAadhaar': guardianAadhaarNumber.text,
    'disabilityCategory': disabilityCategory,
    'disabilityDetails': disabilityDetails.text,
    'sons': sons.text,
    'daughters': daughters.text,
    'occupationType': occupationType,
  };

  @override
  void dispose() {
    for (final c in [
      name,
      fatherName,
      grandfatherName,
      address,
      pinCode,
      financialStatus,
      gotra,
      maternalGotra,
      birthPlace,
      parentOccupation,
      education,
      weight,
      maternalAddress,
      maternalGrandfatherName,
      maternalUncleName,
      mobile,
      candidateAadhaarNumber,
      guardianName,
      guardianAadhaarNumber,
      guardianRelation,
      disabilityDetails,
      sons,
      daughters,
    ]) {
      c.dispose();
    }
    super.dispose();
  }
}

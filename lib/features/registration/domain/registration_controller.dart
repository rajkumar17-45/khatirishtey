import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/business/matching_rules.dart';
import '../../../core/models/location_master_data.dart';

class RegistrationController extends ChangeNotifier {
  RegistrationController({
    this.locationMasterData = LocationMasterData.empty,
    this.ageConfiguration,
    this.allowOfflineDemo = false,
  });

  final LocationMasterData locationMasterData;
  final RegistrationAgeConfiguration? ageConfiguration;
  final bool allowOfflineDemo;
  final formKey = GlobalKey<FormState>();

  int step = 0;

  // Common
  String? maritalStatus; // 'engagement' | 'remarriage' | 'natara'
  String? gender;
  String? manglik;
  String? state;
  String? tehsil;
  String? district;
  String? villageTownColony;
  String? city;
  String? disabilityCategory;
  String? color;
  DateTime? birthDate;
  TimeOfDay? birthTime;
  String? heightFeet;
  String? heightInches;
  String? occupationType; // only for remarriage

  XFile? passportPhoto;
  XFile? fullPhoto;

  // Text controllers
  final name = TextEditingController();
  final fatherName = TextEditingController();
  final motherName = TextEditingController();
  final grandfatherName = TextEditingController();
  final address = TextEditingController();
  final pinCode = TextEditingController();
  final financialStatus = TextEditingController();
  final religion = TextEditingController();
  final caste = TextEditingController();
  final applicantGotra = TextEditingController();
  final fatherGotra = TextEditingController();
  final motherGotra = TextEditingController();
  final birthPlace = TextEditingController();
  final fatherOccupation = TextEditingController();
  final motherOccupation = TextEditingController();
  final education = TextEditingController();
  final weight = TextEditingController();
  final maternalAddress = TextEditingController();
  final maternalGrandfatherName = TextEditingController();
  final maternalUncleName = TextEditingController();
  final mobile = TextEditingController();
  final disabilityDetails = TextEditingController();
  final sons = TextEditingController(text: '0');
  final daughters = TextEditingController(text: '0');

  bool get isEngagement => maritalStatus == 'engagement';
  bool get isRemarriage => maritalStatus == 'remarriage';
  bool get isNatara => maritalStatus == 'natara';
  bool get isRemarriageOrNatara => isRemarriage || isNatara;

  bool get isAdult {
    if (birthDate == null) return false;
    if (allowOfflineDemo) return true;
    return MatchingRules.isRegistrationAgeValid(
      birthDate!,
      configuration: ageConfiguration,
    );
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
      } else if (manglik == null) {
        stepErrorKey = 'manglik_error';
      }
    } else if (step == 1) {
      // With no approved master data, keep the form navigable so users can
      // review their other details. This does not accept or submit a location;
      // registration remains gated until configured location data is loaded.
      if (locationMasterData.states.isNotEmpty) {
        if (state == null) {
          stepErrorKey = 'select_state';
        } else if (district == null) {
          stepErrorKey = 'select_district';
        } else if (tehsil == null) {
          stepErrorKey = 'select_tehsil';
        }
      }
    } else if (step == 2) {
      if (birthDate == null) {
        stepErrorKey = 'birth_date_error';
      } else if (!allowOfflineDemo && ageConfiguration?.isValid != true) {
        birthDateErrorKey = 'registration_configuration_unavailable';
        birthDateError = birthDateErrorKey;
        stepErrorKey = birthDateErrorKey;
      } else if (!isAdult) {
        birthDateErrorKey = 'adult_error';
        birthDateError = birthDateErrorKey;
        stepErrorKey = birthDateErrorKey;
      } else if (isEngagement && birthTime == null) {
        stepErrorKey = 'birth_time_error';
      }
    } else if (step == 3) {
      if (heightFeet == null) {
        stepErrorKey = 'height_feet_error';
      } else if (heightInches == null) {
        stepErrorKey = 'height_inches_error';
      }
    } else if (step == 4) {
      if (!allowOfflineDemo && ageConfiguration?.isValid != true) {
        stepErrorKey = 'registration_configuration_unavailable';
      } else if (!allowOfflineDemo && !locationMasterData.isConfigured) {
        stepErrorKey = 'location_data_unconfigured';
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
  String? birthDateError;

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

  void setState(String? value) {
    state = value;
    district = null;
    tehsil = null;
    city = null;
    villageTownColony = null;
    notifyListeners();
  }

  void setDistrict(String? value) {
    district = value;
    tehsil = null;
    city = null;
    villageTownColony = null;
    notifyListeners();
  }

  void setCity(String? value) {
    city = value;
    villageTownColony = null;
    notifyListeners();
  }

  void setVillageTownColony(String? value) {
    villageTownColony = value;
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
    'motherName': motherName.text,
    'grandfatherName': grandfatherName.text,
    'address': address.text,
    'villageTownColony': villageTownColony,
    'city': city,
    'pinCode': pinCode.text,
    'tehsil': tehsil,
    'district': district,
    'state': state,
    'financialStatus': financialStatus.text,
    'religion': religion.text,
    'caste': caste.text,
    'applicantGotra': applicantGotra.text,
    'fatherGotra': fatherGotra.text,
    'motherGotra': motherGotra.text,
    'birthDate': birthDate?.toIso8601String(),
    'birthPlace': birthPlace.text,
    'birthTime': birthTime == null
        ? null
        : '${birthTime!.hour.toString().padLeft(2, '0')}:${birthTime!.minute.toString().padLeft(2, '0')}',
    'fatherOccupation': fatherOccupation.text,
    'motherOccupation': motherOccupation.text,
    'education': education.text,
    'height': '${heightFeet ?? ''} ft ${heightInches ?? ''} in',
    'weight': '${weight.text} kg',
    'color': color,
    'maternalAddress': maternalAddress.text,
    'maternalGrandfatherName': maternalGrandfatherName.text,
    'maternalUncleName': maternalUncleName.text,
    'mobile': mobile.text,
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
      motherName,
      grandfatherName,
      address,
      pinCode,
      financialStatus,
      religion,
      caste,
      applicantGotra,
      fatherGotra,
      motherGotra,
      birthPlace,
      fatherOccupation,
      motherOccupation,
      education,
      weight,
      maternalAddress,
      maternalGrandfatherName,
      maternalUncleName,
      mobile,
      disabilityDetails,
      sons,
      daughters,
    ]) {
      c.dispose();
    }
    super.dispose();
  }
}

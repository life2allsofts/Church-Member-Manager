// lib/models/member.dart
class Member {
  int? id;
  String title;
  String firstName;
  String middleName;
  String lastName;
  String gender;
  DateTime? dateOfBirth;
  String placeOfBirth;
  String phoneNumber;
  String email;
  String membershipType;
  String maritalStatus;
  String addressLine1;
  String gpsAddress;
  String hometown;
  String streetName;
  String apartmentNo;
  String city;
  String postalCode;
  String nationality;
  String countryOfBirth;
  String familyMemberName;
  String relationship;
  String residentialAddress;
  String telephone;
  String locality;
  String emailAddress;
  String landmark;
  String holyGhostBaptism;
  DateTime? dateOfHolySpiritBaptism;
  String waterBaptism;
  DateTime? dateOfBaptism;
  DateTime? dateOfConversion;
  String formerChurch;
  DateTime? dateOfJoiningUs;
  String placeOfBaptism;
  String officiatingMinisterBaptism;
  String officiatingMinisterDistrict;
  String communicant;
  String positionInChurch;
  String rolesPlayed;
  String otherAppointments;
  String ministry;
  String zone;
  String occupation;
  String humStatus;
  String levelOfEducation;
  String schoolName;
  String locationOfSchool;
  String isEntrepreneur;
  String isRetired;
  DateTime? dateOfRetirement;
  String hasDisability;
  String disabilityNature;
  String assistiveDevice;
  String royal;
  String royalStatus;
  String traditionalArea;
  String yearAppointed;
  String parentGuardianName;
  String parentGuardianContact;
  String dedicated;
  DateTime? dedicationDate;
  String officiatingMinisterDedication;
  String churchDedication;

  Member({
    this.id,
    required this.title,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.gender,
    this.dateOfBirth,
    required this.placeOfBirth,
    required this.phoneNumber,
    required this.email,
    required this.membershipType,
    required this.maritalStatus,
    required this.addressLine1,
    required this.gpsAddress,
    required this.hometown,
    required this.streetName,
    required this.apartmentNo,
    required this.city,
    required this.postalCode,
    required this.nationality,
    required this.countryOfBirth,
    required this.familyMemberName,
    required this.relationship,
    required this.residentialAddress,
    required this.telephone,
    required this.locality,
    required this.emailAddress,
    required this.landmark,
    required this.holyGhostBaptism,
    this.dateOfHolySpiritBaptism,
    required this.waterBaptism,
    this.dateOfBaptism,
    this.dateOfConversion,
    required this.formerChurch,
    this.dateOfJoiningUs,
    required this.placeOfBaptism,
    required this.officiatingMinisterBaptism,
    required this.officiatingMinisterDistrict,
    required this.communicant,
    required this.positionInChurch,
    required this.rolesPlayed,
    required this.otherAppointments,
    required this.ministry,
    required this.zone,
    required this.occupation,
    required this.humStatus,
    required this.levelOfEducation,
    required this.schoolName,
    required this.locationOfSchool,
    required this.isEntrepreneur,
    required this.isRetired,
    this.dateOfRetirement,
    required this.hasDisability,
    required this.disabilityNature,
    required this.assistiveDevice,
    required this.royal,
    required this.royalStatus,
    required this.traditionalArea,
    required this.yearAppointed,
    required this.parentGuardianName,
    required this.parentGuardianContact,
    required this.dedicated,
    this.dedicationDate,
    required this.officiatingMinisterDedication,
    required this.churchDedication,
  });

  String get fullName => '$firstName $lastName'.trim();
  String get fullNameWithTitle => '$title $fullName'.trim();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'gender': gender,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'placeOfBirth': placeOfBirth,
      'phoneNumber': phoneNumber,
      'email': email,
      'membershipType': membershipType,
      'maritalStatus': maritalStatus,
      'addressLine1': addressLine1,
      'gpsAddress': gpsAddress,
      'hometown': hometown,
      'streetName': streetName,
      'apartmentNo': apartmentNo,
      'city': city,
      'postalCode': postalCode,
      'nationality': nationality,
      'countryOfBirth': countryOfBirth,
      'familyMemberName': familyMemberName,
      'relationship': relationship,
      'residentialAddress': residentialAddress,
      'telephone': telephone,
      'locality': locality,
      'emailAddress': emailAddress,
      'landmark': landmark,
      'holyGhostBaptism': holyGhostBaptism,
      'dateOfHolySpiritBaptism': dateOfHolySpiritBaptism?.toIso8601String(),
      'waterBaptism': waterBaptism,
      'dateOfBaptism': dateOfBaptism?.toIso8601String(),
      'dateOfConversion': dateOfConversion?.toIso8601String(),
      'formerChurch': formerChurch,
      'dateOfJoiningUs': dateOfJoiningUs?.toIso8601String(),
      'placeOfBaptism': placeOfBaptism,
      'officiatingMinisterBaptism': officiatingMinisterBaptism,
      'officiatingMinisterDistrict': officiatingMinisterDistrict,
      'communicant': communicant,
      'positionInChurch': positionInChurch,
      'rolesPlayed': rolesPlayed,
      'otherAppointments': otherAppointments,
      'ministry': ministry,
      'zone': zone,
      'occupation': occupation,
      'humStatus': humStatus,
      'levelOfEducation': levelOfEducation,
      'schoolName': schoolName,
      'locationOfSchool': locationOfSchool,
      'isEntrepreneur': isEntrepreneur,
      'isRetired': isRetired,
      'dateOfRetirement': dateOfRetirement?.toIso8601String(),
      'hasDisability': hasDisability,
      'disabilityNature': disabilityNature,
      'assistiveDevice': assistiveDevice,
      'royal': royal,
      'royalStatus': royalStatus,
      'traditionalArea': traditionalArea,
      'yearAppointed': yearAppointed,
      'parentGuardianName': parentGuardianName,
      'parentGuardianContact': parentGuardianContact,
      'dedicated': dedicated,
      'dedicationDate': dedicationDate?.toIso8601String(),
      'officiatingMinisterDedication': officiatingMinisterDedication,
      'churchDedication': churchDedication,
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'],
      title: map['title'] ?? '',
      firstName: map['firstName'] ?? '',
      middleName: map['middleName'] ?? '',
      lastName: map['lastName'] ?? '',
      gender: map['gender'] ?? '',
      dateOfBirth: map['dateOfBirth'] != null ? DateTime.parse(map['dateOfBirth']) : null,
      placeOfBirth: map['placeOfBirth'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      email: map['email'] ?? '',
      membershipType: map['membershipType'] ?? '',
      maritalStatus: map['maritalStatus'] ?? '',
      addressLine1: map['addressLine1'] ?? '',
      gpsAddress: map['gpsAddress'] ?? '',
      hometown: map['hometown'] ?? '',
      streetName: map['streetName'] ?? '',
      apartmentNo: map['apartmentNo'] ?? '',
      city: map['city'] ?? '',
      postalCode: map['postalCode'] ?? '',
      nationality: map['nationality'] ?? '',
      countryOfBirth: map['countryOfBirth'] ?? '',
      familyMemberName: map['familyMemberName'] ?? '',
      relationship: map['relationship'] ?? '',
      residentialAddress: map['residentialAddress'] ?? '',
      telephone: map['telephone'] ?? '',
      locality: map['locality'] ?? '',
      emailAddress: map['emailAddress'] ?? '',
      landmark: map['landmark'] ?? '',
      holyGhostBaptism: map['holyGhostBaptism'] ?? '',
      dateOfHolySpiritBaptism: map['dateOfHolySpiritBaptism'] != null ? DateTime.parse(map['dateOfHolySpiritBaptism']) : null,
      waterBaptism: map['waterBaptism'] ?? '',
      dateOfBaptism: map['dateOfBaptism'] != null ? DateTime.parse(map['dateOfBaptism']) : null,
      dateOfConversion: map['dateOfConversion'] != null ? DateTime.parse(map['dateOfConversion']) : null,
      formerChurch: map['formerChurch'] ?? '',
      dateOfJoiningUs: map['dateOfJoiningUs'] != null ? DateTime.parse(map['dateOfJoiningUs']) : null,
      placeOfBaptism: map['placeOfBaptism'] ?? '',
      officiatingMinisterBaptism: map['officiatingMinisterBaptism'] ?? '',
      officiatingMinisterDistrict: map['officiatingMinisterDistrict'] ?? '',
      communicant: map['communicant'] ?? '',
      positionInChurch: map['positionInChurch'] ?? '',
      rolesPlayed: map['rolesPlayed'] ?? '',
      otherAppointments: map['otherAppointments'] ?? '',
      ministry: map['ministry'] ?? '',
      zone: map['zone'] ?? '',
      occupation: map['occupation'] ?? '',
      humStatus: map['humStatus'] ?? '',
      levelOfEducation: map['levelOfEducation'] ?? '',
      schoolName: map['schoolName'] ?? '',
      locationOfSchool: map['locationOfSchool'] ?? '',
      isEntrepreneur: map['isEntrepreneur'] ?? '',
      isRetired: map['isRetired'] ?? '',
      dateOfRetirement: map['dateOfRetirement'] != null ? DateTime.parse(map['dateOfRetirement']) : null,
      hasDisability: map['hasDisability'] ?? '',
      disabilityNature: map['disabilityNature'] ?? '',
      assistiveDevice: map['assistiveDevice'] ?? '',
      royal: map['royal'] ?? '',
      royalStatus: map['royalStatus'] ?? '',
      traditionalArea: map['traditionalArea'] ?? '',
      yearAppointed: map['yearAppointed'] ?? '',
      parentGuardianName: map['parentGuardianName'] ?? '',
      parentGuardianContact: map['parentGuardianContact'] ?? '',
      dedicated: map['dedicated'] ?? '',
      dedicationDate: map['dedicationDate'] != null ? DateTime.parse(map['dedicationDate']) : null,
      officiatingMinisterDedication: map['officiatingMinisterDedication'] ?? '',
      churchDedication: map['churchDedication'] ?? '',
    );
  }
}
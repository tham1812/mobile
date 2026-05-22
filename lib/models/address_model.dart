class AddressModel {
  late int? _id;
  late String? _contactPersonName;
  late String? _contactPersonNumber;
  late String _address;
  late double _latitude;
  late double _longitude;

  AddressModel({
    id,
    contactPersonName,
    contactPersonNumber,
    address,
    latitude,  
    longitude,
  }) {
    _id = id;
    _contactPersonName = contactPersonName;
    _contactPersonNumber = contactPersonNumber;
    _address = address;
    _latitude = latitude;
    _longitude = longitude;
  }
  String get address => _address;
  String? get contactPersonName => _contactPersonName;
  String? get contactPersonNumber => _contactPersonNumber;
  double get latitude => _latitude;
  double get longitude => _longitude;
  
  AddressModel.fromJson(Map<String, dynamic> json) {
    _id = json['id'];
    _contactPersonName = json['contact_person_name']??"";
    _contactPersonNumber = json['contact_person_number']??"";
    _address = json['address'];
    _latitude = json['latitude'];
    _longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this._id;
    data['contact_person_name'] = this._contactPersonName;
    data['contact_person_number'] = this._contactPersonNumber;
    data['address'] = this._address;
    data['latitude'] = this._latitude;
    data['longitude'] = this._longitude;
    return data;
  }
}
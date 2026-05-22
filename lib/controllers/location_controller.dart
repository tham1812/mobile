import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_application/data/api/api_checker.dart';
import 'package:flutter_application/data/repository/location_repo.dart';
import 'package:flutter_application/models/address_model.dart';
import 'package:flutter_application/models/response_model.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_webservice/places.dart';

class LocationController extends GetxController implements GetxService {
  LocationRepo locationRepo;
  LocationController({required this.locationRepo});
  bool _loading = false;
  Position? _position;
  late Position _pickPosition;
  Placemark _placemark = Placemark();
  Placemark _pickPlacemark = Placemark();
  Placemark get placemark => _placemark;
  Placemark get pickPlacemark => _pickPlacemark;
  List<AddressModel> _addressList = [];
  List<AddressModel> get addressList => _addressList;
  List<AddressModel> get allAddressList => _allAddressList;
  late List<AddressModel> _allAddressList;

  late GoogleMapController _mapController;
  GoogleMapController get mapController => _mapController;
  bool _updateAddressData = true;
  bool _changeAddress = true;

  bool get loading => _loading;
  Position? get position => _position;
  Position get pickPosition => _pickPosition;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _inZone = false;
  bool get inZone => _inZone;

  bool _buttonDisabled = true;
  bool get buttonDisabled => _buttonDisabled;

  List<Prediction> _predictionList = [];
  List<Prediction> get predictionList => _predictionList;

  Future<void> getCurrentLocation(
    bool fromAddress, {
    required GoogleMapController mapController,
    LatLng? defaultLatLng,
    bool notify = true,
  }) async {
    _loading = true;
    if (notify) {
      update();
    }
    AddressModel _addressModel;
    late Position _myPosition;
    Position _test;

    Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best)
        .then((Position position) async {
          _myPosition = position;
          if (fromAddress) {
            _position = _myPosition;
          } else {
            _pickPosition = _myPosition;
          }
          mapController.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: LatLng(_myPosition.latitude, _myPosition.longitude),
                zoom: 17,
              ),
            ),
          );
          Placemark _myPlacemark;
          try {
            if (!GetPlatform.isWeb) {
              List<Placemark> placemarks = await placemarkFromCoordinates(
                _myPosition.latitude,
                _myPosition.longitude,
              );
              _myPlacemark = placemarks.first;
            } else {
              String _address = await getAddressFromGeocode(
                LatLng(_myPosition.latitude, _myPosition.longitude),
              );
              _myPlacemark = Placemark(
                name: _address,
                locality: '',
                postalCode: '',
                country: '',
              );
            }
          } catch (e) {
            String _address = await getAddressFromGeocode(
              LatLng(_myPosition.latitude, _myPosition.longitude),
            );
            _myPlacemark = Placemark(
              name: _address,
              locality: '',
              postalCode: '',
              country: '',
            );
          }
          fromAddress
              ? _placemark = _myPlacemark
              : _pickPlacemark = _myPlacemark;
          _addressModel = AddressModel(
            latitude: _myPosition.latitude.toString(),
            longitude: _myPosition.longitude.toString(),
            address:
                '${_myPlacemark.name ?? ''} ${_myPlacemark.locality ?? ''} ${_myPlacemark.postalCode ?? ''} ${_myPlacemark.country ?? ''}',
          );
          _loading = false;
          update();
        })
        .catchError((e) {
          _myPosition = Position(
            longitude: defaultLatLng != null
                ? defaultLatLng.longitude
                : double.parse(
                    locationRepo.getUserAddress().isNotEmpty
                        ? jsonDecode(locationRepo.getUserAddress())['longitude']
                        : '0',
                  ),
            latitude: defaultLatLng != null
                ? defaultLatLng.latitude
                : double.parse(
                    locationRepo.getUserAddress().isNotEmpty
                        ? jsonDecode(locationRepo.getUserAddress())['latitude']
                        : '0',
                  ),
            timestamp: DateTime.now(),
            accuracy: 1,
            altitude: 1,
            altitudeAccuracy: 0.0,
            heading: 1,
            headingAccuracy: 0.0,
            speed: 1,
            speedAccuracy: 0.0,
          );
          // Nếu xảy ra lỗi khi lấy vị trí, đảm bảo tắt trạng thái loading
          _loading = false;
          update();
        });
  }

  void setMapController(GoogleMapController mapController) {
    _mapController = mapController;
  }

  void updatePosition(CameraPosition position, bool fromAddress) async {
    if (_updateAddressData) {
      _loading = true;
      update();
      try {
        if (fromAddress) {
          _position = Position(
            latitude: position.target.latitude,
            longitude: position.target.longitude,
            timestamp: DateTime.now(),
            accuracy: 0.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          );
        } else {
          _pickPosition = Position(
            latitude: position.target.latitude,
            longitude: position.target.longitude,
            timestamp: DateTime.now(),
            accuracy: 0.0,
            altitude: 0.0,
            altitudeAccuracy: 0.0,
            heading: 0.0,
            headingAccuracy: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
          );
        }
        ResponseModel _responseModel = await getZone(
          position.target.latitude.toString(),
          position.target.longitude.toString(),
          false,
        );
        _buttonDisabled = !_responseModel.isSuccess;
        if (_changeAddress) {
          String _address = await getAddressFromGeocode(
            LatLng(position.target.latitude, position.target.longitude),
          );
          fromAddress
              ? _placemark = Placemark(name: _address)
              : _pickPlacemark = Placemark(name: _address);
        }
      } catch (e) {
      } finally {
        _loading = false;
        update();
      }
    }
  }

  // Future<String> getAddressFromGeocode(LatLng latLng) async {
  //   String _address = "";
  //   Response response = await locationRepo.getAddressFromGeocode(latLng);
  //   if (response.body['status'] == 'OK') {
  //     _address = response.body['results'][0]['formatted_address'].toString();
  //   } else {
  //     print("Error getting the google api: ${response.statusCode}");
  //   }
  //   update();
  //   return _address;
  // }

  Future<String> getAddressFromGeocode(LatLng latLng) async {
    Response response = await locationRepo.getAddressFromGeocode(latLng);

    if (response.statusCode == 200 &&
        response.body != null &&
        response.body['status'] == 'OK' &&
        response.body['results'] != null &&
        response.body['results'].isNotEmpty) {
      return response.body['results'][0]['formatted_address'].toString();
    } else {
      print("❌ Lỗi geocode: ${response.body}");
      return "Không xác định"; // 👈 QUAN TRỌNG (tránh bị rỗng)
    }
  }

  late Map<String, dynamic> _getAddress;
  Map get getAddress => _getAddress;

  AddressModel getUserAddress() {
    late AddressModel _addressModel;
    _getAddress = jsonDecode(locationRepo.getUserAddress());
    try {
      _addressModel = AddressModel.fromJson(
        jsonDecode(locationRepo.getUserAddress()),
      );
    } catch (e) {}
    return _addressModel;
  }

  Future<ResponseModel> addAddress(AddressModel addressModel) async {
    _loading = true;
    update();
    Response response = await locationRepo.AddAddress(addressModel);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      getAddressList();
      String message = response.body['message'];
      responseModel = ResponseModel(true, message);
      saveUserAddress(addressModel);
    } else {
      print("couldn't save the address");
      responseModel = ResponseModel(false, response.statusText!);
    }
    // đảm bảo tắt loading trước khi trả về
    _loading = false;
    update();
    return responseModel;
  }

  Future<void> getAddressList() async {
    Response response = await locationRepo.getAllAddress();
    if (response.statusCode == 200) {
      _addressList = [];
      _allAddressList = [];
      response.body.forEach((address) {
        _addressList.add(AddressModel.fromJson(address));
        _allAddressList.add(AddressModel.fromJson(address));
      });
    } else {
      _addressList = [];
      _allAddressList = [];
    }
    update();
  }

  Future<bool> saveUserAddress(AddressModel addressModel) async {
    String userAddress = jsonEncode(addressModel.toJson());
    return await locationRepo.saveSaveAddress(userAddress);
  }

  void clearAddressList() {
    _addressList = [];
    _allAddressList = [];
    update();
  }

  String getUserAddressFromLocalStorage() {
    return locationRepo.getUserAddress();
  }

  void setAddAddressData() {
    _position = _pickPosition;
    _placemark = _pickPlacemark;
    _updateAddressData = false;
    update();
  }

  void setUpdateAddressData(bool enabled) {
    _updateAddressData = enabled;
    if (enabled) {
      _changeAddress = true;
    }
    update();
  }

  Future<ResponseModel> getZone(String lat, String lng, bool markerLoad) async {
    late ResponseModel _responseModel;
    if (markerLoad) {
      _loading = true;
    } else {
      _isLoading = true;
    }
    update();
    Response response = await locationRepo.getZone(lat, lng);
    if (response.statusCode == 200) {
      _inZone = true;
      _responseModel = ResponseModel(true, response.body['zone_id'].toString());
    } else {
      _inZone = false;
      _responseModel = ResponseModel(true, response.statusText!);
    }
    if (markerLoad) {
      _loading = false;
    } else {
      _isLoading = false;
    }
    print("code is" + response.statusCode.toString());
    update();
    return _responseModel;
  }

  Future<List<Prediction>> searchLocation(
    BuildContext context,
    String text,
  ) async {
    if (text.isNotEmpty) {
      Response response = await locationRepo.searchLocation(text);
      if (response.statusCode == 200 && response.body['status'] == 'OK') {
        _predictionList = [];
        response.body['predictions'].forEach(
          (prediction) => _predictionList.add(Prediction.fromJson(prediction)),
        );
        //update();
      } else {
        ApiChecker.checkApi(response);
      }
    }
    return _predictionList;
  }

  setLocation(
    String placeId,
    String address,
    GoogleMapController mapController,
  ) async {
    _loading = true;
    update();
    Response response = await locationRepo.setLocation(placeId);
    if (response.statusCode == 200 && response.body != null) {
      try {
        // Backend may return {'status':'OK','result':{...}}
        final body = response.body;
        final result = body['result'] ?? body;
        final geo = result['geometry'] ?? {};
        final loc = geo['location'] ?? {};
        final lat = double.parse(loc['lat'].toString());
        final lng = double.parse(loc['lng'].toString());
        _pickPosition = Position(
          latitude: lat,
          longitude: lng,
          timestamp: DateTime.now(),
          accuracy: 1,
          altitude: 1,
          altitudeAccuracy: 0.0,
          heading: 1,
          headingAccuracy: 0.0,
          speed: 1,
          speedAccuracy: 1,
        );
        _pickPlacemark = Placemark(name: address);
      } catch (e) {
        ApiChecker.checkApi(response);
        _loading = false;
        update();
        return;
      }
    } else {
      ApiChecker.checkApi(response);
      _loading = false;
      update();
      return;
    }
    _changeAddress = false;

    _loading = false;
    update();
  }
}

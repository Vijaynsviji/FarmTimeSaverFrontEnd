import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'package:call_log/call_log.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background/flutter_background.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;


import '../marketplace/productClass.dart';



class Authentication extends ChangeNotifier {

  StreamSubscription<Position>? _positionStreamSubscription;

  //user Details
  var User = {'UserToken':null,'UserEmail':'','isDoc':false,'isProfileComplete':false};
  var bookingDetails = {};
  bool appointmentBooked = false;
  //location details
  bool isLocationPermission = false;
  //Doctor List
  List doctorList = [];

  //product details
  bool isProductFetched = false;
  int activeIndex = 0;
  List<Product> productList = [];

  void setActiveIndex(int index) {
    activeIndex = index;
    notifyListeners(); // Notify UI to update category highlight
  }



  //doctor details
  bool appointmentFetched = false;
  var appointmentList = {};
  double? doctorLat;
  double? doctorLong;



  //server details
  // final String urlString = 'https://coyote-above-gopher.ngrok-free.app';
  // final String urlString =  'http://192.168.0.104:8080';
  // final String urlString = 'http://192.168.0.101:8080';
  // final String urlString =  'http://192.168.43.221:8080';
  final String urlString = 'http://192.168.0.185:8080';
  //local storage
  final _box = Hive.box('Token');


  //get token from the hive.
  void loadToken(){
    User['UserToken'] = _box.get('token');
  }


  //adding new Token into the box.
  void putToken(String token){
    _box.put('token', token);
  }


  void deleteToken(){
    //if the user is doctor i need to hit http request.
    if(User['isDoc'] as bool){
        logout();
    }

    //when the user logout. delete the token.
    _box.delete('token');

    //reset the User dict to normal
    User = {'UserToken':null,'UserEmail':'','isDoc':false,'isProfileComplete':false};
    isLocationPermission= false;
    appointmentBooked = false;
    bookingDetails = {};
    doctorList = [];

    int activeIndex = 0;
    List productList = [];


    //reset the doctor
    appointmentFetched = false;
    appointmentList = {};
    _positionStreamSubscription?.cancel();
    notifyListeners();
  }

  //update locationPermission
  void updateLocationPermission(bool isOn){
    isLocationPermission = isOn;
    notifyListeners();
  }
  
  //update doctorList
  void updateDoctorList(List docList){
    doctorList = docList;
    notifyListeners();
  }


  //Hit Http Request for the Login Url
  Future<String> login(String email, String password) async {

    print(urlString);
    //Login url
    final url = Uri.parse(urlString + '/login');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json', // Important for Flask to parse JSON
        },
        body: jsonEncode({
          'email': email,
          'password': password,
          // Add any other data you want to send in the body
        }),
      );
      final jsonMsg = json.decode(response.body);
      if(response.statusCode == 200) {
        putToken(jsonMsg['token']);
        User['UserToken'] = jsonMsg['token'];
        User['UserEmail'] = jsonMsg['User'].toString();
        User['isProfileComplete'] = jsonMsg['isProfileComplete'];
        User['isDoc'] = jsonMsg['isDoc'];
        return 'true';
      }
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Login failed! Please try again.";
    }
  }


  //Hit Http Request for the SignUp Url.
  Future<String> signup(String name,String email, String password,bool isDoctor) async {
    final url = Uri.parse(urlString+'/signup');

    try {
       final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json', // Important for Flask to parse JSON
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'isDoctor': isDoctor,
          // Add any other data you want to send in the body
        }),
      );
      final jsonMsg = json.decode(response.body);


      if(response.statusCode == 200) return "true";
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return 'signup failed! Please try again.';
    }
  }



  //Hit Http Request for the Doctor logout.
  Future<void> logout() async{
    final url = Uri.parse(urlString + '/logoutDoc');

    try {
      _positionStreamSubscription?.cancel();
      await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",
          // Important for Flask to parse JSON
        },
      );
    }
    catch(e){
      print(e);
    }
  }
  
  //verifying  the token.
  Future<bool> verifyToken() async{
    final url = Uri.parse(urlString+'/validateToken');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",
          // Important for Flask to parse JSON
        },
      );
      final jsonMsg = json.decode(response.body);
      if(response.statusCode==200){
        User['UserEmail'] = jsonMsg['User']['email'].toString();
        User['isDoc'] = jsonMsg['User']['isDoc'];
        User['isProfileComplete'] = jsonMsg['User']['isProfileComplete'];
        return true;
      }
      return false;
    }
    catch(e){
      print(e);
      return false;
    }
  }


  //updating User profile with phone number and language.
  Future<String> updateUserProfile  (String phoneNumber,String language) async{
    final url = Uri.parse(urlString + '/compelteUserProfile');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
        body: jsonEncode({
          'phoneNumber': phoneNumber,
          'language': language,
          // Add any other data you want to send in the body
        }),
      );
      final jsonMsg = json.decode(response.body);
      if(response.statusCode == 200) {
        User['isProfileComplete'] = true;
        notifyListeners();
        return 'true';
      }
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Update failed";
    }
  }

  //updating User profile with phone number and language.
  Future<String> updateDoctorProfile  (String phoneNumber) async{
    final url = Uri.parse(urlString + '/compelteUserProfile');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
        body: jsonEncode({
          'phoneNumber': phoneNumber,
          // Add any other data you want to send in the body
        }),
      );
      final jsonMsg = json.decode(response.body);
      if(response.statusCode == 200) {
        User['isProfileComplete'] = true;
        notifyListeners();
        return 'true';
      }
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Update failed";
    }
  }

  //update the Location both user and doctor
  Future<String> updateLocation (String long,String lat) async{
    final url = Uri.parse(urlString + '/updateLocation');
    try{
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
        body: jsonEncode({
          'lat': lat,
          'long': long,
          // Add any other data you want to send in the body
        }),
      );
      if(response.statusCode==200){
        updateLocationPermission(true);
        return "Location Updated Succesfully";
      }
      return "Unable to update Location";
    }
    catch(e){
      return "Unable to update Location";
    }
  }

  //get the doctor list
  Future<void> getDoctorList(int distance) async{
    final url = Uri.parse('$urlString/getDocList/${distance}');
    try{
      final response = await http.post(
          url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",
        },
      );
      final jsonMsg = json.decode(response.body);
         if(response.statusCode==200){
           updateDoctorList(jsonMsg['doctors']);
         }
    }
    catch(e){
      print(e);
    }
  }


  //location updation
  Future<void> trackDoctor() async {
    // making this background process to run if the app is minimized.

      //   const androidConfig = FlutterBackgroundAndroidConfig(
      //   notificationTitle: "Location Tracking",
      //   notificationText: "Your location is being tracked in the background.",
      //   enableWifiLock: true,
      // );
      // bool hasPermissions = await FlutterBackground.initialize(
      //     androidConfig: androidConfig);
      // if (hasPermissions) {
      //   FlutterBackground.enableBackgroundExecution();
      // }


      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      );
      _positionStreamSubscription = await Geolocator.getPositionStream(locationSettings: locationSettings).listen(
              (Position pos) async {
                doctorLat = pos.latitude.toDouble();
                doctorLong = pos.longitude.toDouble();
            await updateLocation(
              pos.longitude.toString(),
              pos.latitude.toString(),
            );
          });
    }



    // ReceivePort rc = ReceivePort();
    // await Isolate.spawn(_locationTrackingOfDoctor, rc.sendPort);
    // rc.listen((lc){
    //   updateLocation(lc.latitude, lc.longtitude);
    // });



  //booking an appointment.
  Future<String> bookAppointment(doctor_id) async{
    final url = Uri.parse('$urlString/bookappointment/${doctor_id}');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
      );
      final jsonMsg = json.decode(response.body);

      //try to get the details..
      fetchAppointmentDetails();
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Unable to book";
    }
  }



  //fetch appointment details
  Future<String> fetchAppointmentDetails() async{
    final url = Uri.parse(urlString + '/fetchAppointment');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
      );
      final jsonMsg = json.decode(response.body);
      if(response.statusCode == 200 || response.statusCode==400) {
        if(User['isDoc']==false){
          if(response.statusCode==200) appointmentBooked = true;
          if(response.statusCode==400) appointmentBooked = false;
          bookingDetails  = jsonMsg['details'];
        }
        else {
          appointmentFetched = true;
          appointmentList = jsonMsg['details'];
          var sortedEntries = appointmentList.entries.toList()
            ..sort((a, b) => a.value["distance"].compareTo(b.value["distance"]));

          appointmentList = {
            for (var entry in sortedEntries) entry.key: entry.value
          };
        }
      }
      notifyListeners();
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Unable to book";
    }
  }

  //cancel appointment
  Future<String> cancleAppointment(appointmentId) async{
    final url = Uri.parse('${urlString}/cancleAppointment/${appointmentId}');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
      );
      final jsonMsg = json.decode(response.body);
      if(response.statusCode == 200) {
        fetchAppointmentDetails();
      }
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Unable to book";
    }
  }

  //adding the offline user
  Future<String> addOfflineUser(String userName,String phoneNumber,String language) async{
    final url = Uri.parse('${urlString}/addOfflineUser');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
        body: jsonEncode({
          'userName': userName,
          'phoneNumber': phoneNumber,
          'language': language,
          'lat': doctorLat,
          'long': doctorLong,
        }),
      );
      final jsonMsg = json.decode(response.body);
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Unable to book";
    }
  }

  //fetching the product list
  Future<String> fetchProductList(String searchString) async{
    final url = Uri.parse('${urlString}/getProducts');

    try{
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
          body: jsonEncode({ 'search': searchString}),
      );
      final jsonMsg = json.decode(response.body);
      if(response.statusCode == 200){
        productList = parseProducts(jsonMsg['products']);
      }
      notifyListeners();
      return jsonMsg['message'];
  }catch(e){
      print(e);
      return "Unable to fetch";
    }
    }

  List<Product> parseProducts(List<dynamic> jsonList) {
    return jsonList.map((json) => Product.fromJson(json)).toList();
  }

  //fetching the product List for the search Results
  Future<List<Product>> searchProductList(String searchString) async{
    final url = Uri.parse('${urlString}/getProducts');

    try{
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
        body: jsonEncode({ 'search': searchString}),
      );
      final jsonMsg = json.decode(response.body);
      return parseProducts(jsonMsg['products']);
    }catch(e){
      print(e);
      return [];
    }
  }


  Future<void> getCallLogs() async {
    final recievePort = ReceivePort();
    Timer.periodic(Duration(seconds: 30), (Timer timer)async {
      var now = DateTime.now();

      int from = now.subtract(Duration(seconds: 30)).millisecondsSinceEpoch;
      int to = now.millisecondsSinceEpoch;

      Iterable<CallLogEntry> entries1 = await CallLog.query(
        dateFrom: from,
        dateTo: to,
        type: CallType.missed,
      );
      for(var entry in entries1){
        print(entry.name);
        print(entry.number);
        var msg = bookOfflineAppointment(entry.number);
        print(msg);
      }
    });
  }

  Future<String> bookOfflineAppointment(userNumber) async{
    final url = Uri.parse('$urlString/bookOfflineAppointment');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': "Bearer ${User['UserToken']}",// Important for Flask to parse JSON
        },
        body: jsonEncode({
          'phoneNumber': userNumber,
          // Add any other data you want to send in the body
        })
      );
      final jsonMsg = json.decode(response.body);

      //try to get the details..
      fetchAppointmentDetails();
      return jsonMsg['message'];
    }
    catch (e) {
      print(e);
      return "Unable to book";
    }
  }

}





// class LocationClass{
//   String latitude;
//   String longitude;
//
//   LocationClass(this.latitude,this.longitude);
// }
//
// _locationTrackingOfDoctor(SendPort sp) async {
//   const LocationSettings locationSettings = LocationSettings(
//     accuracy: LocationAccuracy.high,
//     distanceFilter: 1,
//   );
//   await Geolocator.getPositionStream(locationSettings: locationSettings).listen(
//           (Position pos) async {
//           sp.send(LocationClass(pos.latitude.toString(),pos.longitude.toString()));
//           });
// }
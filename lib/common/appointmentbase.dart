import 'dart:async';
import 'package:farmtimesaver/DoctorUI/appointmentlist.dart';
import 'package:farmtimesaver/UserUi/bookingpage.dart';
import 'package:farmtimesaver/http/loginauth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../utils/userinputform.dart';

class Appointmentbase extends StatefulWidget{

  @override
  State<Appointmentbase> createState() => _Appointmentbase();
}

class _Appointmentbase extends State<Appointmentbase> {

  //variables
  bool _isLoading=false;
  bool hasPermissions = false;


  // when widget build check wether the location permission is given or not.
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _initializeBackgroundExecution();
    if(!Provider.of<Authentication>(context,listen: false).isLocationPermission){
      checkLocationPermission();
    }
  }


  //if the user profile is not complete we are showing the prompt to fill.
  void InputForm(){
    bool? isDoctor = Provider.of<Authentication>(context,listen: false).User['isDoc'] as bool;

    setState(() {
      showDialog(context: context, builder: (context) {
        return UserInputForm(isDoctor: isDoctor);
      },);
    });
  }


  //checking for location permission and prompting the user.
  Future<void> checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      _showPermissionDialog();

    } else if (permission==LocationPermission.deniedForever) {
      // If permission is permanently denied, guide the user to settings
      _showSettingsDialog();
    } else{
      // Permission already granted
      //if the user is doctor update the location whenever he moves 100 meters.
        //if the user is normal user get the location only when the user enter the app.
        setState(() {
          _isLoading = true;
        });

        Position pos = await Geolocator.getCurrentPosition();
        String res = await Provider.of<Authentication>(context,listen: false).updateLocation(pos.longitude.toString(), pos.latitude.toString());

        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res)),
        );

        if(Provider.of<Authentication>(context,listen: false).User['isDoc'] as bool) Provider.of<Authentication>(context,listen: false).trackDoctor();
    }
  }

// if the location permission is denied, showing the importance and prompting again.
  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Location Permission Required"),
        content: const Text(
            "To book an appointment, we need your location to find nearby veterinarians."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.requestPermission();
              checkLocationPermission();
            },
            child: const Text("Grant Permission"),
          ),
        ],
      ),
    );
  }

//if the location permission denied forever opening the setting app.
  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Permission Required"),
        content: const Text(
            "Location access is required for booking. Please enable it in settings."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openAppSettings(); // Open app settings for the user
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return
      //checking user profile is completed or not
      Consumer<Authentication>(
        builder: (context, AuthProvider, child) =>

        //Here check the user profile is completed or not,ask to complete.

        !(AuthProvider.User['isProfileComplete'] as bool)?
        TextButton(onPressed: InputForm,child: const Center(child: Text("Complete Your Profile")))
            :
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [

            //showing all doctor list.
            if(AuthProvider.isLocationPermission)
              if (AuthProvider.User['isDoc'] as bool)
                AppointmentList()
              else
                const BookingPage()
            else
              Center(child: TextButton(onPressed: checkLocationPermission, child: const Text("Location Enable"))),

            //show progress bar
            if (_isLoading)
              Container(// Semi-transparent background
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.green,
                  ),
                ),
              ),

          ],
        ),
      );
  }
}









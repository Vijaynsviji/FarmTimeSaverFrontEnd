import 'dart:async';

import 'package:farmtimesaver/http/loginauth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/ListButton.dart';
import '../utils/alert.dart';

class MyBookings extends StatefulWidget {
  String? appointmentId;

  MyBookings({
    super.key,
    this.appointmentId,
});


  @override
  State<MyBookings> createState() => _MyBookingsState();
}

class _MyBookingsState extends State<MyBookings> {
  bool loading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    //make sure it does not hit request every time, when the app runs first time fetch the request.
    if (Provider.of<Authentication>(context, listen: false).appointmentBooked ==
        false) {
      Provider.of<Authentication>(context, listen: false)
          .fetchAppointmentDetails();
      }
    }
    //open dial pad
  void _openDialPad(String phoneNumber) async {
    final Uri dialUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    if (await launchUrl(dialUri)) {
      print('successfull');
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  //open maps
  Future<void> openGoogleMaps(double latitude, double longitude) async {
    // Try the Google Maps app first with geo URI
    final Uri geoUri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude');

    try {
      if (await canLaunchUrl(geoUri)) {
        await launchUrl(geoUri);
      } else {
        // Fallback to web URL
        final Uri webUri = Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'
        );

        if (await launchUrl(
          webUri,
          mode: LaunchMode.externalApplication,  // This is important
        )) {
          print("successfull");
        } else {
          throw 'Could not open maps';
        }
      }
    } catch (e) {
      print('Error opening maps: $e');
      // You might want to show a SnackBar or Dialog here
    }
  }



  //progress bar..
  void showCancelBookingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              color: Colors.black.withOpacity(0.5), // Darkened background
            ),
            const Positioned(
              child: CircularProgressIndicator(
                color: Colors.green,
                 )
              ),
          ],
        );
      },
    );
  }


  // to cancel the appointment.
  void cancleAppointment(int appointmentId) async{
    //pop the dialog box.
    Navigator.of(context).pop();
    showCancelBookingDialog(context);

    //hit a request to cancle the booking.
    String res = await  Provider.of<Authentication>(context,listen: false).cancleAppointment(appointmentId);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));

    //pop the circular progress bar.
    Navigator.of(context).pop();


    //since doc on other page seeing this content i need to pop that.
    if(Provider.of<Authentication>(context,listen: false).User['isDoc']==true) Navigator.of(context).pop();
  }


  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Consumer<Authentication>(builder: (context, AuthProvider, child) {

      var appointment;
      if(AuthProvider.User['isDoc']==true){
        appointment = AuthProvider.appointmentList[widget.appointmentId];
      }
      else{
        appointment = AuthProvider.bookingDetails;
      }
      print(AuthProvider.appointmentBooked);

      return ((AuthProvider.User['isDoc']==false && AuthProvider.appointmentBooked) || (AuthProvider.User['isDoc']==true))
          ?
      RefreshIndicator(
        onRefresh:()async{

          //since the user detail is static when they booked, so no need of refresh on the booking info page..
          if(AuthProvider.User['isDoc']==false) await AuthProvider.fetchAppointmentDetails();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(// Background color
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                ListButton(listIcons: Icons.confirmation_num, subtitle: "Appointment ID", title: "# ${appointment['appointmentId']}"),
                const SizedBox(height: 20.0),
                // Doctor Name
                ListButton(listIcons: Icons.person,title: appointment['name'],subtitle: AuthProvider.User['isDoc']==false?"Veterinary Doctor":"User"),
                const SizedBox(height: 20.0),

                // Doctor Phone Number
                InkWell(
                    onTap: ()=>_openDialPad(appointment['phoneNumber']),
                    child: ListButton(listIcons: Icons.phone,subtitle: "Phone Number",title: appointment['phoneNumber'])),
                const SizedBox(height: 20.0),

                // Location Coordinates
                InkWell(
                    onTap:() => openGoogleMaps(appointment['lat'], appointment['long']),
                    child: ListButton(listIcons: Icons.location_on, subtitle: AuthProvider.User['isDoc']==false?"Doctor Location":"User Location", title: appointment['villageName'])),
                const SizedBox(height: 16.0),

                // Appointment Time
                ListButton(listIcons: Icons.schedule, subtitle: "booked Time", title: appointment['timeStamp']),
                const SizedBox(height: 32.0),

                // Buttons
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F41BB),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    // Cancel booking action
                    showDialog(context: context, builder: (context) =>
                        ShowAlert(title: "Cancel Booking",content: "Are You Sure?",isWarning: false,onPressed: (){
                          cancleAppointment(appointment['appointmentId']);
                        })
                    );
                  },
                  child: const Text(
                    "Cancel booking",
                    style: TextStyle(fontSize: 16.0, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16.0),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xff1e1f22)),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    openGoogleMaps(appointment['lat'], appointment['long']);
                  },
                  child: const Text(
                    "Show map",
                    style: TextStyle(fontSize: 16.0, color: Color(0xff1e1f22)),
                  ),
                ),
              ],
            ),
          ),
        ),
      )
          : const Center(child: Text("No appointment Booked"));
    });
  }
}

// if (loading) {
// return const Center(
// child: Padding(
// padding: EdgeInsets.symmetric(vertical: 20),
// child: Center(
// child: CircularProgressIndicator(
// color: Colors.green, // Spinner color
// ),
// ),
// ),
// );
// }

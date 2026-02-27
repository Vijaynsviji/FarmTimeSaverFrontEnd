import 'dart:core';
import 'package:farmtimesaver/http/loginauth.dart';
import 'package:farmtimesaver/utils/InkWellButton.dart';
import 'package:farmtimesaver/utils/alert.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  //variable for this page.
  int selectedValue = 5;
  bool isLoading = false;

  //drop down list for distance
  List<DropdownMenuItem<int>> get dropdownItems {
    List<DropdownMenuItem<int>> menuItems = [
      DropdownMenuItem(
          child: Center(
              child: Text(
            "5km",
            style:
                TextStyle(color: Colors.grey.shade700, fontFamily: 'open_sans'),
          )),
          value: 5),
      DropdownMenuItem(
          child: Center(
              child: Text("10km",
                  style: TextStyle(
                      color: Colors.grey.shade700, fontFamily: 'open_sans'))),
          value: 10),
      DropdownMenuItem(
          child: Center(
              child: Text(
            "15km",
            style:
                TextStyle(color: Colors.grey.shade700, fontFamily: 'open_sans'),
          )),
          value: 15),
    ];
    return menuItems;
  }

  //hit http request to get the doc list.
  Future<void> fetchDoctorList() async {
    setState(() {
      isLoading = true; // Set loading state to true
    });

    // Simulating a delay (e.g., API call or operation)
    await Provider.of<Authentication>(context, listen: false)
        .getDoctorList(selectedValue);

    setState(() {
      isLoading = false; // Set loading state back to false
    });
  }


  //book an appointment
  void bookAppointment(doctor_id) async {
    //pop the dialog box
    Navigator.of(context).pop();

    if(Provider.of<Authentication>(context,listen: false).appointmentBooked){
      showDialog(context: context, builder: (context){
        return ShowAlert(title: "Warning",content: "Already booked an appointment",);
      });
    }
    else{
      String res = await Provider.of<Authentication>(context,listen: false).bookAppointment(doctor_id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res)),
      );
    }
  }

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
          print(webUri);
          throw 'Could not open maps';
        }
      }
    } catch (e) {
      print('Error opening maps: $e');
      // You might want to show a SnackBar or Dialog here
    }
  }

  //show bottom bar with doctor info and show the book and open maps
  void _showBottomSheet(doctor) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Icon(
                Icons.account_circle_sharp,
                size: 120,
              ),

              // doctor details
              Wrap(
                  direction: Axis.vertical,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 10,
                  children: [
                    Text(
                      doctor['name'],
                      style: const TextStyle(
                          fontFamily: 'Open_sans',
                          fontSize: 28,
                          fontWeight: FontWeight.w700),
                    ),
                    Text(
                      doctor['number'],
                      style: const TextStyle(
                          fontFamily: 'Open_sans',
                          fontSize: 17,
                          color: Colors.grey),
                    ),
                    const Text(
                      "Saving lives, one paw at a time! 🐾✨",
                      style: const TextStyle(
                          fontFamily: 'Open_sans', fontSize: 15),
                    ),
                  ]),

              Wrap(runSpacing: 10, children: [
                InkWellButton(
                  color: const Color(0xFF1F41BB),
                  onTap: (){
                    Navigator.of(context).pop();
                    showDialog(context: context, builder: (context) =>
                        ShowAlert(title: "Booking an Appointment",content: "Are You Sure?",isWarning: false,onPressed: (){
                          bookAppointment(doctor['doctorId']);
                        })
                    );
                  },
                  buttonName: "Book Now",
                  radius: 50,
                ),
                InkWellButton(
                  color: const Color(0xff1e1f22),
                  onTap: ()=> openGoogleMaps(doctor['lat'],doctor['long']),
                  buttonName: 'Open Maps',
                  radius: 50,
                )
              ])
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Consumer<Authentication>(
      builder: (context, AuthProvider, child) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        child: Column(children: [
          //text to show the select distance.
          const Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                "Select Distance",
                style: TextStyle(fontFamily: 'Open_sans', fontSize: 14),
              )),

          //adding the space between two widgets.
          const SizedBox(
            height: 15,
          ),

          //show the drop down to choose the distance
          DropdownButtonFormField(
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white54,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(10), // Apply border radius
                  borderSide: BorderSide.none, // No border
                ),
              ),
              elevation: 0,
              isDense: true,
              borderRadius: BorderRadius.circular(10),
              value: selectedValue,
              onChanged: (int? newValue) {
                setState(() {
                  selectedValue = newValue!;
                });
              },
              items: dropdownItems),

          const SizedBox(
            height: 15,
          ),

          //button for fetch list
          InkWellButton(
            buttonName: "Fetch List",
            onTap: fetchDoctorList,
            color: const Color(0xFF1F41BB),
          ),

          //loading bar
          if (isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Container(
                // Transparent background
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.green, // Spinner color
                  ),
                ),
              ),
            ),

          const SizedBox(
            height: 10,
          ),

          // get the list of the doctor and show
          AuthProvider.doctorList.isEmpty
              ? Center(
                  child: Text(
                    "No doctors available within ${selectedValue}km",
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: AuthProvider.doctorList.length,
                  itemBuilder: (context, index) {
                    final doctor = AuthProvider.doctorList[index];
                    return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: const CircleAvatar(
                          backgroundColor: Colors.blueAccent,
                          child: Icon(Icons.account_circle_sharp,
                              color: Colors.white),
                        ),
                        title: Text(
                          doctor['name'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.black87,
                              fontFamily: 'open_sans'),
                        ),
                        subtitle: Text(
                          doctor['number'],
                          style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontFamily: 'open_sans'),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${doctor['distance']} km",
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'open_sans',
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        tileColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side:
                              BorderSide(color: Colors.grey.shade300, width: 1),
                        ),
                        onTap: () {
                          _showBottomSheet(doctor);
                        });
                  },
                ),
          // ListTile(
          //   contentPadding:
          //       const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          //   leading: const CircleAvatar(
          //     backgroundColor: Colors.blueAccent,
          //     child: Icon(Icons.account_circle_sharp, color: Colors.white),
          //   ),
          //   title: const Text(
          //     "doctor['name']",
          //     style: const TextStyle(
          //         fontWeight: FontWeight.bold,
          //         fontSize: 18,
          //         color: Colors.black87,
          //         fontFamily: 'open_sans'),
          //   ),
          //   subtitle: const Text(
          //     "doctor['number']",
          //     style: const TextStyle(
          //         fontSize: 14, color: Colors.grey, fontFamily: 'open_sans'),
          //   ),
          //   trailing: Container(
          //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          //     decoration: BoxDecoration(
          //       color: Colors.green,
          //       borderRadius: BorderRadius.circular(12),
          //     ),
          //     child: const Text(
          //       "0.00km",
          //       style: const TextStyle(
          //         color: Colors.white,
          //         fontFamily: 'open_sans',
          //         fontSize: 14,
          //         fontWeight: FontWeight.bold,
          //       ),
          //     ),
          //   ),
          //   tileColor: Colors.white,
          //   shape: RoundedRectangleBorder(
          //     borderRadius: BorderRadius.circular(10),
          //     side: BorderSide(color: Colors.grey.shade300, width: 1),
          //   ),
          //   onTap: _showBottomSheet,
          // ),
        ]),
      ),
    );
  }
}

// () async {
//
// // i want to open the google maps and show the location of the doctor.
// // MapsLauncher.launchCoordinates(
// //     12.932671419848717, 77.53606987762745);
// },

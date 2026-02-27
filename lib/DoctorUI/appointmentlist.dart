import 'package:call_log/call_log.dart';
import 'package:farmtimesaver/DoctorUI/BookingInfo.dart';
import 'package:farmtimesaver/http/loginauth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class AppointmentList extends StatefulWidget {
  @override
  State<AppointmentList> createState() => _AppointmentListState();
}

class _AppointmentListState extends State<AppointmentList> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getCallLogs();

    //when the widget initialised get the list at first time.
    if (Provider.of<Authentication>(context, listen: false)
            .appointmentFetched ==
        false) {
      Provider.of<Authentication>(context, listen: false)
          .fetchAppointmentDetails();
    }
  }

  Future<void> _getCallLogs() async {
    // Check and request phone permission
    var status = await Permission.phone.status;
    if (!status.isGranted) {
      status = await Permission.phone.request();
    }

    // Proceed only if granted
    if (status.isGranted) {
      try {
        Provider.of<Authentication>(context,listen: false).getCallLogs();
      } catch (e) {
        print("Error fetching call logs: $e");
      }
    } else {
      print("Phone permission not granted");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Permission required to access call logs")),
      );
    }
  }


  //when the user refresh hit this call this.
  Future<void> fetchDoctorList() async {
    Provider.of<Authentication>(context, listen: false)
        .fetchAppointmentDetails();
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Consumer<Authentication>(
      builder: (context, AuthProvider, child) => AuthProvider.appointmentList.isEmpty
          ? RefreshIndicator(
              onRefresh: fetchDoctorList,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height - 200,
                  child: const Center(
                    child: Text(
                      "No appointments",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ),
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchDoctorList,
              child: SizedBox(
                height: MediaQuery.of(context).size.height-200,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 20),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: AuthProvider.appointmentList.length,
                    itemBuilder: (context, index) {
                      final appointmentDict = AuthProvider.appointmentList;
                      final key = appointmentDict.keys.elementAt(index);
                      final user = appointmentDict[key];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            leading: const CircleAvatar(
                              backgroundColor: Colors.blueAccent,
                              child: Icon(Icons.account_circle_sharp,
                                  color: Colors.white),
                            ),
                            title: Text(
                              user['name'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.black87,
                                  fontFamily: 'open_sans'),
                            ),
                            subtitle: Text(
                              user['phoneNumber'],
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
                                "${user['distance']} km",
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
                              side: BorderSide(color: Colors.grey.shade300, width: 1),
                            ),
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(builder: (context) => BookingInfo(AppointmentId: key),));
                            }),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}

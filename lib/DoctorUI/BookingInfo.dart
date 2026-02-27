
import 'package:farmtimesaver/common/mybookings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class BookingInfo extends StatefulWidget{
  final String AppointmentId;

  BookingInfo({
    super.key,
    required this.AppointmentId
  });


  @override
  State<BookingInfo> createState() => _BookingInfoState();
}

class _BookingInfoState extends State<BookingInfo> {
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.grey[300],
        title: const Text("Booking Details",style: TextStyle(fontWeight: FontWeight.w500,fontFamily: 'Open_sans'),textAlign: TextAlign.center,),
      ),
      body: MyBookings(appointmentId: widget.AppointmentId,)
    );
  }
}
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../../common/app_colors.dart';
import '../../common/common_background.dart';
import '../../config/endpoints.dart';
import '../../core/utils/auth_helper.dart';
import '../../core/utils/date_helper.dart';
import '../../core/utils/location_utils.dart';
import '../../http/api_client.dart';
import '../../model/attendance_model.dart';
import '../../model/hours_summary.dart';
import '../../model/task_bug_summary.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime startTime = DateTime.now();
  Timer? timer;
  StreamSubscription<Position>? positionStream;
  double officeLat = 9.45426407879673; // change to yours
  double officeLng = 77.54986271875852;
  double radius = 50; // meters
  String userName = "";
  TaskBugSummary? taskBugSummary;
  HoursSummary? hoursSummary;
  Attendance? attendance;
  String checkInTime = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadUser();
      getUsersHours();
      getAttendance();
    });

    // refresh UI every second
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    positionStream?.cancel(); // ⭐ important
    super.dispose();
  }

  Future<void> getUsersHours() async {
    try {
      final response = await ApiClient.request(
        context: context,
        endpoint: APIs.GET_HOURS,
        method: "POST",
        body: {"reqDate": DateHelper.getToday(DateTime.now()), "userId": ""},
        auth: true,
        showLoader: true,
      );
      if (!mounted) return;
      final responseData = HoursSummary.fromJson(response['data']);

      setState(() {
        hoursSummary = responseData;
      });
    } catch (e) {
      debugPrint("getUsersHours error: $e");
    }
  }

  Future<void> getAttendance() async {
    try {
      var response = await ApiClient.request(
        context: context,
        endpoint: APIs.GET_ATTENDENCE,
        method: "GET",
        auth: true,
        showLoader: true,
      );

      final responseData = Attendance.fromJson(response['data']);
      setState(() {
        attendance = responseData;
        checkInTime = checkInTime = DateFormat(
          'hh:mm a',
        ).format((attendance?.lastActionTime ?? DateTime.now()).toLocal());
      });
    } catch (e) {
      debugPrint("getAttendance error: $e");
    }
  }

  Future<void> loadUser() async {
    final name = await AuthHelper.getUserName();
    if (!mounted) return;
    setState(() {
      userName = name ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommonBackground(
      child: SingleChildScrollView(
        child: Card(
          elevation: 8,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.white,
          color: Colors.transparent,
          margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Hii..,$userName",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/locations.png',
                          width: 35, // adjust based on your design
                          height: 35,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Office",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              "Check in :$checkInTime",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Divider(color: Colors.white, thickness: 0.5, height: 10),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      DateFormat('MMMM d,yyyy').format(DateTime.now()),
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipOval(
                      child: Image.asset(
                        attendance?.isCheckedIn ?? false
                            ? 'assets/images/checkout.png'
                            : 'assets/images/checkIn.png',
                        width: 200,
                        height: 220,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Text(
                    DateHelper.getElapsedTime(attendance?.lastActionTime),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      bool inside = await LocationUtils.isInsideRadius(
                        officeLat: 9.45426407879673, // your office latitude
                        officeLng: 77.54986271875852, // your office longitude
                        radiusInMeters: 50,
                      );

                      startLocationTracking();

                      setState(() {});

                      Fluttertoast.showToast(msg: "✅ Checked in");
                      if (inside) {
                        startTime = DateTime.now();

                        Fluttertoast.showToast(
                          msg: "✅ Checked in successfully",
                        );

                        setState(() {});
                      } else {
                        Fluttertoast.showToast(
                          msg: "❌ You are outside office location",
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      attendance?.isCheckedIn ?? false
                          ? 'CHECK OUT'
                          : 'CHECK IN',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Divider(color: Colors.white, thickness: 0.5, height: 10),
              ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _infoColumn(
                      'Today Task',
                      hoursSummary?.taskTotalHoursPerDay ?? '0h 00m',
                    ),
                    _infoColumn(
                      'Weekly Task',
                      hoursSummary?.taskTotalHours ?? '0h 00m',
                    ),
                    _infoColumnStatus(
                      'Status',
                      attendance?.isCheckedIn ?? false,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _infoColumn(
                      'Today Bug',
                      hoursSummary?.bugTotalHoursPerDay ?? '0h 00m',
                    ),
                    _infoColumn(
                      'Weekly Bug',
                      hoursSummary?.bugTotalHours ?? '0h 00m',
                    ),
                    _infoColumnStatus(
                      'Status',
                      attendance?.isCheckedIn ?? false,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoColumn(String title, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _infoColumnStatus(String title, bool isOnline) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ● status dot
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: isOnline ? Colors.green : Colors.red,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),

            Text(
              isOnline ? 'Online' : 'Offline',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void startLocationTracking() {
    positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10, // update every 10m movement
          ),
        ).listen((Position position) {

        });
  }

  void autoCheckout() {
    positionStream?.cancel();

    Fluttertoast.showToast(msg: "🚪 Auto Checked-out (outside office)");

    setState(() {});
  }
}

import 'package:flutter/material.dart';
import 'package:medical_app/utils/const.dart';
import 'package:medical_app/widgets/card_items.dart';
import 'package:medical_app/widgets/card_main.dart';
import 'package:medical_app/widgets/card_section.dart';
import 'package:medical_app/widgets/custom_clipper.dart';
import 'package:medical_app/models/medication.dart';
import 'package:medical_app/utils/storage_service.dart';
import 'package:medical_app/screens/add_medication_screen.dart';
import 'package:medical_app/screens/steps_screen.dart';
import 'package:medical_app/screens/profile_form_screen.dart';
import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:medical_app/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Medication> _medications = [];
  late Stream<StepCount> _stepCountStream;
  String _steps = '0';
  int _stepProgress = 0;

  @override
  void initState() {
    super.initState();
    _loadMedications();
    _initPedometer();
  }

  void onStepCount(StepCount event) {
    setState(() {
      _steps = event.steps.toString();
      _stepProgress = ((event.steps / 10000) * 100).clamp(0, 100).toInt();
    });
  }

  void onStepCountError(error) {
    print('Pedometer Error: $error');
    // Fallback to mock steps for AVD emulator testing
    int mockSteps = 750;
    Timer.periodic(Duration(seconds: 2), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      mockSteps += 15; // add 15 steps every 2 seconds
      setState(() {
        _steps = mockSteps.toString();
        _stepProgress = ((mockSteps / 10000) * 100).clamp(0, 100).toInt();
      });
    });
  }

  Future<void> _initPedometer() async {
    if (await Permission.activityRecognition.request().isGranted) {
      _stepCountStream = Pedometer.stepCountStream;
      _stepCountStream.listen(onStepCount).onError(onStepCountError);
    } else {
      setState(() {
        _steps = 'Denied';
      });
    }
  }

  Future<void> _loadMedications() async {
    final loadedMedications = await StorageService.loadMedications();
    if (loadedMedications.isEmpty) {
      // Add default medications if none exist
      _medications = [
        Medication(
          imagePath: 'assets/icons/capsule.png',
          title: "Metformin",
          value: "2",
          unit: "pills",
          time: "6-7AM",
          isDone: false,
        ),
        Medication(
          imagePath: 'assets/icons/syringe.png',
          title: "Trulicity",
          value: "1",
          unit: "shot",
          time: "8-9AM",
          isDone: true,
        ),
      ];
      await StorageService.saveMedications(_medications);
    } else {
      _medications = loadedMedications;
    }
    setState(() {});
  }

  void _navigateToAddMedication() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddMedicationScreen()),
    );
    if (result == true) {
      _loadMedications(); // Reload after adding
    }
  }

  @override
  Widget build(BuildContext context) {
    double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Constants.backgroundColor,
      body: Stack(
        children: <Widget>[
          ClipPath(
            clipper: MyCustomClipper(clipType: ClipType.bottom),
            child: Container(
              color: Theme.of(context).colorScheme.secondary,
              height: Constants.headerHeight + statusBarHeight,
            ),
          ),
          Positioned(
            right: -45,
            top: -30,
            child: ClipOval(
              child: Container(
                color: Colors.black.withValues(alpha: 0.05),
                height: 220,
                width: 220,
              ),
            ),
          ),

          // BODY
          Padding(
            padding: EdgeInsets.all(Constants.paddingSide),
            child: ListView(
              children: <Widget>[
                // Header - Greetings and Avatar
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.goodMorning,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ProfileFormScreen()),
                        );
                      },
                      child: CircleAvatar(
                        radius: 26.0,
                        backgroundImage: AssetImage(
                          'assets/icons/profile_picture.png',
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 50),

                // Main Cards - Heartbeat and Blood Pressure
                Container(
                  height: 180,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      CardMain(
                        image: AssetImage('assets/icons/Walking.png'),
                        title: AppLocalizations.of(context)!.steps,
                        value: _steps,
                        unit: AppLocalizations.of(context)!.stepsUnit,
                        color: Constants.lightBlue,
                        destination: StepsScreen(steps: _steps),
                      ),
                      CardMain(
                        image: AssetImage('assets/icons/heartbeat.png'),
                        title: AppLocalizations.of(context)!.heartbeat,
                        value: "66",
                        unit: AppLocalizations.of(context)!.bpm,
                        color: Constants.lightGreen,
                      ),
                      CardMain(
                        image: AssetImage('assets/icons/blooddrop.png'),
                        title: AppLocalizations.of(context)!.bloodPressure,
                        value: "66/123",
                        unit: AppLocalizations.of(context)!.mmHg,
                        color: Constants.lightYellow,
                      ),
                    ],
                  ),
                ),

                // Section Cards - Daily Medication
                SizedBox(height: 50),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.dailyMedications,
                      style: TextStyle(
                        color: Constants.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle, color: Theme.of(context).colorScheme.secondary),
                      onPressed: _navigateToAddMedication,
                    ),
                  ],
                ),

                SizedBox(height: 10),

                Container(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _medications.length,
                    itemBuilder: (context, index) {
                      final med = _medications[index];
                      return CardSection(
                        image: AssetImage(med.imagePath),
                        title: med.title,
                        value: med.value,
                        unit: med.unit,
                        time: med.time,
                        isDone: med.isDone,
                        onDonePressed: () async {
                          final newMed = Medication(
                            imagePath: med.imagePath,
                            title: med.title,
                            value: med.value,
                            unit: med.unit,
                            time: med.time,
                            isDone: !med.isDone,
                          );
                          setState(() {
                            _medications[index] = newMed;
                          });
                          await StorageService.saveMedications(_medications);
                        },
                      );
                    },
                  ),
                ),

                SizedBox(height: 50),

                // Scheduled Activities
                Text(
                  AppLocalizations.of(context)!.scheduledActivities,
                  style: TextStyle(
                    color: Constants.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 20),

                Container(
                  child: ListView(
                    scrollDirection: Axis.vertical,
                    physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    children: <Widget>[
                      CardItems(
                        image: Image.asset('assets/icons/Walking.png'),
                        title: AppLocalizations.of(context)!.walking,
                        value: _steps,
                        unit: AppLocalizations.of(context)!.stepsUnit,
                        color: Constants.lightYellow,
                        progress: _stepProgress,
                      ),
                      CardItems(
                        image: Image.asset('assets/icons/Swimming.png'),
                        title: AppLocalizations.of(context)!.swimming,
                        value: "30",
                        unit: AppLocalizations.of(context)!.mins,
                        color: Constants.lightBlue,
                        progress: 0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

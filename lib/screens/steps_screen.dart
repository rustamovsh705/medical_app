import 'package:flutter/material.dart';
import 'package:medical_app/utils/const.dart';
import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:medical_app/widgets/custom_clipper.dart';
import 'package:medical_app/widgets/grid_item.dart';
import 'package:medical_app/widgets/progress_vertical.dart';
import 'package:medical_app/utils/storage_service.dart';
import 'package:medical_app/l10n/app_localizations.dart';

class StepsScreen extends StatefulWidget {
  final String steps;

  const StepsScreen({Key? key, required this.steps}) : super(key: key);

  @override
  _StepsScreenState createState() => _StepsScreenState();
}

class _StepsScreenState extends State<StepsScreen> {
  double _weight = 70.0;
  double _height = 170.0;
  late String _currentSteps;
  StreamSubscription<StepCount>? _stepSubscription;

  @override
  void initState() {
    super.initState();
    _currentSteps = widget.steps;
    _loadData();
    _initPedometer();
  }

  @override
  void dispose() {
    _stepSubscription?.cancel();
    super.dispose();
  }

  void onStepCount(StepCount event) {
    setState(() {
      _currentSteps = event.steps.toString();
    });
  }

  void onStepCountError(error) {
    print('Pedometer Error: $error');
    // Fallback to mock steps for AVD emulator testing
    int mockSteps = int.tryParse(_currentSteps) ?? 750;
    Timer.periodic(Duration(seconds: 2), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      mockSteps += 50;
      setState(() {
        _currentSteps = mockSteps.toString();
      });
    });
  }

  Future<void> _initPedometer() async {
    if (await Permission.activityRecognition.request().isGranted) {
      _stepSubscription = Pedometer.stepCountStream.listen(onStepCount, onError: onStepCountError);
    } else {
      setState(() {
        _currentSteps = 'Denied';
      });
    }
  }

  Future<void> _loadData() async {
    final data = await StorageService.loadUserData();
    setState(() {
      _height = (data['height'] == null || data['height'] == 0.0) ? 170.0 : data['height']!;
      _weight = (data['weight'] == null || data['weight'] == 0.0) ? 70.0 : data['weight']!;
    });
    print('StepsScreen: Loaded Height: $_height, Weight: $_weight');
  }

  @override
  Widget build(BuildContext context) {
    int currentStepsInt = int.tryParse(_currentSteps) ?? 0;
    double kcalPerStep = (_weight * 0.0005) + 0.005;
    double totalKcal = currentStepsInt * kcalPerStep;
    double distanceKm = currentStepsInt * _height * 0.414 / 100000;
    
    print('StepsScreen: Steps: $currentStepsInt, Distance: $distanceKm, Kcal: $totalKcal');

    double statusBarHeight = MediaQuery.of(context).padding.top;

    // For Grid Layout
    double _crossAxisSpacing = 16, _mainAxisSpacing = 16, _cellHeight = 150.0;
    int _crossAxisCount = 2;

    double _width = (MediaQuery.of(context).size.width -
        ((_crossAxisCount - 1) * _crossAxisSpacing)) /
        _crossAxisCount;
    double _aspectRatio =
        _width / (_cellHeight + _mainAxisSpacing + (_crossAxisCount + 1));

    return Scaffold(
      backgroundColor: Constants.backgroundColor,
      body: Stack(
        children: <Widget>[
          ClipPath(
            clipper: MyCustomClipper(clipType: ClipType.bottom),
            child: Container(
              color: Constants.lightBlue,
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
              scrollDirection: Axis.vertical,
              children: <Widget>[

                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        // Back Button
                        SizedBox(
                          width: 34,
                          child:RawMaterialButton(
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                                Icons.arrow_back_ios,
                                size: 15.0,
                                color: Colors.white
                            ),
                            shape: CircleBorder(
                                side: BorderSide(
                                    color: Colors.white,
                                    width: 2,
                                    style: BorderStyle.solid
                                ),
                            ),
                          ),
                        ),
                        SizedBox(width: 20),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: <Widget>[
                            Text(AppLocalizations.of(context)!.steps,
                                style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white
                                ),
                            ),
                            SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              mainAxisAlignment: MainAxisAlignment.start,
                              textBaseline: TextBaseline.alphabetic,
                              children: <Widget>[
                                Text(_currentSteps,
                                    style: TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white
                                    ),
                                ),

                                SizedBox(width: 10),

                                Text(AppLocalizations.of(context)!.stepsUnit,
                                    style: TextStyle(
                                        fontSize: 20,
                                        color: Colors.white
                                    ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ],
                    ),
                    Spacer(),
                    Image(
                      fit: BoxFit.cover,
                        image: AssetImage('assets/icons/Walking.png'),
                        height: 73,
                        width: 80,
                        color: Colors.white.withValues(alpha: 1)
                    ),
                  ],
                ),
                SizedBox(height: 30),
                // Chart
                Material(
                  shadowColor: Colors.grey.withValues(alpha: 0.01), // added
                  type: MaterialType.card,
                  elevation: 10, borderRadius: new BorderRadius.circular(10.0),
                  child: Container(
                    padding: EdgeInsets.all(20.0),
                    height: 300,
                    child: Column(
                      children: <Widget>[
                        // Rest Active Legend
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              margin: EdgeInsets.all(10.0),
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                  color: Constants.lightBlue,
                                  shape: BoxShape.circle
                              ),
                            ),
                            Text(AppLocalizations.of(context)!.walk),
                            Container(
                              margin: EdgeInsets.only(left: 10.0, right: 10.0),
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                  color: Colors.blueAccent,
                                  shape: BoxShape.circle
                              ),
                            ),
                            Text(AppLocalizations.of(context)!.run),
                          ],
                        ),
                        SizedBox(height: 20),
                        // Main Cards - Heartbeat and Blood Pressure
                        Container(
                          height: 100,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: <Widget>[
                              ProgressVertical(
                                value: 50,
                                date: "5/11",
                                isShowDate: true,
                              ),
                              ProgressVertical(
                                value: 50,
                                date: "5/12",
                                isShowDate: false,
                              ),
                              ProgressVertical(
                                value: 45,
                                date: "5/13",
                                isShowDate: false,
                              ),
                              ProgressVertical(
                                value: 30,
                                date: "5/14",
                                isShowDate: true,
                              ),
                              ProgressVertical(
                                value: 50,
                                date: "5/15",
                                isShowDate: false,
                              ),
                              ProgressVertical(
                                value: 20,
                                date: "5/16",
                                isShowDate: false,
                              ),
                              ProgressVertical(
                                value: 45,
                                date: "5/17",
                                isShowDate: true,
                              ),
                              ProgressVertical(
                                value: 67,
                                date: "5/18",
                                isShowDate: false,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        // Line Graph
                        Expanded(
                          child: Container(
                            decoration: new BoxDecoration(
                              borderRadius: BorderRadius.all(Radius.circular(10.0)),
                              shape: BoxShape.rectangle,
                              color: Colors.blueAccent,
                            ),
                            child: ClipPath(
                              clipper: MyCustomClipper(clipType: ClipType.multiple),
                              child: Container(
                                  decoration: new BoxDecoration(
                                    borderRadius: BorderRadius.all(Radius.circular(10.0)),
                                    shape: BoxShape.rectangle,
                                    color: Constants.lightBlue,
                                  )
                              ),
                            )
                          ),
                        ),
                      ],
                    ),
                  ), // added
                ),
                SizedBox(height: 30),
                Container(
                  child: new GridView.builder(
                    shrinkWrap: true,
                    primary: false,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _crossAxisCount,
                      crossAxisSpacing: _crossAxisSpacing,
                      mainAxisSpacing: _mainAxisSpacing,
                      childAspectRatio: _aspectRatio,
                    ),
                    itemCount: 4,
                    itemBuilder: (BuildContext context, int index) {

                      switch(index) {
                        case 0:
                          return GridItem(
                              status: AppLocalizations.of(context)!.distance,
                              time: AppLocalizations.of(context)!.today,
                              value: distanceKm.toStringAsFixed(2),
                              unit: AppLocalizations.of(context)!.km,
                              color: Colors.blueAccent,
                              image: null,
                              remarks: AppLocalizations.of(context)!.good
                          );
                        case 1:
                          return GridItem(
                              status: AppLocalizations.of(context)!.calories,
                              time: AppLocalizations.of(context)!.burned,
                              value: totalKcal.toStringAsFixed(0),
                              unit: AppLocalizations.of(context)!.kcal,
                              color: Constants.darkOrange,
                              image: null,
                              remarks: AppLocalizations.of(context)!.avg
                          );
                        case 2:
                          return GridItem(
                              status: AppLocalizations.of(context)!.pace,
                              time: "",
                              value: "10.5",
                              unit: AppLocalizations.of(context)!.minKm,
                              color: Constants.darkOrange,
                              image: AssetImage("assets/icons/Walking.png"),
                              remarks: AppLocalizations.of(context)!.active
                          );
                        case 3:
                          return GridItem(
                              status: AppLocalizations.of(context)!.goal,
                              time: "",
                              value: "10k",
                              unit: AppLocalizations.of(context)!.stepsUnit,
                              color: Constants.darkOrange,
                              image: AssetImage("assets/icons/Battery.png"),
                              remarks: AppLocalizations.of(context)!.onTrack
                          );
                        default:
                          return Container();
                      }
                    },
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

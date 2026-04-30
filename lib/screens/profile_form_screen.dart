import 'package:flutter/material.dart';
import 'package:medical_app/utils/const.dart';
import 'package:medical_app/utils/storage_service.dart';
import 'package:medical_app/widgets/custom_clipper.dart';
import 'package:medical_app/l10n/app_localizations.dart';
import 'package:medical_app/main.dart';

class ProfileFormScreen extends StatefulWidget {
  @override
  _ProfileFormScreenState createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await StorageService.loadUserData();
    setState(() {
      _heightController.text = data['height']?.toStringAsFixed(0) ?? '';
      _weightController.text = data['weight']?.toStringAsFixed(0) ?? '';
    });
  }

  void _changeLanguage(String? languageCode) async {
    if (languageCode != null) {
      await StorageService.saveLocale(languageCode);
      if (mounted) {
        MyApp.setLocale(context, Locale(languageCode));
      }
    }
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      final double height = double.parse(_heightController.text);
      final double weight = double.parse(_weightController.text);
      
      await StorageService.saveUserData(height, weight);
      
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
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
          Padding(
            padding: EdgeInsets.all(Constants.paddingSide),
            child: ListView(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 34,
                      child: RawMaterialButton(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Icon(
                          Icons.arrow_back_ios,
                          size: 15.0,
                          color: Colors.white,
                        ),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: Colors.white,
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        Text(
                        AppLocalizations.of(context)!.profileData,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          AppLocalizations.of(context)!.updateInfo,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 50),
                Material(
                  shadowColor: Colors.grey.withValues(alpha: 0.01),
                  type: MaterialType.card,
                  elevation: 10,
                  borderRadius: BorderRadius.circular(10.0),
                  child: Container(
                    padding: EdgeInsets.all(20.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _heightController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.height,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              prefixIcon: Icon(Icons.height, color: Constants.lightBlue),
                            ),
                            validator: (value) {
                               if (value == null || value.isEmpty) {
                                 return AppLocalizations.of(context)!.enterHeight;
                               }
                               if (double.tryParse(value) == null) {
                                 return AppLocalizations.of(context)!.enterValidNumber;
                               }
                              return null;
                            },
                          ),
                          SizedBox(height: 20),
                          TextFormField(
                            controller: _weightController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.weight,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              prefixIcon: Icon(Icons.monitor_weight, color: Constants.lightBlue),
                            ),
                            validator: (value) {
                               if (value == null || value.isEmpty) {
                                 return AppLocalizations.of(context)!.enterWeight;
                               }
                               if (double.tryParse(value) == null) {
                                 return AppLocalizations.of(context)!.enterValidNumber;
                               }
                              return null;
                            },
                          ),
                          SizedBox(height: 20),
                          DropdownButtonFormField<String>(
                            value: Localizations.localeOf(context).languageCode,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)!.selectLanguage,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              prefixIcon: Icon(Icons.language, color: Constants.lightBlue),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'en',
                                child: Text(AppLocalizations.of(context)!.english),
                              ),
                              DropdownMenuItem(
                                value: 'uz',
                                child: Text(AppLocalizations.of(context)!.uzbek),
                              ),
                              DropdownMenuItem(
                                value: 'ru',
                                child: Text(AppLocalizations.of(context)!.russian),
                              ),
                            ],
                            onChanged: _changeLanguage,
                          ),
                          SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: _saveData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Constants.lightBlue,
                              padding: EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.saveData,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

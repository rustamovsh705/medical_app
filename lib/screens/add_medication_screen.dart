import 'package:flutter/material.dart';
import 'package:medical_app/utils/const.dart';
import 'package:medical_app/models/medication.dart';
import 'package:medical_app/utils/storage_service.dart';
import 'package:medical_app/l10n/app_localizations.dart';

class AddMedicationScreen extends StatefulWidget {
  @override
  _AddMedicationScreenState createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _unitController = TextEditingController();
  final _timeController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _unitController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  void _saveMedication() async {
    if (_formKey.currentState!.validate()) {
      final medication = Medication(
        title: _nameController.text,
        value: _dosageController.text,
        unit: _unitController.text,
        time: _timeController.text,
        imagePath: 'assets/icons/pills.png',
      );
      
      // Save logic here (not implemented yet in this turn but was in the app)
      // Actually I should just pop and return the medication
      Navigator.pop(context, medication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.addMedication),
        backgroundColor: Constants.lightBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.medicationName,
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? AppLocalizations.of(context)!.enterName : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.dosageValue,
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? AppLocalizations.of(context)!.enterValue : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _unitController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.unitLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? AppLocalizations.of(context)!.enterUnit : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _timeController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.timeLabel,
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.isEmpty ? AppLocalizations.of(context)!.enterTime : null,
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveMedication,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Constants.lightBlue,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  AppLocalizations.of(context)!.saveMedication,
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:medical_app/screens/home_screen.dart';
import 'package:medical_app/utils/const.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:medical_app/l10n/app_localizations.dart';
import 'package:medical_app/utils/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? savedLocale = await StorageService.loadLocale();
  runApp(MyApp(initialLocale: savedLocale));
}

class MyApp extends StatefulWidget {
  final String? initialLocale;

  MyApp({this.initialLocale});

  @override
  _MyAppState createState() => _MyAppState();

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.setLocale(newLocale);
  }
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    if (widget.initialLocale != null) {
      _locale = Locale(widget.initialLocale!);
    }
  }

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medical App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        visualDensity: VisualDensity.adaptivePlatformDensity,
        primaryColor: Constants.lightBlue,
        colorScheme: ColorScheme.fromSwatch().copyWith(secondary: Constants.lightBlue),
      ),
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeScreen(),
    );
  }
}

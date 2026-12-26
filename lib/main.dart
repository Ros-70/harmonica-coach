import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/hive_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final licence = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Barlow'], licence);
    final notice = await rootBundle.loadString('assets/models/NOTICE.txt');
    final apache = await rootBundle.loadString('assets/models/LICENSE.txt');
    yield LicenseEntryWithLineBreaks(['Basic Pitch'], '$notice\n\n$apache');
  });
  await setUpHive();
  runApp(const ProviderScope(child: HarmonicaCoachApp()));
}

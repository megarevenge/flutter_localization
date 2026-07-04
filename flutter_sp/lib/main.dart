import 'package:flutter/material.dart';
import 'package:flutter_sp/language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize the language from SharedPreferences before the app runs
  await LanguageService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    // 2. Listen to language changes globally so the whole app rebuilds when the language shifts
    return ValueListenableBuilder<String>(
      valueListenable: LanguageService.languageNotifier,
      builder: (context, currentLanguage, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: SettingsScreen(),
        );
      },
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // 3. Display the translated title from our active .arb file
        title: Text(LanguageService.getString('language')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 4. Display the translated welcome line
            Text(
              LanguageService.getString('welcome'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // 5. The Dropdown Selector Container
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: ValueListenableBuilder<String>(
                valueListenable: LanguageService.languageNotifier,
                builder: (context, currentLangCode, _) {
                  return DropdownButton<String>(
                    value:
                        currentLangCode, // Marks the currently saved language as selected
                    underline:
                        const SizedBox(), // Removes the default ugly underline
                    isExpanded:
                        true, // Forces dropdown to fill the container width
                    icon: const Icon(Icons.language),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(
                        value: 'ru',
                        child: Text('Русский (Russian)'),
                      ),
                      DropdownMenuItem(
                        value: 'uz',
                        child: Text("O'zbek (Uzbek)"),
                      ),
                    ],
                    onChanged: (String? newLanguageCode) async {
                      if (newLanguageCode != null) {
                        // 6. Update the language file, state, and SharedPreferences asynchronously
                        await LanguageService.changeLanguage(newLanguageCode);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

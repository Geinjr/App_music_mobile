import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/my_music_provider.dart';
import 'screens/library_page.dart';

void main() {
  runApp(const AppMusic());
}

class AppMusic extends StatelessWidget {
  const AppMusic({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MyMusicProvider(),
      child: Consumer<MyMusicProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,

            // 👇 3 dòng bắt buộc để đổi theme hoạt động
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFD3BEAB),
                brightness: Brightness.light,
              ),
              cardTheme: CardThemeData(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 2,
              ),
            ),

            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFFD3BEAB),
                brightness: Brightness.dark,
              ),
              cardTheme: CardThemeData(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 2,
              ),
            ),

            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

            home: const LibraryPage(),
          );
        },
      ),
    );
  }
}

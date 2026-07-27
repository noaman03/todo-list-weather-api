import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:todo_weather_app/main.dart';
import 'package:todo_weather_app/theme/app_theme.dart';

void main() {
  testWidgets('configures the Todo List and Weather title', (tester) async {
    late MaterialApp app;

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: Builder(
          builder: (context) {
            app = const MyApp().build(context) as MaterialApp;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(app.title, 'Todo List and Weather');
    expect(app.themeMode, ThemeMode.system);
  });
}

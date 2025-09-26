import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:news_app/Screens/api_screen.dart';
import 'package:news_app/api/api.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final Api themeController = Get.put(Api());

    return Obx(() {
      return GetMaterialApp(
        title: 'News App',
        debugShowCheckedModeBanner: false,

        theme: ThemeData.light(
          useMaterial3: true,
        ).copyWith(primaryColor: Color(0xff5D688A)),

        darkTheme: ThemeData.dark(
          useMaterial3: true,
        ).copyWith(primaryColor: Color(0xff768cd5)),

        themeMode: Api().isChange.value ? ThemeMode.dark : ThemeMode.light,

        home: const ApiScreen(),
      );
    });
  }
}

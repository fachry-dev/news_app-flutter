import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;

class Api extends GetxController {
  var isChange = false.obs;
  Future<List<Map<String, dynamic>>> getAPi({String category = ''}) async {
    String url = 'https://berita-indo-api.vercel.app/v1/cnn-news/';
    if (category.isNotEmpty) {
      url += category;
    }
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final jsonList = json['data'] as List;
      return jsonList.map((e) => e as Map<String, dynamic>).toList();
    } else {
      throw Exception('Gagal menampilkan data');
    }
  }

  void changeTheme() {
    isChange.value = !isChange.value;
    if (isChange.value) {
      Get.changeTheme(ThemeData.dark());
    } else {
      Get.changeTheme(ThemeData.light());
    }
  }
}



import 'package:club8/Models/experience.dart';
import 'package:dio/dio.dart';
 
class ExperienceService {
  final Dio _dio;

  ExperienceService({Dio? dio}) : _dio = dio ?? Dio();

  Future<List<Experience>> fetchExperiences() async {
    final res = await _dio.get(
      'https://staging.chamberofsecrets.8club.co/v1/experiences?active=true',
    );

    final data = res.data;
    // Defensive checks
    if (data == null) return [];
    final experiencesList = (data['data']?['experiences'] ?? []) as List<dynamic>;
    return experiencesList.map((e) => Experience.fromJson(e)).toList();
  }
}

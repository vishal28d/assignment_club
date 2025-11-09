import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../Models/experience.dart';
import '../service/experience_service.dart';


final experienceServiceProvider = Provider((ref) => ExperienceService());

final experiencesProvider = FutureProvider.autoDispose<List<Experience>>((ref) async {
  final service = ref.read(experienceServiceProvider);
  return service.fetchExperiences();
});


final selectedExperienceIdsProvider = StateNotifierProvider<SelectedIdsNotifier, List<int>>((ref) {
  return SelectedIdsNotifier();
});

class SelectedIdsNotifier extends StateNotifier<List<int>> {
  SelectedIdsNotifier() : super([]);

  void toggle(int id) {
    if (state.contains(id)) {
      state = state.where((e) => e != id).toList();
    } else {
      state = [...state, id];
    }
  }

  void clear() => state = [];
}


final experienceBioProvider = StateProvider<String>((ref) => "");

// Question screen state: text, audio path, video path
class OnboardState {
  final String text;
  final String? audioPath;
  final String? videoPath;

  OnboardState({required this.text, this.audioPath, this.videoPath});

  OnboardState copyWith({String? text, String? audioPath, String? videoPath}) {
    return OnboardState(
      text: text ?? this.text,
      audioPath: audioPath ?? this.audioPath,
      videoPath: videoPath ?? this.videoPath,
    );
  }
}

final onboardStateProvider = StateNotifierProvider<OnboardStateNotifier, OnboardState>((ref) {
  return OnboardStateNotifier();
});

class OnboardStateNotifier extends StateNotifier<OnboardState> {
  OnboardStateNotifier() : super(OnboardState(text: ""));

  void setText(String text) {
    state = state.copyWith(text: text);
  }

  void setAudio(String? path) {
    state = state.copyWith(audioPath: path);
  }

  void setVideo(String? path) {
    state = state.copyWith(videoPath: path);
  }

  void clearAll() {
    state = OnboardState(text: "");
  }
}

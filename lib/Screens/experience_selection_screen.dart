// import 'package:club8/Screens/onboarding_question_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/experience.dart';
// import '../state/experience_state.dart';
// import '../widgets/experience_card.dart';
 
// class ExperienceSelectionScreen extends ConsumerWidget {
//   const ExperienceSelectionScreen({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final experiencesAsync = ref.watch(experiencesProvider);
//     final selectedIds = ref.watch(selectedExperienceIdsProvider);
//     final bioController = TextEditingController(text: ref.read(experienceBioProvider));

//     void toggleSelect(int id) {
//       ref.read(selectedExperienceIdsProvider.notifier).toggle(id);
//     }

//     return Scaffold(
//       appBar: AppBar(title: const Text('Select Experiences')),
//       body: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           children: [
//             experiencesAsync.when(
//               data: (list) => SizedBox(
//                 height: 200,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: list.length,
//                   itemBuilder: (context, idx) {
//                     final Experience e = list[idx] as Experience;
//                     final isSelected = selectedIds.contains(e.id);
//                     return ExperienceCard(
//                       imageUrl: e.imageUrl,
//                       name: e.name,
//                       selected: isSelected,
//                       onTap: () => toggleSelect(e.id),
//                     );
//                   },
//                 ),
//               ),
//               loading: () => const SizedBox(
//                 height: 180,
//                 child: Center(child: CircularProgressIndicator()),
//               ),
//               error: (err, st) {
//                 return SizedBox(
//                   height: 180,
//                   child: Center(child: Text('Failed to load experiences: $err')),
//                 );
//               },
//             ),
//             const SizedBox(height: 16),
//             const Align(
//               alignment: Alignment.centerLeft,
//               child: Text('Tell us about yourself (optional)'),
//             ),
//             const SizedBox(height: 8),
//             TextField(
//               controller: bioController,
//               maxLines: 4,
//               maxLength: 250,
//               decoration: const InputDecoration(
//                 border: OutlineInputBorder(),
//                 hintText: 'Describe your hosting experience (250 chars max)',
//               ),
//               onChanged: (v) => ref.read(experienceBioProvider.notifier).state = v,
//             ),
//             const Spacer(),
//             Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () {
//                       // Log state
//                       final selected = ref.read(selectedExperienceIdsProvider);
//                       final bio = ref.read(experienceBioProvider);
//                       debugPrint('Selected experience ids: $selected');
//                       debugPrint('Bio: $bio');

//                       // Navigate to question screen
//                       Navigator.of(context).push(
//                         MaterialPageRoute(builder: (ctx) => const OnboardingQuestionScreen()),
//                       );
//                     },
//                     child: const Padding(
//                       padding: EdgeInsets.symmetric(vertical: 16),
//                       child: Text('Next'),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../state/experience_state.dart';
import 'onboarding_question_screen.dart';

class ExperienceSelectionScreen extends ConsumerStatefulWidget {
  const ExperienceSelectionScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ExperienceSelectionScreen> createState() =>
      _ExperienceSelectionScreenState();
}

class _ExperienceSelectionScreenState
    extends ConsumerState<ExperienceSelectionScreen> {
  late TextEditingController bioController;

  @override
  void initState() {
    super.initState();
    // Initialize controller once
    bioController = TextEditingController(
      text: ref.read(experienceBioProvider),
    );

    // Listen for changes and update provider
    bioController.addListener(() {
      ref.read(experienceBioProvider.notifier).state = bioController.text;
    });
  }

  @override
  void dispose() {
    bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final experiencesAsync = ref.watch(experiencesProvider);
    final selectedIds = ref.watch(selectedExperienceIdsProvider);
    final bioText = ref.watch(experienceBioProvider);

    void toggleSelect(int id) {
      ref.read(selectedExperienceIdsProvider.notifier).toggle(id);
    }

    void onNext() {
      final selected = ref.read(selectedExperienceIdsProvider);
      final bio = ref.read(experienceBioProvider);
      debugPrint('Selected experience ids: $selected');
      debugPrint('Bio: $bio');

      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const OnboardingQuestionScreen()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          )
        ],
        centerTitle: true,
        title: const Text(
          'Experience Selection',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const Text(
                "01",
                style: TextStyle(color: Colors.white24, fontSize: 14),
              ),
              const SizedBox(height: 8),
              const Text(
                "What kind of hotspots do you want to host?",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),

              // Experiences Section
              experiencesAsync.when(
                data: (list) => SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final exp = list[index];
                      final isSelected = selectedIds.contains(exp.id);

                      return GestureDetector(
                        onTap: () => toggleSelect(exp.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(right: 12),
                          width: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: NetworkImage(exp.imageUrl),
                              fit: BoxFit.cover,
                              colorFilter: isSelected
                                  ? null
                                  : const ColorFilter.mode(
                                      Colors.grey,
                                      BlendMode.saturation,
                                    ),
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                loading: () => const SizedBox(
                  height: 110,
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
                error: (err, st) => SizedBox(
                  height: 110,
                  child: Center(
                    child: Text(
                      'Failed to load experiences: $err',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Description Field
              TextField(
                controller: bioController,
                maxLength: 250,
                maxLines: 5,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "/ Describe your perfect hotspot",
                  hintStyle: const TextStyle(color: Colors.white24),
                  filled: true,
                  fillColor: Colors.black,
                  counterStyle: const TextStyle(color: Colors.white30),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                ),
              ),

              const Spacer(),

              // Next Button
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: selectedIds.isNotEmpty || bioText.isNotEmpty
                      ? onNext
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    disabledBackgroundColor: Colors.black,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 04),
                    shape: RoundedRectangleBorder(
                      // borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Image.asset('assets/images/next_button.png', fit: BoxFit.contain,) ,
                  
                  // const Text(
                  //   "Next",
                  //   style: TextStyle(
                  //     fontSize: 16,
                  //     color: Colors.black,
                  //     fontWeight: FontWeight.bold,
                  //   ),
                  // ),
                ),
              ),



              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

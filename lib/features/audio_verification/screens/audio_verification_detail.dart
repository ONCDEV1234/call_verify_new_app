
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/audio_verification_controller.dart';
import '../models/audio_verification_model.dart';
import '../widgets/audio_player_custom_widget.dart';

class AudioVerificationDetail extends StatefulWidget {
  const AudioVerificationDetail({super.key});

  @override
  State<AudioVerificationDetail> createState() =>
      _AudioVerificationDetailState();
}

class _AudioVerificationDetailState
    extends State<AudioVerificationDetail> {
  int _durationSeconds = 0;

  static const Color primaryRed = Color(0xFFE8202A);
  static const Color darkRed = Color(0xFFCC101C);
  static const Color lightRed = Color(0xFFFFF0F0);
  static const Color backgroundColor = Color(0xFFF8F8F8);
  static const Color darkText = Color(0xFF242424);
  static const Color secondaryText = Color(0xFF777777);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AudioVerificationController>();

    final response = controller.selectedResponse.value;
    final audio = controller.selectedAudio.value;

    if (response == null || audio == null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text('Audio Detail'),
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('No audio selected. Please go back.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,

      // ------------------------------------------------
      // APP BAR
      // ------------------------------------------------

      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Audio Verification',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              'Listen and verify recording',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),

      // ------------------------------------------------
      // BOTTOM CONTINUE BUTTON
      // ------------------------------------------------

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            height: 53,
            child: ElevatedButton(
              onPressed: () {
                Get.toNamed(
                  '/audio-verification/submit',
                  arguments: {
                    'audioTotalSeconds': _durationSeconds,
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                foregroundColor: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fact_check_outlined,
                    size: 21,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'Continue to Verification',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 19,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      // ------------------------------------------------
      // BODY
      // ------------------------------------------------

      body: ListView(
        padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
        children: [
          // Response header
          _buildResponseHeader(response),

          const SizedBox(height: 15),

          // Audio information
          _buildAudioInformation(audio),

          const SizedBox(height: 18),

          // Player heading
          _buildSectionHeading(
            icon: Icons.headphones_rounded,
            title: 'Audio Recording',
            subtitle: 'Listen carefully before verification',
          ),

          const SizedBox(height: 10),

          // Custom audio player
          _buildAudioPlayer(
            controller: controller,
            responseId: response.responseId,
            audioUrl: audio.url,
          ),

          const SizedBox(height: 20),

          // Questions and answers
          _buildQuestionsSection(response),

          const SizedBox(height: 20),

          // Verification reminder
          _buildVerificationReminder(),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // ============================================================
  // RESPONSE HEADER
  // ============================================================


  Widget _buildResponseHeader(AudioVerificationResponse response) {
    final phone = _getResponsePhone(response);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            primaryRed,
            darkRed,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: primaryRed.withOpacity(0.13),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Response ID and verification status
          Row(
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                color: Colors.white70,
                size: 17,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Response #${response.responseId}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _verificationBadge(response.isVerifiedByCaller),
            ],
          ),

          const SizedBox(height: 10),

          // Phone number and verification status
          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                color: Colors.white70,
                size: 14,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  phone.isEmpty ? 'Phone not available' : phone,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_outlined,
                color: Colors.white70,
                size: 14,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  response.verificationStatus,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }




  Widget _verificationBadge(bool verified) {
    final color = verified ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified
                ? Icons.verified_rounded
                : Icons.pending_outlined,
            color: color,
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            verified ? 'Verified' : 'Pending',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // AUDIO INFORMATION CARD
  // ============================================================


  Widget _buildAudioInformation(AudioVerificationFile audio) {
    final controller = Get.find<AudioVerificationController>();
    final audioFiles =
        controller.selectedResponse.value?.audioFiles ?? [];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          // Audio icon
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: lightRed,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.headphones_rounded,
              color: primaryRed,
              size: 21,
            ),
          ),

          const SizedBox(width: 10),

          // Audio name and selector
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'SELECTED RECORDING',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),

                const SizedBox(height: 3),

                if (audioFiles.length > 1)
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: audioFiles.any((item) => item.url == audio.url)
                          ? audio.url
                          : null,
                      isExpanded: true,
                      isDense: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: primaryRed,
                        size: 19,
                      ),
                      hint: const Text(
                        'Select audio',
                        style: TextStyle(
                          color: darkText,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      items: audioFiles.asMap().entries.map((entry) {
                        final index = entry.key;
                        final file = entry.value;

                        final name = file.fieldName.trim().isEmpty
                            ? 'Audio ${index + 1}'
                            : file.fieldName;

                        return DropdownMenuItem<String>(
                          value: file.url,
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: darkText,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (selectedUrl) {
                        if (selectedUrl == null) return;

                        final selectedAudio = audioFiles.firstWhere(
                              (item) => item.url == selectedUrl,
                        );

                        // Update selected audio.
                        controller.selectedAudio.value = selectedAudio;

                        // Rebuild detail screen and reload player.
                        if (mounted) {
                          setState(() {
                            _durationSeconds = 0;
                          });
                        }
                      },
                    ),
                  )
                else
                  Text(
                    audio.fieldName.trim().isEmpty
                        ? 'Audio Recording'
                        : audio.fieldName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: darkText,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Number of audio recordings
          if (audioFiles.length > 1)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: lightRed,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${audioFiles.length} Audios',
                style: const TextStyle(
                  color: primaryRed,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.green,
              size: 19,
            ),
        ],
      ),
    );
  }


  // ============================================================
  // AUDIO PLAYER
  // ============================================================



  Widget _buildAudioPlayer({
    required AudioVerificationController controller,
    required int responseId,
    required String audioUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Compact Audio Verification Banner
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/audio_verification_banner.png',
              width: double.infinity,
              height: 110,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 7),

          // Existing custom audio player
          AudioPlayerCustomWidget(
            key: ValueKey('$responseId:$audioUrl'),
            controller: controller,
            responseId: responseId,
            audioUrl: audioUrl,
            onDurationChanged: (seconds) {
              if (!mounted) return;

              setState(() {
                _durationSeconds = seconds;
              });
            },
          ),


        ],
      ),
    );
  }



  // ============================================================
  // QUESTIONS AND ANSWERS
  // ============================================================

  Widget _buildQuestionsSection(
      AudioVerificationResponse response,
      ) {
    final questions = response.questionsAndAnswers;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 4,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            13,
            0,
            13,
            13,
          ),
          leading: Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: lightRed,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.quiz_outlined,
              color: primaryRed,
              size: 22,
            ),
          ),
          title: const Text(
            'Questions & Answers',
            style: TextStyle(
              color: darkText,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            '${questions.length} questions available',
            style: const TextStyle(
              color: secondaryText,
              fontSize: 11,
            ),
          ),
          children: [
            if (questions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'No questions and answers available.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
              )
            else
              ...questions.asMap().entries.map(
                    (entry) {
                  return _buildQuestionItem(
                    entry.key + 1,
                    entry.value,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionItem(
      int index,
      AudioQuestionAnswer question,
      ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 24,
                width: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: lightRed,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    color: primaryRed,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  question.label.isEmpty
                      ? question.fieldName
                      : question.label,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              if (question.fieldType.isNotEmpty)
                _questionTag(question.fieldType),
              if (question.fieldName.isNotEmpty)
                _questionTag(question.fieldName),
            ],
          ),

          const SizedBox(height: 9),

          const Text(
            'Answer',
            style: TextStyle(
              color: secondaryText,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
            ),
            child: SelectableText(
              question.formattedAnswer,
              style: const TextStyle(
                color: darkText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _questionTag(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: lightRed,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: primaryRed,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ============================================================
  // SECTION HEADING
  // ============================================================

  Widget _buildSectionHeading({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          height: 39,
          width: 39,
          decoration: BoxDecoration(
            color: lightRed,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: primaryRed,
            size: 21,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: darkText,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // VERIFICATION REMINDER
  // ============================================================

  Widget _buildVerificationReminder() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withOpacity(0.20),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: Colors.orange,
            size: 21,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Before You Continue',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Review the submitted answers and listen to the audio recording carefully. Then proceed to the verification form.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  String _getResponsePhone(
      AudioVerificationResponse response,
      ) {
    if (response.phone.trim().isNotEmpty) {
      return response.phone.trim();
    }

    for (final question in response.questionsAndAnswers) {
      final field = question.fieldName.toLowerCase();
      final label = question.label.toLowerCase();

      if (field.contains('mobile') ||
          field.contains('phone') ||
          label.contains('mobile number') ||
          label.contains('phone number')) {
        final answer = question.formattedAnswer;

        if (answer != '—') return answer;
      }
    }

    return '';
  }

  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date).toLocal();

      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year;

      final hour = parsed.hour.toString().padLeft(2, '0');
      final minute = parsed.minute.toString().padLeft(2, '0');

      return '$day/$month/$year $hour:$minute';
    } catch (_) {
      return date;
    }
  }
}

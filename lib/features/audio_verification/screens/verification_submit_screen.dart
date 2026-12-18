
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/route/app_routes.dart';
import '../controllers/audio_verification_controller.dart';

class VerificationSubmitScreen extends StatefulWidget {
  const VerificationSubmitScreen({super.key});

  @override
  State<VerificationSubmitScreen> createState() =>
      _VerificationSubmitScreenState();
}

class _VerificationSubmitScreenState
    extends State<VerificationSubmitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _remarks = TextEditingController();

  static const Color primaryRed = Color(0xFFE8202A);
  static const Color darkRed = Color(0xFFCC101C);
  static const Color lightRed = Color(0xFFFFF0F0);
  static const Color backgroundColor = Color(0xFFF8F8F8);
  static const Color darkText = Color(0xFF242424);
  static const Color secondaryText = Color(0xFF777777);

  String? _status;
  int _audioTotalSeconds = 0;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;

    if (args is Map && args['audioTotalSeconds'] is int) {
      _audioTotalSeconds = args['audioTotalSeconds'] as int;
    }
  }

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _submitVerification(
      AudioVerificationController controller,
      ) async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final success = await controller.submitVerification(
      status: _status!,
      remarks: _remarks.text.trim(),
      audioTotalSeconds: _audioTotalSeconds,
    );

    if (!mounted || !success) return;

    _showSuccessDialog(controller);
  }

  void _showSuccessDialog(
      AudioVerificationController controller,
      ) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.all(23),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 75,
                width: 75,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF8EF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF22A45A),
                  size: 49,
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'Verification Successful!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: darkText,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your audio verification has been submitted successfully.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    Get.back();

                    Get.until(
                          (route) =>
                      route.settings.name ==
                          AppRoutes.AUDIO_VERIFICATION_LIST,
                    );

                    await controller.refreshResponses();
                  },
                  child: const Text(
                    'Back to Audio List',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AudioVerificationController>();

    final response = controller.selectedResponse.value;

    return Scaffold(
      backgroundColor: backgroundColor,

      // APP BAR
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        title: const Text(
          'Submit Verification',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      // FIXED BOTTOM BUTTON
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 12),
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
          child: Obx(
                () => SizedBox(
              height: 51,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => _submitVerification(controller),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                  primaryRed.withOpacity(0.6),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: controller.isSubmitting.value
                    ? const SizedBox(
                  height: 21,
                  width: 21,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.3,
                    color: Colors.white,
                  ),
                )
                    : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 19,
                    ),
                    SizedBox(width: 9),
                    Text(
                      'Submit Verification',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 7),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),

      // BODY
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(15, 16, 15, 22),
          children: [
            // TOP HEADER
            _buildHeader(response?.responseId),

            const SizedBox(height: 20),

            // STATUS SECTION
            _buildSectionTitle(
              icon: Icons.fact_check_outlined,
              title: 'Verification Status',
              subtitle: 'Select the appropriate result',
            ),

            const SizedBox(height: 11),

            _buildStatusCard(controller),

            const SizedBox(height: 20),

            // REMARKS SECTION
            _buildSectionTitle(
              icon: Icons.edit_note_rounded,
              title: 'Verification Remarks',
              subtitle: 'Add additional information if required',
            ),

            const SizedBox(height: 11),

            _buildRemarksCard(),

            const SizedBox(height: 17),

            // ERROR MESSAGE
            Obx(
                  () => controller.submitError.value.isEmpty
                  ? const SizedBox.shrink()
                  : _buildErrorMessage(
                controller.submitError.value,
              ),
            ),

            const SizedBox(height: 12),

            // REMINDER
            _buildReminder(),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(int? responseId) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            primaryRed,
            darkRed,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: primaryRed.withOpacity(0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 47,
            width: 47,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.headphones_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Audio Verification',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Complete Your Review',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (responseId != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Response #$responseId',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(
            Icons.verified_user_outlined,
            color: Colors.white70,
            size: 30,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          height: 37,
          width: 37,
          decoration: BoxDecoration(
            color: lightRed,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: primaryRed,
            size: 20,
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
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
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
  // STATUS CARD
  // ============================================================

  Widget _buildStatusCard(
      AudioVerificationController controller,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                color: primaryRed,
                size: 16,
              ),
              SizedBox(width: 7),
              Text(
                'Choose Verification Result',
                style: TextStyle(
                  color: darkText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _status,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: primaryRed,
            ),
            decoration: InputDecoration(
              hintText: 'Select verification status',
              hintStyle: const TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
              prefixIcon: const Icon(
                Icons.fact_check_outlined,
                color: primaryRed,
                size: 19,
              ),
              filled: true,
              fillColor: const Color(0xFFFFFAFA),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 13,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide(
                  color: Colors.grey.shade200,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide(
                  color: Colors.grey.shade200,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: primaryRed,
                  width: 1.3,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: primaryRed,
                ),
              ),
            ),
            items: controller.statusOptions.map((status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status,
                  style: const TextStyle(
                    color: darkText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _status = value);
            },
            validator: (value) {
              return value == null
                  ? 'Please select a verification status.'
                  : null;
            },
          ),
          if (_status != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: lightRed,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: primaryRed,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Selected: $_status',
                    style: const TextStyle(
                      color: primaryRed,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // REMARKS CARD
  // ============================================================

  Widget _buildRemarksCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.notes_rounded,
                color: primaryRed,
                size: 17,
              ),
              SizedBox(width: 7),
              Text(
                'Additional Remarks',
                style: TextStyle(
                  color: darkText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 5),
              Text(
                '(Optional)',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _remarks,
            maxLines: 4,
            minLines: 3,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(
              color: darkText,
              fontSize: 12,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText:
              'Write your observations or verification remarks here...',
              hintStyle: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
              filled: true,
              fillColor: const Color(0xFFFFFAFA),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: Colors.grey.shade200,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: Colors.grey.shade200,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: primaryRed,
                  width: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR MESSAGE
  // ============================================================

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: primaryRed.withOpacity(0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: primaryRed,
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: darkRed,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // REMINDER
  // ============================================================

  Widget _buildReminder() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: Colors.orange.withOpacity(0.18),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: Colors.orange,
            size: 19,
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Please verify the selected recording carefully before submitting. Your verification result will be saved once submission is successful.',
              style: TextStyle(
                color: darkText,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

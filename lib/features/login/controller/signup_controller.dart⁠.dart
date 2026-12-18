import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_provider.dart';
import '../model/login_model.dart';
import '../screen/otp_verify_screen.dart';
import 'auth_service.dart';

class SignupController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();
  final ApiProvider _api = Get.find<ApiProvider>();
  final formKey = GlobalKey<FormState>();
  final page = 0.obs;
  final isLoadingLookups = false.obs;
  final states = <Map<String, dynamic>>[].obs;
  final districts = <Map<String, dynamic>>[].obs;
  final selectedState = Rxn<Map<String, dynamic>>();
  final selectedDistrict = Rxn<Map<String, dynamic>>();
  final selectedGender = RxnString();
  final selectedDesignation = RxnString();
  final isUploading = false.obs;
  final uploadStatus = ''.obs;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final dobController = TextEditingController();
  final mobileController = TextEditingController();
  final relationNameController = TextEditingController();
  final relationMobileController = TextEditingController();
  final addressController = TextEditingController();
  final aadharNumberController = TextEditingController();
  final panNumberController = TextEditingController();

  final selectedDate = Rxn<DateTime>();
  final aadharImageUrl = ''.obs;
  final panImageUrl = ''.obs;
  final profilePhotoUrl = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadStates();
  }

  Future<void> pickDateOfBirth(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFD71920),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF222222),
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    selectedDate.value = picked;
    dobController.text = '${picked.year.toString().padLeft(4, '0')}-'
        '${picked.month.toString().padLeft(2, '0')}-'
        '${picked.day.toString().padLeft(2, '0')}';
  }

  Future<void> loadStates() async {
    isLoadingLookups.value = true;
    try {
      final response = await _api.get(
        '${ApiProvider.apiPrefix}/lookup/states',
      );
      final raw = response['data'];
      if (raw is List) {
        states.assignAll(
          raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
      }
    } catch (e) {
      _showError(
        'Unable to load states. Please check your internet and try again.',
      );
    } finally {
      isLoadingLookups.value = false;
    }
  }

  Future<void> onStateChanged(Map<String, dynamic>? state) async {
    selectedState.value = state;
    selectedDistrict.value = null;
    districts.clear();
    final id = state?['id'];
    if (id == null) return;
    try {
      final response = await _api.get(
        '${ApiProvider.apiPrefix}/lookup/states/$id/districts',
      );
      final raw = response['data'];
      if (selectedState.value?['id'] != id) return;
      if (raw is List) {
        districts.assignAll(
          raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
        );
      }
    } catch (_) {
      _showError('Unable to load districts for the selected state.');
    }
  }

  Future<void> chooseAndUploadImage(String kind) async {
    if (isUploading.value || _auth.isLoading.value) return;
    isUploading.value = true;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1800,
      );
      if (picked == null) return;
      final file = File(picked.path);
      final fileName = picked.name;
      final contentType = _contentType(fileName);
      uploadStatus.value = 'Uploading ${_labelFor(kind)}...';

      // Signup-specific presign request; do not alter the existing survey
      // upload method.
      final presign = await _api.post(
        '${ApiProvider.apiPrefix}/media/presign',
        {
          'file_name': fileName,
          'content_type': contentType,
          'folder': 'mobile-kyc',
        },
      );
      final payload = presign['data'] is Map
          ? Map<String, dynamic>.from(presign['data'] as Map)
          : presign;
      final uploadUrl = payload['upload_url']?.toString();
      final fileUrl = payload['file_url']?.toString();
      if (uploadUrl == null ||
          fileUrl == null ||
          uploadUrl.isEmpty ||
          fileUrl.isEmpty) {
        throw Exception('The server did not return an upload URL.');
      }
      final uploaded = await _api.uploadFileToS3(
        presignedUrl: uploadUrl,
        file: file,
        contentType: contentType,
      );
      if (!uploaded) throw Exception('Image upload failed. Please try again.');
      if (kind == 'aadhar') aadharImageUrl.value = fileUrl;
      if (kind == 'pan') panImageUrl.value = fileUrl;
      if (kind == 'profile') profilePhotoUrl.value = fileUrl;
      Get.snackbar(
        'Upload complete',
        '${_labelFor(kind)} uploaded successfully.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      _showError('Could not upload ${_labelFor(kind).toLowerCase()}. Please try again.');
    } finally {
      isUploading.value = false;
      uploadStatus.value = '';
    }
  }

  String _contentType(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  String _labelFor(String kind) => switch (kind) {
    'aadhar' => 'Aadhaar image',
    'pan' => 'PAN image',
    _ => 'Profile photo',
  };

  bool validatePage(int index) {
    if (index == 0) {
      final fullName = nameController.text.trim();
      final email = emailController.text.trim();
      final mobile = mobileController.text.trim();
      final namePattern = RegExp(r"^[A-Za-z]+(?:[ '-][A-Za-z]+)*$");

      if (fullName.isEmpty || !namePattern.hasMatch(fullName)) {
        _showError('Enter a valid full name using letters only.');
        return false;
      }
      if (email.isEmpty || !GetUtils.isEmail(email)) {
        _showError('Enter a valid email address, e.g. example@gmail.com.');
        return false;
      }
      if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile)) {
        _showError('Enter a valid 10-digit Indian mobile number.');
        return false;
      }
      if (dobController.text.trim().isEmpty || selectedDate.value == null) {
        _showError('Please select your date of birth.');
        return false;
      }
      if (selectedGender.value == null || selectedGender.value!.isEmpty) {
        _showError('Please select your gender.');
        return false;
      }
    }
    return true;
  }

  void nextPage() {
    if (!validatePage(page.value)) return;
    if (page.value < 2) page.value++;
  }

  void previousPage() {
    if (page.value > 0) page.value--;
  }

  Future<void> submitSignup() async {
    if (_auth.isLoading.value || isUploading.value) return;
    FocusScope.of(Get.context!).unfocus();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (!validatePage(0)) {
      return;
    }
    if (dobController.text.trim().isEmpty || selectedDate.value == null) {
      _showError('Please select your date of birth.');
      return;
    }
    if (selectedGender.value == null || selectedGender.value!.isEmpty) {
      _showError('Please select your gender.');
      return;
    }

    if (isUploading.value) {
      _showError('Please wait for the current image upload to finish.');
      return;
    }

    final fullNameParts = nameController.text.trim().split(RegExp(r'\s+'));
    final request = MobileSignupRequest(
      name: nameController.text.trim(),
      firstName: fullNameParts.first,
      lastName: fullNameParts.length > 1 ? fullNameParts.skip(1).join(' ') : '',
      email: emailController.text.trim(),
      dateOfBirth: dobController.text.trim(),
      mobile: mobileController.text.trim(),
      gender: selectedGender.value ?? '',
      state: selectedState.value?['name']?.toString() ?? '',
      district: selectedDistrict.value?['name']?.toString() ?? '',
      designation: selectedDesignation.value ?? '',
      aadharNumber: aadharNumberController.text.trim(),
      panNumber: panNumberController.text.trim(),
      aadharImageUrl: aadharImageUrl.value,
      panImageUrl: panImageUrl.value,
      relationName: relationNameController.text.trim(),
      relationMobile: relationMobileController.text.trim(),
      address: addressController.text.trim(),
      profilePhotoUrl: profilePhotoUrl.value,
    );

    final success = await _auth.sendMobileSignupOtp(request: request);
    if (!success) {
      _showError(_auth.errorMessage.value ?? 'Unable to send OTP.');
      return;
    }
    Get.to(
          () => OtpVerifyScreen(
        flow: OtpFlow.signup,
        mobile: request.mobile,
        signupRequest: request,
      ),
    );
  }

  void _showError(String message) => Get.snackbar(
    'Signup',
    message,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(16),
    backgroundColor: const Color(0xFFD71920),
    colorText: Colors.white,
    duration: const Duration(seconds: 4),
  );

  @override
  void onClose() {
    for (final controller in [
      nameController,
      emailController,
      dobController,
      mobileController,
      relationNameController,
      relationMobileController,
      addressController,
      aadharNumberController,
      panNumberController,
    ]) {
      controller.dispose();
    }
    super.onClose();
  }
}

// Compatibility fallback if Calling App's ApiProvider does not yet expose
// uploadFileToS3. An existing instance method takes precedence over this
// extension. Do not attach API authorization headers to the presigned URL.
extension _SignupPresignedUpload on ApiProvider {
  Future<bool> uploadFileToS3({
    required String presignedUrl,
    required File file,
    required String contentType,
  }) async {
    final uri = Uri.parse(presignedUrl);
    if (uri.scheme != 'https' || uri.host.isEmpty) return false;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 60);
    try {
      final request = await client.putUrl(uri).timeout(const Duration(seconds: 60));
      request.followRedirects = false;
      request.headers.set(HttpHeaders.contentTypeHeader, contentType);
      request.contentLength = await file.length();
      await request.addStream(file.openRead()).timeout(const Duration(seconds: 120));
      final response = await request.close().timeout(const Duration(seconds: 120));
      await response.drain<void>().timeout(const Duration(seconds: 120));
      return response.statusCode >= 200 && response.statusCode < 300;
    } finally {
      client.close(force: true);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controller/auth_service.dart';
import '../controller/signup_controller.dart⁠.dart';



class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  static const Color _red = Color(0xFFD71920);
  static const Color _text = Color(0xFF222222);
  static const Color _grey = Color(0xFF777777);
  static const Color _border = Color(0xFFE5E7EB);
  static const Color _background = Color(0xFFF7F8FA);

  @override
  Widget build(BuildContext context) {
    final c = Get.put(SignupController());
    final auth = Get.find<AuthService>();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _red,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Create Account',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: c.formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              const Text(
                'Registration Form',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _text,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Enter your details below to create your account.',
                style: TextStyle(fontSize: 13, color: _grey),
              ),
              const SizedBox(height: 20),
              Center(
                child: Obx(
                      () => InkWell(
                    onTap: c.isUploading.value
                        ? null
                        : () => c.chooseAndUploadImage('profile'),
                    borderRadius: BorderRadius.circular(70),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: _red, width: 2),
                            image: c.profilePhotoUrl.value.isNotEmpty
                                ? DecorationImage(
                              image: NetworkImage(c.profilePhotoUrl.value),
                              fit: BoxFit.cover,
                            )
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: _red.withOpacity(.12),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: c.profilePhotoUrl.value.isEmpty
                              ? const Icon(Icons.person_outline,
                              size: 52, color: Color(0xFFB8B8B8))
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 2,
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: const BoxDecoration(
                              color: _red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt,
                                size: 17, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text('Add profile photo (optional)',
                    style: TextStyle(fontSize: 12, color: _grey)),
              ),
              const SizedBox(height: 22),
              _sectionTitle('Personal details', Icons.person_outline),
              _field(
                c.nameController,
                'Full name *',
                Icons.person_outline,
                requiredField: true,
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Full name is required';
                  if (!RegExp(r"^[A-Za-z]+(?:[ '-][A-Za-z]+)*$").hasMatch(v)) {
                    return 'Enter a valid name using letters only';
                  }
                  return null;
                },
                capitalization: TextCapitalization.words,
              ),
              _field(
                c.emailController,
                'Email address *',
                Icons.email_outlined,
                requiredField: true,
                keyboard: TextInputType.emailAddress,
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Email address is required';
                  if (!GetUtils.isEmail(v)) {
                    return 'Enter a valid email, e.g. example@gmail.com';
                  }
                  return null;
                },
              ),
              _field(
                c.mobileController,
                '10-digit mobile number *',
                Icons.phone_android_outlined,
                keyboard: TextInputType.phone,
                maxLength: 10,
                prefixText: '+91  ',
                requiredField: true,
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isEmpty) return 'Mobile number is required';
                  if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(v)) {
                    return 'Enter all 10 digits of a valid mobile number';
                  }
                  return null;
                },
              ),
              _twoColumnFields(
                context,
                Obx(
                      () => _select<String>(
                    'Gender *',
                    c.selectedGender.value,
                    const ['Male', 'Female', 'Other'],
                        (value) => c.selectedGender.value = value,
                    Icons.wc_outlined,
                  ),
                ),
                _field(
                  c.dobController,
                  'Date of birth *',
                  Icons.calendar_month_outlined,
                  requiredField: true,
                  readOnly: true,
                  onTap: () => c.pickDateOfBirth(context),
                  suffix: const Icon(
                    Icons.calendar_today_outlined,
                    size: 17,
                    color: _grey,
                  ),
                ),
              ),
              _sectionTitle('Location & work', Icons.location_on_outlined),
              Obx(() {
                if (c.isLoadingLookups.value && c.states.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(color: _red),
                  );
                }
                return _select<Map<String, dynamic>>(
                  'State',
                  c.selectedState.value,
                  c.states.toList(),
                  c.onStateChanged,
                  Icons.map_outlined,
                  labelOf: (item) => item['name']?.toString() ?? '',
                );
              }),
              Obx(
                    () => _select<Map<String, dynamic>>(
                  'District',
                  c.selectedDistrict.value,
                  c.districts.toList(),
                      (value) => c.selectedDistrict.value = value,
                  Icons.location_city_outlined,
                  labelOf: (item) => item['name']?.toString() ?? '',
                  enabled: c.selectedState.value != null,
                ),
              ),
              Obx(
                    () => _select<String>(
                  'Designation',
                  c.selectedDesignation.value,
                  const ['Employee', 'Surveyor', 'Vendor'],
                      (value) => c.selectedDesignation.value = value,
                  Icons.work_outline,
                ),
              ),
              _field(
                c.addressController,
                'Full address',
                Icons.home_outlined,
                maxLines: 2,
                capitalization: TextCapitalization.sentences,
              ),
              _sectionTitle('KYC documents', Icons.verified_user_outlined),
              _field(
                c.aadharNumberController,
                'Aadhaar number',
                Icons.badge_outlined,
                keyboard: TextInputType.number,
                maxLength: 12,
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isNotEmpty && !RegExp(r'^\d{12}$').hasMatch(v)) {
                    return 'Aadhaar must contain 12 digits';
                  }
                  return null;
                },
              ),
              Obx(
                    () => _uploadTile(
                  'Upload Aadhaar image',
                  c.aadharImageUrl.value,
                      () => c.chooseAndUploadImage('aadhar'),
                ),
              ),
              _field(
                c.panNumberController,
                'PAN number',
                Icons.credit_card_outlined,
                capitalization: TextCapitalization.characters,
                maxLength: 10,
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isNotEmpty &&
                      !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$')
                          .hasMatch(v.toUpperCase())) {
                    return 'Enter a valid PAN number';
                  }
                  return null;
                },
              ),
              Obx(
                    () => _uploadTile(
                  'Upload PAN image',
                  c.panImageUrl.value,
                      () => c.chooseAndUploadImage('pan'),
                ),
              ),
              _sectionTitle('Emergency contact', Icons.contact_phone_outlined),
              _field(
                c.relationNameController,
                'Contact person name',
                Icons.person_outline,
                capitalization: TextCapitalization.words,
              ),
              _field(
                c.relationMobileController,
                'Contact person mobile',
                Icons.phone_outlined,
                keyboard: TextInputType.phone,
                maxLength: 10,
                validator: (value) {
                  final v = value?.trim() ?? '';
                  if (v.isNotEmpty && !RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
                    return 'Enter a valid 10-digit mobile number';
                  }
                  return null;
                },
              ),
              Obx(() {
                final message = auth.errorMessage.value;
                if (message == null || message.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Container(
                  margin: const EdgeInsets.only(top: 4, bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _red.withOpacity(.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _red.withOpacity(.18)),
                  ),
                  child: Text(
                    message,
                    style: const TextStyle(color: _red, fontSize: 12),
                  ),
                );
              }),
              Obx(() {
                final loading = auth.isLoading.value || c.isUploading.value;
                return SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: loading ? null : c.submitSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _red,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _red.withOpacity(.5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Text(
                      'Submit & Send OTP',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Already have an account? Login',
                    style: TextStyle(
                      color: _red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Powered by ',
                        style: TextStyle(fontSize: 11, color: _grey),
                      ),
                      TextSpan(
                        text: 'LeadTech',
                        style: TextStyle(
                          fontSize: 11,
                          color: _red,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: _red),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: _text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoColumnFields(
      BuildContext context,
      Widget first,
      Widget second,
      ) {
    if (MediaQuery.of(context).size.width < 370) {
      return Column(children: [first, second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 10),
        Expanded(child: second),
      ],
    );
  }

  Widget _uploadTile(String title, String url, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                url.isEmpty
                    ? Icons.cloud_upload_outlined
                    : Icons.check_circle_outline,
                color: url.isEmpty ? _grey : Colors.green,
                size: 21,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      url.isEmpty ? 'Tap to choose an image' : 'Uploaded',
                      style: const TextStyle(fontSize: 11, color: _grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
      TextEditingController controller,
      String hint,
      IconData icon, {
        TextInputType? keyboard,
        bool readOnly = false,
        VoidCallback? onTap,
        Widget? suffix,
        int? maxLength,
        int maxLines = 1,
        bool requiredField = false,
        TextCapitalization capitalization = TextCapitalization.none,
        String? prefixText,
        String? Function(String?)? validator,
        List<TextInputFormatter>? inputFormatters,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        readOnly: readOnly,
        onTap: onTap,
        maxLength: maxLength,
        maxLines: maxLines,
        textCapitalization: capitalization,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        inputFormatters: inputFormatters ??
            (hint.toLowerCase().contains('mobile') ||
                hint.toLowerCase().contains('aadhaar')
                ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
                : (hint.toLowerCase().contains('name')
                ? <TextInputFormatter>[
              FilteringTextInputFormatter.allow(
                RegExp(r"[a-zA-Z '-]"),
              ),
            ]
                : null)),
        validator: validator ??
            (requiredField
                ? (value) {
              final v = value?.trim() ?? '';
              if (v.isEmpty) return 'This field is required';
              return null;
            }
                : null),
        style: const TextStyle(fontSize: 13, color: _text),
        decoration: InputDecoration(
          counterText: '',
          hintText: requiredField ? null : hint,
          label: requiredField
              ? Text.rich(
            TextSpan(
              text: hint.replaceFirst(RegExp(r'\s*\*$'), ''),
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF777777),
              ),
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: _red,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
              : null,
          hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF999999)),
          prefixIcon: Icon(icon, size: 19, color: _grey),
          prefixText: prefixText,
          suffixIcon: suffix,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _red, width: 1.2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _red, width: 1.2),
          ),
        ),
      ),
    );
  }

  Widget _select<T>(
      String label,
      T? value,
      List<T> options,
      ValueChanged<T?> onChanged,
      IconData icon, {
        String Function(T)? labelOf,
        bool enabled = true,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<T>(
        value: options.contains(value) ? value : null,
        isExpanded: true,
        items: options
            .map(
              (option) => DropdownMenuItem<T>(
            value: option,
            child: Text(
              labelOf != null ? labelOf(option) : option.toString(),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: _text),
            ),
          ),
        )
            .toList(),
        onChanged: enabled ? onChanged : null,
        decoration: InputDecoration(
          hintText: label.endsWith('*') ? null : label,
          label: label.endsWith('*')
              ? Text.rich(
            TextSpan(
              text: label.substring(0, label.length - 1).trimRight(),
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF777777),
              ),
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: _red,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
              : null,
          hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF999999)),
          prefixIcon: Icon(icon, size: 19, color: _grey),
          filled: true,
          fillColor: enabled ? Colors.white : const Color(0xFFF0F0F0),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _red, width: 1.2),
          ),
        ),
      ),
    );
  }
}

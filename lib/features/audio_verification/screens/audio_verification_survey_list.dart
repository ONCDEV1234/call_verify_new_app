
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/audio_verification_controller.dart';

class AudioVerificationSurveyList
    extends StatefulWidget {
  const AudioVerificationSurveyList({super.key});

  @override
  State<AudioVerificationSurveyList> createState() =>
      _AudioVerificationSurveyListState();
}

class _AudioVerificationSurveyListState
    extends State<AudioVerificationSurveyList> {
  final AudioVerificationController controller =
  Get.find<AudioVerificationController>();

  final TextEditingController searchController =
  TextEditingController();

  static const Color primaryRed = Color(0xFFE8202A);
  static const Color lightRed = Color(0xFFFFF0F0);
  static const Color darkText = Color(0xFF242424);
  static const Color secondaryText = Color(0xFF777777);
  static const Color backgroundColor = Color(0xFFF7F7F7);

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      // RED APP BAR
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        toolbarHeight: 55,
        title: const Text(
          'Audio Verification',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: controller.fetchSurveyQueue,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: Column(
        children: [
          // SEARCH BAR
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search surveys...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: secondaryText,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: secondaryText,
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 17,
                  ),
                )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: primaryRed,
                    width: 1,
                  ),
                ),
              ),
            ),
          ),

          // SURVEY LIST
          Expanded(
            child: Obx(() {
              if (controller.isLoadingSurveys.value &&
                  controller.surveys.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: primaryRed,
                  ),
                );
              }

              if (controller.errorMessage.value.isNotEmpty &&
                  controller.surveys.isEmpty) {
                return _buildErrorState();
              }

              if (controller.surveys.isEmpty) {
                return _buildEmptyState();
              }

              final query =
              searchController.text.trim().toLowerCase();

              final filteredSurveys =
              controller.surveys.where((survey) {
                return survey.surveyTitle
                    .toLowerCase()
                    .contains(query) ||
                    survey.surveyCode
                        .toLowerCase()
                        .contains(query);
              }).toList();

              return RefreshIndicator(
                color: primaryRed,
                onRefresh: controller.fetchSurveyQueue,
                child: Column(
                  children: [
                    // LIST HEADER
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        13, 13, 13, 8,
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Surveys',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: darkText,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: lightRed,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${filteredSurveys.length}',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: primaryRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: filteredSurveys.isEmpty
                          ? _buildNoSearchResults()
                          : ListView.builder(
                        physics:
                        const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          12, 2, 12, 15,
                        ),
                        itemCount: filteredSurveys.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: 9,
                            ),
                            child: _buildSurveyCard(
                              filteredSurveys[index],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // COMPACT SURVEY CARD
  Widget _buildSurveyCard(dynamic survey) {
    final int total = survey.totalResponses;
    final int pending = survey.pendingResponses;
    final int completed =
    (total - pending).clamp(0, total);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => controller.openSurvey(survey),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFEAEAEA),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.025),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // TITLE AND PENDING
              Row(
                children: [
                  Container(
                    height: 32,
                    width: 32,
                    decoration: BoxDecoration(
                      color: lightRed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      color: primaryRed,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 9),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          survey.surveyTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: darkText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Code: ${survey.surveyCode}',
                          style: const TextStyle(
                            fontSize: 9,
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _countBadge(
                    icon: Icons.people_alt_outlined,
                    value: pending,
                    label: 'Pending',
                    color: const Color(0xFFB7791F),
                    background: const Color(0xFFFFF4E5),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // COUNTS
              Row(
                children: [
                  Expanded(
                    child: _countItem(
                      label: 'Pending',
                      value: pending,
                      color: const Color(0xFFD58A20),
                    ),
                  ),
                  _verticalDivider(),
                  Expanded(
                    child: _countItem(
                      label: 'Total',
                      value: total,
                      color: darkText,
                    ),
                  ),
                  _verticalDivider(),
                  Expanded(
                    child: _countItem(
                      label: 'Completed',
                      value: completed,
                      color: const Color(0xFF21864B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countBadge({
    required IconData icon,
    required int value,
    required String label,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            '$value $label',
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _countItem({
    required String label,
    required int value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: secondaryText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 27,
      width: 1,
      color: const Color(0xFFEEEEEE),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: primaryRed,
      onRefresh: controller.fetchSurveyQueue,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 130),
          Icon(
            Icons.assignment_outlined,
            size: 40,
            color: Colors.grey,
          ),
          SizedBox(height: 10),
          Center(
            child: Text(
              'No Assigned Surveys',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoSearchResults() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 100),
        Icon(
          Icons.search_off_rounded,
          size: 38,
          color: Colors.grey,
        ),
        SizedBox(height: 10),
        Center(
          child: Text(
            'No matching surveys found',
            style: TextStyle(
              fontSize: 12,
              color: secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: primaryRed,
              size: 35,
            ),
            const SizedBox(height: 10),
            const Text(
              'Unable to Load Surveys',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: darkText,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: controller.fetchSurveyQueue,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/audio_verification_controller.dart';
import '../models/audio_verification_model.dart';

class AudioVerificationAudioList
    extends GetView<AudioVerificationController> {
  const AudioVerificationAudioList({super.key});

  static const Color primaryRed = Color(0xFFE8202A);
  static const Color lightRed = Color(0xFFFFF0F0);
  static const Color backgroundColor = Color(0xFFF8F8F8);
  static const Color darkText = Color(0xFF242424);
  static const Color secondaryText = Color(0xFF777777);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryRed,
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: Obx(
              () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Audio Verification',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                controller.selectedSurvey.value?.surveyTitle ??
                    'Audio List',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => controller.refreshAllData(),
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: RefreshIndicator(
        color: primaryRed,
        onRefresh: controller.refreshAllData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Dashboard
            SliverToBoxAdapter(
              child: _buildDashboard(),
            ),

            // Search and filters
            SliverToBoxAdapter(
              child: _buildFilterSection(),
            ),

            // Response heading
            SliverToBoxAdapter(
              child: _buildResponseHeading(),
            ),

            // Response list
            Obx(() {
              if (controller.isLoadingResponses.value &&
                  controller.responses.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primaryRed,
                    ),
                  ),
                );
              }

              if (controller.errorMessage.value.isNotEmpty &&
                  controller.responses.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildErrorState(),
                );
              }

              if (controller.responses.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final response =
                      controller.responses[index];

                      return _buildResponseCard(response);
                    },
                    childCount: controller.responses.length,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DASHBOARD
  // ============================================================

  Widget _buildDashboard() {
    return Obx(() {
      final data = controller.dashboard.value;

      if (controller.isLoadingDashboard.value && data == null) {
        return Container(
          margin: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: SizedBox(
              height: 25,
              width: 25,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: primaryRed,
              ),
            ),
          ),
        );
      }

      if (data == null) {
        return Container(
          margin: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                color: primaryRed,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Dashboard data unavailable',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkText,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.fetchDashboard,
                child: const Text(
                  'Retry',
                  style: TextStyle(color: primaryRed),
                ),
              ),
            ],
          ),
        );
      }

      final percentage =
          data.overallPercentage.clamp(0.0, 100.0) / 100.0;

      return Container(
        margin: const EdgeInsets.fromLTRB(14, 14, 14, 5),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFE8202A),
              Color(0xFFCC101C),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: primaryRed.withOpacity(0.20),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dashboard title
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'My Dashboard',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.analytics_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Assigned, completed and pending
            Row(
              children: [
                Expanded(
                  child: _dashboardMainStat(
                    title: 'Total Response',
                    value: data.totalAssigned.toString(),
                    icon: Icons.assignment_outlined,
                  ),
                ),
                _verticalDivider(),
                Expanded(
                  child: _dashboardMainStat(
                    title: 'Completed',
                    value: data.totalCompleted.toString(),
                    icon: Icons.check_circle_outline,
                  ),
                ),
                _verticalDivider(),
                Expanded(
                  child: _dashboardMainStat(
                    title: 'Pending',
                    value: data.totalPending.toString(),
                    icon: Icons.pending_actions_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),



            if (controller.dashboardError.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Showing last available dashboard data.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 10,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _dashboardMainStat({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 19,
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 43,
      width: 1,
      color: Colors.white.withOpacity(0.25),
    );
  }



  // ============================================================
  // FILTER SECTION
  // ============================================================

  Widget _buildFilterSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Search & Filter',
            style: TextStyle(
              color: darkText,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 11),

          // Search field
          TextField(
            onChanged: controller.searchResponses,
            decoration: InputDecoration(
              hintText: 'Search response, phone or details...',
              hintStyle: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: primaryRed,
                size: 21,
              ),
              filled: true,
              fillColor: backgroundColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide.none,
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
                ),
              ),
            ),
          ),

          const SizedBox(height: 11),

          Row(
            children: [
              // Status dropdown
              Expanded(
                flex: 3,
                child: Obx(
                      () => DropdownButtonFormField<String>(
                    value: controller.statusFilter.value,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      labelStyle: const TextStyle(
                        color: secondaryText,
                        fontSize: 12,
                      ),
                      prefixIcon: const Icon(
                        Icons.filter_list_rounded,
                        color: primaryRed,
                        size: 19,
                      ),
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: primaryRed,
                        ),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('All'),
                      ),
                      DropdownMenuItem(
                        value: 'pending',
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem(
                        value: 'completed',
                        child: Text('Completed'),
                      ),
                    ],
                    onChanged: controller.changeStatusFilter,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Limit dropdown
              Expanded(
                flex: 2,
                child: Obx(
                      () => DropdownButtonFormField<int>(
                    value: controller.responseLimit.value,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Limit',
                      labelStyle: const TextStyle(
                        color: secondaryText,
                        fontSize: 12,
                      ),
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                        ),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 50,
                        child: Text('50'),
                      ),
                      DropdownMenuItem(
                        value: 100,
                        child: Text('100'),
                      ),
                      DropdownMenuItem(
                        value: 150,
                        child: Text('150'),
                      ),
                      DropdownMenuItem(
                        value: 200,
                        child: Text('200'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        controller.changeResponseLimit(value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Question-based filters
          _buildQuestionFilterSection(),
        ],
      ),
    );
  }

// ============================================================
// COLLAPSIBLE PRIMARY + UNLIMITED SECONDARY QUESTION FILTERS
//
// Replace the previous question-filter section and its helper
// methods with this code inside your Audio List screen State class.
//
// Required controller: the latest AudioVerificationController
// with primaryFilterFieldName, secondaryFilterFieldNames,
// draftFieldFilters, appliedFieldFilters and the methods used below.
// ============================================================

  Widget _buildQuestionFilterSection() {
    return Obx(() {
      final isExpanded = controller.isQuestionFilterExpanded.value;
      final appliedCount = controller.appliedQuestionFilterCount;
      final hasAnyFilter = controller.draftFieldFilters.isNotEmpty ||
          controller.appliedFieldFilters.isNotEmpty;

      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryRed.withOpacity(0.16)),
        ),
        child: Column(
          children: [
            // Parent dropdown header: always visible.
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: controller.toggleQuestionFilterPanel,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: lightRed,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.filter_alt_outlined,
                        color: primaryRed,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Question Filters',
                        style: TextStyle(
                          color: darkText,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (appliedCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: lightRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$appliedCount applied',
                          style: const TextStyle(
                            color: primaryRed,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    IconButton(
                      tooltip: 'Clear all filters',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: hasAnyFilter &&
                          !controller.isClearingQuestionFilters.value
                          ? controller.clearAllQuestionFilters
                          : null,
                      icon: Icon(
                        Icons.clear_all_rounded,
                        size: 20,
                        color: hasAnyFilter
                            ? primaryRed
                            : Colors.grey.shade400,
                      ),
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: primaryRed,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),

            // Keep the initial state compact: no fields are rendered
            // until the parent dropdown is expanded.
            if (!isExpanded && appliedCount > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: controller.appliedFieldFilters.entries.map((entry) {
                      return _buildAppliedQuestionFilterChip(
                        fieldName: entry.key,
                        value: entry.value,
                      );
                    }).toList(),
                  ),
                ),
              ),

            if (isExpanded) ...[
              Divider(height: 1, color: Colors.grey.shade200),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: _buildQuestionFilterBody(),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildQuestionFilterBody() {
    if (controller.isLoadingFilterFields.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: primaryRed,
            ),
          ),
        ),
      );
    }

    if (controller.filterError.value.isNotEmpty) {
      return _buildQuestionFilterError();
    }

    if (controller.filterFields.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Text(
          'No question filters are available for this survey.',
          style: TextStyle(color: secondaryText, fontSize: 11),
        ),
      );
    }

    final primaryName = controller.primaryFilterFieldName.value;
    final primaryField = _findQuestionFilterField(primaryName);
    final primaryValue =
    primaryName == null ? null : controller.draftFieldFilters[primaryName];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Primary Filter',
          style: TextStyle(
            color: primaryRed,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        _buildFilterCaption('Select Field'),
        _buildQuestionFieldDropdown(
          selectedFieldName: primaryName,
          excludedFieldNames: const {},
          hint: 'Select Question',
          onChanged: controller.selectPrimaryFilterQuestion,
        ),
        if (primaryField != null) ...[
          const SizedBox(height: 10),
          _buildFilterCaption('Select Value'),
          _buildQuestionValueDropdown(
            field: primaryField,
            selectedValue: primaryValue,
            hint: 'Select Value',
            onChanged: (value) {
              controller.selectQuestionFilterValue(
                fieldName: primaryField.fieldName,
                value: value,
              );
            },
          ),
        ],

        // Secondary filters appear only after the primary value is selected.
        if (primaryField != null &&
            primaryValue != null &&
            primaryValue.trim().isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Secondary Filters (Optional)',
                  style: TextStyle(
                    color: Color(0xFFE69500),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${controller.secondaryFilterFieldNames.length} added',
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...controller.secondaryFilterFieldNames.asMap().entries.map((entry) {
            final index = entry.key;
            final fieldName = entry.value;
            final field = _findQuestionFilterField(fieldName);
            final selectedValue = fieldName == null
                ? null
                : controller.draftFieldFilters[fieldName];

            final excluded = <String>{};
            if (primaryName != null) excluded.add(primaryName);

            for (var i = 0;
            i < controller.secondaryFilterFieldNames.length;
            i++) {
              if (i == index) continue;
              final otherName = controller.secondaryFilterFieldNames[i];
              if (otherName != null) excluded.add(otherName);
            }

            return Container(
              key: ValueKey('secondary-question-filter-$index'),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFE69500).withOpacity(0.20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Secondary Filter ${index + 1}',
                          style: const TextStyle(
                            color: Color(0xFFE69500),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove this filter',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 30,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          if (fieldName == null) {
                            controller.removeEmptySecondaryFilter(index);
                          } else {
                            controller.removeSecondaryFilter(fieldName);
                          }
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          color: primaryRed,
                          size: 17,
                        ),
                      ),
                    ],
                  ),
                  _buildFilterCaption('Select Sub-Field'),
                  _buildQuestionFieldDropdown(
                    selectedFieldName: fieldName,
                    excludedFieldNames: excluded,
                    hint: 'Select another question',
                    onChanged: (value) {
                      controller.setSecondaryFilterQuestion(
                        index: index,
                        fieldName: value,
                      );
                    },
                  ),
                  if (field != null) ...[
                    const SizedBox(height: 9),
                    _buildFilterCaption('Select Value'),
                    _buildQuestionValueDropdown(
                      field: field,
                      selectedValue: selectedValue,
                      hint: 'Select Value',
                      onChanged: (value) {
                        controller.selectQuestionFilterValue(
                          fieldName: field.fieldName,
                          value: value,
                        );
                      },
                    ),
                  ],
                ],
              ),
            );
          }),

          // Add another row only when the previous secondary filter
          // has both a question and a value selected.
          if (controller.secondaryFilterFieldNames.isEmpty ||
              _canAddAnotherSecondaryFilter())
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: controller.addSecondaryFilter,
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text(
                  'Add Another Filter',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryRed,
                  side: BorderSide(color: primaryRed.withOpacity(0.45)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ),
        ],

        if (controller.draftFieldFilters.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: 13,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Filters to be applied',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: controller.draftFieldFilters.entries.map((entry) {
                    return _buildDraftQuestionFilterChip(
                      fieldName: entry.key,
                      value: entry.value,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: controller.isClearingQuestionFilters.value
                    ? null
                    : controller.clearAllQuestionFilters,
                style: OutlinedButton.styleFrom(
                  foregroundColor: darkText,
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Reset All',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: ElevatedButton(
                onPressed: controller.isLoadingResponses.value
                    ? null
                    : controller.applyQuestionFilters,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool _canAddAnotherSecondaryFilter() {
    if (controller.secondaryFilterFieldNames.isEmpty) return true;

    final lastName = controller.secondaryFilterFieldNames.last;
    if (lastName == null) return false;

    final lastValue = controller.draftFieldFilters[lastName];
    return lastValue != null && lastValue.trim().isNotEmpty;
  }

  AudioVerificationFilterField? _findQuestionFilterField(String? fieldName) {
    if (fieldName == null) return null;

    for (final field in controller.filterFields) {
      if (field.fieldName == fieldName) return field;
    }

    return null;
  }

  Widget _buildFilterCaption(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 3, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: darkText,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildQuestionFieldDropdown({
    required String? selectedFieldName,
    required Set<String> excludedFieldNames,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    final availableFields = controller.filterFields
        .where((field) =>
    !excludedFieldNames.contains(field.fieldName) ||
        field.fieldName == selectedFieldName)
        .toList();

    final validValue = availableFields.any(
          (field) => field.fieldName == selectedFieldName,
    )
        ? selectedFieldName
        : null;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: validValue,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.grey,
            size: 19,
          ),
          items: availableFields.map((field) {
            return DropdownMenuItem<String>(
              value: field.fieldName,
              child: Text(
                field.label.isEmpty ? field.fieldName : field.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: darkText),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildQuestionValueDropdown({
    required AudioVerificationFilterField field,
    required String? selectedValue,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    final validValue =
    field.values.contains(selectedValue) ? selectedValue : null;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: primaryRed.withOpacity(0.45)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: validValue,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: primaryRed,
            size: 19,
          ),
          items: field.values.map((value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: darkText),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildDraftQuestionFilterChip({
    required String fieldName,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.only(left: 8, right: 4, top: 5, bottom: 5),
      decoration: BoxDecoration(
        color: lightRed,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryRed.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, color: primaryRed, size: 6),
          const SizedBox(width: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Text(
              '${_questionFilterLabel(fieldName)}: $value',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: primaryRed,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => controller.removeQuestionFilter(fieldName),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.close_rounded, color: primaryRed, size: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppliedQuestionFilterChip({
    required String fieldName,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.only(left: 8, right: 4, top: 5, bottom: 5),
      decoration: BoxDecoration(
        color: lightRed,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryRed.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Text(
              '${_questionFilterLabel(fieldName)}: $value',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: primaryRed,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => controller.removeAppliedQuestionFilter(fieldName),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.close_rounded, color: primaryRed, size: 13),
            ),
          ),
        ],
      ),
    );
  }

  String _questionFilterLabel(String fieldName) {
    for (final field in controller.filterFields) {
      if (field.fieldName == fieldName) {
        return field.label.isEmpty ? fieldName : field.label;
      }
    }
    return fieldName;
  }

  Widget _buildQuestionFilterError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: lightRed,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: primaryRed, size: 17),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              controller.filterError.value,
              style: const TextStyle(color: darkText, fontSize: 10),
            ),
          ),
          TextButton(
            onPressed: controller.fetchQuestionFilterFields,
            child: const Text(
              'Retry',
              style: TextStyle(color: primaryRed, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }



  // ============================================================
  // RESPONSE HEADING
  // ============================================================

  Widget _buildResponseHeading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 9),
      child: Obx(
            () => Row(
          children: [
            const Expanded(
              child: Text(
                'Audio Responses',
                style: TextStyle(
                  color: darkText,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (controller.isLoadingResponses.value)
              const SizedBox(
                height: 15,
                width: 15,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primaryRed,
                ),
              ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: lightRed,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${controller.responses.length} Records',
                style: const TextStyle(
                  color: primaryRed,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // RESPONSE CARD
  // ============================================================


  Widget _buildResponseCard(
      AudioVerificationResponse response,
      ) {
    final phone = _getResponsePhone(response);

    final hasAudio = response.audioFiles.any(
          (audio) => audio.url.trim().isNotEmpty,
    );

    void playAudio() {
      final audio = response.audioFiles.firstWhere(
            (audio) => audio.url.trim().isNotEmpty,
        orElse: () => const AudioVerificationFile(
          url: '',
          fieldName: '',
        ),
      );

      if (audio.url.trim().isEmpty) return;

      controller.openAudio(
        response: response,
        audio: audio,
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: lightRed,
          highlightColor: lightRed,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 7,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            13,
            0,
            13,
            13,
          ),

          leading: Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: lightRed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: primaryRed,
              size: 24,
            ),
          ),

          title: Text(
            'Response #${response.responseId}',
            style: const TextStyle(
              fontSize: 14,
              color: darkText,
              fontWeight: FontWeight.w800,
            ),
          ),

          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (phone.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 12,
                        color: secondaryText,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          phone,
                          style: const TextStyle(
                            fontSize: 11,
                            color: secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    _statusBadge(
                      response.verificationStatus,
                    ),
                    const SizedBox(width: 6),
                    _callerBadge(
                      response.isVerifiedByCaller,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // RIGHT SIDE: PLAY BUTTON + EXPAND ICON
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: hasAudio
                    ? primaryRed
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: hasAudio ? playAudio : null,
                  child: const Padding(
                    padding: EdgeInsets.all(9),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 28),

              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: secondaryText,
                size: 23,
              ),
            ],
          ),

          children: [
            const Divider(height: 18),

            // Audio files
            _buildAudioSection(response),

            const SizedBox(height: 12),

            // Questions and answers
            _buildQuestionsSection(response),
          ],
        ),
      ),
    );
  }


  // ============================================================
  // RESPONSE INFORMATION
  // ============================================================





  // ============================================================
  // AUDIO FILE SECTION
  // ============================================================

  Widget _buildAudioSection(
      AudioVerificationResponse response,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.headphones_rounded,
              color: primaryRed,
              size: 18,
            ),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                'Audio Recordings',
                style: TextStyle(
                  color: darkText,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${response.audioFiles.length} Files',
              style: const TextStyle(
                color: secondaryText,
                fontSize: 11,
              ),
            ),
          ],
        ),

        const SizedBox(height: 9),

        if (response.audioFiles.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'No audio files available for this response.',
              style: TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
            ),
          )
        else
          ...response.audioFiles.asMap().entries.map(
                (entry) {
              final audio = entry.value;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: lightRed,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: primaryRed.withOpacity(0.10),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 3,
                  ),
                  leading: Container(
                    height: 39,
                    width: 39,
                    decoration: BoxDecoration(
                      color: primaryRed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.audiotrack_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  title: Text(
                    audio.fieldName.isEmpty
                        ? 'Audio ${entry.key + 1}'
                        : audio.fieldName,
                    style: const TextStyle(
                      color: darkText,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      audio.url,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: secondaryText,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    Icons.play_circle_fill_rounded,
                    color: primaryRed,
                    size: 30,
                  ),
                  onTap: audio.url.trim().isEmpty
                      ? null
                      : () {
                    controller.openAudio(
                      response: response,
                      audio: audio,
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  // ============================================================
  // QUESTIONS AND ANSWERS SECTION
  // ============================================================

  Widget _buildQuestionsSection(
      AudioVerificationResponse response,
      ) {
    final questions = response.questionsAndAnswers;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F9),
        borderRadius: BorderRadius.circular(12),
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
            horizontal: 11,
            vertical: 2,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            11,
            0,
            11,
            11,
          ),
          leading: const Icon(
            Icons.quiz_outlined,
            color: primaryRed,
            size: 21,
          ),
          title: const Text(
            'Questions & Answers',
            style: TextStyle(
              color: darkText,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            '${questions.length} Questions',
            style: const TextStyle(
              color: secondaryText,
              fontSize: 10,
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
                  final index = entry.key;
                  final question = entry.value;

                  return _buildQuestionAnswerItem(
                    index + 1,
                    question,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionAnswerItem(
      int index,
      AudioQuestionAnswer question,
      ) {
    final answer = question.formattedAnswer;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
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
                height: 22,
                width: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: lightRed,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    color: primaryRed,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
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

          const SizedBox(height: 8),

          // Field type and field name
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              _smallTag(
                question.fieldType.isEmpty
                    ? 'Field'
                    : question.fieldType,
              ),
              if (question.fieldName.isNotEmpty)
                _smallTag(question.fieldName),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Answer',
            style: TextStyle(
              color: secondaryText,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 4),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              answer,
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

  Widget _smallTag(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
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
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ============================================================
  // STATUS BADGES
  // ============================================================

  Widget _statusBadge(String status) {
    final normalized = status.toLowerCase();

    final isPending = normalized == 'pending';
    final isPositive =
        normalized == 'correct' || normalized == 'positive';

    final color = isPending
        ? Colors.orange
        : isPositive
        ? Colors.green
        : primaryRed;

    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 7,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          status.isEmpty ? 'Unknown' : status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _callerBadge(bool isVerified) {
    final color = isVerified ? Colors.green : Colors.orange;

    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 7,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isVerified
                  ? Icons.verified_rounded
                  : Icons.pending_outlined,
              size: 11,
              color: color,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                isVerified ? 'Verified' : 'Not Verified',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY AND ERROR STATES
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: const BoxDecoration(
                color: lightRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.headphones_outlined,
                color: primaryRed,
                size: 35,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'No Responses Found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: darkText,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'No audio responses are available for the selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: secondaryText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: controller.refreshResponses,
              icon: const Icon(
                Icons.refresh,
                size: 17,
              ),
              label: const Text('Refresh'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryRed,
                side: const BorderSide(
                  color: primaryRed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: primaryRed,
              size: 45,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to Load Responses',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: controller.refreshResponses,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HELPER FUNCTIONS
  // ============================================================

  String _getResponsePhone(
      AudioVerificationResponse response,
      ) {
    if (response.phone.trim().isNotEmpty) {
      return response.phone.trim();
    }

    // Fallback: find mobile/phone answer from Q&A.
    for (final question in response.questionsAndAnswers) {
      final field = question.fieldName.toLowerCase();
      final label = question.label.toLowerCase();

      if (field.contains('mobile') ||
          field.contains('phone') ||
          label.contains('mobile number') ||
          label.contains('phone number')) {
        final value = question.formattedAnswer;

        if (value != '—') return value;
      }
    }

    return '';
  }

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '0 sec';

    final duration = Duration(seconds: seconds);

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final remainingSeconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    if (minutes > 0) {
      return '${minutes}m ${remainingSeconds}s';
    }

    return '${remainingSeconds}s';
  }

  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date).toLocal();

      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year;

      final hour = parsed.hour.toString().padLeft(2, '0');
      final minute = parsed.minute.toString().padLeft(2, '0');

      return '$day/$month/$year  $hour:$minute';
    } catch (_) {
      return date;
    }
  }
}


import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../core/network/api_provider.dart';
import '../database/audio_event_database.dart';
import '../models/audio_verification_model.dart';
import '../services/audio_event_sync_service.dart';

class AudioVerificationController extends GetxController {
  late final ApiProvider _api;

  final _database = AudioEventDatabase.instance;

  // --------------------------------------------------
  // EXISTING OBSERVABLES
  // --------------------------------------------------

  final surveys = <AudioVerificationSurvey>[].obs;
  final responses = <AudioVerificationResponse>[].obs;

  final isLoadingSurveys = false.obs;
  final isLoadingResponses = false.obs;
  final isSubmitting = false.obs;

  final errorMessage = ''.obs;
  final submitError = ''.obs;

  final selectedSurvey = Rxn<AudioVerificationSurvey>();
  final selectedResponse = Rxn<AudioVerificationResponse>();
  final selectedAudio = Rxn<AudioVerificationFile>();

  // --------------------------------------------------
  // DASHBOARD
  // --------------------------------------------------

  final dashboard = Rxn<AudioVerificationDashboard>();

  final isLoadingDashboard = false.obs;
  final dashboardError = ''.obs;

  // --------------------------------------------------
  // STATUS FILTER AND SEARCH
  // --------------------------------------------------

  // Supported values: all, pending, completed
  final statusFilter = 'all'.obs;

  final searchQuery = ''.obs;

  final responseLimit = 50.obs;

  // Primary question plus any number of secondary questions.
  final RxnString primaryFilterFieldName = RxnString();
  final secondaryFilterFieldNames = <String?>[].obs;

  Timer? _searchDebounce;

  // Verify these values against the backend's accepted enum.
  final statusOptions = const [
    'Correct',
    'Wrong',
    'Positive',
    'Negative',
  ];

  final filterOptions = const [
    'all',
    'pending',
    'completed',
  ];

  // --------------------------------------------------
  // QUESTION FILTERS
  // --------------------------------------------------

  // All questions returned by field_values API.
  final filterFields = <AudioVerificationFilterField>[].obs;

  final isLoadingFilterFields = false.obs;

  final filterError = ''.obs;

  // Draft filters selected by the user in the UI.
  // These are applied only after clicking Apply Filters.
  final draftFieldFilters = <String, String>{}.obs;

  // Filters currently applied to the responses API.
  final appliedFieldFilters = <String, String>{}.obs;

  // Parent Question Filters dropdown open/closed state.
  final isQuestionFilterExpanded = false.obs;
  final isClearingQuestionFilters = false.obs;

  // Currently expanded individual question dropdown.
  final expandedFilterFieldName = RxnString();

  // Number of currently applied question filters.
  int get appliedQuestionFilterCount => appliedFieldFilters.length;

  bool get hasAppliedQuestionFilters =>
      appliedFieldFilters.isNotEmpty;

  // --------------------------------------------------
  // INITIALIZATION
  // --------------------------------------------------

  @override
  void onInit() {
    super.onInit();

    _api = Get.find<ApiProvider>();

    fetchSurveyQueue();
    fetchDashboard();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  // ==================================================
  // 1. SURVEY QUEUE API
  // ==================================================

  Future<void> fetchSurveyQueue() async {
    isLoadingSurveys.value = true;
    errorMessage.value = '';

    try {
      final result = await _api.get(
        '${ApiProvider.apiPrefix}/audio-verification/queue',
      );

      if (result is! Map) {
        throw Exception('Invalid survey queue response.');
      }

      final rawSurveys = result['surveys'];

      if (rawSurveys != null && rawSurveys is! List) {
        throw Exception('Invalid surveys format.');
      }

      final parsedSurveys = <AudioVerificationSurvey>[];

      for (final item in (rawSurveys as List? ?? [])) {
        if (item is! Map) continue;

        parsedSurveys.add(
          AudioVerificationSurvey.fromJson(
            Map<String, dynamic>.from(item),
          ),
        );
      }

      surveys.assignAll(parsedSurveys);
    } catch (e, stackTrace) {
      errorMessage.value = e.toString();

      debugPrint('Fetch survey queue error: $e');
      debugPrint('$stackTrace');
    } finally {
      isLoadingSurveys.value = false;
    }
  }


  // ==================================================
  // 2. DASHBOARD API
  // ==================================================

  Future<void> fetchDashboard() async {
    isLoadingDashboard.value = true;
    dashboardError.value = '';

    try {
      final result = await _api.get(
        '${ApiProvider.apiPrefix}/audio-verification/my-dashboard',
      );

      if (result is! Map) {
        throw Exception('Invalid dashboard API response.');
      }

      dashboard.value = AudioVerificationDashboard.fromJson(
        Map<String, dynamic>.from(result),
      );

      debugPrint('========== AUDIO DASHBOARD ==========');
      debugPrint('Assigned: ${dashboard.value?.totalAssigned}');
      debugPrint('Completed: ${dashboard.value?.totalCompleted}');
      debugPrint('Pending: ${dashboard.value?.totalPending}');
      debugPrint('Audio seconds: ${dashboard.value?.totalAudioSeconds}');
      debugPrint(
        'Listened seconds: ${dashboard.value?.totalListenedSeconds}',
      );
      debugPrint('Percentage: ${dashboard.value?.overallPercentage}');
    } catch (e, stackTrace) {
      dashboardError.value = e.toString();

      debugPrint('Fetch audio dashboard error: $e');
      debugPrint('$stackTrace');
    } finally {
      isLoadingDashboard.value = false;
    }
  }

  // ==================================================
  // 3. OPEN SELECTED SURVEY
  // ==================================================

  Future<void> openSurvey(AudioVerificationSurvey survey) async {
    selectedSurvey.value = survey;

    responses.clear();
    errorMessage.value = '';

    // Reset existing filters when opening another survey.
    statusFilter.value = 'all';
    searchQuery.value = '';
    responseLimit.value = 50;

    // Reset question filters.
    filterFields.clear();
    draftFieldFilters.clear();
    appliedFieldFilters.clear();
    primaryFilterFieldName.value = null;
    secondaryFilterFieldNames.clear();

    filterError.value = '';
    expandedFilterFieldName.value = null;
    isQuestionFilterExpanded.value = false;

    _searchDebounce?.cancel();

    // Load responses and filter questions for this survey.
    // Failure of the filter API will not prevent response loading.
    final responsesFuture = _loadResponses();

    await fetchQuestionFilterFields();

    final success = await responsesFuture;

    // Keep navigation outside API/parsing try-catch.
    if (success) {
      Get.toNamed('/audio-verification/audio-list');
    }
  }

  // ==================================================
  // 4. FETCH QUESTION FILTER FIELDS API
  // ==================================================

  Future<void> fetchQuestionFilterFields() async {
    final survey = selectedSurvey.value;

    if (survey == null) {
      filterError.value = 'No survey selected.';
      return;
    }

    isLoadingFilterFields.value = true;
    filterError.value = '';

    try {
      final endpoint =
          '${ApiProvider.apiPrefix}/audio-verification/queue/'
          '${Uri.encodeComponent(survey.surveyId)}/field_values';

      debugPrint('========== FILTER FIELDS REQUEST ==========');
      debugPrint('Survey ID: ${survey.surveyId}');
      debugPrint('Endpoint: $endpoint');

      final result = await _api.get(endpoint);

      if (result is! Map) {
        throw Exception('Invalid filter fields API response.');
      }

      final rawFields = result['fields'];

      if (rawFields != null && rawFields is! List) {
        throw Exception('Invalid filter fields format.');
      }

      final parsedFields = <AudioVerificationFilterField>[];

      for (final item in (rawFields as List? ?? [])) {
        if (item is! Map) continue;

        final field = AudioVerificationFilterField.fromJson(
          Map<String, dynamic>.from(item),
        );

        // Ignore invalid fields without a field name.
        if (field.fieldName.trim().isEmpty) continue;

        // Only show fields that have available values.
        if (field.values.isEmpty) continue;

        parsedFields.add(field);
      }

      filterFields.assignAll(parsedFields);

      debugPrint('========== FILTER FIELDS LOADED ==========');
      debugPrint('Total filter fields: ${filterFields.length}');

      for (final field in filterFields) {
        debugPrint('Question: ${field.label}');
        debugPrint('Field name: ${field.fieldName}');
        debugPrint('Field type: ${field.fieldType}');
        debugPrint('Values: ${field.values}');
      }
    } catch (e, stackTrace) {
      filterError.value = e.toString();

      debugPrint('Fetch filter fields error: $e');
      debugPrint('$stackTrace');
    } finally {
      isLoadingFilterFields.value = false;
    }
  }


  // ==================================================
  // PRIMARY + UNLIMITED SECONDARY QUESTION FILTERS
  // ==================================================

  void selectPrimaryFilterQuestion(String? fieldName) {
    final oldPrimary = primaryFilterFieldName.value;

    if (oldPrimary != null && oldPrimary != fieldName) {
      draftFieldFilters.remove(oldPrimary);
    }

    // Changing the primary question resets all secondary questions,
    // because their ordering and available choices depend on the primary.
    if (oldPrimary != fieldName) {
      for (final name in secondaryFilterFieldNames) {
        if (name != null) draftFieldFilters.remove(name);
      }
      secondaryFilterFieldNames.clear();
    }

    primaryFilterFieldName.value = fieldName;

    if (fieldName == null) {
      secondaryFilterFieldNames.clear();
    }

    expandedFilterFieldName.value = null;
  }

  void addSecondaryFilter() {
    final primaryName = primaryFilterFieldName.value;
    if (primaryName == null ||
        !draftFieldFilters.containsKey(primaryName)) {
      return;
    }

    // Do not add another row while the last row is incomplete.
    if (secondaryFilterFieldNames.isNotEmpty) {
      final lastName = secondaryFilterFieldNames.last;
      if (lastName == null || !draftFieldFilters.containsKey(lastName)) {
        return;
      }
    }

    secondaryFilterFieldNames.add(null);
  }

  void setSecondaryFilterQuestion({
    required int index,
    required String? fieldName,
  }) {
    if (index < 0 || index >= secondaryFilterFieldNames.length) return;

    if (fieldName != null) {
      if (fieldName == primaryFilterFieldName.value) return;

      // A question can only be selected once.
      for (var i = 0; i < secondaryFilterFieldNames.length; i++) {
        if (i != index && secondaryFilterFieldNames[i] == fieldName) {
          return;
        }
      }
    }

    final oldName = secondaryFilterFieldNames[index];
    if (oldName != null && oldName != fieldName) {
      draftFieldFilters.remove(oldName);
    }

    secondaryFilterFieldNames[index] = fieldName;
    expandedFilterFieldName.value = null;
  }

  void removeSecondaryFilter(String fieldName) {
    final index = secondaryFilterFieldNames.indexOf(fieldName);
    if (index < 0) return;

    draftFieldFilters.remove(fieldName);
    secondaryFilterFieldNames.removeAt(index);

    // Keep the secondary rows compact and ordered.
    if (secondaryFilterFieldNames.isEmpty) {
      expandedFilterFieldName.value = null;
    }
  }

  void removeEmptySecondaryFilter(int index) {
    if (index < 0 || index >= secondaryFilterFieldNames.length) return;
    final fieldName = secondaryFilterFieldNames.removeAt(index);
    if (fieldName != null) {
      draftFieldFilters.remove(fieldName);
    }
    expandedFilterFieldName.value = null;
  }

  // Parent Question Filters dropdown.
  void toggleQuestionFilterPanel() {
    isQuestionFilterExpanded.toggle();
    if (!isQuestionFilterExpanded.value) {
      expandedFilterFieldName.value = null;
    }
  }

  void closeQuestionFilterPanel() {
    isQuestionFilterExpanded.value = false;
    expandedFilterFieldName.value = null;
  }

  void openQuestionFilterPanel() {
    isQuestionFilterExpanded.value = true;
  }

  // Individual question dropdown state (if used by another UI component).
  void toggleFilterField(String fieldName) {
    expandedFilterFieldName.value =
    expandedFilterFieldName.value == fieldName ? null : fieldName;
  }

  bool isFilterFieldExpanded(String fieldName) {
    return expandedFilterFieldName.value == fieldName;
  }

  void selectQuestionFilterValue({
    required String fieldName,
    required String? value,
  }) {
    if (fieldName.trim().isEmpty) return;

    if (value == null || value.trim().isEmpty) {
      draftFieldFilters.remove(fieldName);
    } else {
      draftFieldFilters[fieldName] = value;
    }

    expandedFilterFieldName.value = null;
  }

  // Backward-compatible alias for existing widgets using selectFilterValue.
  void selectFilterValue({
    required String fieldName,
    required String value,
  }) {
    selectQuestionFilterValue(fieldName: fieldName, value: value);
  }

  void removeQuestionFilter(String fieldName) {
    draftFieldFilters.remove(fieldName);

    if (primaryFilterFieldName.value == fieldName) {
      primaryFilterFieldName.value = null;

      for (final name in secondaryFilterFieldNames) {
        if (name != null) draftFieldFilters.remove(name);
      }
      secondaryFilterFieldNames.clear();
    } else {
      secondaryFilterFieldNames.remove(fieldName);
    }

    expandedFilterFieldName.value = null;
  }

  void removeAppliedQuestionFilter(String fieldName) {
    appliedFieldFilters.remove(fieldName);
    draftFieldFilters.remove(fieldName);

    if (primaryFilterFieldName.value == fieldName) {
      primaryFilterFieldName.value = null;
      for (final name in secondaryFilterFieldNames) {
        if (name != null) draftFieldFilters.remove(name);
      }
      secondaryFilterFieldNames.clear();
    } else {
      secondaryFilterFieldNames.remove(fieldName);
    }

    _loadResponses();
  }

  Future<void> applyQuestionFilters() async {
    final validFilters = <String, String>{};

    final primaryName = primaryFilterFieldName.value;
    if (primaryName != null) {
      final primaryValue = draftFieldFilters[primaryName];
      if (primaryValue != null && primaryValue.trim().isNotEmpty) {
        validFilters[primaryName] = primaryValue;
      }
    }

    // Include only secondary rows with both a selected question and value.
    for (final name in secondaryFilterFieldNames) {
      if (name == null) continue;
      final value = draftFieldFilters[name];
      if (value != null && value.trim().isNotEmpty) {
        validFilters[name] = value;
      }
    }

    appliedFieldFilters.assignAll(validFilters);

    // Collapse the parent dropdown immediately after Apply.
    closeQuestionFilterPanel();

    debugPrint('========== APPLY QUESTION FILTERS ==========');
    debugPrint('Applied filters: ${appliedFieldFilters.toJson()}');

    await _loadResponses();
  }

  Future<void> clearDraftQuestionFilters() async {
    draftFieldFilters.clear();
    primaryFilterFieldName.value = null;
    secondaryFilterFieldNames.clear();
    expandedFilterFieldName.value = null;
  }

  Future<void> clearAllQuestionFilters() async {
    if (isClearingQuestionFilters.value) return;

    isClearingQuestionFilters.value = true;
    try {
      await clearDraftQuestionFilters();
      appliedFieldFilters.clear();
      closeQuestionFilterPanel();

      debugPrint('========== ALL QUESTION FILTERS CLEARED ==========');
      await _loadResponses();
    } finally {
      isClearingQuestionFilters.value = false;
    }
  }

  // ==================================================
  // 11. FETCH RESPONSES WITH ALL FILTERS AND SEARCH
  // ==================================================

  Future<bool> _loadResponses() async {
    final survey = selectedSurvey.value;

    if (survey == null) {
      errorMessage.value = 'No survey selected.';
      return false;
    }

    isLoadingResponses.value = true;
    errorMessage.value = '';

    try {
      final queryParameters = <String, String>{
        'limit': responseLimit.value.toString(),
        'status': statusFilter.value,
      };

      // Existing search filter.
      final search = searchQuery.value.trim();

      if (search.isNotEmpty) {
        queryParameters['search'] = search;
      }

      // New multiple-question filters.
      //
      // Example:
      // {
      //   "what_is_your_name": "Gourav",
      //   "select_country": "india",
      //   "what_is_your_age": "22"
      // }
      //
      // jsonEncode creates the JSON string.
      // Uri(queryParameters: ...) URL-encodes it automatically.

      if (appliedFieldFilters.isNotEmpty) {
        final fieldFiltersJson = jsonEncode(
          Map<String, String>.from(appliedFieldFilters),
        );

        queryParameters['field_filters'] = fieldFiltersJson;
      }

      final queryString = Uri(queryParameters: queryParameters).query;

      final endpoint =
          '${ApiProvider.apiPrefix}/audio-verification/queue/'
          '${Uri.encodeComponent(survey.surveyId)}/responses'
          '?$queryString';

      debugPrint('========== AUDIO RESPONSE REQUEST ==========');
      debugPrint('Survey ID: ${survey.surveyId}');
      debugPrint('Status: ${statusFilter.value}');
      debugPrint('Search: $search');
      debugPrint('Limit: ${responseLimit.value}');
      debugPrint('Applied field filters: ${appliedFieldFilters.toJson()}');
      debugPrint('Endpoint: $endpoint');

      final result = await _api.get(endpoint);

      if (result is! Map) {
        throw Exception(
          'Unexpected API response format: ${result.runtimeType}',
        );
      }

      final rawItems = result['items'];

      if (rawItems != null && rawItems is! List) {
        throw Exception(
          'Invalid items format: ${rawItems.runtimeType}',
        );
      }

      final parsedResponses = <AudioVerificationResponse>[];

      for (final item in (rawItems as List? ?? [])) {
        if (item is! Map) {
          debugPrint('Skipping invalid response item: $item');
          continue;
        }

        final json = Map<String, dynamic>.from(item);

        parsedResponses.add(
          AudioVerificationResponse.fromJson(json),
        );
      }

      responses.assignAll(parsedResponses);

      debugPrint('========== RESPONSE PARSING COMPLETE ==========');
      debugPrint('Total loaded responses: ${responses.length}');
      debugPrint('API total: ${result['total']}');

      return true;
    } catch (e, stackTrace) {
      errorMessage.value = e.toString();

      debugPrint('========== AUDIO RESPONSE ERROR ==========');
      debugPrint('Error: $e');
      debugPrint('StackTrace: $stackTrace');

      return false;
    } finally {
      isLoadingResponses.value = false;
    }
  }

  // ==================================================
  // 12. STATUS FILTER
  // ==================================================

  Future<void> changeStatusFilter(String? value) async {
    if (value == null || !filterOptions.contains(value)) {
      return;
    }

    if (statusFilter.value == value) return;

    statusFilter.value = value;

    await _loadResponses();
  }

  // ==================================================
  // 13. SEARCH RESPONSES
  // ==================================================

  void searchResponses(String value) {
    searchQuery.value = value;

    _searchDebounce?.cancel();

    _searchDebounce = Timer(
      const Duration(milliseconds: 500),
          () async {
        await _loadResponses();
      },
    );
  }

  // ==================================================
  // 14. CHANGE RESPONSE LIMIT
  // ==================================================

  Future<void> changeResponseLimit(int limit) async {
    if (limit < 1 || limit > 200) return;

    if (responseLimit.value == limit) return;

    responseLimit.value = limit;

    await _loadResponses();
  }

  // ==================================================
  // 15. REFRESH RESPONSES
  // ==================================================

  Future<void> refreshResponses() async {
    await _loadResponses();

    // Refresh dashboard after response updates.
    await fetchDashboard();
  }

  // ==================================================
  // 16. OPEN AUDIO DETAIL
  // ==================================================

  void openAudio({
    required AudioVerificationResponse response,
    required AudioVerificationFile audio,
  }) {
    selectedResponse.value = response;
    selectedAudio.value = audio;

    Get.toNamed('/audio-verification/audio-detail');
  }

  // ==================================================
  // 17. PLAYBACK EVENT RECORDING
  // ==================================================

  Future<void> recordPlaybackEvent({
    required int responseId,
    required String audioFileUrl,
    required String eventType,
    required double positionSeconds,
  }) async {
    const allowed = {
      'play',
      'pause',
      'seek',
      'ended',
    };

    if (!allowed.contains(eventType)) {
      throw ArgumentError('Invalid event type: $eventType');
    }

    // Save event locally before attempting network sync.
    await _database.insert(
      AudioPlaybackEvent(
        responseId: responseId,
        audioFileUrl: audioFileUrl,
        eventType: eventType,
        positionSeconds:
        positionSeconds < 0 ? 0 : positionSeconds,
        eventAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );

    if (Get.isRegistered<AudioEventSyncService>()) {
      await Get.find<AudioEventSyncService>().syncPendingEvents();
    }
  }

  // ==================================================
  // 18. SUBMIT VERIFICATION
  // ==================================================

  Future<bool> submitVerification({
    required String status,
    String? remarks,
    required int audioTotalSeconds,
  }) async {
    final response = selectedResponse.value;
    final audio = selectedAudio.value;

    if (response == null || audio == null) {
      submitError.value = 'No response/audio selected.';
      return false;
    }

    isSubmitting.value = true;
    submitError.value = '';

    try {
      // First sync all pending playback events.
      if (Get.isRegistered<AudioEventSyncService>()) {
        await Get.find<AudioEventSyncService>().syncPendingEvents();
      }

      // Do not submit if playback events remain unsynced.
      final hasPending = await _database.hasPendingFor(
        responseId: response.responseId,
        url: audio.url,
      );

      if (hasPending) {
        throw Exception(
          'Playback events are not synced. '
              'Connect to the internet and try again.',
        );
      }

      await _api.post(
        '${ApiProvider.apiPrefix}/audio-verification/logs',
        {
          'response_id': response.responseId,
          'audio_file_url': audio.url,
          'status': status,
          if (remarks != null && remarks.trim().isNotEmpty)
            'remarks': remarks.trim(),
          'audio_total_seconds': audioTotalSeconds,
        },
      );

      Get.snackbar(
        'Success',
        'Verification submitted successfully.',
      );

      return true;
    } catch (e, stackTrace) {
      submitError.value = e.toString();

      debugPrint('Verification submit error: $e');
      debugPrint('$stackTrace');

      Get.snackbar(
        'Submission failed',
        submitError.value,
      );

      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  // ==================================================
  // 19. REFRESH ALL DATA
  // ==================================================

  Future<void> refreshAllData() async {
    await Future.wait([
      fetchSurveyQueue(),
      fetchDashboard(),
    ]);

    if (selectedSurvey.value != null) {
      await refreshResponses();
    }
  }
}
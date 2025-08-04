import 'package:get/get.dart';
import '../models/event_model.dart';
import '../services/api_service.dart';

class EventController extends GetxController {
  final ApiService _apiService = ApiService();

  final RxList<Event> _events = <Event>[].obs;
  final RxBool _isLoading = false.obs;
  final RxBool _isCreating = false.obs;
  final RxString _searchQuery = ''.obs;
  final RxString _selectedCategory = ''.obs;

  List<Event> get events => _events;
  bool get isLoading => _isLoading.value;
  bool get isCreating => _isCreating.value;
  String get searchQuery => _searchQuery.value;
  String get selectedCategory => _selectedCategory.value;

  List<Event> get filteredEvents {
    if (_searchQuery.value.isEmpty && _selectedCategory.value.isEmpty) {
      return _events;
    }

    return _events.where((event) {
      final matchesSearch = _searchQuery.value.isEmpty ||
          event.name.toLowerCase().contains(_searchQuery.value.toLowerCase()) ||
          event.description
              .toLowerCase()
              .contains(_searchQuery.value.toLowerCase());

      final matchesCategory = _selectedCategory.value.isEmpty ||
          event.category?.toLowerCase() ==
              _selectedCategory.value.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchEvents();
  }

  Future<void> fetchEvents() async {
    try {
      _isLoading.value = true;
      final events = await _apiService.getEvents();
      _events.assignAll(events);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch events: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> refreshEvents() async {
    await fetchEvents();
  }

  Future<void> createEvent({
    required String name,
    required String description,
    required String category,
    required DateTime date,
    required DateTime? endDate,
    required String location,
    required int maxParticipants,
  }) async {
    try {
      _isCreating.value = true;

      // Format start date as YYYY-MM-DD
      final formattedStartDate =
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      // Format end date as YYYY-MM-DD (default to start date if not provided)
      final formattedEndDate = endDate != null
          ? '${endDate.year.toString().padLeft(4, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}'
          : formattedStartDate;

      // Format time as HH:MM:SS
      final formattedTime =
          '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:00';

      final response = await _apiService.createEvent(
        name: name,
        description: description,
        category: category,
        startDate: formattedStartDate,
        endDate: formattedEndDate,
        time: formattedTime,
        location: location,
        maxParticipants: maxParticipants,
      );

      if (response['success'] == true) {
        Get.snackbar(
          'Success',
          'Event created successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );

        // Refresh events list
        await fetchEvents();

        // Create Event object from response data
        if (response.containsKey('data') &&
            response['data'] is Map<String, dynamic>) {
          final Map<String, dynamic> data = response['data'];

          // Check if data contains 'event' key (based on the log format)
          if (data.containsKey('event')) {
            final eventData = data['event'];
            final Event newEvent = Event.fromJson(eventData);

            // Navigate to event detail page with the new event
            Get.offAndToNamed('/event-detail', arguments: newEvent);
            return; // Exit early after navigation
          }
        }

        // Fallback if data structure doesn't match expected format
        Get.back(); // Go back to previous screen
      } else {
        throw Exception(response['message'] ?? 'Failed to create event');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isCreating.value = false;
    }
  }

  Future<void> registerForEvent(int eventId) async {
    try {
      final response = await _apiService.registerForEvent(eventId);

      if (response['success'] == true) {
        Get.snackbar(
          'Success',
          'Successfully registered for event!',
          snackPosition: SnackPosition.BOTTOM,
        );

        // Refresh events to update participant count
        await fetchEvents();
      } else {
        throw Exception(response['message'] ?? 'Failed to register for event');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> unregisterFromEvent(int eventId) async {
    try {
      final response = await _apiService.unregisterFromEvent(eventId);

      if (response['success'] == true) {
        Get.snackbar(
          'Success',
          'Successfully unregistered from event!',
          snackPosition: SnackPosition.BOTTOM,
        );

        // Refresh events to update participant count
        await fetchEvents();
      } else {
        throw Exception(
            response['message'] ?? 'Failed to unregister from event');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery.value = query;
  }

  void updateSelectedCategory(String category) {
    _selectedCategory.value = category;
  }

  void clearFilters() {
    _searchQuery.value = '';
    _selectedCategory.value = '';
  }

  // Form validation methods
  String? validateEventName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Event name is required';
    }
    if (value.length < 3) {
      return 'Event name must be at least 3 characters';
    }
    return null;
  }

  String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Description is required';
    }
    if (value.length < 10) {
      return 'Description must be at least 10 characters';
    }
    return null;
  }

  String? validateCategory(String? value) {
    if (value == null || value.isEmpty) {
      return 'Category is required';
    }
    return null;
  }

  String? validateLocation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Location is required';
    }
    return null;
  }

  String? validateMaxParticipants(String? value) {
    if (value == null || value.isEmpty) {
      return 'Max participants is required';
    }
    final participants = int.tryParse(value);
    if (participants == null || participants <= 0) {
      return 'Please enter a valid number of participants';
    }
    return null;
  }

  String? validateDate(DateTime? value) {
    if (value == null) {
      return 'Date is required';
    }
    if (value.isBefore(DateTime.now())) {
      return 'Event date cannot be in the past';
    }
    return null;
  }
}

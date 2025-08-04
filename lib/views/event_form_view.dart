import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/event_controller.dart';
import '../theme/app_theme.dart';

class EventFormView extends StatelessWidget {
  EventFormView({super.key});

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _maxParticipantsController = TextEditingController();
  final EventController _eventController = Get.find<EventController>();

  final RxString _selectedCategory = ''.obs;
  final Rx<DateTime?> _selectedStartDate = Rx<DateTime?>(null);
  final Rx<DateTime?> _selectedEndDate = Rx<DateTime?>(null);
  final Rx<TimeOfDay?> _selectedTime = Rx<TimeOfDay?>(null);

  final List<String> _categories = [
    'Technology',
    'Sports',
    'Academic',
    'Cultural',
    'Workshop',
    'Conference',
    'Seminar',
    'Competition',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Modern App Bar
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                      onPressed: () => Get.back(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Create Event',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                    ),
                  ),
                ],
              ),
            ),
            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    boxShadow: AppTheme.cardShadow,
                    border: Border.all(
                      color: AppTheme.borderColor,
                      width: 0.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Header
                          Text(
                            'Event Details',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                          ),
                          const SizedBox(height: 24),

                          // Event Name
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Event Name',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  hintText: 'Enter event name',
                                  prefixIcon: Icon(Icons.event,
                                      color: AppTheme.textSecondary),
                                  filled: true,
                                  fillColor: AppTheme.surfaceColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide: BorderSide(
                                        color: AppTheme.primaryColor, width: 2),
                                  ),
                                ),
                                validator: _eventController.validateEventName,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Description
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Description',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _descriptionController,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText: 'Enter event description',
                                  prefixIcon: Icon(Icons.description,
                                      color: AppTheme.textSecondary),
                                  filled: true,
                                  fillColor: AppTheme.surfaceColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide: BorderSide(
                                        color: AppTheme.primaryColor, width: 2),
                                  ),
                                ),
                                validator: _eventController.validateDescription,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Category Dropdown
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Category',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Obx(() => Container(
                                    decoration: BoxDecoration(
                                      color: AppTheme.surfaceColor,
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusMedium),
                                      border: Border.all(
                                          color: AppTheme.borderColor),
                                    ),
                                    child: DropdownButtonFormField<String>(
                                      value: _selectedCategory.value.isEmpty
                                          ? null
                                          : _selectedCategory.value,
                                      decoration: InputDecoration(
                                        prefixIcon: Icon(Icons.category,
                                            color: AppTheme.textSecondary),
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 16, vertical: 12),
                                        hintText: 'Select category',
                                        hintStyle: TextStyle(
                                            color: AppTheme.textSecondary),
                                      ),
                                      items: _categories.map((category) {
                                        return DropdownMenuItem(
                                          value: category,
                                          child: Text(category),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        _selectedCategory.value = value ?? '';
                                      },
                                      validator: (value) => _eventController
                                          .validateCategory(value),
                                    ),
                                  )),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Location
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Location',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _locationController,
                                decoration: InputDecoration(
                                  hintText: 'Enter event location',
                                  prefixIcon: Icon(Icons.location_on,
                                      color: AppTheme.textSecondary),
                                  filled: true,
                                  fillColor: AppTheme.surfaceColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide: BorderSide(
                                        color: AppTheme.primaryColor, width: 2),
                                  ),
                                ),
                                validator: _eventController.validateLocation,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Start Date and End Date Selection
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Event Dates',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Start Date',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.textPrimary,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        FormField<DateTime>(
                                          validator: (value) {
                                            if (_selectedStartDate.value ==
                                                null) {
                                              return 'Start date is required';
                                            }
                                            return _eventController
                                                .validateDate(
                                                    _selectedStartDate.value);
                                          },
                                          builder:
                                              (FormFieldState<DateTime> state) {
                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                GestureDetector(
                                                  onTap: () =>
                                                      _selectStartDate(context),
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            16),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppTheme.surfaceColor,
                                                      border: Border.all(
                                                        color: state.hasError
                                                            ? Colors.red
                                                            : AppTheme
                                                                .borderColor,
                                                      ),
                                                      borderRadius: BorderRadius
                                                          .circular(AppTheme
                                                              .radiusMedium),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .calendar_today_outlined,
                                                          color: AppTheme
                                                              .textSecondary,
                                                          size: 20,
                                                        ),
                                                        const SizedBox(
                                                            width: 12),
                                                        Obx(() => Text(
                                                              _selectedStartDate
                                                                          .value ==
                                                                      null
                                                                  ? 'Select Date'
                                                                  : '${_selectedStartDate.value!.day}/${_selectedStartDate.value!.month}/${_selectedStartDate.value!.year}',
                                                              style: TextStyle(
                                                                color: _selectedStartDate
                                                                            .value ==
                                                                        null
                                                                    ? AppTheme
                                                                        .textSecondary
                                                                    : AppTheme
                                                                        .textPrimary,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                            )),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                if (state.hasError)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 8, left: 12),
                                                    child: Text(
                                                      state.errorText!,
                                                      style: TextStyle(
                                                        color: Colors.red,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'End Date',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.textPrimary,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        FormField<DateTime>(
                                          validator: (value) {
                                            // End date is optional, but if provided, must be valid
                                            if (_selectedEndDate.value !=
                                                    null &&
                                                _selectedStartDate.value !=
                                                    null &&
                                                _selectedEndDate.value!
                                                    .isBefore(_selectedStartDate
                                                        .value!)) {
                                              return 'End date cannot be before start date';
                                            }
                                            return null;
                                          },
                                          builder:
                                              (FormFieldState<DateTime> state) {
                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                GestureDetector(
                                                  onTap: () =>
                                                      _selectEndDate(context),
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            16),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppTheme.surfaceColor,
                                                      border: Border.all(
                                                        color: state.hasError
                                                            ? Colors.red
                                                            : AppTheme
                                                                .borderColor,
                                                      ),
                                                      borderRadius: BorderRadius
                                                          .circular(AppTheme
                                                              .radiusMedium),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .calendar_today_outlined,
                                                          color: AppTheme
                                                              .textSecondary,
                                                          size: 20,
                                                        ),
                                                        const SizedBox(
                                                            width: 12),
                                                        Obx(() => Expanded(
                                                              child: Text(
                                                                _selectedEndDate
                                                                            .value ==
                                                                        null
                                                                    ? 'Select Date (Optional)'
                                                                    : '${_selectedEndDate.value!.day}/${_selectedEndDate.value!.month}/${_selectedEndDate.value!.year}',
                                                                style:
                                                                    TextStyle(
                                                                  color: _selectedEndDate
                                                                              .value ==
                                                                          null
                                                                      ? AppTheme
                                                                          .textSecondary
                                                                      : AppTheme
                                                                          .textPrimary,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            )),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                if (state.hasError)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 8, left: 12),
                                                    child: Text(
                                                      state.errorText!,
                                                      style: TextStyle(
                                                        color: Colors.red,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Time Selection
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Time',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Time',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    FormField<TimeOfDay>(
                                      validator: (value) {
                                        if (_selectedTime.value == null) {
                                          return 'Time is required';
                                        }
                                        return null;
                                      },
                                      builder:
                                          (FormFieldState<TimeOfDay> state) {
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            GestureDetector(
                                              onTap: () => _selectTime(context),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.surfaceColor,
                                                  border: Border.all(
                                                    color: state.hasError
                                                        ? Colors.red
                                                        : AppTheme.borderColor,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          AppTheme
                                                              .radiusMedium),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .access_time_outlined,
                                                      color: AppTheme
                                                          .textSecondary,
                                                      size: 20,
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Obx(() => Text(
                                                          _selectedTime.value ==
                                                                  null
                                                              ? 'Select Time'
                                                              : _selectedTime
                                                                  .value!
                                                                  .format(
                                                                      context),
                                                          style: TextStyle(
                                                            color: _selectedTime
                                                                        .value ==
                                                                    null
                                                                ? AppTheme
                                                                    .textSecondary
                                                                : AppTheme
                                                                    .textPrimary,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        )),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            if (state.hasError)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 8, left: 12),
                                                child: Text(
                                                  state.errorText!,
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Max Participants
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Max Participants',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _maxParticipantsController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText:
                                      'Enter maximum number of participants',
                                  prefixIcon: Icon(Icons.people,
                                      color: AppTheme.textSecondary),
                                  filled: true,
                                  fillColor: AppTheme.surfaceColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide:
                                        BorderSide(color: AppTheme.borderColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.radiusMedium),
                                    borderSide: BorderSide(
                                        color: AppTheme.primaryColor, width: 2),
                                  ),
                                ),
                                validator:
                                    _eventController.validateMaxParticipants,
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // Create Button
                          Obx(() => SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: _eventController.isCreating
                                      ? null
                                      : () => _createEvent(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                          AppTheme.radiusMedium),
                                    ),
                                  ),
                                  child: _eventController.isCreating
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          'Create Event',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                ),
                              )),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade600,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _selectedStartDate.value = picked;
      // If end date is null or before start date, set it to start date
      if (_selectedEndDate.value == null ||
          _selectedEndDate.value!.isBefore(picked)) {
        _selectedEndDate.value = picked;
      }
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    // Ensure start date is selected first
    if (_selectedStartDate.value == null) {
      Get.snackbar(
        'Error',
        'Please select a start date first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedEndDate.value ?? _selectedStartDate.value!,
      firstDate: _selectedStartDate
          .value!, // End date must be after or equal to start date
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade600,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _selectedEndDate.value = picked;
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade600,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _selectedTime.value = picked;
    }
  }

  void _createEvent() {
    if (_formKey.currentState!.validate()) {
      // Combine start date and time
      final eventStartDateTime = DateTime(
        _selectedStartDate.value!.year,
        _selectedStartDate.value!.month,
        _selectedStartDate.value!.day,
        _selectedTime.value!.hour,
        _selectedTime.value!.minute,
      );

      // Create end date with same time if provided
      final eventEndDateTime = _selectedEndDate.value != null
          ? DateTime(
              _selectedEndDate.value!.year,
              _selectedEndDate.value!.month,
              _selectedEndDate.value!.day,
              _selectedTime.value!.hour,
              _selectedTime.value!.minute,
            )
          : null;

      _eventController.createEvent(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory.value,
        date: eventStartDateTime,
        endDate: eventEndDateTime,
        location: _locationController.text.trim(),
        maxParticipants: int.parse(_maxParticipantsController.text.trim()),
      );
    }
  }
}

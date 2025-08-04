import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/event_controller.dart';
import '../models/event_model.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';

class EventListView extends StatelessWidget {
  EventListView({super.key});

  final EventController _eventController = Get.find<EventController>();
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final height = size.height;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            /* ────────────── APP BAR ────────────── */
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  _roundedIcon(
                    icon: Icons.arrow_back,
                    onTap: Get.back,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text('Events',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                )),
                  ),
                  _roundedIcon(
                    icon: Icons.add,
                    background: AppTheme.primaryColor,
                    iconColor: Colors.white,
                    onTap: () => Get.toNamed(AppRoutes.eventForm),
                  ),
                ],
              ),
            ),

            /* ────────────── SEARCH & FILTER ────────────── */
            _searchFilterCard(),
            const SizedBox(height: 20),

            /* ────────────── LIST EVENTS ────────────── */
            Expanded(
              child: Obx(() {
                if (_eventController.isLoading) {
                  return _loadingShimmer();
                }

                final filtered = _eventController.filteredEvents;
                if (filtered.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _eventController.refreshEvents,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        SizedBox(height: height * 0.2),
                        const EmptyState(
                          icon: Icons.event_busy,
                          title: 'No events found',
                          subtitle: 'Try adjusting your search or filters',
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _eventController.refreshEvents,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildEventCard(context, filtered[i]),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  /* ──────────────────────────────
  |  SEARCH + CATEGORY CHIPS CARD  |
  ────────────────────────────── */
  Widget _searchFilterCard() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            boxShadow: AppTheme.cardShadow,
            border: Border.all(color: AppTheme.borderColor, width: 0.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                /* SEARCH */
                TextFormField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Search',
                    hintText: 'Search events…',
                    prefixIcon:
                        Icon(Icons.search, color: AppTheme.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear,
                                color: AppTheme.textSecondary),
                            onPressed: () {
                              _searchController.clear();
                              _eventController.updateSearchQuery('');
                            },
                          )
                        : null,
                  ),
                  onChanged: _eventController.updateSearchQuery,
                ),
                const SizedBox(height: 16),

                /* CATEGORY CHIPS */
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('All', ''),
                      _buildCategoryChip('Technology', 'technology'),
                      _buildCategoryChip('Sports', 'sports'),
                      _buildCategoryChip('Academic', 'academic'),
                      _buildCategoryChip('Cultural', 'cultural'),
                      _buildCategoryChip('Workshop', 'workshop'),
                      _buildCategoryChip('Conference', 'conference'),
                      _buildCategoryChip('Seminar', 'seminar'),
                      _buildCategoryChip('Competition', 'competition'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  /* ──────────────────────────────
  |  EVENT CARD IN LIST           |
  ────────────────────────────── */
  Widget _buildEventCard(BuildContext context, Event e) {
    log('🪵 build card → ${e.name}');
    final catText = (e.category ?? 'N/A').toUpperCase();

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.eventDetail, arguments: e),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          boxShadow: AppTheme.cardShadow,
          border: Border.all(color: AppTheme.borderColor, width: 0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /* TITLE + CATEGORY */
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                    ),
                  ),
                  StatusChip(
                    label: catText,
                    color: _categoryColor(e.category),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              /* DESCRIPTION (2 lines) */
              Text(
                e.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 16),

              /* DATE + TIME */
              Row(
                children: [
                  _infoChip(Icons.calendar_today_outlined, _safeDate(e.date)),
                  const SizedBox(width: 12),
                  _infoChip(Icons.access_time_outlined, _safeTime(e.date)),
                ],
              ),
              const SizedBox(height: 8),

              /* LOCATION */
              _infoChip(Icons.location_on_outlined, e.location ?? 'TBA',
                  isFull: true),
            ],
          ),
        ),
      ),
    );
  }

  /* ──────────────────────────────
  |  SMALL HELPERS                |
  ────────────────────────────── */
  Widget _roundedIcon({
    required IconData icon,
    Color? background,
    Color? iconColor,
    VoidCallback? onTap,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: background ?? Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: AppTheme.cardShadow,
        ),
        child: IconButton(
          icon: Icon(icon, color: iconColor ?? AppTheme.textPrimary),
          onPressed: onTap,
        ),
      );

  Widget _buildCategoryChip(String label, String category) => Obx(() {
        final selected = _eventController.selectedCategory == category;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => _eventController.updateSelectedCategory(category),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppTheme.primaryColor : AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: selected
                        ? AppTheme.primaryColor
                        : AppTheme.borderColor),
                boxShadow:
                    selected ? AppTheme.elevatedShadow : AppTheme.cardShadow,
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      });

  Widget _infoChip(IconData icon, String text, {bool isFull = false}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(
          mainAxisSize: isFull ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.textSecondary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(text,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      );

  /* ───────── LOADING SHIMMER & EMPTY STATE (unchanged) ───────── */
  Widget _loadingShimmer() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: List.generate(
            5,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: LoadingShimmer(
                height: 120,
                width: double.infinity,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
            ),
          ),
        ),
      );

  /* ──────────────────────────────
  |  SAFE FORMATTERS (nullable)   |
  ────────────────────────────── */
  String _safeDate(DateTime? d) =>
      d == null ? 'TBA' : DateFormat('MMM dd, y').format(d);

  String _safeTime(DateTime? d) =>
      d == null ? 'TBA' : DateFormat('HH:mm').format(d);

  Color _categoryColor(String? c) {
    switch (c?.toLowerCase()) {
      case 'technology':
        return AppTheme.primaryColor;
      case 'sports':
        return AppTheme.successColor;
      case 'academic':
        return AppTheme.warningColor;
      case 'cultural':
        return AppTheme.errorColor;
      case 'workshop':
        return AppTheme.accentColor;
      case 'conference':
        return Color(0xFF6366F1); // Indigo
      case 'seminar':
        return Color(0xFF8B5CF6); // Violet
      case 'competition':
        return Color(0xFFEC4899); // Pink
      default:
        return AppTheme.textSecondary;
    }
  }
}

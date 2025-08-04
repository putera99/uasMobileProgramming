import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/event_model.dart';
import '../theme/app_theme.dart';

class EventDetailView extends StatelessWidget {
  const EventDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final Event? event = Get.arguments as Event?;
    log('🪵 payload → $event');

    if (event == null) {
      return const Scaffold(
        body: Center(child: Text('No event data')),
      );
    }

    log(jsonEncode(event.toJson()));

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Event Details'),
      ),

      // -------- BODY ----------
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _EventCard(event: event),
            const SizedBox(height: 30),
          ],
        ),
      ),

      // -------- REGISTER BUTTON ----------
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(20),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _canRegister(event)
                ? () {
                    // TODO: call API register
                    Get.snackbar('Success', 'You have registered',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green,
                        colorText: Colors.white);
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              disabledBackgroundColor: Colors.grey.shade300,
            ),
            child: Text(
              _canRegister(event) ? 'Register for Event' : 'Event Full',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  bool _canRegister(Event e) => (e.maxParticipants == null ||
      e.currentParticipants == null ||
      e.currentParticipants! < e.maxParticipants!);
}

/*─────────────────────────
|  CARD WIDGET (stateless) |
──────────────────────────*/
class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            // TITLE + CATEGORY
            Row(
              children: [
                Expanded(
                  child: Text(
                    event.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                  ),
                ),
                _Chip(category: event.category),
              ],
            ),
            const SizedBox(height: 20),

            // DATE + TIME
            Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                _Info(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: _safeDate(event.date),
                ),
                const SizedBox(width: 20),
                _Info(
                  icon: Icons.access_time_outlined,
                  label: 'Time',
                  value: _safeTime(event.date),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // LOCATION
            _Info(
              icon: Icons.location_on_outlined,
              label: 'Location',
              value: event.location ?? 'TBA',
            ),
            const SizedBox(height: 16),

            // PARTICIPANTS
            _Info(
              icon: Icons.people_outline,
              label: 'Participants',
              value:
                  '${event.currentParticipants ?? 0}/${event.maxParticipants ?? '-'}',
            ),
            const SizedBox(height: 20),

            // DESCRIPTION
            Text('Description',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    )),
            const SizedBox(height: 8),
            Text(
              event.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.6,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _safeDate(DateTime? d) =>
      d == null ? 'TBA' : DateFormat('EEEE, MMM d, y').format(d);
  String _safeTime(DateTime? d) =>
      d == null ? 'TBA' : DateFormat('h:mm a').format(d);
}

/*─────────────────────────
|  CHIP & INFO SUBWIDGETS  |
──────────────────────────*/
class _Chip extends StatelessWidget {
  const _Chip({required this.category});
  final String? category;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _color(category),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          (category ?? 'N/A').toUpperCase(),
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      );

  Color _color(String? c) {
    switch (c?.toLowerCase()) {
      case 'technology':
        return Colors.blue;
      case 'sports':
        return Colors.green;
      case 'academic':
        return Colors.purple;
      case 'cultural':
        return Colors.orange;
      case 'workshop':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // ⬅️  penting!
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 22),
          ),
          const SizedBox(width: 12),
          Flexible(
            // ⬅️  ganti Expanded
            fit: FlexFit.loose,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // ⬅️  tambah
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87)),
              ],
            ),
          ),
        ],
      );
}

import 'package:flutter/material.dart';
import 'package:tekko/components/agend_list.dart';
import 'package:tekko/components/calendar/kid_week_strip_card.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/styles/app_colors.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  void _handleDateChanged(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: TekkoKidSceneryBackground(
        child: Column(
          children: [
            const TekkoHeaderBar(
              title: 'Mi Agenda',
              subtitle: 'Aventuras y rutinas para hoy',
              showMascotBadge: true,
              mascotAsset: 'assets/images/tekko_agenda.png',
            ),
            KidWeekStripCard(
              initialDate: _selectedDate,
              onDateSelected: _handleDateChanged,
            ),
            AgendList(selectedDate: _selectedDate),
          ],
        ),
      ),
    );
  }
}

// PROTOTYPE ONLY: made-up placeholder data so the screens look alive. The real data
// comes from Dev 3's repositories and view-models.
import 'package:flutter/material.dart';

class Item {
  const Item(this.icon, this.title, this.subtitle);

  final IconData icon;
  final String title;
  final String subtitle;
}

const notes = [
  Item(Icons.sticky_note_2_outlined, 'Buy a water bottle', 'Today'),
  Item(Icons.sticky_note_2_outlined, 'Group project: finish slides', 'Friday'),
  Item(Icons.sticky_note_2_outlined, 'Ask how the beta form works', 'Monday'),
];

const alarms = [
  Item(Icons.alarm, 'Wake up', '6:30 AM · weekdays'),
  Item(Icons.bedtime_outlined, 'Bedtime wind-down', '10:00 PM · every day'),
];

const timers = [
  Item(Icons.timer_outlined, 'Focus session', '25:00'),
  Item(Icons.self_improvement, 'Stretch break', '05:00'),
];

const meds = [
  Item(Icons.medication_outlined, 'Vitamin C', '8:00 AM · after breakfast'),
  Item(Icons.medication_outlined, 'Allergy tablet', '8:00 PM'),
];

const events = [
  Item(Icons.cake_outlined, 'Friend\'s birthday', 'Dec 3'),
  Item(Icons.school_outlined, 'Final defense rehearsal', 'Dec 10 · 2:00 PM'),
];

const comingUp = [
  Item(Icons.water_drop_outlined, 'Drink water', 'in 20 min · soft nudge'),
  Item(Icons.self_improvement, 'Stand up and stretch', 'in 1 h · soft nudge'),
  Item(Icons.medication_outlined, 'Vitamin C', '8:00 AM · hard reminder'),
];

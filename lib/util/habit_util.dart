// given a habit list of completion days
//is the habit completed today

import 'package:habittracker/models/habit.dart';

bool isHabitCompletedToday(List<DateTime> completedDays) {
  final today = DateTime.now();
  return completedDays.any (
    (date) => 
    date.year == today.year &&
    date.month == today.month &&
    date.day == today.day,
  );
}

// prepare heat map datasets

Map <DateTime, int> prepHeatmapDataset(List<Habit> habits){
  Map<DateTime, int> dataset = {};

  for(var habit in habits) {
    for(var date in habit.completedDays) {
      //normalize date to avoid tile mismatch
      final normalizedDate = DateTime(
        date.year,
        date.month,
        date.day,
      );

      // if the date already exist in the dataset, increment its count
      if (dataset.containsKey(normalizedDate)) {
        dataset[normalizedDate] = dataset[normalizedDate]! + 1;
      } else {
        dataset[normalizedDate] = 1;
      }
    }
  }
  
  return dataset;
} 
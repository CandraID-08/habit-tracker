import 'package:flutter/material.dart';
import 'package:habittracker/components/my_drawer.dart';
import 'package:habittracker/components/my_habit_tile.dart';
import 'package:habittracker/components/my_heat_map.dart';
import 'package:habittracker/database/habit_database.dart';
import 'package:habittracker/models/habit.dart';
import 'package:habittracker/util/habit_util.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {

    // read existing habits on app startup
    Provider.of<HabitDatabase>(context, listen: false).readHabits();

    super.initState();
  }


  //text controller
  final TextEditingController textController = TextEditingController();

  //create New Habit
  void createNewHabit() {
    showDialog (
      context: context,
      builder: (context) => AlertDialog(
        content: TextField (
          controller: textController,
          decoration: const InputDecoration (hintText: "Create a new Habit"),
        ),
        actions: [
          //save button
          MaterialButton(onPressed:() {
            // get the new habit name
            String newHabitName = textController.text;

            // save to db
            context.read<HabitDatabase>().addHabit(newHabitName);

            // pop box
            Navigator.pop(context);

            // clear controller
            textController.clear();
            },
            child: const Text('save'),
          ),
          
          // cancel button
          MaterialButton(onPressed: ()  {
            // pop box

            // clear controller
            textController.clear();
          },
          child: const Text('cancel'),
          )
        ],
      ),
    );
  }

  //check habit on & off
  void checkHabitOnOff(bool? value, Habit habit) {

   // update habit completion status
    if(value != null) {
      context.read<HabitDatabase>().updateHabitCompletion(habit.id, value);
    }
  }

  //edit habit box
  void editHabitBox(Habit habit) {
    // set the controller's text to the habits's current name
    textController.text = habit.name;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
        ),
        actions: [
          //save button
          MaterialButton(
            onPressed:() {
              // get the new habit name
              String newHabitName = textController.text;

              // save to db
              context.read<HabitDatabase>().updateHabitName(
                  habit.id, newHabitName
              );

              // pop box
              Navigator.pop(context);

              // clear controller
              textController.clear();
            },
            child: const Text('save'),
          ),
          
          // cancel button
          MaterialButton(onPressed: ()  {
            // pop box

            // clear controller
            textController.clear();
          },
          child: const Text('cancel'),
          )
        ]
      ),
    );
  }

  //delete habit box
  void deleteHabitBox(Habit habit) {

        showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Are you sure you want to delete?"),
        actions: [
          //delete button
          MaterialButton(
            onPressed:() {
              
              // save to db
              context
                .read<HabitDatabase>()
                .deleteHabit(habit.id);

              // pop box
              Navigator.pop(context);
            },
            child: const Text('delete'),
          ),
          
          // cancel button
          MaterialButton(onPressed: ()  {
            // pop box
            Navigator.pop(context);
          },
          child: const Text('cancel'),
          )
        ]
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      drawer: const MyDrawer(),
      floatingActionButton: FloatingActionButton (
        onPressed: createNewHabit,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        child: const Icon(Icons.add),
      ),
      body: ListView (
        children: [
          // H E A T M A P
          _buildHeatMap(),

          // H A B I T L I S T 
          _buildHabitList(),
        ]
      )
    );
  }
  // build heatmap
  Widget _buildHeatMap() {
    //habit database
    final habitDatabase = context.watch<HabitDatabase>(); 
    
    //current habits
    List<Habit> currentHabits = habitDatabase.currentHabits;

    //return heat map UI
    return FutureBuilder<DateTime?>(
      future: habitDatabase.getFirstLaunchDate(),
      builder: (context, snapshot) {
        // once the data is available -> build heatmap
        if(snapshot.hasData) {
          return MyHeatMap(
            startDate: snapshot.data!,
            datasets: prepHeatmapDataset(currentHabits),
          );
        }

        // handle case where no data is returned
        else {
          return Container();
        }
      },
    );
  }
  // build habit list
  Widget _buildHabitList() {
    // habit db
    final habitDatabase = context.watch<HabitDatabase>();
    
    // current habits
    List<Habit> currentHabits = habitDatabase.currentHabits;

    // return list view UI 
    return ListView.builder(
      itemCount: currentHabits.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        //get each individual habit
        final habit = currentHabits[index];

        // check if the habit is completed today
        bool isCompletedToday = isHabitCompletedToday(habit.completedDays);

        // return habit tile UI
        return MyHabitTile(
          text: habit.name,
          isCompleted: isCompletedToday,
          onChanged: (value) => checkHabitOnOff(value, habit),
          editHabit: (context)=> editHabitBox(habit),
          deleteHabit: (context) => deleteHabitBox(habit),
        );
      },
    );
  }
}
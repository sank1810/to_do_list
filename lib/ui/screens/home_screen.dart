import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:to_do_list/models/task.dart';
import 'package:to_do_list/ui/view_models/home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeViewModel _viewModel = HomeViewModel();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tâches",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          return FutureBuilder(
            future: _viewModel.taskList,
            builder: (context, asyncSnapshot) {
              if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (asyncSnapshot.hasError) {
                return Center(child: Text("Une erreur est survenue"));
              }
              final List<Task> taskList = asyncSnapshot.data!;

              return ListView.builder(
                itemCount: taskList.length,
                itemBuilder: (context, index) {
                  Task currentTask = taskList[index];
                  return ListTile(
                    trailing: Checkbox(
                      shape: CircleBorder(),
                      value: currentTask.isCompleted,
                      onChanged: (value) {
                        _viewModel.accomplishTask(task: currentTask);
                      },
                    ),
                    title: Text(taskList[index].name),
                    subtitle: Text(taskList[index].description ?? ""),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showBottomSheet(context: context);
        },
        child: Icon(Icons.add),
      ),
    );
  }

  showBottomSheet({required BuildContext context}) {
    showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleChildScrollView(
                //pour que la vue defile vers le haut et non vers le bas
                reverse: true,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        validator: _viewModel.taskNameValidator,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                          ),
                          hintText: "Nom de la tâche",
                        ),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        autofocus: true,
                        maxLines: null,
                      ),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                          ),
                          hintText: "Description",
                        ),
                        style: TextStyle(fontSize: 18),
                        maxLines: null,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Spacer(),
                  IconButton(
                    onPressed: () {
                      _viewModel.saveTask(
                        formKey: _formKey,
                        nameController: _nameController,
                        descriptionController: _descriptionController,
                      );
                      context.pop();
                    },
                    icon: Icon(Icons.send),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      iconSize: 28,
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(10),
                      ),
                    ),
                  ),
                  SizedBox(width: 18),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:to_do_list/models/task.dart';
import 'package:to_do_list/ui/view_models/home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel = HomeViewModel();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _viewModel.loadTasks();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(
          "Tâches",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          return _viewModel.tasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/flower.png", width: 400),
                      SizedBox(height: 50),
                      Text(
                        "Vous n'avez rien de prévu aujourd'hui",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Passez une excéllente journée !",
                        style: TextStyle(color: Colors.black, fontSize: 16),
                      ),
                      SizedBox(height: 80),
                    ],
                  ),
                )
              : ListView.separated(
                  separatorBuilder: (context, index) =>
                      Divider(indent: 40, endIndent: 20),
                  itemCount: _viewModel.tasks.length,
                  itemBuilder: (context, index) {
                    Task currentTask = _viewModel.tasks[index];
                    return ListTile(
                      trailing: Checkbox(
                        shape: CircleBorder(),
                        value: currentTask.isCompleted,
                        onChanged: (value) async {
                          await _viewModel.accomplishTask(task: currentTask);
                          if (mounted) {
                            // ignore: use_build_context_synchronously
                            showAchievedSnackbar(context: context);
                          }
                        },
                      ),
                      title: Text(
                        _viewModel.tasks[index].name,
                        style: TextStyle(fontSize: 20),
                      ),
                      subtitle: Text(_viewModel.tasks[index].description ?? ""),
                    );
                  },
                );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0XFFE53935),
        foregroundColor: Colors.white,
        onPressed: () {
          showBottomSheet(context: context);
        },
        child: Icon(Icons.add, size: 30),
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
                        context: context,
                        mounted: mounted,
                      );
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

  showAchievedSnackbar({required BuildContext context}) {
    final SnackBar snackBar = SnackBar(
      content: Text("Tâche achevée !"),
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}

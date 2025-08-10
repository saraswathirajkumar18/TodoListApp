import 'package:flutter/material.dart';

class EditPage extends StatelessWidget {
  String taskInfo;
  bool isEdited;
  String? updatedTask;

  EditPage({super.key,
  required this.taskInfo,
  required this.isEdited,
  this.updatedTask,
  });

  @override
  Widget build(BuildContext context) {
    TextEditingController controller1=TextEditingController(text:taskInfo);
    return Scaffold(
      body: Column(
        children:[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children:[
      Text('Edit'),
      IconButton(onPressed:(){}, icon:Icon(Icons.close)),
    
          ]
        ),
          TextField(
        controller:controller1,
        
      ),
          GestureDetector(
            onTap:(){
              isEdited=!isEdited;
              String updatedTaskInfo=controller1.text;
              Navigator.pop(context,updatedTaskInfo);
             //pass data back to home using updatedText
            },
            child: Text('Edit')),
        ]
      ),
    );
  }
}
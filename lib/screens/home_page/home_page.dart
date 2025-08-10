//ToDo List App-Used to add,edit,delete task.Shared Preferences used to store saved/updated data in app.So,User able to manage their data effectively.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //variables used to store-task,taststatus info
    List<String> task=[];
    List taskStatusList=[];
    //reference variable-controller-used to get value in textfield
    TextEditingController controller = TextEditingController();
    //variable-isLoading-used to mention data loading status
    bool isLoading=true;
     @override
     //
     void initState()
     {
      super.initState();
      //fetch data from shared preferences-if any task previously saved
      loadTasks();
     }
//Save user tasks in shared preferences
     Future<void> saveTasks() async
     {
      //call the private constructor in shared preference
      final pref=await SharedPreferences.getInstance();
      //save user entered list of tasks in title='tasks'
      pref.setStringList('tasks',task);
      //save status list for each task- without task status info not able to display accurate task(finished,not completed)
      //shared preferences only store-list of string.So convert list of boolean into list of string,and store 
      pref.setStringList(
    'taskStatus',
    taskStatusList.map((b) => b.toString()).toList()
  );
     }
     //Fetch data from shared preference-To display previously entered task,and task status.
     Future<void> loadTasks() async{
      final preference=await SharedPreferences.getInstance();
      final loadedTasks = preference.getStringList('tasks')??[];
      final loadedStatusStrings = preference.getStringList('taskStatus') ?? [];
      //Update List<String> task=[], List taskStatusList=[]; value using shared preference data.If we don't use setstate changes then updated value not reflect in UI.
      setState((){
        task=loadedTasks;
        //taskStatusList - contains list of boolean data but our shared preferences only store list of string.Also avoid adding of status details incorrectly,i used to create new list based on task index and task status details.
        taskStatusList = List.generate(
      task.length,
      (i) => i < loadedStatusStrings.length && loadedStatusStrings[i] == 'true',
    );
    //now our data is ready so i set isLoading=false,so now display our data in app.
      isLoading = false;
      });
     }
     
     void addTask()
     {
      if(controller.text.isNotEmpty){
              setState((){
            task.add(controller.text);
            controller.clear();
            taskStatusList.add(false);

            
            }
            );
            }
            saveTasks();
     }
  @override
  Widget build(BuildContext context) {
    //Scaffold Widget contains-default layout structure it includes AppBar,body to show content effectively.
    return Scaffold(
      //AppBar-contains title attribute-to display App title
       backgroundColor: Colors.white,
      appBar:AppBar(
        title: Center(child: Text('TODO List App',)),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      //display content line by line-I used column
      body:Column(
        children: [
          //Better UI apperance-I added textfield inside the consider and added styles to container
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            //Row used-because need textfield and add button in one line
            child:Row(
            mainAxisAlignment:MainAxisAlignment.spaceEvenly,
            children: [
              //if we mention scrollable/flexible(listview,textfield) widget inside another flexible widget(row,column),it doesn't know how space need to take-so row takes unbounded height then it throw error.
              //to avoid error-i used expanded-it take as per textfield size otherwise you can meniton some fixed size.
                    Expanded(
                      child: TextField(
                        controller:controller,
                        //style the text field by giving hint text,border type,space between border and content inside textfield
                        decoration:InputDecoration(
                          hintText:'Enter your task...',
                          hintStyle: TextStyle(
                            //color:Colors.black,
                          ),
                       border:OutlineInputBorder(),
                       contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                        ),
                      //user usually prefers to use enter button after enter task .So,I mentioned what action need to do-add task to list.
                      onSubmitted:(_){
                     addTask();
                      }
                      
                      ),
                    ),
                    //SizedBox()-add space between textfield and add button
           const SizedBox(width: 8),
           //used to add user entered task
            ElevatedButton.icon(onPressed:(){
               addTask();
            },icon:Icon(Icons.add),label:Text('Add')),
            /*IconButton(onPressed:(){
            if(controller.text.isNotEmpty){
              setState((){
            task.add(controller.text);
            controller.clear();
            taskStatusList.add(false);
            
            }
            );
            }
            },icon:Icon(Icons.add_circle_outline)),
            */
            ]

          ),),
          Expanded(
            //Intially no task is added means shared preferences has no data-if user added task then saved in shared preferences.
            //So we need time to fetch the data ,so intially set isLoading=true,it shows loading indicator to user to wait for sometime if we didn't mention anything user don't know what happening and they leave the app.
            //Once fetched the data then set to isLoading=false,then check fetched data (task) is empty 
            //task.isEmpty-message about no task is available,else show task 
            child:isLoading
            ?Center(child: CircularProgressIndicator())
            //task is empty show -message-no task
            :task.isEmpty
              ?emptyTaskInfo()
              //use listview to display task
              :ListView.builder(
              itemCount:task.length,
              itemBuilder:(context,index){
                //Card-to style the content 
                return Card(
                   margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                   //using row() we achieve this but using ListTitle's predefined design we achieve with less effort.
                   //ListTitle contains leading,title,trailing-used to show checkbox,text,row()-contains edit,delete button
                  child: ListTile(
                    //add checkbox before task
                    leading:Checkbox(
                      value: taskStatusList[index], 
                      //change checkbox  into rounded rectangular border checkbox
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                      //when user click on check box task ,task status changes (false->true/true->false) and the updated tasks are saved in SharedPreferences.
                     //if don't mention inside setstate-updated value only changed in taskstatuslist but not reflect in UI,so it show only old value not updated value.
                      onChanged:(bool? updatedValue){
                        setState((){
                       taskStatusList[index]=updatedValue!;
                        });
                        saveTasks();
                      }
                    ),
                    title:Text('${task[index]}',
                    //if taskstatus[index]-index mention particular task status-taskstatus[0]-true,task-finished we need to show diff in UI.
                    //status is true add line through text and also change text color
                    style:TextStyle(
                      decoration: taskStatusList[index] 
                ? TextDecoration.lineThrough 
                : null,
            color: taskStatusList[index] 
                ? Colors.grey[600] 
                : null,
                    ),
                    ),
                    trailing:Row(
                     mainAxisSize: MainAxisSize.min,
                      children:[
                        //if user finished the taks ,they are don't to edit the task.So,taks status=true then not show edit button
                        taskStatusList[index]?SizedBox():     
                        IconButton(
                           //When click on edit button-it show dialog,which is like a container 
                          onPressed:()async{
                            //we are getting value from textfield value of alertdialog.
                            //save button(press)-get value,cancel-no value
                          final result =await showDialog<String>(
                    context: context,
                    builder: (context) {
                      //we need another controller to store updated text details
                      final controller1 = TextEditingController(text: task[index]);
                      //alert dialog is show above the current page and blur background
                      //alert dialog contains predefined layout-to display title,content,buttons(cancel,save)
                      return AlertDialog(
                        title:Text('Edit Task'),
                        //show textfield to update the task
                        content:TextField(controller: controller1,
                        //add border to text field
                        decoration:InputDecoration(
                          border:OutlineInputBorder(),
                        ),
                        //user can use either save button or enter key to save updated value
                        //once we updated task we need to go back to home page for that use Navigator.of().pop()
                        //here i used alert dialog so it automatically save the update value.
                        onSubmitted:(value){
                           saveTasks();
                          Navigator.of(context).pop(value.trim());
                        },
                        ),
                        actions:[
                            TextButton(
                              //if user press cancel button-nav back to previous page and no need to send updated value
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),),
                        TextButton(
                          //if user press save button-nav back to previous page and send updated value along with.
                  onPressed: () => Navigator.of(context).pop(controller1.text.trim()),
                  child: const Text('Save'),),
                        ],

                      );
                      /* Dialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Edit', 
                              //style: Theme.of(context).textTheme.headline6
                              ),
                              TextField(controller: controller1),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(controller1.text.trim()),
                  child: const Text('Edit'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );*/
                    },
                  );
                          
                        //to reflect updated value in ui ->set new value for task using setState
                        if (result != null) {
                            setState(() {
                              task[index] = result;
                            });
                          }
                          //We want to store our updation then only we get accurate result from shared preference ,for that call saveTasks()
                       saveTasks();
                        },
                        icon:Icon(Icons.edit),
                        tooltip: 'Edit task',
                        ),
                        //using delete button-delete the task and task status
                        IconButton(
                          onPressed:(){
                          setState((){
                           task.removeAt(index);
                          taskStatusList.removeAt(index);
                          });
                          //update those info in shared preferences
                          saveTasks();
                        },
                        icon:Icon(Icons.delete),
                        tooltip: 'Delete task',
                        color: Colors.red[400],
                        ),
                      ]
                    ),
                  ),
                );
              }
            ),
          ),
          
        ],
      ),
    );
  }
  //emptyTaskInfo()-used to display when empty task list
   Widget emptyTaskInfo() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a task to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}



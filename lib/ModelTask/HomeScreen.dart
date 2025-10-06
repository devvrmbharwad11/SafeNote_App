import 'package:easysafe/ModelTask/dbservice.dart';
import 'package:easysafe/ModelTask/usermoddel.dart';
import 'package:flutter/material.dart';

import 'SignupScreen.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  List<UserModel> user = [];
  final DbService userdB = DbService();

  @override
  void initState() {
    super.initState();
    getuser();
  }

  Future<void> getuser() async {
    final fetchedUsers = await userdB.fetchUser();
    setState(() {
      user = fetchedUsers;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("HomeScreen"),
        actions: [
          IconButton(
            onPressed: () => getuser(),
            icon: Icon(Icons.cloud_download),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
        await Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Signupscreen()),
          );

        },
        child: Icon(Icons.add),
      ),

      body: user.isEmpty
          ? Center(child: Text("No users found"))
          : ListView.builder(
        itemCount: user.length,
        itemBuilder: (context, index) {
          final users = user[index];
          return ListTile(
            title: Text(users.name.toString()),
            subtitle: Text(users.email.toString()),
            trailing: Text(users.number.toString()),
            leading: IconButton(
              onPressed: () async {
                await userdB.removeId(users.id!);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${users.name} deleted')),
                );
                getuser();
              },
              icon: Icon(Icons.delete),
            ),
          );
        },
      ),
    );
  }
}
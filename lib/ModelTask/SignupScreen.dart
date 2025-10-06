import 'package:easysafe/ModelTask/HomeScreen.dart';
import 'package:easysafe/ModelTask/usermoddel.dart';
import 'package:flutter/material.dart';

import 'dbservice.dart';

class Signupscreen extends StatefulWidget {
  const Signupscreen({super.key});

  @override
  State<Signupscreen> createState() => _SignupscreenState();
}

class _SignupscreenState extends State<Signupscreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();
  TextEditingController mobController = TextEditingController();
  List<UserModel> user = [];
  final DbService userdB = DbService();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Sign Up")),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(hintText: "Name"),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),

              TextFormField(
                controller: emailController,
                decoration: InputDecoration(hintText: "Email"),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),

              TextFormField(
                controller: mobController,
                decoration: InputDecoration(hintText: "Mobile Number"),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Mobile number is required';
                  } else if (value.length != 10) {
                    return 'Enter a 10-digit number';
                  }
                  return null;
                },
              ),

              TextFormField(
                controller: passController,
                decoration: InputDecoration(hintText: "Password"),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Password is required';
                  } else if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),


              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final newUser = UserModel(
                      name: nameController.text,
                      email: emailController.text,
                      number: int.parse(mobController.text),
                    );

                    await userdB.addUser(newUser);

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => Homescreen()),
                    );
                  }
                },

                child: Text('Sign UP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
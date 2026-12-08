import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:minimal_chat_app/screens/auth_screen.dart';
import 'package:minimal_chat_app/screens/users_screen.dart';

class AuthChecker extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(stream: FirebaseAuth.instance.authStateChanges(), builder: (context,snapshot){
      if(snapshot.connectionState == ConnectionState.waiting){
        return CircularProgressIndicator();
      }

      if(snapshot.hasError){
        return Text(snapshot.error.toString());
      }

      if(snapshot.hasData){
        return UsersScreen();
      }
      return AuthScreen();
    });
  }
}
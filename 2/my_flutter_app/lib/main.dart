import 'package:flutter/material.dart';
import 'dart:math';

 

void main() {

  runApp(MyApp());

}

 

class MyApp extends StatelessWidget {

  @override

  Widget build(BuildContext context) {

    return MaterialApp(

      home: Scaffold(

        appBar: AppBar(title: Text('Генерація паролю')),

        body: CreateForm(),

      ),

    );

  }

}

 

class CreateForm extends StatefulWidget {

  @override

  _CreateFormState createState() => _CreateFormState();

}

 

class _CreateFormState extends State<CreateForm> {


  String _output = '';
  
  String password = '';
  

  void _handleSubmit() {
    password = '';
      for (int i = 0; i < 16; i++){
        password += String.fromCharCode(Random().nextInt(94) + 33);
      };
    setState(() {

      _output = 'Ваш пароль: ' + password;

    });

  }

 

  @override

  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.all(16.0),

      child: Column(
        children: [

          SizedBox(height: 10),

          ElevatedButton(

            onPressed: _handleSubmit,

            child: Text('Створити пароль'),

          ),

          SizedBox(height: 20),

          Text(_output, style: TextStyle(fontSize: 18)),

        ],

      ),

    );
    
  }

}


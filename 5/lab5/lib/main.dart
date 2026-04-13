import 'package:flutter/material.dart';


void main() {
  debugProfileBuildsEnabled = true;
  runApp(const MyApp());  
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold( 
        appBar: AppBar(title: const Text('Лабораторна робота №5')),
        body: LoginScreen(), 
      ),
    );
  }
}
 

bool validateEmail(String email) => RegExp(r'\S+@\S+\.\S+').hasMatch(email);
bool validatePassword(String password) => password.length >= 6;
double _sliderValue = 20.0;
 

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}
 

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String message = '';

  void handleLogin() {
    final email = emailController.text;
    final password = passwordController.text;

    if (!validateEmail(email)) {
      setState(() => message = 'Invalid email format');
    } else if (!validatePassword(password)) {
      setState(() => message = 'Password must be at least 6 characters');
    } else {
      setState(() => message = 'Login successful!');
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(controller: emailController, decoration: InputDecoration(labelText: 'Email')),
          TextField(controller: passwordController, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
          ElevatedButton(onPressed: handleLogin, child: Text('Login')),
          Text(message),
          Text(
            'Обране значення: ${_sliderValue.toInt()}', 
            style: TextStyle(fontSize: 18),
          ),
          Slider(
            value: _sliderValue,
            min: 0,
            max: 100,
            divisions: 100,
            label: _sliderValue.round().toString(),
            onChanged: (double value) {
              setState(() {
                _sliderValue = value; 
              });
            },
          ),
        ],
      ),
    );
  }
}
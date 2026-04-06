import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Валідація Nickname')),
        body: Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.all(16.0),
            child: FormBuilder(
              key: _formKey, 
              child: Column(
                children: [
                  FormBuilderTextField(
                    name: 'nickname',
                    decoration: const InputDecoration(
                      labelText: 'Nickname',
                      hintText: 'Hakutan777',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null) {
                        return 'Поле не може бути порожнім';
                      }
                      if (!RegExp(r'^[a-zA-z0-9]{5,15}$').hasMatch(value)) {
                        return 'Невірний формат Nickname';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).removeCurrentSnackBar();

                      if (_formKey.currentState?.saveAndValidate() ?? false) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Nickname валідний: ${_formKey.currentState?.value['nickname']}'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Будь ласка, виправте помилки у формі'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text('Перевірити'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
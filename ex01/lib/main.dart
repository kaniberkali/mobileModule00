import 'package:flutter/material.dart';

void main() {
  runApp(Ex01App());
}

class Ex01App extends StatefulWidget
{
  @override
  Ex01AppState createState() => Ex01AppState();
}

class Ex01AppState extends State<Ex01App> {

  static String text = 'A   simple text';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ex01',
      home: Scaffold(
        body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  decoration: BoxDecoration(
                    color: Color.fromARGB(255, 98, 98, 0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white
                    ),
                    onPressed: () {
                      print('Button pressed');
                      setState(() {
                        text = text == 'A   simple text' ? 'Hello World' : 'A   simple text';
                      });
                    }, child: Text('Click Me', style: TextStyle(
                    color: Colors.black
                ),)),
              ],
            )
        ),
      ),
    );
  }
}
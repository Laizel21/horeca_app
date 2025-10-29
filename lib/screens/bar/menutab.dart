import 'package:flutter/material.dart';

class MenuTab extends StatefulWidget {
  const MenuTab({super.key});


  @override
  State<MenuTab> createState() => _MenuTabState();
}

class _MenuTabState extends State<MenuTab> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed:() {} ,
        child: Image.asset(
          "assets/icons/home.png",
          width: 35,
          height: 35,
        ),
      ),
    );
  }
}




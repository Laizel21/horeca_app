import 'package:flutter/material.dart';

class CustomScaffold extends StatelessWidget {
  const CustomScaffold({super.key, this.child});
final Widget? child;
  @override
    Widget build(BuildContext context) {
      return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(
          color: Colors.white, //change your color here
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Image.asset(
            'assets/images/Buzzparade_orange.png',
            fit: BoxFit.cover,
            height: double.infinity,
            width: double.infinity,),
            SafeArea(
              child: child!,
            ),
        ],
      ),
    );
  }
}
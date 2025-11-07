import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return SizedBox(
      height: size.height * 0.45,
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Color(0xFFD2C1B6), 
          image: DecorationImage(
            image: AssetImage("assets/images/photo1.png"), 
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
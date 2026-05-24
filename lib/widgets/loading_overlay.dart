import 'package:flutter/material.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.movie, color: Colors.red, size: 50),
            SizedBox(height: 20),
            Icon(Icons.menu_book, color: Colors.red, size: 50),
            SizedBox(height: 20),
            Icon(Icons.videogame_asset, color: Colors.red, size: 50),
            SizedBox(height: 40),
            CircularProgressIndicator(
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}
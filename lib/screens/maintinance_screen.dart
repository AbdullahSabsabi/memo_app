import 'package:flutter/material.dart';
import 'package:memo/widgets/logo_widget.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(height: 150),
              LogoWidget(),
              SizedBox(height: 25),
              Image(
                image: AssetImage(
                  'assets/images/mdi_scheduled-maintenance.png',
                ),
              ),
              SizedBox(height: 25),

              Text(
                'Our app is currently',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              Text(
                'undergoing scheduled',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              Text(
                'maintenance',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

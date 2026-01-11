import 'package:camera_app/src/core/constants/contry_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CountryCodePicker extends StatelessWidget {
  final Function(String) onCountrySelected;

  const CountryCodePicker({super.key, required this.onCountrySelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300.h,
      child: ListView.builder(
        itemCount: countryCodes.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text("${countryCodes[index]['country']} +(${countryCodes[index]['code']})"),
            onTap: () {
              onCountrySelected(countryCodes[index]['code']!);
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}

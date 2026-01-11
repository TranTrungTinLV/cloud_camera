import 'package:flutter/widgets.dart';

class PrivacyEntity {
  String title;
  bool? isSleepImmediately;
  bool valueSleepImmediately;
  bool? isSleepOnTime;
  bool valueSleepOnTime;
  String? description;
  String? image;
  Color? colour;
  IconData? icons;
  String? route;
  PrivacyEntity({
    required this.title,
    this.isSleepOnTime = false,
    this.image,
    this.icons,
    this.colour,
    this.isSleepImmediately = false,
    this.valueSleepOnTime = false,
    this.description,
    this.route,
    this.valueSleepImmediately = false,
  });
}

class PrivacyModel extends PrivacyEntity {
  PrivacyModel({
    required super.title,
    super.isSleepOnTime,
    super.isSleepImmediately,
    super.valueSleepOnTime,
    super.route,
    super.icons,

    super.valueSleepImmediately,
  });
}

class SettingSleepDateTimeModel extends PrivacyEntity {
  SettingSleepDateTimeModel({required super.title, super.image, super.icons, super.colour, required super.description});
}

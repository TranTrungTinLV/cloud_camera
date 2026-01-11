// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

class FeatureIcon {
  final IconData icon;
  final String label;

  FeatureIcon({required this.icon, required this.label});
}

class OnboardingModel {
  final String? img;
  final String? title;
  final String description;
  final List<FeatureIcon>? features;
  final String buttonText;

  OnboardingModel({this.img, this.title, required this.description, this.features, required this.buttonText});
}

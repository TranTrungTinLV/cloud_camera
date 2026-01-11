class AlertPushEntity {
  String? title;
  String? description;
  bool switchValue;
  bool? isSwitch;

  AlertPushEntity({this.title, this.description, this.switchValue = false, this.isSwitch = false});
}

class AlertPushModel extends AlertPushEntity {
  AlertPushModel({super.title, super.description, super.switchValue = false, super.isSwitch = false});

  // (Tùy chọn) Nếu cần convert từ JSON:
  factory AlertPushModel.fromJson(Map<String, dynamic> json) => AlertPushModel(
    title: json['title'],
    description: json['description'],
    switchValue: json['switchValue'],
    isSwitch: json['isSwitch'],
  );
}

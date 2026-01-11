class FilterWarningModel {
  final String iconFill;

  final String labelFill;

  final String? msgCode;
  FilterWarningModel({required this.iconFill, required this.labelFill, this.msgCode});
}

List<FilterWarningModel> filterItem = [
  FilterWarningModel(iconFill: 'assets/images/icons/dashboard.svg', labelFill: 'all', msgCode: 'all'),
  FilterWarningModel(iconFill: 'assets/images/icons/sound_detection.svg', labelFill: 'sound', msgCode: 'ipc_bang'),
  FilterWarningModel(iconFill: 'assets/images/icons/human_detection.svg', labelFill: 'human', msgCode: 'ipc_human'),
  FilterWarningModel(iconFill: 'assets/images/icons/move.svg', labelFill: 'move', msgCode: 'ipc_motion'),
];

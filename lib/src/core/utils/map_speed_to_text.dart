String mapSpeedToText(int speed) {
  switch (speed) {
    case 1:
      return "1×";
    case 3:
      return "2×"; // speed=3 thực chất là 2× vì sdk trả về [1,2]
    case 4:
      return "4×";
    default:
      return "1×";
  }
}

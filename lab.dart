void main() {
  int a = 10;
  int b = 5;
  String op = "+"; 

  switch (op) {
    case "+":
      print("Result = ${a + b}");
      break;

    case "-":
      print("Result = ${a - b}");
      break;

    case "*":
      print("Result = ${a * b}");
      break;

    case "/":
      print("Result = ${a / b}");
      break;

    default:
      print("Invalid Operator");
  }
}

import 'dart:convert';

void main() {
  // A. Lista liczb
  print("=== ZADANIE 1A ===");
  String jsonTextA = '''
[1, 5, 8, 3, 2]
''';
  final dataA = jsonDecode(jsonTextA) as List;

  int suma = 0;
  print("Liczby w liście:");
  for (var liczba in dataA) {
    print("- $liczba");
    suma += liczba as int;
  }
  print("Suma wszystkich liczb: $suma");

  print("\n=== ZADANIE 1B ===");
  String jsonTextB = '''
{
  "group": "Dart",
  "students": ["Ola", "Adam", "Kasia"]
}
''';
  final dataB = jsonDecode(jsonTextB) as Map<String, dynamic>;

  print("Grupa: ${dataB["group"]}");
  print("Studenci:");
  for (var student in dataB["students"]) {
    print("- $student");
  }

  print("\n=== ZADANIE 1C ===");
  String jsonTextC = '''
{
  "product": {
    "name": "Laptop",
    "price": 3500
  }
}
''';
  final dataC = jsonDecode(jsonTextC) as Map<String, dynamic>;

  print("Nazwa produktu: ${dataC["product"]["name"]}");
  print("Cena: ${dataC["product"]["price"]} zł");
}
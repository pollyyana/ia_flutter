# Exemplo Detalhado: Geração de Código

## Entrada (Few-Shot Prompt)

```dart
class CounterNotifier extends ChangeNotifier {
  int _count = 0;
  int get count => _count;

  void increment() {
    _count++;
    notifyListeners();
  }
}

// Agora crie um ThemeNotifier
// para gerenciar tema claro/escuro
```

## Saída Esperada

```dart
class ThemeNotifier extends ChangeNotifier {
  bool _isDark = false;
  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }
}
```

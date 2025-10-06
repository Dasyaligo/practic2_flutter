import 'package:flutter/material.dart';

void main() {
  runApp(const GestureTrackerApp());
}

class GestureTrackerApp extends StatelessWidget {
  const GestureTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Отслеживание жестов',
      theme: ThemeData(useMaterial3: true),
      home: const GestureTrackerScreen(),
    );
  }
}

class GestureTrackerScreen extends StatefulWidget {
  const GestureTrackerScreen({super.key});

  @override
  State<GestureTrackerScreen> createState() => _GestureTrackerScreenState();
}

class _GestureTrackerScreenState extends State<GestureTrackerScreen> {
  String _lastGesture = 'Жесты не обнаружены';
  int _gestureCount = 0;
  List<String> _gestureHistory = [];
  Color _backgroundColor = Colors.white;

  // Для отслеживания масштаба
  double _currentScale = 1.0;
  double _lastReportedScale = 1.0;

  void _addGesture(String gesture) {
    setState(() {
      _lastGesture = gesture;
      _gestureCount++;
      _gestureHistory.insert(0, gesture);
      if (_gestureHistory.length > 5) {
        _gestureHistory.removeLast();
      }
    });
  }

  void _setSwipeColor(String direction) {
    Color color;
    switch (direction) {
      case 'влево':
        color = const Color.fromARGB(255, 55, 155, 191);
        break;
      case 'вправо':
        color = const Color.fromARGB(255, 203, 139, 215);
        break;
      case 'вверх':
        color = const Color.fromARGB(255, 28, 180, 25);
        break;
      case 'вниз':
        color = const Color.fromARGB(255, 227, 0, 231);
        break;
      default:
        color = const Color.fromARGB(255, 247, 0, 0);
    }
    setState(() {
      _backgroundColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Отслеживание жестов'),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => _addGesture('Обнаружен тап'),
        onLongPress: () => _addGesture('Долгое нажатие обнаружено'),
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity != null) {
            if (details.primaryVelocity! > 0) {
              _setSwipeColor('вправо');
              _addGesture('Свайп вправо');
            } else if (details.primaryVelocity! < 0) {
              _setSwipeColor('влево');
              _addGesture('Свайп влево');
            }
          }
        },
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity != null) {
            if (details.primaryVelocity! > 0) {
              _setSwipeColor('вниз');
              _addGesture('Свайп вниз');
            } else if (details.primaryVelocity! < 0) {
              _setSwipeColor('вверх');
              _addGesture('Свайп вверх');
            }
          }
        },
        child: Container(
          color: _backgroundColor,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Счётчик жестов
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Всего жестов: $_gestureCount',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Центр: изображение + текст жеста
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Масштабируемое изображение
                      SizedBox(
                        width: 300,
                        height: 300,
                        child: InteractiveViewer(
                          boundaryMargin: const EdgeInsets.all(20),
                          minScale: 0.5,
                          maxScale: 5.0,
                          constrained: false,
                          onInteractionUpdate: (details) {
                            _currentScale = details.scale;
                          },
                          onInteractionEnd: (details) {
                            const threshold = 0.1;
                            if (_currentScale > _lastReportedScale + threshold) {
                              _addGesture('Увеличение');
                              _lastReportedScale = _currentScale;
                            } else if (_currentScale < _lastReportedScale - threshold) {
                              _addGesture('Уменьшение');
                              _lastReportedScale = _currentScale;
                            }
                          },
                          child: Image.network(
                            'https://avatars.mds.yandex.net/i?id=4af96bcaf29685058d0344a420234780347ca8d5-5227965-images-thumbs&n=13',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      // Текст поверх изображения
                      Positioned(
                        bottom: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _lastGesture,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // История жестов
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'История жестов:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ..._gestureHistory
                            .map((gesture) => Text('- $gesture'))
                            .toList(),
                      ],
                    ),
                  ),
                  // Подсказка
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      '💡 Разведите/сведите два пальца, чтобы изменить масштаб',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
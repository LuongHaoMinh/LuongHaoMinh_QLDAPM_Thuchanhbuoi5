import 'package:flutter/material.dart';
import 'weather_service.dart'; // Import file logic vừa tạo

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: WeatherScreen(),
  ));
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _controller = TextEditingController();
  final WeatherService _weatherService = WeatherService();

  // Biến chứa kết quả thời tiết (Future)
  Future<Map<String, dynamic>>? _weatherData;

  // Hàm được gọi khi bấm nút "Xem thời tiết"
  void _getWeather() {
    setState(() {
      _weatherData = _weatherService.fetchWeather(_controller.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dự Báo Thời Tiết'), backgroundColor: Colors.blueAccent),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Ô nhập tên thành phố
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Nhập tên thành phố (VD: Ha Noi, London)',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),

            // 2. Nút bấm
            ElevatedButton(
              onPressed: _getWeather,
              child: const Text('Xem Thời Tiết'),
            ),
            const SizedBox(height: 20),

            // 3. Khu vực hiển thị kết quả (Dùng FutureBuilder)
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _weatherData, // Lắng nghe biến này
                builder: (context, snapshot) {
                  // Trạng thái 1: Chưa bấm nút hoặc chưa có dữ liệu
                  if (snapshot.connectionState == ConnectionState.none) {
                    return const Text('Hãy nhập tên thành phố và bấm nút.');
                  }

                  // Trạng thái 2: Đang tải
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  // Trạng thái 3: Có lỗi xảy ra
                  if (snapshot.hasError) {
                    return Text(
                      'Lỗi: ${snapshot.error}'.replaceAll('Exception: ', ''),
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    );
                  }

                  // Trạng thái 4: Có dữ liệu thành công -> Hiển thị
                  if (snapshot.hasData) {
                    final data = snapshot.data!;
                    final temp = data['main']['temp']; // Nhiệt độ
                    final desc = data['weather'][0]['description']; // Mô tả
                    final icon = data['weather'][0]['icon']; // Mã icon ảnh
                    final cityName = data['name']; // Tên chuẩn của TP

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$cityName',
                          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                        ),
                        // Hiển thị ảnh icon từ server OpenWeather
                        Image.network(
                          'https://openweathermap.org/img/wn/$icon@2x.png',
                          width: 100,
                          height: 100,
                        ),
                        Text(
                          '${temp.toStringAsFixed(1)}°C',
                          style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          desc.toUpperCase(), // Viết hoa mô tả
                          style: const TextStyle(fontSize: 20, color: Colors.grey),
                        ),
                      ],
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
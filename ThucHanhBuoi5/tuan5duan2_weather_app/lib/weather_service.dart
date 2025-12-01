import 'dart:convert'; // Để xử lý dữ liệu JSON
import 'package:http/http.dart' as http; // Thư viện gọi mạng

class WeatherService {
  // Thay thế bằng API Key của bạn vừa copy ở Bước 2
  final String apiKey = '07c05ebbd7a47a4a16315e0de35afd50';

  Future<Map<String, dynamic>> fetchWeather(String city) async {
    // Tạo đường link yêu cầu dữ liệu
    final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=vi');

    // Gửi yêu cầu đi (GET)
    final response = await http.get(url);

    if (response.statusCode == 200) {
      // Nếu thành công (200 OK), giải mã dữ liệu JSON trả về
      return json.decode(response.body);
    } else {
      // Nếu lỗi (ví dụ sai tên thành phố), ném ra thông báo lỗi
      throw Exception('Không tìm thấy thành phố này!');
    }
  }
}
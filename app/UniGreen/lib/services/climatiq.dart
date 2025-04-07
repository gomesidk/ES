import 'dart:convert';
import 'package:http/http.dart' as http;

class ClimatiqService {
  final String _apiKey = "M8S3CXHEA91EZEC930436MZB5G"; // Replace with your API Key
  final String _baseUrl = "https://beta3.api.climatiq.io";

  Future<Map<String, dynamic>?> estimate({required String activityId, required double quantity, String unit = "kg"}) async {
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };

    // Prepare the request body with the emission factor and parameters
    var requestBody = jsonEncode({
      'emission_factor': {
        'activity_id': activityId,
        'data_version': '^6',
      },
      'parameters': {
        'energy': 4200,  // Energy consumption in kWh (adjust as needed)
        'energy_unit': 'kWh',  // Unit of the energy (in kWh)
      },
    });

    // Send the POST request to the Climatiq API
    var response = await http.post(
      Uri.parse(_baseUrl),
      headers: headers,
      body: requestBody,
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      var co2e = data['co2e'];
      var co2eUnit = data['co2e_unit'];

    } else if (response.statusCode == 400) {
      print('Error 400: Bad Request. Please check your data and parameters.');
    } else if (response.statusCode == 401) {
      print('Error 401: Unauthorized. Check your API key.');
    } else {
      print('Request failed with status: ${response.statusCode}');
    }
    return null;
  }

}

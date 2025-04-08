import 'dart:convert';
import 'package:http/http.dart' as http;

class ClimatiqService {
  final String _apiKey = "M8S3CXHEA91EZEC930436MZB5G"; // Replace with your API Key
  final String _baseUrl = "https://beta3.api.climatiq.io";

  // Function to send data to Climatiq API for each activity
  Future<Map<String, dynamic>?> estimate({
    required String activityId,
    required double quantity,
    String unit = "kg",
  }) async {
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
        'quantity': quantity,
        'unit': unit,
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
      return {
        'co2e': data['co2e'],
        'co2e_unit': data['co2e_unit'],
      };
    } else {
      print('Error: ${response.statusCode}');
      return null;
    }
  }

  // Function to estimate carbon footprint for diet
  Future<Map<String, dynamic>?> estimateDiet(double redMeatConsumption, double plantBasedConsumption) async {
    // Activity IDs for diet-related questions (you should find or assign these IDs)
    String redMeatActivityId = 'diet_red_meat';
    String plantBasedActivityId = 'diet_plant_based';

    // Send data for red meat consumption
    var redMeatData = await estimate(
      activityId: redMeatActivityId,
      quantity: redMeatConsumption,
    );

    // Send data for plant-based food consumption
    var plantBasedData = await estimate(
      activityId: plantBasedActivityId,
      quantity: plantBasedConsumption,
    );

    // Combine the results
    return {
      'redMeat': redMeatData,
      'plantBased': plantBasedData,
    };
  }

  // Function to estimate carbon footprint for home-related activities (e.g., energy consumption)
  Future<Map<String, dynamic>?> estimateHome(double energyConsumption) async {
    String activityId = 'home_energy';

    return await estimate(
      activityId: activityId,
      quantity: energyConsumption,
      unit: 'kWh',
    );
  }

  // Function to estimate carbon footprint for stuff (e.g., material goods, clothing)
  Future<Map<String, dynamic>?> estimateStuff(double quantity) async {
    String activityId = 'stuff_materials'; // Example activity ID for stuff

    return await estimate(
      activityId: activityId,
      quantity: quantity,
    );
  }

  // Function to estimate carbon footprint for transportation
  Future<Map<String, dynamic>?> estimateTransportation(double distance, String modeOfTransport) async {
    String activityId;

    // Map transportation mode to the corresponding activity ID
    if (modeOfTransport == 'car') {
      activityId = 'transport_car';
    } else if (modeOfTransport == 'plane') {
      activityId = 'transport_plane';
    } else {
      activityId = 'transport_other';
    }

    return await estimate(
      activityId: activityId,
      quantity: distance,
      unit: 'km',
    );
  }
}

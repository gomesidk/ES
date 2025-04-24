import 'dart:convert';

chooseStruct(activityId){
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
  return requestBody;
}
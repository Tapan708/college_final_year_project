// lib/core/constants/location_data.dart

const Map<String, Map<String, List<String>>> locationData = {
  'India': {
    'Gujarat': [
      'Ahmedabad', 'Surat', 'Vadodara', 'Rajkot', 'Gandhinagar',
      'Bhavnagar', 'Jamnagar', 'Junagadh', 'Anand', 'Nadiad'
    ],
    'Maharashtra': [
      'Mumbai', 'Pune', 'Nagpur', 'Nashik', 'Aurangabad',
      'Thane', 'Solapur', 'Kolhapur'
    ],
    'Rajasthan': [
      'Jaipur', 'Jodhpur', 'Udaipur', 'Kota', 'Ajmer',
      'Bikaner', 'Jaisalmer'
    ],
    'Delhi': [
      'New Delhi', 'Central Delhi', 'North Delhi',
      'South Delhi', 'East Delhi', 'West Delhi'
    ],
    'Goa': ['Panaji', 'Margao', 'Vasco da Gama', 'Mapusa', 'Calangute'],
    'Kerala': [
      'Thiruvananthapuram', 'Kochi', 'Kozhikode',
      'Thrissur', 'Munnar', 'Alleppey'
    ],
    'Karnataka': ['Bengaluru', 'Mysuru', 'Hubli', 'Mangaluru', 'Coorg'],
    'Tamil Nadu': ['Chennai', 'Coimbatore', 'Madurai', 'Tiruchirappalli', 'Ooty'],
    'Himachal Pradesh': ['Shimla', 'Manali', 'Dharamshala', 'Kullu'],
    'Uttarakhand': ['Dehradun', 'Haridwar', 'Rishikesh', 'Nainital', 'Mussoorie'],
    'West Bengal': ['Kolkata', 'Darjeeling', 'Siliguri', 'Howrah'],
    'Uttar Pradesh': ['Lucknow', 'Agra', 'Varanasi', 'Prayagraj', 'Mathura'],
  },
  'United Arab Emirates': {
    'Dubai': [
      'Downtown Dubai', 'Jumeirah', 'Deira',
      'Bur Dubai', 'Marina', 'Palm Jumeirah'
    ],
    'Abu Dhabi': ['Abu Dhabi City', 'Al Ain', 'Yas Island'],
    'Sharjah': ['Sharjah City'],
  },
  'United States': {
    'California': ['Los Angeles', 'San Francisco', 'San Diego', 'San Jose'],
    'New York': ['New York City', 'Buffalo', 'Rochester'],
    'Florida': ['Miami', 'Orlando', 'Tampa'],
  },
};

List<String> getCountries() => locationData.keys.toList();

List<String> getStates(String country) =>
    locationData[country]?.keys.toList() ?? [];

List<String> getCities(String country, String state) =>
    locationData[country]?[state] ?? [];

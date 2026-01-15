import '../models/address/address_model.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/api_constants.dart';

class AddressRepository {
  final ApiClient _apiClient;

  AddressRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient(baseUrl: ApiConstants.baseUrl);

  Future<List<AddressModel>> getAddresses(String token) async {
    try {
      final response = await _apiClient.get(
        '/customer/addresses',
        headers: {'Authorization': 'Bearer $token'},
      );
      final data = response.data as List;
      return data.map((e) => AddressModel.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch addresses: $e');
    }
  }

  Future<AddressModel> addAddress(AddressModel address, String token) async {
    try {
      final response = await _apiClient.post(
        '/customer/addresses',
        body: address.toJson(),
        headers: {'Authorization': 'Bearer $token'},
      );
      return AddressModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to add address: $e');
    }
  }

  Future<AddressModel> updateAddress(
      int id, AddressModel address, String token) async {
    try {
      final response = await _apiClient.put(
        '/customer/addresses/$id',
        body: address.toJson(),
        headers: {'Authorization': 'Bearer $token'},
      );
      return AddressModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update address: $e');
    }
  }

  Future<void> deleteAddress(int id, String token) async {
    try {
      await _apiClient.delete(
        '/customer/addresses/$id',
        headers: {'Authorization': 'Bearer $token'},
      );
    } catch (e) {
      throw Exception('Failed to delete address: $e');
    }
  }
}

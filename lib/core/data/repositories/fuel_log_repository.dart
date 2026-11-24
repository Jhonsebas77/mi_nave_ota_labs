part of 'repositories.dart';

abstract class FuelLogRepository {
  Future<List<FuelLog>> getByVehicle(String vehicleId);
  Future<FuelLog> create(FuelLog log);
  Future<void> delete(String id);
}

part of 'repositories.dart';

abstract class MaintenanceRepository {
  Future<List<MaintenanceRecord>> getByVehicle(String vehicleId);
  Future<MaintenanceRecord> create(MaintenanceRecord record);
  Future<void> delete(String id);
}

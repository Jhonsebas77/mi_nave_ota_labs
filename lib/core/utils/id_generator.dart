part of 'utils.dart';

const Uuid _uuid = Uuid();

/// Genera un id mock equivalente a `gen_random_uuid()` del schema Postgres.
String generateId() => _uuid.v4();

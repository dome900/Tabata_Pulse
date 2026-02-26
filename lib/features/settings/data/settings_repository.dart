import '../domain/tabata_profile.dart';

abstract class SettingsRepository {
  Future<TabataProfile> loadProfile();
  Future<void> saveProfile(TabataProfile profile);
  Future<String> exportProfileToCsv(TabataProfile profile);
}

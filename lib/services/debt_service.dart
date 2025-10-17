import '../models/debt_person.dart';
import 'storage_service.dart';

class DebtService {
  static Future<List<DebtPerson>> loadDebts() async {
    try {
      return await StorageService.loadDebtPeople();
    } catch (e) {
      print('Error loading debts: $e');
      return [];
    }
  }

  static Future<void> saveDebts(List<DebtPerson> debts) async {
    try {
      await StorageService.saveAllDebtPeople(debts);
    } catch (e) {
      print('Error saving debts: $e');
      rethrow;
    }
  }

  static Future<void> addDebt(DebtPerson debt) async {
    try {
      final debts = await loadDebts();
      debts.add(debt);
      await saveDebts(debts);
    } catch (e) {
      print('Error adding debt: $e');
      rethrow;
    }
  }

  static Future<void> updateDebt(DebtPerson updatedDebt) async {
    try {
      final debts = await loadDebts();
      final index = debts.indexWhere((d) => d.name == updatedDebt.name);
      if (index != -1) {
        debts[index] = updatedDebt;
        await saveDebts(debts);
      }
    } catch (e) {
      print('Error updating debt: $e');
      rethrow;
    }
  }

  static Future<void> deleteDebt(String name) async {
    try {
      final debts = await loadDebts();
      debts.removeWhere((d) => d.name == name);
      await saveDebts(debts);
    } catch (e) {
      print('Error deleting debt: $e');
      rethrow;
    }
  }
}
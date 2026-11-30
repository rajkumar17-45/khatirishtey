class FamilyCategories {
  FamilyCategories._();

  static const e = 'E';
  static const d = 'D';
  static const c = 'C';
  static const b = 'B';
  static const a = 'A';

  static const all = [e, d, c, b, a];

  static const labels = {
    e: 'Sambhal Parivar',
    d: 'Uttam Parivar',
    c: 'Ati Uttam Parivar',
    b: 'Param Uttam Pratishthit Parivar',
    a: 'Sarvottam Parivar',
  };

  static const descriptions = {
    e: 'Families with disabled or differently-abled children seeking suitable relationships',
    d: 'Families with less than 5 bigha land and limited income',
    c: 'Families with 6–15 bigha land and other income sources',
    b: 'Families with more than 20 bigha land and higher income from other sources',
    a: 'Families with more than 50 bigha land',
  };

  static String code(String category) {
    final value = category.trim().toUpperCase();
    return all.contains(value) ? value : e;
  }
}

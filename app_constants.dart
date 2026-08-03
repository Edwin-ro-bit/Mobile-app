class AppConstants {
  static const allowedUniversityEmailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const universities = ['MUCE', 'UoI', 'RUCU'];
  static const categories = [
    'Books',
    'Electronics',
    'Fashion',
    'Housing',
    'Services',
    'Other',
  ];
  static const conditions = ['New', 'Like New', 'Good', 'Used'];
  static const localCacheBox = 'market_cache';
}

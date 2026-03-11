class QuerryTable {
  static const plantTypesTable = "tbl_planttypes";
   static const orders = "tbl_orders";
  static var dbUpgradeQueryTable = [
    '''
    ALTER TABLE $plantTypesTable ADD COLUMN growDays INTEGER DEFAULT 0
    ''',
  ];
  static var dbQueryTable = [
     '''
    CREATE TABLE $plantTypesTable (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      growDays INTEGER NOT NULL
    )
    ''',

     '''
    CREATE TABLE $orders (
       id INTEGER PRIMARY KEY AUTOINCREMENT,
      plantName TEXT,
      qty INTEGER,
      supplyDate TEXT,
      startDate TEXT
    )
    ''',
    
  ];
}

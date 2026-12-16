enum AppModule {
  employees('employees'),
  roles('roles'),
  users('users'),
  generalSettings('general_settings'),
  holidays('holidays'),
  attendance('attendance'),
  payroll('payroll');

  const AppModule(this.key);
  final String key;

  static AppModule? fromKey(String key) {
    for (final module in AppModule.values) {
      if (module.key == key) return module;
    }
    return null;
  }
}

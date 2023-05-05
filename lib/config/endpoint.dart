class Endpoint {
  Endpoint._();

  // static const baseUrl = 'http://localhost:8000';
  static const baseUrl = 'https://api.getmelon.app';

  //Auth
  static const authSignUp = '/auth/signup/';
  static const authLogIn = '/auth/token/';

  static const me = '/users/me/';

  static const transactionsCreateOrder = '/transactions/create_order/';
  static const transactionsCapture = '/transactions/capture/';

  static const subscriptionPlans = '/subscription_plans/';

  static const devices = '/devices/';
}

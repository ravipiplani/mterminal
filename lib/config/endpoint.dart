class Endpoint {
  Endpoint._();

  static const baseUrl = 'http://localhost:8000';

  //Auth
  static const authSignUp = '/auth/signup/';
  static const authLogIn = '/auth/token/';

  static const me = '/users/me/';

  static const transactionsCreateOrder = '/transactions/create_order/';

  static const subscriptionPlans = '/subscription_plans/';
}

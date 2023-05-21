class Endpoint {
  Endpoint._();

  static const website = 'https://mterminal.app';

  static const baseUrl = 'http://localhost:8000';
  // static const baseUrl = 'https://api.mterminal.app';

  //Auth
  static const authGetUser = '/auth/get_user/';
  static const authSignUp = '/auth/signup/';
  static const authLogIn = '/auth/token/';
  static const authAuthenticate = '/auth/authenticate/';
  static const authVerify = '/auth/verify/';

  static const me = '/users/me/';

  static const transactionsCreateOrder = '/transactions/create_order/';
  static const transactionsCapture = '/transactions/capture/';

  static const subscriptionPlans = '/subscription_plans/';

  static const devices = '/devices/';
}

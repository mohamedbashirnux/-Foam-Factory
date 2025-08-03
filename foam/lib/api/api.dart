class Api {
  // Use your computer's IP address for Android emulator
  static const String baseUrl = 'http://192.168.100.27/foam1';


  // Your admin login endpoint  waaye
  static const String adduser = '$baseUrl/build/pages/App/add_user.php';
  static const String loginuser = '$baseUrl/build/pages/App/login_user.php';
  static const String fetch_products =
      '$baseUrl/build/pages/App/read_the_products.php';
  static const String readproducts =
      '$baseUrl/build/pages/App/read_all_products.php';
  static const String buyproducts = '$baseUrl/build/pages/App/buy_product.php';
  static const String orderuser = '$baseUrl/build/pages/App/get_orders.php';
}

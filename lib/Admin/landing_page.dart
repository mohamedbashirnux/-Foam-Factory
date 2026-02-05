import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api.dart';
import 'custom_bottom_navbar.dart';
import 'package:provider/provider.dart';
import '../models/cart_model.dart';
import 'profile_page.dart';
import 'orders_page.dart';

class LandingPage extends StatefulWidget {
  final Map user;
  LandingPage({Key? key, required this.user}) : super(key: key);

  @override
  _LandingPageState createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  List products = [];
  bool isLoading = true;
  int _selectedIndex = 0; // 0 = Home

  @override
  void initState() {
    super.initState();
    // Debug: Print user object to see the structure
    print('DEBUG: User object in LandingPage: ${widget.user}');
    fetchProducts();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh products when app becomes active
    fetchProducts();
  }

  String getImageUrl(dynamic imageField) {
    if (imageField == null || imageField.toString().isEmpty) return '';
    final String image = imageField.toString();
    // If the value already contains 'uploads/production_batches/', just prepend Api.baseUrl
    if (image.contains('uploads/production_batches/')) {
      return '${Api.baseUrl}/build/$image';
    } else {
      // Otherwise, assume it's just the filename
      return '${Api.baseUrl}/build/uploads/production_batches/$image';
    }
  }

  Future<void> fetchProducts() async {
    final response = await http.get(Uri.parse(Api.fetch_products));
    final data = jsonDecode(response.body);
    if (data['status'] == 'success') {
      setState(() {
        products = data['products'];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load products')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyWidget;
    if (_selectedIndex == 3) {
      bodyWidget = ProfilePage(user: widget.user);
    } else if (_selectedIndex == 2) {
      // FIXED: Use correct user ID field
      final userId = widget.user['id'] ?? widget.user['user_id'] ?? 1;
      print('DEBUG: OrdersPage userId: $userId');
      print('DEBUG: Available user keys: ${widget.user.keys.toList()}');
      bodyWidget = OrdersPage(userId: userId);
    } else {
      bodyWidget = isLoading
          ? Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? Center(child: Text('No products found.'))
              : RefreshIndicator(
                  onRefresh: fetchProducts,
                  child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.68,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final String imageUrl = getImageUrl(product['image1']);
                      final String name = product['product_name']?.toString() ??
                          'Product #${product['product_id']}';
                      final String quantity =
                          product['quantity']?.toString() ?? '';
                      final String price =
                          product['purchase_price']?.toString() ?? '';
                      
                      // Debug: Print image URL
                      print('Product: $name, Image URL: $imageUrl');
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProductDetailPage(
                                  product: product,
                                  getImageUrl: getImageUrl,
                                  user: widget.user),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF6C63FF).withOpacity(0.07),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(22)),
                                    color: Colors.grey[100],
                                  ),
                                  child: imageUrl.isNotEmpty
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(22)),
                                          child: Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error,
                                                    stackTrace) {
                                              print('Image error for $imageUrl: $error');
                                              return Center(
                                                  child: Icon(
                                                      Icons.broken_image,
                                                      size: 48,
                                                      color:
                                                          Colors.grey[400]));
                                            },
                                          ),
                                        )
                                      : Center(
                                          child: Icon(Icons.image,
                                              size: 48,
                                              color: Colors.grey[300])),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                        color: Color(0xFF232323),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Quantity: $quantity',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (price.isNotEmpty)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 6.0),
                                        child: Text(
                                          '\$${price}',
                                          style: TextStyle(
                                            color: Color(0xFF6C63FF),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('Foam Factory Shop',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Color(0xFF6C63FF),
        elevation: 0,
        centerTitle: true,
        actions: [
          Consumer<CartModel>(
            builder: (context, cart, child) => Stack(
              children: [
                IconButton(
                  icon: Icon(Icons.shopping_cart_outlined, color: Colors.white),
                  onPressed: () {},
                ),
                if (cart.count > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${cart.count}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Color(0xFFF3F4F8),
      body: bodyWidget,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

class ProductDetailPage extends StatefulWidget {
  final Map product;
  final String Function(dynamic) getImageUrl;
  final Map user;
  const ProductDetailPage(
      {required this.product, required this.getImageUrl, required this.user});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int selectedQuantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final getImageUrl = widget.getImageUrl;
    List<String> images = [];
    if (product['image1'] != null && product['image1'].toString().isNotEmpty)
      images.add(product['image1']);
    if (product['image2'] != null && product['image2'].toString().isNotEmpty)
      images.add(product['image2']);
    if (product['image3'] != null && product['image3'].toString().isNotEmpty)
      images.add(product['image3']);
    final String name = product['product_name']?.toString() ??
        'Product #${product['product_id']}';
    final int maxQuantity =
        int.tryParse(product['quantity']?.toString() ?? '1') ?? 1;
    final double price =
        double.tryParse(product['purchase_price']?.toString() ?? '0') ?? 0;
    final String description = product['product_description']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: Color(0xFF6C63FF),
        elevation: 0,
      ),
      backgroundColor: Color(0xFFF3F4F8),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 280,
              child: images.isEmpty
                  ? Center(
                      child:
                          Icon(Icons.image, size: 80, color: Colors.grey[300]))
                  : PageView.builder(
                      itemCount: images.length,
                      itemBuilder: (context, idx) {
                        final String imageUrl = getImageUrl(images[idx]);
                        return Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                      child: Icon(Icons.broken_image,
                                          size: 80, color: Colors.grey[400])),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF232323)),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'Available: $maxQuantity',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Text('Quantity:', style: TextStyle(fontSize: 16)),
                      SizedBox(width: 12),
                      IconButton(
                        icon: Icon(Icons.remove),
                        onPressed: selectedQuantity > 1
                            ? () => setState(() => selectedQuantity--)
                            : null,
                      ),
                      Text('$selectedQuantity', style: TextStyle(fontSize: 16)),
                      IconButton(
                        icon: Icon(Icons.add),
                        onPressed: selectedQuantity < maxQuantity
                            ? () => setState(() => selectedQuantity++)
                            : null,
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Unit Price: \$${price.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Total: \$${(price * selectedQuantity).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  if (description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        description,
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    ),
                  SizedBox(height: 24),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        padding:
                            EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      icon: Icon(Icons.add_shopping_cart),
                      label: Text('Add to Cart',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Provider.of<CartModel>(context, listen: false).add({
                          ...product,
                          'selected_quantity': selectedQuantity
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added to cart!')),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 16),
                  Center(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding:
                            EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      icon: Icon(Icons.shopping_bag),
                      label: Text('Buy Now',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentFormPage(
                              product: product,
                              quantity: selectedQuantity,
                              totalPrice: price * selectedQuantity,
                              user: widget.user,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentFormPage extends StatefulWidget {
  final Map product;
  final int quantity;
  final double totalPrice;
  final Map user;

  const PaymentFormPage({
    Key? key,
    required this.product,
    required this.quantity,
    required this.totalPrice,
    required this.user,
  }) : super(key: key);

  @override
  State<PaymentFormPage> createState() => _PaymentFormPageState();
}

class _PaymentFormPageState extends State<PaymentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _selectedPaymentMethod = 'evc';
  bool _isProcessing = false;

  final List<Map<String, dynamic>> paymentMethods = [
    {
      'value': 'evc',
      'label': 'EVC Plus',
      'icon': Icons.phone_android,
      'color': Colors.blue,
    },
    {
      'value': 'jeeb',
      'label': 'Jeeb',
      'icon': Icons.account_balance_wallet,
      'color': Colors.orange,
    },
    {
      'value': 'zaad',
      'label': 'Zaad',
      'icon': Icons.mobile_friendly,
      'color': Colors.green,
    },
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _processPurchase() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // FIXED: Use correct user ID field
      final userId = widget.user['id'] ?? widget.user['user_id'] ?? 1;
      print('DEBUG: Sending purchase for user_id: $userId');
      print('DEBUG: User object: ${widget.user}');
      print('DEBUG: Product ID: ${widget.product['product_id']}');
      print('DEBUG: Quantity: ${widget.quantity}');
      print('DEBUG: Total Price: ${widget.totalPrice}');
      
      final requestBody = {
        'user_id': userId,
        'product_id': widget.product['product_id'],
        'quantity': widget.quantity,
        'purchase_price': widget.totalPrice,
        'image1': widget.product['image1'],
        'payment_method': _selectedPaymentMethod,
        'payment_phone': _phoneController.text.trim(),
      };
      
      print('DEBUG: Request body: $requestBody');
      
      final response = await http.post(
        Uri.parse(Api.buyproducts),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      final data = jsonDecode(response.body);
      print('DEBUG: Purchase response data: $data');

      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        if (data['success'] == true) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              icon: Icon(Icons.check_circle, color: Colors.green, size: 48),
              title: Text('Purchase Successful!'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Your order has been placed successfully.'),
                  SizedBox(height: 8),
                  Text(
                    'Payment Method: ${_selectedPaymentMethod.toUpperCase()}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Phone: ${_phoneController.text}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  if (data['purchase_id'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Order ID: ${data['purchase_id']}',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pop(); // Go back to product detail
                    Navigator.of(context).pop(); // Go back to main page
                  },
                  child: Text('OK'),
                ),
              ],
            ),
          );
        } else {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              icon: Icon(Icons.error, color: Colors.red, size: 48),
              title: Text('Purchase Failed'),
              content: Text(data['message'] ?? 'Something went wrong.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      print('DEBUG: Exception in purchase: $e');
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            icon: Icon(Icons.error, color: Colors.red, size: 48),
            title: Text('Network Error'),
            content: Text('Please check your internet connection and try again.\n\nError: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment Details'),
        backgroundColor: Color(0xFF6C63FF),
        elevation: 0,
      ),
      backgroundColor: Color(0xFFF3F4F8),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Summary Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Summary',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF232323),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      widget.product['product_name'] ?? 'Product',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Quantity:',
                            style: TextStyle(color: Colors.grey[600])),
                        Text('${widget.quantity}',
                            style: TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Amount:',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                          '\$${widget.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C63FF),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Payment Method Selection
              Text(
                'Select Payment Method',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF232323),
                ),
              ),
              SizedBox(height: 16),

              ...paymentMethods
                  .map((method) => Container(
                        margin: EdgeInsets.only(bottom: 12),
                        child: RadioListTile<String>(
                          value: method['value'],
                          groupValue: _selectedPaymentMethod,
                          onChanged: (value) {
                            setState(() {
                              _selectedPaymentMethod = value!;
                            });
                          },
                          title: Row(
                            children: [
                              Icon(method['icon'],
                                  color: method['color'], size: 24),
                              SizedBox(width: 12),
                              Text(
                                method['label'],
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          activeColor: Color(0xFF6C63FF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          tileColor: Colors.white,
                        ),
                      ))
                  .toList(),

              SizedBox(height: 24),

              // Phone Number Input
              Text(
                'Payment Phone Number',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF232323),
                ),
              ),
              SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText:
                      'Enter your ${_selectedPaymentMethod.toUpperCase()} phone number',
                  prefixIcon: Icon(Icons.phone, color: Color(0xFF6C63FF)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFF6C63FF), width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (!RegExp(r'^[0-9]{9,12}$').hasMatch(value.trim())) {
                    return 'Please enter a valid phone number (9-12 digits)';
                  }
                  return null;
                },
              ),

              SizedBox(height: 32),

              // Process Payment Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isProcessing ? null : _processPurchase,
                  child: _isProcessing
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Process Payment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
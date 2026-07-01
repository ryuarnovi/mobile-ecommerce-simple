import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/cart_service.dart';
import '../services/api.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final int subtotal;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.subtotal,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _kecamatanController = TextEditingController();
  final _kelurahanController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedProvince = '';
  String _selectedProvinceId = '';
  String _selectedCity = '';
  String _selectedCityId = '';
  String _selectedCourier = 'jne';
  String _selectedService = '';
  int _shippingCost = 0;
  String _estimatedTime = '';

  List<Map<String, dynamic>> _provinces = [];
  List<Map<String, dynamic>> _cities = [];
  List<Map<String, dynamic>> _services = [];

  bool _loadingProvinces = true;
  bool _loadingCities = false;
  bool _loadingCost = false;

  String _paymentMethod = 'Transfer';

  final List<String> _couriers = ['jne', 'tiki', 'pos'];
  final Map<String, String> _courierNames = {
    'jne': 'JNE',
    'tiki': 'TIKI',
    'pos': 'POS Indonesia',
  };

  @override
  void initState() {
    super.initState();
    _loadProvinces();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = await ApiService.getCurrentUser();
    final result = await ApiService.getProfile();
    if (result['success'] == true && result['profile'] != null) {
      final p = result['profile'];
      setState(() {
        _addressController.text = p['address'] ?? '';
        _postalCodeController.text = p['postal_code'] ?? '';
        _phoneController.text = p['phone'] ?? '';
      });
    }
  }

  Future<void> _loadProvinces() async {
    setState(() => _loadingProvinces = true);
    final result = await ApiService.getProvinces();
    if (result['success'] == true && result['data'] != null) {
      setState(() {
        _provinces = List<Map<String, dynamic>>.from(result['data']);
        _loadingProvinces = false;
      });
    } else {
      setState(() => _loadingProvinces = false);
    }
  }

  Future<void> _loadCities() async {
    if (_selectedProvinceId.isEmpty) return;
    setState(() {
      _loadingCities = true;
      _selectedCity = '';
      _selectedCityId = '';
      _shippingCost = 0;
      _services = [];
      _selectedService = '';
    });
    final result = await ApiService.getCities(_selectedProvinceId);
    if (result['success'] == true && result['data'] != null) {
      setState(() {
        _cities = List<Map<String, dynamic>>.from(result['data']);
        _loadingCities = false;
      });
    } else {
      setState(() => _loadingCities = false);
    }
  }

  Future<void> _loadShippingCost() async {
    if (_selectedCityId.isEmpty) return;
    setState(() {
      _loadingCost = true;
      _shippingCost = 0;
      _services = [];
      _selectedService = '';
    });

    int totalWeight = 0;
    for (var item in widget.cartItems) {
      totalWeight += item.quantity * 250;
    }
    if (totalWeight < 1000) totalWeight = 1000;

    final result = await ApiService.getShippingCost(
      origin: '501',
      destination: _selectedCityId,
      weight: totalWeight,
      courier: _selectedCourier,
    );

    if (result['success'] == true && result['data'] != null) {
      final data = result['data'];
      if (data is List && data.isNotEmpty) {
        final costs = data[0]['costs'] as List?;
        if (costs != null) {
          setState(() {
            _services = costs.cast<Map<String, dynamic>>();
            _loadingCost = false;
          });
        } else {
          setState(() => _loadingCost = false);
        }
      } else {
        setState(() => _loadingCost = false);
      }
    } else {
      setState(() => _loadingCost = false);
    }
  }

  String formatPrice(int price) {
    return 'Rp ${price.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProvince.isEmpty) {
      _showError('Pilih provinsi tujuan');
      return;
    }
    if (_selectedCity.isEmpty) {
      _showError('Pilih kota tujuan');
      return;
    }
    if (_selectedService.isEmpty) {
      _showError('Pilih layanan pengiriman');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Pesanan'),
        content: Text('Anda yakin ingin memesan dengan total ${formatPrice(widget.subtotal + _shippingCost)}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Ya, Pesan')),
        ],
      ),
    );

    if (confirm != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final itemsData = widget.cartItems
        .map((e) => {
              'product_id': e.id,
              'product_name': e.name,
              'price': e.price,
              'quantity': e.quantity,
              'image_url': e.imageUrl,
            })
        .toList();

    final result = await ApiService.checkout(
      address: "${_addressController.text.trim()}, Kel. ${_kelurahanController.text.trim()}, Kec. ${_kecamatanController.text.trim()}",
      city: _selectedCity,
      province: _selectedProvince,
      postalCode: _postalCodeController.text.trim(),
      phone: _phoneController.text.trim(),
      shippingCost: _shippingCost,
      paymentMethod: _paymentMethod,
      estimatedTime: _estimatedTime,
      courier: _selectedCourier,
      courierService: _selectedService,
      items: itemsData,
    );

    if (!mounted) return;
    Navigator.pop(context);

    if (result['success'] == true) {
      await CartService.clearCart();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dibuat!')),
      );
      Navigator.pop(context, true);
    } else {
      _showError(result['error'] ?? 'Gagal membuat pesanan');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _addressController.dispose();
    _kecamatanController.dispose();
    _kelurahanController.dispose();
    _postalCodeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.subtotal + _shippingCost;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Produk Dipesan'),
                ...widget.cartItems.map((item) => _buildOrderItemCard(item)),
                const SizedBox(height: 20),
                _sectionTitle('Alamat Pengiriman'),
                _buildAddressForm(),
                const SizedBox(height: 20),
                _sectionTitle('Kurir & Biaya Kirim'),
                _buildCourierSection(),
                const SizedBox(height: 20),
                _sectionTitle('Metode Pembayaran'),
                _buildPaymentSection(),
                const SizedBox(height: 20),
                _buildTotalSection(total),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _placeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Buat Pesanan',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade800,
        ),
      ),
    );
  }

  Widget _buildOrderItemCard(CartItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item.imageUrl.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: item.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    )
                  : Image.asset(
                      'assets/images/${item.imageUrl}',
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${item.quantity}x ${formatPrice(item.price)}'),
                ],
              ),
            ),
            Text(
              formatPrice(item.price * item.quantity),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Alamat Penerima',
                prefixIcon: Icon(Icons.home),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Alamat wajib diisi' : null,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            _loadingProvinces
                ? const LinearProgressIndicator()
                : DropdownButtonFormField<String>(
                    value: _selectedProvince.isEmpty ? null : _selectedProvince,
                    decoration: const InputDecoration(
                      labelText: 'Provinsi Tujuan',
                      prefixIcon: Icon(Icons.map),
                      border: OutlineInputBorder(),
                    ),
                    items: _provinces.map((p) {
                      return DropdownMenuItem<String>(
                        value: p['province'].toString(),
                        child: Text(p['province'].toString()),
                      );
                    }).toList(),
                    onChanged: (val) {
                      final selected = _provinces.firstWhere(
                        (p) => p['province'] == val,
                      );
                      setState(() {
                        _selectedProvince = val!;
                        _selectedProvinceId = selected['province_id'].toString();
                        _selectedCity = '';
                        _selectedCityId = '';
                        _shippingCost = 0;
                        _services = [];
                        _selectedService = '';
                      });
                      _loadCities();
                    },
                    validator: (v) => v == null ? 'Pilih provinsi' : null,
                  ),
            const SizedBox(height: 12),
            if (_selectedProvinceId.isNotEmpty)
              _loadingCities
                  ? const LinearProgressIndicator()
                  : DropdownButtonFormField<String>(
                      value: _selectedCity.isEmpty ? null : _selectedCity,
                      decoration: const InputDecoration(
                        labelText: 'Kota Tujuan',
                        prefixIcon: Icon(Icons.location_city),
                        border: OutlineInputBorder(),
                      ),
                      items: _cities.map((c) {
                        return DropdownMenuItem<String>(
                          value: c['city_name'].toString(),
                          child: Text(c['city_name'].toString()),
                        );
                      }).toList(),
                      onChanged: (val) {
                        final selected = _cities.firstWhere(
                          (c) => c['city_name'] == val,
                        );
                        setState(() {
                          _selectedCity = val!;
                          _selectedCityId = selected['city_id'].toString();
                          _shippingCost = 0;
                          _services = [];
                          _selectedService = '';
                        });
                        _loadShippingCost();
                      },
                      validator: (v) => v == null ? 'Pilih kota' : null,
                    ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kecamatanController,
              decoration: const InputDecoration(
                labelText: 'Kecamatan',
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.trim().isEmpty ? 'Kecamatan wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kelurahanController,
              decoration: const InputDecoration(
                labelText: 'Kelurahan / Desa / RT / RW',
                prefixIcon: Icon(Icons.maps_home_work),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.trim().isEmpty ? 'Kelurahan/Desa/RT/RW wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _postalCodeController,
              decoration: const InputDecoration(
                labelText: 'Kode Pos',
                prefixIcon: Icon(Icons.mail),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v!.isEmpty) return 'Kode pos wajib diisi';
                if (v.length < 5) return 'Kode pos tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Telepon Penerima',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (v) {
                if (v!.isEmpty) return 'Telepon wajib diisi';
                if (v.length < 10) return 'Nomor telepon tidak valid';
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourierSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih Kurir', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _couriers.map((c) {
                final selected = _selectedCourier == c;
                return ChoiceChip(
                  label: Text(_courierNames[c]!),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      _selectedCourier = c;
                      _shippingCost = 0;
                      _services = [];
                      _selectedService = '';
                    });
                    if (_selectedCityId.isNotEmpty) _loadShippingCost();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            if (_loadingCost)
              const LinearProgressIndicator()
            else if (_services.isNotEmpty) ...[
              const Text('Pilih Layanan', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._services.map((svc) {
                final serviceName = svc['service'] ?? '';
                final cost = (svc['cost'] as List?)?.firstOrNull;
                final value = cost is Map ? cost['value'] ?? 0 : 0;
                final etd = cost is Map ? cost['etd'] ?? '-' : '-';
                final desc = svc['description'] ?? '';

                return RadioListTile<String>(
                  title: Text('$serviceName - $desc'),
                  subtitle: Text('${formatPrice(int.tryParse(value.toString()) ?? 0)} | Estimasi: $etd hari'),
                  value: serviceName,
                  groupValue: _selectedService,
                  onChanged: (val) {
                    setState(() {
                      _selectedService = val!;
                      _shippingCost = int.tryParse(value.toString()) ?? 0;
                      _estimatedTime = etd;
                    });
                  },
                );
              }),
            ] else if (_selectedCityId.isNotEmpty)
              const Text('Tidak ada layanan tersedia untuk kurir ini'),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            RadioListTile<String>(
              title: const Text('Transfer Bank'),
              subtitle: const Text('Bayar via transfer ke rekening kami'),
              value: 'Transfer',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            RadioListTile<String>(
              title: const Text('COD (Bayar di Tempat)'),
              subtitle: const Text('Bayar saat barang diterima'),
              value: 'COD',
              groupValue: _paymentMethod,
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalSection(int total) {
    return Card(
      color: Colors.blue.shade800,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _totalRow('Subtotal', formatPrice(widget.subtotal)),
            const SizedBox(height: 8),
            _totalRow('Biaya Kirim', formatPrice(_shippingCost)),
            const Divider(color: Colors.white54),
            const SizedBox(height: 8),
            _totalRow('Total Bayar', formatPrice(total), bold: true),
          ],
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            fontSize: bold ? 18 : 16,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            fontSize: bold ? 18 : 16,
          ),
        ),
      ],
    );
  }
}

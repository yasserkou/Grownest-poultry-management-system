import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../state/market_notifier.dart';
import '../../domain/entities/market_entity.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// ─── Mode: add new ad OR edit existing ───────────────────────
class AddSaleScreen extends ConsumerStatefulWidget {
  final MarketEntity? existingAd; // null = add mode, non-null = edit mode

  const AddSaleScreen({super.key, this.existingAd});

  @override
  ConsumerState<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends ConsumerState<AddSaleScreen> {
  File? imageFile;
  late final TextEditingController _typeController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late final TextEditingController _locationController;
  late final TextEditingController _phoneController;
  final _picker = ImagePicker();

  Position? _currentPosition;
  String _gpsLocation = 'GPS non utilisé';

  bool get _isEditMode => widget.existingAd != null;

  @override
  void initState() {
    super.initState();
    // Pre-fill fields in edit mode
    final ad = widget.existingAd;
    _typeController     = TextEditingController(text: ad?.title    ?? '');
    _quantityController = TextEditingController(text: ad?.quantity.toString() ?? '');
    _priceController    = TextEditingController(text: ad?.price.toString()    ?? '');
    _locationController = TextEditingController(text: ad?.location ?? '');
    _phoneController    = TextEditingController(text: ad?.phone    ?? '');
    _gpsLocation = ad?.location ?? 'GPS non utilisé';
  }

  @override
  void dispose() {
    _typeController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ===== PICK IMAGE =====
  Future<void> pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () async {
                Navigator.pop(context);
                final picked =
                    await _picker.pickImage(source: ImageSource.camera);
                if (picked != null && mounted) {
                  setState(() => imageFile = File(picked.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final picked =
                    await _picker.pickImage(source: ImageSource.gallery);
                if (picked != null && mounted) {
                  setState(() => imageFile = File(picked.path));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // ===== GET LOCATION =====
  Future<void> getLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return;

      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    if (!mounted) return;
      setState(() => _currentPosition = position);

      final placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      if (placemarks.isEmpty) return;

      final place = placemarks.first;
      final state = place.administrativeArea ?? '';
      setState(() {
        _gpsLocation =
            '${place.locality ?? place.subAdministrativeArea}, $state, ${place.country}';
        _locationController.text = _gpsLocation;
      });
    } catch (_) {}
  }

  // ===== SUBMIT =====
  Future<void> submitAd() async {
    final type = _typeController.text.trim();
    final quantityText = _quantityController.text.trim();
    final priceText = _priceController.text.trim();
    final location = _locationController.text.trim();
    final phone = _phoneController.text.trim();

    // In edit mode, image is optional (keep existing)
    if (type.isEmpty || quantityText.isEmpty || priceText.isEmpty ||
        location.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

  
    final quantity = int.tryParse(quantityText) ?? 0;
    final price = double.tryParse(priceText) ?? 0;

    if (quantity <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantité ou prix invalide')),
      );
      return;
    }

    // Resolve imagePath: new image OR keep existing
    final String? resolvedImagePath =
        imageFile?.path ?? widget.existingAd?.imagePath;

    final currentUser = ref.read(authNotifierProvider).user;
    if (currentUser == null) return;

    if (_isEditMode) {
      // ─── EDIT MODE ─────────────────────────────────────────
      await ref.read(marketNotifierProvider.notifier).updateSale(
        widget.existingAd!.id,
        title: type,
        quantity: quantity,
        price: price,
        imagePath: resolvedImagePath,
        location: location,
        phone: phone,
        lat: _currentPosition?.latitude ?? widget.existingAd?.lat,
        lng: _currentPosition?.longitude ?? widget.existingAd?.lng,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce modifiée avec succès')),
      );
    } else {
      // ─── ADD MODE ──────────────────────────────────────────
      ref.read(marketNotifierProvider.notifier).addSale(
            title: type,
            quantity: quantity,
            price: price,
            ownerId: currentUser.id.toString(),
            imagePath: resolvedImagePath,
            location: location,
            phone: phone,
            lat: _currentPosition?.latitude,
            lng: _currentPosition?.longitude,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce ajoutée avec succès')),
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Current image to display: new pick OR existing ad image
    final existingImagePath = widget.existingAd?.imagePath as String?;
    final hasExistingImage = existingImagePath != null &&
        existingImagePath.isNotEmpty &&
        File(existingImagePath).existsSync();

    return Scaffold(
      backgroundColor: const Color(0xfff2f5f7),
      appBar: AppBar(
        title: Text(_isEditMode ? 'Modifier l\'annonce' : 'Post Ad'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: .08), blurRadius: 15)
            ],
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              // ─── Image picker ──────────────────────────────
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(15),
                  ),
                child: imageFile != null
  ? ClipRRect(
      borderRadius: BorderRadius.circular(15),
      // نستخدم Image.network أو Container على Web بدلاً من Image.file
      child: kIsWeb
          ? Container(color: Colors.grey[300], child: const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)))
          : Image.file(imageFile!, fit: BoxFit.cover))
  : hasExistingImage
      ? ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: kIsWeb
              ? Container(color: Colors.grey[300], child: const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)))
              : Image.file(File(existingImagePath!), fit: BoxFit.cover))
      : const Center(
          child: Icon(Icons.camera_alt,
              size: 50, color: Colors.grey)),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _typeController,
                decoration: const InputDecoration(
                    labelText: 'Type de poulet',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Quantité', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Prix (DA)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Localisation',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.gps_fixed, color: Colors.green),
                    onPressed: getLocation,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(_gpsLocation,
                  style: const TextStyle(
                      color: Colors.green, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Numéro de téléphone',
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: submitAd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text(
                    _isEditMode ? 'Enregistrer les modifications' : 'Post Ad',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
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

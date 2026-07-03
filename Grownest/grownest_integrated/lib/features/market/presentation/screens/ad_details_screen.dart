import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/market_entity.dart';

// ✅ typed MarketEntity — no Map<String,dynamic>
class AdDetailsScreen extends StatelessWidget {
  final MarketEntity ad;
  const AdDetailsScreen({super.key, required this.ad});

  Future<void> _call(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    try {
      final url = Uri.parse('tel:$phone');
      if (await canLaunchUrl(url)) await launchUrl(url);
    } catch (_) {}
  }

  Future<void> _whatsapp(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    try {
      final url = Uri.parse('https://wa.me/$phone');
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    // ✅ typed entity fields — no ad['key'] access
    final lat       = ad.lat ?? 35.0;
    final lng       = ad.lng ?? -0.63;
    final imagePath = ad.imagePath ?? '';

    return Scaffold(
      backgroundColor: const Color(0xfff2f5f7),
      body: LayoutBuilder(builder: (context, constraints) {
        return SingleChildScrollView(
          child: Column(children: [
            // ── Hero image ───────────────────────────────
            Stack(children: [
              Hero(
                tag: imagePath,
                child: imagePath.isNotEmpty && File(imagePath).existsSync()
                    ? Image.file(File(imagePath),
                        height: 280, width: double.infinity,
                        fit: BoxFit.cover)
                    : Container(
                        height: 280, color: Colors.grey[300],
                        child: const Center(
                            child: Icon(Icons.image, size: 80, color: Colors.grey))),
              ),
              Container(
                height: 280,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black54, Colors.transparent]),
                ),
              ),
              Positioned(
                top: 40, left: 15,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context)),
                ),
              ),
              Positioned(
                bottom: 20, left: 15, right: 15,
                child: Text(ad.title,
                    style: const TextStyle(
                        fontSize: 24, color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ),
            ]),
            const SizedBox(height: 15),
            // ── Details card ─────────────────────────────
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 15)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${ad.price} DA/kg',
                      style: const TextStyle(
                          fontSize: 22, color: Colors.green,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(children: [
                    const Icon(Icons.location_on, color: Colors.grey),
                    const SizedBox(width: 5),
                    Expanded(child: Text(ad.location ?? '-')),
                  ]),
                  const SizedBox(height: 10),
                  Text('🐔 Quantité: ${ad.quantity}',
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 20),
                  // ── Map ──────────────────────────────
                  SizedBox(
                    height: 220,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: FlutterMap(
                        options: MapOptions(
                            initialCenter: LatLng(lat, lng),
                            initialZoom: 15),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://a.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.yasser.grownest',
                          ),
                          MarkerLayer(markers: [
                            Marker(
                              point: LatLng(lat, lng),
                              width: 40, height: 40,
                              child: const Icon(Icons.location_on,
                                  color: Colors.red, size: 35),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  // ── Call + WhatsApp ──────────────────
                  Row(children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _call(ad.phone),
                        icon: const Icon(Icons.phone),
                        label: const Text('Call'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _whatsapp(ad.phone),
                        icon: const Icon(Icons.chat),
                        label: const Text('WhatsApp'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ]),
        );
      }),
    );
  }
}

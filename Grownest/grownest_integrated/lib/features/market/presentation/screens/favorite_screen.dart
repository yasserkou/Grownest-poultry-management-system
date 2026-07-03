import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/market_notifier.dart';
import '../../domain/entities/market_entity.dart';
import 'ad_details_screen.dart';

class FavoriteScreen extends ConsumerWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ typed List<MarketEntity> — no Map access
    final favorites = ref.watch(
      marketNotifierProvider.select((s) =>
          s.ads.where((ad) => ad.isFav).toList()),
    );

    return SafeArea(
      child: favorites.isEmpty
          ? const Center(
              child: Text('Aucun favori',
                  style: TextStyle(fontSize: 16, color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 100),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final item      = favorites[index]; // ✅ MarketEntity
                final imagePath = item.imagePath ?? '';

                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AdDetailsScreen(ad: item)),
                  ),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(
                          color: Colors.black.withValues(alpha: .06),
                          blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(20)),
                        child: imagePath.isNotEmpty &&
                                File(imagePath).existsSync()
                            ? Image.file(File(imagePath),
                                width: 120, height: 100, fit: BoxFit.cover)
                            : Container(
                                width: 120, height: 100,
                                color: Colors.grey[300],
                                child: const Icon(Icons.image)),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              Text('${item.price} DA/kg',
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Row(children: [
                                const Icon(Icons.inventory_2, size: 14),
                                const SizedBox(width: 4),
                                Expanded(child: Text('${item.quantity}',
                                    overflow: TextOverflow.ellipsis)),
                              ]),
                              const SizedBox(height: 4),
                              Row(children: [
                                const Icon(Icons.location_on, size: 14),
                                const SizedBox(width: 4),
                                Expanded(child: Text(item.location ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis)),
                              ]),
                            ],
                          ),
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}

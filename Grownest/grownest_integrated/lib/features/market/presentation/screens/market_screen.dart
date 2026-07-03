import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/market_notifier.dart';
import '../../domain/entities/market_entity.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import 'add_sale_screen.dart';
import 'ad_details_screen.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isGrid = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(marketNotifierProvider.notifier).init();
    });
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ─── Filter by search text only ──────────────────────────
  // Visibility (farmer vs buyer) is handled in the datasource/notifier
  // ✅ typed MarketEntity filter
  List<MarketEntity> _filterAds(List<MarketEntity> ads) {
    final text = _searchController.text.toLowerCase();
    if (text.isEmpty) return ads;
    return ads.where((ad) =>
        ad.title.toLowerCase().contains(text) ||
        (ad.location ?? '').toLowerCase().contains(text)).toList();
  }

  // ─── Delete confirmation dialog ───────────────────────────
  Future<void> _confirmDelete(MarketEntity item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Supprimer l\'annonce'),
        content: Text('Voulez-vous supprimer « ${item.title} » ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await ref.read(marketNotifierProvider.notifier).removeSale(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final marketState = ref.watch(marketNotifierProvider);
    final currentUser = ref.watch(authNotifierProvider).user;
    final screenWidth = MediaQuery.of(context).size.width;
    final isFarmer    = currentUser?.isFarmer == true;
    final userId      = currentUser?.id?.toString();

    final adsFiltered = _filterAds(marketState.ads);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFF2F5F7),
      body: SafeArea(
        child: Column(
          children: [

            // ─── Header ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
              child: Row(
                children: [
                  if (Navigator.canPop(context))
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 38,
                        width: 38,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .05),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, size: 16),
                      ),
                    ),

                  const Expanded(
                    child: Text(
                      'Marketplace',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  if (Navigator.canPop(context)) const SizedBox(width: 46),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ─── Search + Grid toggle + Add button ────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [

                  // Grid/List toggle
                  GestureDetector(
                    onTap: () => setState(() => _isGrid = !_isGrid),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: _isGrid
                            ? Colors.green.withValues(alpha: .12)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .05),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isGrid
                            ? Icons.view_list_rounded
                            : Icons.grid_view_rounded,
                        color: _isGrid ? Colors.green : Colors.black54,
                        size: 22,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Search
                  Expanded(
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .04),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Search...',
                          hintStyle: TextStyle(color: Colors.black38),
                          border: InputBorder.none,
                          icon: Icon(Icons.search,
                              color: Colors.black45, size: 20),
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),

                  // Add Ad — farmers only
                  if (isFarmer) ...[
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AddSaleScreen()),
                        );
                        // ✅ لا init() — addSale optimistic يحدّث state فوراً
                      },
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00E676), Color(0xFF00C853)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withValues(alpha: .35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 18),
                            SizedBox(width: 5),
                            Text(
                              'Add Ad',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ─── Content ──────────────────────────────────────
            Expanded(
              child: marketState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : adsFiltered.isEmpty
                      ? const Center(
                          child: Text(
                            'Aucune annonce',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : _isGrid
                          ? _buildGrid(adsFiltered, currentUser, userId, isFarmer, screenWidth)
                          : _buildList(adsFiltered, currentUser, userId, isFarmer, screenWidth),
            ),
          ],
        ),
      ),
    );
  }

  // ─── LIST VIEW ────────────────────────────────────────────
  Widget _buildList(
    List<MarketEntity> ads,
    dynamic currentUser,
    String? userId,
    bool isFarmer,
    double screenWidth,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 100),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: ads.length,
      itemBuilder: (context, index) {
        final item = ads[index];
        final isOwner = isFarmer && item.ownerId == userId;

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AdDetailsScreen(ad: item)),
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .06),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                Hero(
                  tag: item.imagePath ?? 'ad_$index',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(20)),
                    child: _buildImage(item, screenWidth * 0.3, 120),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                            ),
                            // Buyer: favorite icon
                            if (currentUser?.isBuyer == true)
                              GestureDetector(
                                onTap: () => ref
                                    .read(marketNotifierProvider.notifier)
                                    .toggleFavorite(item.id),
                                child: Icon(
                                  item.isFav
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: Colors.red,
                                  size: 22,
                                ),
                              ),
                            // Farmer: edit + delete own ads
                            if (isOwner) ...[
                              GestureDetector(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AddSaleScreen(existingAd: item),
                                    ),
                                  );
                                  // ✅ updateSale optimistic — لا reload
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(Icons.edit_outlined,
                                      color: Colors.blue, size: 20),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _confirmDelete(item),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(Icons.delete_outline,
                                      color: Colors.red, size: 20),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.price} DA/kg',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(children: [
                          const Icon(Icons.inventory_2,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('${item.quantity}',
                              style: const TextStyle(fontSize: 13)),
                        ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.location_on,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.location ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.grey),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── GRID VIEW ────────────────────────────────────────────
  Widget _buildGrid(
    List<MarketEntity> ads,
    dynamic currentUser,
    String? userId,
    bool isFarmer,
    double screenWidth,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: ads.length,
      itemBuilder: (context, index) {
        final item = ads[index];
        final isOwner = isFarmer && item.ownerId == userId;

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AdDetailsScreen(ad: item)),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .06),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image + action overlays
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(18)),
                  child: Stack(
                    children: [
                      _buildImage(item, double.infinity, 110),
                      // Buyer: favorite
                      if (currentUser?.isBuyer == true)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: GestureDetector(
                            onTap: () => ref
                                .read(marketNotifierProvider.notifier)
                                .toggleFavorite(item.id),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .85),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item.isFav
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      // Farmer: edit + delete own ads
                      if (isOwner)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AddSaleScreen(existingAd: item),
                                    ),
                                  );
                                  // ✅ updateSale optimistic — لا reload
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .90),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.edit_outlined,
                                      color: Colors.blue, size: 14),
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => _confirmDelete(item),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .90),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.delete_outline,
                                      color: Colors.red, size: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.price} DA/kg',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(children: [
                          const Icon(Icons.inventory_2,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${item.quantity}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 3),
                        Row(children: [
                          const Icon(Icons.location_on,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              item.location ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImage(MarketEntity item, double width, double height) {
    final path = item.imagePath;
    if (path != null && path.toString().isNotEmpty && File(path).existsSync()) {
      return Image.file(
        File(path),
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    }
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Center(
        child: Icon(Icons.image, color: Colors.grey, size: 36),
      ),
    );
  }
}

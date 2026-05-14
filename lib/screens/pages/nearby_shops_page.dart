import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/theme_provider.dart';

// ── Mock shop data ────────────────────────────────────────────────────────────
// In a real app these would come from a backend / Places API.
// Offsets are in degrees (~111 km per degree lat, ~111*cos(lat) per degree lng).
class _ShopTemplate {
  final String name;
  final String address;
  final double latOffset;
  final double lngOffset;
  final double rating;
  final String hours;
  final List<String> services;

  const _ShopTemplate({
    required this.name,
    required this.address,
    required this.latOffset,
    required this.lngOffset,
    required this.rating,
    required this.hours,
    required this.services,
  });
}

const _kShopTemplates = [
  _ShopTemplate(
    name: 'QuickFix Vulcanizing',
    address: 'Near Main Road',
    latOffset: 0.003,
    lngOffset: 0.002,
    rating: 4.5,
    hours: '7:00 AM – 8:00 PM',
    services: ['Flat Tire Repair', 'Tire Rotation', 'Balancing'],
  ),
  _ShopTemplate(
    name: 'RoadReady Tire Shop',
    address: 'Along Highway',
    latOffset: -0.004,
    lngOffset: 0.005,
    rating: 4.2,
    hours: '6:00 AM – 9:00 PM',
    services: ['Vulcanizing', 'Tire Replacement', 'Wheel Alignment'],
  ),
  _ShopTemplate(
    name: 'FastPatch Vulcanizing',
    address: 'Corner Street',
    latOffset: 0.006,
    lngOffset: -0.003,
    rating: 4.7,
    hours: '24 Hours',
    services: ['Emergency Repair', 'Flat Fix', 'Air Refill'],
  ),
  _ShopTemplate(
    name: 'TirePro Services',
    address: 'Near Market Area',
    latOffset: -0.002,
    lngOffset: -0.006,
    rating: 4.0,
    hours: '8:00 AM – 6:00 PM',
    services: ['Tire Repair', 'Patching', 'Sealant Application'],
  ),
  _ShopTemplate(
    name: 'AllDay Vulcanizing Hub',
    address: 'Beside Gas Station',
    latOffset: 0.008,
    lngOffset: 0.007,
    rating: 4.3,
    hours: '5:00 AM – 10:00 PM',
    services: ['Vulcanizing', 'Tire Sales', 'Nitrogen Fill'],
  ),
  _ShopTemplate(
    name: 'SpeedPatch Tire Center',
    address: 'Near Intersection',
    latOffset: -0.007,
    lngOffset: 0.009,
    rating: 3.9,
    hours: '7:00 AM – 7:00 PM',
    services: ['Flat Repair', 'Tire Swap', 'Rim Check'],
  ),
];

// ── Shop model ────────────────────────────────────────────────────────────────
class NearbyShop {
  final String name;
  final String address;
  final double lat;
  final double lng;
  final double rating;
  final String hours;
  final List<String> services;
  final double distanceKm;

  const NearbyShop({
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.hours,
    required this.services,
    required this.distanceKm,
  });
}

// ── Distance helper ───────────────────────────────────────────────────────────
double _haversine(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0; // Earth radius km
  final dLat = _deg2rad(lat2 - lat1);
  final dLon = _deg2rad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) *
          sin(dLon / 2) * sin(dLon / 2);
  return r * 2 * atan2(sqrt(a), sqrt(1 - a));
}

double _deg2rad(double deg) => deg * pi / 180;

// ── Page ──────────────────────────────────────────────────────────────────────
class NearbyShopsPage extends StatefulWidget {
  const NearbyShopsPage({super.key});

  @override
  State<NearbyShopsPage> createState() => _NearbyShopsPageState();
}

class _NearbyShopsPageState extends State<NearbyShopsPage> {
  Position? _position;
  List<NearbyShop> _shops = [];
  String? _error;
  bool _loading = false;
  String _sortBy = 'distance'; // 'distance' | 'rating'

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _error = 'Location services are disabled. Please enable GPS.';
          _loading = false;
        });
        return;
      }

      // Check / request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _error = 'Location permission denied. Please allow location access.';
            _loading = false;
          });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _error =
              'Location permission permanently denied. Enable it in app settings.';
          _loading = false;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Build nearby shops from templates using user's real coordinates
      final shops = _kShopTemplates.map((t) {
        final shopLat = pos.latitude + t.latOffset;
        final shopLng = pos.longitude + t.lngOffset;
        return NearbyShop(
          name: t.name,
          address: t.address,
          lat: shopLat,
          lng: shopLng,
          rating: t.rating,
          hours: t.hours,
          services: t.services,
          distanceKm: _haversine(pos.latitude, pos.longitude, shopLat, shopLng),
        );
      }).toList();

      shops.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

      setState(() {
        _position = pos;
        _shops = shops;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Could not get location: $e';
        _loading = false;
      });
    }
  }

  List<NearbyShop> get _sortedShops {
    final list = List<NearbyShop>.from(_shops);
    if (_sortBy == 'rating') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  Future<void> _openInMaps(NearbyShop shop) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/search/vulcanizing+shop/@${shop.lat},${shop.lng},15z');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _searchNearbyOnMaps() async {
    if (_position == null) return;
    final uri = Uri.parse(
        'https://www.google.com/maps/search/vulcanizing+shop/@${_position!.latitude},${_position!.longitude},14z');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<ThemeProvider>().theme;

    return Container(
      color: t.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: t.accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.accent.withOpacity(0.3)),
                      ),
                      child: Icon(Icons.location_on_rounded,
                          color: t.accent, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Nearby Vulcanizing Shops',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: t.text)),
                          const SizedBox(height: 2),
                          Text('Find vulcanizing shops near your current location',
                              style: TextStyle(
                                  fontSize: 12, color: t.textMuted)),
                        ],
                      ),
                    ),
                    // Refresh button
                    _HoverButton(
                      t: t,
                      icon: Icons.refresh_rounded,
                      label: 'Refresh',
                      onTap: _fetchLocation,
                    ),
                    const SizedBox(width: 8),
                    // Open in Google Maps
                    if (_position != null)
                      _HoverButton(
                        t: t,
                        icon: Icons.map_rounded,
                        label: 'Open Maps',
                        accent: true,
                        onTap: _searchNearbyOnMaps,
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Location status bar
                _LocationBar(position: _position, t: t, loading: _loading),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // ── Content ──────────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? _buildLoading(t)
                : _error != null
                    ? _buildError(t)
                    : _buildShopList(t),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading(dynamic t) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              color: t.accent as Color,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text('Getting your location...',
              style: TextStyle(color: t.textMuted as Color, fontSize: 14)),
          const SizedBox(height: 6),
          Text('Please allow location access if prompted',
              style: TextStyle(color: (t.textMuted as Color).withOpacity(0.6), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildError(dynamic t) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: t.card as Color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: (t.accentRed as Color).withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_off_rounded,
                color: t.accentRed as Color, size: 48),
            const SizedBox(height: 16),
            Text('Location Unavailable',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: t.text as Color)),
            const SizedBox(height: 8),
            Text(_error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: t.textMuted as Color)),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _fetchLocation,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: (t.accent as Color).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: (t.accent as Color).withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded,
                        color: t.accent as Color, size: 16),
                    const SizedBox(width: 8),
                    Text('Try Again',
                        style: TextStyle(
                            color: t.accent as Color,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopList(dynamic t) {
    return Column(
      children: [
        // Sort bar
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 12),
          child: Row(
            children: [
              Text('${_shops.length} shops found',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: t.textMuted as Color)),
              const Spacer(),
              Text('Sort by:',
                  style: TextStyle(
                      fontSize: 12, color: t.textMuted as Color)),
              const SizedBox(width: 8),
              _SortChip(
                label: 'Distance',
                active: _sortBy == 'distance',
                t: t,
                onTap: () => setState(() => _sortBy = 'distance'),
              ),
              const SizedBox(width: 6),
              _SortChip(
                label: 'Rating',
                active: _sortBy == 'rating',
                t: t,
                onTap: () => setState(() => _sortBy = 'rating'),
              ),
            ],
          ),
        ),

        // Shop cards
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
            itemCount: _sortedShops.length,
            itemBuilder: (context, i) =>
                _ShopCard(shop: _sortedShops[i], t: t, onOpen: _openInMaps),
          ),
        ),
      ],
    );
  }
}

// ── Location status bar ───────────────────────────────────────────────────────
class _LocationBar extends StatelessWidget {
  final Position? position;
  final dynamic t;
  final bool loading;

  const _LocationBar(
      {required this.position, required this.t, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: (t.card as Color),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.cardBorder as Color),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: loading
                  ? (t.accent as Color).withOpacity(0.5)
                  : position != null
                      ? const Color(0xFF4ADE80)
                      : t.accentRed as Color,
              shape: BoxShape.circle,
              boxShadow: [
                if (!loading && position != null)
                  BoxShadow(
                      color: const Color(0xFF4ADE80).withOpacity(0.6),
                      blurRadius: 6),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: loading
                ? Text('Acquiring GPS signal...',
                    style: TextStyle(
                        fontSize: 12, color: t.textMuted as Color))
                : position != null
                    ? Text(
                        'Your location: ${position!.latitude.toStringAsFixed(5)}, '
                        '${position!.longitude.toStringAsFixed(5)}  •  '
                        'Accuracy: ±${position!.accuracy.toStringAsFixed(0)} m',
                        style: TextStyle(
                            fontSize: 12, color: t.textMuted as Color))
                    : Text('Location not available',
                        style: TextStyle(
                            fontSize: 12, color: t.accentRed as Color)),
          ),
          if (position != null)
            Icon(Icons.gps_fixed_rounded,
                size: 14, color: const Color(0xFF4ADE80)),
        ],
      ),
    );
  }
}

// ── Shop card ─────────────────────────────────────────────────────────────────
class _ShopCard extends StatefulWidget {
  final NearbyShop shop;
  final dynamic t;
  final void Function(NearbyShop) onOpen;

  const _ShopCard(
      {required this.shop, required this.t, required this.onOpen});

  @override
  State<_ShopCard> createState() => _ShopCardState();
}

class _ShopCardState extends State<_ShopCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final shop = widget.shop;
    final distText = shop.distanceKm < 1
        ? '${(shop.distanceKm * 1000).toStringAsFixed(0)} m away'
        : '${shop.distanceKm.toStringAsFixed(1)} km away';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _hovered
              ? (t.card as Color).withOpacity(0.95)
              : t.card as Color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered
                ? (t.accent as Color).withOpacity(0.4)
                : t.cardBorder as Color,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                      color: (t.accent as Color).withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4))
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (t.accent as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: (t.accent as Color).withOpacity(0.25)),
                  ),
                  child: Icon(Icons.tire_repair_rounded,
                      color: t.accent as Color, size: 22),
                ),
                const SizedBox(width: 14),

                // Name + address
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(shop.name,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: t.text as Color)),
                      const SizedBox(height: 3),
                      Row(children: [
                        Icon(Icons.place_rounded,
                            size: 12,
                            color: (t.textMuted as Color).withOpacity(0.7)),
                        const SizedBox(width: 3),
                        Text(shop.address,
                            style: TextStyle(
                                fontSize: 11,
                                color: t.textMuted as Color)),
                      ]),
                    ],
                  ),
                ),

                // Distance badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: (t.accent as Color).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: (t.accent as Color).withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.near_me_rounded,
                          size: 11, color: t.accent as Color),
                      const SizedBox(width: 4),
                      Text(distText,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: t.accent as Color)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Rating + hours row
            Row(children: [
              // Stars
              Row(
                children: List.generate(5, (i) {
                  final full = i < shop.rating.floor();
                  final half = !full && i < shop.rating;
                  return Icon(
                    full
                        ? Icons.star_rounded
                        : half
                            ? Icons.star_half_rounded
                            : Icons.star_outline_rounded,
                    size: 14,
                    color: const Color(0xFFFBBF24),
                  );
                }),
              ),
              const SizedBox(width: 5),
              Text(shop.rating.toStringAsFixed(1),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.text as Color)),
              const SizedBox(width: 16),
              Icon(Icons.access_time_rounded,
                  size: 12,
                  color: (t.textMuted as Color).withOpacity(0.7)),
              const SizedBox(width: 4),
              Text(shop.hours,
                  style: TextStyle(
                      fontSize: 11, color: t.textMuted as Color)),
            ]),
            const SizedBox(height: 10),

            // Services chips
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: shop.services
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (t.sidebar as Color),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: t.cardBorder as Color),
                        ),
                        child: Text(s,
                            style: TextStyle(
                                fontSize: 10,
                                color: t.textMuted as Color)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 14),

            // Directions button
            GestureDetector(
              onTap: () => widget.onOpen(shop),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: (t.accent as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: (t.accent as Color).withOpacity(0.35)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.directions_rounded,
                        size: 15, color: t.accent as Color),
                    const SizedBox(width: 7),
                    Text('Get Directions',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: t.accent as Color)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sort chip ─────────────────────────────────────────────────────────────────
class _SortChip extends StatelessWidget {
  final String label;
  final bool active;
  final dynamic t;
  final VoidCallback onTap;

  const _SortChip(
      {required this.label,
      required this.active,
      required this.t,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? (t.accent as Color).withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active
                ? (t.accent as Color).withOpacity(0.5)
                : t.cardBorder as Color,
          ),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight:
                    active ? FontWeight.w700 : FontWeight.w400,
                color: active
                    ? t.accent as Color
                    : t.textMuted as Color)),
      ),
    );
  }
}

// ── Hover button ──────────────────────────────────────────────────────────────
class _HoverButton extends StatefulWidget {
  final dynamic t;
  final IconData icon;
  final String label;
  final bool accent;
  final VoidCallback onTap;

  const _HoverButton({
    required this.t,
    required this.icon,
    required this.label,
    this.accent = false,
    required this.onTap,
  });

  @override
  State<_HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<_HoverButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final color =
        widget.accent ? t.accent as Color : t.textMuted as Color;
    final hoverColor = widget.accent
        ? (t.accent as Color).withOpacity(0.2)
        : (t.cardBorder as Color).withOpacity(0.5);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered ? hoverColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? color.withOpacity(0.5)
                  : t.cardBorder as Color,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(widget.label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

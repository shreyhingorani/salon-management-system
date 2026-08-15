import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:saloon_app/widgets/app_background.dart';

class FindUsHere extends StatefulWidget {
  const FindUsHere({super.key});

  @override
  State<FindUsHere> createState() => _FindUsHereState();
}

class _FindUsHereState extends State<FindUsHere> {
  static const Color _backgroundColor = Color(0xFFFAE7F8);
  static const Color _cardColor = Color(0xFFF3E0E8);
  static const Color _borderColor = Color.fromARGB(255, 240, 196, 202);
  static const Color _textColor = Color.fromARGB(255, 119, 83, 92);

  static const Map<String, int> _dayNameToIndex = {
    'mon': 0,
    'monday': 0,
    'tue': 1,
    'tues': 1,
    'tuesday': 1,
    'wed': 2,
    'weds': 2,
    'wednesday': 2,
    'thu': 3,
    'thur': 3,
    'thurs': 3,
    'thursday': 3,
    'fri': 4,
    'friday': 4,
    'sat': 5,
    'saturday': 5,
    'sun': 6,
    'sunday': 6,
  };

  late final Future<DocumentSnapshot<Map<String, dynamic>>> _configFuture;

  @override
  void initState() {
    super.initState();

    _configFuture = FirebaseFirestore.instance
        .collection('admin')
        .doc('settings')
        .get();
  }

  String? _cleanString(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }

  double? _cleanDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  Set<int> _parseWorkingDays(dynamic value) {
    final Set<int> result = {};
    if (value == null) return result;

    final items = value is List ? value : [value];

    for (final item in items) {
      if (item is int) {
        if (item >= 1 && item <= 7) {
          // Firestore stores Monday-Sunday as 1-7.
          // Find Us Here uses 0-6 for the display list.
          result.add(item - 1);
        }
      } else if (item is num) {
        final parsed = item.toInt();
        if (parsed >= 1 && parsed <= 7) {
          result.add(parsed - 1);
        }
      } else if (item is String) {
        final normalized = item.trim().toLowerCase();

        if (_dayNameToIndex.containsKey(normalized)) {
          result.add(_dayNameToIndex[normalized]!);
        } else {
          final parsed = int.tryParse(normalized);
          if (parsed != null && parsed >= 1 && parsed <= 7) {
            result.add(parsed - 1);
          }
        }
      }
    }

    return result;
  }

  Future<void> _showThemedMessage(BuildContext context, String message) async {
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        backgroundColor: _backgroundColor,
        alignment: Alignment.bottomCenter,
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'RocknRollOne',
            fontSize: 15.sp,
            color: _textColor,
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context, Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        await _showThemedMessage(
          context,
          AppLocalizations.of(context)!.findUsUnableToOpenLink,
        );
      }
    } catch (_) {
      await _showThemedMessage(
        context,
        AppLocalizations.of(context)!.findUsUnableToOpenLink,
      );
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Overpass',
          fontSize: 20.sp,
          fontWeight: FontWeight.w700,
          color: _textColor,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool primary = true,
  }) {
    return Material(
      color: primary ? _cardColor : Colors.transparent,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: primary ? _cardColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: _borderColor, width: 0.7.w),
          ),
          child: Row(
            children: [
              Icon(icon, color: _textColor, size: 26.sp),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 18.sp,
                    color: _textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 18.sp, color: _textColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: _cardColor,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: _borderColor, width: 0.7.w),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4D9E2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: _textColor, size: 24.sp),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Overpass',
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                        color: _textColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Raleway',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: _textColor.withOpacity(0.75),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: _textColor, size: 18.sp),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressRow(String address) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.location_on_outlined, color: _textColor, size: 20.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              address,
              style: TextStyle(
                fontFamily: 'Raleway',
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: _textColor.withOpacity(0.85),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoursPill(String? openingTime, String? closingTime) {
    final String label = (openingTime != null && closingTime != null)
        ? '$openingTime  �  $closingTime'
        : (openingTime ?? closingTime ?? '');

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: _borderColor, width: 0.7.w),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Raleway',
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
          color: _textColor,
        ),
      ),
    );
  }

  Widget _buildDayChip(String label, bool isActive) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isActive ? _backgroundColor : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isActive ? _borderColor : _borderColor.withOpacity(0.4),
          width: 0.7.w,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Raleway',
          fontSize: 13.sp,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: isActive ? _textColor : _textColor.withOpacity(0.35),
        ),
      ),
    );
  }

  Widget _buildBusinessHoursSection({
    required String? openingTime,
    required String? closingTime,
    required Set<int> workingDays,
  }) {
    final l10n = AppLocalizations.of(context)!;

    final dayLabels = [
      l10n.weekdayMonShort,
      l10n.weekdayTueShort,
      l10n.weekdayWedShort,
      l10n.weekdayThuShort,
      l10n.weekdayFriShort,
      l10n.weekdaySatShort,
      l10n.weekdaySunShort,
    ];
    final bool hasHours = openingTime != null || closingTime != null;
    final bool hasDays = workingDays.isNotEmpty;

    return Material(
      color: _cardColor,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: _borderColor, width: 0.7.w),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time_filled, color: _textColor, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  AppLocalizations.of(context)!.findUsBusinessHours,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: _textColor,
                  ),
                ),
              ],
            ),
            if (hasHours) ...[
              SizedBox(height: 12.h),
              _buildHoursPill(openingTime, closingTime),
            ],
            if (hasDays) ...[
              SizedBox(height: 14.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: List.generate(
                  7,
                  (i) => _buildDayChip(dayLabels[i], workingDays.contains(i)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMapPreview(double? lat, double? lng) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        width: double.infinity,
        height: 245.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: _borderColor, width: 0.8.w),
          color: _cardColor,
        ),
        child: (lat != null && lng != null)
            ? FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(lat, lng),
                  initialZoom: 15,
                  interactionOptions: const InteractionOptions(
                    flags:
                        InteractiveFlag.drag |
                        InteractiveFlag.pinchZoom |
                        InteractiveFlag.doubleTapZoom,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.saloonapp.app',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(lat, lng),
                        width: 44.w,
                        height: 44.w,
                        child: Icon(
                          Icons.location_on,
                          color: _textColor,
                          size: 40.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : _mapFallback(
                'Location not set yet',
                'The salon location will appear here once configured.',
              ),
      ),
    );
  }

  Widget _mapFallback(String title, String subtitle) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF5E5EF), Color(0xFFF3E0E8)],
              ),
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on, size: 54.sp, color: _textColor),
                SizedBox(height: 12.h),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: _textColor,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Raleway',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: _textColor.withOpacity(0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyContactsNotice() {
    return Material(
      color: _cardColor,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 22.h),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: _borderColor, width: 0.7.w),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: _textColor, size: 24.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.findUsContactNotConfigured,
                style: TextStyle(
                  fontFamily: 'Raleway',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: _textColor.withOpacity(0.85),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _directionsUnavailableNotice() {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: _borderColor, width: 0.7.w),
        ),
        child: Row(
          children: [
            Icon(Icons.map_outlined, color: _textColor, size: 24.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                AppLocalizations.of(context)!.findUsDirectionsPlaceholder,
                style: TextStyle(
                  fontFamily: 'Raleway',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: _textColor.withOpacity(0.8),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript')
        : TextStyle(fontFamily: 'DancingScript');
    final rockFont = isMacedonian
        ? TextStyle(fontFamily: 'Comfortaa')
        : TextStyle(fontFamily: 'RocknRollOne');
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        flexibleSpace: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide()),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF7E6EE), Color(0xFFEFD6E0)],
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover,
                  opacity: 0.17,
                  image: AssetImage('assets/floral.png'),
                  repeat: ImageRepeat.repeat,
                  colorFilter: ColorFilter.mode(
                    Color.fromARGB(255, 178, 131, 155),
                    BlendMode.srcATop,
                  ),
                ),
              ),
            ),
          ],
        ),
        backgroundColor: _backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: _textColor),
        title: Text(
          AppLocalizations.of(context)!.findUsTitle,
          style: dancingFont.copyWith(
            fontSize: 35.sp,
            fontWeight: isMacedonian ? FontWeight.w500 : FontWeight.bold,
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        centerTitle: true,
      ),
      body: AppBackground(
        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: _configFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: CircularProgressIndicator(color: _textColor),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Text(
                    AppLocalizations.of(context)!.findUsLoadError,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: _textColor,
                    ),
                  ),
                ),
              );
            }

            final data = snapshot.data?.data() ?? <String, dynamic>{};

            final latitude = _cleanDouble(data['locationLat']);
            final longitude = _cleanDouble(data['locationLng']);
            final phone = _cleanString(data['phoneNumber']);
            final whatsapp = _cleanString(data['whatsappNumber']);
            final instagram = _cleanString(data['instagramHandle']);
            final openingTime = _cleanString(data['initialTime']);
            final closingTime = _cleanString(data['finalTime']);
            final workingDays = _parseWorkingDays(data['workingDays']);

            final address = _cleanString(data['address']);
            final facebookUrl = _cleanString(data['facebookUrl']);
            final facebookName = _cleanString(data['facebookName']);

            final hasCoordinates = latitude != null && longitude != null;
            final hasBusinessHours =
                openingTime != null ||
                closingTime != null ||
                workingDays.isNotEmpty;

            final contactCards = <Widget>[];

            if (phone != null) {
              contactCards.add(
                _buildContactCard(
                  context: context,
                  icon: Icons.phone,
                  title: AppLocalizations.of(context)!.findUsPhone,
                  subtitle: phone,
                  onTap: () async {
                    await _launchUrl(context, Uri(scheme: 'tel', path: phone));
                  },
                ),
              );
            }

            if (whatsapp != null) {
              contactCards.add(
                _buildContactCard(
                  context: context,
                  icon: Icons.chat,
                  title: AppLocalizations.of(context)!.findUsWhatsapp,
                  subtitle: whatsapp,
                  onTap: () async {
                    final digitsOnly = whatsapp.replaceAll(
                      RegExp(r'[^0-9]'),
                      '',
                    );
                    await _launchUrl(
                      context,
                      Uri.parse('https://wa.me/$digitsOnly'),
                    );
                  },
                ),
              );
            }

            if (instagram != null) {
              final handle = instagram.replaceAll('@', '');
              contactCards.add(
                _buildContactCard(
                  context: context,
                  icon: Icons.camera_alt,
                  title: AppLocalizations.of(context)!.findUsInstagram,
                  subtitle: '@$handle',
                  onTap: () async {
                    await _launchUrl(
                      context,
                      Uri.parse('https://instagram.com/$handle'),
                    );
                  },
                ),
              );
            }

            if (facebookUrl != null) {
              contactCards.add(
                _buildContactCard(
                  context: context,
                  icon: Icons.thumb_up,
                  title: AppLocalizations.of(context)!.findUsFacebook,
                  subtitle:
                      facebookName ??
                      AppLocalizations.of(context)!.findUsVisitFacebookPage,
                  onTap: () async {
                    await _launchUrl(context, Uri.parse(facebookUrl));
                  },
                ),
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (address != null) ...[
                    _buildAddressRow(address),
                    SizedBox(height: 16.h),
                  ],
                  if (hasBusinessHours) ...[
                    _buildBusinessHoursSection(
                      openingTime: openingTime,
                      closingTime: closingTime,
                      workingDays: workingDays,
                    ),
                    SizedBox(height: 20.h),
                  ],
                  _buildSectionTitle(AppLocalizations.of(context)!.findUsMap),
                  _buildMapPreview(latitude, longitude),
                  SizedBox(height: 18.h),
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.findUsDirections,
                  ),
                  if (hasCoordinates)
                    _buildActionButton(
                      context: context,
                      label: AppLocalizations.of(
                        context,
                      )!.findUsOpenInGoogleMaps,
                      icon: Icons.map,
                      onTap: () async {
                        final mapsUrl =
                            'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
                        await _launchUrl(context, Uri.parse(mapsUrl));
                      },
                    )
                  else
                    _directionsUnavailableNotice(),
                  if (address != null) ...[
                    SizedBox(height: 12.h),
                    _buildActionButton(
                      context: context,
                      label: AppLocalizations.of(context)!.findUsCopyAddress,
                      icon: Icons.location_city,
                      primary: false,
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: address));
                        await _showThemedMessage(
                          context,
                          AppLocalizations.of(context)!.findUsAddressCopied,
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 22.h),
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.findUsContact,
                  ),
                  if (contactCards.isNotEmpty)
                    Column(
                      children: [
                        for (var i = 0; i < contactCards.length; i++) ...[
                          contactCards[i],
                          if (i != contactCards.length - 1)
                            SizedBox(height: 14.h),
                        ],
                      ],
                    )
                  else
                    _emptyContactsNotice(),
                  SizedBox(height: 28.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

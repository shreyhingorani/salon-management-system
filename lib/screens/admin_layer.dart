import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Shared theme constants — matches the rest of the app
const Color _primaryText = Color.fromARGB(255, 119, 83, 92);
const Color _dialogBg = Color(0xFFF3E0E8);
const Color _tileBg = Color(0xFFEFD6E0);
const Color _inputFill = Color(0xFFFAE7F8);
const Color _cardBorder = Color(0xFFF0C4CA);
const Color _selectedBg = Color(0xFFF3E0E8);
const Color _accentRose = Color.fromARGB(255, 178, 131, 155);
const String _imgbbApiKey = '92642d4916a19a131a3716d180ab0be9';

class AdminLayer extends StatefulWidget {
  const AdminLayer({super.key});

  @override
  State<AdminLayer> createState() => _AdminLayerState();
}

class _AdminLayerState extends State<AdminLayer> {
  bool get _isMacedonian =>
      Localizations.localeOf(context).languageCode == 'mk';

  TextStyle get _rockFont => _isMacedonian
      ? TextStyle(fontFamily: 'Comfortaa', fontWeight: FontWeight.bold)
      : TextStyle(fontFamily: 'RocknRollOne');

  TextStyle get _dancingFont => _isMacedonian
      ? TextStyle(fontFamily: 'MarckScript')
      : TextStyle(fontFamily: 'DancingScript');

  Future<void> _pickGalleryImage(int index) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked == null) return;

    try {
      final bytes = await picked.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http.post(
        Uri.parse('https://api.imgbb.com/1/upload?key=$_imgbbApiKey'),
        body: {'image': base64Image},
      );

      if (response.statusCode != 200) {
        throw Exception('Upload failed with status ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final url = decoded['data']?['url'] as String?;

      if (url == null) {
        throw Exception('No URL returned from image host');
      }

      final snap = await _adminRef.get();
      final data = snap.data() as Map<String, dynamic>? ?? {};
      final List gallery = List.from(data['galleryImages'] ?? ['', '', '']);
      while (gallery.length < 3) {
        gallery.add('');
      }
      gallery[index] = url;

      await _adminRef.update({'galleryImages': gallery});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  Widget _buildGallerySlot(String imageUrl, int index) {
    final hasImage = imageUrl.isNotEmpty;
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.sp),
        child: GestureDetector(
          onTap: () => _pickGalleryImage(index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              height: 90.h,
              decoration: BoxDecoration(
                color: _tileBg,
                border: Border.all(color: _cardBorder, width: 1.2.w),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: hasImage
                  ? Image.network(imageUrl, fit: BoxFit.cover)
                  : Icon(
                      Icons.add_a_photo_outlined,
                      color: _accentRose,
                      size: 22.sp,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  DocumentReference get _adminRef =>
      FirebaseFirestore.instance.collection('admin').doc('settings');

  Future<void> _setPopularAtIndex(
    int index,
    String itemPath,
    int? optionIndex,
  ) async {
    final snap = await _adminRef.get();
    final data = snap.data() as Map<String, dynamic>;

    final List popular = List.from(data['popularServices'] ?? []);

    while (popular.length < 2) {
      popular.add({});
    }

    popular[index] = {'itemPath': itemPath, 'optionIndex': optionIndex};

    await _adminRef.update({'popularServices': popular});
  }

  Future<void> selectWorkingDays(List<int> currentWorkingDays) async {
    final l10n = AppLocalizations.of(context)!;

    final days = [
      l10n.weekdayMonday,
      l10n.weekdayTuesday,
      l10n.weekdayWednesday,
      l10n.weekdayThursday,
      l10n.weekdayFriday,
      l10n.weekdaySaturday,
      l10n.weekdaySunday,
    ];

    List<int> selectedDays = List.from(currentWorkingDays);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          AppLocalizations.of(context)!.adminSelectWorkingDays,
          style: _rockFont.copyWith(fontSize: 20.sp, color: _primaryText),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StatefulBuilder(
            builder: (context, setDialogState) => ListView.builder(
              shrinkWrap: true,
              itemCount: days.length,
              itemBuilder: (context, index) {
                final dayValue = index + 1;
                return CheckboxListTile(
                  activeColor: _accentRose,
                  title: Text(
                    days[index],
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: _primaryText,
                    ),
                  ),
                  value: selectedDays.contains(dayValue),
                  onChanged: (checked) {
                    setDialogState(() {
                      if (checked ?? false) {
                        selectedDays.add(dayValue);
                        selectedDays.sort();
                      } else {
                        selectedDays.remove(dayValue);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.commonCancel,
              style: TextStyle(
                fontFamily: 'Overpass',
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: _primaryText,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _adminRef.update({'workingDays': selectedDays});
              Navigator.pop(context);
            },
            child: Text(
              AppLocalizations.of(context)!.commonSave,
              style: TextStyle(
                fontFamily: 'Overpass',
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: _primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> selectPopularService(int slotIndex) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              color: _dialogBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            child: Column(
              children: [
                SizedBox(height: 12.h),
                Container(
                  width: 64.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: _accentRose,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('services')
                        .snapshots(),
                    builder: (context, serviceSnap) {
                      if (!serviceSnap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return ListView(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        children: serviceSnap.data!.docs.map((serviceDoc) {
                          return ExpansionTile(
                            title: Text(
                              serviceDoc['name'],
                              style: TextStyle(
                                fontFamily: 'Overpass',
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                                color: _primaryText,
                              ),
                            ),
                            children: [
                              StreamBuilder<QuerySnapshot>(
                                stream: serviceDoc.reference
                                    .collection('items')
                                    .snapshots(),
                                builder: (context, itemSnap) {
                                  if (!itemSnap.hasData) {
                                    return const CircularProgressIndicator();
                                  }

                                  return Column(
                                    children: itemSnap.data!.docs.map((
                                      itemDoc,
                                    ) {
                                      final item =
                                          itemDoc.data()
                                              as Map<String, dynamic>;
                                      final options = item['options'];

                                      if (options == null) {
                                        return ListTile(
                                          title: Text(
                                            item['name'],
                                            style: TextStyle(
                                              fontFamily: 'Overpass',
                                              fontSize: 15.sp,
                                              fontWeight: FontWeight.w600,
                                              color: _primaryText,
                                            ),
                                          ),
                                          onTap: () async {
                                            await _setPopularAtIndex(
                                              slotIndex,
                                              itemDoc.reference.path,
                                              null,
                                            );
                                            Navigator.pop(context);
                                          },
                                        );
                                      }

                                      return ExpansionTile(
                                        title: Text(
                                          item['name'],
                                          style: TextStyle(
                                            fontFamily: 'Overpass',
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w600,
                                            color: _primaryText,
                                          ),
                                        ),
                                        children: List.generate(
                                          options.length,
                                          (i) {
                                            return ListTile(
                                              title: Text(
                                                options[i]['key'],
                                                style: TextStyle(
                                                  fontFamily: 'Overpass',
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: _primaryText,
                                                ),
                                              ),
                                              onTap: () async {
                                                await _setPopularAtIndex(
                                                  slotIndex,
                                                  itemDoc.reference.path,
                                                  i,
                                                );
                                                Navigator.pop(context);
                                              },
                                            );
                                          },
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                            ],
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String> popularLabel(Map<String, dynamic>? entry) async {
    if (entry == null || entry.isEmpty)
      return AppLocalizations.of(context)!.adminSelectService;

    final doc = await FirebaseFirestore.instance.doc(entry['itemPath']).get();

    final item = doc.data() as Map<String, dynamic>;
    final optionIndex = entry['optionIndex'];

    if (optionIndex == null) return item['name'];

    return '${item['name']} • ${item['options'][optionIndex]['key']}';
  }

  String formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String formatDay(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day/$month/$year';
  }

  Future<String> locationLabel(double? lat, double? lng) async {
    if (lat == null || lng == null)
      return AppLocalizations.of(context)!.adminTapToSetLocation;
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = [
          p.street,
          p.subLocality,
          p.locality,
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
        if (parts.isNotEmpty) return parts.join(', ');
      }
    } catch (_) {}
    return AppLocalizations.of(context)!.adminLocationSelected;
  }

  Future<void> _pickSalonLocation(double? lat, double? lng) async {
    final initial = (lat != null && lng != null) ? LatLng(lat, lng) : null;

    final result = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => _LocationPickerPage(initialPosition: initial),
      ),
    );

    if (result != null) {
      final placemarks = await placemarkFromCoordinates(
        result.latitude,
        result.longitude,
      );

      final p = placemarks.first;

      final address = [
        p.street,
        p.subLocality,
        p.locality,
      ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

      await _adminRef.update({
        'locationLat': result.latitude,
        'locationLng': result.longitude,
        'address': address,
      });
    }
  }

  Future<void> _editContactField({
    required String field,
    required String label,
    required String? currentValue,
    TextInputType keyboardType = TextInputType.text,
    String? prefixText,
  }) async {
    final controller = TextEditingController(text: currentValue);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          label,
          style: _rockFont.copyWith(fontSize: 20.sp, color: _primaryText),
        ),
        content: TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(fontFamily: 'Overpass', color: _primaryText),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.adminEnterFieldHint(label),
            prefixText: prefixText,
            prefixStyle: TextStyle(
              fontFamily: 'Overpass',
              color: _primaryText,
              fontWeight: FontWeight.w600,
            ),
            filled: true,
            fillColor: _inputFill,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.commonCancel,
              style: TextStyle(fontFamily: 'Overpass', color: _primaryText),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(
              AppLocalizations.of(context)!.commonSave,
              style: TextStyle(
                fontFamily: 'Overpass',
                fontWeight: FontWeight.bold,
                color: _primaryText,
              ),
            ),
          ),
        ],
      ),
    );

    if (result != null) {
      await _adminRef.update({field: result});
    }
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: _rockFont.copyWith(fontSize: 17.sp, color: _primaryText),
    );
  }

  Widget _fadeDivider() {
    return Container(
      height: 1.4.h,
      margin: EdgeInsets.only(top: 4.h, bottom: 10.h),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_accentRose, Colors.transparent],
        ),
      ),
    );
  }

  Widget _selectedBox({
    required Widget child,
    VoidCallback? onTap,
    EdgeInsetsGeometry? padding,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: double.infinity,
          padding:
              padding ?? EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: _selectedBg,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: _cardBorder, width: 1.2.w),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _contactRow({
    required Widget icon,
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    final hasValue = value != null && value.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: _selectedBox(
        onTap: onTap,
        child: Row(
          children: [
            icon,
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      fontSize: 12.sp,
                      color: _primaryText.withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    hasValue
                        ? value
                        : AppLocalizations.of(context)!.adminNotAddedYet,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: _primaryText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: _primaryText.withOpacity(0.6),
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminData = _adminRef.snapshots();
    final isMacedonian = _isMacedonian;
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: _primaryText),
        flexibleSpace: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF0C4CA), width: 1.0),
                ),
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
                  colorFilter: ColorFilter.mode(_accentRose, BlendMode.srcATop),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          AppLocalizations.of(context)!.adminTitle,
          style: _dancingFont.copyWith(
            fontSize: 35.sp,
            fontWeight: isMacedonian ? FontWeight.w500 : FontWeight.bold,
            color: _primaryText,
          ),
        ),
      ),
      body: AppBackground(
        child: StreamBuilder(
          stream: adminData,
          builder: (context, adminSnapshot) {
            if (!adminSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final adminDoc = adminSnapshot.data!;
            final Map<String, dynamic>? admin =
                adminDoc.data() as Map<String, dynamic>?;
            if (admin == null) {
              return Center(
                child: Text(
                  AppLocalizations.of(context)!.adminConfigNotFound,
                  textAlign: TextAlign.center,
                  style: _rockFont.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: _primaryText,
                  ),
                ),
              );
            }

            final String open =
                admin['initialTime'] as String? ??
                AppLocalizations.of(context)!.adminNoOpeningTimeSet;
            final String close =
                admin['finalTime'] as String? ??
                AppLocalizations.of(context)!.adminNoClosingTimeSet;
            final int bookingWindowDays = admin['maxInFutureDays'] is int
                ? admin['maxInFutureDays'] as int
                : 0;
            final String adsLabel = bookingWindowDays > 0
                ? AppLocalizations.of(
                    context,
                  )!.adminBookingWindowDaysLabel(bookingWindowDays)
                : AppLocalizations.of(context)!.adminSetAdvanceBookingWindow;

            final List<String> offDays = List<String>.from(
              admin['offDays'] ?? [],
            );
            final List<int> workingDays = List<int>.from(
              admin['workingDays'] ?? [],
            );
            final List popular = List.from(admin['popularServices'] ?? []);
            final double? locationLat = (admin['locationLat'] as num?)
                ?.toDouble();
            final double? locationLng = (admin['locationLng'] as num?)
                ?.toDouble();
            final String? address = admin['address'] as String?;
            final String? phoneNumber = admin['phoneNumber'] as String?;
            final String? whatsappNumber = admin['whatsappNumber'] as String?;
            final String? instagramHandle = admin['instagramHandle'] as String?;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 14.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Business hours
                  _sectionTitle(
                    AppLocalizations.of(context)!.adminBusinessHours,
                  ),
                  _fadeDivider(),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.adminOpening,
                              style: TextStyle(
                                fontFamily: 'Overpass',
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: _primaryText.withOpacity(0.7),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            _selectedBox(
                              onTap: () async {
                                final pickedTime = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                  builder: (context, child) {
                                    return MediaQuery(
                                      data: MediaQuery.of(
                                        context,
                                      ).copyWith(alwaysUse24HourFormat: true),
                                      child: child!,
                                    );
                                  },
                                  initialEntryMode: kIsWeb
                                      ? TimePickerEntryMode.inputOnly
                                      : TimePickerEntryMode.dial,
                                );

                                if (pickedTime != null) {
                                  await _adminRef.update({
                                    'initialTime': formatTime(pickedTime),
                                  });
                                }
                              },
                              child: Text(
                                open.toString(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Raleway',
                                  fontSize: 26.sp,
                                  color: _primaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.adminClosing,
                              style: TextStyle(
                                fontFamily: 'Overpass',
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: _primaryText.withOpacity(0.7),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            _selectedBox(
                              onTap: () async {
                                final pickedTime = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                  builder: (context, child) {
                                    return MediaQuery(
                                      data: MediaQuery.of(
                                        context,
                                      ).copyWith(alwaysUse24HourFormat: true),
                                      child: child!,
                                    );
                                  },
                                  initialEntryMode: kIsWeb
                                      ? TimePickerEntryMode.inputOnly
                                      : TimePickerEntryMode.dial,
                                );

                                if (pickedTime != null) {
                                  await _adminRef.update({
                                    'finalTime': formatTime(pickedTime),
                                  });
                                }
                              },
                              child: Text(
                                close.toString(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Raleway',
                                  fontSize: 26.sp,
                                  color: _primaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.sp),

                  // Advance booking window
                  _sectionTitle(
                    AppLocalizations.of(context)!.adminHowFarAheadCanBook,
                  ),
                  _fadeDivider(),
                  _selectedBox(
                    onTap: () async {
                      final controller = TextEditingController();

                      final result = await showDialog<String>(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            backgroundColor: _dialogBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.sp),
                            ),
                            title: Text(
                              AppLocalizations.of(
                                context,
                              )!.adminAdvanceBookingWindowDays,
                              style: _rockFont.copyWith(color: _primaryText),
                            ),
                            content: TextField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                fontFamily: 'Overpass',
                                color: _primaryText,
                              ),
                              decoration: InputDecoration(
                                hintText: AppLocalizations.of(
                                  context,
                                )!.adminEnterNumberOfDays,
                                filled: true,
                                fillColor: _inputFill,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  AppLocalizations.of(context)!.commonCancel,
                                  style: TextStyle(
                                    fontFamily: 'Overpass',
                                    color: _primaryText,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context, controller.text);
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.commonSave,
                                  style: TextStyle(
                                    fontFamily: 'Overpass',
                                    fontWeight: FontWeight.bold,
                                    color: _primaryText,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );

                      if (result != null && result.isNotEmpty) {
                        await _adminRef.update({
                          'maxInFutureDays': int.parse(result),
                        });
                      }
                    },
                    child: Text(
                      adsLabel,
                      style: TextStyle(
                        fontFamily: 'Raleway',
                        fontWeight: FontWeight.w600,
                        color: _primaryText,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 18.sp),

                  // Off days
                  _sectionTitle(AppLocalizations.of(context)!.adminOffDays),
                  _fadeDivider(),
                  _selectedBox(
                    onTap: () async {
                      final selectedDate = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(
                          Duration(days: bookingWindowDays),
                        ),
                      );
                      if (selectedDate != null) {
                        final formattedDate = formatDay(selectedDate);
                        if (offDays.contains(formattedDate)) {
                          showDialog(
                            context: context,
                            builder: (_) {
                              return AlertDialog(
                                backgroundColor: _dialogBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20.sp),
                                ),
                                title: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.adminDateAlreadyAddedTitle,
                                  style: _rockFont.copyWith(
                                    fontSize: 20.sp,
                                    color: _primaryText,
                                  ),
                                ),
                                content: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.adminDateAlreadyAddedMessage,
                                  style: TextStyle(
                                    fontFamily: 'Overpass',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15.sp,
                                    color: _primaryText,
                                  ),
                                ),
                              );
                            },
                          );
                        } else {
                          final updatedOffDays = List<String>.from(offDays)
                            ..add(formattedDate);

                          await _adminRef.update({'offDays': updatedOffDays});
                        }
                      }
                    },
                    child: offDays.isEmpty
                        ? Text(
                            AppLocalizations.of(context)!.adminNoOffDaysAdded,
                            style: TextStyle(
                              fontFamily: 'Overpass',
                              fontWeight: FontWeight.w600,
                              color: _primaryText,
                              fontSize: 15.sp,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: offDays.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: 6.sp),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.event_busy,
                                          size: 16.sp,
                                          color: _accentRose,
                                        ),
                                        SizedBox(width: 8.w),
                                        Expanded(
                                          child: Text(
                                            offDays[index],
                                            style: TextStyle(
                                              fontFamily: 'Raleway',
                                              fontSize: 15.sp,
                                              color: _primaryText,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () async {
                                            final updatedOffDays =
                                                List<String>.from(offDays)
                                                  ..removeAt(index);

                                            await _adminRef.update({
                                              'offDays': updatedOffDays,
                                            });
                                          },
                                          child: Icon(
                                            Icons.highlight_remove,
                                            size: 20.sp,
                                            color: _primaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              Text(
                                AppLocalizations.of(context)!.adminTapToAddMore,
                                style: TextStyle(
                                  fontFamily: 'Overpass',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.sp,
                                  color: _primaryText.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                  ),
                  SizedBox(height: 18.sp),

                  // Working days
                  _sectionTitle(AppLocalizations.of(context)!.adminWorkingDays),
                  _fadeDivider(),
                  _selectedBox(
                    onTap: () => selectWorkingDays(workingDays),
                    child: workingDays.isEmpty
                        ? Text(
                            AppLocalizations.of(context)!.adminNoWorkingDaysSet,
                            style: TextStyle(
                              fontFamily: 'Overpass',
                              fontWeight: FontWeight.w600,
                              color: _primaryText,
                              fontSize: 15.sp,
                            ),
                          )
                        : Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: workingDays.map((d) {
                              final l10n = AppLocalizations.of(context)!;

                              final dayNames = [
                                l10n.weekdayMonShort,
                                l10n.weekdayTueShort,
                                l10n.weekdayWedShort,
                                l10n.weekdayThuShort,
                                l10n.weekdayFriShort,
                                l10n.weekdaySatShort,
                                l10n.weekdaySunShort,
                              ];

                              return Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: _tileBg,
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Text(
                                  dayNames[d - 1],
                                  style: TextStyle(
                                    fontFamily: 'Overpass',
                                    fontWeight: FontWeight.w600,
                                    color: _primaryText,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                  SizedBox(height: 18.sp),

                  // Popular services
                  _sectionTitle(
                    AppLocalizations.of(context)!.mainPopularServices,
                  ),
                  _fadeDivider(),
                  Row(
                    children: List.generate(2, (i) {
                      final entry = i < popular.length ? popular[i] : null;

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5.sp),
                          child: FutureBuilder<String>(
                            future: popularLabel(entry),
                            builder: (context, snap) {
                              return _selectedBox(
                                onTap: () => selectPopularService(i),
                                child: Text(
                                  snap.data ??
                                      AppLocalizations.of(
                                        context,
                                      )!.adminSelectService,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Overpass',
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                    color: _primaryText,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 18.sp),

                  // Salon location
                  _sectionTitle(
                    AppLocalizations.of(context)!.adminSalonLocation,
                  ),
                  _fadeDivider(),
                  FutureBuilder<String>(
                    future: locationLabel(locationLat, locationLng),
                    builder: (context, snap) {
                      return _selectedBox(
                        onTap: () =>
                            _pickSalonLocation(locationLat, locationLng),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: _accentRose,
                              size: 22.sp,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                snap.data ?? 'Tap to set location',
                                style: TextStyle(
                                  fontFamily: 'Overpass',
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryText,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: _primaryText.withOpacity(0.6),
                              size: 20.sp,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 18.sp),

                  // Contact info
                  _sectionTitle(
                    AppLocalizations.of(context)!.adminContactAndSocial,
                  ),
                  _fadeDivider(),
                  _contactRow(
                    icon: const Icon(Icons.phone, color: _accentRose),

                    label: AppLocalizations.of(context)!.adminPhoneNumber,
                    value: phoneNumber,
                    onTap: () => _editContactField(
                      field: 'phoneNumber',
                      label: AppLocalizations.of(context)!.adminPhoneNumber,
                      currentValue: phoneNumber,
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  _contactRow(
                    icon: FaIcon(
                      FontAwesomeIcons.whatsapp,
                      color: _accentRose,
                      size: 22,
                    ),
                    label: AppLocalizations.of(context)!.adminWhatsappNumber,
                    value: whatsappNumber,
                    onTap: () => _editContactField(
                      field: 'whatsappNumber',
                      label: AppLocalizations.of(context)!.adminWhatsappNumber,
                      currentValue: whatsappNumber,
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  _contactRow(
                    icon: FaIcon(
                      FontAwesomeIcons.instagram,
                      color: _accentRose,
                      size: 22,
                    ),
                    label: AppLocalizations.of(context)!.adminInstagram,
                    value: instagramHandle,
                    onTap: () => _editContactField(
                      field: 'instagramHandle',
                      label: AppLocalizations.of(
                        context,
                      )!.adminInstagramUsername,
                      currentValue: instagramHandle,
                      prefixText: '@',
                    ),
                  ),
                  SizedBox(height: 18.sp),

                  // Salon gallery
                  _sectionTitle(
                    AppLocalizations.of(context)!.adminSalonGallery,
                  ),
                  _fadeDivider(),
                  Text(
                    AppLocalizations.of(context)!.adminGalleryInstructions,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      fontSize: 12.sp,
                      color: _primaryText.withOpacity(0.7),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: List.generate(3, (i) {
                      final gallery = List<String>.from(
                        (admin['galleryImages'] as List?)?.map(
                              (e) => e.toString(),
                            ) ??
                            ['', '', ''],
                      );
                      while (gallery.length < 3) {
                        gallery.add('');
                      }
                      return _buildGallerySlot(gallery[i], i);
                    }),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LocationPickerPage extends StatefulWidget {
  final LatLng? initialPosition;
  const _LocationPickerPage({this.initialPosition});

  @override
  State<_LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<_LocationPickerPage> {
  // Fallback coordinates — same default used before (New Delhi).
  static const LatLng _fallbackPosition = LatLng(28.6139, 77.2090);

  late LatLng _picked;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();

    if (widget.initialPosition != null) {
      // A salon location already exists in Firestore — center on it.
      _picked = widget.initialPosition!;
    } else {
      // No saved location yet — start at the fallback, then try to
      // resolve and move to the owner's current GPS location.
      _picked = _fallbackPosition;
      _resolveCurrentLocation();
    }
  }

  Future<void> _resolveCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (!mounted) return;

      final current = LatLng(position.latitude, position.longitude);
      setState(() => _picked = current);
      _mapController.move(current, 15);
    } catch (_) {
      // Any failure (permission error, timeout, etc.) — silently keep
      // the existing fallback coordinates already present in the file.
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript')
        : TextStyle(fontFamily: 'DancingScript');
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _dialogBg,
        iconTheme: const IconThemeData(color: _primaryText),
        title: Text(
          AppLocalizations.of(context)!.adminSelectSalonLocation,
          style: dancingFont.copyWith(
            fontSize: 28.sp,
            fontWeight: isMacedonian ? FontWeight.w500 : FontWeight.bold,
            color: _primaryText,
          ),
        ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _picked,
              initialZoom: 15,
              onTap: (tapPosition, point) {
                setState(() => _picked = point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.saloon_app.saloon_app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _picked,
                    width: 44.w,
                    height: 44.w,
                    child: Icon(
                      Icons.location_on,
                      color: _accentRose,
                      size: 44.w,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 16.w,
            right: 16.w,
            bottom: 24.h,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _dialogBg,
                      side: const BorderSide(color: _cardBorder),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      AppLocalizations.of(context)!.commonCancel,
                      style: TextStyle(
                        fontFamily: 'Overpass',
                        fontWeight: FontWeight.bold,
                        color: _primaryText,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentRose,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context, _picked),
                    child: Text(
                      AppLocalizations.of(context)!.commonSave,
                      style: TextStyle(
                        fontFamily: 'Overpass',
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

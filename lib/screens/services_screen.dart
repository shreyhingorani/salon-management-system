import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/screens/log_screen.dart';
import 'package:saloon_app/widgets/app_background.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  void _showGuestSignInDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          AppLocalizations.of(context)!.guestSignInTitle,
          style: const TextStyle(
            fontFamily: 'Overpass',
            color: Color(0xFF77535C),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.guestSignInMessage,
          style: const TextStyle(
            fontFamily: 'Overpass',
            color: Color(0xFF77535C),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LogScreen(
                    onAuthenticated: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context)!.guestBannerSignIn,
              style: const TextStyle(
                fontFamily: 'Overpass',
                color: Color(0xFF77535C),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.commonCancel,
              style: const TextStyle(
                fontFamily: 'Overpass',
                color: Color(0xFF77535C),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadAdminStatus();
  }

  Future<bool> hasActiveBooking(String uid) async {
    final snap = await FirebaseFirestore.instance
        .collection('appointments')
        .where('userId', isEqualTo: uid)
        .where('status', whereIn: ['pending', 'approved', 'rescheduling'])
        .limit(1)
        .get();

    return snap.docs.isNotEmpty;
  }

  void showBookingExists(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        alignment: Alignment.center,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          AppLocalizations.of(context)!.servicesAlreadyActiveBookingTitle,
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.servicesAlreadyActiveBookingMessage,
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.commonOk,
              style: TextStyle(
                fontFamily: 'Overpass',
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool? _isAdmin;
  Future<void> loadAdminStatus() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _isAdmin = false;
      });

      return;
    }
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;

    setState(() {
      _isAdmin = (doc.data()?['isAdmin'] as bool?) ?? false;
    });
  }

  Future<void> _showCategoryDialog({
    required BuildContext context,
    required DocumentReference categoryRef,
    String? existingName,
  }) async {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final controller = TextEditingController(text: existingName);
    final title = existingName == null
        ? AppLocalizations.of(context)!.servicesAddCategory
        : AppLocalizations.of(context)!.servicesRenameCategory;

    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'RocknRollOne',
            letterSpacing: isMacedonian ? -5 : 0,
            wordSpacing: isMacedonian ? 5 : 0,

            fontSize: 22.sp,
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.servicesCategoryNameHint,
            filled: true,
            fillColor: const Color(0xFFFAE7F8),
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
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(
              AppLocalizations.of(context)!.commonSave,
              style: TextStyle(
                fontFamily: 'Overpass',
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
            ),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      if (existingName == null) {
        await categoryRef.set({'name': result});
      } else {
        await categoryRef.update({'name': result});
      }
    }
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    DocumentReference categoryRef,
    String categoryName,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          AppLocalizations.of(context)!.servicesDeleteCategoryTitle,
          style: TextStyle(
            fontFamily: 'RocknRollOne',
            fontSize: 22.sp,
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        content: Text(
          AppLocalizations.of(
            context,
          )!.servicesDeleteCategoryMessage(categoryName),
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppLocalizations.of(context)!.commonCancel,
              style: TextStyle(
                fontFamily: 'Overpass',
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.commonDelete,
              style: TextStyle(
                fontFamily: 'Overpass',
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final items = await categoryRef.collection('items').get();
      for (final item in items.docs) {
        await item.reference.delete();
      }
      await categoryRef.delete();
    }
  }

  Future<void> _showCategoryActions(
    BuildContext context,
    DocumentReference categoryRef,
    String categoryName,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3E0E8),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 64.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 178, 131, 155),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  categoryName,
                  style: TextStyle(
                    fontFamily: 'RocknRollOne',
                    fontSize: 24.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  AppLocalizations.of(context)!.servicesCategoryActions,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 16.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                ),
                SizedBox(height: 18.h),
                _buildAdminActionTile(
                  context,
                  label: AppLocalizations.of(context)!.servicesAddService,
                  onTap: () async {
                    Navigator.pop(context);
                    await _showServiceDialog(
                      context: context,
                      categoryRef: categoryRef,
                    );
                  },
                ),
                _buildAdminActionTile(
                  context,
                  label: AppLocalizations.of(context)!.servicesRenameCategory,
                  onTap: () async {
                    Navigator.pop(context);
                    await _showCategoryDialog(
                      context: context,
                      categoryRef: categoryRef,
                      existingName: categoryName,
                    );
                  },
                ),
                _buildAdminActionTile(
                  context,
                  label: AppLocalizations.of(
                    context,
                  )!.servicesDeleteCategoryTitle,
                  onTap: () async {
                    Navigator.pop(context);
                    await _confirmDeleteCategory(
                      context,
                      categoryRef,
                      categoryName,
                    );
                  },
                ),
                SizedBox(height: 12.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showServiceActions(
    BuildContext context,
    DocumentReference categoryRef,
    DocumentReference itemRef,
    Map<String, dynamic> itemData,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3E0E8),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            ),
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 64.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 178, 131, 155),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  itemData['name'],
                  style: TextStyle(
                    fontFamily: 'RocknRollOne',
                    fontSize: 24.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  AppLocalizations.of(context)!.servicesServiceActions,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 16.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                  ),
                ),
                SizedBox(height: 18.h),
                _buildAdminActionTile(
                  context,
                  label: AppLocalizations.of(context)!.servicesEditService,
                  onTap: () async {
                    Navigator.pop(context);
                    await _showServiceDialog(
                      context: context,
                      categoryRef: categoryRef,
                      serviceItemRef: itemRef,
                      itemData: itemData,
                    );
                  },
                ),
                _buildAdminActionTile(
                  context,
                  label: AppLocalizations.of(context)!.servicesDeleteService,
                  onTap: () async {
                    Navigator.pop(context);
                    await _confirmDeleteService(
                      context,
                      itemRef,
                      itemData['name'],
                    );
                  },
                ),
                SizedBox(height: 12.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdminActionTile(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: const Color(0xFFEFD6E0),
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Overpass',
                    fontSize: 18.sp,
                    color: const Color.fromARGB(255, 119, 83, 92),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: const Color.fromARGB(255, 119, 83, 92),
                  size: 28.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showServiceDialog({
    required BuildContext context,
    required DocumentReference categoryRef,
    DocumentReference? serviceItemRef,
    Map<String, dynamic>? itemData,
  }) async {
    final nameController = TextEditingController(
      text: itemData?['name']?.toString(),
    );
    final priceController = TextEditingController(
      text: itemData?['price']?.toString() ?? '',
    );
    final List<Map<String, dynamic>> options = [];
    if (itemData?['options'] != null) {
      options.addAll(
        List<Map<String, dynamic>>.from(
          (itemData!['options'] as List<dynamic>).map((option) {
            return {
              'key': option['key']?.toString() ?? '',
              'price': option['price']?.toString() ?? '',
            };
          }),
        ),
      );
    }

    await showDialog<void>(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFF3E0E8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.sp),
              ),
              title: Text(
                serviceItemRef == null
                    ? AppLocalizations.of(context)!.servicesAddService
                    : AppLocalizations.of(context)!.servicesEditService,
                style: TextStyle(
                  fontFamily: 'RocknRollOne',
                  fontSize: 22.sp,
                  color: const Color.fromARGB(255, 119, 83, 92),
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(
                          context,
                        )!.servicesServiceNameHint,
                        filled: true,
                        fillColor: const Color(0xFFFAE7F8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(
                          context,
                        )!.servicesPriceOptionalHint,
                        filled: true,
                        fillColor: const Color(0xFFFAE7F8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.servicesOptions,
                          style: TextStyle(
                            fontFamily: 'RocknRollOne',
                            fontSize: 18.sp,
                            color: const Color.fromARGB(255, 119, 83, 92),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              options.add({'key': '', 'price': ''});
                            });
                          },
                          child: Text(
                            AppLocalizations.of(context)!.servicesAddOption,
                            style: TextStyle(
                              fontFamily: 'Overpass',
                              color: const Color.fromARGB(255, 119, 83, 92),
                            ),
                          ),
                        ),
                      ],
                    ),
                    ...options.map((option) {
                      final index = options.indexOf(option);
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                onChanged: (value) {
                                  option['key'] = value;
                                },
                                controller: TextEditingController(
                                  text: option['key'],
                                ),
                                decoration: InputDecoration(
                                  hintText: AppLocalizations.of(
                                    context,
                                  )!.servicesOptionNameHint,
                                  filled: true,
                                  fillColor: const Color(0xFFFAE7F8),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            SizedBox(
                              width: 90.w,
                              child: TextField(
                                onChanged: (value) {
                                  option['price'] = value;
                                },
                                controller: TextEditingController(
                                  text: option['price'],
                                ),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  hintText: AppLocalizations.of(
                                    context,
                                  )!.servicesPriceHint,
                                  filled: true,
                                  fillColor: const Color(0xFFFAE7F8),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() => options.removeAt(index));
                              },
                              icon: Icon(
                                Icons.delete,
                                color: const Color.fromARGB(255, 119, 83, 92),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppLocalizations.of(context)!.commonCancel,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      color: const Color.fromARGB(255, 119, 83, 92),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final priceText = priceController.text.trim();
                    if (name.isEmpty) {
                      return;
                    }

                    final payload = <String, dynamic>{'name': name};
                    if (priceText.isNotEmpty) {
                      payload['price'] = double.tryParse(priceText) ?? 0;
                    }
                    final optionPayload = options
                        .where(
                          (option) =>
                              option['key']?.toString().isNotEmpty == true,
                        )
                        .map(
                          (option) => {
                            'key': option['key'],
                            'price':
                                double.tryParse(
                                  option['price']?.toString() ?? '0',
                                ) ??
                                0,
                          },
                        )
                        .toList();
                    if (optionPayload.isNotEmpty) {
                      payload['options'] = optionPayload;
                    }

                    if (!payload.containsKey('price') &&
                        !payload.containsKey('options')) {
                      payload.remove('price');
                      payload.remove('options');
                    }

                    if (serviceItemRef == null) {
                      await categoryRef.collection('items').add(payload);
                    } else {
                      await serviceItemRef.update(payload);
                    }
                    Navigator.pop(context);
                  },
                  child: Text(
                    AppLocalizations.of(context)!.commonSave,
                    style: TextStyle(
                      fontFamily: 'Overpass',
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 119, 83, 92),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteService(
    BuildContext context,
    DocumentReference itemRef,
    String itemName,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        title: Text(
          AppLocalizations.of(context)!.servicesDeleteService,
          style: TextStyle(
            fontFamily: 'RocknRollOne',
            fontSize: 22.sp,
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.servicesDeleteServiceConfirm(itemName),
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppLocalizations.of(context)!.commonCancel,
              style: TextStyle(
                fontFamily: 'Overpass',
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.servicesDeleteService,
              style: TextStyle(
                fontFamily: 'Overpass',
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await itemRef.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript')
        : TextStyle(fontFamily: 'DancingScript');
    final user = FirebaseAuth.instance.currentUser;
    final String? uid = user?.uid;
    final bool isGuest = user == null;
    final firestore = FirebaseFirestore.instance;
    if (_isAdmin == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      floatingActionButton: _isAdmin!
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFF3E0E8),
              onPressed: () async {
                final newCategoryRef = FirebaseFirestore.instance
                    .collection('services')
                    .doc();
                await _showCategoryDialog(
                  context: context,
                  categoryRef: newCategoryRef,
                );
              },
              child: const Icon(
                Icons.add,
                color: Color.fromARGB(255, 119, 83, 92),
              ),
            )
          : null,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Color.fromARGB(255, 119, 83, 92)),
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
                  colorFilter: ColorFilter.mode(
                    Color.fromARGB(255, 178, 131, 155),
                    BlendMode.srcATop,
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          _isAdmin!
              ? AppLocalizations.of(context)!.servicesManageServices
              : AppLocalizations.of(context)!.servicesOurServices,
          style: dancingFont.copyWith(
            fontSize: 35.sp,
            fontWeight: isMacedonian ? FontWeight.w500 : FontWeight.bold,
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        actions: [
          if (!_isAdmin!)
            IconButton(
              icon: Icon(
                Icons.shopping_cart,
                size: 35.sp,
                color: const Color.fromARGB(255, 119, 83, 92),
              ),
              onPressed: () {
                Navigator.of(context).pushNamed('/cart');
              },
            ),
        ],
      ),
      body: AppBackground(
        child: StreamBuilder<Map<String, dynamic>>(
          stream: uid == null
              ? Stream.value(<String, dynamic>{})
              : firestore
                    .collection('users')
                    .doc(uid)
                    .snapshots()
                    .map(
                      (doc) =>
                          doc.data() as Map<String, dynamic>? ??
                          <String, dynamic>{},
                    ),
          builder: (context, userSnapshot) {
            final userData = userSnapshot.data ?? <String, dynamic>{};

            final Map<String, dynamic> cartMap =
                (userData['cartMap'] as Map<String, dynamic>? ?? {});

            return StreamBuilder<List<QueryDocumentSnapshot>>(
              stream: uid == null
                  ? Stream.value(<QueryDocumentSnapshot>[])
                  : firestore
                        .collection('appointments')
                        .where('userId', isEqualTo: uid)
                        .where(
                          'status',
                          whereIn: ['pending', 'approved', 'rescheduling'],
                        )
                        .snapshots()
                        .map((snapshot) => snapshot.docs),
              builder: (context, bookingSnapshot) {
                final hasBooking = bookingSnapshot.data?.isNotEmpty ?? false;

                return StreamBuilder<QuerySnapshot>(
                  stream: firestore.collection('services').snapshots(),
                  builder: (context, serviceSnapshot) {
                    if (!serviceSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final serviceDocs = serviceSnapshot.data!.docs;

                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      child: Column(
                        children: List.generate(serviceDocs.length, (
                          serviceIndex,
                        ) {
                          final service = serviceDocs[serviceIndex];
                          final serviceName = service['name'];

                          return Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 12.sp,
                                  horizontal: 6.sp,
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12.r),
                                    onTap: _isAdmin!
                                        ? () => _showCategoryActions(
                                            context,
                                            service.reference,
                                            serviceName,
                                          )
                                        : null,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 10.sp,
                                        horizontal: 4.sp,
                                      ),
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(
                                              right: 10.sp,
                                            ),
                                            child: Text(
                                              serviceName,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                fontSize: 20.sp,
                                                color: const Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              height: 1.h,
                                              decoration: const BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.centerLeft,
                                                  end: Alignment.centerRight,
                                                  colors: [
                                                    Color.fromARGB(
                                                      245,
                                                      178,
                                                      131,
                                                      155,
                                                    ),
                                                    Colors.transparent,
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              StreamBuilder<QuerySnapshot>(
                                stream: service.reference
                                    .collection('items')
                                    .snapshots(),
                                builder: (context, itemSnapshot) {
                                  if (!itemSnapshot.hasData) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }

                                  final itemsDocs = itemSnapshot.data!.docs;

                                  return Column(
                                    children: List.generate(itemsDocs.length, (
                                      index,
                                    ) {
                                      final itemDoc = itemsDocs[index];
                                      final itemData =
                                          itemDoc.data()
                                              as Map<String, dynamic>;
                                      final price = itemData['price'];
                                      final itemPath = itemDoc.reference.path;
                                      final itemId = itemDoc.id;
                                      final bool isSelected = cartMap
                                          .containsKey('$itemId::selected');

                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 4.h,
                                          horizontal: 6.w,
                                        ),
                                        child: Material(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                            side: BorderSide(
                                              color: const Color.fromARGB(
                                                255,
                                                240,
                                                196,
                                                202,
                                              ),
                                              width: 0.6.w,
                                            ),
                                          ),
                                          color: const Color(0xFFF3E0E8),
                                          child: ListTile(
                                            onTap: _isAdmin!
                                                ? () => _showServiceActions(
                                                    context,
                                                    service.reference,
                                                    itemDoc.reference,
                                                    itemData,
                                                  )
                                                : isGuest
                                                ? () => _showGuestSignInDialog(
                                                    context,
                                                  )
                                                : hasBooking
                                                ? () =>
                                                      showBookingExists(context)
                                                : isSelected
                                                ? () async {
                                                    showDialog(
                                                      context: context,
                                                      builder: (_) => AlertDialog(
                                                        backgroundColor:
                                                            const Color(
                                                              0xFFFAE7F8,
                                                            ),
                                                        alignment: Alignment
                                                            .bottomCenter,
                                                        content: Text(
                                                          AppLocalizations.of(
                                                            context,
                                                          )!.servicesAlreadyInCart,
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'RocknRollOne',
                                                            color:
                                                                const Color.fromARGB(
                                                                  255,
                                                                  119,
                                                                  83,
                                                                  92,
                                                                ),
                                                            fontSize: 20.sp,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                : () async {
                                                    if (price != null) {
                                                      await firestore
                                                          .collection('users')
                                                          .doc(uid)
                                                          .update({
                                                            'cartMap.$itemId::selected':
                                                                {
                                                                  'itemPath':
                                                                      itemPath,
                                                                  'optionIndex':
                                                                      null,
                                                                },
                                                          });

                                                      if (!mounted) return;

                                                      showDialog(
                                                        context: context,
                                                        builder: (_) => AlertDialog(
                                                          alignment: Alignment
                                                              .bottomCenter,
                                                          backgroundColor:
                                                              const Color(
                                                                0xFFFAE7F8,
                                                              ),
                                                          title: Text(
                                                            AppLocalizations.of(
                                                              context,
                                                            )!.servicesAddedToCart,
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'RocknRollOne',
                                                              color:
                                                                  const Color.fromARGB(
                                                                    255,
                                                                    119,
                                                                    83,
                                                                    92,
                                                                  ),
                                                              fontSize: 20.sp,
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    } else {
                                                      showDialog(
                                                        context: context,
                                                        builder: (_) {
                                                          return Dialog(
                                                            constraints:
                                                                BoxConstraints(
                                                                  minHeight:
                                                                      0.22.sh,
                                                                  maxHeight:
                                                                      0.3.sh,
                                                                ),
                                                            backgroundColor:
                                                                Colors
                                                                    .transparent,
                                                            insetPadding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      20.w,
                                                                ),
                                                            child: ClipRRect(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    22.r,
                                                                  ),
                                                              child: AppBackground(
                                                                child: Padding(
                                                                  padding:
                                                                      EdgeInsets.all(
                                                                        16.sp,
                                                                      ),
                                                                  child: Column(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      Text(
                                                                        itemData['name'],
                                                                        style: TextStyle(
                                                                          fontFamily:
                                                                              'RocknRollOne',
                                                                          fontSize:
                                                                              24.sp,
                                                                          color: const Color.fromARGB(
                                                                            255,
                                                                            119,
                                                                            83,
                                                                            92,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            10.h,
                                                                      ),
                                                                      Column(
                                                                        children: List.generate(
                                                                          itemData['options']
                                                                              .length,
                                                                          (i) {
                                                                            final bool
                                                                            locked = cartMap.containsKey(
                                                                              '$itemId::selected',
                                                                            );

                                                                            return Padding(
                                                                              padding: EdgeInsets.symmetric(
                                                                                vertical: 4.h,
                                                                              ),
                                                                              child: Material(
                                                                                shape: RoundedRectangleBorder(
                                                                                  borderRadius: BorderRadius.circular(
                                                                                    12.r,
                                                                                  ),
                                                                                  side: const BorderSide(
                                                                                    color: Color.fromARGB(
                                                                                      255,
                                                                                      240,
                                                                                      196,
                                                                                      202,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                color: const Color(
                                                                                  0xFFF3E0E8,
                                                                                ),
                                                                                child: ListTile(
                                                                                  title: Text(
                                                                                    itemData['options'][i]['key'],
                                                                                    style: TextStyle(
                                                                                      fontFamily: 'Raleway',
                                                                                      fontSize: 18.sp,
                                                                                      fontWeight: FontWeight.w500,
                                                                                      color: const Color.fromARGB(
                                                                                        255,
                                                                                        119,
                                                                                        83,
                                                                                        92,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  trailing: Text(
                                                                                    itemData['options'][i]['price'].toString(),
                                                                                    style: TextStyle(
                                                                                      fontFamily: 'Raleway',
                                                                                      fontSize: 18.sp,
                                                                                      fontWeight: FontWeight.w500,
                                                                                      color: const Color.fromARGB(
                                                                                        255,
                                                                                        119,
                                                                                        83,
                                                                                        92,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                  onTap: isGuest
                                                                                      ? () => _showGuestSignInDialog(
                                                                                          context,
                                                                                        )
                                                                                      : hasBooking
                                                                                      ? null
                                                                                      : locked
                                                                                      ? null
                                                                                      : () async {
                                                                                          await firestore
                                                                                              .collection(
                                                                                                'users',
                                                                                              )
                                                                                              .doc(
                                                                                                uid,
                                                                                              )
                                                                                              .update(
                                                                                                {
                                                                                                  'cartMap.$itemId::selected': {
                                                                                                    'itemPath': itemPath,
                                                                                                    'optionIndex': i,
                                                                                                  },
                                                                                                },
                                                                                              );

                                                                                          if (!mounted) return;

                                                                                          Navigator.pop(
                                                                                            context,
                                                                                          );

                                                                                          if (!mounted) return;

                                                                                          showDialog(
                                                                                            context: context,
                                                                                            builder:
                                                                                                (
                                                                                                  _,
                                                                                                ) => AlertDialog(
                                                                                                  alignment: Alignment.bottomCenter,
                                                                                                  backgroundColor: const Color(
                                                                                                    0xFFFAE7F8,
                                                                                                  ),
                                                                                                  title: Text(
                                                                                                    AppLocalizations.of(
                                                                                                      context,
                                                                                                    )!.servicesAddedToCart,
                                                                                                    style: TextStyle(
                                                                                                      fontFamily: 'RocknRollOne',
                                                                                                      color: const Color.fromARGB(
                                                                                                        255,
                                                                                                        119,
                                                                                                        83,
                                                                                                        92,
                                                                                                      ),
                                                                                                      fontSize: 20.sp,
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                          );
                                                                                        },
                                                                                ),
                                                                              ),
                                                                            );
                                                                          },
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      );
                                                    }
                                                  },
                                            trailing: price != null
                                                ? Text(
                                                    price.toString(),
                                                    style: TextStyle(
                                                      fontFamily: 'Raleway',
                                                      fontSize: 18.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          const Color.fromARGB(
                                                            255,
                                                            119,
                                                            83,
                                                            92,
                                                          ),
                                                    ),
                                                  )
                                                : Icon(
                                                    Icons.arrow_forward_ios,
                                                    size: 20.sp,
                                                    color: const Color.fromARGB(
                                                      255,
                                                      119,
                                                      83,
                                                      92,
                                                    ),
                                                  ),
                                            title: Text(
                                              itemData['name'],
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                fontSize: 18.sp,
                                                color: const Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  );
                                },
                              ),
                            ],
                          );
                        }),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

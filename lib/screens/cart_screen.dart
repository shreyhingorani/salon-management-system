import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/screens/log_screen.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'package:saloon_app/screens/penalty_utils.dart';
import 'package:saloon_app/services/notify_service.dart';
import 'dart:async';

const Color _ctPrimaryText = Color.fromARGB(255, 119, 83, 92);
const Color _ctCardBorder = Color.fromARGB(255, 240, 196, 202);
const Color _ctTileBg = Color(0xFFF3E0E8);

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  TimeOfDay? selectedTime;
  DateTime? selectedDate;

  Future<bool?> _showCancellationPenaltyDialog({
    required bool willBeSuspended,
  }) {
    final String message = willBeSuspended
        ? AppLocalizations.of(context)!.cartPenaltySuspendMessage
        : AppLocalizations.of(context)!.cartPenaltyWarnMessage;

    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF3E0E8),
        alignment: Alignment.center,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.sp),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width > 600
              ? 500
              : double.infinity,
        ),
        title: Text(
          AppLocalizations.of(context)!.cartCancelAppointmentTitle,
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(
            fontFamily: 'Overpass',
            color: const Color.fromARGB(255, 119, 83, 92),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppLocalizations.of(context)!.cartKeepBooking,
              style: TextStyle(
                fontFamily: 'Overpass',
                color: const Color.fromARGB(255, 119, 83, 92),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.of(context)!.cartConfirmCancellation,
              style: TextStyle(
                fontFamily: 'Overpass',
                color: const Color.fromARGB(255, 119, 83, 92),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<DateTime> generateDates({
      required String finalT,
      required int maxInFutureDays,
      required List<int> workingDays,
      required List<String> offDays,
    }) {
      final offDaysDates = offDays.map((s) {
        final parts = s.split('/');
        return DateTime(
          int.parse(parts[2]), // year
          int.parse(parts[1]), // month
          int.parse(parts[0]), // day
        );
      }).toList();

      List<DateTime> result = [];
      final now = DateTime.now();

      final finalTime = TimeOfDay(
        hour: int.parse(finalT.split(":")[0]),
        minute: int.parse(finalT.split(":")[1]),
      );

      final todayFinal = DateTime(
        now.year,
        now.month,
        now.day,
        finalTime.hour,
        finalTime.minute,
      );

      DateTime startDay = now.isAfter(todayFinal)
          ? now.add(const Duration(days: 1))
          : now;

      int i = 0;
      while (i < maxInFutureDays) {
        final day = startDay.add(Duration(days: i));

        final dayOnly = DateTime(day.year, day.month, day.day);

        if (offDaysDates.any(
          (d) =>
              d.year == dayOnly.year &&
              d.month == dayOnly.month &&
              d.day == dayOnly.day,
        )) {
          i++;
          continue;
        }

        if (!workingDays.contains(day.weekday)) {
          i++;
          continue;
        }

        result.add(dayOnly);
        i++;
      }

      return result;
    }

    List<TimeOfDay> generateTimes(String start, String end) {
      final startParts = start.split(':');
      final endParts = end.split(':');

      int currentMinutes =
          int.parse(startParts[0]) * 60 + int.parse(startParts[1]);

      final int endMinutes =
          int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

      final List<TimeOfDay> times = [];

      while (currentMinutes <= endMinutes) {
        times.add(
          TimeOfDay(hour: currentMinutes ~/ 60, minute: currentMinutes % 60),
        );

        currentMinutes += 30;
      }

      return times;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _buildGuestCart(context);
    }

    final uid = user.uid;
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript')
        : TextStyle(fontFamily: 'DancingScript');
    final rockFont = isMacedonian
        ? TextStyle(fontFamily: 'Comfortaa', fontWeight: FontWeight.bold)
        : TextStyle(fontFamily: 'RocknRollOne');
    return Scaffold(
      backgroundColor: const Color(0xFFFAE7F8),
      appBar: AppBar(
        flexibleSpace: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                border: const Border(bottom: BorderSide()),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF7E6EE), Color(0xFFEFD6E0)],
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF0C4CA), width: 1.0),
                ),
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
        iconTheme: const IconThemeData(color: Color(0xFF77535C)),
        title: Text(
          AppLocalizations.of(context)!.cartTitle,
          style: TextStyle(
            fontFamily: 'DancingScript',
            fontSize: 35.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF77535C),
          ),
        ),
        backgroundColor: const Color(0xFFFAE7F8),
      ),
      body: AppBackground(
        child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection('appointments')
              .where('userId', isEqualTo: uid)
              .snapshots(),
          builder: (context, bookingSnap) {
            if (bookingSnap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (bookingSnap.hasError) {
              debugPrint('Cart appointment query error: ${bookingSnap.error}');

              return Center(
                child: Text(
                  'Could not load your appointment.',
                  style: GoogleFonts.overpass(color: _ctPrimaryText),
                ),
              );
            }

            final activeDocs = bookingSnap.data!.docs.where((doc) {
              final booking = doc.data() as Map<String, dynamic>;
              final status = booking['status'];

              return status == 'pending' ||
                  status == 'approved' ||
                  status == 'rescheduling';
            }).toList();

            final bool hasActiveBooking = activeDocs.isNotEmpty;

            final DocumentSnapshot? bookingDoc = hasActiveBooking
                ? activeDocs.first
                : null;
            bool needsReschedule = false;
            String? rescheduleMessage;
            if (hasActiveBooking) {
              final booking = bookingDoc!.data() as Map<String, dynamic>;
              if (booking['status'] == 'rescheduling') {
                needsReschedule = true;
              }

              rescheduleMessage = booking['rescheduleRequestMessage'];
              final Timestamp ts = booking['appointmentAt'];

              final DateTime dt = ts.toDate();

              // ⚠️ prevent infinite rebuild loop
              if (selectedDate == null && selectedTime == null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  setState(() {
                    selectedDate = DateTime(dt.year, dt.month, dt.day);
                    selectedTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
                  });
                });
              }
            }
            bool isPastActiveAppointment = false;
            if (hasActiveBooking && !needsReschedule) {
              final String bookingStatus =
                  (bookingDoc!.data() as Map<String, dynamic>)['status'];
              if (bookingStatus == 'approved') {
                final Timestamp apptTs = bookingDoc!.get('appointmentAt');
                isPastActiveAppointment = apptTs.toDate().isBefore(
                  DateTime.now(),
                );
              }
            }
            final bool showApprovedBanner =
                hasActiveBooking &&
                !needsReschedule &&
                !isPastActiveAppointment &&
                (bookingDoc!.data() as Map<String, dynamic>)['status'] ==
                    'approved';
            final String appointmentActionLabel = needsReschedule
                ? AppLocalizations.of(context)!.cartSubmitNewTime
                : hasActiveBooking
                ? AppLocalizations.of(context)!.commonCancel
                : AppLocalizations.of(context)!.cartSendRequest;

            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .snapshots(),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final data = userSnapshot.data!.data() as Map<String, dynamic>;

                final Timestamp? lastRequestTs =
                    data['lastAppointmentRequestAt'] as Timestamp?;

                final DateTime? cooldownUntil = lastRequestTs == null
                    ? null
                    : lastRequestTs.toDate().add(const Duration(minutes: 2));

                final Duration cooldownRemaining = cooldownUntil == null
                    ? Duration.zero
                    : cooldownUntil.difference(DateTime.now());

                final Map<String, dynamic> cartMap =
                    (data['cartMap'] as Map<String, dynamic>? ?? {});

                final cart = cartMap.values.toList();

                if (cart.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ㄟ(≧◇≦)ㄏ',
                          style: TextStyle(
                            color: Color.fromARGB(255, 119, 83, 92),
                            fontSize: 40.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          AppLocalizations.of(context)!.cartEmptyPlaceholder,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Overpass',
                            color: Color.fromARGB(255, 119, 83, 92),
                            fontSize: 30.sp,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 28.h),
                  child: Container(
                    margin: EdgeInsets.fromLTRB(14.w, 16.h, 14.w, 0),
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(color: _ctCardBorder.withOpacity(0.8)),
                      boxShadow: [
                        BoxShadow(
                          color: _ctPrimaryText.withOpacity(0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (needsReschedule)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              15.w,
                              15.h,
                              15.w,
                              10.h,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.sp),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3E0E8),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: const Color.fromARGB(
                                    255,
                                    240,
                                    196,
                                    202,
                                  ),
                                ),
                              ),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.schedule,
                                        color: const Color.fromARGB(
                                          255,
                                          119,
                                          83,
                                          92,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.cartReschedulingRequiredTitle,
                                        style: rockFont.copyWith(
                                          fontSize: isMacedonian
                                              ? 16.sp
                                              : 18.sp,
                                          color: const Color.fromARGB(
                                            255,
                                            119,
                                            83,
                                            92,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 10.h),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.cartMessageFromSalon,
                                    style: TextStyle(
                                      fontFamily: 'Raleway',
                                      fontSize: 15.sp,
                                      color: const Color.fromARGB(
                                        255,
                                        119,
                                        83,
                                        92,
                                      ),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    rescheduleMessage ??
                                        AppLocalizations.of(
                                          context,
                                        )!.cartSalonRequestedNewTime,
                                    style: TextStyle(
                                      fontFamily: 'Raleway',
                                      fontSize: 15.sp,
                                      color: const Color.fromARGB(
                                        255,
                                        119,
                                        83,
                                        92,
                                      ),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),

                                  SizedBox(height: 12.h),

                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.cartChooseNewDateTime,
                                    style: TextStyle(
                                      fontFamily: 'Raleway',
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color.fromARGB(
                                        245,
                                        178,
                                        131,
                                        155,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (showApprovedBanner)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              15.w,
                              15.h,
                              15.w,
                              10.h,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.sp),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFFCFE3D4,
                                ).withOpacity(0.55),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: const Color(
                                    0xFF4C7A5A,
                                  ).withOpacity(0.4),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    color: const Color(0xFF4C7A5A),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.cartAppointmentApproved,
                                      style: TextStyle(
                                        fontFamily: 'RocknRollOne',
                                        fontSize: 15.sp,
                                        color: const Color(0xFF4C7A5A),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(15.w, 20.h, 25.w, 0),
                              child: Text(
                                AppLocalizations.of(context)!.cartSelectedItems,
                                style: rockFont.copyWith(
                                  fontSize: 25.sp,

                                  color: const Color.fromARGB(255, 119, 83, 92),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                left: 15.w,
                                right: 100.w,
                                bottom: 10.h,
                              ),
                              child: Divider(
                                height: 2.h,
                                color: const Color.fromARGB(255, 119, 83, 92),
                              ),
                            ),
                          ],
                        ),

                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: cart.length,
                          itemBuilder: (context, index) {
                            final cartItem = cart[index];
                            final String itemPath = cartItem['itemPath'];
                            final int? optionIndex = cartItem['optionIndex'];

                            return StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseFirestore.instance
                                  .doc(itemPath)
                                  .snapshots(),
                              builder: (context, itemSnapshot) {
                                if (itemSnapshot.hasError) {
                                  return SizedBox.shrink();
                                }
                                if (!itemSnapshot.hasData) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                final itemData =
                                    itemSnapshot.data!.data()
                                        as Map<String, dynamic>;

                                final name = itemData['name'];
                                final price = itemData['price'];

                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 15.w,
                                    vertical: 5.h,
                                  ),
                                  child: Material(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                      side: BorderSide(
                                        color: Color.fromARGB(
                                          255,
                                          240,
                                          196,
                                          202,
                                        ),
                                        width: 0.6.w,
                                      ),
                                    ),
                                    color: Color(0xFFF3E0E8),
                                    child: ListTile(
                                      title: Text(
                                        name,
                                        style: TextStyle(
                                          fontFamily: 'Raleway',
                                          fontSize: 20.sp,
                                          color: Color.fromARGB(
                                            255,
                                            119,
                                            83,
                                            92,
                                          ),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      subtitle:
                                          optionIndex == null ||
                                              itemData['options'] == null ||
                                              itemData['options'] is! List ||
                                              optionIndex >=
                                                  (itemData['options'] as List)
                                                      .length
                                          ? Text(
                                              '$price',
                                              style: TextStyle(
                                                fontFamily: 'Raleway',
                                                fontSize: 18.sp,
                                                color: Color.fromARGB(
                                                  245,
                                                  178,
                                                  131,
                                                  155,
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            )
                                          : Row(
                                              children: [
                                                Text(
                                                  '${itemData['options'][optionIndex]['key']}',
                                                  style: TextStyle(
                                                    fontFamily: 'Raleway',
                                                    fontSize: 18.sp,
                                                    color: Color.fromARGB(
                                                      245,
                                                      178,
                                                      131,
                                                      155,
                                                    ),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 5.w,
                                                  ),
                                                  child: Text(
                                                    '•',
                                                    style: TextStyle(
                                                      fontSize: 30.sp,
                                                      color: Color.fromARGB(
                                                        245,
                                                        178,
                                                        131,
                                                        155,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  itemData['options'][optionIndex]['price']
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontFamily: 'Raleway',
                                                    fontSize: 18.sp,
                                                    color: Color.fromARGB(
                                                      245,
                                                      178,
                                                      131,
                                                      155,
                                                    ),
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),

                                      trailing: hasActiveBooking
                                          ? null
                                          : IconButton(
                                              onPressed: () async {
                                                final String itemPath =
                                                    cartItem['itemPath'];
                                                final int? optionIndex =
                                                    cartItem['optionIndex'];
                                                final itemId = itemPath
                                                    .split('/')
                                                    .last;
                                                final cartKey =
                                                    '$itemId::selected';

                                                await FirebaseFirestore.instance
                                                    .collection('users')
                                                    .doc(uid)
                                                    .update({
                                                      'cartMap.$cartKey':
                                                          FieldValue.delete(),
                                                    });
                                              },
                                              icon: Icon(
                                                Icons.highlight_remove,
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                              ),
                                              iconSize: 30.sp,
                                            ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),

                        SizedBox(height: 18.h),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15.w,
                            vertical: 10.h,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final cardWidth =
                                  (constraints.maxWidth - 20.w) / 3;
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  StreamBuilder(
                                    stream: FirebaseFirestore.instance
                                        .collectionGroup('items')
                                        .snapshots(),

                                    builder: (context, snapshot) {
                                      if (snapshot.hasError) {
                                        return Center(
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.cartErrorCalculatingTotal,
                                          ),
                                        );
                                      }
                                      if (!snapshot.hasData) {
                                        return Center(
                                          child:
                                              const CircularProgressIndicator(),
                                        );
                                      }

                                      double total = 0;

                                      for (final cartItem in cart) {
                                        final docs = snapshot.data!.docs.where(
                                          (d) =>
                                              d.reference.path ==
                                              cartItem['itemPath'],
                                        );
                                        if (docs.isNotEmpty) {
                                          final doc = docs.first;
                                          final data = doc.data();
                                          final int? optionIndex =
                                              cartItem['optionIndex'];

                                          if (optionIndex == null) {
                                            final itemPrice = data['price'];
                                            if (itemPrice != null) {
                                              total += (itemPrice as num)
                                                  .toDouble();
                                            }
                                          } else {
                                            final options = data['options'];
                                            if (options is List &&
                                                optionIndex < options.length) {
                                              final optionPrice =
                                                  options[optionIndex]['price'];
                                              if (optionPrice != null) {
                                                total += (optionPrice as num)
                                                    .toDouble();
                                              }
                                            }
                                          }
                                        }
                                      }
                                      return SizedBox(
                                        height: 100.h,
                                        width: cardWidth,
                                        child: Container(
                                          padding: EdgeInsets.only(
                                            top: 10.h,
                                            bottom: 11.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _ctTileBg,
                                            borderRadius: BorderRadius.circular(
                                              16.r,
                                            ),
                                            border: Border.all(
                                              color: _ctCardBorder,
                                              width: 0.8.w,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: _ctPrimaryText
                                                    .withOpacity(0.05),
                                                blurRadius: 8,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                AppLocalizations.of(
                                                  context,
                                                )!.commonTotal,
                                                style: rockFont.copyWith(
                                                  fontSize: isMacedonian
                                                      ? 20.sp
                                                      : 25.sp,
                                                  color: Color.fromARGB(
                                                    255,
                                                    119,
                                                    83,
                                                    92,
                                                  ),
                                                ),
                                              ),
                                              Divider(
                                                height: 4.h,
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  top: 7.h,
                                                ),
                                                child: Text(
                                                  total.toStringAsFixed(2),
                                                  style: TextStyle(
                                                    fontFamily: 'RocknRollOne',
                                                    fontSize: 15.sp,
                                                    color: const Color.fromARGB(
                                                      245,
                                                      178,
                                                      131,
                                                      155,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(width: 10.w),
                                  Container(
                                    height: 100.h,
                                    width: cardWidth,
                                    decoration: BoxDecoration(
                                      color: _ctTileBg,
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: _ctCardBorder,
                                        width: 0.8.w,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _ctPrimaryText.withOpacity(
                                            0.05,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(top: 10.h),
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.cartDateLabel,
                                            style: rockFont.copyWith(
                                              fontSize: isMacedonian
                                                  ? 20.sp
                                                  : 25.sp,
                                              color: const Color.fromARGB(
                                                255,
                                                119,
                                                83,
                                                92,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Divider(
                                          height: 4.h,
                                          color: Color.fromARGB(
                                            255,
                                            119,
                                            83,
                                            92,
                                          ),
                                        ),
                                        FittedBox(
                                          child: TextButton(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.only(
                                                top: 10.h,
                                              ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            onPressed:
                                                hasActiveBooking &&
                                                    !needsReschedule
                                                ? null
                                                : () async {
                                                    final selectedDateResult = await showModalBottomSheet<DateTime>(
                                                      context: context,
                                                      isScrollControlled: true,
                                                      backgroundColor:
                                                          Colors.transparent,
                                                      constraints:
                                                          BoxConstraints(
                                                            maxHeight: 0.6.sh,
                                                          ),
                                                      builder: (_) {
                                                        return StreamBuilder(
                                                          stream:
                                                              FirebaseFirestore
                                                                  .instance
                                                                  .collection(
                                                                    'admin',
                                                                  )
                                                                  .doc(
                                                                    'settings',
                                                                  )
                                                                  .snapshots(),
                                                          builder: (context, adminSnap) {
                                                            final adminData =
                                                                adminSnap.data!
                                                                        .data()
                                                                    as Map<
                                                                      String,
                                                                      dynamic
                                                                    >;
                                                            final List<int>
                                                            workingDays =
                                                                List<int>.from(
                                                                  adminData['workingDays'] ??
                                                                      [],
                                                                );

                                                            final List<String>
                                                            offDays =
                                                                List<
                                                                  String
                                                                >.from(
                                                                  adminData['offDays'] ??
                                                                      [],
                                                                );

                                                            final dates = generateDates(
                                                              finalT:
                                                                  adminData['finalTime'],
                                                              maxInFutureDays:
                                                                  adminData['maxInFutureDays'],
                                                              workingDays:
                                                                  workingDays,
                                                              offDays: offDays,
                                                            );
                                                            return ClipRRect(
                                                              borderRadius:
                                                                  BorderRadius.vertical(
                                                                    top:
                                                                        Radius.circular(
                                                                          25.r,
                                                                        ),
                                                                  ),
                                                              child: AppBackground(
                                                                child: SizedBox(
                                                                  height:
                                                                      0.6.sh,
                                                                  child: Column(
                                                                    children: [
                                                                      Padding(
                                                                        padding:
                                                                            EdgeInsets.all(
                                                                              16.w,
                                                                            ),
                                                                        child: Text(
                                                                          AppLocalizations.of(
                                                                            context,
                                                                          )!.cartSelectDate,
                                                                          style: rockFont.copyWith(
                                                                            fontSize:
                                                                                22.sp,
                                                                            color: const Color.fromARGB(
                                                                              255,
                                                                              119,
                                                                              83,
                                                                              92,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      Divider(
                                                                        height:
                                                                            2.h,
                                                                        color: const Color.fromARGB(
                                                                          255,
                                                                          119,
                                                                          83,
                                                                          92,
                                                                        ),
                                                                      ),
                                                                      Expanded(
                                                                        child: ListView.builder(
                                                                          padding: EdgeInsets.symmetric(
                                                                            horizontal:
                                                                                12.w,
                                                                            vertical:
                                                                                10.h,
                                                                          ),
                                                                          itemCount:
                                                                              dates.length,
                                                                          itemBuilder:
                                                                              (
                                                                                _,
                                                                                index,
                                                                              ) {
                                                                                final date = dates[index];
                                                                                return Padding(
                                                                                  padding: EdgeInsets.symmetric(
                                                                                    vertical: 4.h,
                                                                                  ),
                                                                                  child: Material(
                                                                                    shape: RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(
                                                                                        12.r,
                                                                                      ),
                                                                                      side: BorderSide(
                                                                                        color: Color.fromARGB(
                                                                                          255,
                                                                                          240,
                                                                                          196,
                                                                                          202,
                                                                                        ),
                                                                                        width: 0.6.w,
                                                                                      ),
                                                                                    ),
                                                                                    color: Color(
                                                                                      0xFFF3E0E8,
                                                                                    ),
                                                                                    child: ListTile(
                                                                                      shape: RoundedRectangleBorder(
                                                                                        borderRadius: BorderRadius.circular(
                                                                                          12.r,
                                                                                        ),
                                                                                      ),
                                                                                      title: Text(
                                                                                        '${date.day}/${date.month}/${date.year}',
                                                                                        style: TextStyle(
                                                                                          fontFamily: 'Raleway',
                                                                                          fontSize: 18.sp,
                                                                                          fontWeight: FontWeight.w600,
                                                                                          color: const Color.fromARGB(
                                                                                            245,
                                                                                            178,
                                                                                            131,
                                                                                            155,
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                      onTap: () => Navigator.pop(
                                                                                        context,
                                                                                        date,
                                                                                      ),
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
                                                            );
                                                          },
                                                        );
                                                      },
                                                    );

                                                    if (selectedDateResult !=
                                                        null) {
                                                      setState(() {
                                                        selectedDate =
                                                            selectedDateResult;
                                                      });
                                                    }
                                                  },
                                            child: selectedDate != null
                                                ? Text(
                                                    '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                                                    style: TextStyle(
                                                      fontFamily:
                                                          'RocknRollOne',
                                                      fontSize: 15.sp,
                                                      color:
                                                          const Color.fromARGB(
                                                            245,
                                                            178,
                                                            131,
                                                            155,
                                                          ),
                                                    ),
                                                  )
                                                : Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.cartSelectDate,

                                                    style: rockFont.copyWith(
                                                      fontSize: isMacedonian
                                                          ? 10.sp
                                                          : 15.sp,
                                                      color:
                                                          const Color.fromARGB(
                                                            245,
                                                            178,
                                                            131,
                                                            155,
                                                          ),
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  SizedBox(
                                    height: 100.h,
                                    width: cardWidth,
                                    child: Container(
                                      padding: EdgeInsets.only(top: 10.h),
                                      decoration: BoxDecoration(
                                        color: _ctTileBg,
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        border: Border.all(
                                          color: _ctCardBorder,
                                          width: 0.8.w,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _ctPrimaryText.withOpacity(
                                              0.05,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.cartTimeLabel,
                                            style: rockFont.copyWith(
                                              fontSize: isMacedonian
                                                  ? 20.sp
                                                  : 25.sp,
                                              color: const Color.fromARGB(
                                                255,
                                                119,
                                                83,
                                                92,
                                              ),
                                            ),
                                          ),
                                          Divider(
                                            height: 4.h,
                                            color: const Color.fromARGB(
                                              255,
                                              119,
                                              83,
                                              92,
                                            ),
                                          ),
                                          FittedBox(
                                            child: TextButton(
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.only(
                                                  top: 10.h,
                                                ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              onPressed:
                                                  hasActiveBooking &&
                                                      !needsReschedule
                                                  ? null
                                                  : () async {
                                                      final adminDoc =
                                                          await FirebaseFirestore
                                                              .instance
                                                              .collection(
                                                                'admin',
                                                              )
                                                              .doc('settings')
                                                              .get();

                                                      final adminData =
                                                          adminDoc.data()
                                                              as Map<
                                                                String,
                                                                dynamic
                                                              >;

                                                      final initialTime =
                                                          adminData['initialTime']
                                                              as String;
                                                      final finalTime =
                                                          adminData['finalTime']
                                                              as String;

                                                      final selectedTimeResult = await showModalBottomSheet<TimeOfDay>(
                                                        context: context,
                                                        isScrollControlled:
                                                            true,
                                                        backgroundColor:
                                                            Colors.transparent,
                                                        constraints:
                                                            BoxConstraints(
                                                              maxHeight: 0.6.sh,
                                                            ),
                                                        // NEW
                                                        builder: (_) {
                                                          final now =
                                                              DateTime.now();
                                                          final bool
                                                          pickingForToday =
                                                              selectedDate !=
                                                                  null &&
                                                              selectedDate!
                                                                      .year ==
                                                                  now.year &&
                                                              selectedDate!
                                                                      .month ==
                                                                  now.month &&
                                                              selectedDate!
                                                                      .day ==
                                                                  now.day;

                                                          final allTimes =
                                                              generateTimes(
                                                                initialTime,
                                                                finalTime,
                                                              );
                                                          final futureTimes =
                                                              pickingForToday
                                                              ? allTimes.where((
                                                                  t,
                                                                ) {
                                                                  final slot =
                                                                      DateTime(
                                                                        now.year,
                                                                        now.month,
                                                                        now.day,
                                                                        t.hour,
                                                                        t.minute,
                                                                      );
                                                                  return slot
                                                                      .isAfter(
                                                                        now,
                                                                      );
                                                                }).toList()
                                                              : allTimes;
                                                          final times =
                                                              futureTimes
                                                                  .isNotEmpty
                                                              ? futureTimes
                                                              : allTimes;

                                                          int selectedIndex = 0;

                                                          return ClipRRect(
                                                            borderRadius:
                                                                BorderRadius.vertical(
                                                                  top:
                                                                      Radius.circular(
                                                                        25.r,
                                                                      ),
                                                                ),
                                                            child: AppBackground(
                                                              child: StatefulBuilder(
                                                                builder:
                                                                    (
                                                                      context,
                                                                      setState,
                                                                    ) {
                                                                      return SizedBox(
                                                                        height:
                                                                            0.6.sh,
                                                                        child: Column(
                                                                          children: [
                                                                            Padding(
                                                                              padding: EdgeInsets.all(
                                                                                16.w,
                                                                              ),
                                                                              child: Text(
                                                                                AppLocalizations.of(
                                                                                  context,
                                                                                )!.cartSelectTime,
                                                                                style: rockFont.copyWith(
                                                                                  fontSize: 25.sp,
                                                                                  color: const Color.fromARGB(
                                                                                    255,
                                                                                    119,
                                                                                    83,
                                                                                    92,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                            Divider(
                                                                              height: 2.h,
                                                                              color: const Color.fromARGB(
                                                                                255,
                                                                                119,
                                                                                83,
                                                                                92,
                                                                              ),
                                                                            ),
                                                                            Expanded(
                                                                              child: ListWheelScrollView(
                                                                                itemExtent: 70.h,
                                                                                diameterRatio: 1.5,
                                                                                onSelectedItemChanged:
                                                                                    (
                                                                                      index,
                                                                                    ) {
                                                                                      setState(
                                                                                        () => selectedIndex = index,
                                                                                      );
                                                                                    },
                                                                                children: times.map(
                                                                                  (
                                                                                    time,
                                                                                  ) {
                                                                                    final isSelected =
                                                                                        times.indexOf(
                                                                                          time,
                                                                                        ) ==
                                                                                        selectedIndex;

                                                                                    return Padding(
                                                                                      padding: EdgeInsets.symmetric(
                                                                                        vertical: 4.h,
                                                                                        horizontal: 12.w,
                                                                                      ),
                                                                                      child: Container(
                                                                                        decoration: BoxDecoration(
                                                                                          color: isSelected
                                                                                              ? const Color.fromARGB(
                                                                                                  255,
                                                                                                  119,
                                                                                                  83,
                                                                                                  92,
                                                                                                )
                                                                                              : const Color(
                                                                                                  0xFFF3E0E8,
                                                                                                ),
                                                                                          borderRadius: BorderRadius.circular(
                                                                                            10.r,
                                                                                          ),
                                                                                          border: !isSelected
                                                                                              ? Border.all(
                                                                                                  color: Color.fromARGB(
                                                                                                    255,
                                                                                                    240,
                                                                                                    196,
                                                                                                    202,
                                                                                                  ),
                                                                                                  width: 2,
                                                                                                )
                                                                                              : null,
                                                                                        ),
                                                                                        child: Center(
                                                                                          child: Text(
                                                                                            time.format(
                                                                                              context,
                                                                                            ),
                                                                                            style: TextStyle(
                                                                                              fontFamily: 'RocknRollOne',
                                                                                              fontSize: 18.sp,
                                                                                              color: isSelected
                                                                                                  ? Colors.white
                                                                                                  : const Color.fromARGB(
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
                                                                                  },
                                                                                ).toList(),
                                                                              ),
                                                                            ),
                                                                            Padding(
                                                                              padding: EdgeInsets.only(
                                                                                top: 10.h,
                                                                                bottom: 20.h,
                                                                              ),
                                                                              child: IconButton(
                                                                                onPressed: () {
                                                                                  Navigator.pop(
                                                                                    context,
                                                                                    times[selectedIndex],
                                                                                  );
                                                                                },
                                                                                icon: Icon(
                                                                                  Icons.arrow_forward,
                                                                                  size: 40.sp,
                                                                                  color: const Color.fromARGB(
                                                                                    255,
                                                                                    119,
                                                                                    83,
                                                                                    92,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      );
                                                                    },
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        //here
                                                      );
                                                      if (selectedTimeResult !=
                                                          null) {
                                                        setState(() {
                                                          selectedTime =
                                                              selectedTimeResult;
                                                        });
                                                      }
                                                    },
                                              child: Text(
                                                selectedTime != null
                                                    ? selectedTime!.format(
                                                        context,
                                                      )
                                                    : AppLocalizations.of(
                                                        context,
                                                      )!.cartSelectTime,

                                                style: selectedTime != null
                                                    ? TextStyle(
                                                        fontFamily:
                                                            'RocknRollOne',
                                                        fontSize: 15.sp,
                                                        color:
                                                            const Color.fromARGB(
                                                              245,
                                                              178,
                                                              131,
                                                              155,
                                                            ),
                                                      )
                                                    : rockFont.copyWith(
                                                        fontSize: isMacedonian
                                                            ? 10.sp
                                                            : 15.sp,
                                                        color:
                                                            const Color.fromARGB(
                                                              245,
                                                              178,
                                                              131,
                                                              155,
                                                            ),
                                                      ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        if (needsReschedule) SizedBox(height: 6.h),
                        if (needsReschedule)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF3E0E8),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 24.w,
                                      vertical: 14.h,
                                    ),
                                    minimumSize: Size(120.w, 0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (selectedDate == null ||
                                        selectedTime == null) {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          backgroundColor: Color(0xFFF3E0E8),
                                          alignment: Alignment.center,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20.sp,
                                            ),
                                          ),
                                          title: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.cartSelectBothDateTime,
                                            style: TextStyle(
                                              fontFamily: 'Overpass',
                                              color: Color.fromARGB(
                                                255,
                                                119,
                                                83,
                                                92,
                                              ),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    // NEW
                                    final appointmentDateTime = DateTime(
                                      selectedDate!.year,
                                      selectedDate!.month,
                                      selectedDate!.day,
                                      selectedTime!.hour,
                                      selectedTime!.minute,
                                    );
                                    if (appointmentDateTime.isBefore(
                                      DateTime.now(),
                                    )) {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          backgroundColor: Color(0xFFF3E0E8),
                                          alignment: Alignment.center,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20.sp,
                                            ),
                                          ),
                                          title: Text(
                                            'That time has already passed — please pick a later time.',
                                            style: TextStyle(
                                              fontFamily: 'Overpass',
                                              color: Color.fromARGB(
                                                255,
                                                119,
                                                83,
                                                92,
                                              ),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    await bookingDoc!.reference.update({
                                      'appointmentAt': Timestamp.fromDate(
                                        appointmentDateTime,
                                      ),
                                      'status': 'pending',
                                      'rescheduleRequestMessage': null,
                                    });
                                    await notifyBackend(
                                      appointmentId: bookingDoc!.id,
                                      action: 'created',
                                    );
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        backgroundColor: Color(0xFFF3E0E8),
                                        alignment: Alignment.center,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20.sp,
                                          ),
                                        ),
                                        title: Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.cartNewTimeSentForApproval,
                                          style: TextStyle(
                                            fontFamily: 'Overpass',
                                            color: Color.fromARGB(
                                              255,
                                              119,
                                              83,
                                              92,
                                            ),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    AppLocalizations.of(context)!.cartConfirm,
                                    style: rockFont.copyWith(
                                      fontSize: 18.sp,
                                      color: Color.fromARGB(255, 119, 83, 92),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF3E0E8),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 24.w,
                                      vertical: 14.h,
                                    ),
                                    minimumSize: Size(120.w, 0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final booking =
                                        bookingDoc!.data()
                                            as Map<String, dynamic>;
                                    final currentStatus = booking['status'];

                                    if (currentStatus == 'pending') {
                                      await bookingDoc!.reference.delete();
                                      if (mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: Color(0xFFF3E0E8),
                                            alignment: Alignment.center,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.sp),
                                            ),
                                            title: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.cartAppointmentCancelledSuccess,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                                fontSize: 20.sp,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      return;
                                    }
                                    if (currentStatus == 'rescheduling') {
                                      await bookingDoc!.reference.update({
                                        'status': 'cancelled',
                                        'cancelledAt':
                                            FieldValue.serverTimestamp(),
                                      });
                                      ;

                                      if (mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: const Color(
                                              0xFFF3E0E8,
                                            ),
                                            alignment: Alignment.center,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.sp),
                                            ),
                                            title: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.cartAppointmentCancelledSuccess,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                color: const Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                                fontSize: 20.sp,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                      }

                                      return;
                                    }

                                    final Timestamp originalAppointmentAt =
                                        booking['appointmentAt'];

                                    final int penaltyPoints =
                                        calculateCancellationPenalty(
                                          originalAppointmentAt.toDate(),
                                        );
                                    final int currentPoints =
                                        (data['penaltyPoints'] as num?)
                                            ?.toInt() ??
                                        0;
                                    final int newTotal =
                                        currentPoints + penaltyPoints;
                                    final DateTime? newBlockedUntil =
                                        calculateBlockedUntil(newTotal);

                                    final bool? confirmed =
                                        await _showCancellationPenaltyDialog(
                                          willBeSuspended:
                                              newBlockedUntil != null,
                                        );
                                    if (confirmed != true) return;

                                    await bookingDoc!.reference.update({
                                      'status': 'cancelled',
                                      'cancelledAt':
                                          FieldValue.serverTimestamp(),
                                    });

                                    final Map<String, dynamic> userUpdate = {
                                      'penaltyPoints': newTotal,
                                      'lastPenaltyAt':
                                          FieldValue.serverTimestamp(),
                                    };
                                    if (newBlockedUntil != null) {
                                      userUpdate['blockedUntil'] =
                                          Timestamp.fromDate(newBlockedUntil);
                                    }
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(uid)
                                        .update(userUpdate);

                                    if (mounted) {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          backgroundColor: Color(0xFFF3E0E8),
                                          alignment: Alignment.center,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20.sp,
                                            ),
                                          ),
                                          title: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.cartAppointmentCancelledSuccess,
                                            style: TextStyle(
                                              fontFamily: 'Overpass',
                                              color: Color.fromARGB(
                                                255,
                                                119,
                                                83,
                                                92,
                                              ),
                                              fontSize: 20.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text(
                                    AppLocalizations.of(context)!.commonCancel,
                                    style: rockFont.copyWith(
                                      fontSize: 18.sp,
                                      color: Color.fromARGB(255, 119, 83, 92),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (!isPastActiveAppointment) ...[
                          SizedBox(height: 6.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF3E0E8),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 24.w,
                                      vertical: 14.h,
                                    ),
                                    minimumSize: Size(120.w, 0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (!hasActiveBooking &&
                                        cooldownUntil != null &&
                                        cooldownUntil.isAfter(DateTime.now())) {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          backgroundColor: const Color(
                                            0xFFF3E0E8,
                                          ),
                                          alignment: Alignment.center,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              20.sp,
                                            ),
                                          ),
                                          title: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.cartRequestCooldownTitle,
                                            style: TextStyle(
                                              fontFamily: 'Overpass',
                                              color: _ctPrimaryText,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          content: Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.cartRequestCooldownMessage(() {
                                              final totalSeconds =
                                                  cooldownRemaining.inSeconds
                                                      .clamp(0, 5999);
                                              final minutes =
                                                  totalSeconds ~/ 60;
                                              final seconds = totalSeconds % 60;

                                              if (minutes > 0) {
                                                return '$minutes:${seconds.toString().padLeft(2, '0')}';
                                              }

                                              return '${seconds}s';
                                            }()),
                                            style: TextStyle(
                                              fontFamily: 'Overpass',
                                              color: _ctPrimaryText,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: Text(
                                                AppLocalizations.of(
                                                  context,
                                                )!.commonOk,
                                                style: TextStyle(
                                                  fontFamily: 'Overpass',
                                                  color: _ctPrimaryText,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      return;
                                    }

                                    if (!hasActiveBooking) {
                                      final Timestamp? blockedUntilTs =
                                          data['blockedUntil'];
                                      if (blockedUntilTs != null &&
                                          blockedUntilTs.toDate().isAfter(
                                            DateTime.now(),
                                          )) {
                                        final until = blockedUntilTs.toDate();
                                        final formattedDate = DateFormat.yMd()
                                            .format(until);
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: const Color(
                                              0xFFF3E0E8,
                                            ),
                                            alignment: Alignment.center,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.sp),
                                            ),
                                            title: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.cartBookingTemporarilyUnavailableTitle,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            content: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.cartBookAgainOn(formattedDate),
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      if (selectedDate == null ||
                                          selectedTime == null) {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: Color(0xFFF3E0E8),
                                            alignment: Alignment.center,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.sp),
                                            ),
                                            title: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.cartSelectBothDateTime,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      // NEW
                                      final appointmentDateTime = DateTime(
                                        selectedDate!.year,
                                        selectedDate!.month,
                                        selectedDate!.day,
                                        selectedTime!.hour,
                                        selectedTime!.minute,
                                      );
                                      if (appointmentDateTime.isBefore(
                                        DateTime.now(),
                                      )) {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: Color(0xFFF3E0E8),
                                            alignment: Alignment.center,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.sp),
                                            ),
                                            title: Text(
                                              'That time has already passed — please pick a later time.',
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      final userDoc = await FirebaseFirestore
                                          .instance
                                          .collection('users')
                                          .doc(uid)
                                          .get();

                                      final customerName = userDoc['name'];

                                      final newApptRef = FirebaseFirestore
                                          .instance
                                          .collection('appointments')
                                          .doc();

                                      final batch = FirebaseFirestore.instance
                                          .batch();

                                      batch.set(newApptRef, {
                                        "userId": uid,
                                        "customerName": customerName,
                                        "cartSnapshot": cartMap,
                                        "status": "pending",
                                        "date": selectedDate,
                                        "appointmentAt": Timestamp.fromDate(
                                          appointmentDateTime,
                                        ),
                                        "rescheduleRequestMessage": null,
                                        "createdAt":
                                            FieldValue.serverTimestamp(),
                                        "approvedAt": null,
                                        "cancelledAt": null,
                                        "rejectedAt": null,
                                        "cancelledFromStatus": null,
                                      });

                                      batch.update(
                                        FirebaseFirestore.instance
                                            .collection('users')
                                            .doc(uid),
                                        {
                                          "lastAppointmentRequestAt":
                                              FieldValue.serverTimestamp(),
                                        },
                                      );

                                      await batch.commit();

                                      await notifyBackend(
                                        appointmentId: newApptRef.id,
                                        action: 'created',
                                      );
                                    } else {
                                      final pendingQuery =
                                          await FirebaseFirestore.instance
                                              .collection('appointments')
                                              .where('userId', isEqualTo: uid)
                                              .where(
                                                'status',
                                                isEqualTo: 'pending',
                                              )
                                              .limit(1)
                                              .get();

                                      if (pendingQuery.docs.isNotEmpty) {
                                        // Pending request — never penalized.
                                        await pendingQuery.docs.first.reference
                                            .delete();
                                        if (mounted) {
                                          showDialog(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              backgroundColor: Color(
                                                0xFFF3E0E8,
                                              ),
                                              alignment: Alignment.center,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      20.sp,
                                                    ),
                                              ),
                                              title: Text(
                                                AppLocalizations.of(
                                                  context,
                                                )!.cartAppointmentCancelledSuccess,
                                                style: TextStyle(
                                                  fontFamily: 'Overpass',
                                                  fontSize: 20.sp,
                                                  color: Color.fromARGB(
                                                    255,
                                                    119,
                                                    83,
                                                    92,
                                                  ),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      final approvedQuery =
                                          await FirebaseFirestore.instance
                                              .collection('appointments')
                                              .where('userId', isEqualTo: uid)
                                              .where(
                                                'status',
                                                isEqualTo: 'approved',
                                              )
                                              .limit(1)
                                              .get();

                                      if (approvedQuery.docs.isEmpty) return;

                                      final approvedDoc =
                                          approvedQuery.docs.first;
                                      final Timestamp approvedAppointmentAt =
                                          approvedDoc.data()['appointmentAt'];

                                      final int penaltyPoints =
                                          calculateCancellationPenalty(
                                            approvedAppointmentAt.toDate(),
                                          );
                                      final int currentPoints =
                                          (data['penaltyPoints'] as num?)
                                              ?.toInt() ??
                                          0;
                                      final int newTotal =
                                          currentPoints + penaltyPoints;
                                      final DateTime? newBlockedUntil =
                                          calculateBlockedUntil(newTotal);

                                      final bool? confirmed =
                                          await _showCancellationPenaltyDialog(
                                            willBeSuspended:
                                                newBlockedUntil != null,
                                          );
                                      if (confirmed != true) return;

                                      await approvedDoc.reference.update({
                                        'status': 'cancelled',
                                        'cancelledAt':
                                            FieldValue.serverTimestamp(),
                                        'cancelledFromStatus': 'approved',
                                      });
                                      await notifyBackend(
                                        appointmentId: approvedDoc.id,
                                        action: 'cancelled',
                                      );

                                      final Map<String, dynamic> userUpdate = {
                                        'penaltyPoints': newTotal,
                                        'lastPenaltyAt':
                                            FieldValue.serverTimestamp(),
                                      };
                                      if (newBlockedUntil != null) {
                                        userUpdate['blockedUntil'] =
                                            Timestamp.fromDate(newBlockedUntil);
                                      }
                                      await FirebaseFirestore.instance
                                          .collection('users')
                                          .doc(uid)
                                          .update(userUpdate);

                                      if (mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: Color(0xFFF3E0E8),
                                            alignment: Alignment.center,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.sp),
                                            ),
                                            title: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.cartAppointmentCancelledSuccess,
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                color: Color.fromARGB(
                                                  255,
                                                  119,
                                                  83,
                                                  92,
                                                ),
                                                fontSize: 20.sp,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child:
                                      (!hasActiveBooking &&
                                          cooldownUntil != null &&
                                          cooldownUntil.isAfter(DateTime.now()))
                                      ? _CooldownLabel(
                                          cooldownUntil: cooldownUntil,
                                          labelBuilder: (time) =>
                                              AppLocalizations.of(
                                                context,
                                              )!.cartRequestTryAgainIn(time),
                                          style: rockFont.copyWith(
                                            fontWeight: isMacedonian
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                            fontSize: 18.sp,
                                            color: const Color.fromARGB(
                                              255,
                                              119,
                                              83,
                                              92,
                                            ),
                                          ),
                                        )
                                      : Text(
                                          appointmentActionLabel,
                                          style: rockFont.copyWith(
                                            fontWeight: isMacedonian
                                                ? FontWeight.bold
                                                : FontWeight.normal,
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
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildGuestCart(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAE7F8),
      appBar: AppBar(
        flexibleSpace: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                border: const Border(bottom: BorderSide()),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF7E6EE), Color(0xFFEFD6E0)],
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF0C4CA), width: 1.0),
                ),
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
        iconTheme: const IconThemeData(color: Color(0xFF77535C)),
        title: Text(
          AppLocalizations.of(context)!.cartTitle,
          style: TextStyle(
            fontFamily: 'DancingScript',
            fontSize: 35.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF77535C),
          ),
        ),
        backgroundColor: const Color(0xFFFAE7F8),
      ),
      body: AppBackground(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(22.sp),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E0E8),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: const Color(0xFFF0C4CA)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 44.sp,
                    color: const Color(0xFF77535C),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    AppLocalizations.of(context)!.guestCartTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'RocknRollOne',
                      fontSize: 21.sp,
                      color: const Color(0xFF77535C),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppLocalizations.of(context)!.guestCartMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Raleway',
                      fontSize: 14.sp,
                      height: 1.4,
                      color: const Color(0xFF77535C),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  ElevatedButton(
                    onPressed: () {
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF77535C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.guestBannerSignIn,
                      style: const TextStyle(
                        fontFamily: 'Raleway',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CooldownLabel extends StatefulWidget {
  final DateTime cooldownUntil;
  final String Function(String time) labelBuilder;
  final TextStyle style;

  const _CooldownLabel({
    required this.cooldownUntil,
    required this.labelBuilder,
    required this.style,
  });

  @override
  State<_CooldownLabel> createState() => _CooldownLabelState();
}

class _CooldownLabelState extends State<_CooldownLabel> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = widget.cooldownUntil.difference(DateTime.now());

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }

      final remaining = widget.cooldownUntil.difference(DateTime.now());

      if (remaining <= Duration.zero) {
        _timer?.cancel();
        setState(() {
          _remaining = Duration.zero;
        });
        return;
      }

      setState(() {
        _remaining = remaining;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 5999);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    if (minutes > 0) {
      return '$minutes:${seconds.toString().padLeft(2, '0')}';
    }

    return '${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    if (_remaining <= Duration.zero) {
      return Text(
        AppLocalizations.of(context)!.cartSendRequest,
        style: widget.style,
      );
    }

    return Text(widget.labelBuilder(_format(_remaining)), style: widget.style);
  }
}

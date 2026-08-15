import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'package:saloon_app/screens/request_list.dart';

const Color _primaryText = Color.fromARGB(255, 119, 83, 92);
const Color _dialogBg = Color(0xFFF3E0E8);
const Color _cardBorder = Color(0xFFF0C4CA);
const Color _sheetBg = Color(0xFFF7E6EE);

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selectedDate;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  DateTime get _todayOnly {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String _formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void _changeDate(int days, int maxFutureDays) {
    final targetDate = _selectedDate.add(Duration(days: days));
    final targetNormalized = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );
    final maxAllowedDate = _todayOnly.add(Duration(days: maxFutureDays));

    if (days > 0 && targetNormalized.isAfter(maxAllowedDate)) return;

    setState(() {
      _selectedDate = targetNormalized;
    });
  }

  bool _isNow(DateTime appointmentAt) {
    final now = DateTime.now();
    if (appointmentAt.year != now.year ||
        appointmentAt.month != now.month ||
        appointmentAt.day != now.day) {
      return false;
    }
    final diff = now.difference(appointmentAt).inMinutes;
    return diff >= 0 && diff < 45;
  }

  Color _getStatusAccentColor(String status) {
    switch (status) {
      case 'approved':
        return const Color(0xFF8FA989); // Soft sage green
      case 'completed':
        return const Color(0xFF7BA06C); // Muted emerald
      case 'absent':
        return const Color(0xFFDCA47E); // Soft terracotta
      default:
        return const Color(0xFFC8B1B7); // Default Mon Chérie mauve accent
    }
  }

  Color _getStatusBadgeColor(String status) {
    switch (status) {
      case 'approved':
        return const Color(0xFFE2F0D9);
      case 'completed':
        return const Color(0xFFD9EAD3);
      case 'absent':
        return const Color(0xFFFCE5CD);
      default:
        return const Color(0xFFF3F3F3);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'approved':
        return const Color(0xFF385723);
      case 'completed':
        return const Color(0xFF274E13);
      case 'absent':
        return const Color(0xFFB45F06);
      default:
        return const Color(0xFF595959);
    }
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final isMacedonian =
      Localizations.localeOf(context).languageCode == 'mk';
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 70.r,
              color: const Color(0xFF7B4D5A).withOpacity(0.4),
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              style: TextStyle(fontFamily: 'RocknRollOne', 
                letterSpacing: isMacedonian?-4:0,
                wordSpacing: isMacedonian?4:0,
                fontSize: 22.sp,
                color: const Color(0xFF7B4D5A),
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              style: TextStyle(fontFamily: 'Raleway', 
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF7B4D5A).withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAppointmentDetails(
    BuildContext context,
    QueryDocumentSnapshot doc,
  ) async {
    final data = doc.data() as Map<String, dynamic>;
    final DateTime appointmentTime =
        (data['appointmentAt'] as Timestamp).toDate();
    final String customerName = data['customerName'] ?? AppLocalizations.of(context)!.commonUnknownCustomer;
    final String status = data['status'] ?? 'approved';

    final Map<String, dynamic> cart =
        data['cartSnapshot'] as Map<String, dynamic>? ?? {};
    final List<String> itemPaths = cart.values
        .map<String>((e) => e['itemPath'] as String)
        .toList();
    final items = await Future.wait(
      itemPaths.map((path) => FirebaseFirestore.instance.doc(path).get()),
    );
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isMacedonian =
      Localizations.localeOf(context).languageCode == 'mk';
        final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript', )
        : TextStyle(fontFamily: 'DancingScript', );
        return Container(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 20.h,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
          ),
          decoration: BoxDecoration(
            color: _sheetBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: _getStatusAccentColor(status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

              SizedBox(height: 18.h),

              // Customer name + status badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      customerName,
                      style: dancingFont.copyWith(
                        fontSize: 30.sp,
                        fontWeight:isMacedonian?FontWeight.w500: FontWeight.bold,
                        color: _primaryText,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusBadgeColor(status),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(fontFamily: 'Raleway', 
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w800,
                        color: _getStatusTextColor(status),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 6.h),

              // Date & time
              Text(
                DateFormat('EEEE, MMM d • hh:mm a').format(appointmentTime),
                style: TextStyle(fontFamily: 'Overpass', 
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: _primaryText.withOpacity(0.7),
                ),
              ),

              SizedBox(height: 18.h),

              Text(
                AppLocalizations.of(context)!.mainServiceLabel,
                style: TextStyle(fontFamily: 'Overpass', 
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: _primaryText.withOpacity(0.7),
                ),
              ),

              SizedBox(height: 10.h),

              // Services card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: _dialogBg,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: _cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: items.isEmpty
                      ? [
                          Text(
                            AppLocalizations.of(context)!.scheduleNoServiceDetails,
                            style: TextStyle(fontFamily: 'Overpass', 
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: _primaryText.withOpacity(0.7),
                            ),
                          ),
                        ]
                      : List.generate(items.length, (index) {
                          final itemData =
                              items[index].data() as Map<String, dynamic>?;
                          if (itemData == null) return const SizedBox.shrink();
                          final cartItem = cart.values.elementAt(index);
                          final optionIndex = cartItem['optionIndex'];

                          final name = optionIndex == null
                              ? itemData['name']
                              : '${itemData['name']} • ${itemData['options'][optionIndex]['key']}';

                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4.h),
                            child: Text(
                              '- $name',
                              style: TextStyle(fontFamily: 'Overpass', 
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                color: _primaryText,
                              ),
                            ),
                          );
                        }),
                ),
              ),

              SizedBox(height: 16.h),

              // Total
              Row(
                children: [
                  Text(
                    "${AppLocalizations.of(context)!.commonTotal}:",
                    style: TextStyle(fontFamily: 'Overpass', 
                      fontSize: 14.sp,
                      color: _primaryText.withOpacity(0.75),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Builder(
                    builder: (context) {
                      final totalPrice = items.asMap().entries.fold<double>(
                        0.0,
                        (sum, entry) {
                          final itemData =
                              entry.value.data() as Map<String, dynamic>?;
                          if (itemData == null) return sum;
                          final cartItem = cart.values.elementAt(entry.key);
                          final optionIndex = cartItem['optionIndex'] as int?;
                          final dynamic price = optionIndex == null
                              ? itemData['price']
                              : itemData['options'][optionIndex]['price'];
                          if (price is num) return sum + price.toDouble();
                          if (price is String) {
                            return sum + (double.tryParse(price) ?? 0.0);
                          }
                          return sum;
                        },
                      );
                      final priceText = totalPrice > 0
                          ? totalPrice.toStringAsFixed(2)
                          : AppLocalizations.of(context)!.commonNotAvailable;
                      return Text(
                        priceText,
                        style: TextStyle(fontFamily: 'Raleway', 
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: _primaryText,
                        ),
                      );
                    },
                  ),
                ],
              ),

              SizedBox(height: 12.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final isMacedonian =
      Localizations.localeOf(context).languageCode == 'mk';
      final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript', )
        : TextStyle(fontFamily: 'DancingScript', );
    final String dateStr = _formatDateKey(_selectedDate);
    final startOfDay = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      0,
      0,
      0,
    );
    final endOfDay = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      23,
      59,
      59,
    );

    return Scaffold(
      
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Color(0xFF7B4D5A)),
        title: Text(
          AppLocalizations.of(context)!.scheduleTitle,
          style: dancingFont.copyWith(
            fontSize:35.sp,
            fontWeight: isMacedonian?FontWeight.w500:FontWeight.bold,
            color: const Color(0xFF7B4D5A),
          ),
        ),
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
                  colors: [Color(0xFFF7E6EE), Color.fromRGBO(239, 214, 224, 1)],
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
      ),
      body: AppBackground(
        child: StreamBuilder<DocumentSnapshot>(
          stream: _firestore.collection('admin').doc('settings').snapshots(),
          builder: (context, settingsSnapshot) {
            if (!settingsSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7B4D5A)),
                ),
              );
            }

            final settings =
                settingsSnapshot.data!.data() as Map<String, dynamic>? ?? {};
            final List<dynamic> workingDays =
                settings['workingDays'] ?? [0, 1, 2, 3, 4, 5];
            final List<dynamic> offDays = settings['offDays'] ?? [];
            final int maxInFutureDays = settings['maxInFutureDays'] ?? 30;

            // `workingDays` stored as DateTime.weekday values (1..7).
            final int weekdayIndex = _selectedDate.weekday; // 1..7
            final bool isWorkingDay = workingDays.contains(weekdayIndex);
            final bool isOffDay = offDays.contains(dateStr);
            final bool isClosed = !isWorkingDay || isOffDay;

            final maxAllowedDate = _todayOnly.add(
              Duration(days: maxInFutureDays),
            );

            final bool canGoBack = _selectedDate.isAfter(_todayOnly);
            final bool canGoForward = _selectedDate.isBefore(maxAllowedDate);
            return Column(
              children: [
                // Top Navigation Selector Control
                Container(
                  margin: EdgeInsets.all(16.w),
                  padding: EdgeInsets.symmetric(
                    vertical: 8.h,
                    horizontal: 12.w,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E0E8),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: const Color(0xFFF0C4CA),
                      width: 0.8.w,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _todayOnly == _selectedDate
                          ? SizedBox(width: 48.w)
                          : IconButton(
                              icon: const Icon(
                                Icons.arrow_back_ios,
                                color: Color(0xFF7B4D5A),
                              ),
                              onPressed: () => _changeDate(-1, maxInFutureDays),
                            ),
                      Text(
                        DateFormat(
  'EEEE, MMM d',
  locale.languageCode,
).format(_selectedDate),
                        style: TextStyle(fontFamily: 'Raleway', 
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF7B4D5A),
                        ),
                      ),
                      canGoForward
                          ? IconButton(
                              icon: const Icon(
                                Icons.arrow_forward_ios,
                                color: Color(0xFF7B4D5A),
                              ),
                              onPressed: () => _changeDate(1, maxInFutureDays),
                            )
                          : SizedBox(width: 48.w),
                    ],
                  ),
                ),
                if (isClosed)
                  _buildEmptyState(
                    icon: Icons.storefront_sharp,
                    title: AppLocalizations.of(context)!.scheduleSalonIsClosed,
                    subtitle: isOffDay
                        ? AppLocalizations.of(context)!.scheduleScheduledHoliday
                        : AppLocalizations.of(context)!.scheduleRegularOffDay,
                  )
                else
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: _firestore
                          .collection('appointments')
                          .where(
                            'appointmentAt',
                            isGreaterThanOrEqualTo: Timestamp.fromDate(
                              startOfDay,
                            ),
                          )
                          .where(
                            'appointmentAt',
                            isLessThanOrEqualTo: Timestamp.fromDate(endOfDay),
                          )
                          .snapshots(),
                      builder: (context, appointmentsSnapshot) {
                        if (appointmentsSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF7B4D5A),
                              ),
                            ),
                          );
                        }

                        final allowedStatuses = [
                          'approved',
                          'completed',
                          'absent',
                        ];
                        final appointments =
                            (appointmentsSnapshot.data?.docs ?? []).where((
                              doc,
                            ) {
                              final data =
                                  doc.data() as Map<String, dynamic>? ?? {};
                              final String status = data['status'] ?? '';
                              return allowedStatuses.contains(status);
                            }).toList();

                        if (appointments.isEmpty) {
                          return _buildEmptyState(
                            icon: Icons.calendar_today_outlined,
                            title: AppLocalizations.of(context)!.scheduleNoAppointmentsTitle,
                            subtitle:
                                AppLocalizations.of(context)!.scheduleNoAppointmentsMessage,
                          );
                        }

                        appointments.sort((a, b) {
                          final aTime =
                              (a.data()
                                      as Map<String, dynamic>)['appointmentAt']
                                  as Timestamp;
                          final bTime =
                              (b.data()
                                      as Map<String, dynamic>)['appointmentAt']
                                  as Timestamp;
                          return aTime.compareTo(bTime);
                        });

                        return ListView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                          physics: const BouncingScrollPhysics(),
                          itemCount: appointments.length,
                          itemBuilder: (context, index) {
                            final doc = appointments[index];
                            final data = doc.data() as Map<String, dynamic>;
                            final timestamp =
                                data['appointmentAt'] as Timestamp;
                            final appointmentTime = timestamp.toDate();
                            final customerName =
                                data['customerName'] ?? AppLocalizations.of(context)!.commonUnknownCustomer;
                            final status = data['status'] ?? 'approved';
                            final bool activeNow = _isNow(appointmentTime);

                            return GestureDetector(
                              onTap: () => _showAppointmentDetails(
                                context,
                                doc,
                              ),
                              child: Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7E6EE).withOpacity(0.78),
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(20.r),
                                    bottomRight: Radius.circular(20.r),
                                    topLeft: Radius.circular(4.r),
                                    bottomLeft: Radius.circular(4.r),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF7B4D5A,
                                      ).withOpacity(activeNow ? 0.08 : 0.03),
                                      blurRadius: activeNow ? 14 : 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(20.r),
                                    bottomRight: Radius.circular(20.r),
                                    topLeft: Radius.circular(4.r),
                                    bottomLeft: Radius.circular(4.r),
                                  ),
                                  child: IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        // Premium Side Identity Ribbon Anchor
                                        Container(
                                          width: 5.w,
                                          color: activeNow
                                              ? const Color(0xFF7B4D5A)
                                              : _getStatusAccentColor(status),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.fromLTRB(
                                              16.w,
                                              16.h,
                                              16.w,
                                              16.h,
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                // Left Axis: Chronological Time Segment
                                                Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      DateFormat(
                                                        'hh:mm',
                                                      ).format(appointmentTime),
                                                      style:
                                                          TextStyle(fontFamily: 'Raleway', 
                                                            fontSize: 20.sp,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: const Color(
                                                              0xFF7B4D5A,
                                                            ),
                                                            letterSpacing: -0.5,
                                                          ),
                                                    ),
                                                    Text(
                                                      DateFormat(
                                                        'a',
                                                      ).format(appointmentTime),
                                                      style:
                                                          TextStyle(fontFamily: 'Raleway', 
                                                            fontSize: 12.sp,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: const Color(
                                                              0xFF7B4D5A,
                                                            ).withOpacity(0.6),
                                                          ),
                                                    ),
                                                    if (activeNow) ...[
                                                      SizedBox(height: 6.h),
                                                      Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 8.w,
                                                              vertical: 2.h,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: const Color(
                                                            0xFF7B4D5A,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                6.r,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          'NOW',
                                                          style:
                                                              TextStyle(fontFamily: 'Raleway', 
                                                                fontSize: 9.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: Colors
                                                                    .white,
                                                                letterSpacing:
                                                                    0.5,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                // Delicate separation line
                                                Container(
                                                  margin: EdgeInsets.symmetric(
                                                    horizontal: 16.w,
                                                    vertical: 4.h,
                                                  ),
                                                  width: 1.w,
                                                  color: const Color(
                                                    0xFFF0C4CA,
                                                  ).withOpacity(0.4),
                                                ),
                                                // Right Axis: core dynamic content values
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              customerName,
                                                              style: TextStyle(fontFamily: 'RocknRollOne', 
                                                                fontSize: 15.sp,
                                                                color:
                                                                    const Color(
                                                                      0xFF7B4D5A,
                                                                    ),
                                                              ),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                          Container(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      10.w,
                                                                  vertical: 4.h,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  _getStatusBadgeColor(
                                                                    status,
                                                                  ),
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    10.r,
                                                                  ),
                                                            ),
                                                            child: Text(
                                                              status
                                                                  .toUpperCase(),
                                                              style: TextStyle(fontFamily: 'Raleway', 
                                                                fontSize: 9.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color:
                                                                    _getStatusTextColor(
                                                                      status,
                                                                    ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      SizedBox(height: 6.h),

                                                      // Safely passing execution handle down to RequestList components logic
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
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
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

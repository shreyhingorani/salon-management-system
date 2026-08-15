import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saloon_app/l10n/app_localizations.dart';
import 'package:saloon_app/widgets/app_background.dart';
import 'package:saloon_app/services/notify_service.dart';
import 'package:saloon_app/screens/penalty_utils.dart';

const Color _primaryText = Color.fromARGB(255, 119, 83, 92);
const Color _dialogBg = Color(0xFFF3E0E8);
const Color _tileBg = Color(0xFFEFD6E0);
const Color _inputFill = Color(0xFFFAE7F8);
const Color _cardBorder = Color(0xFFF0C4CA);
const Color _accentRose = Color.fromARGB(255, 178, 131, 155);
const Color _sheetBg = Color(0xFFF7E6EE);

class RequestList extends StatefulWidget {
  final String initialSection;
  final String? initialStatus;

  const RequestList({
    super.key,
    this.initialSection = 'requests',
    this.initialStatus = 'pending',
  });

  @override
  State<RequestList> createState() => _RequestListState();
}

class _RequestListState extends State<RequestList> {
  final TextEditingController rescheduledMessage = TextEditingController();
  late String selectedSection;
  late String? selectedStatus;
  final Set<String> _processingAppointments = {};
  Future<void> _markCompleted({
    required DocumentReference appointmentRef,
  }) async {
    await appointmentRef.update({
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _markAbsent({
    required DocumentReference appointmentRef,
    required String userId,
  }) async {
    final userRef = FirebaseFirestore.instance.collection('users').doc(userId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final userSnap = await transaction.get(userRef);

      final userData = userSnap.data() as Map<String, dynamic>? ?? {};

      final int currentPoints =
          (userData['penaltyPoints'] as num?)?.toInt() ?? 0;

      final int newPoints = currentPoints + noShowPenalty;

      final DateTime? calculatedBlockedUntil = calculateBlockedUntil(newPoints);

      final DateTime? existingBlockedUntil =
          (userData['blockedUntil'] as Timestamp?)?.toDate();

      DateTime? finalBlockedUntil = existingBlockedUntil;

      if (calculatedBlockedUntil != null &&
          (existingBlockedUntil == null ||
              calculatedBlockedUntil.isAfter(existingBlockedUntil))) {
        finalBlockedUntil = calculatedBlockedUntil;
      }

      transaction.update(appointmentRef, {
        'status': 'absent',
        'absentAt': FieldValue.serverTimestamp(),
      });

      transaction.set(userRef, {
        'penaltyPoints': newPoints,
        'lastPenaltyAt': FieldValue.serverTimestamp(),
        if (finalBlockedUntil != null)
          'blockedUntil': Timestamp.fromDate(finalBlockedUntil),
      }, SetOptions(merge: true));
    });
  }

  @override
  void initState() {
    super.initState();
    selectedSection = widget.initialSection;
    selectedStatus = widget.initialStatus;
  }

  Color statusColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFF3D9B8); // soft peach
      case 'approved':
        return const Color(0xFFCFE3D4); // soft sage
      case 'rejected':
        return const Color(0xFFDECBE2); // soft lavender
      case 'absent':
        return const Color(0xFFC9D9EC); // soft periwinkle
      case 'cancelled':
        return const Color(0xFFE9C7CD); // soft dusty red
      case 'completed':
        return const Color(0xFFDAD3D6); // soft taupe
      case 'rescheduling':
        return const Color(0xFFEEE3AF); // soft honey
      default:
        return _tileBg;
    }
  }

  Color statusTextColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFF9B6B33);
      case 'approved':
        return const Color(0xFF4C7A5A);
      case 'rejected':
        return const Color(0xFF7B5A87);
      case 'absent':
        return const Color(0xFF4B6C93);
      case 'cancelled':
        return const Color(0xFF9C4F58);
      case 'completed':
        return const Color(0xFF6B6265);
      case 'rescheduling':
        return const Color(0xFF8C7A2E);
      default:
        return _primaryText;
    }
  }

  bool get _isRecordsSection => selectedSection == 'records';
  bool get _isScheduledSection => selectedSection == 'scheduled';
  bool get _isRequestsSection => selectedSection == 'requests';

  bool _isRecordStatus(String status) {
    return status == 'completed' ||
        status == 'absent' ||
        status == 'cancelled' ||
        status == 'rejected';
  }

  bool _isRequestStatus(String status) {
    return status == 'pending' || status == 'rescheduling';
  }

  bool _shouldShowForRequests(Map<String, dynamic> data) {
    final status = data['status'] as String?;
    if (status == null || !_isRequestStatus(status)) {
      return false;
    }
    if (selectedStatus == null) {
      return true;
    }
    return status == selectedStatus;
  }

  bool _shouldShowScheduled(Map<String, dynamic> data) {
    final status = data['status'] as String?;
    return status == 'approved' || status == 'completed' || status == 'absent';
  }

  bool _shouldShowForRecords(Map<String, dynamic> data) {
    final status = data['status'] as String?;
    if (status == null || !_isRecordStatus(status)) {
      return false;
    }
    if (selectedStatus == null) {
      return true;
    }
    return status == selectedStatus;
  }

  List<QueryDocumentSnapshot> _filterAppointments(
    List<QueryDocumentSnapshot> docs,
  ) {
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      if (_isRequestsSection) return _shouldShowForRequests(data);
      if (_isScheduledSection) return _shouldShowScheduled(data);
      if (_isRecordsSection) return _shouldShowForRecords(data);
      return false;
    }).toList();
  }

  @override
  void dispose() {
    rescheduledMessage.dispose();
    super.dispose();
  }

  Widget _sectionChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final locale = Localizations.localeOf(context);
    final isMacedonian = locale.languageCode == 'mk';
    return ChoiceChip(
      side: BorderSide.none,
      showCheckmark: false,
      backgroundColor: _tileBg,
      selectedColor: _accentRose,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'RocknRollOne',
          letterSpacing: isMacedonian ? -4 : 0,
          fontSize: 16.sp,
          color: selected ? Colors.white : _primaryText,
        ),
      ),
      selected: selected,
      onSelected: (value) {
        if (!value) return;
        onTap();
      },
    );
  }

  Widget _statusChip({required String label, required String statusKey}) {
    final bool selected = selectedStatus == statusKey;
    final Color base = statusColor(statusKey);
    final Color textColor = statusTextColor(statusKey);
    return ChoiceChip(
      side: BorderSide(
        color: selected ? textColor.withOpacity(0.4) : Colors.transparent,
        width: 1.w,
      ),
      showCheckmark: false,
      backgroundColor: base.withOpacity(0.55),
      selectedColor: base,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Overpass',
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      onSelected: (value) {
        if (!value) return;
        setState(() {
          selectedStatus = statusKey;
        });
      },
      selected: selected,
    );
  }

  Widget _emptyState(String message) {
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    return Padding(
      padding: EdgeInsets.only(top: 140.h),
      child: Column(
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(color: _tileBg, shape: BoxShape.circle),
            child: Icon(
              Icons.event_note_outlined,
              size: 36.sp,
              color: _accentRose,
            ),
          ),
          SizedBox(height: 18.h),
          Text(
            message,
            style: TextStyle(
              fontFamily: 'RocknRollOne',
              wordSpacing: isMacedonian ? 4 : 0,
              letterSpacing: isMacedonian ? -4 : 0,
              fontSize: 18.sp,
              color: _primaryText,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            AppLocalizations.of(context)!.reqListNothingToShow,
            style: TextStyle(
              fontFamily: 'Overpass',
              fontSize: 13.sp,
              color: _primaryText.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final isMacedonian = Localizations.localeOf(context).languageCode == 'mk';
    final dancingFont = isMacedonian
        ? TextStyle(fontFamily: 'MarckScript')
        : TextStyle(fontFamily: 'DancingScript');
    final rockFont = isMacedonian
        ? TextStyle(fontFamily: 'Comfortaa', fontWeight: FontWeight.bold)
        : TextStyle(fontFamily: 'RocknRollOne');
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
        title: Padding(
          padding: EdgeInsetsGeometry.only(bottom: 10.h),
          child: Text(
            AppLocalizations.of(context)!.reqListAppointments,
            style: dancingFont.copyWith(
              fontSize: 35.sp,
              fontWeight: isMacedonian ? FontWeight.w500 : FontWeight.bold,
              color: _primaryText,
            ),
          ),
        ),
        actions: [],
      ),
      body: AppBackground(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsGeometry.only(
                top: 12.h,
                left: 16.w,
                bottom: 10.h,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _sectionChip(
                      label: AppLocalizations.of(context)!.reqListRequests,
                      selected: selectedSection == 'requests',
                      onTap: () {
                        setState(() {
                          selectedSection = 'requests';
                          selectedStatus = 'pending';
                        });
                      },
                    ),
                    SizedBox(width: 10.w),
                    _sectionChip(
                      label: AppLocalizations.of(context)!.reqListScheduled,
                      selected: selectedSection == 'scheduled',
                      onTap: () {
                        setState(() {
                          selectedSection = 'scheduled';
                          selectedStatus = null;
                        });
                      },
                    ),
                    SizedBox(width: 10.w),
                    _sectionChip(
                      label: AppLocalizations.of(context)!.reqListRecords,
                      selected: selectedSection == 'records',
                      onTap: () {
                        setState(() {
                          selectedSection = 'records';
                          selectedStatus = 'completed';
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            selectedSection == 'requests'
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: EdgeInsetsGeometry.symmetric(horizontal: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8.w,
                          children: [
                            _statusChip(
                              label: AppLocalizations.of(
                                context,
                              )!.statusPending,
                              statusKey: 'pending',
                            ),
                            _statusChip(
                              label: AppLocalizations.of(
                                context,
                              )!.statusRescheduling,
                              statusKey: 'rescheduling',
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox(),
            selectedSection == 'records'
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: EdgeInsetsGeometry.symmetric(horizontal: 20.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8.w,
                          children: [
                            _statusChip(
                              label: AppLocalizations.of(
                                context,
                              )!.statusCompleted,
                              statusKey: 'completed',
                            ),
                            _statusChip(
                              label: AppLocalizations.of(context)!.statusAbsent,
                              statusKey: 'absent',
                            ),
                            _statusChip(
                              label: AppLocalizations.of(
                                context,
                              )!.statusCancelled,
                              statusKey: 'cancelled',
                            ),
                            _statusChip(
                              label: AppLocalizations.of(
                                context,
                              )!.statusRejected,
                              statusKey: 'rejected',
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox(),
            SizedBox(height: 4.h),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('appointments')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, appoSnap) {
                  if (appoSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!appoSnap.hasData || appoSnap.data!.docs.isEmpty) {
                    return _emptyState(
                      AppLocalizations.of(context)!.reqListNoAppointmentsYet,
                    );
                  }
                  if (appoSnap.hasError) {
                    debugPrint(
                      'Admin appointment stream error: ${appoSnap.error}',
                    );

                    return _emptyState(
                      'Could not load appointments: ${appoSnap.error}',
                    );
                  }
                  final docs = appoSnap.data!.docs;
                  final List<QueryDocumentSnapshot> visibleDocs =
                      _filterAppointments(docs);
                  if (visibleDocs.isEmpty) {
                    final String emptyMessage = _isRequestsSection
                        ? AppLocalizations.of(context)!.reqListNoRequests
                        : _isScheduledSection
                        ? AppLocalizations.of(
                            context,
                          )!.reqListNoScheduledAppointments
                        : AppLocalizations.of(context)!.reqListNoRecordsFound;
                    return _emptyState(emptyMessage);
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    itemCount: visibleDocs.length,
                    itemBuilder: (context, index) {
                      final appoDoc =
                          visibleDocs[index].data() as Map<String, dynamic>;
                      final DateTime dt =
                          (appoDoc['appointmentAt'] as Timestamp).toDate();
                      final TimeOfDay time = TimeOfDay.fromDateTime(dt);
                      final String userId = appoDoc['userId'];
                      final String status = appoDoc['status'];
                      final String userName =
                          appoDoc['customerName'] ??
                          AppLocalizations.of(context)!.commonUnknownCustomer;
                      final Color badgeColor = statusColor(status);
                      final Color badgeTextColor = statusTextColor(status);
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18.r),
                            onTap: () async {
                              final Map<String, dynamic> cart =
                                  appoDoc['cartSnapshot']
                                      as Map<String, dynamic>;

                              final List<String> itemPaths = cart.values
                                  .map<String>((e) => e['itemPath'] as String)
                                  .toList();
                              final items = await Future.wait(
                                itemPaths.map(
                                  (path) => FirebaseFirestore.instance
                                      .doc(path)
                                      .get(),
                                ),
                              );
                              if (!mounted) return;
                              final bool isPending = status == 'pending';
                              final bool isApproved = status == 'approved';
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) {
                                  return Container(
                                    padding: EdgeInsets.only(
                                      left: 16.w,
                                      right: 16.w,
                                      top: 20.h,
                                      bottom:
                                          MediaQuery.of(
                                            context,
                                          ).viewInsets.bottom +
                                          20.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _sheetBg,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(28.r),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Drag handle
                                        Center(
                                          child: Container(
                                            width: 40.w,
                                            height: 4.h,
                                            decoration: BoxDecoration(
                                              color: _accentRose,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                          ),
                                        ),

                                        SizedBox(height: 18.h),

                                        // Customer name
                                        Text(
                                          userName,
                                          style: dancingFont.copyWith(
                                            fontSize: 30.sp,
                                            fontWeight: isMacedonian
                                                ? FontWeight.w500
                                                : FontWeight.bold,
                                            color: _primaryText,
                                          ),
                                        ),

                                        SizedBox(height: 6.h),

                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.reqListRequestedServices,
                                          style: TextStyle(
                                            fontFamily: 'Overpass',
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: _primaryText.withOpacity(
                                              0.7,
                                            ),
                                          ),
                                        ),

                                        SizedBox(height: 10.h),

                                        // Services card
                                        Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(14.w),
                                          decoration: BoxDecoration(
                                            color: _dialogBg,
                                            borderRadius: BorderRadius.circular(
                                              16.r,
                                            ),
                                            border: Border.all(
                                              color: _cardBorder,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: List.generate(
                                              items.length,
                                              (index) {
                                                final itemData =
                                                    items[index].data()
                                                        as Map<String, dynamic>;
                                                final cartItem = cart.values
                                                    .elementAt(index);
                                                final optionIndex =
                                                    cartItem['optionIndex'];

                                                final name = optionIndex == null
                                                    ? itemData['name']
                                                    : '${itemData['name']} • ${itemData['options'][optionIndex]['key']}';

                                                return Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    vertical: 4.h,
                                                  ),
                                                  child: Text(
                                                    '- $name',
                                                    style: TextStyle(
                                                      fontFamily: 'Overpass',
                                                      fontSize: 15.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: _primaryText,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),

                                        SizedBox(height: 16.h),

                                        // Meta info
                                        Row(
                                          children: [
                                            Text(
                                              "${AppLocalizations.of(context)!.commonTotal}:",
                                              style: TextStyle(
                                                fontFamily: 'Overpass',
                                                fontSize: 14.sp,
                                                color: _primaryText.withOpacity(
                                                  0.75,
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 6.w),
                                            Builder(
                                              builder: (context) {
                                                final totalPrice = items
                                                    .asMap()
                                                    .entries
                                                    .fold<double>(0.0, (
                                                      sum,
                                                      entry,
                                                    ) {
                                                      final itemData =
                                                          entry.value.data()
                                                              as Map<
                                                                String,
                                                                dynamic
                                                              >;
                                                      final cartItem = cart
                                                          .values
                                                          .elementAt(entry.key);
                                                      final optionIndex =
                                                          cartItem['optionIndex']
                                                              as int?;
                                                      final dynamic price =
                                                          optionIndex == null
                                                          ? itemData['price']
                                                          : itemData['options'][optionIndex]['price'];
                                                      if (price is num) {
                                                        return sum +
                                                            price.toDouble();
                                                      }
                                                      if (price is String) {
                                                        return sum +
                                                            (double.tryParse(
                                                                  price,
                                                                ) ??
                                                                0.0);
                                                      }
                                                      return sum;
                                                    });
                                                final priceText = totalPrice > 0
                                                    ? '${totalPrice.toStringAsFixed(2)}'
                                                    : AppLocalizations.of(
                                                        context,
                                                      )!.commonNotAvailable;
                                                return Text(
                                                  priceText,
                                                  style: TextStyle(
                                                    fontFamily: 'Raleway',
                                                    fontSize: 15.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: _primaryText,
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),

                                        SizedBox(height: 24.h),

                                        if (isPending)
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Flexible(
                                                flex: 2,
                                                child: OutlinedButton(
                                                  onPressed: () async {
                                                    final sheetContext =
                                                        context;
                                                    final confirmed = await showDialog<bool>(
                                                      context: context,
                                                      builder: (dialogContext) {
                                                        return AlertDialog(
                                                          backgroundColor:
                                                              _dialogBg,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  20.r,
                                                                ),
                                                          ),
                                                          title: Text(
                                                            AppLocalizations.of(
                                                              context,
                                                            )!.reqListRejectAppointmentTitle,
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'RocknRollOne',
                                                              color:
                                                                  _primaryText,
                                                              fontSize: 19.sp,
                                                            ),
                                                          ),
                                                          content: Text(
                                                            AppLocalizations.of(
                                                              context,
                                                            )!.reqListRejectAppointmentConfirm,
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'Overpass',
                                                              color:
                                                                  _primaryText,
                                                              fontSize: 15.sp,
                                                            ),
                                                          ),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                    dialogContext,
                                                                    false,
                                                                  ),
                                                              child: Text(
                                                                AppLocalizations.of(
                                                                  context,
                                                                )!.commonCancel,
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      'Overpass',
                                                                  color:
                                                                      _primaryText,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                              ),
                                                            ),
                                                            ElevatedButton(
                                                              style: ElevatedButton.styleFrom(
                                                                backgroundColor:
                                                                    Colors.red
                                                                        .withOpacity(
                                                                          0.75,
                                                                        ),
                                                              ),
                                                              onPressed: () =>
                                                                  Navigator.pop(
                                                                    dialogContext,
                                                                    true,
                                                                  ),
                                                              child: Text(
                                                                AppLocalizations.of(
                                                                  context,
                                                                )!.actionReject,
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      'Overpass',
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    );

                                                    if (confirmed != true)
                                                      return;

                                                    final apptId =
                                                        visibleDocs[index].id;
                                                    if (_processingAppointments
                                                        .contains(apptId))
                                                      return;
                                                    setState(() {
                                                      _processingAppointments
                                                          .add(apptId);
                                                    });

                                                    try {
                                                      await FirebaseFirestore
                                                          .instance
                                                          .collection(
                                                            'appointments',
                                                          )
                                                          .doc(apptId)
                                                          .update({
                                                            'status':
                                                                'rejected',
                                                            'rejectedAt':
                                                                FieldValue.serverTimestamp(),
                                                          });

                                                      await notifyBackend(
                                                        appointmentId: apptId,
                                                        action: 'rejected',
                                                      );

                                                      if (mounted)
                                                        Navigator.pop(
                                                          sheetContext,
                                                        );
                                                    } catch (e, stackTrace) {
                                                      debugPrint(
                                                        'Reject failed: $e',
                                                      );
                                                      debugPrintStack(
                                                        stackTrace: stackTrace,
                                                      );
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          const SnackBar(
                                                            content: Text(
                                                              'Could not reject appointment.',
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    } finally {
                                                      if (mounted) {
                                                        setState(() {
                                                          _processingAppointments
                                                              .remove(apptId);
                                                        });
                                                      }
                                                    }
                                                  },
                                                  style: OutlinedButton.styleFrom(
                                                    side: BorderSide(
                                                      color: _primaryText,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14.r,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.actionReject,
                                                    style: TextStyle(
                                                      fontFamily: 'Overpass',
                                                      fontSize: 10.sp,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: _primaryText,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                              Flexible(
                                                flex: 3,
                                                child: OutlinedButton(
                                                  onPressed: () {
                                                    final sheetContext =
                                                        context;
                                                    showDialog(
                                                      context: context,
                                                      barrierDismissible: false,
                                                      builder: (context) {
                                                        return AlertDialog(
                                                          backgroundColor:
                                                              _dialogBg,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  20.sp,
                                                                ),
                                                          ),
                                                          title: Text(
                                                            AppLocalizations.of(
                                                              context,
                                                            )!.reqListWantToRescheduleTitle,
                                                            style: rockFont.copyWith(
                                                              fontSize:
                                                                  isMacedonian
                                                                  ? 18.sp
                                                                  : 20.sp,
                                                              color:
                                                                  _primaryText,
                                                            ),
                                                          ),
                                                          content: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              TextField(
                                                                controller:
                                                                    rescheduledMessage,
                                                                maxLines: 4,
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      'Overpass',
                                                                  color:
                                                                      _primaryText,
                                                                ),
                                                                decoration: InputDecoration(
                                                                  filled: true,
                                                                  fillColor:
                                                                      _inputFill,
                                                                  border: OutlineInputBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          14.r,
                                                                        ),
                                                                    borderSide:
                                                                        BorderSide
                                                                            .none,
                                                                  ),
                                                                  hintStyle: TextStyle(
                                                                    fontFamily:
                                                                        'Overpass',
                                                                    fontSize:
                                                                        12.sp,
                                                                    color: _primaryText
                                                                        .withOpacity(
                                                                          0.6,
                                                                        ),
                                                                  ),
                                                                  hintText:
                                                                      AppLocalizations.of(
                                                                        context,
                                                                      )!.reqListRescheduleHint,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                height: 15.h,
                                                              ),
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  Expanded(
                                                                    child: OutlinedButton(
                                                                      onPressed: () {
                                                                        rescheduledMessage
                                                                            .clear();
                                                                        Navigator.of(
                                                                          context,
                                                                        ).pop();
                                                                      },
                                                                      style: OutlinedButton.styleFrom(
                                                                        side: BorderSide(
                                                                          color:
                                                                              _primaryText,
                                                                        ),
                                                                        shape: RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(
                                                                            14.r,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      child: Text(
                                                                        AppLocalizations.of(
                                                                          context,
                                                                        )!.commonCancel,
                                                                        style: TextStyle(
                                                                          fontFamily:
                                                                              'Overpass',
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color:
                                                                              _primaryText,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 10.w,
                                                                  ),
                                                                  Expanded(
                                                                    child: ElevatedButton(
                                                                      onPressed: () async {
                                                                        final dialogContext =
                                                                            context;
                                                                        await FirebaseFirestore
                                                                            .instance
                                                                            .collection(
                                                                              'appointments',
                                                                            )
                                                                            .doc(
                                                                              visibleDocs[index].id,
                                                                            )
                                                                            .update({
                                                                              'status': 'rescheduling',
                                                                              'rescheduleRequestMessage': rescheduledMessage.text,
                                                                            });

                                                                        await notifyBackend(
                                                                          appointmentId:
                                                                              visibleDocs[index].id,
                                                                          action:
                                                                              'rescheduling',
                                                                        );

                                                                        rescheduledMessage
                                                                            .clear();
                                                                        Navigator.pop(
                                                                          dialogContext,
                                                                        );
                                                                        Navigator.pop(
                                                                          sheetContext,
                                                                        );
                                                                      },
                                                                      style: ElevatedButton.styleFrom(
                                                                        backgroundColor:
                                                                            _accentRose,
                                                                        shape: RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(
                                                                            14.r,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      child: Text(
                                                                        AppLocalizations.of(
                                                                          context,
                                                                        )!.commonSend,
                                                                        style: TextStyle(
                                                                          fontFamily:
                                                                              'Overpass',
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color:
                                                                              Colors.white,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  },
                                                  style: OutlinedButton.styleFrom(
                                                    side: BorderSide(
                                                      color: _primaryText,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14.r,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.actionReschedule,
                                                    style: TextStyle(
                                                      fontFamily: 'Overpass',
                                                      fontSize: 10.sp,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: _primaryText,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                              Flexible(
                                                flex: 2,
                                                child: ElevatedButton(
                                                  onPressed: () async {
                                                    final apptId =
                                                        visibleDocs[index].id;
                                                    if (_processingAppointments
                                                        .contains(apptId))
                                                      return;
                                                    setState(() {
                                                      _processingAppointments
                                                          .add(apptId);
                                                    });

                                                    try {
                                                      await FirebaseFirestore
                                                          .instance
                                                          .collection(
                                                            'appointments',
                                                          )
                                                          .doc(apptId)
                                                          .update({
                                                            'status':
                                                                'approved',
                                                            'approvedAt':
                                                                FieldValue.serverTimestamp(),
                                                          });

                                                      await notifyBackend(
                                                        appointmentId: apptId,
                                                        action: 'approved',
                                                      );

                                                      if (mounted)
                                                        Navigator.pop(context);
                                                    } catch (e, stackTrace) {
                                                      debugPrint(
                                                        'Approve failed: $e',
                                                      );
                                                      debugPrintStack(
                                                        stackTrace: stackTrace,
                                                      );
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          const SnackBar(
                                                            content: Text(
                                                              'Could not approve appointment.',
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    } finally {
                                                      if (mounted) {
                                                        setState(() {
                                                          _processingAppointments
                                                              .remove(apptId);
                                                        });
                                                      }
                                                    }
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        _accentRose,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14.r,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.actionApprove,
                                                    style: TextStyle(
                                                      fontFamily: 'Overpass',
                                                      fontSize: 10.sp,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        else if (isApproved &&
                                            DateTime.now().isBefore(
                                              dt.add(
                                                const Duration(minutes: 15),
                                              ),
                                            ))
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: () {
                                                    final sheetContext =
                                                        context;

                                                    showDialog(
                                                      context: context,
                                                      barrierDismissible: false,
                                                      builder: (context) {
                                                        return AlertDialog(
                                                          backgroundColor:
                                                              _dialogBg,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  20.sp,
                                                                ),
                                                          ),
                                                          title: Text(
                                                            AppLocalizations.of(
                                                              context,
                                                            )!.reqListWantToRescheduleTitle,
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'RocknRollOne',
                                                              fontSize: 20.sp,
                                                              color:
                                                                  _primaryText,
                                                            ),
                                                          ),
                                                          content: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              TextField(
                                                                controller:
                                                                    rescheduledMessage,
                                                                maxLines: 4,
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      'Overpass',
                                                                  color:
                                                                      _primaryText,
                                                                ),
                                                                decoration: InputDecoration(
                                                                  filled: true,
                                                                  fillColor:
                                                                      _inputFill,
                                                                  border: OutlineInputBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          14.r,
                                                                        ),
                                                                    borderSide:
                                                                        BorderSide
                                                                            .none,
                                                                  ),
                                                                  hintStyle: TextStyle(
                                                                    fontFamily:
                                                                        'Overpass',
                                                                    fontSize:
                                                                        12.sp,
                                                                    color: _primaryText
                                                                        .withOpacity(
                                                                          0.6,
                                                                        ),
                                                                  ),
                                                                  hintText:
                                                                      AppLocalizations.of(
                                                                        context,
                                                                      )!.reqListRescheduleHint,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                height: 15.h,
                                                              ),
                                                              Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  Expanded(
                                                                    child: OutlinedButton(
                                                                      onPressed: () {
                                                                        rescheduledMessage
                                                                            .clear();
                                                                        Navigator.of(
                                                                          context,
                                                                        ).pop();
                                                                      },
                                                                      style: OutlinedButton.styleFrom(
                                                                        side: BorderSide(
                                                                          color:
                                                                              _primaryText,
                                                                        ),
                                                                        shape: RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(
                                                                            14.r,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      child: Text(
                                                                        AppLocalizations.of(
                                                                          context,
                                                                        )!.commonCancel,
                                                                        style: TextStyle(
                                                                          fontFamily:
                                                                              'Overpass',
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color:
                                                                              _primaryText,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 10.w,
                                                                  ),
                                                                  Expanded(
                                                                    child: ElevatedButton(
                                                                      onPressed: () async {
                                                                        final dialogContext =
                                                                            context;

                                                                        await FirebaseFirestore
                                                                            .instance
                                                                            .collection(
                                                                              'appointments',
                                                                            )
                                                                            .doc(
                                                                              visibleDocs[index].id,
                                                                            )
                                                                            .update({
                                                                              'status': 'rescheduling',
                                                                              'rescheduleRequestMessage': rescheduledMessage.text,
                                                                            });

                                                                        await notifyBackend(
                                                                          appointmentId:
                                                                              visibleDocs[index].id,
                                                                          action:
                                                                              'rescheduling',
                                                                        );

                                                                        rescheduledMessage
                                                                            .clear();

                                                                        Navigator.pop(
                                                                          dialogContext,
                                                                        );
                                                                        Navigator.pop(
                                                                          sheetContext,
                                                                        );
                                                                      },
                                                                      style: ElevatedButton.styleFrom(
                                                                        backgroundColor:
                                                                            _accentRose,
                                                                        shape: RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.circular(
                                                                            14.r,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      child: Text(
                                                                        AppLocalizations.of(
                                                                          context,
                                                                        )!.commonSend,
                                                                        style: TextStyle(
                                                                          fontFamily:
                                                                              'Overpass',
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color:
                                                                              Colors.white,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  },
                                                  style: OutlinedButton.styleFrom(
                                                    side: BorderSide(
                                                      color: _primaryText,
                                                    ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            14.r,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    AppLocalizations.of(
                                                      context,
                                                    )!.actionReschedule,
                                                    style: TextStyle(
                                                      fontFamily: 'Overpass',
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: _primaryText,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        else if (isApproved &&
                                            dt.isBefore(DateTime.now()))
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Builder(
                                                  builder: (context) {
                                                    final apptId =
                                                        visibleDocs[index].id;
                                                    final processing =
                                                        _processingAppointments
                                                            .contains(apptId);

                                                    if (processing) {
                                                      return SizedBox(
                                                        height: 48.h,
                                                        child: Center(
                                                          child: SizedBox(
                                                            width: 24.w,
                                                            height: 24.w,
                                                            child: CircularProgressIndicator(
                                                              color:
                                                                  const Color(
                                                                    0xFF7B4D5A,
                                                                  ),
                                                            ),
                                                          ),
                                                        ),
                                                      );
                                                    }

                                                    return OutlinedButton(
                                                      onPressed: () async {
                                                        if (_processingAppointments
                                                            .contains(apptId))
                                                          return;
                                                        setState(() {
                                                          _processingAppointments
                                                              .add(apptId);
                                                        });
                                                        try {
                                                          await _markCompleted(
                                                            appointmentRef:
                                                                visibleDocs[index]
                                                                    .reference,
                                                          );

                                                          if (mounted)
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                        } catch (e, st) {
                                                          debugPrint(
                                                            'Complete failed: $e',
                                                          );
                                                          debugPrintStack(
                                                            stackTrace: st,
                                                          );
                                                          if (mounted) {
                                                            ScaffoldMessenger.of(
                                                              context,
                                                            ).showSnackBar(
                                                              const SnackBar(
                                                                content: Text(
                                                                  'Could not mark appointment completed.',
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        } finally {
                                                          if (mounted) {
                                                            setState(() {
                                                              _processingAppointments
                                                                  .remove(
                                                                    apptId,
                                                                  );
                                                            });
                                                          }
                                                        }
                                                      },
                                                      style: OutlinedButton.styleFrom(
                                                        side: BorderSide(
                                                          color: _primaryText,
                                                        ),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                14.r,
                                                              ),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        AppLocalizations.of(
                                                          context,
                                                        )!.actionComplete,
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'Overpass',
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: _primaryText,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                              Expanded(
                                                child: Builder(
                                                  builder: (context) {
                                                    final apptId =
                                                        visibleDocs[index].id;
                                                    final processing =
                                                        _processingAppointments
                                                            .contains(apptId);

                                                    if (processing) {
                                                      return const SizedBox.shrink();
                                                    }

                                                    return OutlinedButton(
                                                      onPressed: () async {
                                                        if (_processingAppointments
                                                            .contains(apptId))
                                                          return;
                                                        setState(() {
                                                          _processingAppointments
                                                              .add(apptId);
                                                        });
                                                        try {
                                                          await _markAbsent(
                                                            appointmentRef:
                                                                visibleDocs[index]
                                                                    .reference,
                                                            userId: userId,
                                                          );

                                                          if (mounted)
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                        } catch (e, st) {
                                                          debugPrint(
                                                            'Mark absent failed: $e',
                                                          );
                                                          debugPrintStack(
                                                            stackTrace: st,
                                                          );
                                                          if (mounted) {
                                                            ScaffoldMessenger.of(
                                                              context,
                                                            ).showSnackBar(
                                                              const SnackBar(
                                                                content: Text(
                                                                  'Could not mark appointment absent.',
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        } finally {
                                                          if (mounted) {
                                                            setState(() {
                                                              _processingAppointments
                                                                  .remove(
                                                                    apptId,
                                                                  );
                                                            });
                                                          }
                                                        }
                                                      },
                                                      style: OutlinedButton.styleFrom(
                                                        side: BorderSide(
                                                          color: _primaryText,
                                                        ),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                14.r,
                                                              ),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        AppLocalizations.of(
                                                          context,
                                                        )!.statusAbsent,
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'Overpass',
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: _primaryText,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                            ],
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                              decoration: BoxDecoration(
                                color: _tileBg,
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: _cardBorder,
                                  width: 1.1.w,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Left accent bar in status color
                                  Container(
                                    width: 4.w,
                                    height: 44.h,
                                    margin: EdgeInsets.only(
                                      right: 12.w,
                                      top: 2.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeColor,
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                userName,
                                                style: rockFont.copyWith(
                                                  fontSize: 17.sp,
                                                  color: _primaryText,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 6.h),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today_outlined,
                                              size: 13.sp,
                                              color: _primaryText.withOpacity(
                                                0.6,
                                              ),
                                            ),
                                            SizedBox(width: 5.w),
                                            Text(
                                              '${dt.day}/${dt.month}/${dt.year} • ${time.format(context)}',
                                              style: TextStyle(
                                                fontFamily: 'Raleway',
                                                fontSize: 13.sp,
                                                color: _primaryText.withOpacity(
                                                  0.75,
                                                ),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        // NEW
                                        if (selectedSection == 'scheduled' &&
                                            (status == 'completed' ||
                                                status == 'absent' ||
                                                (status == 'approved' &&
                                                    dt.isBefore(
                                                      DateTime.now(),
                                                    ))))
                                          Padding(
                                            padding: EdgeInsets.only(top: 12.h),
                                            child: Builder(
                                              builder: (context) {
                                                final apptId =
                                                    visibleDocs[index].id;
                                                final processing =
                                                    _processingAppointments
                                                        .contains(apptId);
                                                if (status == 'completed' ||
                                                    status == 'absent') {
                                                  final bool isCompleted =
                                                      status == 'completed';
                                                  return Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 12.w,
                                                          vertical: 8.h,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: isCompleted
                                                          ? const Color(
                                                              0xFFCFE3D4,
                                                            )
                                                          : const Color(
                                                              0xFFE9C7CD,
                                                            ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12.r,
                                                          ),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Icon(
                                                          isCompleted
                                                              ? Icons
                                                                    .check_circle_outline
                                                              : Icons
                                                                    .cancel_outlined,
                                                          size: 16.sp,
                                                          color: isCompleted
                                                              ? const Color(
                                                                  0xFF4C7A5A,
                                                                )
                                                              : const Color(
                                                                  0xFF9C4F58,
                                                                ),
                                                        ),
                                                        SizedBox(width: 6.w),
                                                        Text(
                                                          isCompleted
                                                              ? AppLocalizations.of(
                                                                  context,
                                                                )!.statusCompleted
                                                              : AppLocalizations.of(
                                                                  context,
                                                                )!.statusAbsent,
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Overpass',
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 13.sp,
                                                            color: isCompleted
                                                                ? const Color(
                                                                    0xFF4C7A5A,
                                                                  )
                                                                : const Color(
                                                                    0xFF9C4F58,
                                                                  ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }
                                                if (processing) {
                                                  return SizedBox(
                                                    height: 48.h,
                                                    child: Center(
                                                      child: SizedBox(
                                                        width: 24.w,
                                                        height: 24.w,
                                                        child:
                                                            CircularProgressIndicator(
                                                              color:
                                                                  const Color(
                                                                    0xFF7B4D5A,
                                                                  ),
                                                            ),
                                                      ),
                                                    ),
                                                  );
                                                }

                                                return Row(
                                                  children: [
                                                    Expanded(
                                                      child: ElevatedButton(
                                                        onPressed: () async {
                                                          if (_processingAppointments
                                                              .contains(apptId))
                                                            return;
                                                          setState(() {
                                                            _processingAppointments
                                                                .add(apptId);
                                                          });
                                                          try {
                                                            await _markCompleted(
                                                              appointmentRef:
                                                                  visibleDocs[index]
                                                                      .reference,
                                                            );

                                                            if (mounted) {
                                                              setState(() {});
                                                            }
                                                          } catch (
                                                            e,
                                                            stackTrace
                                                          ) {
                                                            debugPrint(
                                                              'Complete appointment failed: $e',
                                                            );
                                                            debugPrintStack(
                                                              stackTrace:
                                                                  stackTrace,
                                                            );

                                                            if (mounted) {
                                                              ScaffoldMessenger.of(
                                                                context,
                                                              ).showSnackBar(
                                                                const SnackBar(
                                                                  content: Text(
                                                                    'Could not mark appointment completed.',
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                          } finally {
                                                            if (mounted) {
                                                              setState(() {
                                                                _processingAppointments
                                                                    .remove(
                                                                      apptId,
                                                                    );
                                                              });
                                                            }
                                                          }
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              const Color(
                                                                0xFFCFE3D4,
                                                              ),
                                                          elevation: 0,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12.r,
                                                                ),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          AppLocalizations.of(
                                                            context,
                                                          )!.statusCompleted,
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Overpass',
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 13.sp,
                                                            color: const Color(
                                                              0xFF4C7A5A,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 8.w),
                                                    Expanded(
                                                      child: ElevatedButton(
                                                        onPressed: () async {
                                                          if (_processingAppointments
                                                              .contains(apptId))
                                                            return;
                                                          setState(() {
                                                            _processingAppointments
                                                                .add(apptId);
                                                          });
                                                          try {
                                                            await _markAbsent(
                                                              appointmentRef:
                                                                  visibleDocs[index]
                                                                      .reference,
                                                              userId: userId,
                                                            );

                                                            if (mounted) {
                                                              setState(() {});
                                                            }
                                                          } catch (
                                                            e,
                                                            stackTrace
                                                          ) {
                                                            debugPrint(
                                                              'Mark absent failed: $e',
                                                            );
                                                            debugPrintStack(
                                                              stackTrace:
                                                                  stackTrace,
                                                            );

                                                            if (mounted) {
                                                              ScaffoldMessenger.of(
                                                                context,
                                                              ).showSnackBar(
                                                                const SnackBar(
                                                                  content: Text(
                                                                    'Could not mark appointment absent.',
                                                                  ),
                                                                ),
                                                              );
                                                            }
                                                          } finally {
                                                            if (mounted) {
                                                              setState(() {
                                                                _processingAppointments
                                                                    .remove(
                                                                      apptId,
                                                                    );
                                                              });
                                                            }
                                                          }
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              const Color(
                                                                0xFFE9C7CD,
                                                              ),
                                                          elevation: 0,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12.r,
                                                                ),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          AppLocalizations.of(
                                                            context,
                                                          )!.statusAbsent,
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Overpass',
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 13.sp,
                                                            color: const Color(
                                                              0xFF9C4F58,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                      ],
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
        ),
      ),
    );
  }
}

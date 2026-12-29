// import 'package:mazhar_client/brand.dart';

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';

// class GraceCustomersDetails extends StatefulWidget {
//   final String customerId;
//   final String sourceCollection; // 👈 جديد

//   const GraceCustomersDetails({
//     super.key,
//     required this.customerId,
//     this.sourceCollection = 'grace_periods',
//   });

//   @override
//   _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
// }

// class _GraceCustomersDetailsState extends State<GraceCustomersDetails> {
//   String customerName = "تحميل...";
//   double durationMonths = 0;
//   double monthlyPayment = 0.0;
//   double totalPaid = 0.0;
//   double totalRemaining = 0.0;
//   double totalDue = 0.0;
//   List<Map<String, dynamic>> payments = [];
//   Map<String, dynamic> carDetails = {};
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomerData();
//   }

//   Future<void> _fetchCustomerData() async {
//     try {
//       var docSnapshot = await FirebaseFirestore.instance
//           .collection(widget.sourceCollection) // 👈 ديناميكي
//           .doc(widget.customerId)
//           .get();

//       if (docSnapshot.exists) {
//         var data = docSnapshot.data()!;
//         double advancePayment =
//             (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
//         double totalAmount = (data["total_amount"] as num?)?.toDouble() ?? 0.0;
//         double netPromissoryNote =
//             (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;

//         setState(() {
//           customerName = data["customer_name"] ?? "غير متوفر";
//           durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
//           monthlyPayment =
//               (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
//           totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
//           totalRemaining = netPromissoryNote - totalPaid;
//           totalDue = 0.0;

//           carDetails = {
//             "customer_name": customerName,
//             "نوع السيارة": data["car_type"] ?? "-",
//             "الموديل": data["model"] ?? "-",
//             "المواصفات": data["specifications"] ?? "-",
//             "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
//             "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
//             "اجمالى المبلغ": totalAmount,
//             "المالك": data["owner"] ?? "-",
//             "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
//             "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
//             "تاريخ الاستحقاق": data["due_date"] ?? "-",
//             "مبلغ الكمبيالة":
//                 (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
//             "المقدم": advancePayment,
//             "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
//             "صافي الكمبيالة": netPromissoryNote,
//             " عدد الدفعات ": monthlyPayment,
//             "المدة بالاشهر": durationMonths,
//             "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
//             "إجمالي المدفوع": totalPaid,
//             "إجمالي المتبقي": totalRemaining,
//             "إجمالي المستحق": totalDue,
//             "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
//             "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
//             "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
//             "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
//             "الملاحظات": data["notes"] ?? "-",
//           };
//         });

//         var paymentsSnapshot = await FirebaseFirestore.instance
//             .collection(widget.sourceCollection) // 👈 ديناميكي
//             .doc(widget.customerId)
//             .collection("payments")
//             .orderBy("month_number")
//             .get();

//         List<Map<String, dynamic>> fetchedPayments = [];
//         double runningTotalPaid = advancePayment;

//         if (paymentsSnapshot.docs.isNotEmpty) {
//           for (var doc in paymentsSnapshot.docs) {
//             var paymentData = doc.data();
//             double paymentAmount =
//                 (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0;
//             double? paidAmount = (paymentData["paid_amount"] as num?)
//                 ?.toDouble();

//             if (paidAmount != null) {
//               runningTotalPaid += paidAmount;
//             }

//             Map<String, dynamic> payment = {
//               "month_number":
//                   (paymentData["month_number"] as num?)?.toInt() ?? 0,
//               "month_name": paymentData["month_name"] ?? "",
//               "payment_amount": paymentAmount,
//               "payment_amount_controller": TextEditingController(
//                 text: paymentAmount != 0
//                     ? NumberFormat('#,###', 'ar').format(paymentAmount.toInt())
//                     : "",
//               ),
//               "paid_amount": paidAmount,
//               "payment_status":
//                   paymentData["payment_status"] ??
//                   (paidAmount == null ? "غير مسدد" : "مسدد"),
//               "amount_paid": runningTotalPaid,
//               "remaining_amount": netPromissoryNote - runningTotalPaid,
//               "due_amount": (paidAmount != null)
//                   ? (paymentAmount - paidAmount)
//                   : 0.0,
//               "payment_date": paymentData["payment_date"] ?? "",
//               // ✅ ملاحظة السداد
//               "payment_note": paymentData["payment_note"] ?? "",
//               "paymentAmountController": TextEditingController(
//                 text: paidAmount != null
//                     ? NumberFormat('#,###', 'ar').format(paidAmount.toInt())
//                     : "",
//               ),
//               "is_new": paymentData["is_new"] ?? false,
//             };

//             fetchedPayments.add(payment);
//           }
//         } else {
//           fetchedPayments = _generateInitialPayments(
//             dueDate: data["due_date"] ?? "",
//             advancePayment: advancePayment,
//             totalAmount: totalAmount,
//             netPromissoryNote: netPromissoryNote,
//           );
//         }

//         setState(() {
//           payments = fetchedPayments;
//           totalPaid = runningTotalPaid;
//           totalRemaining = netPromissoryNote - runningTotalPaid;
//           totalDue = _calculateTotalDue();
//           isLoading = false;
//         });
//       } else {
//         setState(() => isLoading = false);
//       }
//     } catch (e) {
//       print("❌ خطأ أثناء جلب البيانات: $e");
//       setState(() => isLoading = false);
//     }
//   }

//   List<Map<String, dynamic>> _generateInitialPayments({
//     required String dueDate,
//     required double advancePayment,
//     required double totalAmount,
//     required double netPromissoryNote,
//   }) {
//     List<Map<String, dynamic>> payments = [];
//     DateTime? dueDateTime;

//     try {
//       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
//     } catch (e) {
//       dueDateTime = DateTime.now();
//     }

//     double runningTotalPaid = advancePayment;

//     for (int i = 0; i < monthlyPayment; i++) {
//       DateTime currentDate = DateTime(
//         dueDateTime?.year ?? DateTime.now().year,
//         (dueDateTime?.month ?? DateTime.now().month) + i,
//         dueDateTime?.day ?? DateTime.now().day,
//       );

//       payments.add({
//         "month_number": i + 1,
//         "month_name": DateFormat("dd/MM/yyyy").format(currentDate),
//         "payment_amount": 0,
//         "payment_amount_controller": TextEditingController(text: ""),
//         "paid_amount": null,
//         "payment_status": "غير مسدد",
//         "amount_paid": runningTotalPaid,
//         "remaining_amount": netPromissoryNote - runningTotalPaid,
//         "due_amount": 0.0,
//         "payment_date": "",
//         "payment_note": "",
//         "paymentAmountController": TextEditingController(text: ""),
//         "is_new": false,
//       });
//     }

//     return payments;
//   }

//   double _calculateTotalDue() {
//     return payments.fold(0.0, (sum, payment) {
//       return sum + (payment["due_amount"] ?? 0.0);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(
//           customerName,
//           style: const TextStyle(
//             color: BrandColors.gold,
//             fontFamily: 'Amiri',
//             fontSize: 26,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: Colors.transparent,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(gradient: BrandGradients.appBar),
//         ),
//         iconTheme: const IconThemeData(color: BrandColors.gold, size: 28),
//         actions: [
//           Padding(
//             padding: const EdgeInsetsDirectional.only(end: 10),
//             child: SizedBox(
//               width: 112,
//               child: Text(
//                 'سدّد الله عنا وعنكم',
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   color: BrandColors.tealSoft,
//                   fontFamily: 'Amiri',
//                   fontSize: 13,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//         leading: const BackButton(color: BrandColors.gold),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : LayoutBuilder(
//               builder: (context, constraints) {
//                 final double availableWidth = constraints.maxWidth.isFinite
//                     ? constraints.maxWidth
//                     : 1000.0;
//                 var colM = _measureColumnWidth(
//                   context,
//                   'م',
//                   payments.map((row) => row['month_number'].toString()),
//                   minWidth: 34,
//                   maxWidth: 52,
//                 );
//                 var colMonth = _measureColumnWidth(
//                   context,
//                   'الشهر',
//                   payments.map((row) => row['month_name']?.toString() ?? ''),
//                   minWidth: 60,
//                   maxWidth: 95,
//                 );
//                 var colAmount = _measureColumnWidth(
//                   context,
//                   'مبلغ الدفعة',
//                   payments.map(
//                     (row) => NumberFormat(
//                       '#,###',
//                       'ar',
//                     ).format((row['payment_amount'] as num?) ?? 0),
//                   ),
//                   minWidth: 68,
//                   maxWidth: 120,
//                 );
//                 var colPayment = _measureColumnWidth(
//                   context,
//                   'السداد',
//                   payments.map(
//                     (row) => row['payment_status']?.toString() ?? 'غير مسدد',
//                   ),
//                   minWidth: 65,
//                   maxWidth: 120,
//                 );
//                 var colDate = _measureColumnWidth(
//                   context,
//                   'تاريخ السداد',
//                   payments.map(
//                     (row) => row['payment_date']?.toString().isNotEmpty == true
//                         ? row['payment_date'].toString()
//                         : '—',
//                   ),
//                   minWidth: 78,
//                   maxWidth: 130,
//                 );
//                 var colPaid = _measureColumnWidth(
//                   context,
//                   'المدفوع',
//                   payments.map(
//                     (row) => NumberFormat(
//                       '#,###',
//                       'ar',
//                     ).format((row['amount_paid'] as num?) ?? 0),
//                   ),
//                   minWidth: 62,
//                   maxWidth: 110,
//                 );
//                 var colRemaining = _measureColumnWidth(
//                   context,
//                   'المتبقي',
//                   payments.map(
//                     (row) => NumberFormat(
//                       '#,###',
//                       'ar',
//                     ).format((row['remaining_amount'] as num?) ?? 0),
//                   ),
//                   minWidth: 62,
//                   maxWidth: 110,
//                 );
//                 var colDue = _measureColumnWidth(
//                   context,
//                   'المستحق',
//                   payments.map(
//                     (row) => NumberFormat(
//                       '#,###',
//                       'ar',
//                     ).format((row['due_amount'] as num?) ?? 0),
//                   ),
//                   minWidth: 62,
//                   maxWidth: 110,
//                 );
//                 final double naturalDataWidth =
//                     colM +
//                     colMonth +
//                     colAmount +
//                     colPayment +
//                     colDate +
//                     colPaid +
//                     colRemaining +
//                     colDue;
//                 const double minimumNoteWidth = 110;
//                 final double dataScale =
//                     naturalDataWidth > availableWidth - minimumNoteWidth &&
//                         naturalDataWidth > 0
//                     ? (availableWidth - minimumNoteWidth).clamp(
//                             0.0,
//                             double.infinity,
//                           ) /
//                           naturalDataWidth
//                     : 1.0;
//                 colM *= dataScale;
//                 colMonth *= dataScale;
//                 colAmount *= dataScale;
//                 colPayment *= dataScale;
//                 colDate *= dataScale;
//                 colPaid *= dataScale;
//                 colRemaining *= dataScale;
//                 colDue *= dataScale;
//                 final double colNote =
//                     (availableWidth - naturalDataWidth * dataScale).clamp(
//                       0.0,
//                       double.infinity,
//                     );
//                 final double totalWidth = availableWidth;

//                 return SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: SizedBox(
//                     width: totalWidth,
//                     height: constraints.maxHeight,
//                     child: Column(
//                       children: [
//                         // ✅ 1) الهيدر الثابت
//                         SizedBox(
//                           width: totalWidth,
//                           child: DataTable(
//                             columnSpacing: 0,
//                             horizontalMargin: 0,
//                             dividerThickness: 1.5,
//                             border: TableBorder.all(
//                               color: Colors.black54,
//                               width: 1.0,
//                             ),
//                             headingRowColor: MaterialStateColor.resolveWith(
//                               (states) => BrandColors.teal,
//                             ),
//                             headingRowHeight: 60,
//                             dataRowMinHeight: 0,
//                             dataRowMaxHeight: 0,
//                             columns: [
//                               DataColumn(label: _HeaderText("م", width: colM)),
//                               DataColumn(
//                                 label: _HeaderText("الشهر", width: colMonth),
//                               ),
//                               DataColumn(
//                                 label: _HeaderText(
//                                   "مبلغ الدفعة",
//                                   width: colAmount,
//                                 ),
//                               ),
//                               DataColumn(
//                                 label: _HeaderText("السداد", width: colPayment),
//                               ),
//                               DataColumn(
//                                 label: _HeaderText(
//                                   "تاريخ السداد",
//                                   width: colDate,
//                                 ),
//                               ),
//                               DataColumn(
//                                 label: _HeaderText("المدفوع", width: colPaid),
//                               ),
//                               DataColumn(
//                                 label: _HeaderText(
//                                   "المتبقي",
//                                   width: colRemaining,
//                                 ),
//                               ),
//                               DataColumn(
//                                 label: _HeaderText("المستحق", width: colDue),
//                               ),
//                               DataColumn(
//                                 label: _HeaderText(
//                                   "ملاحظة السداد",
//                                   width: colNote,
//                                 ),
//                               ),
//                             ],
//                             rows: const [],
//                           ),
//                         ),

//                         // ✅ 2) الصفوف - تتحرك رأسيًا فقط
//                         Expanded(
//                           child: SingleChildScrollView(
//                             scrollDirection: Axis.vertical,
//                             child: SizedBox(
//                               width: totalWidth,
//                               child: DataTable(
//                                 columnSpacing: 0,
//                                 horizontalMargin: 0,
//                                 dividerThickness: 1.5,
//                                 border: TableBorder.all(
//                                   color: Colors.black54,
//                                   width: 1.0,
//                                 ),
//                                 headingRowHeight: 0,
//                                 dataRowMinHeight: 60,
//                                 dataRowMaxHeight: 80,
//                                 columns: [
//                                   DataColumn(label: SizedBox(width: colM)),
//                                   DataColumn(label: SizedBox(width: colMonth)),
//                                   DataColumn(label: SizedBox(width: colAmount)),
//                                   DataColumn(
//                                     label: SizedBox(width: colPayment),
//                                   ),
//                                   DataColumn(label: SizedBox(width: colDate)),
//                                   DataColumn(label: SizedBox(width: colPaid)),
//                                   DataColumn(
//                                     label: SizedBox(width: colRemaining),
//                                   ),
//                                   DataColumn(label: SizedBox(width: colDue)),
//                                   DataColumn(label: SizedBox(width: colNote)),
//                                 ],
//                                 rows: payments.map((payment) {
//                                   bool isNewPayment = payment["is_new"] == true;

//                                   return DataRow(
//                                     color:
//                                         MaterialStateProperty.resolveWith<
//                                           Color
//                                         >(
//                                           (states) => isNewPayment
//                                               ? Colors.green.shade50
//                                               : Colors.transparent,
//                                         ),
//                                     cells: [
//                                       // م
//                                       DataCell(
//                                         SizedBox(
//                                           width: colM,
//                                           child: Center(
//                                             child: Text(
//                                               payment["month_number"]
//                                                   .toString(),
//                                               style: const TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color: Colors.black,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // الشهر
//                                       DataCell(
//                                         SizedBox(
//                                           width: colMonth,
//                                           child: Center(
//                                             child: Text(
//                                               payment["month_name"] ?? "",
//                                               style: const TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                               textAlign: TextAlign.center,
//                                               overflow: TextOverflow.ellipsis,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // مبلغ الدفعة
//                                       DataCell(
//                                         SizedBox(
//                                           width: colAmount,
//                                           child: Center(
//                                             child: Text(
//                                               NumberFormat(
//                                                 '#,###',
//                                                 'ar',
//                                               ).format(
//                                                 payment["payment_amount"] ?? 0,
//                                               ),
//                                               style: const TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // السداد
//                                       DataCell(
//                                         SizedBox(
//                                           width: colPayment,
//                                           child: Center(
//                                             child: Text(
//                                               payment["payment_status"] ??
//                                                   "غير مسدد",
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     (payment["payment_status"] ==
//                                                         "مسدد")
//                                                     ? Colors.green
//                                                     : Colors.red,
//                                               ),
//                                               textAlign: TextAlign.center,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // تاريخ السداد
//                                       DataCell(
//                                         SizedBox(
//                                           width: colDate,
//                                           child: Center(
//                                             child: Text(
//                                               (payment["payment_date"]
//                                                           ?.isEmpty ??
//                                                       true)
//                                                   ? "—"
//                                                   : payment["payment_date"],
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color:
//                                                     (payment["payment_date"]
//                                                             ?.isEmpty ??
//                                                         true)
//                                                     ? Colors.grey
//                                                     : Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                               textAlign: TextAlign.center,
//                                               overflow: TextOverflow.ellipsis,
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // المدفوع
//                                       DataCell(
//                                         SizedBox(
//                                           width: colPaid,
//                                           child: Center(
//                                             child: Text(
//                                               NumberFormat(
//                                                 '#,###.##',
//                                                 'ar',
//                                               ).format(
//                                                 payment["amount_paid"] ?? 0,
//                                               ),
//                                               style: const TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // المتبقي
//                                       DataCell(
//                                         SizedBox(
//                                           width: colRemaining,
//                                           child: Center(
//                                             child: Text(
//                                               NumberFormat(
//                                                 '#,###.##',
//                                                 'ar',
//                                               ).format(
//                                                 payment["remaining_amount"] ??
//                                                     0,
//                                               ),
//                                               style: const TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color: Colors.black,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // المستحق
//                                       DataCell(
//                                         SizedBox(
//                                           width: colDue,
//                                           child: Center(
//                                             child: Text(
//                                               NumberFormat(
//                                                 '#,###.##',
//                                                 'ar',
//                                               ).format(
//                                                 payment["due_amount"] ?? 0,
//                                               ),
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 fontWeight: FontWeight.bold,
//                                                 color: () {
//                                                   final val =
//                                                       payment["due_amount"] ??
//                                                       0;
//                                                   if (val > 0)
//                                                     return Colors.red;
//                                                   if (val == 0)
//                                                     return Colors.black;
//                                                   return Colors.green;
//                                                 }(),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                       // ✅ ملاحظة السداد (أكبر عمود + سطرين)
//                                       DataCell(
//                                         SizedBox(
//                                           width: colNote,
//                                           child: Padding(
//                                             padding: const EdgeInsets.symmetric(
//                                               horizontal: 2,
//                                               vertical: 2,
//                                             ),
//                                             child: Center(
//                                               child: Text(
//                                                 payment["payment_note"] ?? "",
//                                                 style: const TextStyle(
//                                                   fontFamily: 'Amiri',
//                                                   fontSize: 16,
//                                                   color: Colors.black,
//                                                   fontWeight: FontWeight.bold,
//                                                 ),
//                                                 textAlign: TextAlign.center,
//                                                 overflow: TextOverflow.ellipsis,
//                                                 maxLines: 2,
//                                                 softWrap: true,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   );
//                                 }).toList(),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }

// // 🎨 هيدر الجدول
// double _measureColumnWidth(
//   BuildContext context,
//   String heading,
//   Iterable<String> values, {
//   required double minWidth,
//   required double maxWidth,
// }) {
//   double measure(String value) {
//     final painter = TextPainter(
//       text: TextSpan(
//         text: value,
//         style: const TextStyle(
//           fontFamily: 'Amiri',
//           fontSize: 16,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//       textDirection: Directionality.of(context),
//       maxLines: 1,
//     )..layout();
//     return painter.width;
//   }

//   var requiredWidth = measure(heading);
//   for (final value in values) {
//     final valueWidth = measure(value);
//     if (valueWidth > requiredWidth) requiredWidth = valueWidth;
//   }
//   return (requiredWidth + 6).clamp(minWidth, maxWidth).toDouble();
// }

// class _HeaderText extends StatelessWidget {
//   final String text;
//   final double width;

//   const _HeaderText(this.text, {this.width = double.infinity});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: width,
//       alignment: Alignment.center,
//       child: Center(
//         child: Text(
//           text,
//           style: const TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 16,
//             color: BrandColors.gold,
//             fontWeight: FontWeight.bold,
//           ),
//           textAlign: TextAlign.center,
//           overflow: TextOverflow.ellipsis,
//           maxLines: 2,
//         ),
//       ),
//     );
//   }
// }

import 'package:mazhar_client/brand.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class GraceCustomersDetails extends StatefulWidget {
  final String customerId;
  final String sourceCollection;

  const GraceCustomersDetails({
    super.key,
    required this.customerId,
    this.sourceCollection = 'grace_periods',
  });

  @override
  _GraceCustomersDetailsState createState() => _GraceCustomersDetailsState();
}

class _GraceCustomersDetailsState extends State<GraceCustomersDetails> {
  String customerName = "تحميل...";
  double durationMonths = 0;
  double monthlyPayment = 0.0;
  double totalPaid = 0.0;
  double totalRemaining = 0.0;
  double totalDue = 0.0;
  List<Map<String, dynamic>> payments = [];
  Map<String, dynamic> carDetails = {};
  bool isLoading = true;

  // ✅ تنسيق الأرقام مع دعم الكسور
  String _formatNumber(dynamic value) {
    if (value == null) return '0';
    double number = value is num
        ? value.toDouble()
        : double.tryParse(value.toString()) ?? 0.0;

    if (number == number.roundToDouble()) {
      return NumberFormat('#,###', 'ar').format(number.toInt());
    }
    return NumberFormat('#,##0.###', 'ar').format(number);
  }

  @override
  void initState() {
    super.initState();
    _fetchCustomerData();
  }

  Future<void> _fetchCustomerData() async {
    try {
      var docSnapshot = await FirebaseFirestore.instance
          .collection(widget.sourceCollection)
          .doc(widget.customerId)
          .get();

      if (docSnapshot.exists) {
        var data = docSnapshot.data()!;
        double advancePayment =
            (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
        double totalAmount = (data["total_amount"] as num?)?.toDouble() ?? 0.0;
        double netPromissoryNote =
            (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;

        setState(() {
          customerName = data["customer_name"] ?? "غير متوفر";
          durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
          monthlyPayment =
              (data["number_of_payments"] as num?)?.toDouble() ?? 0.0;
          totalPaid = (data["total_paid"] as num?)?.toDouble() ?? 0.0;
          totalRemaining = netPromissoryNote - totalPaid;
          totalDue = 0.0;

          carDetails = {
            "customer_name": customerName,
            "نوع السيارة": data["car_type"] ?? "-",
            "الموديل": data["model"] ?? "-",
            "المواصفات": data["specifications"] ?? "-",
            "العدد": (data["quantity"] as num?)?.toInt() ?? 0,
            "سعر السيارة": (data["car_price"] as num?)?.toDouble() ?? 0.0,
            "اجمالى المبلغ": totalAmount,
            "المالك": data["owner"] ?? "-",
            "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
            "تاريخ الكمبيالة": data["promissory_note_date"] ?? "-",
            "تاريخ الاستحقاق": data["due_date"] ?? "-",
            "مبلغ الكمبيالة":
                (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
            "المقدم": advancePayment,
            "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
            "صافي الكمبيالة": netPromissoryNote,
            " عدد الدفعات ": monthlyPayment,
            "المدة بالاشهر": durationMonths,
            "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
            "إجمالي المدفوع": totalPaid,
            "إجمالي المتبقي": totalRemaining,
            "إجمالي المستحق": totalDue,
            "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
            "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
            "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
            "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
            "الملاحظات": data["notes"] ?? "-",
          };
        });

        var paymentsSnapshot = await FirebaseFirestore.instance
            .collection(widget.sourceCollection)
            .doc(widget.customerId)
            .collection("payments")
            .orderBy("month_number")
            .get();

        List<Map<String, dynamic>> fetchedPayments = [];
        double runningTotalPaid = advancePayment;

        if (paymentsSnapshot.docs.isNotEmpty) {
          for (var doc in paymentsSnapshot.docs) {
            var paymentData = doc.data();
            double paymentAmount =
                (paymentData["payment_amount"] as num?)?.toDouble() ?? 0.0;
            double? paidAmount = (paymentData["paid_amount"] as num?)
                ?.toDouble();

            if (paidAmount != null) {
              runningTotalPaid += paidAmount;
            }

            Map<String, dynamic> payment = {
              "month_number":
                  (paymentData["month_number"] as num?)?.toInt() ?? 0,
              "month_name": paymentData["month_name"] ?? "",
              "payment_amount": paymentAmount,
              "payment_amount_controller": TextEditingController(
                text: paymentAmount != 0 ? _formatNumber(paymentAmount) : "",
              ),
              "paid_amount": paidAmount,
              "payment_status":
                  paymentData["payment_status"] ??
                  (paidAmount == null ? "غير مسدد" : "مسدد"),
              "amount_paid": runningTotalPaid,
              "remaining_amount": netPromissoryNote - runningTotalPaid,
              "due_amount": (paidAmount != null)
                  ? (paymentAmount - paidAmount)
                  : 0.0,
              "payment_date": paymentData["payment_date"] ?? "",
              "payment_note": paymentData["payment_note"] ?? "",
              "paymentAmountController": TextEditingController(
                text: paidAmount != null ? _formatNumber(paidAmount) : "",
              ),
              "is_new": paymentData["is_new"] ?? false,
            };

            fetchedPayments.add(payment);
          }
        } else {
          fetchedPayments = _generateInitialPayments(
            dueDate: data["due_date"] ?? "",
            advancePayment: advancePayment,
            totalAmount: totalAmount,
            netPromissoryNote: netPromissoryNote,
          );
        }

        setState(() {
          payments = fetchedPayments;
          totalPaid = runningTotalPaid;
          totalRemaining = netPromissoryNote - runningTotalPaid;
          totalDue = _calculateTotalDue();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("❌ خطأ أثناء جلب البيانات: $e");
      setState(() => isLoading = false);
    }
  }

  List<Map<String, dynamic>> _generateInitialPayments({
    required String dueDate,
    required double advancePayment,
    required double totalAmount,
    required double netPromissoryNote,
  }) {
    List<Map<String, dynamic>> payments = [];
    DateTime? dueDateTime;

    try {
      dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
    } catch (e) {
      dueDateTime = DateTime.now();
    }

    double runningTotalPaid = advancePayment;

    for (int i = 0; i < monthlyPayment; i++) {
      DateTime currentDate = DateTime(
        dueDateTime?.year ?? DateTime.now().year,
        (dueDateTime?.month ?? DateTime.now().month) + i,
        dueDateTime?.day ?? DateTime.now().day,
      );

      payments.add({
        "month_number": i + 1,
        "month_name": DateFormat("dd/MM/yyyy").format(currentDate),
        "payment_amount": 0,
        "payment_amount_controller": TextEditingController(text: ""),
        "paid_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": runningTotalPaid,
        "remaining_amount": netPromissoryNote - runningTotalPaid,
        "due_amount": 0.0,
        "payment_date": "",
        "payment_note": "",
        "paymentAmountController": TextEditingController(text: ""),
        "is_new": false,
      });
    }

    return payments;
  }

  double _calculateTotalDue() {
    return payments.fold(0.0, (sum, payment) {
      return sum + (payment["due_amount"] ?? 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          customerName,
          style: const TextStyle(
            color: BrandColors.gold,
            fontFamily: 'Amiri',
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: BrandGradients.appBar),
        ),
        iconTheme: const IconThemeData(color: BrandColors.gold, size: 28),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: SizedBox(
              width: 112,
              child: Text(
                'سدّد الله عنا وعنكم',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: BrandColors.tealSoft,
                  fontFamily: 'Amiri',
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
        leading: const BackButton(color: BrandColors.gold),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final double availableWidth = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 1000.0;
                var colM = _measureColumnWidth(
                  context,
                  'م',
                  payments.map((row) => row['month_number'].toString()),
                  minWidth: 34,
                  maxWidth: 52,
                );
                var colMonth = _measureColumnWidth(
                  context,
                  'الشهر',
                  payments.map((row) => row['month_name']?.toString() ?? ''),
                  minWidth: 60,
                  maxWidth: 95,
                );
                var colAmount = _measureColumnWidth(
                  context,
                  'مبلغ الدفعة',
                  payments.map(
                    (row) => _formatNumber(row['payment_amount'] ?? 0),
                  ),
                  minWidth: 68,
                  maxWidth: 120,
                );
                var colPayment = _measureColumnWidth(
                  context,
                  'السداد',
                  payments.map(
                    (row) => row['payment_status']?.toString() ?? 'غير مسدد',
                  ),
                  minWidth: 65,
                  maxWidth: 120,
                );
                var colDate = _measureColumnWidth(
                  context,
                  'تاريخ السداد',
                  payments.map(
                    (row) => row['payment_date']?.toString().isNotEmpty == true
                        ? row['payment_date'].toString()
                        : '—',
                  ),
                  minWidth: 78,
                  maxWidth: 130,
                );
                var colPaid = _measureColumnWidth(
                  context,
                  'المدفوع',
                  payments.map((row) => _formatNumber(row['amount_paid'] ?? 0)),
                  minWidth: 62,
                  maxWidth: 110,
                );
                var colRemaining = _measureColumnWidth(
                  context,
                  'المتبقي',
                  payments.map(
                    (row) => _formatNumber(row['remaining_amount'] ?? 0),
                  ),
                  minWidth: 62,
                  maxWidth: 110,
                );
                var colDue = _measureColumnWidth(
                  context,
                  'المستحق',
                  payments.map((row) => _formatNumber(row['due_amount'] ?? 0)),
                  minWidth: 62,
                  maxWidth: 110,
                );
                final double naturalDataWidth =
                    colM +
                    colMonth +
                    colAmount +
                    colPayment +
                    colDate +
                    colPaid +
                    colRemaining +
                    colDue;
                const double minimumNoteWidth = 110;
                final double dataScale =
                    naturalDataWidth > availableWidth - minimumNoteWidth &&
                        naturalDataWidth > 0
                    ? (availableWidth - minimumNoteWidth).clamp(
                            0.0,
                            double.infinity,
                          ) /
                          naturalDataWidth
                    : 1.0;
                colM *= dataScale;
                colMonth *= dataScale;
                colAmount *= dataScale;
                colPayment *= dataScale;
                colDate *= dataScale;
                colPaid *= dataScale;
                colRemaining *= dataScale;
                colDue *= dataScale;
                final double colNote =
                    (availableWidth - naturalDataWidth * dataScale).clamp(
                      0.0,
                      double.infinity,
                    );
                final double totalWidth = availableWidth;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: totalWidth,
                    height: constraints.maxHeight,
                    child: Column(
                      children: [
                        // ✅ 1) الهيدر الثابت
                        SizedBox(
                          width: totalWidth,
                          child: DataTable(
                            columnSpacing: 0,
                            horizontalMargin: 0,
                            dividerThickness: 1.5,
                            border: TableBorder.all(
                              color: Colors.black54,
                              width: 1.0,
                            ),
                            headingRowColor: MaterialStateColor.resolveWith(
                              (states) => BrandColors.teal,
                            ),
                            headingRowHeight: 60,
                            dataRowMinHeight: 0,
                            dataRowMaxHeight: 0,
                            columns: [
                              DataColumn(label: _HeaderText("م", width: colM)),
                              DataColumn(
                                label: _HeaderText("الشهر", width: colMonth),
                              ),
                              DataColumn(
                                label: _HeaderText(
                                  "مبلغ الدفعة",
                                  width: colAmount,
                                ),
                              ),
                              DataColumn(
                                label: _HeaderText("السداد", width: colPayment),
                              ),
                              DataColumn(
                                label: _HeaderText(
                                  "تاريخ السداد",
                                  width: colDate,
                                ),
                              ),
                              DataColumn(
                                label: _HeaderText("المدفوع", width: colPaid),
                              ),
                              DataColumn(
                                label: _HeaderText(
                                  "المتبقي",
                                  width: colRemaining,
                                ),
                              ),
                              DataColumn(
                                label: _HeaderText("المستحق", width: colDue),
                              ),
                              DataColumn(
                                label: _HeaderText(
                                  "ملاحظة السداد",
                                  width: colNote,
                                ),
                              ),
                            ],
                            rows: const [],
                          ),
                        ),

                        // ✅ 2) الصفوف - تتحرك رأسيًا فقط
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: SizedBox(
                              width: totalWidth,
                              child: DataTable(
                                columnSpacing: 0,
                                horizontalMargin: 0,
                                dividerThickness: 1.5,
                                border: TableBorder.all(
                                  color: Colors.black54,
                                  width: 1.0,
                                ),
                                headingRowHeight: 0,
                                dataRowMinHeight: 60,
                                dataRowMaxHeight: 80,
                                dataRowColor: MaterialStateColor.resolveWith(
                                  (states) => BrandColors.deepTeal,
                                ),
                                columns: [
                                  DataColumn(label: SizedBox(width: colM)),
                                  DataColumn(label: SizedBox(width: colMonth)),
                                  DataColumn(label: SizedBox(width: colAmount)),
                                  DataColumn(
                                    label: SizedBox(width: colPayment),
                                  ),
                                  DataColumn(label: SizedBox(width: colDate)),
                                  DataColumn(label: SizedBox(width: colPaid)),
                                  DataColumn(
                                    label: SizedBox(width: colRemaining),
                                  ),
                                  DataColumn(label: SizedBox(width: colDue)),
                                  DataColumn(label: SizedBox(width: colNote)),
                                ],
                                rows: payments.map((payment) {
                                  bool isNewPayment = payment["is_new"] == true;

                                  return DataRow(
                                    color:
                                        MaterialStateProperty.resolveWith<
                                          Color
                                        >(
                                          (states) => isNewPayment
                                              ? BrandColors.teal
                                              : BrandColors.deepTeal,
                                        ),
                                    cells: [
                                      // م
                                      DataCell(
                                        SizedBox(
                                          width: colM,
                                          child: Center(
                                            child: Text(
                                              payment["month_number"]
                                                  .toString(),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // الشهر
                                      DataCell(
                                        SizedBox(
                                          width: colMonth,
                                          child: Center(
                                            child: Text(
                                              payment["month_name"] ?? "",
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // مبلغ الدفعة
                                      DataCell(
                                        SizedBox(
                                          width: colAmount,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                payment["payment_amount"] ?? 0,
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // السداد
                                      DataCell(
                                        SizedBox(
                                          width: colPayment,
                                          child: Center(
                                            child: Text(
                                              payment["payment_status"] ??
                                                  "غير مسدد",
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // تاريخ السداد
                                      DataCell(
                                        SizedBox(
                                          width: colDate,
                                          child: Center(
                                            child: Text(
                                              (payment["payment_date"]
                                                          ?.isEmpty ??
                                                      true)
                                                  ? "—"
                                                  : payment["payment_date"],
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // المدفوع
                                      DataCell(
                                        SizedBox(
                                          width: colPaid,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                payment["amount_paid"] ?? 0,
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // المتبقي
                                      DataCell(
                                        SizedBox(
                                          width: colRemaining,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                payment["remaining_amount"] ??
                                                    0,
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // المستحق
                                      DataCell(
                                        SizedBox(
                                          width: colDue,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                payment["due_amount"] ?? 0,
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // ✅ ملاحظة السداد
                                      DataCell(
                                        SizedBox(
                                          width: colNote,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 2,
                                              vertical: 2,
                                            ),
                                            child: Center(
                                              child: Text(
                                                payment["payment_note"] ?? "",
                                                style: const TextStyle(
                                                  fontFamily: 'Amiri',
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.center,
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 2,
                                                softWrap: true,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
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
    );
  }
}

// 🎨 هيدر الجدول
double _measureColumnWidth(
  BuildContext context,
  String heading,
  Iterable<String> values, {
  required double minWidth,
  required double maxWidth,
}) {
  double measure(String value) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: const TextStyle(
          fontFamily: 'Amiri',
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  var requiredWidth = measure(heading);
  for (final value in values) {
    final valueWidth = measure(value);
    if (valueWidth > requiredWidth) requiredWidth = valueWidth;
  }
  return (requiredWidth + 6).clamp(minWidth, maxWidth).toDouble();
}

class _HeaderText extends StatelessWidget {
  final String text;
  final double width;

  const _HeaderText(this.text, {this.width = double.infinity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      alignment: Alignment.center,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 16,
            color: BrandColors.gold,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ),
    );
  }
}

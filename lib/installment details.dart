// import 'package:mazhar_client/brand.dart';

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';

// class PaymentScheduleScreen extends StatefulWidget {
//   final String customerId;
//   final String sourceCollection;

//   const PaymentScheduleScreen({
//     super.key,
//     required this.customerId,
//     this.sourceCollection = 'installments',
//   });

//   @override
//   _PaymentScheduleScreenState createState() => _PaymentScheduleScreenState();
// }

// class _PaymentScheduleScreenState extends State<PaymentScheduleScreen> {
//   String customerName = "تحميل...";
//   double durationMonths = 0;
//   double monthlyInstallment = 0.0;
//   double totalPaid = 0.0;
//   double totalRemaining = 0.0;
//   double totalDue = 0.0;
//   double netPromissoryNote = 0.0;
//   double advancePayment = 0.0;
//   List<Map<String, dynamic>> installments = [];
//   Map<String, dynamic> carDetails = {};
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _fetchCustomerData();
//   }

//   Future<void> _fetchCustomerData() async {
//     try {
//       setState(() => isLoading = true);

//       var docSnapshot = await FirebaseFirestore.instance
//           .collection(widget.sourceCollection)
//           .doc(widget.customerId)
//           .get();

//       if (docSnapshot.exists) {
//         var data = docSnapshot.data()!;

//         setState(() {
//           customerName = data["customer_name"] ?? "غير متوفر";
//           durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
//           monthlyInstallment =
//               (data["monthly_installment"] as num?)?.toDouble() ?? 0.0;
//           advancePayment = (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
//           netPromissoryNote =
//               (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;
//         });

//         // بيانات السيارات
//         List<Map<String, dynamic>> cars = [];
//         if (data["cars"] != null) {
//           cars = List<Map<String, dynamic>>.from(data["cars"]);
//         } else {
//           cars.add({
//             'type': data["car_type"] ?? "-",
//             'model': data["model"] ?? "-",
//             'specifications': data["specifications"] ?? "-",
//             'owner': data["owner"] ?? "-",
//             'quantity': (data["quantity"] as num?)?.toInt() ?? 0,
//             'price': (data["car_price"] as num?)?.toDouble() ?? 0.0,
//             'total': (data["total_amount"] as num?)?.toDouble() ?? 0.0,
//           });
//         }

//         Map<String, dynamic> updatedCarDetails = {
//           "customer_name": customerName,
//           "cars": cars,
//           "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
//           "تاريخ الكمبيالة": data["promissory_note_date"]?.toString() ?? "-",
//           "تاريخ الاستحقاق": data["due_date"]?.toString() ?? "-",
//           "مبلغ الكمبيالة":
//               (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
//           "المقدم": advancePayment,
//           "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
//           "صافي الكمبيالة": netPromissoryNote,
//           "القسط الشهرى": monthlyInstallment,
//           "المدة بالاشهر": durationMonths,
//           "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
//           "إجمالي المدفوع": advancePayment,
//           "إجمالي المتبقي": netPromissoryNote - advancePayment,
//           "إجمالي المستحق": 0.0,
//           "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
//           "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
//           "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
//           "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
//           "الملاحظات": data["notes"] ?? "-",
//           "رقم الهوية": data["search"] ?? "-",
//           "إجمالي السيارات": data["total_cars_amount"],
//           "phone_number": data["phone_number"] ?? "",
//           "رقم الجوال": data["phone_number"] ?? "",
//         };

//         // جلب الأقساط
//         var paymentsSnapshot = await FirebaseFirestore.instance
//             .collection(widget.sourceCollection)
//             .doc(widget.customerId)
//             .collection("payments")
//             .orderBy("month_number")
//             .get();

//         List<Map<String, dynamic>> fetchedInstallments = [];
//         double runningTotalPaid = advancePayment;

//         if (paymentsSnapshot.docs.isNotEmpty) {
//           for (var doc in paymentsSnapshot.docs) {
//             var paymentData = doc.data();
//             double? paidAmount = (paymentData["payment_amount"] as num?)
//                 ?.toDouble();
//             double installmentAmount =
//                 (paymentData["installment_amount"] as num?)?.toDouble() ?? 0.0;

//             if (paidAmount != null) {
//               runningTotalPaid += paidAmount;
//             }

//             fetchedInstallments.add({
//               "month_number": paymentData["month_number"],
//               "month_name": paymentData["month_name"] ?? "",
//               "installment_amount": installmentAmount,
//               "payment_amount": paidAmount,
//               "payment_status":
//                   paymentData["payment_status"] ??
//                   (paidAmount == null ? "غير مسدد" : "مسدد"),
//               "amount_paid": runningTotalPaid,
//               "remaining_amount": netPromissoryNote - runningTotalPaid,
//               "due_amount": (paidAmount != null)
//                   ? installmentAmount - paidAmount
//                   : 0.0,
//               "payment_date": paymentData["payment_date"]?.toString() ?? "",
//               "payment_note": paymentData["payment_note"] ?? "",
//               "paymentAmountController": TextEditingController(
//                 text: paidAmount != null
//                     ? NumberFormat('#,###', 'ar').format(paidAmount.toInt())
//                     : "",
//               ),
//             });
//           }
//         } else {
//           fetchedInstallments = _generateInstallments(
//             data["due_date"]?.toString() ?? "",
//             advancePayment,
//             netPromissoryNote,
//           );
//         }

//         setState(() {
//           carDetails = updatedCarDetails;
//           installments = fetchedInstallments;
//           totalPaid = runningTotalPaid;
//           totalRemaining = netPromissoryNote - runningTotalPaid;
//           totalDue = installments.fold(
//             0.0,
//             (sum, inst) => sum + (inst["due_amount"] ?? 0.0),
//           );

//           carDetails["إجمالي المدفوع"] = totalPaid;
//           carDetails["إجمالي المتبقي"] = totalRemaining;
//           carDetails["إجمالي المستحق"] = totalDue;

//           isLoading = false;
//         });
//       } else {
//         setState(() => isLoading = false);
//         print('المستند غير موجود');
//       }
//     } catch (e) {
//       setState(() => isLoading = false);
//       print("❌ خطأ: $e");
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء جلب البيانات: $e")));
//     }
//   }

//   List<Map<String, dynamic>> _generateInstallments(
//     String dueDate,
//     double advancePayment,
//     double totalAmount,
//   ) {
//     List<Map<String, dynamic>> list = [];
//     DateTime? dueDateTime;

//     try {
//       dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
//     } catch (e) {
//       dueDateTime = DateTime.now();
//     }

//     DateTime currentDate = DateTime(dueDateTime.year, dueDateTime.month, 1);
//     int totalMonths = durationMonths.floor();
//     double fractionalMonth = durationMonths - totalMonths;

//     for (int i = 0; i < totalMonths; i++) {
//       DateTime installmentDate = DateTime(
//         currentDate.year,
//         currentDate.month + i,
//         1,
//       );

//       if (installmentDate.month > 12) {
//         installmentDate = DateTime(
//           installmentDate.year + 1,
//           installmentDate.month - 12,
//           1,
//         );
//       }

//       list.add({
//         "month_number": i + 1,
//         "month_name": DateFormat('MM/yyyy').format(installmentDate),
//         "installment_amount": monthlyInstallment,
//         "payment_amount": null,
//         "payment_status": "غير مسدد",
//         "amount_paid": advancePayment,
//         "remaining_amount": totalAmount - advancePayment,
//         "due_amount": 0.0,
//         "payment_date": "",
//         "payment_note": "",
//         "paymentAmountController": TextEditingController(text: ""),
//       });
//     }

//     if (fractionalMonth > 0) {
//       double lastInstallmentAmount = monthlyInstallment * fractionalMonth;
//       lastInstallmentAmount =
//           lastInstallmentAmount - lastInstallmentAmount.floor() >= 0.5
//           ? lastInstallmentAmount.ceilToDouble()
//           : lastInstallmentAmount.floorToDouble();

//       DateTime lastInstallmentDate = DateTime(
//         currentDate.year,
//         currentDate.month + totalMonths,
//         1,
//       );

//       if (lastInstallmentDate.month > 12) {
//         lastInstallmentDate = DateTime(
//           lastInstallmentDate.year + 1,
//           lastInstallmentDate.month - 12,
//           1,
//         );
//       }

//       list.add({
//         "month_number": totalMonths + 1,
//         "month_name": DateFormat('MM/yyyy').format(lastInstallmentDate),
//         "installment_amount": lastInstallmentAmount,
//         "payment_amount": null,
//         "payment_status": "غير مسدد",
//         "amount_paid": advancePayment,
//         "remaining_amount": totalAmount - advancePayment,
//         "due_amount": 0.0,
//         "payment_date": "",
//         "payment_note": "",
//         "paymentAmountController": TextEditingController(text: ""),
//       });
//     }

//     return list;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(gradient: BrandGradients.appBar),
//         ),
//         elevation: 2,
//         centerTitle: true,
//         title: Text(
//           customerName,
//           style: const TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: BrandColors.gold,
//           ),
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
//                   installments.map((row) => row['month_number'].toString()),
//                   minWidth: 34,
//                   maxWidth: 52,
//                 );
//                 var colMonth = _measureColumnWidth(
//                   context,
//                   'الشهر',
//                   installments.map(
//                     (row) => row['month_name']?.toString() ?? '',
//                   ),
//                   minWidth: 60,
//                   maxWidth: 95,
//                 );
//                 var colInstallment = _measureColumnWidth(
//                   context,
//                   'مبلغ القسط',
//                   installments.map(
//                     (row) => NumberFormat(
//                       '#,###',
//                       'ar',
//                     ).format((row['installment_amount'] as num?) ?? 0),
//                   ),
//                   minWidth: 68,
//                   maxWidth: 120,
//                 );
//                 var colPayment = _measureColumnWidth(
//                   context,
//                   'السداد',
//                   installments.map(
//                     (row) => row['payment_amount'] != null
//                         ? NumberFormat(
//                             '#,###',
//                             'ar',
//                           ).format((row['payment_amount'] as num?) ?? 0)
//                         : 'غير مسدد',
//                   ),
//                   minWidth: 65,
//                   maxWidth: 120,
//                 );
//                 var colDate = _measureColumnWidth(
//                   context,
//                   'تاريخ السداد',
//                   installments.map(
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
//                   installments.map(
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
//                   installments.map(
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
//                   installments.map(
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
//                     colInstallment +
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
//                 colInstallment *= dataScale;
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
//                                   "مبلغ القسط",
//                                   width: colInstallment,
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
//                                   DataColumn(
//                                     label: SizedBox(width: colInstallment),
//                                   ),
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
//                                 rows: installments.map((installment) {
//                                   return DataRow(
//                                     cells: [
//                                       // م
//                                       DataCell(
//                                         SizedBox(
//                                           width: colM,
//                                           child: Center(
//                                             child: Text(
//                                               installment["month_number"]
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
//                                               installment["month_name"] ?? "",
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
//                                       // مبلغ القسط
//                                       DataCell(
//                                         SizedBox(
//                                           width: colInstallment,
//                                           child: Center(
//                                             child: Text(
//                                               NumberFormat(
//                                                 '#,###',
//                                                 'ar',
//                                               ).format(
//                                                 (installment["installment_amount"] ??
//                                                         0.0)
//                                                     .toInt(),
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
//                                               installment["payment_amount"] !=
//                                                       null
//                                                   ? NumberFormat(
//                                                       '#,###',
//                                                       'ar',
//                                                     ).format(
//                                                       (installment["payment_amount"] ??
//                                                               0)
//                                                           .toInt(),
//                                                     )
//                                                   : "غير مسدد",
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color:
//                                                     installment["payment_status"] ==
//                                                         "غير مسدد"
//                                                     ? Colors.red
//                                                     : Colors.black,
//                                                 fontWeight: FontWeight.bold,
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
//                                               (installment["payment_date"]
//                                                           ?.isEmpty ??
//                                                       true)
//                                                   ? "—"
//                                                   : installment["payment_date"],
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 color:
//                                                     (installment["payment_date"]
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
//                                                 '#,###',
//                                                 'ar',
//                                               ).format(
//                                                 (installment["amount_paid"] ??
//                                                         0.0)
//                                                     .toInt(),
//                                               ),
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     installment["payment_status"] ==
//                                                         "غير مسدد"
//                                                     ? Colors.grey
//                                                     : Colors.black,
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
//                                                 '#,###',
//                                                 'ar',
//                                               ).format(
//                                                 (installment["remaining_amount"] ??
//                                                         0.0)
//                                                     .toInt(),
//                                               ),
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 fontWeight: FontWeight.bold,
//                                                 color:
//                                                     installment["payment_status"] ==
//                                                         "غير مسدد"
//                                                     ? Colors.grey
//                                                     : Colors.black,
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
//                                                 '#,###',
//                                                 'ar',
//                                               ).format(
//                                                 (installment["due_amount"] ??
//                                                         0.0)
//                                                     .toInt(),
//                                               ),
//                                               style: TextStyle(
//                                                 fontFamily: 'Amiri',
//                                                 fontSize: 16,
//                                                 fontWeight: FontWeight.bold,
//                                                 color: () {
//                                                   if (installment["payment_amount"] ==
//                                                       null)
//                                                     return Colors.grey;
//                                                   double dueAmount =
//                                                       installment["due_amount"] ??
//                                                       0;
//                                                   if (dueAmount > 0)
//                                                     return Colors.red;
//                                                   if (dueAmount == 0)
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
//                                                 installment["payment_note"] ??
//                                                     "",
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

class PaymentScheduleScreen extends StatefulWidget {
  final String customerId;
  final String sourceCollection;

  const PaymentScheduleScreen({
    super.key,
    required this.customerId,
    this.sourceCollection = 'installments',
  });

  @override
  _PaymentScheduleScreenState createState() => _PaymentScheduleScreenState();
}

class _PaymentScheduleScreenState extends State<PaymentScheduleScreen> {
  String customerName = "تحميل...";
  double durationMonths = 0;
  double monthlyInstallment = 0.0;
  double totalPaid = 0.0;
  double totalRemaining = 0.0;
  double totalDue = 0.0;
  double netPromissoryNote = 0.0;
  double advancePayment = 0.0;
  List<Map<String, dynamic>> installments = [];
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
      setState(() => isLoading = true);

      var docSnapshot = await FirebaseFirestore.instance
          .collection(widget.sourceCollection)
          .doc(widget.customerId)
          .get();

      if (docSnapshot.exists) {
        var data = docSnapshot.data()!;

        setState(() {
          customerName = data["customer_name"] ?? "غير متوفر";
          durationMonths = (data["duration_months"] as num?)?.toDouble() ?? 0.0;
          monthlyInstallment =
              (data["monthly_installment"] as num?)?.toDouble() ?? 0.0;
          advancePayment = (data["advance_payment"] as num?)?.toDouble() ?? 0.0;
          netPromissoryNote =
              (data["net_promissory_note"] as num?)?.toDouble() ?? 0.0;
        });

        // بيانات السيارات
        List<Map<String, dynamic>> cars = [];
        if (data["cars"] != null) {
          cars = List<Map<String, dynamic>>.from(data["cars"]);
        } else {
          cars.add({
            'type': data["car_type"] ?? "-",
            'model': data["model"] ?? "-",
            'specifications': data["specifications"] ?? "-",
            'owner': data["owner"] ?? "-",
            'quantity': (data["quantity"] as num?)?.toInt() ?? 0,
            'price': (data["car_price"] as num?)?.toDouble() ?? 0.0,
            'total': (data["total_amount"] as num?)?.toDouble() ?? 0.0,
          });
        }

        Map<String, dynamic> updatedCarDetails = {
          "customer_name": customerName,
          "cars": cars,
          "رقم الكمبيالة": data["promissory_note_number"] ?? "-",
          "تاريخ الكمبيالة": data["promissory_note_date"]?.toString() ?? "-",
          "تاريخ الاستحقاق": data["due_date"]?.toString() ?? "-",
          "مبلغ الكمبيالة":
              (data["promissory_note_amount"] as num?)?.toDouble() ?? 0.0,
          "المقدم": advancePayment,
          "الخصم": (data["discount"] as num?)?.toDouble() ?? 0.0,
          "صافي الكمبيالة": netPromissoryNote,
          "القسط الشهرى": monthlyInstallment,
          "المدة بالاشهر": durationMonths,
          "المدة بالسنوات": (durationMonths / 12).toStringAsFixed(2),
          "إجمالي المدفوع": advancePayment,
          "إجمالي المتبقي": netPromissoryNote - advancePayment,
          "إجمالي المستحق": 0.0,
          "الربح الشهرى": (data["monthly_profit"] as num?)?.toDouble() ?? 0.0,
          "الربح السنوي": (data["annual_profit"] as num?)?.toDouble() ?? 0.0,
          "النسبة المئوية": (data["percentage"] as num?)?.toDouble() ?? 0.0,
          "اجمالى الربح": (data["total_profit"] as num?)?.toDouble() ?? 0.0,
          "الملاحظات": data["notes"] ?? "-",
          "رقم الهوية": data["search"] ?? "-",
          "إجمالي السيارات": data["total_cars_amount"],
          "phone_number": data["phone_number"] ?? "",
          "رقم الجوال": data["phone_number"] ?? "",
        };

        // جلب الأقساط
        var paymentsSnapshot = await FirebaseFirestore.instance
            .collection(widget.sourceCollection)
            .doc(widget.customerId)
            .collection("payments")
            .orderBy("month_number")
            .get();

        List<Map<String, dynamic>> fetchedInstallments = [];
        double runningTotalPaid = advancePayment;

        if (paymentsSnapshot.docs.isNotEmpty) {
          for (var doc in paymentsSnapshot.docs) {
            var paymentData = doc.data();
            double? paidAmount = (paymentData["payment_amount"] as num?)
                ?.toDouble();
            double installmentAmount =
                (paymentData["installment_amount"] as num?)?.toDouble() ?? 0.0;

            if (paidAmount != null) {
              runningTotalPaid += paidAmount;
            }

            fetchedInstallments.add({
              "month_number": paymentData["month_number"],
              "month_name": paymentData["month_name"] ?? "",
              "installment_amount": installmentAmount,
              "payment_amount": paidAmount,
              "payment_status":
                  paymentData["payment_status"] ??
                  (paidAmount == null ? "غير مسدد" : "مسدد"),
              "amount_paid": runningTotalPaid,
              "remaining_amount": netPromissoryNote - runningTotalPaid,
              "due_amount": (paidAmount != null)
                  ? installmentAmount - paidAmount
                  : 0.0,
              "payment_date": paymentData["payment_date"]?.toString() ?? "",
              "payment_note": paymentData["payment_note"] ?? "",
              "paymentAmountController": TextEditingController(
                text: paidAmount != null ? _formatNumber(paidAmount) : "",
              ),
            });
          }
        } else {
          fetchedInstallments = _generateInstallments(
            data["due_date"]?.toString() ?? "",
            advancePayment,
            netPromissoryNote,
          );
        }

        setState(() {
          carDetails = updatedCarDetails;
          installments = fetchedInstallments;
          totalPaid = runningTotalPaid;
          totalRemaining = netPromissoryNote - runningTotalPaid;
          totalDue = installments.fold(
            0.0,
            (sum, inst) => sum + (inst["due_amount"] ?? 0.0),
          );

          carDetails["إجمالي المدفوع"] = totalPaid;
          carDetails["إجمالي المتبقي"] = totalRemaining;
          carDetails["إجمالي المستحق"] = totalDue;

          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        print('المستند غير موجود');
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("❌ خطأ: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("حدث خطأ أثناء جلب البيانات: $e")));
    }
  }

  List<Map<String, dynamic>> _generateInstallments(
    String dueDate,
    double advancePayment,
    double totalAmount,
  ) {
    List<Map<String, dynamic>> list = [];
    DateTime? dueDateTime;

    try {
      dueDateTime = DateFormat("yyyy-MM-dd").parse(dueDate);
    } catch (e) {
      dueDateTime = DateTime.now();
    }

    DateTime currentDate = DateTime(dueDateTime.year, dueDateTime.month, 1);
    int totalMonths = durationMonths.floor();
    double fractionalMonth = durationMonths - totalMonths;

    for (int i = 0; i < totalMonths; i++) {
      DateTime installmentDate = DateTime(
        currentDate.year,
        currentDate.month + i,
        1,
      );

      if (installmentDate.month > 12) {
        installmentDate = DateTime(
          installmentDate.year + 1,
          installmentDate.month - 12,
          1,
        );
      }

      list.add({
        "month_number": i + 1,
        "month_name": DateFormat('MM/yyyy').format(installmentDate),
        "installment_amount": monthlyInstallment,
        "payment_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": advancePayment,
        "remaining_amount": totalAmount - advancePayment,
        "due_amount": 0.0,
        "payment_date": "",
        "payment_note": "",
        "paymentAmountController": TextEditingController(text: ""),
      });
    }

    if (fractionalMonth > 0) {
      double lastInstallmentAmount = monthlyInstallment * fractionalMonth;
      lastInstallmentAmount =
          lastInstallmentAmount - lastInstallmentAmount.floor() >= 0.5
          ? lastInstallmentAmount.ceilToDouble()
          : lastInstallmentAmount.floorToDouble();

      DateTime lastInstallmentDate = DateTime(
        currentDate.year,
        currentDate.month + totalMonths,
        1,
      );

      if (lastInstallmentDate.month > 12) {
        lastInstallmentDate = DateTime(
          lastInstallmentDate.year + 1,
          lastInstallmentDate.month - 12,
          1,
        );
      }

      list.add({
        "month_number": totalMonths + 1,
        "month_name": DateFormat('MM/yyyy').format(lastInstallmentDate),
        "installment_amount": lastInstallmentAmount,
        "payment_amount": null,
        "payment_status": "غير مسدد",
        "amount_paid": advancePayment,
        "remaining_amount": totalAmount - advancePayment,
        "due_amount": 0.0,
        "payment_date": "",
        "payment_note": "",
        "paymentAmountController": TextEditingController(text: ""),
      });
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: BrandGradients.appBar),
        ),
        elevation: 2,
        centerTitle: true,
        title: Text(
          customerName,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: BrandColors.gold,
          ),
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
                  installments.map((row) => row['month_number'].toString()),
                  minWidth: 34,
                  maxWidth: 52,
                );
                var colMonth = _measureColumnWidth(
                  context,
                  'الشهر',
                  installments.map(
                    (row) => row['month_name']?.toString() ?? '',
                  ),
                  minWidth: 60,
                  maxWidth: 95,
                );
                var colInstallment = _measureColumnWidth(
                  context,
                  'مبلغ القسط',
                  installments.map(
                    (row) => _formatNumber(row['installment_amount'] ?? 0),
                  ),
                  minWidth: 68,
                  maxWidth: 120,
                );
                var colPayment = _measureColumnWidth(
                  context,
                  'السداد',
                  installments.map(
                    (row) => row['payment_amount'] != null
                        ? _formatNumber(row['payment_amount'])
                        : 'غير مسدد',
                  ),
                  minWidth: 65,
                  maxWidth: 120,
                );
                var colDate = _measureColumnWidth(
                  context,
                  'تاريخ السداد',
                  installments.map(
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
                  installments.map(
                    (row) => _formatNumber(row['amount_paid'] ?? 0),
                  ),
                  minWidth: 62,
                  maxWidth: 110,
                );
                var colRemaining = _measureColumnWidth(
                  context,
                  'المتبقي',
                  installments.map(
                    (row) => _formatNumber(row['remaining_amount'] ?? 0),
                  ),
                  minWidth: 62,
                  maxWidth: 110,
                );
                var colDue = _measureColumnWidth(
                  context,
                  'المستحق',
                  installments.map(
                    (row) => _formatNumber(row['due_amount'] ?? 0),
                  ),
                  minWidth: 62,
                  maxWidth: 110,
                );
                final double naturalDataWidth =
                    colM +
                    colMonth +
                    colInstallment +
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
                colInstallment *= dataScale;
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
                                  "مبلغ القسط",
                                  width: colInstallment,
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
                                  DataColumn(
                                    label: SizedBox(width: colInstallment),
                                  ),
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
                                rows: installments.map((installment) {
                                  return DataRow(
                                    cells: [
                                      // م
                                      DataCell(
                                        SizedBox(
                                          width: colM,
                                          child: Center(
                                            child: Text(
                                              installment["month_number"]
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
                                              installment["month_name"] ?? "",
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
                                      // مبلغ القسط
                                      DataCell(
                                        SizedBox(
                                          width: colInstallment,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                installment["installment_amount"] ??
                                                    0.0,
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
                                              installment["payment_amount"] !=
                                                      null
                                                  ? _formatNumber(
                                                      installment["payment_amount"],
                                                    )
                                                  : "غير مسدد",
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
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
                                              (installment["payment_date"]
                                                          ?.isEmpty ??
                                                      true)
                                                  ? "—"
                                                  : installment["payment_date"],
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
                                                installment["amount_paid"] ??
                                                    0.0,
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
                                      // المتبقي
                                      DataCell(
                                        SizedBox(
                                          width: colRemaining,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                installment["remaining_amount"] ??
                                                    0.0,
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
                                      // المستحق
                                      DataCell(
                                        SizedBox(
                                          width: colDue,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                installment["due_amount"] ??
                                                    0.0,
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
                                                installment["payment_note"] ??
                                                    "",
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

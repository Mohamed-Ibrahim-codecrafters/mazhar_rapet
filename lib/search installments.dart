// import 'package:mazhar_client/brand.dart';

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:mazhar_client/installment%20details.dart';

// class Search_Installments extends StatefulWidget {
//   @override
//   _Search_InstallmentsState createState() => _Search_InstallmentsState();
// }

// class _Search_InstallmentsState extends State<Search_Installments> {
//   final TextEditingController _controller = TextEditingController();
//   List<Map<String, dynamic>> _searchResults = [];
//   bool _isSearching = false;
//   String _errorMessage = '';
//   Map<String, dynamic>? _selectedCustomerData;
//   List<Map<String, dynamic>> _customerCars = [];

//   // 🏷️ خريطة تحويل اسم الكوليكشن لاسم عربي
//   static const Map<String, String> kSourceLabels = {
//     'installments': 'الأقساط الجارية',
//     'ex_installments': 'الأقساط المنتهية',
//     'm_installments': 'الأقساط المتعسرة',
//   };

//   // 🎨 ألوان الشارات حسب المصدر
//   static const Map<String, Color> kSourceColors = {
//     'installments': BrandColors.teal,
//     'ex_installments': BrandColors.gold,
//     'm_installments': BrandColors.deepTeal,
//   };

//   String _getSourceLabel(String? source) {
//     return kSourceLabels[source] ?? 'غير معروف';
//   }

//   Color _getSourceColor(String? source) {
//     return kSourceColors[source] ?? Colors.grey;
//   }

//   // 🕒 تحويل أي قيمة timestamp لـ DateTime
//   DateTime? _parseTimestamp(dynamic value) {
//     if (value == null) return null;
//     if (value is Timestamp) return value.toDate();
//     if (value is DateTime) return value;
//     if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
//     if (value is String) return DateTime.tryParse(value);
//     return null;
//   }

//   // 🔽 ترتيب النتائج من الأحدث للأقدم
//   void _sortByTimestampDesc(List<Map<String, dynamic>> results) {
//     results.sort((a, b) {
//       final ta = _parseTimestamp(a['timestamp']);
//       final tb = _parseTimestamp(b['timestamp']);
//       if (ta == null && tb == null) return 0;
//       if (ta == null) return 1;
//       if (tb == null) return -1;
//       return tb.compareTo(ta);
//     });
//   }

//   Future<void> _searchInstallments(String query) async {
//     final trimmedQuery = query.trim();

//     if (trimmedQuery.isEmpty) {
//       setState(() {
//         _searchResults = [];
//         _isSearching = false;
//         _errorMessage = '';
//         _selectedCustomerData = null;
//       });
//       return;
//     }

//     setState(() {
//       _isSearching = true;
//       _searchResults = [];
//       _errorMessage = '';
//       _selectedCustomerData = null;
//     });

//     try {
//       // 🔍 البحث في الـ 3 كوليكشنز
//       QuerySnapshot snapshot = await FirebaseFirestore.instance
//           .collection('installments')
//           .where('search', isEqualTo: trimmedQuery)
//           .orderBy('timestamp', descending: true)
//           .get();

//       QuerySnapshot mSnapshot = await FirebaseFirestore.instance
//           .collection('m_installments')
//           .where('search', isEqualTo: trimmedQuery)
//           .orderBy('timestamp', descending: true)
//           .get();

//       QuerySnapshot exSnapshot = await FirebaseFirestore.instance
//           .collection('ex_installments')
//           .where('search', isEqualTo: trimmedQuery)
//           .orderBy('timestamp', descending: true)
//           .get();

//       // محاولة ثانية: البحث كرقم
//       if (snapshot.docs.isEmpty &&
//           mSnapshot.docs.isEmpty &&
//           exSnapshot.docs.isEmpty) {
//         final numQuery = num.tryParse(trimmedQuery);
//         if (numQuery != null) {
//           snapshot = await FirebaseFirestore.instance
//               .collection('installments')
//               .where('search', isEqualTo: numQuery)
//               .orderBy('timestamp', descending: true)
//               .get();
//           mSnapshot = await FirebaseFirestore.instance
//               .collection('m_installments')
//               .where('search', isEqualTo: numQuery)
//               .orderBy('timestamp', descending: true)
//               .get();
//           exSnapshot = await FirebaseFirestore.instance
//               .collection('ex_installments')
//               .where('search', isEqualTo: numQuery)
//               .orderBy('timestamp', descending: true)
//               .get();
//         }
//       }

//       // محاولة ثالثة: بحث جزئي
//       if (snapshot.docs.isEmpty &&
//           mSnapshot.docs.isEmpty &&
//           exSnapshot.docs.isEmpty) {
//         snapshot = await FirebaseFirestore.instance
//             .collection('installments')
//             .where('search', isGreaterThanOrEqualTo: trimmedQuery)
//             .where('search', isLessThanOrEqualTo: trimmedQuery + '\uf8ff')
//             .orderBy('search')
//             .orderBy('timestamp', descending: true)
//             .get();
//         mSnapshot = await FirebaseFirestore.instance
//             .collection('m_installments')
//             .where('search', isGreaterThanOrEqualTo: trimmedQuery)
//             .where('search', isLessThanOrEqualTo: trimmedQuery + '\uf8ff')
//             .orderBy('search')
//             .orderBy('timestamp', descending: true)
//             .get();
//         exSnapshot = await FirebaseFirestore.instance
//             .collection('ex_installments')
//             .where('search', isGreaterThanOrEqualTo: trimmedQuery)
//             .where('search', isLessThanOrEqualTo: trimmedQuery + '\uf8ff')
//             .orderBy('search')
//             .orderBy('timestamp', descending: true)
//             .get();
//       }

//       // 🧩 دمج النتائج
//       final combinedResults = [
//         ...snapshot.docs.map(
//           (doc) => {
//             'id': doc.id,
//             'source': 'installments',
//             ...doc.data() as Map<String, dynamic>,
//           },
//         ),
//         ...mSnapshot.docs.map(
//           (doc) => {
//             'id': doc.id,
//             'source': 'm_installments',
//             ...doc.data() as Map<String, dynamic>,
//           },
//         ),
//         ...exSnapshot.docs.map(
//           (doc) => {
//             'id': doc.id,
//             'source': 'ex_installments',
//             ...doc.data() as Map<String, dynamic>,
//           },
//         ),
//       ];

//       // 🔽 ترتيب نهائي من الأحدث للأقدم
//       _sortByTimestampDesc(combinedResults);

//       setState(() {
//         _searchResults = combinedResults;
//         _isSearching = false;

//         if (_searchResults.isEmpty) {
//           _errorMessage = 'لا توجد نتائج لـ "$trimmedQuery"';
//         } else if (_searchResults.length == 1) {
//           _showCustomerDetails(_searchResults.first);
//         }
//       });
//     } catch (e) {
//       setState(() {
//         _isSearching = false;
//         _errorMessage = 'حدث خطأ: ${e.toString()}';
//       });
//     }
//   }

//   Future<void> _showCustomerDetails(Map<String, dynamic> customerData) async {
//     setState(() {
//       _selectedCustomerData = customerData;
//       _customerCars = customerData['cars'] != null
//           ? List<Map<String, dynamic>>.from(customerData['cars'])
//           : [
//               {
//                 'type': customerData['car_type'] ?? "-",
//                 'model': customerData['model'] ?? "-",
//                 'specifications': customerData['specifications'] ?? "-",
//                 'owner': customerData['owner'] ?? "-",
//                 'quantity': (customerData['quantity'] as num?)?.toInt() ?? 0,
//                 'price': (customerData['car_price'] as num?)?.toDouble() ?? 0.0,
//                 'total':
//                     (customerData['total_amount'] as num?)?.toDouble() ?? 0.0,
//               },
//             ];
//     });
//   }

//   void _showPaymentSchedule() {
//     if (_selectedCustomerData == null) return;
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => PaymentScheduleScreen(
//           customerId: _selectedCustomerData!['id'],
//           sourceCollection: _selectedCustomerData!['source'] ?? 'installments',
//         ),
//       ),
//     );
//   }

//   String _formatNumber(dynamic value) {
//     try {
//       final number = value is num
//           ? value
//           : double.tryParse(value.toString()) ?? 0;
//       return NumberFormat('#,###', 'ar').format(number);
//     } catch (e) {
//       return '0';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.transparent,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(gradient: BrandGradients.appBar),
//         ),
//         elevation: 2,
//         centerTitle: true,
//         title: const Text(
//           'TIBR | الأقساط',
//           style: TextStyle(
//             fontFamily: 'Amiri',
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: BrandColors.gold,
//           ),
//         ),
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
//         leading: _selectedCustomerData != null
//             ? IconButton(
//                 tooltip: 'العودة إلى نتائج البحث',
//                 icon: const Icon(Icons.arrow_back, color: BrandColors.gold),
//                 onPressed: () => setState(() => _selectedCustomerData = null),
//               )
//             : const BackButton(color: BrandColors.gold),
//       ),
//       body: Column(
//         children: [
//           const SizedBox(height: 16),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: BrandColors.surface,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Center(
//                 child: TextField(
//                   controller: _controller,
//                   onSubmitted: _searchInstallments,
//                   style: const TextStyle(
//                     color: BrandColors.ink,
//                     fontFamily: 'Amiri',
//                   ),
//                   textAlign: TextAlign.center,
//                   decoration: InputDecoration(
//                     hintText: 'ابحث برقم الهوية...',
//                     hintStyle: const TextStyle(
//                       color: BrandColors.muted,
//                       fontFamily: 'Amiri',
//                     ),
//                     prefixIcon: IconButton(
//                       icon: const Icon(Icons.search, color: BrandColors.teal),
//                       onPressed: () {
//                         _searchInstallments(_controller.text);
//                       },
//                     ),
//                     border: InputBorder.none,
//                     contentPadding: const EdgeInsets.symmetric(vertical: 16),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 10),
//           if (_controller.text.isEmpty &&
//               !_isSearching &&
//               _selectedCustomerData == null)
//             const Padding(
//               padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//               child: Text(
//                 '💡 فى حالة الهاتف استخدم وضع تدوير الشاشة لرؤية أفضل للجدول.',
//                 style: TextStyle(
//                   fontFamily: 'Amiri',
//                   fontSize: 16,
//                   color: BrandColors.muted,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//           if (_errorMessage.isNotEmpty)
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 8),
//               child: Text(
//                 _errorMessage,
//                 style: const TextStyle(
//                   color: Colors.redAccent,
//                   fontFamily: 'Amiri',
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           if (_isSearching)
//             const Expanded(
//               child: Center(
//                 child: CircularProgressIndicator(color: BrandColors.gold),
//               ),
//             )
//           else if (_selectedCustomerData != null)
//             Expanded(child: _buildCustomerDetails())
//           else if (_searchResults.isNotEmpty)
//             Expanded(
//               child: ListView.builder(
//                 itemCount: _searchResults.length,
//                 itemBuilder: (context, index) {
//                   final customer = _searchResults[index];
//                   final source = customer['source'] as String?;
//                   final sourceLabel = _getSourceLabel(source);
//                   final sourceColor = _getSourceColor(source);

//                   return Card(
//                     color: BrandColors.deepTeal,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     margin: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 8,
//                     ),
//                     child: ListTile(
//                       title: Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               customer['customer_name'] ?? 'اسم غير معروف',
//                               style: const TextStyle(
//                                 fontFamily: 'Amiri',
//                                 fontSize: 18,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: sourceColor,
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Text(
//                               sourceLabel,
//                               style: const TextStyle(
//                                 fontFamily: 'Amiri',
//                                 fontSize: 12,
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       subtitle: Text(
//                         'رقم الهوية: ${customer['search'] ?? '-'}',
//                         style: const TextStyle(
//                           fontFamily: 'Amiri',
//                           color: Colors.white70,
//                         ),
//                       ),
//                       trailing: const Icon(
//                         Icons.arrow_forward_ios,
//                         color: BrandColors.gold,
//                       ),
//                       onTap: () => _showCustomerDetails(customer),
//                     ),
//                   );
//                 },
//               ),
//             )
//           else
//             const Expanded(
//               child: Center(
//                 child: Text(
//                   'اكتب رقم الهوية في الأعلى',
//                   style: TextStyle(
//                     color: BrandColors.muted,
//                     fontSize: 18,
//                     fontFamily: 'Amiri',
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCustomerDetails() {
//     final customer = _selectedCustomerData!;
//     final source = customer['source'] as String?;

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final contentWidth = constraints.maxWidth > 1100
//             ? 1100.0
//             : constraints.maxWidth;
//         final metricColumns = contentWidth >= 900
//             ? 4
//             : contentWidth >= 400
//             ? 2
//             : 1;
//         final metricSpacing = 12.0;
//         final metricWidth =
//             (contentWidth - metricSpacing * (metricColumns - 1)) /
//             metricColumns;

//         return ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             Center(
//               child: SizedBox(
//                 width: contentWidth,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [BrandColors.teal, BrandColors.teal],
//                           begin: Alignment.topRight,
//                           end: Alignment.bottomLeft,
//                         ),
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(
//                           color: BrandColors.gold.withOpacity(.35),
//                         ),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Wrap(
//                             spacing: 10,
//                             runSpacing: 8,
//                             crossAxisAlignment: WrapCrossAlignment.center,
//                             children: [
//                               Text(
//                                 customer['customer_name'] ?? 'اسم غير معروف',
//                                 style: const TextStyle(
//                                   fontFamily: 'Amiri',
//                                   fontSize: 24,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 12,
//                                   vertical: 5,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: _getSourceColor(source),
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 child: Text(
//                                   _getSourceLabel(source),
//                                   style: const TextStyle(
//                                     fontFamily: 'Amiri',
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 8),
//                           Text(
//                             'رقم الهوية  ${customer['search'] ?? '-'}',
//                             style: const TextStyle(
//                               fontFamily: 'Amiri',
//                               fontSize: 16,
//                               color: Colors.white70,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Wrap(
//                       spacing: metricSpacing,
//                       runSpacing: metricSpacing,
//                       children: [
//                         _saleMetricCard(
//                           'صافي الكمبيالة',
//                           _formatNumber(customer['net_promissory_note']),
//                           Icons.receipt_long,
//                           BrandColors.gold,
//                           metricWidth,
//                         ),
//                         _saleMetricCard(
//                           'القسط الشهري',
//                           _formatNumber(customer['monthly_installment']),
//                           Icons.calendar_month,
//                           Colors.lightBlueAccent,
//                           metricWidth,
//                         ),
//                         _saleMetricCard(
//                           'إجمالي المتبقي',
//                           _formatNumber(customer['total_remaining']),
//                           Icons.account_balance_wallet,
//                           Colors.orangeAccent,
//                           metricWidth,
//                         ),
//                         _saleMetricCard(
//                           'إجمالي المستحق',
//                           _formatNumber(customer['total_due']),
//                           Icons.pending_actions,
//                           Colors.redAccent,
//                           metricWidth,
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     _infoCard('بيانات البيع والكمبيالة', [
//                       _row(
//                         'رقم الكمبيالة',
//                         customer['promissory_note_number']?.toString() ?? '-',
//                       ),
//                       _row(
//                         'تاريخ الكمبيالة',
//                         customer['promissory_note_date']?.toString() ?? '-',
//                       ),
//                       _row(
//                         'تاريخ الاستحقاق',
//                         customer['due_date']?.toString() ?? '-',
//                       ),
//                       _row(
//                         'قيمة البيع',
//                         _formatNumber(customer['promissory_note_amount']),
//                       ),
//                       _row(
//                         'المقدم',
//                         _formatNumber(customer['advance_payment']),
//                       ),
//                       _row('الخصم', _formatNumber(customer['discount'])),
//                       _row(
//                         'مدة السداد',
//                         '${customer['duration_months'] ?? '-'} شهر',
//                       ),
//                     ]),
//                     _infoCard(
//                       'السيارات في هذه البيعة',
//                       _customerCars.asMap().entries.expand((entry) {
//                         final index = entry.key;
//                         final car = entry.value;
//                         return [
//                           if (_customerCars.length > 1)
//                             Padding(
//                               padding: const EdgeInsets.only(top: 8, bottom: 4),
//                               child: Text(
//                                 'السيارة ${index + 1}',
//                                 style: const TextStyle(
//                                   fontFamily: 'Amiri',
//                                   color: BrandColors.gold,
//                                   fontSize: 17,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           _row(
//                             'النوع والموديل',
//                             '${car['type'] ?? '-'} ${car['model'] ?? ''}',
//                           ),
//                           _row(
//                             'المواصفات',
//                             car['specifications']?.toString() ?? '-',
//                           ),
//                           _row('الكمية', (car['quantity'] ?? 0).toString()),
//                           if (index < _customerCars.length - 1)
//                             const Divider(color: Colors.white24, height: 20),
//                         ];
//                       }).toList(),
//                     ),
//                     _infoCard('ملخص السداد', [
//                       _row(
//                         'إجمالي المدفوع',
//                         _formatNumber(customer['total_paid']),
//                       ),
//                       _row(
//                         'إجمالي المتبقي',
//                         _formatNumber(customer['total_remaining']),
//                       ),
//                       _row(
//                         'إجمالي المستحق',
//                         _formatNumber(customer['total_due']),
//                       ),
//                     ]),
//                     const SizedBox(height: 4),
//                     ElevatedButton.icon(
//                       onPressed: _showPaymentSchedule,
//                       icon: const Icon(Icons.calendar_month),
//                       label: const Text(
//                         'عرض جدول السداد',
//                         style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: BrandColors.gold,
//                         foregroundColor: Colors.black,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _saleMetricCard(
//     String title,
//     String value,
//     IconData icon,
//     Color accent,
//     double width,
//   ) {
//     return Container(
//       width: width,
//       constraints: const BoxConstraints(minHeight: 118),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: BrandColors.teal,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: accent.withOpacity(.35)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Icon(icon, color: accent, size: 23),
//           const SizedBox(height: 8),
//           Text(
//             title,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 15,
//               color: Colors.white70,
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 21,
//               fontWeight: FontWeight.bold,
//               color: accent,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _infoCard(String title, List<Widget> children) {
//     return Card(
//       color: BrandColors.deepTeal,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//       margin: const EdgeInsets.only(bottom: 16),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: const TextStyle(
//                 fontFamily: 'Amiri',
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: BrandColors.gold,
//               ),
//             ),
//             const SizedBox(height: 10),
//             ...children,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _row(String label, String value) {
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.symmetric(vertical: 4),
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       decoration: BoxDecoration(
//         color: BrandColors.deepTeal,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: Colors.white.withOpacity(.06)),
//       ),
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           final isCompact = constraints.maxWidth < 520;
//           final labelText = Text(
//             label,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 16,
//               color: BrandColors.gold,
//               fontWeight: FontWeight.bold,
//             ),
//             softWrap: true,
//           );
//           final valueText = Text(
//             value,
//             textAlign: isCompact ? TextAlign.start : TextAlign.end,
//             style: const TextStyle(
//               fontFamily: 'Amiri',
//               fontSize: 17,
//               color: BrandColors.gold,
//               fontWeight: FontWeight.w600,
//             ),
//             softWrap: true,
//           );

//           if (isCompact) {
//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [labelText, const SizedBox(height: 3), valueText],
//             );
//           }

//           return Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(flex: 2, child: labelText),
//               const SizedBox(width: 12),
//               Expanded(flex: 3, child: valueText),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
import 'package:mazhar_client/brand.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:mazhar_client/installment%20details.dart';

class Search_Installments extends StatefulWidget {
  @override
  _Search_InstallmentsState createState() => _Search_InstallmentsState();
}

class _Search_InstallmentsState extends State<Search_Installments> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  String _errorMessage = '';
  Map<String, dynamic>? _selectedCustomerData;
  List<Map<String, dynamic>> _customerCars = [];

  // 🏷️ خريطة تحويل اسم الكوليكشن لاسم عربي
  static const Map<String, String> kSourceLabels = {
    'installments': 'الأقساط الجارية',
    'ex_installments': 'الأقساط المنتهية',
    'm_installments': 'الأقساط المتعسرة',
  };

  // 🎨 ألوان الشارات حسب المصدر
  static const Map<String, Color> kSourceColors = {
    'installments': BrandColors.teal,
    'ex_installments': BrandColors.gold,
    'm_installments': BrandColors.deepTeal,
  };

  String _getSourceLabel(String? source) {
    return kSourceLabels[source] ?? 'غير معروف';
  }

  Color _getSourceColor(String? source) {
    return kSourceColors[source] ?? Colors.grey;
  }

  // 🕒 تحويل أي قيمة timestamp لـ DateTime
  DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  // 🔽 ترتيب النتائج من الأحدث للأقدم
  void _sortByTimestampDesc(List<Map<String, dynamic>> results) {
    results.sort((a, b) {
      final ta = _parseTimestamp(a['timestamp']);
      final tb = _parseTimestamp(b['timestamp']);
      if (ta == null && tb == null) return 0;
      if (ta == null) return 1;
      if (tb == null) return -1;
      return tb.compareTo(ta);
    });
  }

  Future<void> _searchInstallments(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
        _errorMessage = '';
        _selectedCustomerData = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchResults = [];
      _errorMessage = '';
      _selectedCustomerData = null;
    });

    try {
      // 🔍 البحث في الـ 3 كوليكشنز
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('installments')
          .where('search', isEqualTo: trimmedQuery)
          .orderBy('timestamp', descending: true)
          .get();

      QuerySnapshot mSnapshot = await FirebaseFirestore.instance
          .collection('m_installments')
          .where('search', isEqualTo: trimmedQuery)
          .orderBy('timestamp', descending: true)
          .get();

      QuerySnapshot exSnapshot = await FirebaseFirestore.instance
          .collection('ex_installments')
          .where('search', isEqualTo: trimmedQuery)
          .orderBy('timestamp', descending: true)
          .get();

      // محاولة ثانية: البحث كرقم
      if (snapshot.docs.isEmpty &&
          mSnapshot.docs.isEmpty &&
          exSnapshot.docs.isEmpty) {
        final numQuery = num.tryParse(trimmedQuery);
        if (numQuery != null) {
          snapshot = await FirebaseFirestore.instance
              .collection('installments')
              .where('search', isEqualTo: numQuery)
              .orderBy('timestamp', descending: true)
              .get();
          mSnapshot = await FirebaseFirestore.instance
              .collection('m_installments')
              .where('search', isEqualTo: numQuery)
              .orderBy('timestamp', descending: true)
              .get();
          exSnapshot = await FirebaseFirestore.instance
              .collection('ex_installments')
              .where('search', isEqualTo: numQuery)
              .orderBy('timestamp', descending: true)
              .get();
        }
      }

      // محاولة ثالثة: بحث جزئي
      if (snapshot.docs.isEmpty &&
          mSnapshot.docs.isEmpty &&
          exSnapshot.docs.isEmpty) {
        snapshot = await FirebaseFirestore.instance
            .collection('installments')
            .where('search', isGreaterThanOrEqualTo: trimmedQuery)
            .where('search', isLessThanOrEqualTo: trimmedQuery + '\uf8ff')
            .orderBy('search')
            .orderBy('timestamp', descending: true)
            .get();
        mSnapshot = await FirebaseFirestore.instance
            .collection('m_installments')
            .where('search', isGreaterThanOrEqualTo: trimmedQuery)
            .where('search', isLessThanOrEqualTo: trimmedQuery + '\uf8ff')
            .orderBy('search')
            .orderBy('timestamp', descending: true)
            .get();
        exSnapshot = await FirebaseFirestore.instance
            .collection('ex_installments')
            .where('search', isGreaterThanOrEqualTo: trimmedQuery)
            .where('search', isLessThanOrEqualTo: trimmedQuery + '\uf8ff')
            .orderBy('search')
            .orderBy('timestamp', descending: true)
            .get();
      }

      // 🧩 دمج النتائج
      final combinedResults = [
        ...snapshot.docs.map(
          (doc) => {
            'id': doc.id,
            'source': 'installments',
            ...doc.data() as Map<String, dynamic>,
          },
        ),
        ...mSnapshot.docs.map(
          (doc) => {
            'id': doc.id,
            'source': 'm_installments',
            ...doc.data() as Map<String, dynamic>,
          },
        ),
        ...exSnapshot.docs.map(
          (doc) => {
            'id': doc.id,
            'source': 'ex_installments',
            ...doc.data() as Map<String, dynamic>,
          },
        ),
      ];

      // 🔽 ترتيب نهائي من الأحدث للأقدم
      _sortByTimestampDesc(combinedResults);

      setState(() {
        _searchResults = combinedResults;
        _isSearching = false;

        if (_searchResults.isEmpty) {
          _errorMessage = 'لا توجد نتائج لـ "$trimmedQuery"';
        } else if (_searchResults.length == 1) {
          _showCustomerDetails(_searchResults.first);
        }
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
        _errorMessage = 'حدث خطأ: ${e.toString()}';
      });
    }
  }

  Future<void> _showCustomerDetails(Map<String, dynamic> customerData) async {
    setState(() {
      _selectedCustomerData = customerData;
      _customerCars = customerData['cars'] != null
          ? List<Map<String, dynamic>>.from(customerData['cars'])
          : [
              {
                'type': customerData['car_type'] ?? "-",
                'model': customerData['model'] ?? "-",
                'specifications': customerData['specifications'] ?? "-",
                'owner': customerData['owner'] ?? "-",
                'quantity': (customerData['quantity'] as num?)?.toInt() ?? 0,
                'price': (customerData['car_price'] as num?)?.toDouble() ?? 0.0,
                'total':
                    (customerData['total_amount'] as num?)?.toDouble() ?? 0.0,
              },
            ];
    });
  }

  void _showPaymentSchedule() {
    if (_selectedCustomerData == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScheduleScreen(
          customerId: _selectedCustomerData!['id'],
          sourceCollection: _selectedCustomerData!['source'] ?? 'installments',
        ),
      ),
    );
  }

  // ✅ تنسيق الأرقام مع دعم الكسور (بدون تقريب)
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: BrandGradients.appBar),
        ),
        elevation: 2,
        centerTitle: true,
        title: const Text(
          'TIBR | الأقساط',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BrandColors.gold,
          ),
        ),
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
        leading: _selectedCustomerData != null
            ? IconButton(
                tooltip: 'العودة إلى نتائج البحث',
                icon: const Icon(Icons.arrow_back, color: BrandColors.gold),
                onPressed: () => setState(() => _selectedCustomerData = null),
              )
            : const BackButton(color: BrandColors.gold),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: BrandColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: TextField(
                  controller: _controller,
                  onSubmitted: _searchInstallments,
                  style: const TextStyle(
                    color: BrandColors.ink,
                    fontFamily: 'Amiri',
                  ),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    hintText: 'ابحث برقم الهوية...',
                    hintStyle: const TextStyle(
                      color: BrandColors.muted,
                      fontFamily: 'Amiri',
                    ),
                    prefixIcon: IconButton(
                      icon: const Icon(Icons.search, color: BrandColors.teal),
                      onPressed: () {
                        _searchInstallments(_controller.text);
                      },
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (_controller.text.isEmpty &&
              !_isSearching &&
              _selectedCustomerData == null)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                '💡 فى حالة الهاتف استخدم وضع تدوير الشاشة لرؤية أفضل للجدول.',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 16,
                  color: BrandColors.muted,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          if (_errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _errorMessage,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (_isSearching)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: BrandColors.gold),
              ),
            )
          else if (_selectedCustomerData != null)
            Expanded(child: _buildCustomerDetails())
          else if (_searchResults.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final customer = _searchResults[index];
                  final source = customer['source'] as String?;
                  final sourceLabel = _getSourceLabel(source);
                  final sourceColor = _getSourceColor(source);

                  return Card(
                    color: BrandColors.deepTeal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              customer['customer_name'] ?? 'اسم غير معروف',
                              style: const TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: sourceColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              sourceLabel,
                              style: const TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text(
                        'رقم الهوية: ${customer['search'] ?? '-'}',
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          color: Colors.white70,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        color: BrandColors.gold,
                      ),
                      onTap: () => _showCustomerDetails(customer),
                    ),
                  );
                },
              ),
            )
          else
            const Expanded(
              child: Center(
                child: Text(
                  'اكتب رقم الهوية في الأعلى',
                  style: TextStyle(
                    color: BrandColors.muted,
                    fontSize: 18,
                    fontFamily: 'Amiri',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCustomerDetails() {
    final customer = _selectedCustomerData!;
    final source = customer['source'] as String?;

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = constraints.maxWidth > 1100
            ? 1100.0
            : constraints.maxWidth;
        final metricColumns = contentWidth >= 900
            ? 4
            : contentWidth >= 400
            ? 2
            : 1;
        final metricSpacing = 12.0;
        final metricWidth =
            (contentWidth - metricSpacing * (metricColumns - 1)) /
            metricColumns;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: SizedBox(
                width: contentWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [BrandColors.teal, BrandColors.teal],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: BrandColors.gold.withOpacity(.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                customer['customer_name'] ?? 'اسم غير معروف',
                                style: const TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: _getSourceColor(source),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _getSourceLabel(source),
                                  style: const TextStyle(
                                    fontFamily: 'Amiri',
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'رقم الهوية  ${customer['search'] ?? '-'}',
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: metricSpacing,
                      runSpacing: metricSpacing,
                      children: [
                        _saleMetricCard(
                          'صافي الكمبيالة',
                          _formatNumber(customer['net_promissory_note']),
                          Icons.receipt_long,
                          BrandColors.gold,
                          metricWidth,
                        ),
                        _saleMetricCard(
                          'القسط الشهري',
                          _formatNumber(customer['monthly_installment']),
                          Icons.calendar_month,
                          Colors.lightBlueAccent,
                          metricWidth,
                        ),
                        _saleMetricCard(
                          'إجمالي المتبقي',
                          _formatNumber(customer['total_remaining']),
                          Icons.account_balance_wallet,
                          Colors.orangeAccent,
                          metricWidth,
                        ),
                        _saleMetricCard(
                          'إجمالي المستحق',
                          _formatNumber(customer['total_due']),
                          Icons.pending_actions,
                          Colors.redAccent,
                          metricWidth,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _infoCard('بيانات البيع والكمبيالة', [
                      _row(
                        'رقم الكمبيالة',
                        customer['promissory_note_number']?.toString() ?? '-',
                      ),
                      _row(
                        'تاريخ الكمبيالة',
                        customer['promissory_note_date']?.toString() ?? '-',
                      ),
                      _row(
                        'تاريخ الاستحقاق',
                        customer['due_date']?.toString() ?? '-',
                      ),
                      _row(
                        'قيمة البيع',
                        _formatNumber(customer['promissory_note_amount']),
                      ),
                      _row(
                        'المقدم',
                        _formatNumber(customer['advance_payment']),
                      ),
                      _row('الخصم', _formatNumber(customer['discount'])),
                      _row(
                        'مدة السداد',
                        '${customer['duration_months'] ?? '-'} شهر',
                      ),
                    ]),
                    _infoCard(
                      'السيارات في هذه البيعة',
                      _customerCars.asMap().entries.expand((entry) {
                        final index = entry.key;
                        final car = entry.value;
                        return [
                          if (_customerCars.length > 1)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 4),
                              child: Text(
                                'السيارة ${index + 1}',
                                style: const TextStyle(
                                  fontFamily: 'Amiri',
                                  color: BrandColors.gold,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          _row(
                            'النوع والموديل',
                            '${car['type'] ?? '-'} ${car['model'] ?? ''}',
                          ),
                          _row(
                            'المواصفات',
                            car['specifications']?.toString() ?? '-',
                          ),
                          _row('الكمية', (car['quantity'] ?? 0).toString()),
                          if (index < _customerCars.length - 1)
                            const Divider(color: Colors.white24, height: 20),
                        ];
                      }).toList(),
                    ),
                    _infoCard('ملخص السداد', [
                      _row(
                        'إجمالي المدفوع',
                        _formatNumber(customer['total_paid']),
                      ),
                      _row(
                        'إجمالي المتبقي',
                        _formatNumber(customer['total_remaining']),
                      ),
                      _row(
                        'إجمالي المستحق',
                        _formatNumber(customer['total_due']),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    ElevatedButton.icon(
                      onPressed: _showPaymentSchedule,
                      icon: const Icon(Icons.calendar_month),
                      label: const Text(
                        'عرض جدول السداد',
                        style: TextStyle(fontSize: 18, fontFamily: 'Amiri'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BrandColors.gold,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _saleMetricCard(
    String title,
    String value,
    IconData icon,
    Color accent,
    double width,
  ) {
    return Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 118),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BrandColors.teal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: accent, size: 23),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 15,
              color: Colors.white70,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String title, List<Widget> children) {
    return Card(
      color: BrandColors.deepTeal,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BrandColors.gold,
              ),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: BrandColors.deepTeal,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 520;
          final labelText = Text(
            label,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 16,
              color: BrandColors.gold,
              fontWeight: FontWeight.bold,
            ),
            softWrap: true,
          );
          final valueText = Text(
            value,
            textAlign: isCompact ? TextAlign.start : TextAlign.end,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 17,
              color: BrandColors.gold,
              fontWeight: FontWeight.w600,
            ),
            softWrap: true,
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [labelText, const SizedBox(height: 3), valueText],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: labelText),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: valueText),
            ],
          );
        },
      ),
    );
  }
}

import 'package:mazhar_client/brand.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class LoanPaymentsView extends StatefulWidget {
  final String loanId;
  final String customerName;
  final String sourceCollection; // 👈 loans أو ex_loans

  const LoanPaymentsView({
    super.key,
    required this.loanId,
    required this.customerName,
    this.sourceCollection = 'loans',
  });

  @override
  _LoanPaymentsViewState createState() => _LoanPaymentsViewState();
}

class _LoanPaymentsViewState extends State<LoanPaymentsView> {
  List<Map<String, dynamic>> payments = [];
  double totalPaid = 0.0;
  double remainingAmount = 0.0;
  double loanAmount = 0.0;
  Map<String, dynamic> loanData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => isLoading = true);

      // 1) تحميل بيانات القرض
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection(widget.sourceCollection)
          .doc(widget.loanId)
          .get();

      if (doc.exists) {
        loanData = doc.data() as Map<String, dynamic>;
        loanAmount = (loanData['amount'] as num?)?.toDouble() ?? 0.0;
      }

      // 2) تحميل المدفوعات
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection(widget.sourceCollection)
          .doc(widget.loanId)
          .collection('payments')
          .orderBy('payment_date', descending: false)
          .get();

      payments.clear();
      totalPaid = 0.0;

      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> paymentData = doc.data() as Map<String, dynamic>;
        double amount = (paymentData['amount'] as num?)?.toDouble() ?? 0.0;
        payments.add({
          'amount': amount,
          'payment_date': paymentData['payment_date'] ?? '',
          'notes': paymentData['notes'] ?? '',
        });
        totalPaid += amount;
      }

      remainingAmount = loanAmount - totalPaid;

      setState(() => isLoading = false);
    } catch (e) {
      print('Error loading data: $e');
      setState(() => isLoading = false);
    }
  }

  String _formatNumber(dynamic value) {
    final numberFormat = NumberFormat('#,##0.##', 'ar');
    try {
      if (value is num) return numberFormat.format(value);
      if (value is String) {
        final clean = value.replaceAll(',', '').replaceAll('٬', '');
        final parsed = double.tryParse(clean);
        return parsed != null ? numberFormat.format(parsed) : '0';
      }
      return '0';
    } catch (e) {
      return '0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.customerName,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: BrandColors.gold,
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
                final double colM = availableWidth * 0.08;
                final double colAmount = availableWidth * 0.2;
                final double colDate = availableWidth * 0.27;
                final double colNotes = availableWidth * 0.45;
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
                                label: _HeaderText("المبلغ", width: colAmount),
                              ),
                              DataColumn(
                                label: _HeaderText("التاريخ", width: colDate),
                              ),
                              DataColumn(
                                label: _HeaderText(
                                  "ملاحظات إضافية",
                                  width: colNotes,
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
                                dataRowMinHeight: 64,
                                dataRowMaxHeight: 92,
                                columns: [
                                  DataColumn(label: SizedBox(width: colM)),
                                  DataColumn(label: SizedBox(width: colAmount)),
                                  DataColumn(label: SizedBox(width: colDate)),
                                  DataColumn(label: SizedBox(width: colNotes)),
                                ],
                                rows: payments.asMap().entries.map((entry) {
                                  int index = entry.key;
                                  var payment = entry.value;

                                  return DataRow(
                                    cells: [
                                      // م
                                      DataCell(
                                        SizedBox(
                                          width: colM,
                                          child: Center(
                                            child: Text(
                                              (index + 1).toString(),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // المبلغ
                                      DataCell(
                                        SizedBox(
                                          width: colAmount,
                                          child: Center(
                                            child: Text(
                                              _formatNumber(
                                                payment['amount'] ?? 0,
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      // التاريخ
                                      DataCell(
                                        SizedBox(
                                          width: colDate,
                                          child: Center(
                                            child: Text(
                                              payment['payment_date'] ?? '',
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // ملاحظات
                                      DataCell(
                                        SizedBox(
                                          width: colNotes,
                                          child: Center(
                                            child: Text(
                                              (payment['notes']?.isEmpty ??
                                                      true)
                                                  ? '—'
                                                  : payment['notes'],
                                              style: const TextStyle(
                                                fontFamily: 'Amiri',
                                                fontSize: 16,
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 3,
                                              softWrap: true,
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

                        // ✅ 3) ملخص سفلي (المجموع + المتبقي)
                        Container(
                          padding: const EdgeInsets.all(12),
                          color: BrandColors.teal,
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildSummaryItem(
                                  'إجمالي القرض',
                                  loanAmount,
                                  BrandColors.gold,
                                ),
                              ),
                              Expanded(
                                child: _buildSummaryItem(
                                  'المجموع المدفوع',
                                  totalPaid,
                                  Colors.greenAccent,
                                ),
                              ),
                              Expanded(
                                child: _buildSummaryItem(
                                  'المتبقي',
                                  remainingAmount,
                                  Colors.redAccent,
                                ),
                              ),
                            ],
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

  Widget _buildSummaryItem(String title, double amount, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Amiri',
            fontSize: 15,
            color: Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _formatNumber(amount),
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 16,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// 🎨 هيدر الجدول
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

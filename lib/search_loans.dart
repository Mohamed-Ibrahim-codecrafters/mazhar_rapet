import 'package:mazhar_client/brand.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:mazhar_client/LoanPaymentsView.dart';

class SearchLoans extends StatefulWidget {
  const SearchLoans({Key? key}) : super(key: key);

  @override
  _SearchLoansState createState() => _SearchLoansState();
}

class _SearchLoansState extends State<SearchLoans> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  String _errorMessage = '';
  Map<String, dynamic>? _selectedCustomerData;

  // 🏷️ خريطة تسميات المصادر بالعربي
  static const Map<String, String> kSourceLabels = {
    'loans': 'القروض الجارية',
    'ex_loans': 'القروض المنتهية',
  };

  // 🎨 ألوان الشارات
  static const Map<String, Color> kSourceColors = {
    'loans': BrandColors.teal,
    'ex_loans': BrandColors.gold,
  };

  String _getSourceLabel(String? source) =>
      kSourceLabels[source] ?? 'غير معروف';

  Color _getSourceColor(String? source) => kSourceColors[source] ?? Colors.grey;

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

  Future<void> _searchLoans(String query) async {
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
      // 🔍 البحث في loans (الجارية)
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('loans')
          .where('search', isEqualTo: trimmedQuery)
          .orderBy('timestamp', descending: true)
          .get();

      // 🔍 البحث في ex_loans (المنتهية)
      QuerySnapshot exSnapshot = await FirebaseFirestore.instance
          .collection('ex_loans')
          .where('search', isEqualTo: trimmedQuery)
          .orderBy('timestamp', descending: true)
          .get();

      // محاولة ثانية: البحث كرقم
      if (snapshot.docs.isEmpty && exSnapshot.docs.isEmpty) {
        final numQuery = num.tryParse(trimmedQuery);
        if (numQuery != null) {
          snapshot = await FirebaseFirestore.instance
              .collection('loans')
              .where('search', isEqualTo: numQuery)
              .orderBy('timestamp', descending: true)
              .get();
          exSnapshot = await FirebaseFirestore.instance
              .collection('ex_loans')
              .where('search', isEqualTo: numQuery)
              .orderBy('timestamp', descending: true)
              .get();
        }
      }

      // محاولة ثالثة: الأرقام العربية
      if (snapshot.docs.isEmpty && exSnapshot.docs.isEmpty) {
        final arabicQuery = _convertArabicNumbers(trimmedQuery);
        if (arabicQuery != trimmedQuery) {
          snapshot = await FirebaseFirestore.instance
              .collection('loans')
              .where('search', isEqualTo: arabicQuery)
              .orderBy('timestamp', descending: true)
              .get();
          exSnapshot = await FirebaseFirestore.instance
              .collection('ex_loans')
              .where('search', isEqualTo: arabicQuery)
              .orderBy('timestamp', descending: true)
              .get();
        }
      }

      // محاولة رابعة: بحث جزئي
      if (snapshot.docs.isEmpty && exSnapshot.docs.isEmpty) {
        snapshot = await FirebaseFirestore.instance
            .collection('loans')
            .where('search', isGreaterThanOrEqualTo: trimmedQuery)
            .where('search', isLessThanOrEqualTo: '$trimmedQuery\uf8ff')
            .orderBy('search')
            .orderBy('timestamp', descending: true)
            .get();
        exSnapshot = await FirebaseFirestore.instance
            .collection('ex_loans')
            .where('search', isGreaterThanOrEqualTo: trimmedQuery)
            .where('search', isLessThanOrEqualTo: '$trimmedQuery\uf8ff')
            .orderBy('search')
            .orderBy('timestamp', descending: true)
            .get();
      }

      // 🧩 دمج النتائج
      final combinedResults = [
        ...snapshot.docs.map(
          (doc) => {
            'id': doc.id,
            'source': 'loans',
            ...doc.data() as Map<String, dynamic>,
          },
        ),
        ...exSnapshot.docs.map(
          (doc) => {
            'id': doc.id,
            'source': 'ex_loans',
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

  void _showCustomerDetails(Map<String, dynamic> customerData) {
    setState(() {
      _selectedCustomerData = customerData;
    });
  }

  void _showPaymentsView() {
    if (_selectedCustomerData == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoanPaymentsView(
          loanId: _selectedCustomerData!['id'],
          customerName: _selectedCustomerData!['customer_name'] ?? 'غير معروف',
          sourceCollection: _selectedCustomerData!['source'] ?? 'loans',
        ),
      ),
    );
  }

  String _convertArabicNumbers(String input) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];

    String output = input;
    for (int i = 0; i < arabic.length; i++) {
      output = output.replaceAll(arabic[i], english[i]);
    }
    return output;
  }

  String _formatNumber(dynamic value) {
    try {
      final number = value is num
          ? value
          : double.tryParse(value.toString()) ?? 0;
      return NumberFormat('#,###', 'ar').format(number);
    } catch (e) {
      return '0';
    }
  }

  Widget _buildDetailRow(String label, String value) {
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

  @override
  Widget build(BuildContext context) {
    final source = _selectedCustomerData?['source'] as String?;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: BrandGradients.appBar),
        ),
        centerTitle: true,
        elevation: 4,
        title: const Text(
          ' TIBR | القروض ',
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
                  onSubmitted: _searchLoans,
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
                      onPressed: () => _searchLoans(_controller.text),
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // 👤 معلومات العميل
                    _infoCard('معلومات العميل', [
                      _buildDetailRow(
                        'اسم العميل',
                        _selectedCustomerData!['customer_name'] ?? 'غير معروف',
                      ),
                      _buildDetailRow(
                        'رقم الهوية',
                        _selectedCustomerData!['search']?.toString() ??
                            'غير معروف',
                      ),
                      _buildDetailRow('المصدر', _getSourceLabel(source)),
                    ]),

                    // 💰 بيانات القرض
                    _infoCard('بيانات القرض', [
                      _buildDetailRow(
                        'المبلغ',
                        _formatNumber(_selectedCustomerData!['amount'] ?? 0),
                      ),
                      _buildDetailRow(
                        'تاريخ القرض',
                        _selectedCustomerData!['loan_date'] ?? 'غير محدد',
                      ),
                      _buildDetailRow(
                        'تاريخ بداية السداد',
                        _selectedCustomerData!['payment_start_date'] ??
                            'غير محدد',
                      ),
                    ]),

                    const SizedBox(height: 20),

                    // 🔘 زر عرض جدول السداد
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showPaymentsView,
                        icon: const Icon(Icons.calendar_month),
                        label: const Text(
                          'عرض جزئية السداد',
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
                    ),
                  ],
                ),
              ),
            )
          else if (_searchResults.isNotEmpty)
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final customer = _searchResults[index];
                  final src = customer['source'] as String?;
                  final srcLabel = _getSourceLabel(src);
                  final srcColor = _getSourceColor(src);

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
                              'العميل: ${customer['customer_name'] ?? 'غير معروف'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Amiri',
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
                              color: srcColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              srcLabel,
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
                        'رقم الهوية: ${customer['search'] ?? 'غير معروف'}',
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
            Expanded(
              child: Center(
                child: Text(
                  _controller.text.isEmpty
                      ? 'اكتب رقم الهوية في الأعلى'
                      : 'لا توجد نتائج لـ "${_controller.text}"',
                  style: const TextStyle(
                    color: Colors.white70,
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
}

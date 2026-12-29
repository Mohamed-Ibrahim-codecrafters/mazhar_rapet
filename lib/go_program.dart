import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mazhar_client/brand.dart';
import 'package:mazhar_client/search grace.dart';
import 'package:mazhar_client/search installments.dart';
import 'package:mazhar_client/search_loans.dart';

class GoProgram extends StatelessWidget {
  const GoProgram({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: BrandGradients.appBar),
        ),
        centerTitle: true,
        title: const Text(
          'استعلام العملاء',
          style: TextStyle(color: BrandColors.background, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'تبر | TIBR',
              style: TextStyle(
                color: const Color.fromARGB(255, 218, 218, 191),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          final categories = [
            _Category(
              title: 'الأقساط',
              subtitle: 'متابعة حسابات وجدول السداد',
              icon: Icons.payments_outlined,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Search_Installments()),
              ),
            ),
            _Category(
              title: 'المهلة',
              subtitle: 'عرض حسابات العملاء وفترات المهلة',
              icon: Icons.hourglass_bottom_rounded,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchGrace()),
              ),
            ),
            _Category(
              title: 'القروض الحسنة',
              subtitle: 'متابعة القروض والمدفوعات',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchLoans()),
              ),
            ),
          ];

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 48 : 20,
              vertical: isWide ? 34 : 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(isWide ? 28 : 18),
                      decoration: BoxDecoration(
                        color: BrandColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: BrandColors.outline),
                        boxShadow: [
                          BoxShadow(
                            color: BrandColors.deepTeal.withOpacity(.08),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isWide)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Image.asset(
                                    'assets/images/TEBR1.png',
                                    width: 300,
                                    height: 110,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(width: 28),
                                const _WelcomeText(centered: true),
                              ],
                            )
                          else ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                'assets/images/TEBR1.png',
                                width: 190,
                                height: 140,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const _WelcomeText(centered: true),
                          ],
                          const SizedBox(height: 16),
                          const _WelcomeClock(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    Align(
                      alignment: AlignmentDirectional.center,
                      child: Text(
                        'اختر نوع الحساب',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (isWide)
                      Row(
                        children: [
                          for (var i = 0; i < categories.length; i++) ...[
                            if (i > 0) const SizedBox(width: 16),
                            Expanded(
                              child: _CategoryCard(category: categories[i]),
                            ),
                          ],
                        ],
                      )
                    else
                      Column(
                        children: [
                          for (final category in categories) ...[
                            _CategoryCard(category: category),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    const SizedBox(height: 24),
                    const Text(
                      'TIBR  •  لكل حق موعد، ولكل عهد وفاء',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: BrandColors.muted, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WelcomeText extends StatelessWidget {
  final bool centered;
  const _WelcomeText({this.centered = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: [
      const Text(
        'أهلًا بك في TIBR',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: BrandColors.teal,
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'استعلام العملاء ومتابعة الحسابات في مكان واحد',
        textAlign: centered ? TextAlign.center : TextAlign.start,
        style: const TextStyle(color: BrandColors.muted, fontSize: 17),
      ),
    ],
  );
}

class _WelcomeClock extends StatefulWidget {
  const _WelcomeClock();

  @override
  State<_WelcomeClock> createState() => _WelcomeClockState();
}

class _WelcomeClockState extends State<_WelcomeClock> {
  late DateTime _now;
  Timer? _timer;

  static const _weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hour = _now.hour;
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final date =
        '${_weekdays[_now.weekday - 1]} . ${_now.day} '
        '${_months[_now.month - 1]} ${_now.year}';
    final time =
        '${displayHour.toString().padLeft(2, '0')}:'
        '${_now.minute.toString().padLeft(2, '0')} ${hour < 12 ? 'ص' : 'م'}';

    return Column(
      children: [
        Text(
          hour >= 5 && hour < 17 ? 'صباح الخير' : 'مساء الخير',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color.fromARGB(235, 3, 19, 61),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          date,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color.fromARGB(235, 3, 19, 61),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            time,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color.fromARGB(235, 3, 19, 61),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _Category {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _Category({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}

class _CategoryCard extends StatelessWidget {
  final _Category category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: category.onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 164),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: BrandGradients.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: BrandColors.gold.withOpacity(.55)),
          boxShadow: [
            BoxShadow(
              color: BrandColors.deepTeal.withOpacity(.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: BrandColors.gold.withOpacity(.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(category.icon, color: BrandColors.gold, size: 28),
            ),
            const SizedBox(height: 14),
            Text(
              category.title,
              style: const TextStyle(
                color: BrandColors.gold,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              category.subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    ),
  );
}

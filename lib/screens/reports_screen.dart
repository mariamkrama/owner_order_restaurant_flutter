import 'package:cloud_firestore/cloud_firestore.dart' show QuerySnapshot;
import 'package:flutter/material.dart';
import 'package:star_pizza_owner/models/order.dart';
import '../services/firebase_service.dart';

class ReportsScreen extends StatefulWidget {

  ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    return Directionality(
            textDirection: TextDirection.rtl,

      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'التقارير والإحصائيات',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
            ),
          ),
          elevation: 0,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.red.shade50,
                Colors.white,
              ],
            ),
          ),
          child: FutureBuilder<Map<String, dynamic>>(
            future: _firebaseService.getReportData(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, 
                        size: 48, 
                        color: Colors.red.shade700
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'حدث خطأ: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 16,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ],
                  ),
                );
              }
      
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
      
              final data = snapshot.data!;
              return RefreshIndicator(
                onRefresh: () async {
                  // إعادة تحميل البيانات
                  setState(() {});
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatCard(
                        'إجمالي المبيعات',
                        '${data['totalRevenue']?.toStringAsFixed(2) ?? '0.00'} ر.س',
                        Colors.blue.shade700,
                        Icons.attach_money,
                      ),
                      _buildStatCard(
                        'عدد الطلبات المكتملة',
                        data['completedOrders']?.toString() ?? '0',
                        Colors.green.shade700,
                        Icons.check_circle,
                      ),
                      _buildStatCard(
                        'متوسط قيمة الطلب',
                        '${data['averageOrderValue']?.toStringAsFixed(2) ?? '0.00'} ر.س',
                        Colors.orange.shade700,
                        Icons.trending_up,
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'أكثر المنتجات مبيعاً',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTopProducts(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Tajawal',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopProducts() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getOrders(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'حدث خطأ: ${snapshot.error}',
              style: TextStyle(
                color: Colors.red.shade700,
                fontFamily: 'Tajawal',
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final orders = snapshot.data?.docs
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              try {
                //final order = Order.fromMap({...data, 'id': doc.id});
                //return order;  // تأكد من إرجاع كائن Order
              } catch (e) {
                debugPrint('خطأ في تحليل الطلب: $e');
                return null;
              }
            })
            .where((order) => order != null)  // استخدم where بدلاً من whereType
            .cast<Order>()  // قم بتحويل النوع بشكل صريح
            .toList();

        if (orders == null || orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 48,
                  color: Colors.grey.shade500,
                ),
                const SizedBox(height: 16),
                const Text(
                  'لا توجد طلبات متاحة',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    fontFamily: 'Tajawal',
                  ),
                ),
              ],
            ),
          );
        }

        final productSales = <String, int>{};
        for (final order in orders) {
          for (final item in order.items) {
            final itemName = item.name;
            final itemQuantity = item.quantity; // Add null check with default value
            productSales[itemName] = ((productSales[itemName] ?? 0) + itemQuantity) as int;
          }
        }

        final sortedProducts = productSales.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        if (sortedProducts.isEmpty) {
          return const Center(
            child: Text(
              'لا توجد منتجات مباعة حتى الآن',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
                fontFamily: 'Tajawal',
              ),
            ),
          );
        }

        return Column(
          children: sortedProducts.take(5).map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.fastfood,
                      color: Colors.red.shade700,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${entry.value} طلب',
                      style: TextStyle(
                        color: Colors.amber.shade700,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}


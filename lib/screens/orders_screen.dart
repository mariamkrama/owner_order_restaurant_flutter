// import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import 'package:flutter/material.dart';
// import 'package:path/path.dart';
// import '../models/order_model.dart'show OrderItem;
import '../models/order.dart';
import 'invoice_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  List<Order> _orders = []; // تغيير القائمة لتكون فارغة في البداية

  @override
  void initState() {
    super.initState();
    _loadOrders(); // تحميل البيانات عند بدء الشاشة
  }

  Future<void> _loadOrders() async {
    if (!mounted) return; // التحقق من حالة الشاشة قبل البدء

    try {
      final orders = await _firebaseService.loadOrders();

      if (!mounted) return; // التحقق مرة أخرى قبل تحديث الحالة

      setState(() {
        _orders = List<Order>.from(orders);
      });
    } catch (e) {
      if (!mounted) return;

      print('خطأ في تحميل الطلبات: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'حدث خطأ في تحميل الطلبات',
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: 'Tajawal'),
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red.shade700,
          elevation: 2,
          title: const Text(
            'إدارة الطلبات',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 22,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'جاري تحديث الطلبات...',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: 'Tajawal'),
                    ),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );

                await _loadOrders();
              },
            ),
          ],
        ),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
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
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الطلبات ',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('الكل (${_orders.length})', true),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                                'قيد التنفيذ (${_orders.where((o) => o.status == 'قيد التنفيذ').length})',
                                false),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                                'مكتمل (${_orders.where((o) => o.status == 'مكتمل').length})',
                                false),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                                'ملغي (${_orders.where((o) => o.status == 'ملغي').length})',
                                false),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Card(
                          margin: EdgeInsets.zero,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              dividerColor: Colors.transparent,
                            ),
                            child: ExpansionTile(
                              backgroundColor: Colors.white,
                              collapsedBackgroundColor: Colors.white,
                              tilePadding: const EdgeInsets.all(16),
                              title: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.receipt_outlined,
                                      color: Colors.red.shade700,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              order.customerName,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Tajawal',
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              '${order.total} ريال',
                                              style: TextStyle(
                                                color: Colors.red.shade700,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                fontFamily: 'Tajawal',
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _getStatusColor(
                                                        order.status)
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: _getStatusColor(
                                                          order.status)
                                                      .withOpacity(0.5),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                order.status,
                                                style: TextStyle(
                                                  color: _getStatusColor(
                                                      order.status),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: 'Tajawal',
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Icon(
                                              Icons.access_time,
                                              size: 16,
                                              color: Colors.red.shade700,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${order.deliveryTime.hour}:${order.deliveryTime.minute.toString().padLeft(2, '0')}',
                                              style: TextStyle(
                                                color: Colors.red.shade700,
                                                fontSize: 14,
                                                fontFamily: 'Tajawal',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      _buildInfoRow(Icons.person, 'العميل',
                                          order.customerName),
                                      const SizedBox(height: 12),
                                      _buildInfoRow(
                                          Icons.phone, 'الهاتف', order.phone),
                                      const SizedBox(height: 12),
                                      _buildInfoRow(Icons.location_on,
                                          'العنوان', order.address),
                                      const SizedBox(height: 12),
                                      _buildInfoRow(
                                        Icons.access_time,
                                        'وقت التوصيل',
                                        '${order.deliveryTime.hour}:${order.deliveryTime.minute.toString().padLeft(2, '0')}',
                                      ),
                                      const Divider(height: 32),
                                      Text(
                                        'المنتجات',
                                        style: TextStyle(
                                          
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red.shade700,
                                          fontFamily: 'Tajawal',
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      ...order.items.map((item) => Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: Container(
                                              margin: const EdgeInsets.only(
                                                  bottom: 12),
                                              padding: const EdgeInsets.all(16),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(15),
                                                border: Border.all(
                                                  color: Colors.grey.shade200,
                                                  width: 1,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.grey.shade100,
                                                    blurRadius: 5,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    '${item.totalPrice} ريال',
                                                    style: TextStyle(
                                                      color: Colors.red.shade700,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                      fontFamily: 'Tajawal',
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          item.name,
                                                          style: const TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontFamily: 'Tajawal',
                                                          ),
                                                        ),
                                                        const SizedBox(height: 4),
                                                        Text(
                                                          '${item.quantity} × ${item.price} ريال',
                                                          style: TextStyle(
                                                            color:
                                                                Colors.grey[600],
                                                            fontSize: 14,
                                                            fontFamily: 'Tajawal',
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(10),
                                                    decoration: BoxDecoration(
                                                      color: Colors.red.shade50,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    child: Icon(
                                                      Icons.restaurant_menu,
                                                      color: Colors.red.shade700,
                                                      size: 22,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                      )),


                                      const Divider(height: 32),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                         
                                          if (order.status == 'مكتمل')
                                          ElevatedButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => InvoiceScreen(order: order),
                                                ),
                                              );
                                            },
                                           
                                            label: const Text(
                                              'طباعة فاتورة',
                                             style: TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: 'Tajawal',
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              
                                            ),
                                             style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.red.shade700,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 24,
                                                  vertical: 12,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                             
                                          ),
                                        
                                          if (order.status != 'مكتمل')
                                            ElevatedButton(
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) =>
                                                      AlertDialog(
                                                    title: const Text(
                                                      'تأكيد تنفيذ الطلب',
                                                      textAlign:
                                                          TextAlign.right,
                                                      style: TextStyle(
                                                          fontFamily:
                                                              'Tajawal'),
                                                    ),
                                                    content: const Text(
                                                      'هل أنت متأكد من تنفيذ هذا الطلب؟',
                                                      textAlign:
                                                          TextAlign.right,
                                                      style: TextStyle(
                                                          fontFamily:
                                                              'Tajawal'),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        child: const Text(
                                                          'إلغاء',
                                                          style: TextStyle(
                                                              fontFamily:
                                                                  'Tajawal'),
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed: () async {
                                                          try {
                                                            await _firebaseService
                                                                .updateOrderStatus(
                                                              order.id,
                                                              'مكتمل',
                                                            );
                                                            if (!mounted)
                                                              return;
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                            _loadOrders(); // تحديث القائمة
                                                            ScaffoldMessenger
                                                                    .of(context)
                                                                .showSnackBar(
                                                              SnackBar(
                                                                content:
                                                                    const Text(
                                                                  'تم تنفيذ الطلب بنجاح',
                                                                  textDirection:
                                                                      TextDirection
                                                                          .rtl,
                                                                  style: TextStyle(
                                                                      fontFamily:
                                                                          'Tajawal'),
                                                                ),
                                                                backgroundColor:
                                                                    Colors.red
                                                                        .shade700,
                                                                behavior:
                                                                    SnackBarBehavior
                                                                        .floating,
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                ),
                                                              ),
                                                            );
                                                          } catch (e) {
                                                            if (!mounted)
                                                              return;
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                            ScaffoldMessenger
                                                                    .of(context)
                                                                .showSnackBar(
                                                              SnackBar(
                                                                content:
                                                                    const Text(
                                                                  'حدث خطأ أثناء تحديث حالة الطلب',
                                                                  textDirection:
                                                                      TextDirection
                                                                          .rtl,
                                                                  style: TextStyle(
                                                                      fontFamily:
                                                                          'Tajawal'),
                                                                ),
                                                                backgroundColor:
                                                                    Colors.red
                                                                        .shade700,
                                                                behavior:
                                                                    SnackBarBehavior
                                                                        .floating,
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        },
                                                        child: Text(
                                                          'تأكيد',
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Tajawal',
                                                            color: Colors
                                                                .red.shade700,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.red.shade700,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 24,
                                                  vertical: 12,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                             
                                              child: const Text(
                                                ' تنفيذ',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: 'Tajawal',
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              
                                              ),
                                            ),
                                         
                                         
                                          if (order.status != 'ملغي')
                                            ElevatedButton(
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) =>
                                                      AlertDialog(
                                                    title: const Text(
                                                      'تأكيد إلغاء الطلب',
                                                      textAlign:
                                                          TextAlign.right,
                                                      style: TextStyle(
                                                          fontFamily:
                                                              'Tajawal'),
                                                    ),
                                                    content: const Text(
                                                      'هل أنت متأكد من إلغاء هذا الطلب؟',
                                                      textAlign:
                                                          TextAlign.right,
                                                      style: TextStyle(
                                                          fontFamily:
                                                              'Tajawal'),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        child: const Text(
                                                          'إلغاء',
                                                          style: TextStyle(
                                                              fontFamily:
                                                                  'Tajawal'),
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed: () async {
                                                          try {
                                                            await _firebaseService
                                                                .updateOrderStatus(
                                                              order.id,
                                                              'ملغي',
                                                            );
                                                            if (!mounted)
                                                              return;
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                            _loadOrders(); // تحديث القائمة
                                                            ScaffoldMessenger
                                                                    .of(context)
                                                                .showSnackBar(
                                                              SnackBar(
                                                                content:
                                                                    const Text(
                                                                  'تم تنفيذ إلغاء بنجاح',
                                                                  textDirection:
                                                                      TextDirection
                                                                          .rtl,
                                                                  style: TextStyle(
                                                                      fontFamily:
                                                                          'Tajawal'),
                                                                ),
                                                                backgroundColor:
                                                                    Colors.red
                                                                        .shade700,
                                                                behavior:
                                                                    SnackBarBehavior
                                                                        .floating,
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                ),
                                                              ),
                                                            );
                                                          } catch (e) {
                                                            if (!mounted)
                                                              return;
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                            ScaffoldMessenger
                                                                    .of(context)
                                                                .showSnackBar(
                                                              SnackBar(
                                                                content:
                                                                    const Text(
                                                                  'حدث خطأ أثناء تحديث حالة الطلب',
                                                                  textDirection:
                                                                      TextDirection
                                                                          .rtl,
                                                                  style: TextStyle(
                                                                      fontFamily:
                                                                          'Tajawal'),
                                                                ),
                                                                backgroundColor:
                                                                    Colors.red
                                                                        .shade700,
                                                                behavior:
                                                                    SnackBarBehavior
                                                                        .floating,
                                                                shape:
                                                                    RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        },
                                                        child: Text(
                                                          'تأكيد',
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Tajawal',
                                                            color: Colors
                                                                .red.shade700,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.red.shade700,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 24,
                                                  vertical: 12,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              child: const Text(
                                                'إلغاء',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: 'Tajawal',
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                      
                                      IconButton(
  icon: Icon(Icons.delete, color: Colors.red.shade700),
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'تأكيد حذف الطلب',
          textAlign: TextAlign.right,
          style: TextStyle(fontFamily: 'Tajawal'),
        ),
        content: const Text(
          'هل أنت متأكد من حذف هذا الطلب؟ لا يمكن التراجع عن هذه العملية',
          textAlign: TextAlign.right,
          style: TextStyle(fontFamily: 'Tajawal'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'إلغاء',
              style: TextStyle(fontFamily: 'Tajawal'),
            ),
          ),
          TextButton(
            onPressed: () async {
              try {
                 await _firebaseService.deleteOrder(order.id);
                if (!mounted) return;
                Navigator.of(context).pop();
                _loadOrders();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'تم حذف الطلب بنجاح',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: 'Tajawal'),
                    ),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'حدث خطأ أثناء حذف الطلب',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: 'Tajawal'),
                    ),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              }
            },
            child: Text(
              'حذف',
              style: TextStyle(
                fontFamily: 'Tajawal',
                color: Colors.red.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  },
),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                    
                                      
                                    ],
                                  ),
                                ),
                              ],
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
       
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      showCheckmark: false,
      label: Text(
        label,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.red.shade700,
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.bold,
        ),
      ),
      selected: isSelected,
      onSelected: (bool value) {},
      backgroundColor: Colors.white,
      selectedColor: Colors.red.shade700,
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Colors.red.shade700,
          width: 1,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Icon(icon, size: 20, color: Colors.red.shade700),
        const SizedBox(width: 8),
        Text(
          '$label:  ',
          textDirection: TextDirection.rtl,
          style: TextStyle(
           
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Tajawal',
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    VoidCallback onPressed,
  ) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ElevatedButton.icon(
        // icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'قيد التنفيذ':
        return Colors.amber.shade700;
      case 'مكتمل':
        return Colors.green.shade700;
      case 'ملغي':
        return Colors.red.shade700;
      default:
        return Colors.grey;
    }
  }

  void _showStatusConfirmation(
    BuildContext context,
    String orderId,
    String newStatus,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            'تأكيد التحديث',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              color: Colors.red.shade700,
            ),
          ),
          content: Text(
            message,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontFamily: 'Tajawal',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'إلغاء',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: Colors.grey,
                  fontFamily: 'Tajawal',
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                try {
                  newStatus = "مكتمل";
                  _updateOrderStatus(orderId, newStatus);
                } catch (e) {
                  print(e);
                }

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'تم تحديث حالة الطلب بنجاح',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: 'Tajawal'),
                    ),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'تأكيد',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Tajawal',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateOrderStatus(String orderId, String newStatus) async {
    try {
      //  _updateOrderStatus(orderId, newStatus); // Direct function call since we imported it
      await _loadOrders(); // Refresh the orders list

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم تحديث حالة الطلب بنجاح',
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: 'Tajawal'),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'حدث خطأ في تحديث حالة الطلب: $e',
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontFamily: 'Tajawal'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

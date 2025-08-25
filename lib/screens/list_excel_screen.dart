import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

class ListExcel extends StatefulWidget {
  const ListExcel(this.file, {super.key});
  final File? file;
  @override
  _ListExcelState createState() => _ListExcelState(file);
}

class _ListExcelState extends State<ListExcel> {
  static Color primaryColor = Colors.red.shade700;

  _ListExcelState(this.file);
  final File? file;
  List<DataColumn> columns = [];
  List<DataRow> rows = [];
  bool isLoading = true;
  String? errorMessage;
  var excel;
  List<Map<String, dynamic>> excelData = []; // لتخزين بيانات الإكسل كقائمة من الماب

  @override
  void initState() {
    super.initState();
    _loadExcelData();
  }

  Future<void> _loadExcelData() async {
    try {
      if (file == null) {
        setState(() {
          errorMessage = "لم يتم اختيار أي ملف ";
          isLoading = false;
        });
        return;
      }

      var bytes = file!.readAsBytesSync();
      excel = Excel.decodeBytes(bytes);

      columns.clear();
      rows.clear();
      excelData.clear();

      // Process each sheet in the Excel file
      for (var table in excel.tables.keys) {
        final sheet = excel.tables[table]!;
        
        // Get headers from first row
        if (sheet.rows.isEmpty) continue;
        
        final headers = sheet.rows.first.map((cell) => cell?.value?.toString() ?? 'Column').toList();

        // Process all data rows
        final dataStartIndex = sheet.rows.length > 1 ? 1 : 0;
        for (int i = dataStartIndex; i < sheet.rows.length; i++) {
          final row = sheet.rows[i];
          final rowData = <String, dynamic>{};
          
          for (int j = 0; j < row.length && j < headers.length; j++) {
            rowData[headers[j]] = _formatCellValue(row[j]?.value);
          }
          
          excelData.add(rowData);
        }

        break; // Only process first sheet
      }

      // بناء واجهة المستخدم
      if (excelData.isNotEmpty) {
        columns = excelData.first.keys.map((key) {
          return DataColumn(
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                key,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          );
        }).toList();

        rows = excelData.map((row) {
          return DataRow(
            cells: row.values.map((value) {
              return DataCell(
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    value?.toString() ?? '',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
          );
        }).toList();
      }

      setState(() => isLoading = false);
    } catch (e) {
      setState(() {
        errorMessage = "حدث خطأ في قراءة الملف: ${e.toString()}";
        isLoading = false;
      });
    }
  }

  String _formatCellValue(dynamic value) {
    if (value == null) return '';
    if (value is DateTime) return value.toString();
    return value.toString();
  }

  Future<void> _saveData() async {
    if (excelData.isEmpty) return;

    try {
      // 1. حفظ في Firebase
      await _saveToFirebase();
      
      // 2. حفظ في SQLite
      await _saveToSQLite();
      
      // 3. حفظ كملف Excel
    //  await _saveAsExcelFile();



      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
          content: Text('تم حفظ البيانات بنجاح '),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء الحفظ: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveToFirebase() async {
    final batch = FirebaseFirestore.instance.batch();
    final productsCollection = FirebaseFirestore.instance.collection('products');
    
    for (var data in excelData) {
      try {
        // تحويل البيانات إلى نموذج المنتج
        final product = _mapToProduct(data);
        
        // إضافة عملية الكتابة إلى الدفعة
        final docRef = productsCollection.doc();
        batch.set(docRef, product.toMap());
      } catch (e) {
        print('خطأ في تحويل البيانات: $e');
      }
    }
    
    await batch.commit();
  }

  Future<void> _saveToSQLite() async {
    final Database db = await openDatabase(
      'products.db',
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE products(
            id TEXT PRIMARY KEY,
            name TEXT,
            description TEXT,
            price REAL,
            category TEXT,
            image TEXT,
            createdAt TEXT
          )
        ''');
      },
    );

    final batch = db.batch();
    
    for (var data in excelData) {
      try {
        final product = _mapToProduct(data);
        batch.insert(
          'products',
          product.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } catch (e) {
        print('خطأ في تحويل البيانات: $e');
      }
    }
    
    await batch.commit(noResult: true);
    await db.close();
  }

  Product _mapToProduct(Map<String, dynamic> data) {
    // يمكنك تعديل هذا الدالة حسب هيكل ملف Excel الخاص بك
    return Product(
      id: data['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: data['الوجبه']?.toString() ?? 'غير معروف',
      description: data['الوصف']?.toString() ?? '',
      price: double.tryParse(data['السعر']?.toString() ?? '0') ?? 0,
      category: data['الصنف']?.toString() ?? 'عام',
    );
  }

  Future<void> _saveAsExcelFile() async {
    
    final directory = await getDownloadsDirectory();
    if (directory == null) {
      throw Exception('تعذر الوصول إلى مجلد التنزيلات');
    }

    final now = DateTime.now();
    final fileName = 'بيانات_${now.year}${now.month}${now.day}_${now.hour}${now.minute}.xlsx';
    final filePath = '${directory.path}/$fileName';
    
    final file = File(filePath);
    await file.writeAsBytes(excel.save()!);

    // فتح الملف بعد الحفظ
    await OpenFile.open(filePath);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red.shade700,
          title: const Text(
            'قراءة ملف إكسل',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 22,
            ),
          ),
          actions: [
            if (!isLoading && errorMessage == null && excelData.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.save_alt, color: Colors.white),
                onPressed: _saveData,
              ),
          ],
        ),
        body: Center(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(color: Colors.red.shade700),
      );
    }
    
    if (errorMessage != null) {
      return Center(
        child: Text(
          errorMessage!,
          style: TextStyle(color: primaryColor, fontSize: 18),
        ),
      );
    }
    
    if (excelData.isEmpty) {
      return const Center(
        child: Text(
          "لا توجد بيانات في هذا الملف",
          style: TextStyle(fontSize: 16),
        ),
      );
    }
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          columns: columns,
          rows: rows,
          headingRowHeight: 50,
          dataRowHeight: 40,
          dividerThickness: 1,
          headingRowColor: MaterialStateProperty.resolveWith<Color>(
            (states) => Colors.red.shade700,
          ),
          dataRowColor: MaterialStateProperty.resolveWith<Color>(
            (states) => Colors.red[50]!,
          ),
        ),
      ),
    );
  }
}
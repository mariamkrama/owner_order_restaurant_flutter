import 'dart:io';
import 'package:flutter_excel/excel.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart';

class Excelfiles {
  var excel = Excel.createExcel();
  void createexcelfile(List<String> bookinfo, counter) async {
    Sheet sheetObject = excel[' 01 فاتورة '];
    var cell = sheetObject.cell(CellIndex.indexByString("A1"));
    cell.value = "اسم الكتاب";
    var cellB = sheetObject.cell(CellIndex.indexByString("B1"));
    cellB.value = "الكاتب";
    var cellC = sheetObject.cell(CellIndex.indexByString("C1"));
    cellC.value = "السعر";
    sheetObject.appendRow(bookinfo);
    saveExcel(counter);
  }

  saveExcel(counter) async {
    // request for storage permission
    // ignore: unused_local_variable
    var res = await Permission.storage.request();
    var fileBytes = excel.save();
    // var directory = await getApplicationDocumentsDirectory();

    File(join("/storage/emulated/0/Download/libraryuyiui.xlsx"))
      ..createSync(recursive: true)
      ..writeAsBytesSync(fileBytes!);
    //"/storage/emulated/0/Download/"  download folder address
    //excel2.xlsx is the file name "feel free to change the file name to anything you want"
  }

    void readExcel(File? file) async {

    // var file = File("/storage/emulated/0/Download/excel2.xlsx"); // // path to your file
    var bytes = file!.readAsBytesSync();  
    var excel = Excel.decodeBytes(bytes); 
    for (var table in excel.tables.keys) { 
      print(table); // table Name
      // print(excel.tables[table]?.maxColumns); // max Cols in the table
      print(excel.tables[table]?.maxRows); // max Rows in the table
      for (var row in excel.tables[table]!.rows) { 
        for (var cell in row) {
           print(cell!.value);
        }
                // print each row
      }
    }
    }
}

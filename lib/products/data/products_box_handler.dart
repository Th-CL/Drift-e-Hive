import 'package:flutter_listin/products/model/product.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ProductsBoxHandler {
  late Box _box;

  Future<void> openBox(String listinId) async {
    _box = await Hive.openBox(listinId);
  }

  Future<void> closeBox() async {
    return _box.close();
  }

  Future<void> insertProduct(Product product) async {
    await _box.put(product.id, product);
  }

  List<Product> getProdutcs() {
    return _box.values.map((elemento) => elemento as Product).toList();
  }

  Future<void> updateProduct(Product product) async {
    await _box.put(product.id, product);
  }

  Future<void> removeProduct(Product product) async {
    await _box.delete(product.id);
  }
}

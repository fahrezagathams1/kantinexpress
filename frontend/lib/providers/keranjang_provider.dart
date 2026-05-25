import 'package:flutter/material.dart';
import 'package:frontend/models/menu_model.dart'; 

class KeranjangItem {
  final MenuModel menu;
  int jumlah;

  KeranjangItem({
    required this.menu,
    required this.jumlah,
  });
}

class KeranjangProvider extends ChangeNotifier {
  List<KeranjangItem> _items = [];

  List<KeranjangItem> get items => _items;

  int get total {
    return _items.fold(0, (sum, item) => sum + (item.menu.harga * item.jumlah));
  }

  int get totalItem {
    return _items.fold(0, (sum, item) => sum + item.jumlah);
  }

  void tambahItem(MenuModel menu) {
    int index = _items.indexWhere((item) => item.menu.id == menu.id);
    if (index != -1) {
      _items[index].jumlah++;
    } else {
      _items.add(KeranjangItem(menu: menu, jumlah: 1));
    }
    notifyListeners();
  }

  void kurangiItem(MenuModel menu) {
    int index = _items.indexWhere((item) => item.menu.id == menu.id);
    if (index != -1) {
      if (_items[index].jumlah > 1) {
        _items[index].jumlah--;
      } else {
        _items.removeAt(index);
      }
    }
    notifyListeners();
  }

  void hapusItem(MenuModel menu) {
    _items.removeWhere((item) => item.menu.id == menu.id);
    notifyListeners();
  }

  void kosongkanKeranjang() {
    _items = [];
    notifyListeners();
  }
}
import 'dart:io';

import 'package:uuid/uuid.dart';

final uuidGen = Uuid();

class FavoritePlace {
  FavoritePlace({required this.title, required this.image}) : id = uuidGen.v4();

  final String id;
  final String title;
  final File image;
}

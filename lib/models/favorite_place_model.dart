import 'package:uuid/uuid.dart';

final uuidGen = Uuid();

class FavoritePlace {
  FavoritePlace({required this.title}) : id = uuidGen.v4();

  final String id;
  final String title;
}

import 'package:hive/hive.dart';

part 'kino.g.dart';

@HiveType(typeId: 0)
class Kino extends HiveObject {
  @HiveField(0)
  String name = "";
  @HiveField(1)
  String description = "";
  @HiveField(2)
  int year = 0;
  @HiveField(3)
  String author = "";
}


















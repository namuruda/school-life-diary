import 'dart:convert';
import 'package:school_life_diary/classfile/ZHfriend.dart';

class Player{
  Player(String s, int n,{List? sc, List? li1, List? li2}){
    name = s;
    day = n;
    if(sc!=null) targetList_scenario = sc;
    if(li1!=null) targetList_name=li1;
    if(li2!=null) targetList_value=li2;
  }
  Player.fromJson(Map<String,dynamic> json):
    this(json['name'],json['day'],sc:json['targetList_scenario'], li1:json['targetList_name'], li2:json['targetList_value']);

  String name='default name';
  int day=1;
  List targetList_scenario = [];
  List targetList_name = [];
  List targetList_value = [];
  List<ZHfriend> targetList = [];


  String toJson(){
    Map<String,dynamic> pm = {
      'name':name,
      'day':day,
      'targetList_scenario':targetList_scenario,
      'targetList_name':targetList_name,
      'targetList_value':targetList_value
    };
    return jsonEncode(pm);
  }

  void addTarget(String s, int value,int scena){
    targetList_name.add(s);
    targetList_value.add(value);
    targetList_scenario.add(scena);
  }

  void removeTarget(int index){
    targetList_name.removeAt(index);
    targetList_value.removeAt(index);
    targetList_scenario.removeAt(index);
  }

  int countTarget(){
    return targetList_name.length;
  }
}


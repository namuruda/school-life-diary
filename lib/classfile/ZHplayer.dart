import 'dart:convert';
import 'package:school_life_diary/classfile/ZHfriend.dart';
import 'package:school_life_diary/classfile/ZHfriendTile.dart';


class ZHPlayer{
  ZHPlayer(String s, int n){
    name = s;
    day = n;
  }
  ZHPlayer.fromJson(Map<String,dynamic> json){
    name = json['name'];
    day = json['day'];
    List<dynamic> jsonlist = json['contentlist'];

    for(var js in jsonlist){
      int ti = js['type'] as int;
      final type = WidgetType.values[ti];

      if(type == WidgetType.ZHFriend){
        contentList.add(ZHfriend(type,s: js['name'],v: js['value'],scena: js['scenario'], dat: day));
      }
      if(type == WidgetType.ZHString){
        contentList.add(ZHstring(type, js['string']));
      }
    }
  }

  String name='누군가';
  int day=1;
  List<SLcontent> contentList = [];


  String toJson(){
    List<Map<String,dynamic>> jsonlist = contentList.map((item)=>item.toMap()).toList();
    Map<String,dynamic> jsondata = {'name':name,'day':day,'contentlist':jsonlist};
    return jsonEncode(jsondata);
  }

  void setDate(int d){
    day=d;
    for(var con in contentList){
      if (con is ZHfriend){
        con.setDate(day);
      }
    }
  }

  void addContent(WidgetType wt){
    if(wt==WidgetType.ZHFriend){
      contentList.add(ZHfriend(WidgetType.ZHFriend,dat: day));
      return;
    }
    if(wt==WidgetType.ZHString){
      contentList.add(ZHstring(WidgetType.ZHString,''));
      return;
    }
  }

  void removeContent(int index){
    contentList.removeAt(index);
  }

  int countSLContent(){
    return contentList.length;
  }

  List<ZHfriend> getZHFriend(){
    List<ZHfriend> res = [];
    for(var i in contentList){
      if(i is ZHfriend){
        res.add(i);
      }
    }
    return res;
  }

  //현재 정보로 위젯을 구성해 리턴
  List<SLWidget> getWidgets(bool iscm){
    List<SLWidget> res = [];
    for(var i in contentList){
      res.add(i.toWidget(iscm));
    }
    return res;
  }

  void resetTile(){
    for(var i in contentList){
      i.onReset();
    }
  }

  //임시
  List<String> getName(){
    List<String> res = [];
    for(var con in contentList){
      if(con is ZHfriend){
        res.add(con.name);
      }
    }
    return res;
  }
  List<int> getValue(){
    List<int> res = [];
    for(var con in contentList){
      if(con is ZHfriend){
        res.add(con.value);
      }
    }
    return res;
  }
  List<int> getScena(){
    List<int> res = [];
    for(var con in contentList){
      if(con is ZHfriend){
        res.add(con.scenario);
      }
    }
    return res;
  }
}


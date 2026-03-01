import 'package:flutter/material.dart';
import 'palette/Palette.dart';
import 'dart:io';
import 'dart:convert';

int Sum(List li,int a,int b){
  int res = 0;
  for(int i=a;i<b;i++){
    res += li[i] as int;
  }
  return res;
}

int myceil(double n){
  return n.ceil();
}

class Character{
  Character(String n, int v, int sc, int d, Map<String,dynamic> cha_dic){
    //final Map<String,dynamic> cha_dic = jsonDecode(File('raw/character_dic.json').readAsStringSync());
    this.name = n;
    try{
      if(cha_dic[n]['scenario_num'] <= sc)return;
      for(int i=sc;i<cha_dic[n]['scenario_num'];i++){
        // 남은 날짜
        int dd = (cha_dic[n]['scenario_datecap'][i]-d+1);
        // 남은 대화 횟수
        int remainValue = cha_dic[n]['scenario_condi'][i]-v-Sum(cha_dic[n]['scenario_getvalue'],sc,i);
        int numOfTalking = myceil(remainValue / cha_dic[n]['max_value_ontalking']);
        if(numOfTalking.isNegative) numOfTalking = 0;

        double temp = 0;
        if(dd<=0) {priority = -1;break;} //날짜가 지남
        else temp = numOfTalking/dd;

        if(priority<temp) {
          priority=temp;
          targetDate=cha_dic[n]['scenario_datecap'][i];
          targetScena=i+1;
          valueToUp = remainValue;
        }
      }
      isCharacter = true;
    }catch(e){}

  }
  String name='';

  double priority = -double.infinity;
  int targetDate = 0;
  int targetScena = 0;
  int valueToUp = 0;
  bool isCharacter = false;

  String toString(){
    if(priority<0)
      return '$name ... 시나리오 진행 가능한 날짜가 지남.';
    if(priority>1){
      return '$name ... $targetDate일차까지 $targetScena시나 진행 ($valueToUp 부족!)';
    }
    return '$name ... $targetDate일차까지 $targetScena시나 진행(${priority.toStringAsFixed(2)})';
  }
}


class PriorityPage extends StatelessWidget {
  PriorityPage(this.name, this.value, this.scena, this.date);

  List name;
  List value;
  List scena;
  int date;

  Map<String,dynamic> dic = {};
  List<Character> tiles = [];

  Future<bool> loadDic(BuildContext context) async {
    String data = await DefaultAssetBundle.of(context).loadString(
        "raw/character_dic.json");
    dic = jsonDecode(data);
    return true;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Palette.memobody,
      appBar: AppBar(
        title: Text('우선도 계산',style: TextStyle(color: Colors.white),),
        backgroundColor: Palette.priorbar,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('우선도 순위!! 오늘은 ${date}일차!!',style: TextStyle(fontSize: 30,),),
            FutureBuilder(
              future: loadDic(context),
              builder: (BuildContext ctx, AsyncSnapshot<bool> snapshot){
                if(!(snapshot.hasData)) return Image.asset('assets/chuchu.png');
                else {
                  // 입력받은 List를 Character화
                  for (int i = 0; i < name.length; i++) {
                    Character c = Character(
                        name[i], value[i], scena[i], date, dic);
                    if (c.isCharacter) tiles.add(c);
                  }
                  // Character 클래스 정렬
                  tiles.sort((a, b) {
                    if (a.priority == b.priority)
                      return 0;
                    else if (a.priority > b.priority)
                      return -1;
                    else
                      return 1;
                  });
                  return Column(
                    children: [for(int i=0;i<tiles.length;i++) Text('#${i+1} ${tiles[i].toString()}')],
                  );
                }
              },
            )
          ],
        ),
      ),
    );
  }
}

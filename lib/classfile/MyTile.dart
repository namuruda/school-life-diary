import 'dart:ui';

//import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:school_life_diary/classfile/ScenaDlg.dart';
//import 'package:flutter/widgets.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';

import 'package:school_life_diary/palette/Palette.dart';

class MyTile extends StatefulWidget {
  MyTile({Key? key,String? cn,int? cv,int? csc,int? date,bool? iscm}):super(key:key){
    cname = cn!;
    cvalue = cv!;
    cscena = csc!;
    this.date = date!;
    isCheckmode = iscm!;
  }

  String cname = '누군가';
  int cvalue = 30;
  int cscena = 1;
  String cplace1 = '-';
  String cplace2 = '-';
  int date = 0;
  bool isCheckmode = false;
  bool isChecked = false;
  @override
  State<MyTile> createState() => _MyTileState();
}

class _MyTileState extends State<MyTile> {
  final TextStyle tsAM = const TextStyle(
    color: Color.fromARGB(255, 240, 220, 0),
    fontWeight: FontWeight.bold,
    fontSize: 15,
  );
  final TextStyle tsPM = const TextStyle(
    color: Colors.orangeAccent,
    fontWeight: FontWeight.bold,
    fontSize: 15,
  );
  final TextEditingController te1 = TextEditingController();
  final TextEditingController te2 = TextEditingController();
  final TextEditingController te0 = TextEditingController();
  final myDiv = Container(width: 1,height: 30,color: Colors.grey,);
  //jsonDecode(File('raw/character_dic.json').readAsStringSync())
  static Map<String,dynamic> cha_dic = {};
  bool isScenable = false; // 현재 시나 진행이 가능한가?
  bool isBF = false; // 현재 베프 상태인가?
  bool isEditmode = true;

  // checkScena() : 친밀도, 시나 비교하여 시나진행 가능한지 체크
  // 가능하면 isScenable이 true가 됨
  // 시나 가능함 = 위치에 있음 && 친밀도 충분
  void checkScena(){
    isScenable = false;
    isBF = false;
    try {
      int value = int.parse(te1.text);
      int scena = widget.cscena;

      if(scena == cha_dic[widget.cname]['scenario_num']){
        isBF = true;
        return;
      }
      //이상한 시나값 || 첫만남 진행불가
      if(scena >= cha_dic[widget.cname]['scenario_num'] ||
         scena.isNegative ||
        (scena == 0 && cha_dic[widget.cname]['place'][widget.date][0]==0) ||
        (scena == 0 && cha_dic[widget.cname]['place'][widget.date][1]==0)){
        return;
      }
      //1. 친밀도 충분한가? 2. 위치에 있는가?
      if(value >= cha_dic[widget.cname]['scenario_condi'][scena]){
        if(cha_dic[widget.cname]['scenario_placecap'][scena] == 0 ||
            cha_dic[widget.cname]['scenario_placecap'][scena] == cha_dic[widget.cname]['place'][widget.date][0] ||
            cha_dic[widget.cname]['scenario_placecap'][scena] == cha_dic[widget.cname]['place'][widget.date][1]){
          isScenable = true;
          return;
        }
      }
    } catch (e) {}
  }

  // changePlaceToDate() : 장소 텍스트 바꿔줌
  void changePlaceToDate(){
    try {
      if (cha_dic[widget.cname] == null) {
        widget.cplace1 = '-';
        widget.cplace2 = '--';
        return;
      }
      List li = cha_dic[widget.cname]['place_list'];
      List place = cha_dic[widget.cname]['place'][widget.date];
      widget.cplace1 = li[place[0]];
      widget.cplace2 = li[place[1]];
    }catch(e){
      widget.cplace1 = '?';
      widget.cplace2 = '??';
    }
  }

  Future<void> loadDic() async{
    if(cha_dic['강우빈'] == null){
      String data = await DefaultAssetBundle.of(context).loadString("raw/character_dic.json");
      cha_dic = jsonDecode(data);
      setState(() {
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    te1.text = widget.cvalue.toString();
    te2.text = widget.cscena.toString();
    te0.text = widget.cname;
    try{
      cha_dic = jsonDecode(File('raw/character_dic.json').readAsStringSync());
    }catch(e){
      loadDic();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    changePlaceToDate();
    checkScena();
    return Container(
      height: 60,
      color: isBF ? Palette.bestfriend : isScenable ? Palette.ucanscena : null,
      child: Column(
        children: [
          Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 2,
              child: GestureDetector(
                onLongPress: (){
                  setState(() {
                    isEditmode=!isEditmode;
                    if(isEditmode)
                      widget.cname = te0.text;
                  });
                },
                child: TextField(
                  controller: te0,
                  textAlign:  TextAlign.center,
                  readOnly: isEditmode,
                  decoration: InputDecoration(
                      border: InputBorder.none,
                    fillColor: isEditmode ? Colors.red.withOpacity(0.1) : null,
                  ),

                  onTap: (){setState(() {
                    isEditmode=!isEditmode;
                    if(isEditmode)
                      widget.cname = te0.text;
                  });},
                ),
              ),
            ),
            myDiv,
            Expanded(
              flex: 1,
              child: Focus(
                child: TextField(
                  controller: te1,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(hintText: '친밀도'),
                  onChanged: (s){
                    try{
                      widget.cvalue = int.parse(s);
                    }catch(e){}
                  },
                  onTapOutside: (_){FocusScope.of(context).unfocus();},
                ),
                onFocusChange: (hasFocus){
                  try{
                    widget.cvalue = int.parse(te1.toString());
                  }catch(e){;}
                  if(!hasFocus)setState(() {checkScena();});
                  },
              ),
            ),
            myDiv,
            Expanded(
              flex: 1,
              child: GestureDetector(
                onTap: (){
                  showDialog<List<int>>(
                      context: context,
                      builder: (BuildContext b)=>Dialog.fullscreen(child: ScenaDlg(widget.cname,widget.cscena),)
                  ).then((value) {
                    setState(() {
                      if(cha_dic[widget.cname]==null) {
                        widget.cscena=value![0];
                        return;
                      };
                      if(value![0]>=0 && value[0]<=cha_dic[widget.cname]['scenario_num']){
                        widget.cscena=value[0];
                        widget.cvalue += value[1];
                        te1.text = widget.cvalue.toString();
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('시나리오 변경 완료. 친밀도 ${value[1]}만큼 변화'),
                              duration: Duration(seconds: 4),
                            )
                        );
                      };
                    });
                  });
                },
                child:Container(
                    color: Palette.memobody.withValues(alpha: 0),
                    child: Center(child: Text(widget.cscena.toString()))
                ),
              ),
              
              
              /*Focus(
                child: TextField(
                  controller: te2,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(hintText: '시나리오'),
                  onChanged: (s){
                    try{
                      widget.cscena = int.parse(s);
                    }catch(e){}
                  },
                  onTapOutside: (_){FocusScope.of(context).unfocus();},
                ),
                onFocusChange: (hasFocus){
                  try{
                    widget.cscena = int.parse(te2.toString());
                  }catch(e){;}
                  if(!hasFocus)setState(() {checkScena();});
                  },
              ),*/
            ),
            myDiv,
            if(widget.cplace1 != widget.cplace2)...[
              Expanded(
                flex: 3,
                child: Text(widget.cplace1,textAlign: TextAlign.center, style: tsAM,),
              ),
              Expanded(
                flex: 3,
                child: Text(widget.cplace2,textAlign: TextAlign.center, style: tsPM,),
              ),
            ],
            if(widget.cplace1 == widget.cplace2)
              Expanded(
                flex: 6,
                child: Text(widget.cplace1,textAlign: TextAlign.center, style: tsAM,),
              ),
            if(widget.isCheckmode)
              Checkbox(
                  value: widget.isChecked,
                  onChanged: (b){setState(() {
                    widget.isChecked = !widget.isChecked;
                  });})
            ],
          )
      ]),
    );
  }
}




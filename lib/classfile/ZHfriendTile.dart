import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:school_life_diary/classfile/ZHfriend.dart';
import 'package:school_life_diary/palette/Palette.dart';
import 'package:school_life_diary/classfile/ScenaDlg.dart';

abstract class SLWidget extends StatefulWidget{
  SLWidget({Key? key}):super(key: key){}
  bool isChecked = false;
}

class ZHfriendTile extends SLWidget{
  ZHfriendTile({Key? key, ZHfriend? zhf, int? dat, bool? isch}):super(key: key){
    zhfriend = zhf!;
    date = dat!;
    isCheckmode = isch!;
  }

  ZHfriend zhfriend = ZHfriend(WidgetType.ZHFriend);
  int date = 1;
  bool isCheckmode = false;


  @override
  State<ZHfriendTile> createState() => _ZHfriendTile();
}

class _ZHfriendTile extends State<ZHfriendTile> {

  static Map<String,dynamic> cha_dic = {};
  bool isScenable = false;
  bool isBF = false;
  String place1 = '';
  String place2 = '';
  final myDiv = Container(width: 1,height: 30,color: Colors.grey,);
  final TextEditingController teName = TextEditingController();
  final TextEditingController teValue = TextEditingController();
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

  // 현재 캐릭터가 시나가능한지 베프인지를 조사.
  // 결과는 isScenable,isBF에 저장
  void checkScena(){
    isScenable = widget.zhfriend.isScenable();
    isBF = widget.zhfriend.isBF();
  }

  // changePlaceToDate() : 장소 텍스트 바꿔줌
  void changePlaceToDate(){
    try {
      if (ZHfriend.cha_dic[widget.zhfriend.name] == null) {
        place1 = '-';
        place2 = '--';
        return;
      }
      List li = ZHfriend.cha_dic[widget.zhfriend.name]['place_list'];
      List place = ZHfriend.cha_dic[widget.zhfriend.name]['place'][widget.date];
      place1 = li[place[0]];
      place2 = li[place[1]];
    }catch(e){
      place1 = '?';
      place2 = '??';
    }
  }

  Future<void> loadDic() async{
    if(ZHfriend.cha_dic['강우빈'] == null){
      String data = await DefaultAssetBundle.of(context).loadString("raw/character_dic.json");
      ZHfriend.cha_dic = jsonDecode(data);
      setState(() {
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    teValue.text = widget.zhfriend.value.toString();
    teName.text = widget.zhfriend.name;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    changePlaceToDate();
    checkScena();
    return Container(
      height: 50,
      color: isBF ? Palette.bestfriend : isScenable ? Palette.ucanscena : null,
      child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: teName,
                    textAlign:  TextAlign.center,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                    ),
                    onChanged: (s){setState(() {widget.zhfriend.name = s;});},
                  ),
                ),
                myDiv,
                Expanded(
                  flex: 1,
                  child: Focus(
                    child: TextField(
                      controller: teValue,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(hintText: '친밀도'),
                      onChanged: (s){
                        try{
                          widget.zhfriend.value = int.parse(s);
                        }catch(e){}
                      },
                      onTapOutside: (_){FocusScope.of(context).unfocus();},
                    ),
                    onFocusChange: (hasFocus){
                      try{
                        widget.zhfriend.value = int.parse(teValue.toString());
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
                      showDialog<ScenadlgResponse>(
                          context: context,
                          builder: (BuildContext b)=>Dialog.fullscreen(
                            child: ScenaDlg(widget.zhfriend.name,widget.zhfriend.scenario),)
                      ).then((value) {
                        if(value!=null) {
                          setState(() {
                          if(ZHfriend.cha_dic[widget.zhfriend.name]==null) {
                            widget.zhfriend.scenario=value.selectedScena;
                            return;
                          };
                          if(value.willchange){
                            widget.zhfriend.scenario=value.selectedScena;
                            widget.zhfriend.value += value.addvalue;
                            teValue.text = widget.zhfriend.value.toString();
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('시나리오 변경 완료. 친밀도 ${value.addvalue}만큼 변화'),
                                  duration: Duration(seconds: 4),
                                )
                            );
                          };
                        });
                        }
                      });
                    },
                    child:Container(
                        color: Palette.memobody.withValues(alpha: 0),
                        child: Center(child: Text(widget.zhfriend.scenario.toString()))),
                  ),
                ),
                myDiv,
                if(place1 != place2)...[
                  Expanded(
                    flex: 3,
                    child: Text(place1,textAlign: TextAlign.center, style: tsAM,softWrap: false,),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(place2,textAlign: TextAlign.center, style: tsPM,softWrap: false,),
                  ),
                ],
                if(place1 == place2)
                  Expanded(
                    flex: 6,
                    child: Text(place1,textAlign: TextAlign.center, style: tsAM,),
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

class ZHString extends SLWidget{
  ZHString({Key? key,required this.zhs, required this.isCheckmode}):super(key: key){
  }

  final ZHstring zhs;
  late final bool isCheckmode;

  @override
  State<ZHString> createState() => _ZHString();
}

class _ZHString extends State<ZHString>{
  TextEditingController te = TextEditingController();

  @override
  void initState() {
    te.text = widget.zhs.s;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: IntrinsicHeight(
        child: SizedBox(
          //height: 60,
          child: Row(
            children: [
              Expanded(
                flex: 8,
                child: TextField(
                  maxLines: null,
                  controller: te,
                  expands: true,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (str){widget.zhs.s = te.text;},
                ),
              ),
              if(widget.isCheckmode)
              Expanded(
                flex: 2,
                child: Checkbox(
                    value: widget.isChecked,
                    onChanged: (b){setState(() {
                      widget.isChecked = !widget.isChecked;
                    });}
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

}
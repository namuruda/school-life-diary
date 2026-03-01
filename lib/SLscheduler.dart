import 'package:flutter/material.dart';
import 'package:school_life_diary/classfile/ZHplayer.dart';
import 'package:school_life_diary/palette/Palette.dart';

enum ScheduleMode{
  scenario,
  talk
}

class InfoForSort {
  InfoForSort(this.name,this.p,this.ptype,this.info);
  String name;
  double p;
  int? ptype;
  String info;
}

class Slscheduler extends StatefulWidget {
  const Slscheduler({Key? key, required this.zhp}) : super(key: key);

  final ZHPlayer zhp;

  @override
  State<Slscheduler> createState() => _SlschedulerState();
}

class _SlschedulerState extends State<Slscheduler> {
  ScheduleMode? _mode = ScheduleMode.scenario;
  final int datecrit = 0;
  final List<String> containerTitle = [
    '불새언덕 위','불새언덕 아래 & 풀잎시장', '교실동',
    '운동장', '카페테리아', '특별관', '생태학습공원', '보건실'
  ];

  List<InfoForSort> Cha_SortedList = [];
  Map<int,List<String>> infoMap_scena = {};
  Map<int,List<String>> infoMap_talk = {};
  List<String> infoMap_near = [];

  void makeContainerMap() {
    //맵 초기화
    infoMap_scena.clear();
    infoMap_talk.clear();
    infoMap_near.clear();
    //시나리오 맵 채우기
    for(var i in widget.zhp.getZHFriend()){
      if(!i.isScenable()) continue;
      else {
        int key = i.getNextScenaPType();
        String val = i.getNextScenaString();
        if(infoMap_scena.containsKey(key)){
          infoMap_scena[key]!.add(val);
        }else{
          infoMap_scena[key] = <String>[val];
        }
      }
    }
    //정렬용 리스트 채우기 & 정렬
    for(var i in widget.zhp.getZHFriend()){
      if(i.isBF()){continue;}
      if(!i.isCharacter()){continue;}
      else{Cha_SortedList.add(InfoForSort(i.name, i.getPriority(),i.getTalkPType(), i.getTalkString()));}
    }
    Cha_SortedList.sort((a,b){
      double res = b.p-a.p;
      if(res == 0) return 0;
      else if (res.isNegative) return -1;
      else return 1;
    });
    //대화 맵 채우기
    for(int i=0;i<Cha_SortedList.length;i++){
      int? key = Cha_SortedList[i].ptype;
      String? val = '#${i+1} ${Cha_SortedList[i].info}';

      if(key==null)continue;
      if(infoMap_talk.containsKey(key)){
        infoMap_talk[key]!.add(val);
      }else{
        infoMap_talk[key] = <String>[val];
      }
    }
    // near 맵 채우기
    for(var i in widget.zhp.getZHFriend()){
      if(i.isnear(crit: datecrit)){
        infoMap_near.add('#${i.name}');
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    makeContainerMap();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.memobody,
      appBar: AppBar(
        title: Text('스케쥴'),
        backgroundColor: Palette.priorbar,
        foregroundColor: Palette.white,
      ),
      body: Column(
        children: [
          RadioGroup<ScheduleMode>(
            groupValue: _mode,
            onChanged: (ScheduleMode? sm){
              setState(() {
                _mode = sm;
              });
            },
            child: const Row(
              children: [
                Expanded(
                  child: RadioListTile<ScheduleMode>(
                    value: ScheduleMode.scenario,
                    title: Text('시나리오'),
                  ),
                ),
                Expanded(
                  child: RadioListTile<ScheduleMode>(
                    value: ScheduleMode.talk,
                    title: Text('대화'),
                  ),
                ),
              ],
            ),
          ),
          if(_mode==ScheduleMode.scenario)
            Expanded(
              child: ListView.builder(
                itemCount: containerTitle.length+1,
                itemBuilder: (BuildContext b, int index){
                  if(index==containerTitle.length){
                    if(infoMap_near.isEmpty){
                      return const SizedBox(width: 0,height: 0,);
                    }
                    List<Widget> wl = [const Text('해당 인원의 시나리오를 오늘 내로 보시오!!!',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),)];
                    for(var i in infoMap_near){
                      wl.add(Text(i));
                    }
                    return Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10.0),
                              border: BoxBorder.all(color: Palette.notifiborder,width: 4.0),
                              color: Palette.notifibody,
                            ),
                            child: Column(
                              children: wl,
                            ),
                        ),
                    );
                  }
                  if(infoMap_scena[index]==null){
                    return const SizedBox(width: 0,height: 0,);
                  }
                  List<Widget> wl = [Text(containerTitle[index])];
                  for(var i in infoMap_scena[index]!){
                    wl.add(Text(i));
                  }
                  return Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                        border: BoxBorder.all(color: Palette.notifiborder,width: 4.0),
                        color: Palette.notifibody,
                      ),
                      child: Column(
                        children: wl,
                      ),
                    ),
                  );
                },
              ),
            ),
          if(_mode==ScheduleMode.talk)
            Expanded(
              child: ListView.builder(
                itemCount: containerTitle.length,
                itemBuilder: (BuildContext b, int index){
                  if(infoMap_talk[index]==null){
                    return const SizedBox(width: 0,height: 0,);
                  }
                  List<Widget> wl = [Text(containerTitle[index])];
                  for(var i in infoMap_talk[index]!){
                    wl.add(Text(i));
                  }
                  return Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                        border: BoxBorder.all(color: Palette.notifiborder,width: 4.0),
                        color: Palette.notifibody,
                      ),
                      child: Column(
                        children: wl,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:school_life_diary/CharacterInfo.dart';
import 'package:school_life_diary/PriorityPage.dart';
import 'package:school_life_diary/classfile/ZHfriend.dart';
import 'package:school_life_diary/classfile/ZHfriendTile.dart';
import 'package:school_life_diary/classfile/ZHplayer.dart';
import 'package:school_life_diary/SLscheduler.dart';
import 'package:school_life_diary/EditPage.dart';
import 'dart:io';
import 'dart:ui';
import 'dart:convert';
import 'palette/Palette.dart';

const List<int> daylist = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,
  16,17,18,19,20,21,22,23,24,25,26,27,28,29,30];
final List<DropdownMenuItem<int>> dayMenuItem = daylist.map<DropdownMenuItem<int>>((int i){
  return DropdownMenuItem<int>(
    value: i,
    child: Text('$i일차'),
  );
}).toList();
enum MenuEntry{
  newTarget,
  deleteFile,
  calculPriority,
  info,
  newMemo,
  edit,
  reset
}

//파일 인자로 받고 읽어서 화면에 표현하는 클래스
class SLdiary extends StatefulWidget {
  SLdiary(this.file);

  File file;
  @override
  State<SLdiary> createState() => _SLdiaryState();
}

class _SLdiaryState extends State<SLdiary> with WidgetsBindingObserver{

  String file_data = '';
  late ZHPlayer zhp;
  List<SLWidget> contentList = [];
  bool isChoosemode = false;
  late final AppLifecycleListener _listener;


  //saveTiletoPlayer() : mytile -> Player
  // void savePlayerFromTile(){
  //   for(int i=0;i<mylist.length;i++){
  //     player.targetList_name[i] = mylist[i].cname;
  //     player.targetList_value[i] = mylist[i].cvalue;
  //     player.targetList_scenario[i] = mylist[i].cscena;
  //   }
  // }

  // makeTileFromPlayer : mylist 리셋후 Player -> mytile
  void makeTileFromPlayer(){
    contentList.clear();
    for(int i=0; i<zhp.countSLContent();i++){
      contentList.addAll(zhp.getWidgets(isChoosemode));
    }
  }

  @override
  void initState() {
    // File -> Player (Player -> File은 화면에서 나갈 때)
    file_data = widget.file.readAsStringSync();
    try{zhp = ZHPlayer.fromJson(jsonDecode(file_data));}
    catch(err){debugPrint(err.toString());}
    //Player -> MyTile
    makeTileFromPlayer();
    WidgetsBinding.instance.addObserver(this);
    _listener = AppLifecycleListener(
      onExitRequested: ()async{
        widget.file.writeAsStringSync(zhp.toJson());
        return AppExitResponse.exit;
      }
    );

    super.initState();
  }

  // 강종시 데이터 저장
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('didChangeAppLifecycleState');
    switch(state){
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        //savePlayerFromTile();
        widget.file.writeAsStringSync(zhp.toJson());
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.memobody,
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.arrow_forward),
          onPressed: (){
          Navigator.of(context).push(MaterialPageRoute(builder: (context)=>Slscheduler(zhp: zhp)));
        }
      ),
      appBar: AppBar(
        title: Text(zhp.name),
        backgroundColor: Palette.green,
        foregroundColor: Colors.white,
        actions : [
          DropdownButton(
            items: dayMenuItem,
            value: zhp.day,
            style: const TextStyle(color: Colors.white,fontSize: 15),
            icon: const Icon(Icons.arrow_drop_down,color: Colors.white,),
            menuMaxHeight: 300,
            dropdownColor: Palette.green,
            onChanged: (int? ele){
              setState(() {
                //savePlayerFromTile();
                zhp.setDate(ele!);
                makeTileFromPlayer();
              });
              widget.file.writeAsString(zhp.toJson());
              },
          ),
          MenuAnchor(
            menuChildren: [
              SubmenuButton(
                child: const Text('행 생성'),
                menuChildren: <Widget>[
                  MenuItemButton(
                    child: const Text('새로운 캐릭터'),
                    onPressed: (){_activate(MenuEntry.newTarget);},
                  ),
                  MenuItemButton(
                    child: const Text('새로운 메모'),
                    onPressed: (){_activate(MenuEntry.newMemo);},
                  ),
                ],
              ),
              SubmenuButton(
                child: const Text('특별한 행동'),
                menuChildren: [
                  MenuItemButton(
                    child: const Text('도움되는 정보'),
                    onPressed: (){_activate(MenuEntry.info);},
                  ),
                  MenuItemButton(
                    child: const Text('우선도 보기'),
                    onPressed: (){_activate(MenuEntry.calculPriority);},
                  ),
                  MenuItemButton(
                    child: const Text('편집하기'),
                    onPressed: (){_activate(MenuEntry.edit);},
                  )
                ],
              ),
              if(!isChoosemode)
              MenuItemButton(
                child: const Text('행 삭제하기'),
                onPressed: (){_activate(MenuEntry.deleteFile);},
              ),
              if(isChoosemode)
              MenuItemButton(
                child: const Text('선택한 행 삭제'),
                onPressed: (){_activate(MenuEntry.deleteFile);},
              ),
              MenuItemButton(
                child: const Text('초기화'),
                onPressed: (){_activate(MenuEntry.reset);},
              ),
            ],
            builder: (context,contoller,chil){
              return IconButton(
                onPressed: (){
                  if(contoller.isOpen) contoller.close();
                  else contoller.open();
                },
                icon: const Icon(Icons.more_vert),
              );
            },
          ),
        ],
      ),
      body: Center(
        child:ListView.builder(
          itemCount: zhp.countSLContent(),
          itemBuilder: (context,i){
            return contentList[i];
          },
        )
      ),

    );
  }

  void _activate(MenuEntry me) async {
    //savePlayerFromTile();
    if(me == MenuEntry.newTarget){ // 열 생성
      setState(() {
        zhp.addContent(WidgetType.ZHFriend);
        makeTileFromPlayer();
      });
    }
    if(me == MenuEntry.deleteFile){ //열 삭제
      if(!isChoosemode){
        setState(() {isChoosemode = !isChoosemode;makeTileFromPlayer();});
      }else{
        setState(() {
          isChoosemode = !isChoosemode;
          for(int i=contentList.length-1;i>=0;i--){
            if(contentList[i].isChecked){
              zhp.removeContent(i);
            }
          }
          makeTileFromPlayer();
        });
      }

    }
    if(me == MenuEntry.calculPriority){
      // 타일 데이터를 저장후 플레이어 데이터를 우선도창에 넘김.
      // 우선도창에서 계산하여 결과를 표시
      Navigator.of(context).push(MaterialPageRoute(builder: (context) =>
          PriorityPage(zhp.getName(),
            zhp.getValue(),
            zhp.getScena(),
            zhp.day)
      ));
    }
    if(me == MenuEntry.info){
      Navigator.push(context, MaterialPageRoute(builder: (c)=>CharacterInfo()));
    }
    if(me==MenuEntry.newMemo){
      setState(() {
        zhp.addContent(WidgetType.ZHString);
        makeTileFromPlayer();
      });
    }
    if(me==MenuEntry.edit){
      Navigator.of(context).push(MaterialPageRoute(builder: (con){return Editpage(slc: zhp.contentList);}))
      .then((v){setState(() {makeTileFromPlayer();});});
    }
    if(me==MenuEntry.reset){
      switch(await showDialog<bool>(
          context: context,
          builder: (_){
            return SimpleDialog(
              title: const Text('초기화 주의!'),
              children: [
                const Text('정말로 초기화 하시겠습니까?'),
                SimpleDialogOption(
                  child: Text('>초기화한다'),
                  onPressed: (){Navigator.pop(context,true);},
                ),
                SimpleDialogOption(
                  child: Text('>초기화하지 않는다'),
                  onPressed: (){Navigator.pop(context,false);},
                ),
              ],
            );
          }
          )
      ){
        case true:
          zhp.resetTile();
          setState(() {
            makeTileFromPlayer();
          });
          widget.file.writeAsStringSync(zhp.toJson());
          break;
        default:
      }
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    //savePlayerFromTile();
    widget.file.writeAsStringSync(zhp.toJson());
    WidgetsBinding.instance.removeObserver(this);
    _listener.dispose();
    contentList.clear();
    super.dispose();
  }
}

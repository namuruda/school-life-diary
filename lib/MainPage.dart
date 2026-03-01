import 'dart:io';

import 'package:flutter/material.dart';
import 'package:school_life_diary/SLdiary.dart';
import 'package:school_life_diary/palette/Palette.dart';
import 'package:path_provider/path_provider.dart';
import 'classfile/ZHplayer.dart';
import 'classfile/ZHfriend.dart';
import 'dart:convert';

class MainPage extends StatefulWidget {
  const MainPage({Key? key}) : super(key: key);

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final String player_file_path = 'player_in_SLD';
  List<String> playerName = [];
  List<int> playerDay = [];
  TextEditingController te1 = TextEditingController();
  bool isDeletemode = false;
  late Directory dir;

  bool try_vali(String s){
    List<String> li = ['\\','/',':','*','?','"','<','>','|','.'];
    for(String i in li){
      if(s.contains(i))return false;
    }
    if(s.length > 10)return false;
    return true;
  }

  Future<Directory> _getMyDir() async {
    var dd = await getApplicationDocumentsDirectory();
    return Directory('${dd.path}/$player_file_path');
  }

  @override
  void initState() {
    // TODO: implement initState
    ZHfriend.dicinit(context);
    super.initState();
  }

  Future<bool> myinit() async{
    dir = await _getMyDir();
    await dir.create();
    playerName.clear();
    playerDay.clear();
    await for(var entity in dir.list(followLinks: false) ){
      if(entity is File) {
        String s = (entity).readAsStringSync();
        try {
          //Player player = Player.fromJson(jsonDecode(s));
          //playerName.add(player.name);
          //playerDay.add(player.day);
          ZHPlayer zhp = ZHPlayer.fromJson(jsonDecode(s));
          playerName.add(zhp.name);
          playerDay.add(zhp.day);
        } catch (err) {
          debugPrint('파일 오류!! 읽기 실패했습니다..');
        }
      }
    }
    return true;
  }

  Future<void> show_dlg() async {
    String str1 = '';
    await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (BuildContext con){
          return SizedBox(
            height: 300,
            child: Padding(
              padding: EdgeInsets.only(
                  top:20,
                  left: 20,
                  right: 20,),
              child: Column(
                children: [
                  Text('플레이어 이름 입력'),
                  TextField(
                    controller: te1,
                    decoration: InputDecoration(labelText: 'name'),
                  ),
                  ElevatedButton(
                    child: Text('입력'),
                    onPressed: ()async{
                      String s = te1.text;
                      if(playerName.contains(s)){
                        setState(() {str1 = '└>이름이 중복됐어!';});
                        return;
                      }
                      if(s==''){
                        setState(() {str1 = '└>아무 이름이라도 써줘!';});
                        return;
                      }
                      if(!try_vali(s)){
                        setState(() {str1 = '└>제대로된 이름을 써줘!';});
                        return;
                      }
                      //Player player = Player(s, 1);
                      ZHPlayer zhp = ZHPlayer(s, 1);
                      File file = File('${dir.path}/$s.json');
                      if(!await file.exists()) file.create();
                      file.writeAsString(zhp.toJson());
                      setState(() {});
                      ScaffoldMessenger.of(con).showSnackBar(SnackBar(content: Text('생성 완료')));
                      te1.text = '';
                      Navigator.of(con).pop();
                    },
                  ),
                  Text('$str1'),
                ],
              ),
            ),
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.green,
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              Container(
                margin: EdgeInsets.only(top: 30),
                child: const Text('학교생활 다이어리',
                  style: TextStyle(color: Palette.white, fontSize: 30),
                ),
              ),
              const Divider(height: 30,indent: 30,endIndent: 30,color: Palette.white,),
              Container(
                width: MediaQuery.of(context).size.width-100,
                height: 500,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: FutureBuilder<bool>(
                  future: myinit(),
                  builder: (BuildContext ctx, AsyncSnapshot<bool> snapshot){
                    if(snapshot.hasData){
                      return ListView.builder(
                          itemCount: playerName.length,
                          itemBuilder: (context,i){
                            return ListTile(
                              title: Text(playerName[i]),
                              trailing: Text('${playerDay[i]}일차'),
                              onTap: ()async{
                                if(!isDeletemode) {
                                  try{
                                  var file = File('${dir.path}/${playerName[i]}.json');
                                  Navigator.of(context).push<void>(MaterialPageRoute(
                                      builder: (con){return SLdiary(file);}
                                  )
                                  ).then((v){setState(() {
                                  });});
                                }catch(err){
                                    debugPrint('파일 오류: 이 플레이어의 파일이 이상하다');
                                }}
                                else if(isDeletemode){
                                  showDialog<bool>(
                                      context: context,
                                      builder: (context){
                                        return Dialog(
                                          child: SizedBox(
                                            width: 400,
                                            height: 170,
                                            child: Column(children: [
                                              Container(
                                                margin: const EdgeInsets.only(top: 40),
                                                child: Text('\'${playerName[i]}\' 삭제할까요?',style: TextStyle(fontSize: 20),),
                                              ),
                                              Expanded(child: SizedBox()),
                                              Container(
                                                margin: const EdgeInsets.all(20),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.end,
                                                  children: [
                                                    TextButton(onPressed: (){Navigator.pop(context,true);}, child:Text('네')),
                                                    TextButton(onPressed: (){Navigator.pop(context,false);}, child:Text('아니요')),
                                                ],),
                                              ),
                                            ],),
                                          ),
                                        );
                                      },
                                  ).then((value){
                                    if(value !=null){
                                      if(value){
                                        File('${dir.path}/${playerName[i]}.json').delete();
                                        setState(() {
                                          playerName.removeAt(i);
                                          playerDay.removeAt(i);
                                        });
                                      }
                                    }
                                  });
                                }
                              },
                            );
                          }
                      );
                    }else{
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 60,
                              height: 60,
                              child: CircularProgressIndicator(),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: Text('잠시 파일 읽는 중...'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                )
              ),
              const SizedBox(height: 30,),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: ()async{
                      await show_dlg();
                    },
                    child: Text('플레이어 생성'),
                    style: TextButton.styleFrom(backgroundColor: Colors.green[800],foregroundColor: Colors.white),
                  ),
                  if(!isDeletemode)
                  TextButton(
                    onPressed: (){setState(() {isDeletemode = !isDeletemode;});},
                    child: Text('플레이어 삭제'),
                    style: TextButton.styleFrom(backgroundColor: Colors.green[800],foregroundColor: Colors.white),
                  ),
                  if(isDeletemode)
                  TextButton(
                    onPressed: (){setState(() {isDeletemode = !isDeletemode;});},
                    child: Text('대상 선택'),
                    style: TextButton.styleFrom(backgroundColor: Colors.red,foregroundColor: Colors.white),
                  ),
                  Image.asset('raw/broom.png',width: 75,height: 75,),
                ],
              ),
            ],
          ),
        ),
      )
    );
  }
}

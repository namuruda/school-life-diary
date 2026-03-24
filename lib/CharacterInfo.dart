import 'dart:convert';

import 'package:flutter/material.dart';
import 'palette/Palette.dart';
import 'dart:io';

import 'package:school_life_diary/InfoView.dart';

class CharacterInfo extends StatelessWidget {
  CharacterInfo({super.key});

  late Map<String,dynamic> infolist;

  Future<bool> loadFile(BuildContext context) async{
    infolist = jsonDecode(await DefaultAssetBundle.of(context).loadString("raw/info_list.json"));
    return true;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.memobody,
      appBar: AppBar(
        title: const Text('정보 보기'),
        foregroundColor: Colors.white,
        backgroundColor: Colors.green,
      ),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: FutureBuilder<bool>(
          future: loadFile(context),
          builder: (BuildContext ctx, AsyncSnapshot<bool> snapshot){
            if(!(snapshot.hasData))
            {return Center(child: Image.asset('assets/chuchu.png'),);}
            else
            {
              List<dynamic> li = infolist['file_names'];
              int fileNum = infolist['file_num'];
              return ListView.builder(
              itemCount: fileNum,
              itemBuilder: (context,index){
                return ListTile(
                  title: Text(li[index]),
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (c)=>InfoView(li[index])));
                  },
                );
              },
            );}
          },
        ),
      ),
    );
  }
}

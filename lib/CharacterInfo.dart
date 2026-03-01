import 'package:flutter/material.dart';
import 'palette/Palette.dart';
import 'dart:io';

import 'package:school_life_diary/InfoView.dart';

class CharacterInfo extends StatelessWidget {
  Directory dir = Directory('raw/info');
  late List<String> li = dir.listSync().map((e) => e.path.split('\\').last).toList();


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Palette.memobody,
      appBar: AppBar(
        title: Text('정보 보기'),
        foregroundColor: Colors.white,
        backgroundColor: Colors.green,
      ),
      body: ListView.builder(
        itemCount: li.length,
        itemBuilder: (context,index){
          return ListTile(
            title: Text(li[index].split('.')[0]),
            onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (c)=>InfoView(li[index])));
            },
          );
        },
      ),
    );
  }
}

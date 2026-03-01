import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:school_life_diary/classfile/ZHfriend.dart';
import 'package:school_life_diary/palette/Palette.dart';

class Editpage extends StatefulWidget {
  const Editpage({Key? key, required List<SLcontent> this.slc}) : super(key: key);

  final List<SLcontent> slc;

  @override
  State<Editpage> createState() => _EditpageState();
}

class _EditpageState extends State<Editpage> {
  @override
  Widget build(BuildContext context) {
    Widget proxyDeco(Widget child, int ind, Animation<double> ani){
      return AnimatedBuilder(
        animation: ani,
        builder: (BuildContext con, Widget? child){
          final double aniv = Curves.easeInOut.transform(ani.value);
          final double elev = lerpDouble(0, 6, aniv)!;
          return Material(
            child: child,
            color: Palette.memobody,
            elevation: elev,
          );
        },
        child: child,
      );
    }

    return Scaffold(
      backgroundColor: Palette.memobody,
      appBar: AppBar(
        backgroundColor: Palette.editcolor,
        foregroundColor: Palette.white,
        leading: IconButton(onPressed: (){Navigator.pop(context);}, icon: const Icon(Icons.arrow_back)),
        title: const Text('리스트 편집'),
      ),
      body: ReorderableListView.builder(
          itemBuilder: (_,index){
            return widget.slc[index].toReorderWidget();
          },
          itemCount: widget.slc.length,
          onReorder: (int oldi, int newi){
            setState(() {
              if(oldi<newi){
                newi -= 1;
              }
              final SLcontent item = widget.slc.removeAt(oldi);
              widget.slc.insert(newi, item);
            });
          },
          proxyDecorator: proxyDeco,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'palette/Palette.dart';

class InfoView extends StatelessWidget {
  InfoView(this.name, {super.key});
  final String name;
  late final String text;

  Future<bool> loadFile(BuildContext context) async{
    text = await DefaultAssetBundle.of(context).loadString("raw/info/$name.txt");
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.memobody,
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: Text(name),
      ),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: FutureBuilder<bool>(
          future: loadFile(context),
          builder: (BuildContext ctx, AsyncSnapshot<bool> snapshot){
            if(!(snapshot.hasData))
              {return Center(child: Image.asset('assets/chuchu.png'),);}
            else
              {return SingleChildScrollView(
                child: Text(text+'\n\n\n', style: TextStyle(fontSize: 20),),
              );}
          },
        ),
      ),
    );
  }
}

import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:school_life_diary/classfile/ZHfriend.dart';
import 'package:school_life_diary/palette/Palette.dart';

class ScenadlgResponse{
  ScenadlgResponse(this.selectedScena, this.addvalue, this.willchange){}
  int selectedScena;
  int addvalue;
  bool willchange;
}

class ScenaDlg extends StatefulWidget{
  ScenaDlg(String cn, int sc){
    cname=cn;
    scena=sc;
  }
  String cname = '';
  int scena = 0;

  State<ScenaDlg> createState() => _ScenaDlgState();
}

class _ScenaDlgState extends State<ScenaDlg>{
  int choosed_scena = -1; // 해당 시나로 바꿈
  int res_value = 0;
  bool change_value = false;
  bool isChara = false;

  String getDetail(int n){
    String res = '';
    if(!isChara) return '존재하지 않는 캐릭터';

    if(n == widget.scena+1){
      res += '---(다음 시나리오)---\n';
    }

    if(n>ZHfriend.cha_dic[widget.cname]['scenario_num'] || n<=0){
      return '만나지 않은 상태';
    }

    res += ZHfriend.cha_dic[widget.cname]['scena_placetext'][n];
    if(ZHfriend.cha_dic[widget.cname]['how_scena'][n]){
      res +='에서 대화 \n';
    }else{
      res += '에 접근\n';
    }
    res += '조건: 친밀도 ${ZHfriend.cha_dic[widget.cname]['scenario_condi'][n-1]}';
    if(ZHfriend.cha_dic[widget.cname]['special_condi'][n]!=null){
      res += ', ${ZHfriend.cha_dic[widget.cname]['special_condi'][n]}';
    }

    res += '\n시나리오 팁 : ${ZHfriend.cha_dic[widget.cname]['scena_tip'][n]}';

    return res;
  }
  @override
  void initState() {
    choosed_scena = widget.scena;
    if(ZHfriend.cha_dic[widget.cname]!=null){
      isChara=true;
      if(choosed_scena < ZHfriend.cha_dic[widget.cname]['scenario_num'])
        choosed_scena += 1;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Palette.green,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('시나리오 선택',style: TextStyle(fontSize: 30,color: Palette.white),),
          Expanded(
            flex: 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_left),
                  onPressed: (){
                    setState(() {
                      if(!isChara){
                        choosed_scena -= 1;
                        return;
                      }
                      if(choosed_scena>0)
                        choosed_scena -= 1;
                    });
                  },
                ),
                Container(
                  color: Palette.white,
                  width: 200,
                  height: 200,
                  child: Center(
                      child:Text(
                        choosed_scena.toString(),
                        style: TextStyle(
                          fontSize: 100,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[400],
                        ),
                      )
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.arrow_right),
                  onPressed: (){
                    setState(() {
                      if(!isChara){
                        choosed_scena += 1;
                        return;
                      }
                      if(choosed_scena<ZHfriend.cha_dic[widget.cname]['scenario_num'])
                        choosed_scena += 1;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              width: MediaQuery.of(context).size.width*0.6,
              height: 150,
              color: Palette.white,
              child: SingleChildScrollView(
                child: Text(getDetail(choosed_scena)),
              ),
            ),
          ),
          SizedBox(height: 10,),
          Padding(
            padding: EdgeInsets.all(8),
            child: Card(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 5,),
                  const Text('추천값으로 친밀도 추가 '),
                  Checkbox(value: change_value, onChanged: (b){setState(() {
                    change_value = !change_value;
                  });}),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(onPressed: (){Navigator.pop(context,ScenadlgResponse(0, 0, false));}, child: Text('취소')),
              TextButton(
                  onPressed: (){
                    try {
                      res_value = ZHfriend.cha_dic[widget.cname]['scenario_getvalue'][choosed_scena-1];
                    }catch(e){res_value=0;}
                    if(change_value) Navigator.pop(context,ScenadlgResponse(choosed_scena, res_value, true));
                    else Navigator.pop(context,ScenadlgResponse(choosed_scena, 0, true));
                },
                  child: Text('적용')),
            ],
          )
        ],
      ),
    );
  }

}

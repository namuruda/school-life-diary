import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:school_life_diary/classfile/ZHfriendTile.dart';

int Sum(List li,int a,int b){
  int res = 0;
  for(int i=a;i<b;i++){
    res += li[i] as int;
  }
  return res;
}

enum WidgetType { ZHFriend, ZHString }

abstract class SLcontent{
  SLcontent(this.type);
  WidgetType type;
  bool isChecked = false;

  SLWidget toWidget(bool b);
  Widget toReorderWidget();
  Map<String,dynamic> toMap();
  void onReset();
}

class ZHfriend extends SLcontent{
  ZHfriend(WidgetType wt,{String? s, int? v, int? scena,int? dat}):super(wt){
    if(s!=null)name = s;
    if(v!=null)value = v;
    if(scena!=null)scenario = scena;
    if(dat!=null) {
      date = dat;
    }

    // 윈도우만 가능한 코드. 안드는 아래 dicinit으로 초기화.
    // if(cha_dic['강우빈'] == null){
    //   try{
    //     cha_dic = jsonDecode(File('raw/character_dic.json').readAsStringSync());
    //   }catch(e){
    //     debugPrint('사전오류');
    //   }
    // }

  }

  String name='누군가';
  int value=30;
  int scenario=0;
  int date = 1;
  static Map<String,dynamic> cha_dic = {};

  static void dicinit(BuildContext context)async{
    cha_dic = jsonDecode(await DefaultAssetBundle.of(context).loadString('raw/character_dic.json'));
  }

  //우선도 계산. 대화를 얼마나 자주 해야 시나를 문제없이 진행 가능한지에 관한 값이다. 대화횟수 / 남은날짜
  // 음수 : 날짜가 지났음. 절대 베프 불가
  // 0~1 : 0이면 대화 필요 없이 모든 시나 진행 가능. 1에 가까울수록 자주 대화해야 함.
  // 1초과 : 다음 시나를 진행할 친밀도를 대화로만 채울 수 없음. 다른 방법도 동원.
  double getPriority(){
    double priority = -double.infinity;
    try{
      if(isBF())return -99.0;
      for(int i=scenario;i<cha_dic[name]['scenario_num'];i++){
        // 남은 날짜
        int dd = (cha_dic[name]['scenario_datecap'][i]-date+1);
        // 남은 대화 횟수
        int remainValue = cha_dic[name]['scenario_condi'][i]-value-Sum(cha_dic[name]['scenario_getvalue'],scenario,i);
        int numOfTalking = (remainValue / cha_dic[name]['max_value_ontalking']).ceil();
        if(numOfTalking.isNegative) numOfTalking = 0;

        double temp = 0;
        if(dd<=0) {priority = -1;break;} //날짜가 지남
        else temp = numOfTalking/dd;

        if(priority<temp) {
          priority=temp;
        }
      }
      return priority;
    }catch(e){return -1;}
  }

  // 캐릭터가 맞는지 검사
  bool isCharacter(){
    return cha_dic.containsKey(name);
  }

  // 다음 시나를 진행할 장소 정보를 int로 받는다.
  // 각 0이상의 수는 어떤 장소를 의미하며 상세는 '학활특수조건설명.txt' 참조
  // 만약 9라면 다음 시나장소가 없는 경우를 의미
  int getNextScenaPType(){
    return cha_dic[name]['scena_place_type'][scenario+1] as int;
  }
  String getNextScenaString(){
    if(isBF()) return '';
    //이름 : 장소
    String res = '$name : ${cha_dic[name]['scena_placetext'][scenario+1]}';
    //시나가 접근인지 대화인지
    if(cha_dic[name]['how_scena'][scenario+1]){
      res += '에서 대화';
    }else{
      res += '에 접근';
    }
    //특수조건
    if(cha_dic[name]['special_condi'][scenario+1] != null){
      res += ' (${cha_dic[name]['special_condi'][scenario+1]})';
    }
    return res;
  }

  // 오후, 오전에 대화가능?
  bool isTalkableOnPM(){
    try{
    if(cha_dic[name]['place'][date][1] != 0) return true;
    else return false;
    }catch(e){return false;}
  }
  bool isTalkableOnAM(){
    try{
      if(cha_dic[name]['place'][date][0] != 0) return true;
      else return false;
    }catch(e){return false;}
  }
  // 현재 날짜의 캐릭터 위치를 int로 받는다. 오전보다 오후의 정보를 우선한다.
  // onAM이 true인 경우 오전의 정보를 받는다.
  // 만약 오전오후 모두 실종상태라면 null를 반환한다.
  int? getTalkPType({bool onAM=false}){
    int? place;
    try {
      if (!onAM && isTalkableOnPM()) {
        place = cha_dic[name]['place'][date][1];
        return cha_dic[name]['place_list_type'][place];
      }
      place = cha_dic[name]['place'][date][0];
      if(place==9) return null;
      return cha_dic[name]['place_list_type'][place];
    }catch(e){return null;}
  }
  String getTalkString({bool onAM=false}){
    String res = '$name : '; //이름 적기
    int place = 0;
    // 장소와 시간 적기
    if(!onAM && isTalkableOnPM()){
      place = cha_dic[name]['place'][date][1];
      res += cha_dic[name]['place_list'][place] + '에서 대화 ';
    }else{
      place = cha_dic[name]['place'][date][0];
      res += cha_dic[name]['place_list'][place] + '에서 오전에 대화 ';
    }
    // 우선도 적기
    res += '(${getPriority().toStringAsFixed(2)})';

    return res;
  }

  // 시나 진행 가능한지 조사
  bool isScenable(){
    try {
      //1. 베프 조사
      if(isBF()){
        return false;
      }
      //2. 시나가능 조사
      //이상한 시나값 || 첫만남 진행불가
      if(scenario >= cha_dic[name]['scenario_num'] ||
          scenario.isNegative ||
          ((scenario == 0 && cha_dic[name]['place'][date][0]==0) &&
          (scenario == 0 && cha_dic[name]['place'][date][1]==0))){
        return false;
      }
      // 친밀도 충분한가? && 위치에 있는가?
      if(value >= cha_dic[name]['scenario_condi'][scenario]){
        if(cha_dic[name]['scenario_placecap'][scenario] == 0 ||
            cha_dic[name]['scenario_placecap'][scenario] == cha_dic[name]['place'][date][0] ||
            cha_dic[name]['scenario_placecap'][scenario] == cha_dic[name]['place'][date][1]){
          return true;
        }
      }
    } catch (e) {}
    return false;
  }
  // 현재 베프 상태인지 조사
  bool isBF(){
    try {
      if (scenario == cha_dic[name]['scenario_num']) {
        return true;
      }
      return false;
    }catch(e){
      return false;
    }
  }

  // 현재 시나리오가 임박한 상태인지 조사
  // crit = 마지막 날과 차이를 어디까지 감지할 건지
  bool isnear({int crit=0}){
    try{
      int diff = cha_dic[name]['scenario_datecap'][scenario]-date;
      if(diff <= crit && diff >= 0){
        return true;
      }
      return false;
    }catch(e){
      return false;
    }
  }

  void setDate(int d){
    date = d;
  }

  @override
  Map<String,dynamic> toMap(){
    return {'type':type.index,'name':name,'value':value,'scenario':scenario};
  }

  @override
  SLWidget toWidget(bool chmd) {
    return ZHfriendTile(key: UniqueKey(),zhf: this, dat: date, isch: chmd,);
  }

  @override
  Widget toReorderWidget() {
    return SizedBox(
      key: UniqueKey(),
      height: 60,
      child: Row(
        children: [
          Expanded(flex: 2,child: Text(name)),
          Expanded(flex: 1,child: Text(value.toString())),
          Expanded(flex: 1,child: Text(scenario.toString())),
          const Expanded(flex: 6,child: Icon(Icons.drag_handle),),
        ],
      ),
    );
  }

  @override
  void onReset(){
    value = 30;
    scenario = 0;
  }

}

class ZHstring extends SLcontent{
  ZHstring(WidgetType wt,String str):super(wt){
      s=str;
  }

  String s = '';

  @override
  Map<String, dynamic> toMap() {
    return {'type':type.index,'string':s};
  }

  @override
  SLWidget toWidget(bool chmd) {
    return ZHString(key: UniqueKey(),zhs: this, isCheckmode: chmd,);
  }

  @override
  Widget toReorderWidget() {
    return Container(
      key: UniqueKey(),
      height: 60,
      child: Row(
        children: [
          Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  height: double.infinity,
                  decoration: BoxDecoration(border: Border.all(),borderRadius: BorderRadius.circular(10.0)),
                  child: Align(child: Text(s),alignment: Alignment.centerLeft,),
                ),
              ),
          ),
          const Expanded(flex: 6,child: Icon(Icons.drag_handle),),
        ],
      ),
    );
  }

  @override
  void onReset() {
    //아무 일도 안 한다
  }

}
/* ============================================================================
   출고현황표 셸(logistics_demo2.jsp) 의 화면 스크립트 — 2026-08-02 외부 파일로 분리.

   ★왜 뺐나 (재발 방지를 위해 반드시 읽을 것)
     JSP 는 **정적 텍스트가 전부 _jspService() 한 메서드**로 들어간다. 자바 메서드는
     바이트코드 65,535 바이트가 상한이라, 이 JS(38만 자)가 JSP 안에 있는 동안 한계에 걸려
     "The code of method _jspService(...) is exceeding the 65535 bytes limit" 로
     컴파일이 통째로 실패했다(증상 = 로그인 후 빈 화면).
   ★그러므로 이 파일의 내용을 JSP 로 되돌리지 말 것. JSP 쪽에 JS 를 몇 KB만 더 넣어도 재발한다.

   ★컨텍스트 경로
     JSP 의 EL(pageContext.request.contextPath)은 .js 에서 쓸 수 없으므로,
     JSP 가 먼저 window.KONET_CTX 에 넣어 주고 여기서는 그 값을 쓴다.
     (로컬은 루트'', 운영은 '/konet' 처럼 다를 수 있어 절대 하드코딩하면 안 된다)
   ★이 파일은 JSP 안에 있던 그 자리(문서 순서)에 그대로 로드된다 —
     defer/async 를 붙이면 실행 순서가 바뀌어 앞 블록의 전역을 못 찾는다.
   ========================================================================== */
var KONET_CTX = window.KONET_CTX || '';
/* 상품 사진 «보기»(asset/js/prod-photo-view.js) — 품목별재고현황 품목코드 칸의 작은 그림 · 누르면 크게 (2026-12-24 「품목별재고현황에도 사진 있으면 구현해줘」).
     셸 JSP(logistics_demo2)에는 스크립트 줄을 더 못 넣어(_jspService 65,535) 여기서 불러온다. 조회(stkStatusLoad — JSP 안)할 때 사진 정보도 다시 읽게 그 함수를 감싼다. */
(function(){
  if(!window.ppvThumb){ var sc=document.createElement('script'); sc.src=KONET_CTX+'/asset/js/prod-photo-view.js?v=20261225a'; (document.head||document.documentElement).appendChild(sc); }
  var org=window.stkStatusLoad;
  if(typeof org==='function' && !org._ppv){ var w=function(){ try{ if(window.ppvLoad) window.ppvLoad(); }catch(e){} return org.apply(this, arguments); }; w._ppv=1; window.stkStatusLoad=w; }
})();

/* ★출고장 낱알 → 입고장 번호 (2026-09-01 「직송도 배송조건과 똑같이 입고장별로」)
     낱알 = 물류센터명 + 입고장 [+ ' 직송']  (예: 평택물류센터1 · 평택물류센터1 직송)
     ⇒ 끝의 ' 직송' 을 떼고 남은 <끝 숫자> 가 입고장 번호다.
   왜 필요한가 : 정렬을 <센터 → 직송여부 → 이름> 으로 두면 배송 1~4 가 먼저 다 나오고
     직송 1·2·3 이 그 뒤에 몰린다. 배송과 같은 조건으로 보려면 <센터 → 입고장 → 직송여부>
     여야 「평택물류센터1 · 평택물류센터1 직송 · 평택물류센터2 …」 로 나란히 선다.
   ⚠입고장이 빈 낱알(물류센터명만)은 -1 → 그 센터의 맨 앞. 종전 이름순('평택물류센터'<'평택물류센터1')
     과 같은 자리라 배치가 안 흔들린다.
   ⚠demo1 에도 같은 식이 d2InwhNo 로 있다 — 규칙을 바꾸면 둘 다 고칠 것. */
function ssInwhNo(z){ var m=(''+z).replace(/\s*직송$/,'').match(/(\d+)\s*$/); return m ? +m[1] : -1; }
/* ★낱알 <표시 라벨> (2026-09-02 요청 「평택물류센터1 출고장 → 평택 1 배송 / 평택 1 직송」) — demo1 d2ZoneLab* 와 같은 규칙.
     데이터 키(z)는 그대로 — 정렬·소계·🗑·저장된 출고장 순서가 키를 본다. 바꾸는 것은 글자뿐.
     물류센터 낱알이 아니면(센터명이 '센터'로 끝나지 않으면) null → 호출부가 종전 표기. */
function ssZoneLab(z){
  var c=(''+z).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim();
  if(!c || !/센터$/.test(c)) return null;
  var no=ssInwhNo(z);
  return { ctr:c.replace(/\s*(물류)?센터$/,'').trim()||c, no:(no>=0?no:null), jik:/\s직송$/.test(z) };
}
function ssZoneLabText(z){ var L=ssZoneLab(z); if(!L) return ''+z; return L.ctr+(L.no!==null?(' '+L.no):'')+' '+(L.jik?'직송':'배송'); }
/* ★입고장 소계(isub)용 — 배송/직송을 뗀 이름과 묶음키 (2026-09-02, demo1 d2ZoneBase/d2InwhKey 와 같은 규칙) */
function ssZoneBase(z){ var L=ssZoneLab(z); if(!L) return ''+z; return L.ctr+(L.no!==null?(' '+L.no):''); }
function ssInwhKey(z){ var L=ssZoneLab(z); if(!L) return 'Z:'+z; return (''+z).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim()+'|'+(L.no===null?'-':L.no); }
function ssZoneLabHtml(z, unit){
  var L=ssZoneLab(z);
  if(!L) return (''+z).replace(/\s직송$/,' <span class="jkw">직송</span>')+(unit?(' '+unit):'');
  return L.ctr+(L.no!==null?(' '+L.no):'')+' '+(L.jik?'<span class="jkw">직송</span>':'배송');
}
/* ★센터별 바탕색 (2026-09-02) — demo1 D2_CTRPAL/d2CtrBg 와 같은 팔레트·같은 해시 → 두 대시보드가 같은 센터 = 같은 색. */
/* ⚠배수 97 · 9색 = 실제 센터 7곳이 전부 다른 색이 되도록 고른 값(31·8색은 4곳이 겹쳤다). demo1 D2_CTRPAL 과 반드시 동일. */
var SS_CTRPAL=['#e8f4f0','#eef0fb','#fdf1e6','#e8f1fb','#fbeef2','#f0f6e6','#fbf5e4','#eef3f6','#f3ecf7'];
function ssCtrBg(z){
  var c=(''+z).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); if(!c) return '';
  var h=0; for(var i=0;i<c.length;i++) h=((h*97)+c.charCodeAt(i))>>>0;
  return SS_CTRPAL[h%SS_CTRPAL.length];
}

/* ★출고수량 = 라벨수량(LABEL_QTY) (2026-09-01 사용자 확정 「수량은 라벨수량을 출고수량으로 변경」)
     종전에는 '수량'(현 발주, CUR_QTY) 을 출고수량으로 썼다 — 실측(2026.09.01 파일)에서 라벨수량 230 vs
     수량 231 로 어긋나는 행이 있었고(라벨이 실제 출고 기준), 사용자가 라벨수량을 기준으로 확정했다.
   ⚠DB 는 두 칸(CUR_QTY·LABEL_QTY)을 종전대로 <둘 다> 저장한다 — 바뀐 것은 읽는 쪽(집계·표시)뿐이다.
   ⚠LABEL_QTY 가 없는 옛 행(구양식 업로드 등)만 CUR_QTY 폴백 — 0 은 폴백하지 않는다(0 도 값이다).
   ⚠서버 SQL(매출마감 selectClosing · 매출그래프 · 택배 totQty · 원장 연동 등)도 같은 날 LABEL_QTY 로
     맞췄다 — 한쪽만 고치면 화면과 마감 숫자가 어긋난다. */
/* ★★[2026-11-24 사용자 「라벨수량보다 수량이 크면 수량 쓰는 걸로」] 출고수량 = 라벨수량, 단 수량(curQty)이 더 크면 수량 — 라벨 1장에 여러 개가 실리는 품목(버블티스트로우 등 16품목)이
     실제보다 적게 잡혔다. 라벨수량이 없는 옛 줄은 수량. 서버 SQL(User_SQL.xml 65곳)·대시보드2 d2ShipQty·shipoutHist 와 같은 규칙 — 한쪽만 고치면 화면끼리 어긋난다. */
function ssShipQty(o){ if(!o) return 0; var hasL=(o.labelQty!=null && o.labelQty!==''), l=hasL?(+o.labelQty||0):null, c=(o.curQty!=null && o.curQty!=='')?(+o.curQty||0):null;
  if(l==null) return c==null?0:c;
  /* ★[2026-12-14 「라벨수량 합」 → 재고 차감도 라벨수량으로] 출고일자(비면 납기일자) 2026-12-14 부터는 라벨수량 그대로. 「수량이 더 크면 수량」은 그 앞 날짜만 — 서버 SQL 과 같은 날짜(User_SQL.xml dayCloseFrom 머리 주석). 날짜를 모르는 줄은 종전대로 */
  var d=String(o.shpoutDt||o.dlvDt||'').replace(/[^0-9]/g,'').slice(0,8);
  if(d.length===8 && d>='20261214') return l;
  if(c!=null && Math.abs(c)>Math.abs(l)) return c; return l; }
/* ★★[2026-11-24 원복 — 사용자 「매출내역 정산실적 매출마감도 원래대로 원복해줘(오류수정은 유지하고)」] 같은 날 매출내역의 «출고» 쪽을 발주수량으로 따로 세고 「정산 n」 배지를 달았다가 되돌렸다.
     매출내역의 출고수량은 종전대로 이 ssOutQty 하나 — 정산서가 온 날은 정산수량, 안 온 날은 발주현황표 수량. 발주 ↔ 정산 대사는 「정산서 누락 조회」가 맡는다. 다시 꺼내지 말 것. */
function ssOutQty(o){
  /* ★정산서 반영 (2026-09-03 규칙): 납기일자에 정산서가 있으면(settleYn=Y) 발주수량 대신 정산수량(settleQty) — 대시보드2 d2MapRow 와 같은 규칙 */
  if(o && (''+(o.settleYn||''))==='Y') return Math.round((+o.settleQty||0)*10)/10;
  return ssShipQty(o);   /* 라벨수량 · 수량이 더 크면 수량 (2026-11-24) */
}

  /* ===================================================================
     출고현황표 — 발주현황표(엑셀) 업로드 → 출고량/재고량 자동작성
     · 원천: 발주현황표 노란칸 [품목명 · 사업장명 · 존(출고장) · 수량]
     · 출고장 = 입고장 기준 존 그룹 (1→A존 / 2→C존 / 3→D존 / 4→F존)
     · 업로드 없이도 시연되도록 실제 2026.06.19 발주 127행을 내장
     =================================================================== */
  var SHIP_DATA = [{"code":"1000800551","item":"(PAZAC)박스대,제이투팩,11.2KG(400EA/BOX)","biz":"new파작(종로점) [A0403307]","bizCode":"A0403307","inb":"3","zone":"D7","qty":2},{"code":"1000800551","item":"(PAZAC)박스대,제이투팩,11.2KG(400EA/BOX)","biz":"new파작(여의도점) [A0405159]","bizCode":"A0405159","inb":"3","zone":"D8","qty":1},{"code":"1000800552","item":"(PAZAC)박스소,제이투팩,8.4KG(400EA/BOX)","biz":"new파작(종로점) [A0403307]","bizCode":"A0403307","inb":"3","zone":"D7","qty":1},{"code":"1000797636","item":"(PAZAC)홀더,대승씨엔씨,7.35KG(1,000EA/BOX)","biz":"new파작(여의도점) [A0405159]","bizCode":"A0405159","inb":"3","zone":"D8","qty":1},{"code":"1000781893","item":"(뜨돈)195파이용기뚜껑,검정,구형,PP,300EA/BOX","biz":"뜨돈 수원 영통점 [A0361355]","bizCode":"A0361355","inb":"1","zone":"A3","qty":1},{"code":"1000781893","item":"(뜨돈)195파이용기뚜껑,검정,구형,PP,300EA/BOX","biz":"뜨돈 동탄 성공 본점 [A0361331]","bizCode":"A0361331","inb":"2","zone":"C2","qty":1},{"code":"1000781894","item":"(뜨돈)195파이용기몸체,소,검정,구형,PP,300EA/BOX","biz":"뜨돈 수원 영통점 [A0361355]","bizCode":"A0361355","inb":"1","zone":"A3","qty":1},{"code":"1000781894","item":"(뜨돈)195파이용기몸체,소,검정,구형,PP,300EA/BOX","biz":"뜨돈 동탄 성공 본점 [A0361331]","bizCode":"A0361331","inb":"2","zone":"C2","qty":1},{"code":"1000782041","item":"(뜨돈)5칸돈가스도시락세트,검정,240*180*35MM,몸체PP,뚜껑PE","biz":"뜨돈 시흥 배곧점 [A0361335]","bizCode":"A0361335","inb":"3","zone":"D7","qty":1},{"code":"1000779754","item":"(뜨돈)각대봉투,소,120*60*220MM,무지크라프트,1000EA/BO","biz":"뜨돈 시흥 배곧점 [A0361335]","bizCode":"A0361335","inb":"3","zone":"D7","qty":1},{"code":"1000779736","item":"(뜨돈)소스용기뚜껑,95파이,PP,1000EA/BOX","biz":"뜨돈 동탄 카림애비뉴점 [A0361421]","bizCode":"A0361421","inb":"2","zone":"C2","qty":1},{"code":"1000736180","item":"(런던&레이&하이)74Ø3.25온스,크림치즈용,소,용기,740*500*3","biz":"성수CC [A0370886]","bizCode":"A0370886","inb":"3","zone":"D2","qty":3},{"code":"1000736181","item":"(런던&레이&하이)F74Ø크림치즈용,소,무타공뚜껑,F74Ø(무타공)뚜껑,","biz":"성수CC [A0370886]","bizCode":"A0370886","inb":"3","zone":"D2","qty":2},{"code":"1000730573","item":"(런던&레이&하이)노루지코팅깔개,소,130*100MM,10000EA/BO","biz":"런베잠실_홀1층 [A0307398]","bizCode":"A0307398","inb":"2","zone":"C5","qty":1},{"code":"1000736204","item":"(런던&레이&하이)보냉팩,소,180*240MM+50MM,600EA/BOX","biz":"런베잠실_홀2층 [A0307878]","bizCode":"A0307878","inb":"2","zone":"C5","qty":1},{"code":"1000736204","item":"(런던&레이&하이)보냉팩,소,180*240MM+50MM,600EA/BOX","biz":"런베도산 [A0276902]","bizCode":"A0276902","inb":"4","zone":"F2","qty":1},{"code":"1000736213","item":"(런던&레이&하이)보냉팩,중,240*350MM+40MM,400EA/BOX","biz":"런베잠실_홀2층 [A0307878]","bizCode":"A0307878","inb":"2","zone":"C5","qty":1},{"code":"1000730576","item":"(런던&레이&하이)줄무늬크라프트유산지,350*250MM,3000EA/BO","biz":"런베잠실_홀2층 [A0307878]","bizCode":"A0307878","inb":"2","zone":"C5","qty":1},{"code":"1000730576","item":"(런던&레이&하이)줄무늬크라프트유산지,350*250MM,3000EA/BO","biz":"런베여의도_창고-B6층 [A0347927]","bizCode":"A0347927","inb":"2","zone":"C7","qty":1},{"code":"1000730576","item":"(런던&레이&하이)줄무늬크라프트유산지,350*250MM,3000EA/BO","biz":"레이안국 [A0329858]","bizCode":"A0329858","inb":"4","zone":"F1","qty":1},{"code":"1000730576","item":"(런던&레이&하이)줄무늬크라프트유산지,350*250MM,3000EA/BO","biz":"런베수원_홀 [A0331220]","bizCode":"A0331220","inb":"4","zone":"F7","qty":1},{"code":"1000731259","item":"(런던베이글)샌드위치펄프용기,일체형,182*130*50MM,600ML,5","biz":"런베잠실_홀1층 [A0307398]","bizCode":"A0307398","inb":"2","zone":"C5","qty":1},{"code":"1000731259","item":"(런던베이글)샌드위치펄프용기,일체형,182*130*50MM,600ML,5","biz":"런베잠실_홀2층 [A0307878]","bizCode":"A0307878","inb":"2","zone":"C5","qty":2},{"code":"1000731259","item":"(런던베이글)샌드위치펄프용기,일체형,182*130*50MM,600ML,5","biz":"런베여의도_창고-B6층 [A0347927]","bizCode":"A0347927","inb":"2","zone":"C7","qty":3},{"code":"1000731259","item":"(런던베이글)샌드위치펄프용기,일체형,182*130*50MM,600ML,5","biz":"런베도산 [A0276902]","bizCode":"A0276902","inb":"4","zone":"F2","qty":1},{"code":"1000731259","item":"(런던베이글)샌드위치펄프용기,일체형,182*130*50MM,600ML,5","biz":"런베수원_홀 [A0331220]","bizCode":"A0331220","inb":"4","zone":"F7","qty":3},{"code":"1000792544","item":"(런던베이글)아돌이종이컵,16온스,2도인쇄,1000EA/BOX","biz":"런베여의도_창고-B6층 [A0347927]","bizCode":"A0347927","inb":"2","zone":"C7","qty":1},{"code":"1000730686","item":"(런던베이글)칵테일냅킨,W230mm,L230mm,1도인쇄,10000EA/","biz":"런베여의도_창고-B6층 [A0347927]","bizCode":"A0347927","inb":"2","zone":"C7","qty":1},{"code":"1000792545","item":"(런던베이글)필로소피종이컵,16온스,1도인쇄,1000EA/BOX","biz":"런베잠실_홀2층 [A0307878]","bizCode":"A0307878","inb":"2","zone":"C5","qty":1},{"code":"1000718241","item":"(레이어드)친환경종이컵,16OZ,무지,1000EA/BOX","biz":"런베잠실_홀2층 [A0307878]","bizCode":"A0307878","inb":"2","zone":"C5","qty":1},{"code":"1000719149","item":"(레이어드)하이웨스트&베이글박스,소,130*100*115MM,200EA/","biz":"하웨판교 [A0326700]","bizCode":"A0326700","inb":"4","zone":"F5","qty":1},{"code":"1000715525","item":"(명동피자)물티슈,1도인쇄,1000EA/BOX,D-2","biz":"명동피자(명동본점-창고) [A0316597]","bizCode":"A0316597","inb":"3","zone":"D3","qty":2},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(세종아름점)25년 [A0376445]","bizCode":"A0376445","inb":"1","zone":"A8","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(신관점) [A0359235]","bizCode":"A0359235","inb":"1","zone":"A9","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(오산시청점) [A0343969]","bizCode":"A0343969","inb":"2","zone":"C1","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(봉천) [A0273035]","bizCode":"A0273035","inb":"3","zone":"D1","qty":2},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈 덮밥이 마포점(26) [A0400921]","bizCode":"A0400921","inb":"3","zone":"D1","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(분당수내)25 [A0370059]","bizCode":"A0370059","inb":"","zone":"","qty":0},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(세종보람점)26 [A0401387]","bizCode":"A0401387","inb":"3","zone":"D6","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(세종조치원25년) [A0367700]","bizCode":"A0367700","inb":"3","zone":"D6","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"파스타입니다(왕십리점) [A0278710]","bizCode":"A0278710","inb":"3","zone":"D7","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"배고픈덮밥이(길동점) [A0294143]","bizCode":"A0294143","inb":"4","zone":"F2","qty":1},{"code":"1000736040","item":"(배고픈덮밥이)덮밥용기,뚜껑,160Ǿ,PP,300EA/BOX","biz":"파스타입니다(수유점) [A0383456]","bizCode":"A0383456","inb":"4","zone":"F8","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"배고픈덮밥이(세종아름점)25년 [A0376445]","bizCode":"A0376445","inb":"1","zone":"A8","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"배고픈덮밥이(신관점) [A0359235]","bizCode":"A0359235","inb":"1","zone":"A9","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"배고픈덮밥이(오산시청점) [A0343969]","bizCode":"A0343969","inb":"2","zone":"C1","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"배고픈덮밥이(봉천) [A0273035]","bizCode":"A0273035","inb":"3","zone":"D1","qty":2},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"배고픈 덮밥이 마포점(26) [A0400921]","bizCode":"A0400921","inb":"3","zone":"D1","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"배고픈덮밥이(세종조치원25년) [A0367700]","bizCode":"A0367700","inb":"3","zone":"D6","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"파스타입니다(왕십리점) [A0278710]","bizCode":"A0278710","inb":"3","zone":"D7","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"배고픈덮밥이(길동점) [A0294143]","bizCode":"A0294143","inb":"4","zone":"F2","qty":1},{"code":"1000736038","item":"(배고픈덮밥이)덮밥용기,몸체,1290CC,160*88MM,300EA/BO","biz":"파스타입니다(수유점) [A0383456]","bizCode":"A0383456","inb":"4","zone":"F8","qty":1},{"code":"1000791735","item":"(스프링롤명가)WL-F800SET(흰색),198*116*53MM,150S","biz":"스프링롤 명가_수원영통점 [A0368222]","bizCode":"A0368222","inb":"1","zone":"A7","qty":1},{"code":"1000791735","item":"(스프링롤명가)WL-F800SET(흰색),198*116*53MM,150S","biz":"스프링롤 명가_답십리 [A0381705]","bizCode":"A0381705","inb":"3","zone":"D7","qty":2},{"code":"1000795136","item":"(아벡쉐리)컵홀더,12/16/20,SC합지인쇄,코네트,9.62KG(100","biz":"아벡쉐리 한남점(홀) [A0383277]","bizCode":"A0383277","inb":"4","zone":"F7","qty":2},{"code":"1000793901","item":"(아임도넛)각대봉투,피앤텍,8KG(1000EA/BOX)","biz":"아임도넛(홍대점) [A0400202]","bizCode":"A0400202","inb":"2","zone":"C4","qty":1},{"code":"1000793900","item":"(아임도넛)슬리브인박스,선피앤피,8KG(200EA/BOX)","biz":"아임도넛(홍대점) [A0400202]","bizCode":"A0400202","inb":"2","zone":"C4","qty":2},{"code":"1000793900","item":"(아임도넛)슬리브인박스,선피앤피,8KG(200EA/BOX)","biz":"아임도넛(성수점) [A0379537]","bizCode":"A0379537","inb":"2","zone":"C5","qty":3},{"code":"1000793899","item":"(아임도넛)슬리브터널형,선피앤피,8KG(200EA/BOX)","biz":"아임도넛(홍대점) [A0400202]","bizCode":"A0400202","inb":"2","zone":"C4","qty":2},{"code":"1000793899","item":"(아임도넛)슬리브터널형,선피앤피,8KG(200EA/BOX)","biz":"아임도넛(성수점) [A0379537]","bizCode":"A0379537","inb":"2","zone":"C5","qty":2},{"code":"1000802403","item":"(아임도넛)에스파콜라보박스,선피앤피,8KG(200EA/BOX)","biz":"아임도넛(홍대점) [A0400202]","bizCode":"A0400202","inb":"2","zone":"C4","qty":2},{"code":"1000802403","item":"(아임도넛)에스파콜라보박스,선피앤피,8KG(200EA/BOX)","biz":"아임도넛(성수점) [A0379537]","bizCode":"A0379537","inb":"2","zone":"C5","qty":2},{"code":"1000802405","item":"(아임도넛)옐로우비닐,그린팩코리아,11.8KG(500EA/BOX)","biz":"아임도넛(홍대점) [A0400202]","bizCode":"A0400202","inb":"2","zone":"C4","qty":2},{"code":"1000802405","item":"(아임도넛)옐로우비닐,그린팩코리아,11.8KG(500EA/BOX)","biz":"아임도넛(성수점) [A0379537]","bizCode":"A0379537","inb":"2","zone":"C5","qty":2},{"code":"1000804387","item":"(아임도넛)원형간지,325MM,대영전산,10KG(3000EA/BOX)","biz":"아임도넛(홍대점) [A0400202]","bizCode":"A0400202","inb":"2","zone":"C4","qty":2},{"code":"1000768163","item":"(오베이글)각대봉투,대,흰색,180*110*430MM,2도,1000EA/","biz":"오베이글(카페) [A0339710]","bizCode":"A0339710","inb":"2","zone":"C4","qty":1},{"code":"1000758525","item":"(주니아)랩지,크라프트,330*330MM,코팅,1도,1000EA/BOX","biz":"주니아_약수점 [A0372844]","bizCode":"A0372844","inb":"2","zone":"C5","qty":1},{"code":"1000755871","item":"(주니아)아이스컵,뚜껑,돔리드,DIA92MM,1000EA/BOX","biz":"주니아_판교IT센터점 [A0358217]","bizCode":"A0358217","inb":"2","zone":"C5","qty":1},{"code":"1000755863","item":"(주니아)파니니용기,크라프트,도시락2호,600EA/BOX","biz":"주니아_판교IT센터점 [A0358217]","bizCode":"A0358217","inb":"2","zone":"C5","qty":1},{"code":"1000757230","item":"(주니아)포켓(반)봉투,200*240MM,무지,코팅,1000EA/BOX","biz":"주니아_길음역점 [A0343453]","bizCode":"A0343453","inb":"3","zone":"D2","qty":1},{"code":"1000767819","item":"(파스타예요)사각죽용기뚜껑,130*180MM,PP,500EA/BOX","biz":"파스타예요(중랑상봉점) [A0356265]","bizCode":"A0356265","inb":"1","zone":"A9","qty":1},{"code":"1000767819","item":"(파스타예요)사각죽용기뚜껑,130*180MM,PP,500EA/BOX","biz":"파스타예요(송파점_신) [A0381595]","bizCode":"A0381595","inb":"2","zone":"C5","qty":1},{"code":"1000767819","item":"(파스타예요)사각죽용기뚜껑,130*180MM,PP,500EA/BOX","biz":"파스타예요(서울역점) [A0346656]","bizCode":"A0346656","inb":"3","zone":"D3","qty":1},{"code":"1000767819","item":"(파스타예요)사각죽용기뚜껑,130*180MM,PP,500EA/BOX","biz":"파스타예요(분당점) [A0357188]","bizCode":"A0357188","inb":"3","zone":"D5","qty":1},{"code":"1000767819","item":"(파스타예요)사각죽용기뚜껑,130*180MM,PP,500EA/BOX","biz":"파스타예요(성남점_新) [A0383113]","bizCode":"A0383113","inb":"4","zone":"F4","qty":1},{"code":"1000767816","item":"(포엠)사각죽용기몸체,대,180*130*H65MM,1000ML,PP,50","biz":"파스타예요(분당점) [A0357188]","bizCode":"A0357188","inb":"3","zone":"D5","qty":1},{"code":"1000767817","item":"(포엠)사각죽용기몸체,중,180*130*H55MM,850ML,PP,500","biz":"파스타예요(중랑상봉점) [A0356265]","bizCode":"A0356265","inb":"1","zone":"A9","qty":1},{"code":"1000767817","item":"(포엠)사각죽용기몸체,중,180*130*H55MM,850ML,PP,500","biz":"파스타예요(서울역점) [A0346656]","bizCode":"A0346656","inb":"3","zone":"D3","qty":1},{"code":"1000767817","item":"(포엠)사각죽용기몸체,중,180*130*H55MM,850ML,PP,500","biz":"파스타예요(강서본점) [A0383157]","bizCode":"A0383157","inb":"4","zone":"F4","qty":1},{"code":"1000767817","item":"(포엠)사각죽용기몸체,중,180*130*H55MM,850ML,PP,500","biz":"파스타예요(성남점_新) [A0383113]","bizCode":"A0383113","inb":"4","zone":"F4","qty":1},{"code":"1000771713","item":"(포케올데이)랩샌드위치노루지,30*30CM,1도인쇄,코팅40G,1000E","biz":"POKE 분당야탑점 [A0354014]","bizCode":"A0354014","inb":"3","zone":"D5","qty":1},{"code":"1000767985","item":"(포케올데이)스프용기뚜껑,330CC,100파이*15MM,두겹,무지,500","biz":"POKE 안암점 [A0349142]","bizCode":"A0349142","inb":"4","zone":"F7","qty":1},{"code":"1000758813","item":"(프로티너)냅킨,흰색,115*115MM,크라프트,삼양앤컴퍼니,10000E","biz":"잠실방이점_프로티너 [A0406254]","bizCode":"A0406254","inb":"3","zone":"D8","qty":1},{"code":"1000758814","item":"(프로티너)물티슈,무지,100*70MM(포장지),200*130MM(속지)","biz":"잠실방이점_프로티너 [A0406254]","bizCode":"A0406254","inb":"3","zone":"D8","qty":1},{"code":"1000759547","item":"(프로티너)소스컵뚜껑,1OZ,45파이,무타공,평리드,DIA45MM,PET","biz":"홍대입구역점_프로티너 [A0395443]","bizCode":"A0395443","inb":"4","zone":"F7","qty":1},{"code":"1000759544","item":"(프로티너)소스컵뚜껑,2OZ,62파이,무타공,평리드,DIA62MM,PET","biz":"홍대입구역점_프로티너 [A0395443]","bizCode":"A0395443","inb":"4","zone":"F7","qty":1},{"code":"1000759541","item":"(프로티너)소스컵몸체,2OZ,62파이,DIA62MM,PET,2000EA/","biz":"홍대입구역점_프로티너 [A0395443]","bizCode":"A0395443","inb":"4","zone":"F7","qty":1},{"code":"1000759549","item":"(프로티너)펄프용기뚜껑,PET,500EA/BOX","biz":"판교역점_프로티너 [A0401308]","bizCode":"A0401308","inb":"3","zone":"D8","qty":1},{"code":"1000759548","item":"(프로티너)펄프용기몸체,1칸,210X130X70MM,1000ML,500E","biz":"판교역점_프로티너 [A0401308]","bizCode":"A0401308","inb":"3","zone":"D8","qty":1},{"code":"1000794792","item":"(허그런치)1350CC컵지용기,300EA/BOX,180*155*73MM","biz":"허그런치(시흥) [A0280723]","bizCode":"A0280723","inb":"2","zone":"C3","qty":3},{"code":"1000794793","item":"(허그런치)180ǾPET뚜껑,300EA/BOX","biz":"허그런치(시흥) [A0280723]","bizCode":"A0280723","inb":"2","zone":"C3","qty":3},{"code":"1000773313","item":"(허그런치)대나무젓가락,현대산업,개별포장,인쇄,2000EA/BOX","biz":"허그런치(시흥) [A0280723]","bizCode":"A0280723","inb":"2","zone":"C3","qty":7},{"code":"1000773313","item":"(허그런치)대나무젓가락,현대산업,개별포장,인쇄,2000EA/BOX","biz":"허그런치(성남) [A0338096]","bizCode":"A0338096","inb":"3","zone":"D5","qty":2},{"code":"1000774531","item":"(허그런치)일회용숟가락,개별포장,백색,L175MM,1500EA/BOX","biz":"허그런치(시흥) [A0280723]","bizCode":"A0280723","inb":"2","zone":"C3","qty":8},{"code":"1000773357","item":"(호호솥밥)먹는법스티커,100MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(서울 강서점) [A0396385]","bizCode":"A0396385","inb":"3","zone":"D6","qty":1},{"code":"1000773357","item":"(호호솥밥)먹는법스티커,100MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(서울역삼점) [A0345675]","bizCode":"A0345675","inb":"3","zone":"D7","qty":1},{"code":"1000773357","item":"(호호솥밥)먹는법스티커,100MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(수원 영통점) [A0376534]","bizCode":"A0376534","inb":"3","zone":"D8","qty":1},{"code":"1000773357","item":"(호호솥밥)먹는법스티커,100MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(화성 동탄점) [A0403097]","bizCode":"A0403097","inb":"3","zone":"D8","qty":1},{"code":"1000773357","item":"(호호솥밥)먹는법스티커,100MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(평택 비전점) [A0402426]","bizCode":"A0402426","inb":"4","zone":"F2","qty":1},{"code":"1000773357","item":"(호호솥밥)먹는법스티커,100MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(서울 서대문점) [A0401568]","bizCode":"A0401568","inb":"4","zone":"F7","qty":1},{"code":"1000783957","item":"(호호솥밥)비닐쇼핑백,중,그린팩,37(M16*2)*50MM,2도,500E","biz":"호호솥밥(안양 만안점) [A0403098]","bizCode":"A0403098","inb":"3","zone":"D8","qty":1},{"code":"1000783957","item":"(호호솥밥)비닐쇼핑백,중,그린팩,37(M16*2)*50MM,2도,500E","biz":"호호솥밥(평택 비전점) [A0402426]","bizCode":"A0402426","inb":"4","zone":"F2","qty":1},{"code":"1000771764","item":"(호호솥밥)솥밥용기/뚜껑/PET,160파이,300EA/BOX","biz":"호호솥밥(분당 판교점) [A0366132]","bizCode":"A0366132","inb":"2","zone":"C5","qty":1},{"code":"1000771764","item":"(호호솥밥)솥밥용기/뚜껑/PET,160파이,300EA/BOX","biz":"호호솥밥(경기 안산점) [A0403069]","bizCode":"A0403069","inb":"3","zone":"D7","qty":1},{"code":"1000771764","item":"(호호솥밥)솥밥용기/뚜껑/PET,160파이,300EA/BOX","biz":"호호솥밥(서울역삼점) [A0345675]","bizCode":"A0345675","inb":"3","zone":"D7","qty":2},{"code":"1000771764","item":"(호호솥밥)솥밥용기/뚜껑/PET,160파이,300EA/BOX","biz":"호호솥밥(서울 송파점) [A0398066]","bizCode":"A0398066","inb":"3","zone":"D8","qty":1},{"code":"1000771764","item":"(호호솥밥)솥밥용기/뚜껑/PET,160파이,300EA/BOX","biz":"호호솥밥(화성 동탄점) [A0403097]","bizCode":"A0403097","inb":"3","zone":"D8","qty":1},{"code":"1000771764","item":"(호호솥밥)솥밥용기/뚜껑/PET,160파이,300EA/BOX","biz":"호호솥밥(평택 비전점) [A0402426]","bizCode":"A0402426","inb":"4","zone":"F2","qty":1},{"code":"1000771760","item":"(호호솥밥)솥밥용기/용기/크라프트,160파이/900ML,300EA/BOX","biz":"호호솥밥(분당 판교점) [A0366132]","bizCode":"A0366132","inb":"2","zone":"C5","qty":1},{"code":"1000771760","item":"(호호솥밥)솥밥용기/용기/크라프트,160파이/900ML,300EA/BOX","biz":"호호솥밥(경기 안산점) [A0403069]","bizCode":"A0403069","inb":"3","zone":"D7","qty":1},{"code":"1000771760","item":"(호호솥밥)솥밥용기/용기/크라프트,160파이/900ML,300EA/BOX","biz":"호호솥밥(서울역삼점) [A0345675]","bizCode":"A0345675","inb":"3","zone":"D7","qty":2},{"code":"1000771760","item":"(호호솥밥)솥밥용기/용기/크라프트,160파이/900ML,300EA/BOX","biz":"호호솥밥(서울 송파점) [A0398066]","bizCode":"A0398066","inb":"3","zone":"D8","qty":1},{"code":"1000771760","item":"(호호솥밥)솥밥용기/용기/크라프트,160파이/900ML,300EA/BOX","biz":"호호솥밥(화성 동탄점) [A0403097]","bizCode":"A0403097","inb":"3","zone":"D8","qty":1},{"code":"1000771760","item":"(호호솥밥)솥밥용기/용기/크라프트,160파이/900ML,300EA/BOX","biz":"호호솥밥(평택 비전점) [A0402426]","bizCode":"A0402426","inb":"4","zone":"F2","qty":1},{"code":"1000771765","item":"(호호솥밥)원형스티커,80MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(서울 강서점) [A0396385]","bizCode":"A0396385","inb":"3","zone":"D6","qty":1},{"code":"1000771765","item":"(호호솥밥)원형스티커,80MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(평택 비전점) [A0402426]","bizCode":"A0402426","inb":"4","zone":"F2","qty":1},{"code":"1000771765","item":"(호호솥밥)원형스티커,80MM/아트/코팅,1000EA/BOX","biz":"호호솥밥(서울 서대문점) [A0401568]","bizCode":"A0401568","inb":"4","zone":"F7","qty":1},{"code":"1000775934","item":"(화계전통)타원찜용기,소,뚜껑,100EA/BOX","biz":"화계전통_서울시립대점 [A0359892]","bizCode":"A0359892","inb":"2","zone":"C3","qty":1},{"code":"1000775933","item":"(화계전통)타원찜용기,소,몸체,100EA/BOX","biz":"화계전통_서울시립대점 [A0359892]","bizCode":"A0359892","inb":"2","zone":"C3","qty":1},{"code":"1000743500","item":"냉면용기뚜껑,중,DIA200MM,PP,200EA/BOX","biz":"헬키푸키 석촌점 [A0302818]","bizCode":"A0302818","inb":"2","zone":"C3","qty":1},{"code":"1000743500","item":"냉면용기뚜껑,중,DIA200MM,PP,200EA/BOX","biz":"혜준당_보문점 [A0404129]","bizCode":"A0404129","inb":"3","zone":"D8","qty":1},{"code":"1000743499","item":"냉면용기몸체,중,DIA200MM*H70MM,PP,200EA/BOX","biz":"헬키푸키 석촌점 [A0302818]","bizCode":"A0302818","inb":"2","zone":"C3","qty":1},{"code":"1000743499","item":"냉면용기몸체,중,DIA200MM*H70MM,PP,200EA/BOX","biz":"혜준당_보문점 [A0404129]","bizCode":"A0404129","inb":"3","zone":"D8","qty":1},{"code":"1000765857","item":"수저세트,무지,검정,숟가락(L170MM,PP),젓가락(L180MM,대나무","biz":"뜨돈 시흥 배곧점 [A0361335]","bizCode":"A0361335","inb":"3","zone":"D7","qty":1},{"code":"1000765857","item":"수저세트,무지,검정,숟가락(L170MM,PP),젓가락(L180MM,대나무","biz":"호호솥밥(평택 비전점) [A0402426]","bizCode":"A0402426","inb":"4","zone":"F2","qty":1},{"code":"1000455371","item":"종이컵,10OZ,로앤그린,친환경,DIA85*H95MM,1000EA/BOX","biz":"블루엘리펀트 성수 [A0388469]","bizCode":"A0388469","inb":"1","zone":"A9","qty":1},{"code":"1000756544","item":"종이컵,92파이,20OZ,대크린상,DIA92MM,1000EA/BOX","biz":"블루엘리펀트 성수 [A0388469]","bizCode":"A0388469","inb":"1","zone":"A9","qty":1}];

  function ssBrand(item){ var m=/^\(([^)]+)\)/.exec(item||''); return m?m[1]:'기타·공통'; }
  // 행 분류(묶음): 사업장코드가 TBL_BIZI_MST(ssBiziMap)에 있으면 그 사업장명으로, 없으면 품목명 () 접두어로
  function ssRowBrand(r){
    var bc=(''+((r&&r.bizCode)||'')).trim();
    var m=window.ssBiziMap||{};
    if(bc && m[bc]) return m[bc];
    return ssBrand(r&&r.item);
  }
  // TBL_BIZI_MST 조회 → ssBiziMap{사업장코드:사업장명}. 분류 직전 항상 최신화(수정 즉시 반영)
  function ssLoadBiziMst(cb){
    fetch(KONET_CTX+'/shipout/selectBiziMst.do', { method:'POST', credentials:'same-origin' })
    .then(function(res){ return res.text(); })
    .then(function(txt){
      try{ var j=JSON.parse(txt); var m={}; (j.data||[]).forEach(function(o){ var c=(''+(o.bizCd||'')).trim(); if(c) m[c]=(''+(o.bizNm||'')).trim(); }); window.ssBiziMap=m; }
      catch(e){ if(!window.ssBiziMap) window.ssBiziMap={}; }
      if(cb) cb();
    })
    .catch(function(){ if(!window.ssBiziMap) window.ssBiziMap={}; if(cb) cb(); });
  }
  // 품목명에서 앞쪽 (사업장/브랜드) 접두 제거 — 상단 그룹헤더와 중복 방지
  function ssShortName(item){ return (''+(item||'')).trim(); }   // 품목명 () 접두 포함해서 그대로 표시
  function ssHash(s){ var h=5381,i; for(i=0;i<s.length;i++) h=((h<<5)+h+s.charCodeAt(i))>>>0; return h; }
  function ssNum(n){ return (Math.round(n||0)).toLocaleString(); }
  function ssSet(id,html){ var e=document.getElementById(id); if(e) e.innerHTML=html; }

  // 발주현황표 → 집계 (출고장=행, 품목=열 / 품목코드 매칭 / 선택일=당일 필터)
  function ssAggregate(){
    var from=(document.getElementById('ssDateFrom')||{}).value||'';
    var to=(document.getElementById('ssDateTo')||{}).value||'';
    var zoneTot={}, zoneInb={}, items={}, bizSet={}, matrix={}, zoneSet={}, unassigned=0, totQty=0, unassignedList=[], unMatrix={}, unCnt={}, unNames=[], unTot=0;
    var brandCodes={}, brandBiz={};   // 브랜드(열 묶음) → 사업장코드/사업장명 집합
    SHIP_DATA.forEach(function(r){
      var d=r.date||SS_TODAY;
      if(from && d<from) return;          // ★ 시작일자 이전 제외
      if(to && d>to) return;              // ★ 종료일자 이후 제외
      var q = +r.qty||0;
      if(r.biz) bizSet[r.biz]=1;
      // 브랜드별 사업장코드/사업장명 수집(존 지정·미지정 모두 포함)
      var _br0=ssRowBrand(r), _bc0=(''+(r.bizCode||'')).trim();
      if(_bc0){ (brandCodes[_br0]=brandCodes[_br0]||{})[_bc0]=1; }
      if(r.biz){ (brandBiz[_br0]=brandBiz[_br0]||{})[r.biz]=1; }
      if(!r.zone){                         // 존 미지정 → 미배정 집계
        var sn=ssShortName(r.item);
        unassigned++; unassignedList.push((r.biz||'')+' · '+sn);
        var uk=(''+(r.code||'')).trim() ? (''+(r.code||'')).trim() : ('NM:'+r.item);
        unMatrix[uk]=(unMatrix[uk]||0)+q; unCnt[uk]=(unCnt[uk]||0)+1; unTot+=q;
        if(unNames.indexOf(sn)<0) unNames.push(sn);
        return;
      }
      totQty += q;
      var code=(''+(r.code||'')).trim();
      var key = code ? code : ('NM:'+r.item);   // ★ 품목코드로 매칭
      var br=ssRowBrand(r);
      if(!items[key]) items[key]={code:code, name:r.item, brand:br, qty:0};
      items[key].qty+=q;
      zoneSet[r.zone]=1; zoneTot[r.zone]=(zoneTot[r.zone]||0)+q; zoneInb[r.zone]=(r.inb||'');
      matrix[r.zone]=matrix[r.zone]||{};
      matrix[r.zone][key]=(matrix[r.zone][key]||0)+q;
    });
    // 직접 추가한 품목을 빈 열로 포함(데이터 없어도 열 표시)
    (ssExtraItems||[]).forEach(function(e){ if(!items[e.key]) items[e.key]={code:e.code||'', name:e.name, brand:ssBrand(e.name), qty:0}; });
    // 직접 추가한 존을 빈 행으로 포함
    (ssExtraZones||[]).forEach(function(z){ z=(''+z).trim().toUpperCase(); if(!z) return; zoneSet[z]=1; if(!(z in zoneTot)) zoneTot[z]=0; if(!zoneInb[z]) zoneInb[z]=({A:'1',C:'2',D:'3',F:'4'})[z.charAt(0)]||''; });
    return {items:items,matrix:matrix,zoneTot:zoneTot,zoneInb:zoneInb,zoneSet:zoneSet,bizSet:bizSet,brandCodes:brandCodes,brandBiz:brandBiz,unassigned:unassigned,unassignedList:unassignedList,unMatrix:unMatrix,unCnt:unCnt,unNames:unNames,unTot:unTot,totQty:totQty};
  }

  var SS_MONTHS=['5월','4월','3월','2월','1월'];  // 데모용 과거 월

  // 화면 표시용 물류센터 그룹/순서 (데시보드2와 동일 — 특정 코드는 오산센터로 묶고 지정순서로). DB 저장 무관
  var SS_DCGROUP=window.konetDc.GROUP;      // ★단일 원천 asset/js/dc-map.js(TBL_DC_MST) — 2026-09-16 통합. 같은 객체 참조라 서버 표가 오면 따라온다
  var SS_ZONEORDER=window.konetDc.ORDER;
  function ssRender(){
    var tbl=document.getElementById('ssWideTbl'); if(!tbl) return;
    var ag=ssAggregate();
    var _cb=document.getElementById('ssSumFront'); ssSumFront=!!(_cb&&_cb.checked);
    // 합계 셀을 맨앞/끝 위치에 맞춰 배치
    function wrapSum(stickHtml, dataCells, sumCell){ return stickHtml + (ssSumFront?sumCell:'') + dataCells + (ssSumFront?'':sumCell); }
    // 칸 직접수정 → 해당 (일자·존·품목) 데이터 재작성 → 합계 자동 재계산
    window.ssEditKey=function(e,td){ if(e.key==='Enter'){ e.preventDefault(); td.blur(); } };
    window.ssEditCell=function(td){
      var z=td.getAttribute('data-z'), k=td.getAttribute('data-k');
      var v=parseFloat((td.textContent||'').replace(/[^0-9.\-]/g,''))||0; if(v<0) v=0;
      var d=(document.getElementById('ssDateFrom')||{}).value||SS_TODAY;
      var meta=ssItemMeta[k]||{name:k,code:''};
      var inb=({A:'1',C:'2',D:'3',F:'4'})[(z.charAt(0)||'').toUpperCase()]||'';
      SHIP_DATA=SHIP_DATA.filter(function(r){
        var rk=(''+(r.code||'')).trim()?(''+(r.code||'')).trim():('NM:'+r.item);
        return !(((r.date||SS_TODAY)===d) && r.zone===z && rk===k);
      });
      if(v>0) SHIP_DATA.push({code:(meta.code||''), item:meta.name, biz:'', inb:inb, zone:z, qty:v, date:d});
      ssRender();
    };

    // ── KPI (당일=선택일 기준) — 컴팩트 숫자
    ssSet('ssKpiItem', ssNum(Object.keys(ag.items).length));
    ssSet('ssKpiQty',  ssNum(ag.totQty));
    ssSet('ssKpiZone', ssNum(Object.keys(ag.zoneTot).length));
    // 사업장 = 헤더 그룹과 동일(브랜드 묶음) 기준
    var _brs={}; Object.keys(ag.items).forEach(function(k){ _brs[ag.items[k].brand]=1; });
    ssSet('ssKpiBiz',  ssNum(Object.keys(_brs).length));

    // ── 기간 정보 밴드
    var from=(document.getElementById('ssDateFrom')||{}).value||'';
    var to=(document.getElementById('ssDateTo')||{}).value||'';
    var dts=ssAllDates(); var hasData=(ag.totQty>0 || Object.keys(ag.items).length>0);
    var prefix = (from && from===to) ? (from===SS_TODAY?'당일':'선택일') : '기간';
    ssSet('ssKpiPrefix', prefix);
    // 당일/당월 버튼 선택 표시 + 활성 규칙
    var single = !!(from && from===to);
    var ym2=SS_TODAY.slice(0,7), monFrom=ym2+'-01';
    var _md=new Date(); var monLast=ym2+'-'+ssPad(new Date(_md.getFullYear(), _md.getMonth()+1, 0).getDate());
    var isToday = single && from===SS_TODAY;
    var isMonth = (from===monFrom && to===monLast);
    var bt=document.getElementById('ssBtnToday'); if(bt) bt.className = isToday?'btn-teal':'btn-line';
    var bm=document.getElementById('ssBtnMonth'); if(bm) bm.className = isMonth?'btn-teal':'btn-line';
    // 매출·매입/저장 버튼: 일자별(시작=종료 단일 일자)일 때만 활성 — 당월·기간(시작≠종료) 모드면 비활성
    ['ssBtnSales','ssBtnCost','ssBtnSave'].forEach(function(id){
      var b=document.getElementById(id); if(!b) return;
      b.disabled=!single; b.title = single ? '' : '일자별(시작=종료 단일 일자) 조건에서만 가능합니다';
    });
    // 발주현황표 업로드는 조회 기간과 무관하게 항상 활성 (출고일자는 미리보기에서 지정)
    var bu=document.getElementById('ssBtnUpload'); if(bu){ bu.disabled=false; bu.title=''; }
    var bd=document.getElementById('ssBtnDownload'); if(bd){ bd.disabled=false; bd.title=''; }
    var range = (from && from===to) ? (from + (from===SS_TODAY?' <b>(금일)</b>':'')) : (from||'~')+' ~ '+(to||'~');
    var info='<span class="ss-srcbadge'+(window.ssSrcUp?' up':'')+'">'+(window.ssSrcInfo||'내장 샘플')+'</span> 📅 '+range
      + (hasData ? '' : ' &nbsp;|&nbsp; <span style="color:#c0392b">해당 기간 데이터 없음</span>')
      + (dts.length>1 ? ' &nbsp;|&nbsp; 파일 출고일자 '+dts.length+'개: '+dts.map(function(x){return x.d+'('+x.n+')';}).join(', ') : '')
      + (ag.unassigned>0 ? ' &nbsp;|&nbsp; <span style="color:#c0392b; cursor:help" title="출고장 미지정 발주 — 출고장이 비어 집계 제외&#10;'+(ag.unassignedList||[]).join('&#10;').replace(/"/g,'&quot;')+'">미배정 '+ag.unassigned+'건 ⓘ</span>' : '');
    ssSet('ssDateInfo', info);

    // ── 사업장(브랜드) 선택 옵션
    var brands={}; Object.keys(ag.items).forEach(function(k){ brands[ag.items[k].brand]=1; });
    var brandList=Object.keys(brands).sort(function(a,b){ return a.localeCompare(b,'ko'); });
    var sel=document.getElementById('ssBizSel');
    var keep = sel.value || '__ALL__';
    if(sel.options.length !== brandList.length+1){
      sel.innerHTML='<option value="__ALL__">전체 ('+brandList.length+' 사업장)</option>'
        + brandList.map(function(b){ return '<option value="'+b+'">'+b+'</option>'; }).join('');
      sel.value = brandList.indexOf(keep)>=0 ? keep : '__ALL__';
    }
    // 사업장 찾기 자동완성 목록 동기화
    var dl=document.getElementById('ssBizFindList');
    if(dl){ dl.innerHTML = brandList.map(function(b){ return '<option value="'+b.replace(/"/g,'&quot;')+'">'; }).join(''); }
    var pick=sel.value;

    // ── 품목(열) 순서: 사업장 → 품목명
    var keys=Object.keys(ag.items);
    if(pick && pick!=='__ALL__') keys=keys.filter(function(k){ return ag.items[k].brand===pick; });
    keys.sort(function(a,b){
      var A=ag.items[a],B=ag.items[b];
      return A.brand.localeCompare(B.brand,'ko') || A.name.localeCompare(B.name,'ko');
    });
    keys=keys.filter(function(k){ return !ssBizHidden[ag.items[k].brand]; });  // 숨긴 사업장 제외
    // 숨긴 사업장 복원 바
    var hb=document.getElementById('ssHiddenBar');
    if(hb){ var hd=Object.keys(ssBizHidden).filter(function(b){return ssBizHidden[b];});
      if(hd.length){ hb.style.display='flex';
        hb.innerHTML='<span class="hb-lbl">🙈 숨긴 사업장:</span>'
          + hd.map(function(b){ return '<span class="hb-chip" data-br="'+b.replace(/"/g,'&quot;')+'" onclick="ssBizShowName(this.getAttribute(\'data-br\'))">'+b+' ↩</span>'; }).join('')
          + '<button class="btn-line" style="padding:3px 11px; margin-left:4px" onclick="ssBizShowAll()">전체 펼치기</button>';
      } else { hb.style.display='none'; hb.innerHTML=''; }
    }
    var zones=Object.keys(ag.zoneSet).sort();
    window.ssZoneList=zones.slice();
    var INB={'1':'1입고장','2':'2입고장','3':'3입고장','4':'4입고장'};
    var ncol=keys.length+2;

    if(!keys.length){ tbl.innerHTML='<tbody><tr><td style="padding:24px;color:#9aa7b3">표시할 품목이 없습니다.</td></tr></tbody>'; return; }

    // 사업장(브랜드) 그룹의 첫 열 = 구분선 위치
    var gstartKeys={}, groupIdxOf={}, _pb=null, _giSeq=-1;
    keys.forEach(function(k){ var br=ag.items[k].brand; if(br!==_pb){ gstartKeys[k]=true; _pb=br; _giSeq++; } groupIdxOf[k]=_giSeq; });
    function gs(k){ return (gstartKeys[k]?' gstart':'')+' bg'+groupIdxOf[k]; }
    // 직접 수정용 메타 + 편집가능 여부(당일 모드만)
    ssItemMeta={}; keys.forEach(function(k){ ssItemMeta[k]={name:ag.items[k].name, code:ag.items[k].code}; });
    var _bl={}; keys.forEach(function(k){ _bl[ag.items[k].brand]=1; }); window.ssBrandList=Object.keys(_bl).sort();
    window.ssItemList=keys.map(function(k){ return {name:ssShortName(ag.items[k].name), full:ag.items[k].name, code:ag.items[k].code||'', brand:ag.items[k].brand}; });
    var ssEditable = single;   // 시작=종료(당일)일 때만 칸 직접수정

    // ── thead : 1행 사업장 / 2행 품목명(코드)
    var _itemCnt=keys.length, _brSet={}; keys.forEach(function(k){ _brSet[ag.items[k].brand]=1; }); var _brCnt=Object.keys(_brSet).length;
    var sumTh='<th class="colsum" rowspan="2">합계<span class="sumcnt">사업장 '+_brCnt+'<br>품목 '+_itemCnt+'</span></th>';
    var th1='<tr><th class="stick" rowspan="2">출고장 \\ 품목</th>'+(ssSumFront?sumTh:'');
    var th2='<tr>';
    var groupsArr=[];   // 그룹별 열 수 (배너행 구분선용)
    var i=0;
    while(i<keys.length){
      var br=ag.items[keys[i]].brand, j=i;
      while(j<keys.length && ag.items[keys[j]].brand===br) j++;
      groupsArr.push(j-i);
      // 브랜드 헤더에 사업장코드 표시 (여러 개면 앞 3개 + '외 N', 전체는 툴팁)
      var _codes=Object.keys((ag.brandCodes||{})[br]||{}).sort();
      var _bizs=Object.keys((ag.brandBiz||{})[br]||{}).sort();
      var _codeHtml = _codes.length ? ('<span class="bizcode">['+_codes.slice(0,3).join(', ')+(_codes.length>3?(' 외 '+(_codes.length-3)):'')+']</span>') : '';
      var _ttl = _codes.length ? ('사업장코드 '+_codes.length+'개\n'+_bizs.join('\n')+'\n(클릭 시 이 사업장 열 숨기기)') : '클릭 시 이 사업장 열 숨기기';
      th1+='<th class="bizh gstart bg'+groupIdxOf[keys[i]]+'" colspan="'+(j-i)+'" data-br="'+br.replace(/"/g,'&quot;')+'" onclick="ssBizHideName(this.getAttribute(\'data-br\'))" title="'+_ttl.replace(/"/g,'&quot;')+'">'+br+_codeHtml+' <span class="bx">✕</span></th>';
      for(var p=i;p<j;p++){ var it=ag.items[keys[p]];
        var _isEx=(ssExtraItems||[]).some(function(e){return e.key===keys[p];}), _q0=((it.qty||0)===0);
        var _delx=(_isEx&&_q0)?'<span class="delx" data-dk="'+(''+keys[p]).replace(/"/g,'&quot;')+'" onclick="ssDelItem(event,this)" title="추가 품목 삭제(수량 없음)">✕</span>':'';
        th2+='<th class="prodh'+gs(keys[p])+'" title="'+it.name.replace(/"/g,'&quot;')+'">'+ssShortName(it.name)+'<span class="pc">'+(it.code||'-')+'</span>'+_delx+'</th>';
      }
      i=j;
    }
    th1+=(ssSumFront?'':sumTh)+'</tr>'; th2+='</tr>';
    // 배너행(머리줄/구분줄): 그룹 경계마다 구분선이 지나가도록 분할 셀 생성
    function ssBannerCells(descHtml){
      var h='';
      groupsArr.forEach(function(sz,gi){
        h+='<td colspan="'+sz+'"'+(gi>0?' class="gstart"':'')+(gi===0?' style="text-align:left"':'')+'>'+(gi===0?descHtml:'')+'</td>';
      });
      return h;
    }

    // ── tbody : 출고장(존) 행 — A존~F존(영문) 그룹별 + 그룹 합계
    var LETTER_INB={'A':'1입고장','B':'','C':'2입고장','D':'3입고장','E':'','F':'4입고장'};
    // 출고장→물류센터코드 맵 + 그룹키(오산센터 묶음)·정렬순서 (데시보드2와 동일 규칙)
    var ssZoneDcCd={};
    (SHIP_DATA||[]).forEach(function(r){ if(r&&r.zone&&r.dcCd && !ssZoneDcCd[r.zone]) ssZoneDcCd[r.zone]=r.dcCd; });
    function ssGrpKey(z){ var cd=ssZoneDcCd[z]||''; if(SS_DCGROUP[cd] || /제주/.test(z)) return 'OSAN'; return (z.charAt(0)||'').toUpperCase(); }
    function ssZoneRank(z){ var cd=ssZoneDcCd[z]||''; var i=SS_ZONEORDER.indexOf(cd); if(i<0 && /제주/.test(z)) i=SS_ZONEORDER.indexOf('E600'); return i<0?999:i; }
    /* ★배송/직송 구분 (2026-08-30 요구) — 직송 행은 출고장 낱알이 '물류센터명 직송' 으로 오므로
       끝의 ' 직송'·숫자를 뗄 것이 물류센터명이다. 센터 소계(csub)의 묶음 키로 쓴다. */
    function ssCenterOf(z){ return (''+z).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); }
    var byL={}, letters=[];
    zones.forEach(function(z){ var L=ssGrpKey(z); if(!byL[L]){ byL[L]=[]; letters.push(L); } byL[L].push(z); });
    // 그룹 내 정렬: 오산센터는 지정순서(E200·E400·E300·제주·E700), 그 외는 이름순
    /* 센터끼리 묶고(안 묶으면 소계가 갈라진다) → ★그 안에서 <입고장 번호> 순 → 같은 입고장이면 직송이 아래.
       (2026-09-01 「배송조건과 똑같이」 — 종전엔 입고장보다 직송여부를 먼저 봐서 직송이 센터 맨 아래로 몰렸다) */
    Object.keys(byL).forEach(function(L){ byL[L].sort(function(a,b){ var ra=ssZoneRank(a), rb=ssZoneRank(b); if(ra!==rb) return ra-rb; var c=ssCenterOf(a).localeCompare(ssCenterOf(b),'ko'); if(c!==0) return c; var na=ssInwhNo(a), nb=ssInwhNo(b); if(na!==nb) return na-nb; var ja=/\s직송$/.test(a)?1:0, jb=/\s직송$/.test(b)?1:0; if(ja!==jb) return ja-jb; return a.localeCompare(b,'ko'); }); });
    // 그룹키(L) → 표시라벨(물류센터명) 매핑 — 데시보드2와 공유하는 순서 기준(라벨)
    window.ssGroupLabels={};
    letters.forEach(function(L){ if(L==='OSAN'){ window.ssGroupLabels[L]='오산센터'; return; } var _n=ssCenterOf(byL[L][0]||''); window.ssGroupLabels[L]=(_n.length>1)?_n:(L+'출고장'); });
    ssGroupOrder=ssGordLoad();   // 최신 공유 순서 반영(데시보드2에서 바꾼 것도 즉시 적용)
    // 그룹 순서: 저장된 사용자 지정 순서(물류센터명 기준) 우선, 미지정 그룹은 ㄱㄴㄷ순 뒤에 (데시보드2와 동일 규칙)
    letters.sort(function(a,b){
      var la=window.ssGroupLabels[a], lb=window.ssGroupLabels[b];
      var ia=ssGroupOrder.indexOf(la), ib=ssGroupOrder.indexOf(lb);
      if(ia>=0 && ib>=0) return ia-ib;
      if(ia>=0) return -1;
      if(ib>=0) return 1;
      return la.localeCompare(lb,'ko');
    });
    window.ssLetters=letters.slice();
    ssGordRenderPop(letters);
    // 출고장별 납기일자 — 출고일자와 같든 다르든 항상 표시
    var zoneDlv={};
    (SHIP_DATA||[]).forEach(function(r){ if(!r||!r.zone) return; var d=(''+(r.dlvDt||'')).trim(); if(!d) return; (zoneDlv[r.zone]=zoneDlv[r.zone]||{})[d]=1; });
    function zoneDlvNote(z){
      var a=Object.keys(zoneDlv[z]||{}).filter(function(d){ return !!d; }).sort();
      return a.length ? ' <span class="sub2" style="color:#c47f17;font-weight:700">(납기일자 '+a.join(', ')+')</span>' : '';
    }
    var colTot={}, grand=0, tb='';
    letters.forEach(function(L){
      var col; if(L in ssZoneCollapsed){ col=!!ssZoneCollapsed[L]; } else { col=ssZoneDefaultCollapsed; ssZoneCollapsed[L]=col; }   // 기본=펼침
      // 그룹 라벨: OSAN→'오산센터', 그 외는 출고장명 끝 숫자 떼어 물류센터명 (ssGroupLabels 재사용)
      var _glabel=window.ssGroupLabels[L] || ((''+(byL[L][0]||'')).replace(/\s*\d+\s*$/,'').trim() || (L+'출고장'));
      var lgDesc=byL[L].length+'개 출고장'+(col?' <span style="color:#9aa7b3">— 접힘(클릭하여 펼치기)</span>':'');
      tb+='<tr class="lgrp" onclick="ssToggleZone(\''+L+'\')">'
        + wrapSum('<td class="stick"><span class="zcaret" id="zc_'+L+'">'+(col?'▶':'▼')+'</span> '+_glabel+'</td>', ssBannerCells(lgDesc), '<td class="colsum"></td>') + '</tr>';
      /* ★묶음 합계(lsub)를 넣을 자리 = 그룹 머리줄 바로 밑 (2026-09-02, demo1 과 같은 규칙) — 값은 끝에서 계산해 여기 끼운다 */
      var _gMark=tb.length;
      var lCol={}, lSum=0;
      /* ★센터 소계(csub) — 「오산물류센터도 평택처럼 SUM」(2026-08-30 요구).
           묶음 안에 센터가 여럿(오산센터)이고 그 센터가 2줄 이상(배송 1~4·직송)일 때만 끼워 넣는다 —
           묶음이 센터 하나면 바로 아래 lsub('○○ 합계')가 이미 그 센터 합계라 중복. */
      var _cCnt={}; byL[L].forEach(function(z){ var c=ssCenterOf(z); _cCnt[c]=(_cCnt[c]||0)+1; });
      var _cMulti=Object.keys(_cCnt).length>1;
      var cCol={}, cSum=0, curC=null, _cMark=0, _cN=0;
      /* ★센터 합계 줄은 블록 <맨 앞> (2026-09-02 「표시를 센터별에 앞으로」 — demo1 목록·가로표와 같은 자리).
           블록 시작 때 tb 길이(_cMark)를 기억해 두고 flush 때 그 자리에 끼운다. 줄을 그리는 tb+= 는 그대로. */
      function _cFlush(){
        if(curC===null) return;
        if(_cMulti && _cCnt[curC]>1){
          var cc=''; keys.forEach(function(k){ cc+='<td class="num'+gs(k)+'">'+ssNum(cCol[k]||0)+'</td>'; });
          var _row='<tr class="csub zg_'+L+'"'+(col?' style="display:none"':'')+'>'+wrapSum('<td class="stick">&nbsp;&nbsp;'+curC+' 합계</td>', cc, '<td class="num colsum">'+ssNum(cSum)+'</td>')+'</tr>';
          tb=tb.slice(0,_cMark)+_row+tb.slice(_cMark);
        }
        cCol={}; cSum=0; _cN=0;
      }
      /* 입고장 소계(isub) — 센터 아래 한 단계, 그 입고장 블록 맨 앞 (2026-09-02 「오산 5 (배송 7 · 직송 1)」).
           ⚠줄이 하나뿐인 입고장은 만들지 않는다(그 줄이 곧 소계). ⚠_cFlush 보다 먼저 부를 것. */
      /* ★센터 안에 입고장이 2가지 이상일 때만 (2026-09-02 「하나만 있을 시 하나는 제외」) —
           입고장이 하나뿐인 센터는 입고장 소계 = 센터 합계라 같은 줄이 두 번 나온다. */
      var _iCnt={}, _cIG={};
      byL[L].forEach(function(z){ var k=ssInwhKey(z); if(_iCnt[k]==null){ _iCnt[k]=0; var _c0=ssCenterOf(z); _cIG[_c0]=(_cIG[_c0]||0)+1; } _iCnt[k]++; });
      var iCol={}, iSum=0, curI=null, _iMark=0, _iN=0, _iZl=[];
      function _iFlush(){
        if(curI!==null && _iCnt[curI]>1 && _cIG[ssCenterOf(_iZl[0])]>1){
          var _dS=0,_jS=0; _iZl.forEach(function(z){ var t=0; keys.forEach(function(k){ t+=((ag.matrix[z]&&ag.matrix[z][k])||0); }); if(/\s직송$/.test(z)) _jS+=t; else _dS+=t; });
          var ic=''; keys.forEach(function(k){ ic+='<td class="num'+gs(k)+'">'+ssNum(iCol[k]||0)+'</td>'; });
          /* (배송 X · 직송 Y) 도 합계 줄과 같은 굵기·크기 (2026-09-02 「합계쪽은 전체가 진하게」) */
          var _bdx=(_jS>0)?(' <span style="font-weight:800">(배송 '+ssNum(_dS)+' · <span class="jkw">직송</span> '+ssNum(_jS)+')</span>'):'';
          var _row='<tr class="isub zg_'+L+'"'+(col?' style="display:none"':'')+'>'+wrapSum('<td class="stick">&nbsp;&nbsp;'+ssZoneBase(_iZl[0])+_bdx+'</td>', ic, '<td class="num colsum">'+ssNum(iSum)+'</td>')+'</tr>';
          tb=tb.slice(0,_iMark)+_row+tb.slice(_iMark);
        }
        iCol={}; iSum=0; _iN=0; _iZl=[];
      }
      byL[L].forEach(function(z){
        var _zc=ssCenterOf(z), _zi=ssInwhKey(z);
        if(curI!==null && _zi!==curI) _iFlush();              // ★센터보다 먼저
        if(curC!==null && _zc!==curC) _cFlush();
        if(!_cN) _cMark=tb.length;
        if(!_iN) _iMark=tb.length;
        _cN++; curC=_zc; _iN++; curI=_zi; _iZl.push(z);
        var rowSum=0, cells='';
        keys.forEach(function(k){
          var v=(ag.matrix[z]&&ag.matrix[z][k])||0; rowSum+=v; colTot[k]=(colTot[k]||0)+v; lCol[k]=(lCol[k]||0)+v; cCol[k]=(cCol[k]||0)+v; iCol[k]=(iCol[k]||0)+v;
          if(ssEditable){
            cells+='<td class="num edit'+gs(k)+(v>0?'':' zero')+'" contenteditable="true" data-z="'+z+'" data-k="'+(''+k).replace(/"/g,'&quot;')+'" onblur="ssEditCell(this)" onkeydown="ssEditKey(event,this)">'+(v>0?ssNum(v):'')+'</td>';
          } else {
            cells+= v>0?'<td class="num'+gs(k)+'">'+ssNum(v)+'</td>':'<td class="num zero'+gs(k)+'">·</td>';
          }
        });
        grand+=rowSum; lSum+=rowSum; cSum+=rowSum; iSum+=rowSum;
        var _isExZ=(ssExtraZones||[]).indexOf(z)>=0, _zdelx=(_isExZ&&rowSum===0)?' <span class="delx" data-dz="'+z+'" onclick="ssDelZone(event,this)" title="추가 출고장 삭제(수량 없음)">✕</span>':'';
        var _jkCls=/\s직송$/.test(z)?' jik':'';   // 직송 줄 = 빨간 글씨(2026-08-30)
        /* 표시 = 「평택 1 배송 / 평택 1 직송」 + 센터별 바탕색 (2026-09-02 — demo1 과 같은 규칙). 데이터 키 z 는 그대로. */
        var _zLab=ssZoneLabHtml(z,'출고장'), _zBg=ssCtrBg(z);
        tb+='<tr class="zg_'+L+_jkCls+'"'+(col?' style="display:none"':'')+'>'+wrapSum('<td class="stick"'+(_zBg?(' style="background:'+_zBg+'"'):'')+' title="'+(''+z).replace(/"/g,'&quot;')+'">&nbsp;&nbsp;'+_zLab+'<span class="z-qty">'+ssNum(rowSum)+'</span>'+zoneDlvNote(z)+_zdelx+'</td>', cells, '<td class="num colsum">'+ssNum(rowSum)+'</td>')+'</tr>';
      });
      _iFlush();   // 마지막 입고장 소계 — ★센터보다 먼저
      _cFlush();   // 마지막 센터 소계
      var lc=''; keys.forEach(function(k){ lc+='<td class="num'+gs(k)+'">'+ssNum(lCol[k]||0)+'</td>'; });
      /* ★맨 아래가 아니라 그룹 머리줄 바로 밑(_gMark)에 끼운다 (2026-09-02) */
      var _lRow='<tr class="lsub">'+wrapSum('<td class="stick">'+_glabel+' 합계</td>', lc, '<td class="num colsum">'+ssNum(lSum)+'</td>')+'</tr>';
      tb=tb.slice(0,_gMark)+_lRow+tb.slice(_gMark);
    });
    // 전체 출고장 합계
    var ztc=''; keys.forEach(function(k){ ztc+='<td class="num'+gs(k)+'">'+ssNum(colTot[k]||0)+'</td>'; });
    tb+='<tr class="ztot">'+wrapSum('<td class="stick">전체 출고장 합계</td>', ztc, '<td class="num colsum">'+ssNum(grand)+'</td>')+'</tr>';
    // 미배정(존 미지정) 행 — 존이 비어 집계에서 빠진 발주
    if(ag.unassigned>0){
      var uTitle=('출고장 미지정 발주\n'+(ag.unassignedList||[]).join('\n')).replace(/"/g,'&quot;');
      var uLbl='⚠ 미배정 '+ag.unassigned+'건';
      var uc=''; keys.forEach(function(k){ var c=ag.unCnt[k]||0, v=ag.unMatrix[k]||0; uc+= c>0?'<td class="num uhl'+gs(k)+'" title="미배정 '+c+'건 (출고장·수량 미지정)">'+(v>0?ssNum(v):'0')+'</td>':'<td class="num zero'+gs(k)+'">·</td>'; });
      tb+='<tr class="unrow">'+wrapSum('<td class="stick" title="'+uTitle+'">'+uLbl+'</td>', uc, '<td class="num colsum">'+ssNum(ag.unTot)+'</td>')+'</tr>';
    }

    // ── 하단 출고내역 · 재고량
    tb+='<tr class="sec">'+wrapSum('<td class="stick">📦 출고내역·재고</td>', ssBannerCells('<span style="font-weight:400;color:#aef0e7">선택일=선택기간 출고 / 당월=이번달 전체 / 월별·재고량 데모값</span>'), '<td class="colsum"></td>')+'</tr>';
    // 재고량(기초)
    var sc='',st=0;
    keys.forEach(function(k){ var it=ag.items[k]; var base=30+(ssHash(it.code||it.name)%150); it._base=base; st+=base; sc+='<td class="num'+gs(k)+'">'+ssNum(base)+'</td>'; });
    tb+='<tr class="r-stock">'+wrapSum('<td class="stick">재고량(기초)</td>', sc, '<td class="num colsum">'+ssNum(st)+'</td>')+'</tr>';
    // ★ 선택일(당일/기간) 출고 = 현재 선택 범위 집계 (colTot) — 강조
    var selLbl=(from&&from===to)?(from===SS_TODAY?'당일 출고':'선택일 출고'):'기간 출고';
    var nc='',nt=0;
    keys.forEach(function(k){ var v=colTot[k]||0; nt+=v; nc+= v>0?'<td class="num'+gs(k)+'">'+ssNum(v)+'</td>':'<td class="num zero'+gs(k)+'">·</td>'; });
    tb+='<tr class="r-sel">'+wrapSum('<td class="stick">▶ '+selLbl+'</td>', nc, '<td class="num colsum">'+ssNum(nt)+'</td>')+'</tr>';
    // ★ 매출액(납품매출액) — 출고량 바로 아래. 매입단가 엑셀의 품목코드별 매입금액 합
    var hasSales=Object.keys(ssSalesMap).length>0;
    var vc='', vt=0;
    keys.forEach(function(k){ var code=(''+(ag.items[k].code||'')).trim(); var v=(code&&ssSalesMap[code])||0; vt+=v; vc+= v>0?'<td class="num'+gs(k)+'">'+ssNum(v)+'</td>':'<td class="num zero'+gs(k)+'">·</td>'; });
    var salesLbl='💰 매출액'+(hasSales?'':' <span style="font-weight:400;color:#a85700">(매출금액 업로드 시 표시)</span>');
    tb+='<tr class="r-sales" title="'+(ssSalesSrc?('출처: '+ssSalesSrc).replace(/"/g,'&quot;'):'매출금액 엑셀을 업로드하세요')+'">'+wrapSum('<td class="stick">'+salesLbl+'</td>', vc, '<td class="num colsum">'+ssNum(vt)+'</td>')+'</tr>';
    // ★ 매입액 — 매출액 바로 아래. 매입금액 엑셀의 품목코드별 매입금액 합
    var hasCost=Object.keys(ssCostMap).length>0;
    var cc2='', ct2=0;
    keys.forEach(function(k){ var code=(''+(ag.items[k].code||'')).trim(); var v=(code&&ssCostMap[code])||0; ct2+=v; cc2+= v>0?'<td class="num'+gs(k)+'">'+ssNum(v)+'</td>':'<td class="num zero'+gs(k)+'">·</td>'; });
    var costLbl='🧾 매입액'+(hasCost?'':' <span style="font-weight:400;color:#5b6775">(매입금액 업로드 시 표시)</span>');
    tb+='<tr class="r-cost" title="'+(ssCostSrc?('출처: '+ssCostSrc).replace(/"/g,'&quot;'):'매입금액 엑셀을 업로드하세요')+'">'+wrapSum('<td class="stick">'+costLbl+'</td>', cc2, '<td class="num colsum">'+ssNum(ct2)+'</td>')+'</tr>';
    // ★ 마진 = 매출액 − 매입액 (품목별, 합계) — 매입액 없으면 0으로 보고 마진=매출액 표시
    var gc='', gt=0;
    keys.forEach(function(k){ var code=(''+(ag.items[k].code||'')).trim(); var sv=(code&&ssSalesMap[code])||0, cv2=(code&&ssCostMap[code])||0; var mg=sv-cv2; gt+=mg;
      gc+= (sv||cv2)?('<td class="num'+(mg<0?' neg':'')+gs(k)+'">'+ssNum(mg)+'</td>'):('<td class="num zero'+gs(k)+'">·</td>'); });
    var marginLbl='📊 마진(매출−매입)'+(hasCost?'':' <span style="font-weight:400;color:#5b6775">(매입 미반영 — 매출액 기준)</span>');
    tb+='<tr class="r-margin">'+wrapSum('<td class="stick">'+marginLbl+'</td>', gc, '<td class="num colsum'+(gt<0?' neg':'')+'">'+ssNum(gt)+'</td>')+'</tr>';
    // 당월 출고 = 이번달 전체(선택범위와 무관, 월 기준)
    var ym=SS_TODAY.slice(0,7), mTot={};
    SHIP_DATA.forEach(function(r){ if(!r.zone) return; var d=(''+(r.date||SS_TODAY)); if(d.slice(0,7)!==ym) return; var c=(''+(r.code||'')).trim(), kk=c?c:('NM:'+r.item); mTot[kk]=(mTot[kk]||0)+(+r.qty||0); });
    var mc2='', mAll=0;
    keys.forEach(function(k){ var v=mTot[k]||0; mAll+=v; mc2+= v>0?'<td class="num'+gs(k)+'">'+ssNum(v)+'</td>':'<td class="num zero'+gs(k)+'">·</td>'; });
    tb+='<tr class="r-now">'+wrapSum('<td class="stick">당월 출고('+ym+')</td>', mc2, '<td class="num colsum">'+ssNum(mAll)+'</td>')+'</tr>';
    // 현재고 = 기초 - 선택일 출고
    var cc='',ct=0;
    keys.forEach(function(k){ var it=ag.items[k]; var cur=(it._base||0)-(colTot[k]||0); ct+=cur; cc+='<td class="num'+(cur<0?' neg':'')+gs(k)+'">'+ssNum(cur)+'</td>'; });
    tb+='<tr class="r-stock">'+wrapSum('<td class="stick">현재고</td>', cc, '<td class="num colsum">'+ssNum(ct)+'</td>')+'</tr>';
    // 월별(데모) — 접기/펼치기 가능 (헤더 클릭 토글)
    var _mcol=ssMonthCollapsed;
    tb+='<tr class="lgrp" onclick="ssToggleMonth()">'
      + wrapSum('<td class="stick"><span class="zcaret" id="zc_month">'+(_mcol?'▶':'▼')+'</span> 월별 출고(데모)'+(_mcol?' <span style="color:#9aa7b3">— 접힘(클릭하여 펼치기)</span>':'')+'</td>', ssBannerCells(SS_MONTHS.length+'개월'), '<td class="colsum"></td>') + '</tr>';
    SS_MONTHS.forEach(function(mn){
      var mc='',mt=0;
      keys.forEach(function(k){ var it=ag.items[k]; var v=ssHash((it.code||it.name)+mn)%9; mt+=v; mc+= v>0?'<td class="num'+gs(k)+'">'+ssNum(v)+'</td>':'<td class="num zero'+gs(k)+'">·</td>'; });
      tb+='<tr class="r-month"'+(_mcol?' style="display:none"':'')+'>'+wrapSum('<td class="stick">'+mn+' 출고</td>', mc, '<td class="num colsum">'+ssNum(mt)+'</td>')+'</tr>';
    });

    tbl.innerHTML='<thead>'+th1+th2+'</thead><tbody>'+tb+'</tbody>';
    tbl.classList.toggle('sumfront', ssSumFront);   // 맨앞이면 합계를 출고장 옆 좌측고정
    if(ssSumFront){ var swc=tbl.querySelector('thead th.stick'); if(swc) tbl.style.setProperty('--stickw', swc.offsetWidth+'px'); }
    if(ssBizAnim){ tbl.classList.add('ssc-on'); _ssAnimFocus(); }   // 재렌더 후 현재 사업장 초점 복원
  }

  // ── 사업장 찾기 — 전체는 그대로 보이면서, 찾은 사업장 헤더를 강조 + 그 위치로 스크롤 ──
  //  exactOnly=true : 정확히 일치하는 사업장명일 때만 동작(타이핑 중 과도한 동작 방지)
  function ssBizFind(q, exactOnly){
    q=(q||'').trim(); if(!q) return;
    var sel=document.getElementById('ssBizSel'); if(!sel) return;
    var name=null, part=null;
    for(var i=0;i<sel.options.length;i++){
      var v=sel.options[i].value; if(v==='__ALL__') continue;
      if(v===q){ name=v; break; }
      if(!part && v.indexOf(q)>=0){ part=v; }
    }
    if(!name && !exactOnly) name=part;
    if(!name){ if(!exactOnly) ssToast('🔎 "'+q+'" 사업장을 찾을 수 없습니다.'); return; }
    // 전체가 보이도록 보장 — 필터 해제 + 해당 사업장 숨김 해제 (변경 있을 때만 재렌더)
    var need=false;
    if(sel.value!=='__ALL__'){ sel.value='__ALL__'; need=true; }
    if(ssBizHidden[name]){ delete ssBizHidden[name]; need=true; }
    if(need) ssRender();
    _ssHighlightBiz(name);
  }
  // 찾은 사업장 헤더 강조 + 가운데로 수평 스크롤
  function _ssHighlightBiz(name){
    var box=_ssScrollBox(), tbl=document.getElementById('ssWideTbl');
    if(!box||!tbl) return;
    var ths=tbl.querySelectorAll('thead th.bizh'), hit=null;
    for(var i=0;i<ths.length;i++){
      ths[i].classList.remove('ss-find-hit','ss-find-pulse');
      if(ths[i].getAttribute('data-br')===name) hit=ths[i];
    }
    if(!hit){ return; }
    hit.classList.add('ss-find-hit');
    // 가운데로 수평 스크롤
    var rb=box.getBoundingClientRect(), rt=hit.getBoundingClientRect();
    box.scrollLeft += (rt.left + rt.width/2) - (rb.left + box.clientWidth/2);
    // 펄스 강조(잠깐 깜빡)
    void hit.offsetWidth; hit.classList.add('ss-find-pulse');
  }
  function ssBizFindClear(){
    var inp=document.getElementById('ssBizFind'); if(inp) inp.value='';
    var tbl=document.getElementById('ssWideTbl');
    if(tbl){ var ths=tbl.querySelectorAll('thead th.bizh.ss-find-hit'); for(var i=0;i<ths.length;i++) ths[i].classList.remove('ss-find-hit','ss-find-pulse'); }
    var sel=document.getElementById('ssBizSel'); if(sel && sel.value!=='__ALL__'){ sel.value='__ALL__'; ssRender(); }
  }

  // ── 확대/축소(줌) — 기본화면·전체화면 양쪽에서 표 영역(.ss-scroll) 확대·축소 ──
  var ssZoom=1;
  function _ssApplyZoom(){
    var b=_ssScrollBox(); if(b) b.style.zoom=ssZoom;
    var l=document.getElementById('ssZoomLbl'); if(l) l.textContent=Math.round(ssZoom*100)+'%';
  }
  // 현재 모드(전체화면 vs 기본화면) 선택표시 갱신
  function _ssUpdateModeBtns(){
    var c=_ssFsCard();
    var on = !!(c && (c.classList.contains('ss-fullscreen') || document.fullscreenElement===c));
    var bf=document.getElementById('ssBtnFull'), bb=document.getElementById('ssBtnBasic');
    if(bf) bf.classList.toggle('seg-on', on);
    if(bb) bb.classList.toggle('seg-on', !on);
  }
  function ssZoomIn(){ ssZoom=Math.min(2.5, Math.round((ssZoom+0.1)*10)/10); _ssApplyZoom(); }
  function ssZoomOut(){ ssZoom=Math.max(0.5, Math.round((ssZoom-0.1)*10)/10); _ssApplyZoom(); }
  function ssZoomReset(){ ssZoom=1; _ssApplyZoom(); }

  // ── 전체화면(출고현황표가 화면 전체를 덮음) / 기본화면(복귀) ──
  function _ssFsCard(){ return document.getElementById('ssCard'); }
  function ssFullExpand(){
    var c=_ssFsCard(); if(!c) return;
    // 브라우저 Fullscreen API 우선(진짜 전체화면), 막히면 CSS 오버레이로 화면 덮기
    if(c.requestFullscreen){ c.requestFullscreen().then(function(){ c.classList.add('ss-fullscreen'); _ssUpdateModeBtns(); }).catch(function(){ _ssCoverOn(c); }); }
    else { _ssCoverOn(c); }
  }
  function ssFullExit(){
    if(document.fullscreenElement){ if(document.exitFullscreen) document.exitFullscreen(); }
    _ssCoverOff();
    ssZoomReset();   // 기본화면 = 전체화면 해제 + 원래 크기로
  }
  function _ssCoverOn(c){ c.classList.add('ss-fullscreen'); document.body.style.overflow='hidden'; _ssUpdateModeBtns(); }
  function _ssCoverOff(){ var c=_ssFsCard(); if(c) c.classList.remove('ss-fullscreen'); document.body.style.overflow=''; _ssUpdateModeBtns(); }
  document.addEventListener('fullscreenchange', function(){
    var c=_ssFsCard(); if(!c) return;
    if(document.fullscreenElement===c){ c.classList.add('ss-fullscreen'); }
    else { c.classList.remove('ss-fullscreen'); document.body.style.overflow=''; }
    _ssUpdateModeBtns();
  });

  // ── 사업장 회전 캐러셀 (옵션 체크 시: 사업장을 가운데로 두고 5초마다 좌→우, 끝나면 우→좌로 왕복) ──
  var ssBizAnim=false, _ssAnimTimer=null, _ssAnimIdx=-1, _ssAnimDir=1;
  function _ssScrollBox(){ var t=document.getElementById('ssWideTbl'); return t ? t.closest('.ss-scroll') : null; }
  // 각 사업장(bizh) 그룹을 가시영역 '가운데'로 보내는 스크롤 위치(그룹 순서대로)
  function _ssGroupCenters(){
    var box=_ssScrollBox(), tbl=document.getElementById('ssWideTbl');
    if(!box||!tbl) return [];
    var max=box.scrollWidth-box.clientWidth; if(max<=1) return [];
    var stickW=0;   // 좌측 고정열 폭 — 가운데 계산 시 가시영역에서 제외
    var sc=tbl.querySelector('thead th.stick'); if(sc) stickW+=sc.offsetWidth;
    if(tbl.classList.contains('sumfront')){ var cs=tbl.querySelector('thead th.colsum'); if(cs) stickW+=cs.offsetWidth; }
    var viewCenter=stickW+(box.clientWidth-stickW)/2;
    var arr=[];
    tbl.querySelectorAll('thead th.bizh').forEach(function(th){
      var center=th.offsetLeft+th.offsetWidth/2;
      var left=Math.round(center-viewCenter); if(left<0) left=0; if(left>max) left=max;
      arr.push(left);
    });
    return arr;   // index = 사업장 그룹 인덱스(좌→우)
  }
  // 현재 _ssAnimIdx 사업장만 또렷하게(초점), 나머지는 흐리게
  function _ssAnimFocus(){
    var tbl=document.getElementById('ssWideTbl'); if(!tbl) return;
    tbl.querySelectorAll('.ssc-focus').forEach(function(c){ c.classList.remove('ssc-focus'); });
    if(_ssAnimIdx<0) return;
    tbl.querySelectorAll('.bg'+_ssAnimIdx).forEach(function(c){ c.classList.add('ssc-focus'); });
  }
  function _ssAnimStep(){
    var box=_ssScrollBox(); if(!box) return;
    var centers=_ssGroupCenters(); var n=centers.length; if(n<=0) return;
    if(_ssAnimIdx<0 || _ssAnimIdx>=n){ _ssAnimIdx=0; _ssAnimDir=1; }   // 시작 → 맨 좌측에서 우측으로
    else if(n>1){
      if(_ssAnimIdx+_ssAnimDir>n-1 || _ssAnimIdx+_ssAnimDir<0) _ssAnimDir=-_ssAnimDir;   // 끝 도달 → 방향 반전(왕복)
      _ssAnimIdx+=_ssAnimDir;
    }
    box.scrollTo({left:centers[_ssAnimIdx], behavior:'smooth'});
    _ssAnimFocus();
  }
  function ssToggleBizAnim(){
    var cb=document.getElementById('ssBizAnim'); ssBizAnim=!!(cb&&cb.checked);
    if(_ssAnimTimer){ clearInterval(_ssAnimTimer); _ssAnimTimer=null; }
    var tbl=document.getElementById('ssWideTbl');
    _ssAnimIdx=-1; _ssAnimDir=1;
    if(ssBizAnim){
      if(tbl) tbl.classList.add('ssc-on');
      var centers=_ssGroupCenters();   // 시작은 맨 좌측 사업장에서 우측으로
      if(centers.length){ _ssAnimIdx=0; var box=_ssScrollBox(); if(box) box.scrollTo({left:centers[_ssAnimIdx], behavior:'smooth'}); _ssAnimFocus(); }
      _ssAnimTimer=setInterval(_ssAnimStep, 5000);
    } else {
      if(tbl){ tbl.classList.remove('ssc-on'); tbl.querySelectorAll('.ssc-focus').forEach(function(c){ c.classList.remove('ssc-focus'); }); }
    }
  }

  // 합계 열 위치 (기본=끝)
  var ssSumFront=true;   // 합계 맨앞 기본 체크
  // 매출금액(매입단가 엑셀) — 품목코드별 매출액(매입금액 합)
  //   구조: ssSalesMap[품목코드] = 금액합
  var ssSalesMap={}, ssSalesCnt=0, ssSalesSrc='';
  // 매입금액 — 품목코드별 매입액 합 (엑셀 나중 제공). 마진 = 매출액 − 매입액
  var ssCostMap={}, ssCostCnt=0, ssCostSrc='';
  // 직접 수정용 품목 메타(키→이름/코드)
  var ssItemMeta={};
  // 직접 추가한 사업장·품목(빈 열) / 존(빈 행)
  var ssExtraItems=[];
  var ssExtraZones=[];

  // 사업장(열 그룹) 숨기기/보이기 — 헤더 클릭으로 숨김, 복원바로 펼침
  var ssBizHidden={};
  function ssBizHideName(b){ if(b){ ssBizHidden[b]=true; ssRender(); } }
  function ssBizShowName(b){ if(b){ delete ssBizHidden[b]; ssRender(); } }
  function ssBizShowAll(){ ssBizHidden={}; ssRender(); }

  // 월별(데모) 출고 접기/펼치기 — 상태 유지(재렌더에도 보존)
  var ssMonthCollapsed=true;   // 기본 접힘
  function ssToggleMonth(){
    ssMonthCollapsed=!ssMonthCollapsed;
    var rows=document.querySelectorAll('#ssWideTbl tr.r-month');
    for(var i=0;i<rows.length;i++) rows[i].style.display = ssMonthCollapsed?'none':'';
    var c=document.getElementById('zc_month'); if(c) c.textContent = ssMonthCollapsed?'▶':'▼';
  }
  // 존 그룹(A존~F존) 접기/펼치기 — 상태 유지(재렌더에도 보존)
  var ssZoneCollapsed={}, ssZoneDefaultCollapsed=false;   // 출고장 기본 펼침
  function ssToggleZone(L){
    ssZoneCollapsed[L]=!ssZoneCollapsed[L];
    var col=ssZoneCollapsed[L];
    var rows=document.querySelectorAll('#ssWideTbl tr.zg_'+L);
    for(var i=0;i<rows.length;i++) rows[i].style.display = col?'none':'';
    var c=document.getElementById('zc_'+L); if(c) c.textContent = col?'▶':'▼';
  }
  function ssAllZones(collapse){
    (window.ssLetters||[]).forEach(function(L){
      ssZoneCollapsed[L]=collapse;
      var rows=document.querySelectorAll('#ssWideTbl tr.zg_'+L);
      for(var i=0;i<rows.length;i++) rows[i].style.display = collapse?'none':'';
      var c=document.getElementById('zc_'+L); if(c) c.textContent = collapse?'▶':'▼';
    });
  }
  // 상단 접기/펼치기 — 도구줄(#ssCard 첫 줄)만 접는다. 상태는 localStorage 로 다음 접속에도 유지.
  //  · ★조회바(.ss-topbar: 출고일자·조회·요약숫자)는 접지 않는다 (2026-08-28 「해당라인의 제외」 —
  //    한때 조회바까지 접었다가 조회·엑셀 업로드 단추가 사라져 되돌림. JSP 의 상단 접기 CSS 주석 참고).
  //  · ★단추는 맨 위 <자주 쓰는 메뉴> 줄의 [조회조건 접기](#konetTbFoldBtn) 하나뿐이다 — 2026-08-28 요청.
  //  · body 클래스는 상태 표시용으로 계속 건다(konetTbFoldBtnUpd 가 이걸 읽는다).
  function ssTbFoldSet(on){
    var c=document.getElementById('ssCard'); if(!c) return;
    c.classList.toggle('tb-fold', !!on);
    document.body.classList.toggle('tb-fold', !!on);
    try{ localStorage.setItem('konetSsTbFold', on?'1':''); }catch(e){}
    if(typeof konetTbFoldSync==='function') konetTbFoldSync(!!on);
  }
  function ssTbFold(){ var c=document.getElementById('ssCard'); ssTbFoldSet(!(c&&c.classList.contains('tb-fold'))); }
  // 이 스크립트는 ssCard 마크업보다 먼저 실린다 — 복원은 load 뒤에
  window.addEventListener('load', function(){ try{ if(localStorage.getItem('konetSsTbFold')==='1') ssTbFoldSet(true); }catch(e){} });

  /* ── 맨 위 줄의 [조회조건 접기] 단추 (2026-08-28 요청 「우측접기 상단으로」) ────────────
       접기 자체는 화면마다 따로다 — 출고현황표·출고세부조회는 iframe 안 d2TbFold,
       데시보드1(이 문서)은 위 ssTbFold. 이 단추는 <지금 보이는 화면> 것을 골라 부르기만 한다.
       화면 안에 단추를 두지 않는 이유 : iframe 은 제 폭을 못 넓혀 제목줄 오른쪽 끝이 잘렸다. */
  function konetTbFoldTarget(){
    if(document.querySelector('#panel-shipstatus2.show')){            // 출고현황표·출고세부조회(iframe)
      var f=document.getElementById('if-shipstatus2');
      try{ if(f && f.contentWindow && typeof f.contentWindow.d2TbFold==='function') return {kind:'iframe', win:f.contentWindow}; }catch(e){}
      return null;              // 아직 로딩 전 — 로드되면 iframe 이 konetTbFoldSync 로 알려 준다
    }
    if(document.querySelector('#panel-shipstatus.show')) return {kind:'ss'};   // 데시보드1(이 문서)
    return null;
  }
  function konetTbFold(){
    var t=konetTbFoldTarget(); if(!t) return;
    if(t.kind==='iframe') t.win.d2TbFold(); else ssTbFold();
  }
  // 단추 글자만 맞춘다 — 각 화면이 접힘상태를 바꿀 때(그 화면의 로드 복원 포함) 불러 준다.
  function konetTbFoldSync(on){
    var b=document.getElementById('konetTbFoldBtn'); if(!b) return;
    // iframe 이 뒤늦게(다른 화면을 보는 중에) 알려 올 수 있다 — 보임 여부는 그때도 화면 기준으로 다시 판단
    b.style.display = document.querySelector('#panel-shipstatus.show') ? '' : 'none';   /* 납기출고현황표·납기세부조회는 화면 안 [조건접기]를 쓴다 — 위 단추는 숨김 (2026-12-26 「표시도 제거」) */
    b.innerHTML = on ? '▾ 조회조건 펼치기' : '▴ 조회조건 접기';
    b.title = on ? '접어 둔 검색 도구줄을 다시 폅니다'
                 : '검색 도구줄을 접습니다 — 출고일자·조회·요약숫자 줄은 그대로 남습니다 (표가 그만큼 넓게 보입니다)';
  }
  // 화면 전환 때(logiGo) : 접을 것이 있는 화면에서만 보이게 + 그 화면의 현재 상태로 글자 맞춤
  function konetTbFoldBtnUpd(){
    var b=document.getElementById('konetTbFoldBtn'); if(!b) return;
    var onShip=!!document.querySelector('#panel-shipstatus.show');   /* 데시보드1 전용 — konetTbFoldSync 주석 참고 */
    b.style.display = onShip ? '' : 'none';
    var t=konetTbFoldTarget(); if(!t) return;
    var on=false;
    if(t.kind==='iframe'){ try{ on=!!(t.win.document.body && t.win.document.body.classList.contains('tb-fold')); }catch(e){} }
    else on=document.body.classList.contains('tb-fold');
    konetTbFoldSync(on);
  }
  window.addEventListener('load', function(){ konetTbFoldBtnUpd(); });

  // 출고장 전체 펼치기/접기 — 단일 토글 버튼
  var ssAllCollapsed=false;   // 기본 펼침 상태와 동기화
  function ssToggleAllZones(){
    ssAllCollapsed=!ssAllCollapsed;
    ssAllZones(ssAllCollapsed);
    var b=document.getElementById('ssBtnZoneToggle');
    if(b) b.textContent = ssAllCollapsed ? '＋ 출고장 펼치기' : '－ 출고장 접기';
  }

  // ── 출고장 그룹(물류센터) 순서 설정 — 데시보드2와 공유(localStorage 'logiGroupOrder', 물류센터명 배열)
  var ssGroupOrder=[];
  function ssGordLoad(){ try{ ssGroupOrder=JSON.parse(localStorage.getItem('logiGroupOrder')||'[]')||[]; }catch(e){ ssGroupOrder=[]; } return ssGroupOrder; }
  function ssGordSave(){ try{ localStorage.setItem('logiGroupOrder', JSON.stringify(ssGroupOrder)); }catch(e){} }
  ssGordLoad();
  function ssGordOpen(ev){ if(ev) ev.stopPropagation(); var p=document.getElementById('ssGordPop'); if(p) p.classList.toggle('open'); }
  function ssGordMove(L, dir){
    var lettersNow=(window.ssLetters||[]).slice();   // 현재 화면 표시 순서 기준으로 스왑
    var i=lettersNow.indexOf(L), j=i+dir;
    if(i<0 || j<0 || j>=lettersNow.length) return;
    var tmp=lettersNow[i]; lettersNow[i]=lettersNow[j]; lettersNow[j]=tmp;
    // 저장은 물류센터명(라벨) 배열로 — 데시보드2와 공유
    var lbl=window.ssGroupLabels||{};
    ssGroupOrder=lettersNow.map(function(x){ return lbl[x]||x; });
    ssGordSave(); ssRender();
  }
  function ssGordReset(){ ssGroupOrder=[]; ssGordSave(); ssRender(); }
  // 데시보드2(iframe)에서 순서를 바꾸면 즉시 반영 (같은 출처 localStorage 공유)
  window.addEventListener('storage', function(e){ if(e.key==='logiGroupOrder'){ ssGordLoad(); ssRender(); } });
  function ssGordRenderPop(letters){
    var pop=document.getElementById('ssGordPop'); if(!pop) return;
    var lbl=window.ssGroupLabels||{};
    var h=letters.map(function(L,ix){
      return '<div class="go-row"><span>'+(ix+1)+'. '+(lbl[L]||L)+'</span>'
        +'<span class="go-btns">'
        +'<button class="btn-line" style="padding:1px 8px" data-l="'+(''+L).replace(/"/g,'&quot;')+'" onclick="event.stopPropagation(); ssGordMove(this.getAttribute(\'data-l\'),-1)" title="위로">▲</button>'
        +'<button class="btn-line" style="padding:1px 8px" data-l="'+(''+L).replace(/"/g,'&quot;')+'" onclick="event.stopPropagation(); ssGordMove(this.getAttribute(\'data-l\'),1)" title="아래로">▼</button>'
        +'</span></div>';
    }).join('');
    h+='<div class="go-foot"><button class="btn-line" style="padding:3px 12px" onclick="event.stopPropagation(); ssGordReset()">↺ 순서 초기화 (ㄱㄴㄷ순)</button></div>';
    pop.innerHTML=h;
  }
  // 팝업 바깥 클릭 시 닫기
  document.addEventListener('click', function(e){
    var w=document.getElementById('ssGordWrap'), p=document.getElementById('ssGordPop');
    if(p && p.classList.contains('open') && w && !w.contains(e.target)) p.classList.remove('open');
  });

  // 토스트
  function ssToast(msg){
    var t=document.getElementById('ssToast');
    if(!t){ t=document.createElement('div'); t.id='ssToast'; t.className='ss-toast'; document.body.appendChild(t); }
    t.innerHTML=msg; t.classList.add('on');
    clearTimeout(t._tm); t._tm=setTimeout(function(){ t.classList.remove('on'); }, 3200);
  }

  // ── 발주현황표 업로드: 파일선택 → 미리보기 모달(시트선택) → 작성
  var ssPvWb=null, ssPvName='';
  /* ── 담은 파일 목록 (2026-08-28 요청 「파일 여러 개 올릴 수 있게 · 출고일자는 하나로」) ────────
       쓰임 : 발주현황표가 <김해·제주 뺀 것> 과 <김해·제주> 로 나뉘어 오는 날이 있다.
              두 파일을 따로 두 번 올리면 출고일자를 두 번 넣어야 하고 중간에 화면이 한 번 갈린다.
       방식 : 정산 엑셀 저장(slsUp*)과 같게 — 고른 파일을 목록에 쌓아 두고 [작성] 때 <한 번에> 반영한다.
              미리보기 표는 종전 그대로 <목록에서 고른 한 파일>을 보여 준다(ssPvWb/ssPvName/ssPvCur = 그 파일).
       안전 : 서버 저장의 배치키가 (납품일자 + 출고장)이라(UserController.saveShipoutMst) 출고장이 다른
              파일끼리는 서로 덮어쓰지 않는다. 같은 출고장이 두 파일에 겹치면 목록 위에 빨간 경고를 띄운다
              — 그대로 두면 뒤에 담은 파일이 앞 파일을 대체한다.
       출고일자 : 칸은 하나뿐이고 전 파일·전 출고장에 같은 값이 들어간다(종전 규칙 그대로). */
  var ssPvList=[], ssPvIdx=-1;

  // 엑셀 읽기 — 일부 ERP(코네트 등)가 생성한 비표준 xlsx 보정
  //   · sharedStrings.xml 의 <si > (꼬리 공백) → <si> 로 교정해야 SheetJS 가 문자열 셀(품목코드·품목명·헤더)을 읽음
  //   · JSZip 있으면 보정 후 읽고, 없으면(차단 등) 일반 읽기로 폴백
  function ssReadXlsx(arrayBuffer, onWb, onErr){
    function direct(){ try{ onWb(XLSX.read(new Uint8Array(arrayBuffer), {type:'array', cellDates:true})); }catch(e){ if(onErr) onErr(e); } }
    if(typeof JSZip==='undefined'){ direct(); return; }
    JSZip.loadAsync(arrayBuffer).then(function(zip){
      var f=zip.file('xl/sharedStrings.xml');
      if(!f){ direct(); return null; }
      return f.async('string').then(function(ss){
        if(ss.indexOf('<si ')<0 && ss.indexOf('</si ')<0){ direct(); return null; }  // 정상 파일은 그대로
        ss=ss.replace(/<si(\s+)>/g,'<si>').replace(/<\/si(\s+)>/g,'</si>');
        zip.file('xl/sharedStrings.xml', ss);
        return zip.generateAsync({type:'arraybuffer'}).then(function(buf){
          onWb(XLSX.read(new Uint8Array(buf), {type:'array', cellDates:true}));
        });
      });
    }).catch(function(){ direct(); });
  }

  // ── 업로드 자료 폴더 (File System Access API · Chrome/Edge). 폴더 지정 → 그 폴더의 xlsx 를 좌측에 나열, 클릭 → 우측 미리보기 ──
  var ssDirHandle=null, ssDirFiles=[], ssAutoPick=false;   // 모달 재오픈 시 최신 파일 자동선택
  var ssPvSkipAutoPick=false;   // [작성]·[초기화] 뒤 자동선택을 한 번 건너뛴다
  /* 인식결과 줄 오른쪽 끝의 [초기화] — float:right 라 문장보다 먼저 넣어야 첫 줄에 붙는다 */
  var SS_PV_RST='<span class="ss-pvrst" onclick="ssPvResetAsk()" title="올려 둔 엑셀을 화면에서 내립니다. 서버에 저장된 자료는 그대로입니다.">✕ 초기화</span>';
  function ssHistEsc(s){ return (''+(s==null?'':s)).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];}); }
  function ssFmtSize(n){ return n>=1048576 ? (n/1048576).toFixed(1)+'MB' : Math.max(1,Math.round(n/1024))+'KB'; }
  function ssFmtTime(ms){ var d=new Date(ms),p=function(n){return(n<10?'0':'')+n;}; return d.getFullYear()+'-'+p(d.getMonth()+1)+'-'+p(d.getDate())+' '+p(d.getHours())+':'+p(d.getMinutes()); }
  // 지정 폴더를 IndexedDB에 기억 → 다음 실행 때 경로 유지(권한만 재허용)
  function ssIdb(){ return new Promise(function(res,rej){ var r=indexedDB.open('ss_fs',1); r.onupgradeneeded=function(){ try{ r.result.createObjectStore('h'); }catch(e){} }; r.onsuccess=function(){ res(r.result); }; r.onerror=function(){ rej(r.error); }; }); }
  function ssIdbPut(h){ return ssIdb().then(function(db){ return new Promise(function(res){ var t=db.transaction('h','readwrite'); t.objectStore('h').put(h,'dir'); t.oncomplete=function(){ res(); }; t.onerror=function(){ res(); }; }); }).catch(function(){}); }
  function ssIdbGet(){ return ssIdb().then(function(db){ return new Promise(function(res){ var t=db.transaction('h','readonly'); var g=t.objectStore('h').get('dir'); g.onsuccess=function(){ res(g.result||null); }; g.onerror=function(){ res(null); }; }); }).catch(function(){ return null; }); }

  function ssPickDir(){
    if(!window.showDirectoryPicker){
      ssToast('⚠️ 이 접속에서는 폴더 지정을 쓸 수 없습니다(https/localhost 필요). <b>📄 파일 선택</b>으로 진행하세요.');
      return;
    }
    var p;
    // startIn:'downloads' = 다운로드에서 열림 / id = 지정한 폴더를 다음부터 기억(같은 위치에서 열림)
    //  ★다운로드 '루트' 는 브라우저가 막는다(시스템 폴더 취급) → 그 안에 전용 하위폴더를 만들어 지정해야 한다
    try{ p=window.showDirectoryPicker({mode:'readwrite', startIn:'downloads', id:'ssOrderDir'}); }
    catch(e){ ssToast('⚠️ 폴더 지정 오류: '+ssHistEsc(e&&e.message||'')); return; }
    p.then(function(h){ ssDirHandle=h; ssIdbPut(h); ssAutoPick=true; ssDirList(); })   // readwrite = 목록 + 삭제
     .catch(function(e){ if(e && e.name==='AbortError') return;   // 취소는 무시
       ssToast('⚠️ 폴더 지정 실패: '+ssHistEsc((e&&(e.name+': '+e.message))||'')
         +'<br><b>다운로드 폴더 자체</b>는 브라우저가 막습니다. 그 안에 <b>「코네트_발주현황표」</b> 같은 하위폴더를 만들어 지정하세요.'); });
  }
  function ssDirRestore(){ if(ssDirHandle) return Promise.resolve(); return ssIdbGet().then(function(h){ if(h) ssDirHandle=h; }); }
  // 목록 표시 — 권한 확인은 queryPermission(제스처 불필요)만. 권한 없으면 '이 폴더 열기' 버튼 표시.
  function ssDirList(){
    var box=document.getElementById('ssPvHist'), nm=document.getElementById('ssPvDirName'); if(!box) return;
    if(!window.showDirectoryPicker){ if(nm) nm.textContent=''; box.innerHTML='<div style="padding:12px;color:#9aa7b3;font-size:13px;line-height:1.6">이 브라우저는 폴더 지정을<br>지원하지 않습니다.<br>위쪽 <b>📄 파일 선택</b>으로 진행하세요.<br>(Chrome/Edge 권장)</div>'; return; }
    if(!ssDirHandle){ if(nm) nm.textContent='';
      /* 종전엔 여기에 '다운로드 폴더는 못 지정한다 / 하위폴더를 만들어라' 안내 상자가 붙어 있었다.
         화면을 차지해 지웠다(2026-08-01 요청). 같은 내용은 두 곳에 남아 있다 —
           · [📂 폴더 지정] 버튼 hover(title)
           · ℹ️ 도움말 ▸ ⚙️ 받은 파일이 바로 그 폴더에 쌓이게 하기 */
      box.innerHTML='<div style="padding:12px;color:#9aa7b3;font-size:13px;line-height:1.6">위쪽 <b>📂 폴더 지정</b>을 눌러<br>자료 폴더를 선택하면<br>파일이 여기 표시됩니다.<br><span style="color:#b6c0c9">자세한 설명은 위쪽 <b>ℹ️ 도움말</b>.</span></div>'; return; }
    if(nm) nm.textContent='📂 '+ssDirHandle.name;
    ssDirHandle.queryPermission({mode:'readwrite'}).then(function(p){
      if(p==='granted'){ box.innerHTML='<div style="padding:10px;color:#9aa7b3;font-size:13px">불러오는 중…</div>'; ssDirScan(); }
      else { box.innerHTML='<div style="padding:12px;color:#b3760f;font-size:13px;line-height:1.6">저장된 폴더(<b>'+ssHistEsc(ssDirHandle.name)+'</b>)를<br>다시 사용하려면 권한이 필요합니다.<br><button class="btn-teal" style="margin-top:8px;padding:4px 12px" onclick="ssGrantDir()">📂 이 폴더 열기</button></div>'; }
    }).catch(function(e){ box.innerHTML='<div style="padding:12px;color:#c0392b;font-size:12px">폴더 오류: '+ssHistEsc(e&&e.message||'')+'</div>'; });
  }
  // 사용자 클릭(제스처) 안에서만 권한 요청 — requestPermission 을 즉시 호출해야 'User activation' 오류가 안 남
  function ssGrantDir(){
    if(!ssDirHandle) return;
    ssDirHandle.requestPermission({mode:'readwrite'}).then(function(p){ if(p==='granted') ssDirList(); else ssToast('폴더 접근이 거부되었습니다. [폴더 지정]으로 다시 선택하세요.'); }).catch(function(){});
  }
  // 발주 파일: 'YYYY.MM.DD_HH.MM.SS' 날짜시각으로 시작하는 xlsx — 뒤에 붙는 이름은 무엇이든 상관없음(2026-07-26 사용자).
  //   포함: 2026.07.04_13.25.10.xlsx , … - 복사본.xlsx , … (1).xlsx(같은 파일 재다운로드) , …(출고장).xlsx
  //   제외: 매출장·메인웰스토리 등 한글로 시작하는 것(앞 날짜시각이 없음)
  //   ※ 종전엔 '(' 가 든 이름을 통째로 뺐는데, 재다운로드분 ' (1)' 까지 목록에서 사라져 제거함
  var SS_NAME_RE=/^\d{4}\.\d{2}\.\d{2}_\d{2}\.\d{2}\.\d{2}/;
  function ssDirScan(){
    var autoPick=ssAutoPick; ssAutoPick=false;   // 이번 스캔에서만 소비(삭제/새로고침 스캔엔 자동선택 안 함)
    ssDirFiles=[];
    var it=ssDirHandle.values(), tasks=[];
    function step(){ return it.next().then(function(res){
      if(res.done) return;
      var h=res.value;
      if(h.kind==='file' && /\.xlsx?$/i.test(h.name) && SS_NAME_RE.test(h.name)){
        tasks.push(h.getFile().then(function(f){ ssDirFiles.push({name:h.name, time:f.lastModified, size:f.size, handle:h}); }));
      }
      return step();
    }); }
    step().then(function(){ return Promise.all(tasks); }).then(function(){
      ssDirFiles.sort(function(a,b){ return b.time-a.time; });   // 최신순
      ssHistRenderList();
      // 재오픈 시 최신 파일을 우측에 자동 표시(이미 그 파일이 열려 있으면 재파싱 생략)
      if(autoPick && ssDirFiles.length && ssDirFiles[0].name!==ssPvName) ssDirOpen(0);
    }).catch(function(){ ssHistRenderList(); });
  }
  function ssHistRenderList(){
    var box=document.getElementById('ssPvHist'); if(!box) return;
    if(!ssDirFiles.length){ box.innerHTML='<div style="padding:12px;color:#9aa7b3;font-size:13px">폴더에 엑셀(xlsx) 파일이<br>없습니다.</div>'; return; }
    box.innerHTML=ssDirFiles.map(function(x,i){
      var cur=(x.name===ssPvName), m=ssDirMetaGet(x) || (i>=SS_DIRMETA_MAX ? {skip:1} : null);
      return '<div onclick="ssDirOpen('+i+')" title="'+ssHistEsc(x.name)+ssDirMetaTip(m)+'&#10;클릭하면 우측에 표시" '
        +'style="padding:5px 9px 6px;border-bottom:1px solid #eef3f1;cursor:pointer;font-size:13px'+(cur?';background:#e7f3ef':'')+'">'
        +'<div style="display:flex;align-items:center;gap:8px">'
          +'<span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;'+(cur?'font-weight:700;color:#137a6c':'color:#28323c')+'">📄 '+ssHistEsc(x.name)+'</span>'
          +'<span style="flex:0 0 auto;color:#9aa7b3;white-space:nowrap;font-size:12px">'+ssFmtTime(x.time)+' · <b style="color:#6b7a89">'+ssFmtSize(x.size)+'</b></span>'
          +'<span onclick="event.stopPropagation();ssDirDelete('+i+')" title="이 파일 삭제" style="flex:0 0 auto;cursor:pointer;color:#c0392b;font-size:14px;padding:0 2px">🗑</span>'
        +'</div>'
        // 2행 = 파일을 실제로 읽어 뽑은 출고장 묶음(아래 '올린 이력'과 같은 형식)
        +'<div id="ssDirMeta'+i+'" style="display:flex;align-items:center;gap:5px;color:#9aa7b3;font-size:11.5px;margin-top:1px">'+ssDirMetaHtml(m)+'</div>'
      +'</div>';
    }).join('');
    ssDirMetaScan();     // 아직 안 읽은 파일은 뒤에서 하나씩 열어 출고장을 채운다
  }
  /* ══ 폴더 엑셀의 출고장 미리읽기 (2026-07-27 사용자 지시) ═════════════════════════════
       아래 '올린 이력'처럼 위 목록에도 출고장을 보여 달라는 요청. 서버엔 아직 없는 자료라
       파일을 직접 읽어야 한다 → 목록을 먼저 그린 뒤 백그라운드로 한 파일씩 파싱해 2행을 채운다.
        · 캐시키 = 파일명|수정시각|크기 → localStorage 보관(같은 파일을 다시 파싱하지 않는다).
          파일이 바뀌면 수정시각·크기가 달라져 자동으로 다시 읽는다.
        · 파싱은 무겁다(1건 수십~수백ms) → 순차 + setTimeout 으로 UI를 막지 않고,
          목록이 아주 길면 최신 SS_DIRMETA_MAX 개까지만 읽는다(나머지는 '—' 로 둔다).       */
  var ssDirMeta=(function(){ try{ return JSON.parse(localStorage.getItem('ssDirMeta')||'{}')||{}; }catch(e){ return {}; } })();
  var ssDirMetaBusy=false;
  var SS_DIRMETA_MAX=60;
  function ssDirMetaKey(x){ return x.name+'|'+x.time+'|'+x.size; }
  function ssDirMetaGet(x){ return ssDirMeta[ssDirMetaKey(x)]||null; }
  function ssDirMetaSave(){
    try{
      var ks=Object.keys(ssDirMeta);
      if(ks.length>300){ var d={}; ks.slice(-300).forEach(function(k){ d[k]=ssDirMeta[k]; }); ssDirMeta=d; }
      localStorage.setItem('ssDirMeta', JSON.stringify(ssDirMeta));
    }catch(e){}
  }
  // 워크북 → {dcs:[출고장], dcRow:{출고장:행수}, cnt:행수, dlvMin, dlvMax}
  function ssDirMetaOf(wb){
    var ws=wb.Sheets[(wb.SheetNames||[])[0]];
    var aoa=ws?XLSX.utils.sheet_to_json(ws,{header:1,defval:''}):[];
    var m=ssMapCols(aoa);
    if(!m) return { bad:1 };                                  // 발주현황표 양식이 아님
    var rows=ssExtractRows(aoa,m);
    var o={ dcs:[], dcRow:{}, cnt:rows.length, dlvMin:'', dlvMax:'' }, seen={};
    rows.forEach(function(r){
      // '용인물류센터1' → '용인' / 예전 2행헤더 양식은 존이 코드('E100')로 들어와 그것도 이름으로 바꾼다
      var dc=konetDcNmOf({ dcCd:r.zone, dcNm:r.zone })||'미기재';
      if(!seen[dc]){ seen[dc]=1; o.dcs.push(dc); }
      o.dcRow[dc]=(o.dcRow[dc]||0)+1;
      var d=(''+(r.dlvDt||'')).replace(/-/g,'');
      if(d){ if(!o.dlvMin||d<o.dlvMin) o.dlvMin=d; if(!o.dlvMax||d>o.dlvMax) o.dlvMax=d; }
    });
    return o;
  }
  function ssDirMetaHtml(m){
    if(!m)     return '<span style="flex:1;color:#b6c0c9">출고장 확인 중…</span>';
    if(m.skip) return '<span style="flex:1;color:#b6c0c9">—</span>';
    if(m.bad)  return '<span style="flex:1;color:#c0392b">발주현황표 양식이 아닙니다</span>';
    if(m.err)  return '<span style="flex:1;color:#c0392b">파일을 읽지 못했습니다</span>';
    var dcTxt=(m.dcs&&m.dcs.length) ? (m.dcs.length+'곳 · '+m.dcs.join('·')) : '미기재';
    var dl = m.dlvMin ? (m.dlvMin===m.dlvMax ? ssUpHistMd(m.dlvMin) : (ssUpHistMd(m.dlvMin)+'~'+ssUpHistMd(m.dlvMax).slice(3))) : '-';
    // 행수도 함께 — 아래 '올린 이력'의 '147행' 과 같은 표기(2026-07-27 사용자)
    return '<span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">출고장 '+ssHistEsc(dcTxt)+'</span>'
         + '<span style="flex:0 0 auto;color:#6b7a89"><b>'+(+m.cnt||0).toLocaleString()+'</b>행</span>'
         + '<span style="flex:0 0 auto">납기 '+dl+'</span>';
  }
  // 툴팁은 두 갈래 — 처음 그릴 때는 HTML 속성(&#10;), 나중에 JS 로 title 을 갈아끼울 때는 생문자(\n).
  //   JS 로 '&#10;' 를 넣으면 글자 그대로 보인다(속성 파싱이 아니라 프로퍼티 대입이라서).
  function ssDirMetaTipTxt(m){
    if(!m || m.skip || m.bad || m.err) return '';
    var det=(m.dcs||[]).map(function(d){ return d+' '+(m.dcRow[d]||0); }).join(' · ');
    return '\n출고장 '+det+' (행)\n데이터 '+(+m.cnt||0).toLocaleString()+'건';
  }
  function ssDirMetaTip(m){ return ssHistEsc(ssDirMetaTipTxt(m)).replace(/\n/g,'&#10;'); }
  function ssDirMetaScan(){
    if(ssDirMetaBusy || typeof XLSX==='undefined') return;
    var todo=[];
    ssDirFiles.forEach(function(x,i){
      if(ssDirMetaGet(x) || i>=SS_DIRMETA_MAX) return;   // 이미 읽음 / 너무 많으면 최신것만(skip 은 캐시에 남기지 않는다)
      todo.push({x:x, i:i});
    });
    if(!todo.length) return;
    ssDirMetaBusy=true;
    var n=0;
    var put=function(t,m){
      ssDirMeta[ssDirMetaKey(t.x)]=m;
      var el=document.getElementById('ssDirMeta'+t.i);
      if(el) el.innerHTML=ssDirMetaHtml(m);
      var row=el&&el.parentNode; if(row) row.title=t.x.name+ssDirMetaTipTxt(m)+'\n클릭하면 우측에 표시';
      setTimeout(step, 0);
    };
    var step=function(){
      if(n>=todo.length){ ssDirMetaBusy=false; ssDirMetaSave(); return; }
      var t=todo[n++];
      t.x.handle.getFile().then(function(f){ return f.arrayBuffer(); }).then(function(buf){
        ssReadXlsx(buf, function(wb){ var m; try{ m=ssDirMetaOf(wb); }catch(e){ m={err:1}; } put(t,m); },
                        function(){ put(t,{err:1}); });
      }).catch(function(){ put(t,{err:1}); });
    };
    setTimeout(step, 300);  // 목록·자동펼침(최신 파일 미리보기)이 먼저 끝난 뒤 시작
  }
  // 목록의 파일을 '_삭제됨' 하위폴더로 이동(소프트 삭제 — 복구 가능). readwrite 권한 필요
  var SS_TRASH='_삭제됨';
  function ssDirDelete(i){
    var x=ssDirFiles[i]; if(!x || !ssDirHandle) return;
    ssConfirm('「'+SS_TRASH+'」 폴더로 이동합니다 <span style="color:#9aa7b3">(복구 가능)</span><br><b style="word-break:break-all">'+ssHistEsc(x.name)+'</b>',
      function(){
        ssDirHandle.requestPermission({mode:'readwrite'}).then(function(p){
          if(p!=='granted'){ ssToast('삭제하려면 쓰기 권한이 필요합니다. [폴더 지정]으로 다시 선택하세요.'); return; }
          return ssMoveToTrash(x);
        }).catch(function(e){ ssToast('⚠️ 이동 실패: '+ssHistEsc(e&&e.message||'')); });
      }, {title:'🗑 파일 이동', yes:'이동'});
  }
  // 원본 읽기 → 대상 하위폴더에 쓰기 → 원본 제거 (= 이동). dest 없으면 _삭제됨
  function ssMoveToTrash(x, dest, icon){
    var dir=dest||SS_TRASH, ic=icon||'🗑';
    return x.handle.getFile().then(function(f){ return f.arrayBuffer(); }).then(function(buf){
      return ssDirHandle.getDirectoryHandle(dir, {create:true}).then(function(trash){
        return ssTrashName(trash, x.name).then(function(finalName){
          return trash.getFileHandle(finalName, {create:true}).then(function(fh){
            return fh.createWritable().then(function(w){ return w.write(buf).then(function(){ return w.close(); }); });
          });
        });
      });
    }).then(function(){
      return ssDirHandle.removeEntry(x.name);   // 원본 제거(복사본은 대상 폴더에 남음)
    }).then(function(){ ssToast(ic+' 「'+dir+'」 폴더로 이동: '+x.name); ssDirList(); })
      .catch(function(e){ ssToast('⚠️ 이동 실패: '+ssHistEsc(e&&e.message||'')); });
  }
  /* ══ 작성(대시보드 반영) 성공 → 그 엑셀을 상단 목록에서 치운다 (2026-07-27 사용자 지시) ══════
       "반영하면 위에서 없어지고 아래 이력에 최신으로 올라오게" — 이미 올린 파일이 목록에 남아
       또 올리는 일을 막는 것이 목적이다.
        ★브라우저는 지정 폴더의 <상위>(다운로드)로는 못 옮긴다 — 우리가 가진 건 지정 폴더 핸들뿐이고
          File System Access API 는 부모 디렉터리 접근을 주지 않는다. 그래서 지정 폴더 안의
          「_반영됨」 하위폴더로 옮긴다(파일은 그대로 남아 되찾을 수 있다).
        · 📄 파일 선택으로 연 폴더 밖 파일은 핸들이 없어 건너뛴다(조용히).
        · 쓰기 권한이 없으면 반영은 그대로 두고 이동만 못 했다고 알린다(제스처 없이 요청 불가).      */
  var SS_DONE='_반영됨';
  function ssArchiveApplied(fileName){
    if(!fileName || !ssDirHandle) return;
    var x=null;
    for(var k=0;k<ssDirFiles.length;k++){ if(ssDirFiles[k].name===fileName){ x=ssDirFiles[k]; break; } }
    if(!x) return;                                     // 폴더 밖 파일(📄 파일 선택) → 옮길 게 없다
    ssDirHandle.queryPermission({mode:'readwrite'}).then(function(p){
      if(p!=='granted'){ ssToast('반영은 끝났습니다. 다만 파일 이동은 <b>쓰기 권한</b>이 없어 못 했습니다 — 위쪽 <b>📂 폴더 지정</b>으로 폴더를 다시 골라 주세요.'); return; }
      return ssMoveToTrash(x, SS_DONE, '📦');          // 이동 후 ssDirList() 로 상단 목록 갱신
    }).catch(function(){});
  }
  // 대상 폴더에 같은 이름 있으면 시각 접미사 붙여 충돌 방지
  function ssTrashName(trash, name){
    return trash.getFileHandle(name).then(function(){
      var dot=name.lastIndexOf('.'), base=dot>0?name.slice(0,dot):name, ext=dot>0?name.slice(dot):'';
      return base+'_'+ssFmtTime(+new Date()).replace(/[^0-9]/g,'')+ext;
    }, function(){ return name; });
  }
  // 큰 파일도 그대로 수용(수가업로드처럼 대용량 가능). 파싱 중엔 "불러오는 중" 표시로 멈춘 듯 안 보이게
  function ssBusy(on, msg){
    var el=document.getElementById('ssBusyOv');
    if(on){
      if(!el){ el=document.createElement('div'); el.id='ssBusyOv';
        el.style.cssText='position:fixed;inset:0;z-index:99999;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.35)';
        el.innerHTML='<div style="background:#fff;padding:18px 26px;border-radius:10px;box-shadow:0 8px 30px rgba(0,0,0,.3);font-size:15px;font-weight:600;color:#137a6c;max-width:80vw;text-align:center">⏳ <span id="ssBusyMsg"></span></div>';
        document.body.appendChild(el);
      }
      document.getElementById('ssBusyMsg').textContent=msg||'불러오는 중…';
      el.style.display='flex';
    } else if(el){ el.style.display='none'; }
  }
  function ssDirOpen(i){
    var x=ssDirFiles[i]; if(!x) return;
    ssBusy(true,'엑셀 불러오는 중…');
    x.handle.getFile().then(function(f){ return f.arrayBuffer(); }).then(function(buf){ ssLoadWorkbookBuf(buf, x.name, true); }).catch(function(){ ssBusy(false); ssToast('⚠️ 파일 열기 실패'); });
  }
  // 모달 열릴 때 저장된 폴더 복원 + 목록 갱신
  function ssHistRefresh(){ ssDirRestore().then(function(){ ssDirList(); }); }

  /* ══ 좌측 하단 : 서버 업로드 이력 (기본=오늘 · 최신이 위) — 2026-07-27 사용자 요청 ═══════
       좌측을 위/아래 반반으로 나눠 위=폴더의 엑셀, 아래=서버(TBL_SHIPOUT_MST)에 실제로
       반영된 배치를 업로드 시각 최신순으로 보여준다. 기본은 '오늘 올린 것'(3일 전환 가능).
        · 엔드포인트는 업로드이력 화면(shipoutHist)과 같은 것을 재사용 → 서버 수정 없음
          /shipout/selectShipoutUploadHist.do  (배치 1건 = SHPOUT_DT+DLV_DT+DC_CD+JOB_SEQ 그룹)
        · ★그 SQL은 '출고일자' 범위만 걸 수 있고 '업로드 시각'으로는 못 거른다 → 출고일자 ±120일을
          읽어 화면에서 업로드 날짜로 거른다. 하루에 두 달 전 출고일자(예: 07-26에 출고 05-30)까지
          같이 올리는 일이 있어 창을 넉넉히 잡았다. 그보다 먼 자료는 목록에 안 뜬다(정확히 하려면
          User_SQL 에 UPLOAD_DTTM 조건 추가 필요 = 재배포).
        · 지금 펼쳐 둔 파일과 같은 파일명은 초록 강조 — 이미 올린 자료를 또 올리는 것을 막는다.
        · 줄을 누르면 그 파일을 다시 펼친다(지정 폴더에 남아 있을 때).                      */
  var ssUpHistDays=1;       // 1=오늘만(기본) / 3=최근 3일 (2026-07-27 사용자: 7일→3일)
  var ssUpHist=null;        // 조회 결과 캐시(모달 열 때·저장 후 1회)
  var ssUpHistView=[];      // 화면에 그린 순서(줄 클릭 → 인덱스로 되찾기)
  function ssUpHistSetDays(n){ ssUpHistDays=n; ssUpHistRender(); }   // 조회는 그대로 두고 화면에서만 거른다
  function ssUpHistYmd(shift){ var d=new Date(); d.setDate(d.getDate()+(shift||0)); return d.getFullYear()+'-'+ssPad(d.getMonth()+1)+'-'+ssPad(d.getDate()); }
  function ssUpHistMd(v){    // 'yyyymmdd' 또는 'yyyy-mm-dd' → 'MM-DD'
    var s=(''+(v==null?'':v)).replace(/-/g,'');
    return /^\d{8}$/.test(s) ? (s.slice(4,6)+'-'+s.slice(6,8)) : (s||'-');
  }
  function ssUpHistDayLab(d){
    var W=['일','월','화','수','목','금','토'];
    var m=/^(\d{4})-(\d{2})-(\d{2})$/.exec(d); if(!m) return d;
    var w=W[new Date(+m[1],+m[2]-1,+m[3]).getDay()];
    var tag = (d===ssUpHistYmd(0)) ? ' <span style="color:#137a6c;font-weight:700">오늘</span>'
            : (d===ssUpHistYmd(-1) ? ' <span style="color:#6b7a89">어제</span>' : '');
    return m[2]+'-'+m[3]+'('+w+')'+tag;
  }
  function ssUpHistLoad(){
    var box=document.getElementById('ssPvUpHist'); if(!box) return;
    box.innerHTML='<div style="padding:10px;color:#9aa7b3;font-size:13px">업로드 이력 불러오는 중…</div>';
    fetch(KONET_CTX+'/shipout/selectShipoutUploadHist.do', {
      method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin',
      body:'shpoutDtFrom='+encodeURIComponent(ssUpHistYmd(-120))+'&shpoutDtTo='+encodeURIComponent(ssUpHistYmd(120))
    })
    .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, status:res.status, t:t}; }); })
    .then(function(r){
      if(!r.ok){ box.innerHTML='<div style="padding:10px;color:#c0392b;font-size:13px">업로드 이력 조회 실패 (HTTP '+r.status+')</div>'; return; }
      var j; try{ j=JSON.parse(r.t); }catch(e){ box.innerHTML='<div style="padding:10px;color:#c0392b;font-size:13px">업로드 이력 응답형식 오류(로그인 만료일 수 있습니다)</div>'; return; }
      ssUpHist=(j&&j.data)||[];
      ssUpHistRender();
    })
    .catch(function(){ box.innerHTML='<div style="padding:10px;color:#c0392b;font-size:13px">업로드 이력 통신오류 — ↻ 로 다시 시도하세요.</div>'; });
  }
  function ssUpHistRender(){
    if(window.ssBackMsgUpd) ssBackMsgUpd();     // 이력이 늦게 도착해도 하단 알림이 맞게(모달 열자마자 파일이 펼쳐지는 경우)
    var box=document.getElementById('ssPvUpHist'); if(!box || ssUpHist==null) return;
    var only1=(ssUpHistDays===1);
    var lim=ssUpHistYmd(-(ssUpHistDays-1));                         // 오늘 포함 N일
    var rows=(ssUpHist||[]).filter(function(o){ var u=(''+(o.uploadDttm||'')).slice(0,10); return u && u>=lim; });
    rows.sort(function(a,b){ return (''+(b.uploadDttm||'')).localeCompare(''+(a.uploadDttm||'')); });   // 최근이 위
    // 머리글 — 제목·건수·기간 전환 링크
    var titEl=document.getElementById('ssPvUpHistTit'); if(titEl) titEl.textContent = only1 ? '오늘' : '최근 3일';
    var tabEl=document.getElementById('ssPvUpHistTab');
    if(tabEl) tabEl.innerHTML = only1
      ? '<span onclick="ssUpHistSetDays(3)" title="최근 3일치를 날짜별로 봅니다(오늘·어제·그저께)" style="cursor:pointer;text-decoration:underline">3일</span>'
      : '<span onclick="ssUpHistSetDays(1)" title="오늘 올린 것만 봅니다" style="cursor:pointer;text-decoration:underline">오늘만</span>';
    // ★한 번에 올린 것은 한 줄로 — 출고장 묶음 (2026-07-27 사용자 지시)
    var ups=ssUpHistPack(rows);
    var cntEl=document.getElementById('ssPvUpHistCnt');
    if(cntEl){ var tot=0; ups.forEach(function(g){ tot+=g.rowCnt; });
      cntEl.textContent = ups.length ? (ups.length+'회 · '+tot.toLocaleString()+'행') : ''; }
    if(!rows.length){
      ssUpHistView=[];
      box.innerHTML='<div style="padding:12px;color:#9aa7b3;font-size:13px;line-height:1.6">'
        +(only1?'오늘':'최근 3일 안에')+' 서버에 반영한<br>자료가 없습니다.<br>'
        +'<span style="color:#b6c0c9">파일을 열어 <b>✔ 작성</b>을 누르면 여기에 쌓입니다.'
        +(only1?'<br>지난 자료는 위 <b>3일</b>을 누르세요.':'')+'</span></div>';
      return;
    }
    ssUpHistView=[]; var out=[];
    if(only1){
      // 오늘만 — 날짜 머리글 없이 시각순으로 쭉 (같은 날이라 머리글이 군더더기)
      ups.forEach(function(g){ out.push(ssUpHistRowHtml(g, ssUpHistView.length)); ssUpHistView.push(g); });
    } else {
      // 업로드 날짜로 묶기 (ups 가 이미 내림차순이라 그룹 순서도 최신일부터)
      var days={}, order=[];
      ups.forEach(function(g){ if(!days[g.day]){ days[g.day]=[]; order.push(g.day); } days[g.day].push(g); });
      order.forEach(function(d){
        var gs=days[d], cnt=0; gs.forEach(function(g){ cnt+=g.rowCnt; });
        out.push('<div style="display:flex;align-items:center;gap:6px;padding:4px 9px;background:#eef4f3;border-bottom:1px solid #e2ebe8;font-size:12.5px;position:sticky;top:0">'
          +'<span style="flex:1;font-weight:700;color:#37475a">'+ssUpHistDayLab(d)+'</span>'
          +'<span style="color:#9aa7b3">'+gs.length+'회 · '+cnt.toLocaleString()+'행</span></div>');
        gs.forEach(function(g){ out.push(ssUpHistRowHtml(g, ssUpHistView.length)); ssUpHistView.push(g); });
      });
    }
    box.innerHTML=out.join('');
  }
  /* 배치(출고장×납기일자×버전) → '업로드 1회' 로 묶기.
       발주현황표 한 장에 물류센터 7곳이 들어 있어 저장하면 배치가 출고장별로 갈린다.
       그대로 늘어놓으면 한 번 올린 것이 7줄(7일치 605줄)이 되어 읽을 수 없다.
       묶음키 = 파일명 + 업로드시각(분). 같은 분에 다른 파일을 올렸으면 파일별로 나뉜다.  */
  function ssUpHistPack(rows){
    var map={}, order=[];
    rows.forEach(function(o){
      var up=(''+(o.uploadDttm||''));
      var file=(''+(o.srcFile||'')).trim();
      var key=file+'|'+up.slice(0,16);
      var g=map[key];
      if(!g){ g={ file:file, up:up, day:up.slice(0,10), hm:up.slice(11,16), user:(''+(o.regUser||'')).trim(),
                  n:0, nHist:0, rowCnt:0, qtySum:0, dcs:[], _seen:{}, dcRow:{}, sdMin:'', sdMax:'' };
              map[key]=g; order.push(g); }
      var dc=konetDcShort(o.dcNm||'')||(''+(o.dcCd||'')).trim()||'미기재';   // '평택물류센터'→'평택'
      if(!g._seen[dc]){ g._seen[dc]=1; g.dcs.push(dc); }
      g.dcRow[dc]=(g.dcRow[dc]||0)+(+o.rowCnt||0);
      g.n++; g.rowCnt+=(+o.rowCnt||0); g.qtySum+=(+o.qtySum||0);
      if((''+(o.actionYn||'')).toUpperCase()==='N') g.nHist++;
      var sd=(''+(o.shpoutDt||'')).replace(/-/g,'');
      if(sd){ if(!g.sdMin||sd<g.sdMin) g.sdMin=sd; if(!g.sdMax||sd>g.sdMax) g.sdMax=sd; }
      if(up>g.up) g.up=up;
    });
    return order;   // rows 가 업로드시각 내림차순이라 그룹 순서도 최신부터
  }
  function ssUpHistRowHtml(g, i){
    var cur = !!(ssPvName && g.file===ssPvName);                    // 지금 펼쳐 둔 파일
    var dcTxt = g.dcs.length ? (g.dcs.length+'곳 · '+g.dcs.join('·')) : '출고장 미기재';
    var sdTxt = g.sdMin ? (g.sdMin===g.sdMax ? ssUpHistMd(g.sdMin) : (ssUpHistMd(g.sdMin)+'~'+ssUpHistMd(g.sdMax).slice(3))) : '-';
    var histTag = g.nHist===0 ? '' : (g.nHist===g.n ? '이력' : '일부 이력');
    var dcDetail = g.dcs.map(function(d){ return d+' '+(g.dcRow[d]||0); }).join(' · ');
    return '<div onclick="ssUpHistPick('+i+')" title="'+ssHistEsc(g.file||'(파일명 없음)')+'&#10;업로드 '+ssHistEsc(g.up)+(g.user?(' · '+ssHistEsc(g.user)):'')
      +'&#10;출고장 '+ssHistEsc(dcDetail)+' (행)'
      +'&#10;출고일자 '+sdTxt+' · 합계 '+g.rowCnt.toLocaleString()+'행 · 수량 '+g.qtySum.toLocaleString()
      +(histTag?('&#10;※ '+(g.nHist===g.n?'이 업로드는 뒤에 올린 자료로 덮여 이력으로 남았습니다':'일부 출고장이 뒤에 올린 자료로 덮였습니다')):'')
      +'&#10;클릭하면 이 파일을 다시 펼칩니다(지정 폴더에 있을 때)" '
      +'style="padding:5px 9px 6px;border-bottom:1px solid #eef3f1;cursor:pointer;font-size:12.5px'+(cur?';background:#e7f3ef':'')+'">'
      +'<div style="display:flex;align-items:center;gap:5px">'
        +'<span style="flex:0 0 auto;color:#9aa7b3">'+g.hm+'</span>'
        +'<span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-weight:700;color:'+(cur?'#137a6c':'#37475a')+'">'+ssHistEsc(g.file||'(파일명 없음)')+'</span>'
        +(histTag?'<span style="flex:0 0 auto;color:#9aa7b3;border:1px solid #e0e6ea;border-radius:3px;padding:0 3px;font-size:11px">'+histTag+'</span>':'')
        +'<span style="flex:0 0 auto;color:#6b7a89"><b>'+g.rowCnt.toLocaleString()+'</b>행</span>'
      +'</div>'
      +'<div style="display:flex;align-items:center;gap:5px;color:#9aa7b3;font-size:11.5px;margin-top:1px">'
        +'<span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">출고장 '+ssHistEsc(dcTxt)+'</span>'
        +'<span style="flex:0 0 auto">출고 '+sdTxt+'</span>'
      +'</div></div>';
  }
  // 이력 줄 클릭 → 같은 이름의 파일이 지정 폴더에 있으면 우측에 다시 펼친다
  function ssUpHistPick(i){
    var g=ssUpHistView[i]; if(!g) return;
    var file=(''+(g.file||'')).trim();
    if(!file){ ssToast('이 업로드에는 파일명이 기록되어 있지 않습니다.'); return; }
    for(var k=0;k<ssDirFiles.length;k++){ if(ssDirFiles[k].name===file){ ssDirOpen(k); return; } }
    ssToast('📄 <b>'+ssHistEsc(file)+'</b> — 지정 폴더에 없습니다<br><span style="font-size:11px">이미 옮겼거나 다른 PC에서 올린 자료입니다.</span>');
  }

  /* ══ 역순 업로드 알림 — 올리려는 자료가 '마지막에 올린 자료'보다 이전이면 알린다 (2026-07-27 사용자 요청) ══
       · ★막지 않는다. 알리고 그대로 진행한다 — 지난 날짜를 뒤늦게 올리는 정상 업무가 있다.
       · 비교기준 = 출고일자(SHPOUT_DT). '마지막에 올린 자료' = ssUpHist 중 업로드시각이 가장 늦은 묶음
         (묶음키는 목록과 같은 ssUpHistPack = 파일명+업로드시각(분) → 한 번에 올린 7개 출고장이 한 건).
       · ssUpHist 는 모달 열 때 1회 조회분(출고일자 ±120일). 아직 안 왔거나 창 밖이면 조용히 넘어간다(헛경고 방지). */
  function ssBackNorm(v){ var s=(''+(v==null?'':v)).replace(/-/g,''); return /^\d{8}$/.test(s)?s:''; }
  function ssLastUpGrp(){
    var rows=(ssUpHist||[]).filter(function(o){ return (''+(o.uploadDttm||'')).length>=10; });
    if(!rows.length) return null;
    rows=rows.slice().sort(function(a,b){ return (''+(b.uploadDttm||'')).localeCompare(''+(a.uploadDttm||'')); });
    var ups=ssUpHistPack(rows);
    return ups.length ? ups[0] : null;     // 업로드시각 내림차순이라 맨 앞 = 마지막에 올린 묶음
  }
  // null = 알릴 것 없음 / {cur,prev,g} = 이전 자료
  function ssBackChk(shpDt){
    var cur=ssBackNorm(shpDt); if(!cur) return null;
    var g=ssLastUpGrp(); if(!g || !g.sdMax) return null;
    if(cur>=g.sdMax) return null;
    return { cur:cur, prev:g.sdMax, g:g };
  }
  function ssBackTxt(c){
    return '이전 자료입니다 — 마지막 업로드(<b>'+ssHistEsc((c.g.day||'').slice(5))+' '+ssHistEsc(c.g.hm||'')+'</b> · '
         + ssHistEsc(c.g.file||'파일명 없음')+')의 출고일자 <b>'+ssUpHistMd(c.prev)+'</b> 보다 <b>'+ssUpHistMd(c.cur)+'</b> 가 이전입니다.';
  }
  // 깜박임 다시 시작 — 클래스를 뗐다 붙이면 애니메이션이 처음부터 돈다(reflow 강제 필요)
  function ssBlinkOn(el){ if(!el) return; el.classList.remove('ss-blink'); void el.offsetWidth; el.classList.add('ss-blink'); }
  // 미리보기 하단 알림 — 파일을 펼쳤을 때·출고일자를 고쳤을 때·이력이 늦게 도착했을 때 갱신
  function ssBackMsgUpd(){
    var el=document.getElementById('ssPvBackMsg'); if(!el) return;
    var dt=document.getElementById('ssPvShpoutDt');
    var c=(ssPvCur&&ssPvCur.map) ? ssBackChk((dt&&dt.value)||'') : null;
    if(!c){ el.style.display='none'; el.innerHTML=''; el.classList.remove('ss-blink'); return; }
    var h='⚠️ '+ssBackTxt(c)+' <span style="font-weight:400;color:#8a6b6b">— 그대로 진행할 수 있습니다</span>';
    var same=(el.innerHTML===h && el.style.display!=='none');
    el.style.display=''; el.innerHTML=h;
    if(!same) ssBlinkOn(el);        // 내용이 바뀔 때만 다시 깜박(이력 재렌더마다 재시작 방지)
  }
  // 반영 확인창 안의 알림 — 확인창에서 출고일자를 고치면 즉시 다시 판정한다
  function ssConfirmBackUpd(){
    var box=document.getElementById('ssConfirmBack'); if(!box) return;
    var dt=document.getElementById('ssConfirmShpDt');
    var c=ssBackChk((dt&&dt.value)||'');
    var h = c ? ('<div class="ss-blink" style="margin-top:12px;padding:9px 11px;border:1px solid #f3c9c3;background:#fff6f5;border-radius:6px;'
        +'font-size:12.5px;color:#c0392b;font-weight:700;line-height:1.55;text-align:left">⚠️ '+ssBackTxt(c)
        +'<br><span style="color:#8a6b6b;font-weight:400">그래도 반영하려면 <b>반영</b>을 누르세요 — 막지 않습니다.</span></div>') : '';
    if(box.innerHTML!==h) box.innerHTML=h;   // 같은 내용이면 그대로 둔다(깜박임이 처음부터 다시 돌지 않게)
  }

  // ArrayBuffer(엑셀) → 미리보기 모달에 로드 (수동선택·폴더선택 공용). 이후 작성/저장은 기존 ssPvApply 재사용
  /* quiet=true : <미리보기 표를 그리지 않고> 목록에만 담는다 (2026-08-28 속도 개선).
       여러 개를 한꺼번에 고르면 파일마다 ssPvRender 가 도는데, 그 함수는 최대 2000행×40열 표를
       통째로 다시 그린다 — 27개면 그 무거운 렌더가 27번 돌아 수십 초가 걸렸다.
       ⇒ 담는 동안은 시트를 읽어 <칸 매핑만> 하고, 표는 마지막에 한 번만 그린다(ssUpload). */
  /* ★done 은 <엑셀 파싱까지 끝난 뒤> 부른다 (2026-08-28 「27개 올렸는데 23개 표시됨」의 원인).
       이 함수는 setTimeout + ssReadXlsx 로 <비동기>다. 종전에는 부르는 쪽(ssUpload)이 파일을 읽자마자
       다음으로 넘어가, 마지막 몇 개가 <아직 파싱 중인 상태>에서 목록을 그려 그만큼 빠져 보였다.
       ⇒ 부르는 쪽은 done 을 받고 나서 다음 파일로 간다. ok=false 면 그 파일은 담기지 못한 것이다. */
  function ssLoadWorkbookBuf(buf, fileName, skipHist, quiet, done){
    function _fin(ok){ ssBusy(false); if(typeof done==='function') done(!!ok, fileName); }
    if(typeof XLSX==='undefined'){ ssToast('⚠️ 엑셀 파서를 불러오지 못했습니다(인터넷 필요).'); _fin(false); return; }
    ssPvName=fileName;
    ssBusy(true,'엑셀 불러오는 중… ('+fileName+')');
    // 스피너를 먼저 화면에 그린 뒤 무거운 동기 파싱 실행(대용량도 멈춘 듯 안 보이게)
    setTimeout(function(){
    ssReadXlsx(buf, function(wb){
    var _ok=true;
    try{
      ssPvListAdd(wb, fileName, quiet);   // 목록에 담기(quiet 면 표는 안 그린다)
      ssPvOpen(true);
      if(!quiet){
        ssHistRenderList();   // 현재 파일 강조 갱신(폴더 목록)
        ssUpHistRender();     // 현재 파일 강조 갱신(업로드 이력 — 이미 올린 파일인지 바로 보이게)
      }
    }catch(err){ _ok=false; ssToast('⚠️ 엑셀 처리 오류: '+ssEscHtml(fileName)+' — '+err.message); }
    _fin(_ok);
    }, function(err){ ssToast('⚠️ 엑셀 처리 오류: '+ssEscHtml(fileName)+' — '+err.message); _fin(false); });
    }, quiet ? 0 : 30);
  }

  // 수동 파일 선택(<input type=file>) — 폴더 접근이 안 되는 환경용 fallback
  function ssUpload(input){
    /* 여러 개 고를 수 있다 (2026-08-28) — 하나씩 <순서대로> 읽어 목록에 담는다.
       ⚠동시에 읽으면 안 된다 : ssLoadWorkbookBuf 가 시트 select·미리보기 같은 공용 화면을 건드리고
         ssPvCur 로 스캔하므로, 겹치면 뒤 파일의 값이 앞 파일 것으로 섞인다. */
    var fs=input.files; if(!fs || !fs.length) return;
    var list=[].slice.call(fs), k=0, n=list.length, before=ssPvList.length, fail=[];
    (function next(){
      if(k>=n){
        input.value='';
        /* ★미리보기 표는 <맨 마지막에 한 번만> 그린다 (2026-08-28 속도 개선) —
             담는 동안은 quiet 로 값만 읽었으므로, 여기서 마지막 파일을 펼쳐 화면을 맞춘다.
             ssPvSelect 안에서 자동배정·출고일자·목록 다시 그리기가 함께 돈다.
           ★여기까지 오면 <모든 파일의 파싱이 끝나 있다> — done 을 받고 넘어왔기 때문(아래 onload).
             종전에는 파일을 읽자마자 넘어가 마지막 몇 개가 목록에서 빠져 보였다(27개 중 23개). */
        if(ssPvList.length) ssPvSelect(ssPvList.length-1);
        ssBusy(false);
        /* 몇 개가 담겼는지 반드시 알린다 — 조용히 빠지면 그대로 반영해 버린다 */
        var added=ssPvList.length-before;
        if(fail.length){
          ssToast('⚠️ <b>'+n+'개 중 '+added+'개</b>만 담겼습니다 — 실패 '+fail.length+'개<br>'
                + '<span style="font-size:12px">'+fail.slice(0,5).map(ssEscHtml).join(', ')
                + (fail.length>5?(' 외 '+(fail.length-5)+'개'):'')+'</span>');
        } else if(n>1){
          ssToast('📄 <b>'+added+'개</b> 담았습니다.');
        }
        return;
      }
      var f=list[k++];
      ssBusy(true,'파일 읽는 중… ('+f.name+(n>1?(' · '+k+'/'+n):'')+')');
      var rd=new FileReader();
      // ★파싱이 끝난 뒤(done) 다음 파일로 — 겹쳐 돌리면 마지막 몇 개가 목록에 안 들어간다
      rd.onload=function(e){
        ssLoadWorkbookBuf(e.target.result, f.name, false, true, function(ok, nm){
          if(!ok) fail.push(nm);
          next();
        });
      };
      rd.onerror=function(){ fail.push(f.name); ssToast('⚠️ 파일 읽기 실패 — '+ssEscHtml(f.name)); next(); };
      rd.readAsArrayBuffer(f);
    })();
  }

  // ── 매출금액 업로드 (발주현황표 업로드와 동일 UX: 파일선택 → 미리보기 모달 → 작성/반영)
  //   매입단가 엑셀(품목코드·입고일자·입고량·단가·매입금액) → 품목코드별 매출액(매입금액 합)
  var ssSalesPvWb=null, ssSalesPvName='', ssSalesPvCur=null;

  function ssSalesUpload(input){
    var f=input.files && input.files[0]; if(!f) return;
    if(typeof XLSX==='undefined'){ ssToast('⚠️ 엑셀 파서를 불러오지 못했습니다(인터넷 필요).'); input.value=''; return; }
    ssSalesPvName=f.name;
    var rd=new FileReader();
    rd.onload=function(e){
      ssReadXlsx(e.target.result, function(wb){
      try{
        ssSalesPvWb=wb;
        var names=ssSalesPvWb.SheetNames||[];
        document.getElementById('ssSalesPvFile').textContent=f.name;
        var sel=document.getElementById('ssSalesPvSheet');
        sel.innerHTML=names.map(function(n,i){ return '<option value="'+i+'">'+n+'</option>'; }).join('');
        sel.value='0';
        document.getElementById('ssSalesPvSheetWrap').style.display = names.length>1 ? '' : 'none';
        ssSalesPvRender();
        ssSalesPvOpen(true);
      }catch(err){ ssToast('⚠️ 엑셀 처리 오류: '+err.message); }
      }, function(err){ ssToast('⚠️ 엑셀 처리 오류: '+err.message); });
      input.value='';
    };
    rd.readAsArrayBuffer(f);
  }
  function ssSalesPvOpen(show){ document.getElementById('ssSalesPvOverlay').classList.toggle('on', !!show); }

  // 선택 시트의 2차원 배열
  function ssSalesPvAoa(){
    var idx=+(document.getElementById('ssSalesPvSheet').value||0);
    var ws=ssSalesPvWb.Sheets[ssSalesPvWb.SheetNames[idx]];
    return ws ? XLSX.utils.sheet_to_json(ws,{header:1,defval:''}) : [];
  }

  // 매입단가 엑셀 컬럼 자동 인식 (단일행 헤더)
  function ssSalesMapCols(aoa){
    function findIn(arr,name){ for(var k=0;k<arr.length;k++){ if((''+arr[k]).trim()===name) return k; } return -1; }
    for(var i=0;i<Math.min(aoa.length,8);i++){
      var h=(aoa[i]||[]).map(function(s){return (''+s).trim();});
      var cCode=findIn(h,'품목코드'), cDate=findIn(h,'입고일자');
      var cAmt=findIn(h,'매입금액'), cPrice=findIn(h,'단가'), cInQty=findIn(h,'입고량');
      if(cCode>=0 && (cAmt>=0 || cPrice>=0)){
        return { h:i, cCode:cCode, cName:findIn(h,'품목명'), cDate:cDate, cAmt:cAmt, cPrice:cPrice, cInQty:cInQty };
      }
    }
    return null;
  }

  // 추출: 품목코드별 매출액(매입금액 합) — 금액 = 매입금액(없으면 입고량×단가)
  function ssSalesExtract(aoa,m){
    var map={}, cnt=0, sum=0, dset={};
    for(var r=m.h+1; r<aoa.length; r++){
      var row=aoa[r]||[];
      var code=(''+(m.cCode>=0?row[m.cCode]:'')).trim(); if(!code) continue;
      var amt=m.cAmt>=0 ? (+(''+(row[m.cAmt]||'')).replace(/[^0-9.\-]/g,'')||0) : 0;
      if(!amt && m.cPrice>=0){
        var price=+(''+(row[m.cPrice]||'')).replace(/[^0-9.\-]/g,'')||0;
        var inq=m.cInQty>=0 ? (+(''+(row[m.cInQty]||'')).replace(/[^0-9.\-]/g,'')||0) : 1;
        amt=price*(inq||1);
      }
      if(!amt) continue;
      map[code]=(map[code]||0)+amt; cnt++; sum+=amt;
      var d=m.cDate>=0?ssFmtDate(row[m.cDate]):''; if(d) dset[d]=1;
    }
    return { map:map, cnt:cnt, sum:sum, dates:Object.keys(dset).sort() };
  }

  // 미리보기 렌더 (엑셀 내용 그대로 + 인식컬럼 하이라이트) — 발주현황표 미리보기와 동일 스타일
  function ssSalesPvRender(){
    var aoa=ssSalesPvAoa();
    var m=ssSalesMapCols(aoa);
    ssSalesPvCur={aoa:aoa, map:m};
    var info=document.getElementById('ssSalesPvInfo');
    var btn=document.getElementById('ssSalesPvApplyBtn');
    var hlCols={};
    if(m){
      [m.cCode,m.cName,m.cDate,m.cInQty,m.cPrice,m.cAmt].forEach(function(c){ if(c>=0) hlCols[c]=1; });
      var ex=ssSalesExtract(aoa,m);
      info.className='ss-pvinfo';
      info.innerHTML='✅ 인식 완료 — <span class="tag">품목코드</span>'
        + (m.cDate>=0?'<span class="tag">입고일자</span>':'')
        + (m.cInQty>=0?'<span class="tag">입고량</span>':'')
        + (m.cPrice>=0?'<span class="tag">단가</span>':'')
        + (m.cAmt>=0?'<span class="tag">매입금액</span>':'')
        + ' · 품목 <b>'+Object.keys(ex.map).length+'</b>종 · 매출액 합 <b>'+ssNum(ex.sum)+'</b>원 (노란 칸이 반영 대상)';
      btn.removeAttribute('disabled'); btn.style.opacity='1';
    } else {
      info.className='ss-pvinfo warn';
      info.innerHTML='⚠️ 매입단가 형식이 아닙니다 — 헤더에 <b>품목코드</b> 와 <b>매입금액(또는 단가)</b> 이 있어야 합니다. 시트를 바꿔 보세요.';
      btn.setAttribute('disabled','disabled'); btn.style.opacity='.5';
    }
    var maxR=Math.min(aoa.length,30), maxC=0;
    for(var i=0;i<maxR;i++) maxC=Math.max(maxC,(aoa[i]||[]).length);
    maxC=Math.min(maxC,40);
    var html='';
    for(var r=0;r<maxR;r++){
      var isHdr = m && (r===m.h);
      html+= isHdr ? '<tr class="hdr">' : '<tr>';
      html+='<td class="rn">'+(r+1)+'</td>';
      for(var c=0;c<maxC;c++){
        var v=ssCellDisp(aoa[r]&&aoa[r][c]);
        html+='<td'+(hlCols[c]?' class="hl"':'')+' title="'+v.replace(/"/g,'&quot;')+'">'+v+'</td>';
      }
      html+='</tr>';
    }
    if(aoa.length>30) html+='<tr><td class="rn">…</td><td colspan="'+maxC+'" style="color:#9aa7b3">이하 '+(aoa.length-30)+'행 생략 (작성 시 전체 반영)</td></tr>';
    document.getElementById('ssSalesPvTbl').innerHTML=html;
  }

  // 작성(반영): 확인 메시지 후 실행
  function ssSalesPvApply(){
    if(!ssSalesPvCur || !ssSalesPvCur.map){ ssToast('⚠️ 인식 가능한 매입단가 표가 아닙니다.'); return; }
    var ex=ssSalesExtract(ssSalesPvCur.aoa, ssSalesPvCur.map);
    if(!ex.cnt){ ssToast('⚠️ 매출금액 데이터 행이 없습니다.'); return; }
    var sheetNm=ssSalesPvWb.SheetNames[+(document.getElementById('ssSalesPvSheet').value||0)];
    var items=Object.keys(ex.map).length;
    ssConfirm('파일 <b>'+ssSalesPvName+'</b> · 시트 "<b>'+sheetNm+'</b>"<br>품목 <b style="color:#137a6c">'+items+'</b>종 · 매출액 합 <b style="color:#137a6c">'+ssNum(ex.sum)+'</b>원을 출고현황표에 반영하시겠습니까?'
      +'<br><br><span style="color:#b3760f">※ 품목코드 기준으로 매칭되어 ‘매출액’ 행에 표시됩니다. 기존 매출금액은 이 파일로 교체됩니다.</span>',
      function(){
        ssSalesMap=ex.map; ssSalesCnt=ex.cnt;
        ssSalesSrc=ssSalesPvName+' · 품목 '+items+'종 · '+ssNum(ex.sum)+'원'+(ex.dates.length?(' · 입고일자 '+ex.dates[0]+(ex.dates.length>1?(' ~ '+ex.dates[ex.dates.length-1]):'')):'');
        ssSalesPvOpen(false);
        ssRender(); ssFlash();
        ssToast('💰 <b>'+ssSalesPvName+'</b> · 시트["'+sheetNm+'"] — 품목 '+items+'종 · 매출액 '+ssNum(ex.sum)+'원 <b>반영</b> 완료');
      });
  }

  // ── 매입금액 업로드 (매출금액 업로드와 동일 UX — 엑셀은 추후 제공) → 품목코드별 매입액
  var ssCostPvWb=null, ssCostPvName='', ssCostPvCur=null;
  function ssCostUpload(input){
    var f=input.files && input.files[0]; if(!f) return;
    if(typeof XLSX==='undefined'){ ssToast('⚠️ 엑셀 파서를 불러오지 못했습니다(인터넷 필요).'); input.value=''; return; }
    ssCostPvName=f.name;
    var rd=new FileReader();
    rd.onload=function(e){
      ssReadXlsx(e.target.result, function(wb){
      try{
        ssCostPvWb=wb;
        var names=ssCostPvWb.SheetNames||[];
        document.getElementById('ssCostPvFile').textContent=f.name;
        var sel=document.getElementById('ssCostPvSheet');
        sel.innerHTML=names.map(function(n,i){ return '<option value="'+i+'">'+n+'</option>'; }).join('');
        sel.value='0';
        document.getElementById('ssCostPvSheetWrap').style.display = names.length>1 ? '' : 'none';
        ssCostPvRender();
        ssCostPvOpen(true);
      }catch(err){ ssToast('⚠️ 엑셀 처리 오류: '+err.message); }
      }, function(err){ ssToast('⚠️ 엑셀 처리 오류: '+err.message); });
      input.value='';
    };
    rd.readAsArrayBuffer(f);
  }
  function ssCostPvOpen(show){ document.getElementById('ssCostPvOverlay').classList.toggle('on', !!show); }
  function ssCostPvAoa(){
    var idx=+(document.getElementById('ssCostPvSheet').value||0);
    var ws=ssCostPvWb.Sheets[ssCostPvWb.SheetNames[idx]];
    return ws ? XLSX.utils.sheet_to_json(ws,{header:1,defval:''}) : [];
  }
  function ssCostPvRender(){
    var aoa=ssCostPvAoa();
    var m=ssSalesMapCols(aoa);   // 동일 컬럼 인식(품목코드·매입금액/단가)
    ssCostPvCur={aoa:aoa, map:m};
    var info=document.getElementById('ssCostPvInfo');
    var btn=document.getElementById('ssCostPvApplyBtn');
    var hlCols={};
    if(m){
      [m.cCode,m.cName,m.cDate,m.cInQty,m.cPrice,m.cAmt].forEach(function(c){ if(c>=0) hlCols[c]=1; });
      var ex=ssSalesExtract(aoa,m);
      info.className='ss-pvinfo';
      info.innerHTML='✅ 인식 완료 — <span class="tag">품목코드</span>'
        + (m.cInQty>=0?'<span class="tag">입고량</span>':'')
        + (m.cPrice>=0?'<span class="tag">단가</span>':'')
        + (m.cAmt>=0?'<span class="tag">매입금액</span>':'')
        + ' · 품목 <b>'+Object.keys(ex.map).length+'</b>종 · 매입액 합 <b>'+ssNum(ex.sum)+'</b>원 (노란 칸이 반영 대상)';
      btn.removeAttribute('disabled'); btn.style.opacity='1';
    } else {
      info.className='ss-pvinfo warn';
      info.innerHTML='⚠️ 매입금액 형식이 아닙니다 — 헤더에 <b>품목코드</b> 와 <b>매입금액(또는 단가)</b> 이 있어야 합니다. 시트를 바꿔 보세요.';
      btn.setAttribute('disabled','disabled'); btn.style.opacity='.5';
    }
    var maxR=Math.min(aoa.length,30), maxC=0;
    for(var i=0;i<maxR;i++) maxC=Math.max(maxC,(aoa[i]||[]).length);
    maxC=Math.min(maxC,40);
    var html='';
    for(var r=0;r<maxR;r++){
      var isHdr = m && (r===m.h);
      html+= isHdr ? '<tr class="hdr">' : '<tr>';
      html+='<td class="rn">'+(r+1)+'</td>';
      for(var c=0;c<maxC;c++){
        var v=ssCellDisp(aoa[r]&&aoa[r][c]);
        html+='<td'+(hlCols[c]?' class="hl"':'')+' title="'+v.replace(/"/g,'&quot;')+'">'+v+'</td>';
      }
      html+='</tr>';
    }
    if(aoa.length>30) html+='<tr><td class="rn">…</td><td colspan="'+maxC+'" style="color:#9aa7b3">이하 '+(aoa.length-30)+'행 생략 (작성 시 전체 반영)</td></tr>';
    document.getElementById('ssCostPvTbl').innerHTML=html;
  }
  function ssCostPvApply(){
    if(!ssCostPvCur || !ssCostPvCur.map){ ssToast('⚠️ 인식 가능한 매입금액 표가 아닙니다.'); return; }
    var ex=ssSalesExtract(ssCostPvCur.aoa, ssCostPvCur.map);
    if(!ex.cnt){ ssToast('⚠️ 매입금액 데이터 행이 없습니다.'); return; }
    var sheetNm=ssCostPvWb.SheetNames[+(document.getElementById('ssCostPvSheet').value||0)];
    var items=Object.keys(ex.map).length;
    ssConfirm('파일 <b>'+ssCostPvName+'</b> · 시트 "<b>'+sheetNm+'</b>"<br>품목 <b style="color:#137a6c">'+items+'</b>종 · 매입액 합 <b style="color:#137a6c">'+ssNum(ex.sum)+'</b>원을 출고현황표에 반영하시겠습니까?'
      +'<br><br><span style="color:#b3760f">※ 품목코드 기준으로 ‘매입액’ 행에 표시되고 마진(매출−매입)이 자동 계산됩니다. 기존 매입금액은 이 파일로 교체됩니다.</span>',
      function(){
        ssCostMap=ex.map; ssCostCnt=ex.cnt;
        ssCostSrc=ssCostPvName+' · 품목 '+items+'종 · '+ssNum(ex.sum)+'원';
        ssCostPvOpen(false);
        ssRender(); ssFlash();
        ssToast('🧾 <b>'+ssCostPvName+'</b> · 시트["'+sheetNm+'"] — 품목 '+items+'종 · 매입액 '+ssNum(ex.sum)+'원 <b>반영</b> 완료');
      });
  }

  // 선택 시트의 2차원 배열
  function ssPvAoa(){
    var idx=+(document.getElementById('ssPvSheet').value||0);
    var ws=ssPvWb.Sheets[ssPvWb.SheetNames[idx]];
    return ws ? XLSX.utils.sheet_to_json(ws,{header:1,defval:''}) : [];
  }

  /* ── 출고일자 규칙 (2026-07-29 사용자 확정) ──────────────────────────────────
       ★출고장에 상관없이 <엑셀의 납기일자를 그대로> 출고일자(SHPOUT_DT)로 쓴다.
         프리뷰 하단 '출고일자' 칸이 그 값이고(수정 가능), 전 행이 그 하나의 날짜로 저장된다.
       [이력] 2026-07-26~07-28 에는 <김해·제주 = 납기일자 2일 전>(조기출고) 예외가 있었으나
         사용자 요청으로 제거했다(ssIsEarlyZone/ssShiftYmd/ssRowShpoutDt/_ssShpOverride 삭제).
         그 기간에 올린 자료에는 2일 당겨진 출고일자가 남아 있다 — 다시 올리면 엑셀 날짜로 대체된다.
         예외를 되살리자는 얘기가 나오면 이 이력부터 확인할 것.                                */

  // 컬럼 자동 인식 — 매핑화면 없이 내부 처리
  //  · (신규) 코네트 발주현황표: 단일 헤더행. 출고장=물류센터명, 사업장=품목명 () 접두,
  //    품목코드=품목코드, 출고량=현 발주
  //  · (기존) 2행 헤더 발주현황표: 출고장=존, 수량=수량
  /* ★가마감 / 현 발주 — 같은 이름의 칸이 두 벌 (2026-08-30 사용자 확정)
       발주현황표 헤더는 2줄이고, 2행에 <입고장·존·버스번호·RT순번·수량·배송구분·특기사항> 이
       ①가마감 ②현 발주 두 번 나온다(1행의 묶음 머리글로 갈린다).
       ★규칙 = 현 발주 우선, 그 칸이 비어 있으면 가마감으로 폴백.
         현 발주가 최종 확정본이고 가마감은 그 전 스냅샷이라, 가마감을 안 탄 행은 그 칸이 통째로 비어 있다
         (직송 행이 그렇다 — 종전에는 첫 칸=가마감만 읽어 <수량 0 · 존 빈값> 으로 들어갔다).
       ⚠칸을 '두 번째 것' 으로 세지 않는다 — 1행의 '가마감'/'현 발주' 위치로 가른다.
         묶음 머리글을 못 찾을 때만 (두 번 나오면 뒷것) 으로 물러선다.                       */
  function ssDupIdx(r1, r2, name){
    var gCur=-1, gTmp=-1;
    for(var k=0;k<r1.length;k++){
      var s=(''+r1[k]).replace(/\s/g,'');
      if(gCur<0 && (s==='현발주')) gCur=k;
      if(gTmp<0 && (s==='가마감')) gTmp=k;
    }
    var hit=[];
    for(var k=0;k<r2.length;k++){ if((''+r2[k]).trim()===name) hit.push(k); }
    if(!hit.length)     return { cur:-1,     tmp:-1 };
    if(hit.length===1)  return { cur:hit[0], tmp:-1 };
    if(gCur>=0){
      var cur=-1, tmp=-1;
      for(var i=0;i<hit.length;i++){
        if(hit[i]>=gCur){ if(cur<0) cur=hit[i]; }
        else if(gTmp<0 || hit[i]>=gTmp) tmp=hit[i];
      }
      if(cur>=0) return { cur:cur, tmp:tmp };
    }
    return { cur:hit[hit.length-1], tmp:hit[hit.length-2] };   // 묶음 머리글 없음 — 뒷것을 현 발주로
  }
  /* 현 발주 칸(c1)이 비었으면 가마감 칸(c2)으로 — 두 파서(미리보기·DB저장)가 같이 쓴다.
     ⚠'0' 은 비어 있는 것이 아니다 — 빈 문자열일 때만 폴백한다.                        */
  function ssDupVal(row, c1, c2){
    var v=(c1>=0)?row[c1]:'';
    if((''+(v==null?'':v)).trim()==='' && c2>=0) v=row[c2];
    return (v==null)?'':v;
  }
  var SS_ALLOW_NO_DC=false;   /* 물류센터 칸 없는 예전 양식 허용 여부 (2026-11-24 꺼 둠) */
  function ssMapCols(aoa){
    function findEq(arr,name){ for(var k=0;k<arr.length;k++){ if((''+arr[k]).trim()===name) return k; } return -1; }
    // ── (신규) 코네트 발주현황표(출고장): 헤더 2줄
    //    1행=물류센터명/품목명/품목코드/사업장명 , 2행=입고장/존/수량
    //    · 출고장 = 물류센터명 + 입고장(1~4)  예) 평택물류센터1
    //    · 사업장 = 품목명의 () 접두 , 품목명 = () 뒤 , 출고량 = 수량
    for(var i=0;i<Math.min(aoa.length,8);i++){
      var r1=(aoa[i]||[]).map(function(c){return (''+c).trim();});
      if(findEq(r1,'물류센터명')>=0 && findEq(r1,'품목명')>=0){
        var r2=(aoa[i+1]||[]).map(function(c){return (''+c).trim();});
        function pick(n){ var k=findEq(r2,n); return k>=0?k:findEq(r1,n); }
        // ★입고장 = 현 발주 칸을 잡고, 가마감 칸은 폴백용으로 함께 든다(cInb2)
        var gInb=ssDupIdx(r1,r2,'입고장'), gQty=ssDupIdx(r1,r2,'수량');
        var gZn=ssDupIdx(r1,r2,'존'), gDgb=ssDupIdx(r1,r2,'배송구분');   // 직송 판정용(2026-08-30)
        var cInb=(gInb.cur>=0)?gInb.cur:pick('입고장');
        /* ★출고수량 = 라벨수량 (2026-09-01 사용자 확정) — 1행 단독 칸이라 가마감/현발주 폴백이 필요 없다.
             라벨수량 칸이 없는 파일만 종전 규칙('수량' 현발주 우선·가마감 폴백)으로 내려간다. */
        var cLbl=findEq(r1,'라벨수량');
        var cQk=cLbl, cQk2=-1;
        if(cQk<0){ cQk=gQty.cur; cQk2=gQty.tmp; }
        if(cQk<0) cQk=pick('수량');
        if(cQk<0){ cQk=pick('현 발주'); if(cQk<0) cQk=pick('현발주'); }
        if(cInb>=0){   // 입고장 컬럼이 있어야 코네트 출고장 양식으로 확정
          return { fmt:'konet', h:i, dataRow:i+2, zoneJoin:true,
                   cItem:findEq(r1,'품목명'), cCode:findEq(r1,'품목코드'),
                   cBiz:findEq(r1,'사업장명'), cBizCode:findEq(r1,'사업장코드'),
                   cCenter:findEq(r1,'물류센터명'), cInb:cInb, cQty:cQk,
                   cInb2:gInb.tmp, cQty2:cQk2, cZn:gZn.cur, cZn2:gZn.tmp, cDgb:gDgb.cur, cDgb2:gDgb.tmp,          // 가마감 칸(현 발주가 비었을 때만 쓴다 — 수량은 라벨수량이라 보통 -1)
                   cZone:findEq(r1,'물류센터명'),
                   cDate:findEq(r1,'납기일자'), cDlv:findEq(r1,'납기일자') };
        }
      }
    }
    /* ★물류센터 칸이 없는 예전 양식은 받지 않는다 (2026-11-24 사용자 「물류센터 없으면 오류 나게 — 포맷 틀린 것과 같은 조건으로」).
         이 양식(품목명·사업장명·존만, 물류센터명·물류센터코드 없음)은 화면엔 「인식 완료」 로 떴지만 DB 저장(ssBuildShipoutRows)이
         물류센터명 머리글로 칸을 찾아 0줄 → 조용히 저장되지 않았다(2026.11.24_11.34.34.xlsx). 이제 형식 오류와 같은 길 :
         미리보기 「⚠️ 형식이 맞지 않는 자료」 + 오류내역(없는 컬럼 물류센터명) + [반영] 잠김 · 파일 목록 「형식이 맞지 않음」 · 폴더 목록 「발주현황표 양식이 아닙니다」.
         되살리려면 SS_ALLOW_NO_DC 를 true 로(아래 코드는 그대로 남겨 둠 — 단, 그래도 DB 에는 안 들어간다). */
    if(!SS_ALLOW_NO_DC) return null;
    // ── (기존) 2행 헤더 발주현황표
    var h=-1;
    for(var i=0;i<Math.min(aoa.length,6);i++){
      var row=(aoa[i]||[]).map(function(c){return (''+c).trim();});
      if(row.indexOf('품목명')>=0 && row.indexOf('사업장명')>=0){ h=i; break; }
    }
    if(h<0) return null;
    var h1=(aoa[h]||[]).map(function(s){return (''+s).trim();});
    var h2=(aoa[h+1]||[]).map(function(s){return (''+s).trim();});
    function findIn(arr,name){ for(var k=0;k<arr.length;k++){ if(arr[k]===name) return k; } return -1; }
    // ★입고장·존·수량 = 현 발주 칸 우선, 가마감 칸은 폴백용(cInb2/cZone2/cQty2)
    var gInb=ssDupIdx(h1,h2,'입고장'), gZone=ssDupIdx(h1,h2,'존'), gQty=ssDupIdx(h1,h2,'수량');
    var cInb=gInb.cur, cZone=gZone.cur, cQty=gQty.cur;
    var cInb2=gInb.tmp, cZone2=gZone.tmp, cQty2=gQty.tmp;
    if(cZone<0){ cInb=findIn(h1,'입고장'); cZone=findIn(h1,'존'); cQty=findIn(h1,'수량'); cInb2=-1; cZone2=-1; cQty2=-1; }
    // ★출고수량 = 라벨수량 (2026-09-01 사용자 확정) — 구양식에도 라벨수량 칸이 있으면 그쪽이 우선
    var cLblO=findIn(h1,'라벨수량'); if(cLblO>=0){ cQty=cLblO; cQty2=-1; }
    // 출고일자 = 엑셀의 '18차 가마감 일시'(처리일) 우선, 없으면 '납기일자'
    var cDate=findIn(h1,'18차 가마감 일시'); if(cDate<0) cDate=findIn(h1,'납기일자'); if(cDate<0) cDate=findIn(h2,'18차 가마감 일시');
    var cDlv=findIn(h1,'납기일자'); if(cDlv<0) cDlv=findIn(h2,'납기일자');
    return { fmt:'old', h:h, dataRow:h+2, cItem:findIn(h1,'품목명'), cBiz:findIn(h1,'사업장명'), cBizCode:findIn(h1,'사업장코드'), cCode:findIn(h1,'품목코드'), cInb:cInb, cZone:cZone, cQty:cQty, cInb2:cInb2, cZone2:cZone2, cQty2:cQty2, cDate:cDate, cDlv:cDlv };
  }

  function ssExtractRows(aoa,m){
    var rows=[];
    var _start = (m.dataRow!=null) ? m.dataRow : (m.h+2);   // 코네트=단일헤더(h+1) / 기존=2행헤더(h+2)
    for(var r=_start; r<aoa.length; r++){
      var row=aoa[r]||[]; var nm=(''+(row[m.cItem]||'')).trim(); if(!nm) continue;
      var bizNm=(''+(m.cBiz>=0?row[m.cBiz]:'')).trim();
      var bizCd=(''+(m.cBizCode>=0?row[m.cBizCode]:'')).trim();
      // 사업장 명칭에 사업장코드 부가: "사업장명 [코드]"
      var bizLbl = bizCd ? (bizNm ? (bizNm+' ['+bizCd+']') : ('['+bizCd+']')) : bizNm;
      var inbVal=(''+ssDupVal(row, m.cInb, m.cInb2)).trim();   // 현 발주 입고장 → 비면 가마감
      // 출고장: 코네트 = 물류센터명 + 입고장(예: 평택물류센터1) / 기존 = 존 값 그대로
      var zoneVal;
      if(m.zoneJoin){
        // 출고장(행) = 물류센터명 + 입고장 (예: 평택물류센터1~4) — 묶음(그룹)은 물류센터명으로 표시
        var ctr=(''+(m.cCenter>=0?row[m.cCenter]:'')).trim();
        var _zr=(''+ssDupVal(row,m.cZn,m.cZn2)).trim(), _dg=(''+ssDupVal(row,m.cDgb,m.cDgb2)).trim();
        /* ★직송도 <물류센터명+입고장> 까지 붙인다 (2026-09-01 「배송조건과 똑같이」) —
             종전엔 입고장을 버려 '평택물류센터 직송' 한 줄로 뭉쳤다. 실측(2026.09.01 파일)에서
             직송 13행의 입고장이 1(6행)·2(2행)·3(5행) 으로 갈려 있어 합치면 안 되는 자료였다. */
        if(_zr==='직송'||_dg==='직송') zoneVal=(ctr+inbVal+' 직송').trim();   // 배송/직송 구분(2026-08-30) — DB 조회 매핑과 같은 규칙
        else zoneVal=(ctr+inbVal).trim();
      } else {
        zoneVal=(''+ssDupVal(row, m.cZone, m.cZone2)).trim();
      }
      rows.push({
        ln:r+1,                                   // 엑셀 행번호(오류내역 표시용)
        code:(''+(m.cCode>=0?row[m.cCode]:'')).trim(),
        item:nm,
        biz:bizLbl,
        bizName:bizNm,
        bizCode:bizCd,
        inb:inbVal,
        zone:zoneVal,
        qty:(+(''+ssDupVal(row, m.cQty, m.cQty2)).replace(/[^0-9.\-]/g,''))||0,
        dlvDt:(m.cDlv>=0?ssFmtDate(row[m.cDlv]):''),
        date:(m.cDate>=0?ssFmtDate(row[m.cDate]):'') || SS_TODAY
      });
    }
    return rows;
  }

  var ssPvCur=null, ssPvBadFile=null;

  /* ══ 업로드 오류내역 (발주현황표) — 2026-07-26 요청 ══════════════════════════
       종전에는 양식이 다르면 "형식이 맞지 않는 자료입니다" 한 줄만 떴다 → 어디가 다른지 알 수 없었다.
       이제 두 가지를 나눠 보여준다.
         ① 양식 대조 : 기대 컬럼 중 무엇이 없는지 · 이 파일에 실제로 있는 머리글은 무엇인지
         ② 행 대조   : 양식은 맞지만 값이 빠져 집계가 어긋날 행(출고장·수량·품목코드·사업장·납기일자)
       ②는 저장을 막지 않는다(경고) — 막으면 정상 자료 대부분이 함께 걸리기 때문. 빨간 행으로 함께 표시.  */
  var SS_FMT_SPEC=[
    // ★출고수량 = 라벨수량 우선 (2026-09-01 사용자 확정) — qty 목록도 라벨수량을 앞에 둔다(없으면 종전 '수량' 폴백)
    { key:'konet', name:'코네트 발주현황표(출고장)', req:['물류센터명','품목명','입고장'], qty:['라벨수량','수량','현 발주','현발주'],
      opt:['품목코드','사업장명','사업장코드','납기일자'] },
    { key:'old',   name:'기존 발주현황표(2행 헤더)', req:['물류센터명','품목명','사업장명','존'],   /* 물류센터명 필수 (2026-11-24) */       qty:['라벨수량','수량'],
      opt:['품목코드','사업장코드','납기일자','18차 가마감 일시'] }
  ];
  // 앞쪽 몇 행에서 머리글 후보(짧은 문자열)를 모은다 — 파일에 뭐가 들었는지 보여주려는 것
  function ssHdrCells(aoa, maxRow){
    var set={}, list=[];
    for(var i=0;i<Math.min(aoa.length, maxRow||8);i++){
      (aoa[i]||[]).forEach(function(c){
        var s=(''+(c==null?'':c)).trim();
        if(s && s.length<=20 && !set[s]){ set[s]=1; list.push(s); }
      });
    }
    // has() = 실제 파서(findIn)와 같은 부분일치. '수량(EA)' 같은 머리글을 '없다'고 잘못 적지 않으려는 것
    var has=function(n){
      if(set[n]) return true;
      for(var i=0;i<list.length;i++){ if(list[i].indexOf(n)>=0) return true; }
      return false;
    };
    return { set:set, list:list, has:has };
  }
  // 양식별 대조 — 맞은 개수가 많은 쪽을 '가장 가까운 양식'으로 앞에 놓는다
  function ssFmtDiag(aoa){
    var hd=ssHdrCells(aoa,8);
    var cand=SS_FMT_SPEC.map(function(sp){
      var miss=sp.req.filter(function(n){ return !hd.has(n); });
      if(!sp.qty.some(function(n){ return hd.has(n); })) miss=miss.concat([sp.qty[0]]);
      return { spec:sp, miss:miss, optMiss:sp.opt.filter(function(n){ return !hd.has(n); }), hit:(sp.req.length+1)-miss.length };
    });
    cand.sort(function(a,b){ return b.hit-a.hit; });
    return { hdr:hd, cand:cand };
  }
  // 양식 자체가 안 맞을 때의 오류내역 HTML
  function ssFmtErrHtml(aoa){
    var h='<div class="ss-pverr"><div class="eh">⚠️ 오류내역 — 이 엑셀은 <b>발주현황표 양식</b>이 아닙니다</div><ol>';
    if(!aoa.length){
      h+='<li>선택한 시트가 <b class="bad">비어 있습니다</b> (읽은 행 0). 다른 시트를 골라 보세요.</li>';
    } else {
      var d=ssFmtDiag(aoa);
      d.cand.forEach(function(c,i){
        h+='<li>'+(i===0?'<b>[가장 가까운 양식]</b> ':'')+'<b>'+_cesc(c.spec.name)+'</b> 기준 — '
          + (c.miss.length ? '없는 컬럼 <b class="bad">'+c.miss.map(_cesc).join(' · ')+'</b>'
                           : '<span class="ok">필수 컬럼은 모두 있음</span>')
          + (c.optMiss.length ? ' <span class="dim">(선택 컬럼 없음: '+c.optMiss.map(_cesc).join(' · ')+')</span>' : '')
          + '</li>';
      });
      h+='<li>이 시트에서 찾은 머리글 <span class="dim">'
        + (d.hdr.list.length ? _cesc(d.hdr.list.slice(0,25).join(' · '))+(d.hdr.list.length>25?(' … 외 '+(d.hdr.list.length-25)+'개'):'') : '없음')
        + '</span></li>';
      h+='<li class="dim">시트가 여러 개면 위 <b>시트</b> 선택을 바꿔 보고, 그래도 같으면 출고장에서 받은 <b>원본 파일</b>이 맞는지 확인하세요.</li>';
    }
    return h+'</ol></div>';
  }
  // 양식은 맞을 때 — 값이 빠진 행 찾기. 반환 bad = { 엑셀행index0 : 1 } (미리보기 빨간 행)
  function ssRowDiag(aoa, m){
    var _start=(m.dataRow!=null)?m.dataRow:(m.h+2);
    var d={ skip:[], zone:[], qty:[], code:[], biz:[], dlv:[], bad:{}, n:0 };
    for(var r=_start;r<aoa.length;r++){
      var row=aoa[r]||[];
      var nm=(''+(row[m.cItem]||'')).trim();
      if(!nm){
        // 품목명이 빈 행 — 완전 빈 행은 무시, 다른 칸에 값이 있으면 '반영 안 되는 행'(합계행 등)
        var any=false;
        for(var c=0;c<row.length;c++){ if((''+(row[c]==null?'':row[c])).trim()!==''){ any=true; break; } }
        if(any){ d.skip.push(r+1); d.bad[r]=1; }
        continue;
      }
      d.n++;
      var zone;
      if(m.zoneJoin) zone=((''+(m.cCenter>=0?row[m.cCenter]:'')).trim()+(''+ssDupVal(row,m.cInb,m.cInb2)).trim()).trim();
      else zone=(''+ssDupVal(row, m.cZone, m.cZone2)).trim();
      var qraw=(''+ssDupVal(row, m.cQty, m.cQty2)).trim();
      var qok=(qraw!=='' && !isNaN(+qraw.replace(/[^0-9.\-]/g,'')) && qraw.replace(/[^0-9.\-]/g,'')!=='');
      if(!zone){ d.zone.push(r+1); d.bad[r]=1; }
      if(!qok){ d.qty.push(r+1); d.bad[r]=1; }
      if(m.cCode>=0 && !(''+(row[m.cCode]||'')).trim()) d.code.push(r+1);
      if(m.cBiz >=0 && !(''+(row[m.cBiz ]||'')).trim()) d.biz.push(r+1);
      if(m.cDlv >=0 && !ssFmtDate(row[m.cDlv]))         d.dlv.push(r+1);
    }
    return d;
  }
  // 행번호 목록을 짧게 — "12, 13, 14 … 외 20행"
  function ssLnList(arr, max){
    max=max||8;
    var s=arr.slice(0,max).join(', ');
    return '<span class="ln">엑셀 '+s+(arr.length>max?(' … 외 '+(arr.length-max)+'행'):'')+' 행</span>';
  }
  // 행 오류내역 HTML — 없으면 빈 문자열
  function ssRowErrHtml(d){
    var e=[], w=[];
    if(d.zone.length) e.push({t:'<b class="bad">출고장이 비어 있음</b> — 이 행은 집계·저장에서 빠집니다', a:d.zone});
    if(d.qty.length)  e.push({t:'<b class="bad">수량이 비었거나 숫자가 아님</b> — 0 으로 저장됩니다',      a:d.qty});
    if(d.skip.length) w.push({t:'품목명이 없어 <b>반영되지 않는 행</b> (합계행·소계행일 수 있음)',          a:d.skip});
    if(d.code.length) w.push({t:'품목코드 없음 — 품목명으로만 매칭됩니다',                                  a:d.code});
    if(d.biz.length)  w.push({t:'사업장명 없음 — 사업장별 집계에서 빠집니다',                               a:d.biz});
    if(d.dlv.length)  w.push({t:'납기일자를 날짜로 못 읽음 — 출고일자 자동계산에서 빠집니다',               a:d.dlv});
    if(!e.length && !w.length) return '';
    var cls=e.length?'ss-pverr':'ss-pverr warn';
    var tot=e.reduce(function(s,x){return s+x.a.length;},0), wtot=w.reduce(function(s,x){return s+x.a.length;},0);
    var h='<div class="'+cls+'"><div class="eh">⚠️ 오류내역 — 데이터 '+d.n.toLocaleString()+'행 중 '
        + (tot?('<b>오류 '+tot.toLocaleString()+'행</b>'):'')+(tot&&wtot?' · ':'')+(wtot?('주의 '+wtot.toLocaleString()+'행'):'')
        + ' <span class="dim">(미리보기에서 <b>빨간 행</b>)</span></div><ul>';
    e.concat(w).forEach(function(x){ h+='<li>'+x.t+' '+ssLnList(x.a)+'</li>'; });
    return h+'</ul></div>';
  }

  // 도움말의 chrome://settings/downloads 복사 — 설정 주소는 링크로 못 열어(브라우저가 막음) 복사해서 주소창에 붙여넣게 한다.
  //   navigator.clipboard 는 https/localhost 에서만 되므로 execCommand 폴백을 함께 둔다(사내 http 접속 대비).
  function ssCopyTxt(txt, btn){
    function done(ok){
      if(btn){ var _o=btn.innerHTML; btn.innerHTML = ok?'✔ 복사됨':'복사 실패'; setTimeout(function(){ btn.innerHTML=_o; }, 1500); }
      ssToast(ok ? '📋 복사했습니다 — 크롬 <b>주소창</b>에 붙여넣고 Enter: <b>'+ssHistEsc(txt)+'</b>'
                 : '⚠️ 복사가 막혔습니다. 주소창에 직접 입력하세요: <b>'+ssHistEsc(txt)+'</b>');
    }
    try{
      if(navigator.clipboard && navigator.clipboard.writeText){
        navigator.clipboard.writeText(txt).then(function(){ done(true); }, function(){ done(ssCopyFallback(txt)); });
        return;
      }
    }catch(e){}
    done(ssCopyFallback(txt));
  }
  function ssCopyFallback(txt){
    try{
      var ta=document.createElement('textarea'); ta.value=txt;
      ta.style.cssText='position:fixed;left:-9999px;top:0'; document.body.appendChild(ta);
      ta.select(); var ok=document.execCommand('copy'); document.body.removeChild(ta); return ok;
    }catch(e){ return false; }
  }

  // 상단 [ℹ️ 도움말] 토글 — 기본 접힘. 접힘 상태를 브라우저에 기억(한번 읽은 사람은 계속 접힌 채로)
  function ssPvHelp(force){
    var box=document.getElementById('ssPvHelpBox'), btn=document.getElementById('ssPvHelpBtn'); if(!box) return;
    var on = (force===undefined) ? (box.style.display==='none') : !!force;
    box.style.display = on ? '' : 'none';
    if(btn) btn.innerHTML = on ? '✕ 도움말 닫기' : 'ℹ️ 도움말';
    if(force===undefined){ try{ localStorage.setItem('ssPvHelpOpen', on?'1':'0'); }catch(e){} }
  }

  /* ★작성(반영)이 끝나면 읽어 둔 엑셀을 버린다 (2026-08-01 요청).
       종전에는 `ssPvWb` 가 남아 있어 모달을 다시 열면 방금 반영한 파일이 그대로 떠 있었다.
       이미 처리한 자료인데 화면만 보면 '아직 안 올린 것' 과 구별이 안 돼, 같은 파일을 또
       [작성] 하기 쉬웠다. 반영이 끝나면 처음 상태(파일 고르라는 안내)로 돌아간다.
       ※취소·✕ 로 나갈 때는 지우지 않는다 — 잠깐 닫았다 다시 보는 경우다. */
  /* 목록에 담기 — 같은 이름을 다시 고르면 교체(정산 엑셀 저장과 같은 규칙) */
  function ssPvListAdd(wb, name, quiet){
    for(var i=0;i<ssPvList.length;i++){ if(ssPvList[i].name===name){ ssPvList.splice(i,1); break; } }
    ssPvList.push({ name:name, wb:wb, sheetIdx:0, cur:null, allRows:[], rows:[], zones:[], dates:[], bad:'', filter:null });
    if(quiet) ssPvScanQuiet(ssPvList[ssPvList.length-1]);   // 표를 안 그리고 값만 읽는다(여러 개 담을 때)
    else ssPvSelect(ssPvList.length-1);
  }
  /* 미리보기 표를 그리지 않고 그 파일의 칸 매핑·행만 읽는다 — ssPvRender 의 가벼운 판.
     ⚠ssPvCur 를 잠깐 이 파일 것으로 바꿔 쓰므로, 끝나면 화면에 보이는 파일 것으로 되돌린다. */
  function ssPvScanQuiet(f){
    var _keepCur=ssPvCur, _keepWb=ssPvWb, _keepNm=ssPvName;
    try{
      var ws=f.wb && f.wb.Sheets[f.wb.SheetNames[f.sheetIdx||0]];
      var aoa=ws ? XLSX.utils.sheet_to_json(ws,{header:1,defval:''}) : [];
      ssPvCur={aoa:aoa, map:ssMapCols(aoa)};
      ssPvScan(f);
    }catch(e){ f.allRows=[]; f.rows=[]; f.zones=[]; f.dates=[]; f.bad='읽기 오류'; }
    ssPvCur=_keepCur; ssPvWb=_keepWb; ssPvName=_keepNm;
  }
  /* 목록의 i 번째를 미리보기로 — 시트 select 까지 그 파일 것으로 갈아 끼우고 다시 그린다 */
  function ssPvSelect(i){
    var f=ssPvList[i]; if(!f) return;
    ssPvIdx=i; ssPvWb=f.wb; ssPvName=f.name;
    var names=f.wb.SheetNames||[], sel=document.getElementById('ssPvSheet');
    if(sel){
      sel.innerHTML=names.map(function(n,k){ return '<option value="'+k+'">'+ssEscHtml(n)+'</option>'; }).join('');
      sel.value=String(f.sheetIdx||0);
    }
    var wrap=document.getElementById('ssPvSheetWrap'); if(wrap) wrap.style.display = names.length>1 ? '' : 'none';
    var fe=document.getElementById('ssPvFile'); if(fe) fe.textContent=f.name;
    ssPvRender();      // 여기서 ssPvCur 가 이 파일 것으로 채워진다
    ssPvScan(f);       // 목록 표에 쓸 값(출고장·납품일자·행수) + 걸러내기 적용
    ssPvAutoFilters(); // 날짜 기준 [가져올 범위] 자동배정 (이른 날짜=제외 / 늦은 날짜=김해·제주만)
    ssPvShpDtAuto();   // 담은 파일 전체 기준으로 출고일자 자동값 다시 계산('김해·제주만' 파일은 제외)
    ssPvListRender();
  }
  /* 시트를 바꾸면 그 파일의 시트번호를 기억한다 — 파일을 오가도 고른 시트가 유지되게 */
  function ssPvSheetChg(){
    var f=ssPvList[ssPvIdx];
    if(f) f.sheetIdx=+((document.getElementById('ssPvSheet')||{}).value||0);
    ssPvRender();
    if(f){ ssPvScan(f); ssPvListRender(); }
  }
  /* ── 파일별 <김해·제주> 걸러내기 (2026-08-28 요청) ──────────────────────────────
       왜 : 김해·제주는 앞당겨 출고한다. 그래서 자료가 이렇게 나뉘어 온다 —
              · 01-01 자료에서 <김해·제주 제외>
              · 01-02 자료에서 <김해·제주만>      → 둘 다 출고일자는 01-01 하나로 저장
       판정 : 출고장 이름(코네트 양식 = 물류센터명 + 입고장)에 '김해' 또는 '제주' 가 들어가는가.
       ★서버로 보내는 원본행도 같은 기준으로 거른다(ssSaveShipoutToDB) — 화면만 걸러지면
         DB 에는 뺀 자료가 그대로 들어간다. */
  function ssPvIsKJ(z){ return /김해|제주/.test(''+(z||'')); }
  var SS_PV_FILT={ '':'전체', 'ex':'김해·제주 제외', 'only':'김해·제주만' };
  function ssPvApplyFilter(f){
    var all=f.allRows||[];
    f.rows = !f.filter ? all.slice()
           : all.filter(function(r){ var kj=ssPvIsKJ(r.zone); return f.filter==='only' ? kj : !kj; });
    var zs={}, ds={};
    f.rows.forEach(function(r){ if(r.zone) zs[r.zone]=1; if(r.date) ds[r.date]=1; });
    f.zones=Object.keys(zs); f.dates=Object.keys(ds).sort();
    f.bad = (f.cur && f.cur.map)
          ? (f.rows.length ? '' : (f.filter ? '걸러낸 결과 0행' : '데이터 행 없음'))
          : '형식이 맞지 않음';
    if(!f.bad) f.bad=ssPvDcLack(f);
  }
  /* ★물류센터가 없으면 반영하지 않는다 (2026-11-24 사용자 「발주현황표 등록 시 물류센터 없는 것은 오류 나게 — 제공 엑셀처럼 없어서 오류가 안 남」).
       왜 : 저장 배치키가 (납기일자 + 물류센터)이고 DB 저장(ssSaveShipoutToDB → ssBuildShipoutRows)은 «물류센터명» 머리글로 칸을 찾는다.
       물류센터 칸이 없는 양식(기존 2행 헤더 양식 — 품목명·사업장명·존만 있는 것, 예 2026.11.24_11.34.34.xlsx)은 미리보기·화면 반영은 되는데
       DB 저장은 0행이라 «아무 말 없이» 건너뛰었다 — 화면엔 「✅ 생성」 이 떠서 저장된 줄 알았다.
     판정 = 실제로 서버에 보낼 줄(ssBuildShipoutRows + 이 파일의 [가져올 범위])로 본다 : 0줄이면 「물류센터 칸 없음」, 물류센터코드·이름이 둘 다 빈 줄이 있으면 「물류센터 없는 행 n」. */
  function ssPvDcLack(f){
    var aoa=(f.cur&&f.cur.aoa)||[];
    var rs=ssBuildShipoutRows(aoa);
    if(!rs.length) return '물류센터 칸 없음(물류센터명·물류센터코드가 있는 발주현황표만 올릴 수 있습니다)';
    if(f.filter) rs=rs.filter(function(o){ var kj=ssPvIsKJ((''+(o.dcNm||''))+(o.inwh||'')+(o.zone||'')); return f.filter==='only' ? kj : !kj; });
    var n=rs.filter(function(o){ return !(''+(o.dcCd||'')).trim() && !(''+(o.dcNm||'')).trim(); }).length;
    return n ? ('물류센터 없는 행 '+n.toLocaleString()+'건') : '';
  }
  /* ── 체크 선택 (2026-08-28 요청 「하단에 체크기능」) ── 체크한 파일만 골라 일괄 처리 */
  function ssPvChk(i, el){ if(ssPvList[i]) ssPvList[i].chk=!!el.checked; ssPvListRender(); }
  function ssPvChkAll(el){ var on=!!el.checked; ssPvList.forEach(function(f){ f.chk=on; }); ssPvListRender(); }
  function ssPvFilterSel(v){
    if(v==='__') return;                                   // 콤보의 안내 항목
    var n=0;
    ssPvList.forEach(function(f){ if(f.chk){ f.filter=v||''; f.filterAuto=false; ssPvApplyFilter(f); n++; } });
    if(!n){ ssToast('⚠️ 먼저 왼쪽 <b>체크칸</b>으로 파일을 고르세요.'); ssPvListRender(); return; }
    ssPvShpDtAuto(); ssPvListRender();
    if(typeof ssBackMsgUpd==='function') ssBackMsgUpd();
  }
  function ssPvDropSel(){
    var keep=ssPvList.filter(function(f){ return !f.chk; });
    if(keep.length===ssPvList.length){ ssToast('⚠️ 먼저 왼쪽 <b>체크칸</b>으로 파일을 고르세요.'); return; }
    ssPvList=keep;
    if(!ssPvList.length){ ssPvSkipAutoPick=true; ssPvReset(); return; }
    ssPvIdx=Math.max(0, Math.min(ssPvIdx, ssPvList.length-1));
    ssPvAutoFilters(); ssPvShpDtAuto();
    ssPvSelect(ssPvIdx);
  }
  /* 담은 파일 <전부>의 [가져올 범위]를 한 번에 바꾼다 (2026-08-28 요청) —
     파일이 많을 때 하나씩 콤보를 고치는 것은 현실적이지 않다. */
  function ssPvFilterAll(v){
    ssPvList.forEach(function(f){ f.filter=v||''; f.filterAuto=false; ssPvApplyFilter(f); });
    ssPvShpDtAuto(); ssPvListRender();
    if(typeof ssBackMsgUpd==='function') ssBackMsgUpd();
  }
  /* 손으로 고친 것을 버리고 자동배정 규칙(이른 날짜=제외 / 늦은 날짜=김해·제주만)을 다시 적용 */
  function ssPvFilterAuto(){
    ssPvList.forEach(function(f){ f.filterAuto=true; });
    ssPvAutoFilters(); ssPvShpDtAuto(); ssPvListRender();
    if(typeof ssBackMsgUpd==='function') ssBackMsgUpd();
  }
  function ssPvSetFilter(i, v){
    var f=ssPvList[i]; if(!f) return;
    f.filter=v||'';
    f.filterAuto=false;          // 손으로 고른 뒤에는 자동배정이 덮지 않는다
    ssPvApplyFilter(f);
    ssPvShpDtAuto();      // 걸러내면 날짜 구성이 바뀐다 — 손대지 않은 출고일자는 다시 잡는다
    ssPvListRender();
    if(typeof ssBackMsgUpd==='function') ssBackMsgUpd();
  }
  /* ── 파일별 납품일자 모드 (2026-08-28 요청 「출고일자 하나인데 엑셀 각각 납품일자로 하는 기능」) ──
       끄면(기본) : 담은 파일 전부가 아래 출고일자 <하나>로 저장된다 — 김해·제주 조기출고 짝맞춤용.
       켜면       : 출고일자 칸을 쓰지 않고 <행마다 그 엑셀의 납품일자>가 출고일자가 된다 —
                    한 달치처럼 날짜가 여러 개인 파일을 한꺼번에 올릴 때. */
  function ssPvPerFileOn(){ var e=document.getElementById('ssPvPerFile'); return !!(e && e.checked); }
  /* ★납품일자가 <3개 이상>이면 「파일별 납품일자로」를 써야 할 상황이다 (2026-08-28 요청).
       한 날짜로 통일해 버리면 여러 날 자료가 전부 같은 날 출고로 들어간다 — 되돌리기 번거롭다.
       그래서 그 체크박스를 노랗게 깜박여(.ss-blink) 먼저 눈에 띄게 한다. 체크하면 바로 멈춘다.
       ※2개까지는 「그날 자료 + 김해·제주 조기출고분」 짝일 수 있어 알리지 않는다. */
  function ssPvDateCnt(){
    var s={}; ssPvList.forEach(function(f){ (f.allDates||[]).forEach(function(d){ if(d) s[d]=1; }); });
    return Object.keys(s).length;
  }
  /* ★납품일자가 3개 이상이면 <자동으로 켠다> (2026-08-28 「3일 이상 틀릴 경우만 파일별 납품일자 체크로」).
       한 날짜로 통일하면 여러 날 자료가 전부 같은 날 출고로 들어가는데, 되돌리려면 다시 올려야 한다.
       ⚠사용자가 그 칸을 한 번이라도 직접 만지면(ssPvPerFileAuto=false) 그 뒤로는 자동으로 건드리지 않는다.
         3개 이상인데 사용자가 일부러 껐다면 노랗게 깜박여 알리기만 한다. */
  var ssPvPerFileAuto=true;
  function ssPvPerFileAutoSet(){
    if(!ssPvPerFileAuto) return;
    var c=document.getElementById('ssPvPerFile'); if(!c) return;
    var need=(ssPvDateCnt()>=3);
    if(c.checked!==need){ c.checked=need; ssPvPerFileSync(); }
  }
  function ssPvPerFileHint(){
    var wrap=document.getElementById('ssPvPerFileWrap'); if(!wrap) return;
    var n=ssPvDateCnt(), on=ssPvPerFileOn();
    var warn = (n>=3 && !on);      // 3개 이상인데 꺼져 있다 = 사용자가 일부러 끈 것 → 깜박여 알린다
    var info = (n>=3 && on);       // 켜져 있다 = 정상 → 조용히 알려만 준다
    wrap.classList.toggle('ss-blink', warn);
    wrap.style.background   = warn ? '#fff4d6' : (info ? '#eaf5f3' : '');
    wrap.style.border       = warn ? '1px solid #e8c56a' : (info ? '1px solid #b9e6dd' : '');
    wrap.style.borderRadius = (warn||info) ? '6px' : '';
    wrap.style.padding      = (warn||info) ? '3px 8px' : '';
    wrap.style.color        = warn ? '#8a6414' : (info ? '#137a6c' : '');
    var t=document.getElementById('ssPvPerFileTip');
    if(t){
      t.style.display = (warn||info) ? '' : 'none';
      t.style.color   = warn ? '#8a6414' : '#137a6c';
      t.innerHTML = warn ? ('납품일자 <b>'+n+'개</b> — 켜세요')
                         : ('납품일자 <b>'+n+'개</b> — 자동으로 켰습니다');
    }
  }
  /* 칸의 <겉모습·연동>만 맞춘다 — 사용자가 직접 만졌는지 여부는 건드리지 않는다 */
  function ssPvPerFileSync(){
    var on=ssPvPerFileOn(), d=document.getElementById('ssPvShpoutDt');
    if(d){ d.disabled=on; d.style.opacity = on ? '.4' : ''; d.title = on
      ? '「파일별 납품일자로」 를 켜 두어 이 칸은 쓰지 않습니다 — 행마다 그 엑셀의 납품일자로 저장됩니다.'
      : '엑셀의 납기일자가 그대로 들어옵니다 — 수정 가능.\n출고장(김해·제주 포함) 구분 없이 이 날짜로 전체 행이 저장되고 조회됩니다'; }
    ssPvPerFileHint();      // 켜면 깜박임이 바로 멈춘다
    if(typeof ssBackMsgUpd==='function') ssBackMsgUpd();
  }
  /* 체크칸을 <사용자가> 눌렀을 때만 여기로 온다 — 그 뒤로는 자동 켜기/끄기를 하지 않는다.
     (코드로 c.checked 를 바꿔도 change 는 안 뜨므로 자동 설정은 여기 안 걸린다) */
  function ssPvPerFileChg(){ ssPvPerFileAuto=false; ssPvPerFileSync(); }
  /* 출고일자 자동값 = 담은 파일 <전체>의 납품일자 중 <가장 이른 날> (2026-08-28 지시 「작은 납입일자 기준으로」).
       왜 : 김해·제주는 앞당겨 출고한다 — 늦은 날짜(다음날) 자료가 섞여 있어도 실제 출고일은 그 이른 날이다.
            늦은 날을 쓰면 출고일자가 하루 밀린다(실제 사례: 01-01 자료 + 01-02 김해자료 → 01-02 로 잡혔다).
       ★걸러내기 <전> 날짜(allDates)로 본다 — [가져올 범위]를 바꿔도 출고일자가 흔들리지 않게.
       ★사용자가 한 번 고치면(data-touched) 그 뒤로는 건드리지 않는다(해제는 [비우기]에서만). */
  function ssPvShpDtAuto(extraRows){
    var el=document.getElementById('ssPvShpoutDt'); if(!el) return;
    if(el.getAttribute('data-touched')==='1') return;
    var ds=[];
    ssPvList.forEach(function(f){ (f.allDates||[]).forEach(function(d){ if(d) ds.push(d); }); });
    if(!ds.length && extraRows) extraRows.forEach(function(r){ if(r.date) ds.push(r.date); });
    ds.sort();
    el.value = ds.length ? ds[0] : SS_TODAY;
  }
  /* 파일 하나의 요약 — ssPvRender 바로 뒤에 부른다(그때 ssPvCur 가 이 파일 것) */
  function ssPvScan(f){
    f.cur=ssPvCur;
    f.allRows = (ssPvCur && ssPvCur.map) ? ssExtractRows(ssPvCur.aoa, ssPvCur.map) : [];
    var _ds={}; f.allRows.forEach(function(r){ if(r.date) _ds[r.date]=1; });
    f.allDates = Object.keys(_ds).sort();     // 걸러내기 <전> 날짜 — 아래 자동배정의 기준
    if(f.filter==null) f.filter='';
    ssPvApplyFilter(f);
  }
  /* ── [가져올 범위] 자동 배정 (2026-08-28 요청 「작은 일자 = 김해·제주 제외 / 큰 일자 = 김해·제주만」) ──
       왜 : 김해·제주는 앞당겨 출고한다. 그래서 자료가 늘 이렇게 짝을 이룬다 —
              · 납품일자가 <이른> 파일 = 그날 출고분      → 김해·제주 제외
              · 납품일자가 <늦은> 파일 = 조기출고분(김해·제주) → 김해·제주만
       ★손으로 고른 파일(filterAuto=false)은 건드리지 않는다.
       ★<걸러낼 것이 없는 파일은 무조건 '전체'> (2026-08-28 추가지시) —
           · 파일 안에 김해·제주가 <하나도 없다>  → 뺄 게 없다
           · 파일 안이 <김해·제주뿐이다>          → 그 파일이 곧 조기출고분이라 그대로 다 쓴다
         섞여 있는 파일에서만 날짜로 어느 쪽을 뽑을지 정한다. 이렇게 두면
         「01-01 섞임 + 01-02 김해만」 인 흔한 조합에서 01-02 파일은 손대지 않아 안전하다.
       ★날짜가 모두 같거나 파일이 하나면 배정하지 않는다 — 전부 '제외' 로 잡으면 김해·제주가 통째로 빠진다. */
  function ssPvAutoFilters(){
    if(!ssPvList.length) return;
    var ds=ssPvList.map(function(f){ return (f.allDates&&f.allDates[0])||''; }).filter(Boolean).sort();
    var minD=ds.length?ds[0]:'', maxD=ds.length?ds[ds.length-1]:'';
    /* ★자동배정은 <파일 2개>일 때만 한다 (2026-08-28 — 27개를 한 번에 담았더니 사고가 났다).
         이 규칙은 「그날 자료 + 김해·제주 조기출고분」 이라는 <두 장 한 쌍>을 전제로 만든 것이다.
         한 달치를 통째로 담으면 가장 이른 날짜 하나만 '제외', 나머지 26개가 전부 '김해·제주만' 이 되어
         수백 행이 조용히 빠진다. 3개 이상이면 손대지 않고 전부 '전체' 로 둔다. */
    var mixed = ssPvList.length===2 && minD && maxD && minD!==maxD;   // 두 장이고 날짜가 서로 다르다
    ssPvList.forEach(function(f){
      if(f.filterAuto===false) return;                              // 사용자가 직접 고른 것은 유지
      var zs=(f.allRows||[]).map(function(r){ return r.zone; }).filter(Boolean);
      var nKJ=zs.filter(ssPvIsKJ).length;
      var isMix = zs.length>0 && nKJ>0 && nKJ<zs.length;             // 김해·제주 + 그 밖이 함께 있는 파일
      var d=(f.allDates&&f.allDates[0])||'';
      f.filter = (isMix && mixed && d) ? ((d===minD) ? 'ex' : 'only') : '';
      f.filterAuto=true;
      ssPvApplyFilter(f);
    });
  }
  function ssPvDrop(i){
    if(i<0 || i>=ssPvList.length) return;
    ssPvList.splice(i,1);
    if(!ssPvList.length){ ssPvSkipAutoPick=true; ssPvReset(); return; }
    /* 한 개가 빠지면 날짜 구성이 달라진다 — 자동배정을 다시 돌린다(손으로 고른 파일은 그대로) */
    ssPvAutoFilters(); ssPvShpDtAuto();
    ssPvSelect(Math.min(i, ssPvList.length-1));
  }
  /* 담은 파일 목록 표 — 정산 엑셀 저장(slsRender)과 같은 모양 */
  function ssPvListRender(){
    var box=document.getElementById('ssPvFiles'); if(!box) return;
    if(!ssPvList.length){ box.style.display='none'; box.innerHTML=''; return; }
    box.style.display='';
    /* 같은 출고장이 두 파일에 있으면 뒤 파일이 앞 파일을 <대체>한다(배치키 = 납품일자+출고장) → 미리 알린다 */
    var seen={}, dup={}, tR=0, zAll={};
    ssPvList.forEach(function(f){
      tR+=f.rows.length;
      f.zones.forEach(function(z){ if(seen[z]) dup[z]=1; seen[z]=1; zAll[z]=1; });
    });
    var dupList=Object.keys(dup);
    var h='<div style="display:flex;align-items:center;gap:8px;margin-bottom:5px;font-size:12.5px;color:#37475a">'
        + '<b>📄 담은 파일 '+ssPvList.length+'개</b> · 행 <b>'+tR.toLocaleString()+'</b> · 출고장 <b>'+Object.keys(zAll).length+'</b>곳'
        + '<span style="flex:1"></span>'
        + '<button class="btn-line" style="padding:2px 9px;font-size:11.5px" onclick="ssPvFilterAll(\'\')" title="담은 파일 전부의 [가져올 범위]를 <전체>로 되돌립니다 — 아무것도 걸러내지 않습니다">↺ 범위 모두 전체</button>'
        + '<button class="btn-line" style="padding:2px 9px;font-size:11.5px" onclick="ssPvFilterAuto()" title="날짜 기준 자동배정을 다시 적용합니다 (파일이 정확히 2개일 때만 동작 — 이른 날짜=김해·제주 제외 / 늦은 날짜=김해·제주만)">⚙ 자동 다시</button>'
        + '<button class="btn-line" style="padding:2px 9px;font-size:11.5px" onclick="document.getElementById(\'ssFile\').click()" title="엑셀을 더 담습니다(여러 개 한꺼번에 고를 수 있습니다)">📁 파일 추가</button>'
        + '<button class="btn-line" style="padding:2px 9px;font-size:11.5px" onclick="ssPvResetAsk()">🧹 비우기</button>'
        + '</div>';
    if(dupList.length){
      h+='<div style="margin-bottom:5px;padding:6px 9px;border:1px solid #f0c9c2;background:#fdf3f1;border-radius:6px;font-size:12px;color:#c0392b">'
       /* 겹친 출고장이 스물 곳씩 나오면 경고만 세 줄이 되어 정작 목록이 밀린다 — 여섯 곳까지만 적는다 */
       + '⚠️ 같은 출고장이 여러 파일에 있습니다 — <b>'
       + dupList.slice(0,6).map(ssEscHtml).join(', ') + (dupList.length>6 ? (' 외 '+(dupList.length-6)+'곳') : '')
       + '</b>. 그대로 작성하면 <b>뒤에 담은 파일</b>이 앞 파일을 대체합니다.'
       + '<br><span style="color:#8a6414">김해·제주가 겹친 것이라면 한쪽을 <b>김해·제주 제외</b>, 다른 쪽을 <b>김해·제주만</b> 으로 지정하세요.</span></div>';
    }
    /* ★목록은 <다섯 줄까지만> 보이고 나머지는 스크롤 (2026-08-28 요청) —
         한 달치(27개)를 담으면 목록이 모달을 통째로 차지해 <아래 엑셀 미리보기가 안 보였다>.
         머리줄은 sticky 로 붙여 스크롤해도 어떤 칸인지 알 수 있게 한다. */
    /* 195px = 머리줄 30 + 한 줄 33 × 5 — 다섯 줄이 보이고 여섯째 줄이 살짝 걸쳐 '더 있다'가 읽힌다 */
    h+='<div style="max-height:195px;overflow-y:auto;border:1px solid #e2ebe8;border-radius:7px;margin-bottom:8px">'
     + '<table class="logi-tb" style="width:100%;font-size:12px;margin:0"><thead style="position:sticky;top:0;z-index:2"><tr>'
     + '<th style="width:30px" onclick="event.stopPropagation()"><input type="checkbox" onclick="ssPvChkAll(this)"'
     + (ssPvList.length && ssPvList.every(function(f){ return f.chk; }) ? ' checked' : '')
     + ' title="담은 파일 전부 선택/해제"></th>'
     + '<th style="text-align:left">파일명</th><th>가져올 범위</th><th style="text-align:left">출고장</th><th>납품일자</th>'
     + '<th style="text-align:right">행</th><th>상태</th><th></th></tr></thead><tbody>';
    ssPvList.forEach(function(f,i){
      var zl=f.zones.length ? (f.zones.slice(0,3).map(ssEscHtml).join(', ')+(f.zones.length>3?(' 외 '+(f.zones.length-3)+'곳'):''))
                            : '<span style="color:#c0392b">없음</span>';
      var dl=f.dates.length ? (f.dates[0]+(f.dates.length>1?(' 외 '+(f.dates.length-1)+'일'):''))
                            : '<span style="color:#c0392b">없음</span>';
      var st=f.bad ? '<span style="color:#c0392b">⚠ '+ssEscHtml(f.bad)+'</span>' : '<span style="color:#137a6c">정상</span>';
      var nCut=(f.allRows||[]).length - f.rows.length;
      /* 가져올 범위 — 김해·제주는 앞당겨 출고해 <다음날 자료에서 김해·제주만> 가져오는 날이 있다 */
      var sel='<select onchange="ssPvSetFilter('+i+',this.value)" style="height:24px;font-size:11.5px;border:1px solid #cfd9e2;border-radius:5px;padding:0 4px"'
            + ' title="이 파일에서 어느 출고장을 가져올지 고릅니다.&#10;김해·제주는 앞당겨 출고하는 경우가 있어, 다음날 자료에서 김해·제주만 따로 가져올 때 씁니다.">'
            + ['','ex','only'].map(function(v){ return '<option value="'+v+'"'+((f.filter||'')===v?' selected':'')+'>'+SS_PV_FILT[v]+'</option>'; }).join('')
            + '</select>' + (nCut>0 ? ('<div style="font-size:10.5px;color:#9aa7b3;margin-top:1px">'+nCut.toLocaleString()+'행 뺌</div>') : '');
      /* 줄 아무 데나 눌러도 그 파일이 미리보기에 뜬다 (2026-08-28 요청) — 단 [가져올 범위]·[제거] 칸은 제외 */
      h+='<tr'+(i===ssPvIdx?' style="background:#eaf5f3"':'')+' style="cursor:pointer" onclick="ssPvSelect('+i+')" title="이 줄을 누르면 아래 미리보기에 이 파일이 표시됩니다">'
       + '<td onclick="event.stopPropagation()"><input type="checkbox" onclick="ssPvChk('+i+',this)"'+(f.chk?' checked':'')+'></td>'
       + '<td style="text-align:left"><span style="color:#137a6c;font-weight:700">'+(i===ssPvIdx?'▶ ':'')+ssEscHtml(f.name)+'</span></td>'
       + '<td onclick="event.stopPropagation()">'+sel+'</td>'
       + '<td style="text-align:left">'+zl+'</td><td>'+dl+'</td>'
       + '<td style="text-align:right">'+f.rows.length.toLocaleString()+'</td><td>'+st+'</td>'
       + '<td onclick="event.stopPropagation()"><button class="btn-line" style="padding:1px 8px;font-size:11px" onclick="ssPvDrop('+i+')" title="이 파일만 목록에서 뺍니다">제거</button></td></tr>';
    });
    /* 아래 조작줄 — 체크한 파일만 골라 한꺼번에 처리한다 (2026-08-28 요청 「하단에 체크기능」).
       파일이 스무 개 넘어가면 콤보를 하나씩 고치는 것은 사실상 불가능하다. */
    var _nSel=ssPvList.filter(function(f){ return f.chk; }).length;
    h+='</tbody></table></div>'
     + '<div style="display:flex;align-items:center;gap:6px;margin:-4px 0 8px;padding:6px 8px;background:#f4f8f7;border:1px solid #e2ebe8;border-radius:7px;font-size:12px;color:#37475a">'
     + '<b>선택 '+_nSel+'개</b>'
     + '<span style="color:#9aa7b3">— 체크한 파일만</span>'
     + '<select onchange="ssPvFilterSel(this.value); this.selectedIndex=0" style="height:24px;font-size:11.5px;border:1px solid #cfd9e2;border-radius:5px;padding:0 4px" title="체크한 파일의 [가져올 범위]를 한꺼번에 바꿉니다">'
     + '<option value="__">가져올 범위 일괄…</option><option value="">전체</option><option value="ex">김해·제주 제외</option><option value="only">김해·제주만</option></select>'
     + '<button class="btn-line" style="padding:2px 9px;font-size:11.5px;color:#c0392b;border-color:#e6c3bd" onclick="ssPvDropSel()" title="체크한 파일을 목록에서 뺍니다">선택 제거</button>'
     + '</div>';
    box.innerHTML=h;
    ssPvPerFileAutoSet();   // 납품일자 3개 이상이면 「파일별 납품일자로」를 자동으로 켠다
    ssPvPerFileHint();      // 파일이 늘거나 줄면 납품일자 개수도 바뀐다 — 알림을 함께 갱신
  }
  function ssPvReset(){
    ssPvList=[]; ssPvIdx=-1;
    /* 골라 둔 파일 이름도 비운다 — 안 비우면 <방금 그 파일>을 다시 골라도 change 가 안 떠서
       「초기화 뒤 첫 선택이 안 먹는다」가 된다(2026-08-28). 입력칸의 onclick 과 이중으로 막는다. */
    var _fi=document.getElementById('ssFile'); if(_fi) _fi.value='';
    /* 「파일별 납품일자로」도 처음 상태로 — 다음에 담는 파일 기준으로 다시 자동판정한다 */
    ssPvPerFileAuto=true;
    var _pf=document.getElementById('ssPvPerFile'); if(_pf) _pf.checked=false;
    if(typeof ssPvPerFileSync==='function') ssPvPerFileSync();
    var _fl=document.getElementById('ssPvFiles'); if(_fl){ _fl.innerHTML=''; _fl.style.display='none'; }
    ssPvWb=null; ssPvName=''; ssPvCur=null; ssPvBadFile=null;
    ssXrefUnmap=[]; ssXrefLinked=[]; ssXrefSeen=0; ssXrefBadSet={}; ssXrefPendClear();
    _sxLastNew=-1;
    var _f=document.getElementById('ssPvFile');  if(_f) _f.textContent='-';
    var _t=document.getElementById('ssPvTbl');   if(_t) _t.innerHTML='';
    var _e=document.getElementById('ssPvErr');   if(_e) _e.innerHTML='';
    var _x=document.getElementById('ssPvXref');  if(_x) _x.innerHTML='';
    var _w=document.getElementById('ssPvSheetWrap'); if(_w) _w.style.display='none';
    var _s=document.getElementById('ssPvSheet'); if(_s) _s.innerHTML='';
    var _d=document.getElementById('ssPvShpoutDt');
    if(_d){ _d.removeAttribute('data-touched'); _d.removeAttribute('data-file'); }
    ssPvHintInfo();
    if(typeof ssDirList==='function' && ssDirHandle) ssDirList();   // 좌측 목록의 '지금 열린 파일' 표시 해제
  }
  /* 아무 파일도 안 읽은 상태의 안내문 — 모달을 처음 열 때와 [초기화] 뒤에 같은 화면이 되게 한곳에 둔다 */
  function ssPvHintInfo(){
    var _i=document.getElementById('ssPvInfo'); if(!_i) return;
    _i.className='ss-pvinfo';
    _i.innerHTML='📄 위쪽 <b>파일 선택</b> 으로 발주현황표 엑셀을 여세요 — <b>여러 개를 한꺼번에</b> 고를 수 있습니다. '
      +'<span style="color:#6b7a89">고른 파일은 <b>담은 파일</b> 목록에 쌓이고, 줄을 누르면 그 파일 내용이 여기 표시됩니다. '
      +'김해·제주를 따로 올리는 날은 목록의 <b>가져올 범위</b> 에서 지정하세요. 자세한 설명은 <b>ℹ️ 도움말</b>.</span>';
  }
  /* ★[초기화] — 사용자가 직접 내린다 (2026-08-01 요청).
       [작성] 하지 않고 닫으면 그 파일은 일부러 남겨 둔다(이어서 보려던 경우). 그래서 지우는 길이
       따로 있어야 한다. 연결 '예정' 이 있으면 그것도 함께 사라지므로 먼저 묻는다. */
  function ssPvResetAsk(){
    if(!ssPvWb && !ssPvList.length) return;
    var nP=Object.keys(ssXrefPend).length;
    var _what = ssPvList.length>1 ? ('담은 파일 <b>'+ssPvList.length+'개</b>')
                                  : ('<b>'+ssEscHtml(ssPvName)+'</b>');
    ssConfirm('올려 둔 '+_what+' 를 화면에서 내릴까요?'
      + '<div style="margin-top:6px;font-size:12.5px;color:#5a6b7a">서버에 저장된 자료는 그대로입니다 — 이 미리보기 화면만 비웁니다.'
      + (nP ? '<br><b style="color:#c0392b">아직 저장하지 않은 연결 '+nP+'건도 함께 사라집니다.</b>' : '')
      + '</div>',
      function(){
        ssPvSkipAutoPick=true;      // 다시 열 때 최신 파일이 자동으로 불려 오지 않게
        ssPvReset();
        if(window._toast) _toast('미리보기를 비웠습니다','ok');
      }, { title:'🗑️ 미리보기 초기화', yes:'초기화' });
  }
  function ssPvOpen(show){
    var ov=document.getElementById('ssPvOverlay'); if(!ov) return;
    var wasOpen=ov.classList.contains('on');
    ov.classList.toggle('on', !!show);
    /* 닫으면(취소·✕) 연결 '예정' 은 버린다 — 저장하지 않고 나갔으니 아무것도 남으면 안 된다.
       ★2026-08-28 요청 「생성 안 하고 나가도 초기화 되게」 — 담은 파일 목록도 함께 비운다.
         [작성] 을 누르지 않고 닫은 것은 <그만두겠다>는 뜻이다. 남겨 두면 다음에 열 때
         지난 파일이 그대로 있어, 새로 담은 것과 섞인 채로 반영될 위험이 있다.
         ⚠[작성] 경로(ssDoApply)도 이 함수로 닫는다 — 그래서 저장에 쓸 값은 <닫기 전에> 챙겨 둔다.
         ※[이력] 종전(2026-08-01)에는 '이어서 보려던 경우'를 위해 일부러 남겼다. 이번 지시로 뒤집는다. */
    if(!show){
      ssXrefPendClear(); ssXrefPopClose();
      if(ssPvList.length){ ssPvSkipAutoPick=true; ssPvReset(); }
    }
    if(show && !wasOpen){
      // 아직 아무 파일도 안 읽은 상태로 열릴 수 있다(버튼이 곧바로 이 모달을 연다) → 우측 빈칸 대신 안내
      if(!ssPvWb){
        var _t=document.getElementById('ssPvTbl'), _f=document.getElementById('ssPvFile');
        var _e=document.getElementById('ssPvErr'); if(_e) _e.innerHTML='';
        var _x=document.getElementById('ssPvXref'); if(_x) _x.innerHTML=''; ssXrefUnmap=[]; ssXrefPendClear();
        _sxLastNew=-1;   // 파일이 바뀌면 미연결 알림을 처음부터 다시 깜박인다
        if(_f) _f.textContent='-';
        if(_t) _t.innerHTML='';
        ssPvHintInfo();
      }
      try{ ssPvHelp(localStorage.getItem('ssPvHelpOpen')==='1'); }catch(e){ ssPvHelp(false); }   // 도움말은 기본 접힘(지난번 펼쳐 뒀으면 그대로)
      /* ★[작성] 직후·[초기화] 직후 한 번은 자동선택을 건너뛴다 — 안 그러면 방금 내린 그 파일이
           폴더에서 '최신' 이라 다시 열자마자 그대로 불려 와, 비워 둔 뜻이 없어진다(2026-08-01 요청). */
      /* 좌측 패널(폴더의 엑셀·오늘 올린 이력)은 2026-08-28 요청으로 감췄다 —
         감춰 둔 동안은 폴더 스캔·이력 조회를 하지 않는다(보이지도 않는 것을 위해 서버를 부르지 않는다).
         되살리려면 JSP 의 #ssPvSide 에서 display:none 만 빼면 이 아래도 다시 돈다. */
      var _sideEl=document.getElementById('ssPvSide');
      var _sideOn=!!_sideEl && _sideEl.style.display!=='none';
      ssAutoPick = _sideOn && !ssPvSkipAutoPick; ssPvSkipAutoPick=false;
      if(_sideOn){
        ssHistRefresh();                  // 열 때만 폴더 목록 로드(파일 클릭마다 재스캔 방지)
        ssUpHistLoad();                   // 좌측 하단 업로드 이력(오늘·3일)도 열 때 1회 갱신
      }
      /* 해석 가능한 코드 집합(XREF ∪ 우리 품목코드) — 모달 열 때 1회.
         늦게 도착해도 되도록 도착 시 미리보기를 한 번 다시 그린다(파일이 이미 골라져 있으면). */
      ssXrefLoad(function(){ ssXrefRefresh(); });
    }
  }

  // 셀 표시값 — 날짜는 엑셀처럼 YYYY-MM-DD(시간 있으면 포함)
  function ssCellDisp(v){
    if(v instanceof Date && !isNaN(v)){
      var Y=v.getFullYear(), M=ssPad(v.getMonth()+1), D=ssPad(v.getDate());
      var h=v.getHours(), m=v.getMinutes(), s=v.getSeconds();
      return (h||m||s) ? (Y+'-'+M+'-'+D+' '+ssPad(h)+':'+ssPad(m)+':'+ssPad(s)) : (Y+'-'+M+'-'+D);
    }
    return (v==null?'':(''+v));
  }
  /* ===== 거래처 코드 점검 리포트 (2026-08-01) =============================================
     매핑이 틀리면 ①재고에서 빠지고 ②단가가 튀고 ③확인 없이 출고가 나가고 ④재고가 음수가 된다.
     그 네 신호를 서버(selectXrefAudit)에서 한 번에 받아 그대로 보여 준다. 고치는 곳은
     상품관리 [거래처 코드] 탭 / 업로드 프리뷰의 [연결] 이고, 여기는 조회 전용이다.
     ========================================================================================= */
  var xaAll=[], xaView=[], xaShown=0, XA_PAGE=200, xaBound=false;
  function xaLoad(){
    var days=((document.getElementById('xaDays')||{}).value)||'30';
    var tb=document.getElementById('xaBody');
    if(!tb) return;
    tb.innerHTML='<tr><td colspan="10" style="text-align:center;color:#8a97a3;padding:14px">조회 중…</td></tr>';
    fetch(KONET_CTX+'/prod/xrefAudit.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'matchScore='+encodeURIComponent(days) })
      .then(function(r){ return r.json(); })
      .then(function(j){ xaAll=(j&&j.data)||[]; xaDraw(); xaBind(); })
      .catch(function(e){ xaAll=[]; tb.innerHTML='<tr><td colspan="10" style="text-align:center;color:#c0392b;padding:14px">조회 오류: '+ssEscHtml(e.message)+'</td></tr>'; });
  }
  /* 구분·검색으로 거르고 처음 200건만 그린다 — 수백 건을 한 번에 그리면 화면이 굳는다.
     바닥에 닿으면 다음 묶음을 이어붙인다(이 프로젝트의 목록 화면들과 같은 방식). */
  function xaDraw(){
    var gb=((document.getElementById('xaGb')||{}).value)||'';
    var q=(((document.getElementById('xaFind')||{}).value)||'').trim().toLowerCase();
    xaView = xaAll.filter(function(o){
      if(gb && String(o.matchWhy||'').indexOf(gb)!==0) return false;
      if(!q) return true;
      return [o.extItemCd,o.extItemNm,o.prodCd,o.prodNm].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
    });
    /* ★구분 이름 그대로 센다 — ①이 '미매핑' 과 '재집계 대기' 로 갈리므로 첫 글자로 묶으면
         전혀 다른 두 가지가 한 숫자로 합쳐진다(2026-08-01). */
    var c={}; xaAll.forEach(function(o){ var k=(o.matchWhy||'-'); c[k]=(c[k]||0)+1; });
    var sum=document.getElementById('xaSum');
    if(sum){
      sum.innerHTML = xaAll.length
        ? Object.keys(c).sort().map(function(k){
            var col = (k.indexOf('미매핑')>=0) ? '#c0392b'
                    : (k.indexOf('재집계')>=0) ? '#1f6fb3'
                    : (k.indexOf('연결 처리')>=0) ? '#137a6c'
                    : (k.indexOf('재고 음수')>=0) ? '#b3760f' : '#5a6b7a';
            return '<span style="margin-right:16px;color:'+col+'">'+ssEscHtml(k)+' <b>'+c[k]+'</b>건</span>'; }).join('')
        : '<span style="color:#137a6c">✅ 이상 없습니다</span>';
    }
    xaShown = 0;
    document.getElementById('xaBody').innerHTML='';
    if(!xaView.length){
      document.getElementById('xaBody').innerHTML='<tr><td colspan="10" style="text-align:center;color:#8a97a3;padding:14px">'
        + (xaAll.length?'조건에 맞는 항목이 없습니다.':'✅ 이상 없습니다.')+'</td></tr>';
      xaPager(); return;
    }
    xaMore();
    var w=document.getElementById('xaWrap'); if(w) w.scrollTop=0;
  }
  function xaRowHtml(o){
    var urgent = (o.matchWhy||'').indexOf('①')===0;
    return '<tr id="xa-r-'+xaAll.indexOf(o)+'"'+(urgent?' style="background:#fff6f6"':'')+'>'
      + '<td>'+ssEscHtml(o.matchWhy)+'</td>'
      + '<td><b>'+ssEscHtml(o.extItemCd)+'</b></td>'
      + '<td style="text-align:left">'+ssEscHtml(o.extItemNm)+'</td>'
      + '<td>'+ssEscHtml(o.prodCd||'')+'</td>'
      + '<td style="text-align:left">'+ssEscHtml(o.prodNm||'')+'</td>'
      + '<td>'+ssEscHtml(o.vendorNm||'')+'</td>'
      + '<td>'+ssEscHtml(o.lastDt||'')+'</td>'
      + '<td style="text-align:right">'+ssEscHtml(o.useQty||'')+'</td>'
      + '<td style="text-align:left;color:#5a6b7a">'+ssEscHtml(o.remark||'')+'</td>'
      + '<td style="white-space:nowrap">'+xaActHtml(o)+'</td></tr>';
  }
  /* 구분에 따라 할 수 있는 일이 다르다 — 아무 데나 같은 버튼을 두면 헷갈린다 */
  function xaActHtml(o){
    if(o._done) return '<span style="color:#137a6c;font-weight:700">✔ 완료</span>';   // 이미 처리한 줄
    var i=xaAll.indexOf(o), gb=(o.matchWhy||'').slice(0,1);
    var B=function(act,txt,col){ return '<span class="xa-b" data-act="'+act+'"'+(col?' style="color:'+col+'"':'')
        +' onclick="xaAct('+i+',\''+act+'\')">'+txt+'</span>'; };
    /* ★①이라도 상품마스터에 같은 코드가 있으면(우리 코드가 채워져 있으면) 연결할 일이 아니다 —
         [출고반영 재집계] 한 번이면 해결된다. 버튼 대신 그렇게 안내한다(2026-08-01 지적). */
    if(gb==='①'){
      return o.prodCd
        ? '<span style="color:#1f6fb3;font-size:11.5px" title="상품마스터에 같은 코드가 있습니다. 연결할 필요 없이 재고 관리 ▸ 재고현황 ▸ [🔄 출고반영 재집계] 한 번이면 해석됩니다.">재집계로 해결</span>'
        : B('link','연결 ▾');
    }
    if(gb==='②') return (o.xrefSeq ? B('link','수정 ▾')+' '+B('unlink','해제','#c0392b') : '');
    if(gb==='③') return B('confirm','확인','#137a6c')+' '+B('link','수정 ▾')+' '+B('unlink','해제','#c0392b');
    return '';   // ④ 재고 음수 — 매핑 문제가 아닐 수 있다(입고 누락). 버튼을 주지 않는다
  }
  function xaMore(all){
    if(xaShown>=xaView.length) return;
    var to = all ? xaView.length : Math.min(xaShown+XA_PAGE, xaView.length), h='';
    for(var i=xaShown;i<to;i++) h += xaRowHtml(xaView[i]);
    document.getElementById('xaBody').insertAdjacentHTML('beforeend', h);
    xaShown = to; xaPager();
  }
  function xaPager(){
    var el=document.getElementById('xaPager'); if(!el) return;
    if(xaShown>=xaView.length){
      el.innerHTML = xaView.length ? ('총 <b>'+xaView.length+'</b>건 — 모두 표시됨'
        + (xaView.length<xaAll.length ? ' <span style="color:#9aa7b3">(전체 '+xaAll.length+'건 중)</span>' : '')) : '';
      return;
    }
    el.innerHTML = xaShown+' / <b>'+xaView.length+'</b>건 — 아래로 스크롤하면 이어서 나옵니다'
      + ' <button class="btn-line" style="height:24px;margin-left:8px;font-size:12px" onclick="xaMore(true)">모두 표시</button>';
  }
  /* ===== 점검 화면에서 바로 고치기 (2026-08-01 요청) =====================================
     종전에는 '현상만' 보여 주고 고치려면 상품관리로 옮겨 가야 했다. 여기서 끝내게 한다.
       ① 미매핑   → [연결]           (연결 팝업 · 즉시 저장)
       ② 단가 이탈 → [수정]·[해제]    (매핑이 틀렸을 가능성)
       ③ 확인 필요 → [확인] + [수정]·[해제]
       ④ 재고 음수 → 매핑 문제가 아닐 수 있어(입고 누락) 버튼을 주지 않는다
     ======================================================================================== */
  function _xaPost(url, body){
    return fetch(KONET_CTX+''+url, { method:'POST', credentials:'same-origin',
             headers:{'Content-Type':'application/json'}, body: JSON.stringify(body) })
      .then(function(r){ return r.text().then(function(t){ return {ok:r.ok,t:t}; }); });
  }
  /* after 를 주면 목록 전체를 다시 읽지 않는다 — 63건을 연달아 처리할 때 매번 재조회하면
     화면이 튀고 느리다. 처리한 줄만 '완료'로 바꾸고, 숫자는 [새로고침] 때 맞춘다. */
  function ssXrefSaveNow(u, prodSeq, prodCd, prodNm, after){
    var first = u.xrefSeq ? _xaPost('/prod/xrefDelete.do', { xrefSeq:u.xrefSeq })
                          : Promise.resolve({ok:true});
    first.then(function(x0){
      if(!x0.ok){ ssToast('⚠️ 기존 연결 해제 실패 — '+x0.t); return; }
      return _xaPost('/prod/xrefSave.do', { prodSeq:prodSeq, prodCd:prodCd,
               extItemCd:u.code, extItemNm:u.item, confirmYn:'N' })
        .then(function(x){
          if(!x.ok){ ssToast('⚠️ 연결 저장 실패 — '+x.t); return; }
          ssXrefPopClose();
          if(window._toast) _toast('연결했습니다 — '+u.code+' → '+prodCd+' (과거분도 반영)','ok');
          if(after) after(); else xaLoad();
        });
    });
  }
  /* 처리한 줄 — 지우지 않고 '완료'로 바꿔 둔다. 몇 개를 처리했는지 눈으로 보이는 게 낫다. */
  function xaRowDone(i, prodCd){
    xaSubRemove(i);
    var o=xaAll[i]; if(o) o._done=prodCd;
    var tr=document.getElementById('xa-r-'+i); if(!tr) return;
    tr.style.background='#f2faf7'; tr.style.opacity='.75';
    var td=tr.children;
    if(td.length>=10){
      td[3].innerHTML='<b>'+ssEscHtml(prodCd)+'</b>';
      td[8].innerHTML='<span style="color:#137a6c">연결 완료 — [새로고침] 하면 목록에서 빠집니다</span>';
      td[9].innerHTML='<span style="color:#137a6c;font-weight:700">✔ 완료</span>';
    }
  }
  /* ★후보를 그 행 '밑에' 펼친다 (2026-08-01 요청) — 63건을 팝업 63번 여는 건 못 할 일이다.
       한 번 조회한 후보는 캐시해 두고, 다시 누르면 접는다. 팝업(직접 찾기)은 후보가 없을 때만 쓴다. */
  var xaCand={};
  function xaSubRemove(i){
    Array.prototype.forEach.call(document.querySelectorAll('tr.xa-sub[data-for="'+i+'"]'), function(t){ t.parentNode.removeChild(t); });
  }
  function xaSubDraw(i, cands){
    xaSubRemove(i);
    var tr=document.getElementById('xa-r-'+i); if(!tr) return;
    var o=xaAll[i], html;
    if(cands===null){
      html='<tr class="xa-sub" data-for="'+i+'"><td colspan="10" style="padding:6px 26px;color:#8a97a3">후보 찾는 중…</td></tr>';
    } else if(!cands.length){
      html='<tr class="xa-sub" data-for="'+i+'"><td colspan="10" style="padding:6px 26px;color:#8a97a3">'
        +'비슷한 품목을 못 찾았습니다 — <span class="xa-b" onclick="xaAct('+i+',\'find\')">직접 찾기</span></td></tr>';
    } else {
      /* 펼친 후보 묶음 맨 위에 접기 줄 — 후보가 여러 개면 아래 버튼이 화면 밖으로 나갈 수 있다 */
      html='<tr class="xa-sub" data-for="'+i+'"><td colspan="10" style="padding:3px 26px;background:#f7fafb">'
        + '<span style="display:inline-block;width:14px;color:#9aa7b3">┌</span>'
        + '<span style="color:#6b7a89;font-size:12px">비슷한 품목 '+cands.length+'개 — 단가·재고를 보고 고르세요</span>'
        + ' <span class="xa-b" style="margin-left:8px" onclick="xaAct('+i+',\'link\')">접기 ▴</span></td></tr>'
        + cands.map(function(c){
        var dead=(!c.curQty||Number(c.curQty)===0) && !c.lastOutDt;
        return '<tr class="xa-sub" data-for="'+i+'"'+(dead?' style="opacity:.6"':'')+'>'
          + '<td colspan="10" style="padding:4px 26px;text-align:left">'
          +   '<span style="display:inline-block;width:14px;color:#9aa7b3">└</span>'
          +   '<span style="display:inline-block;width:110px;color:#137a6c;font-weight:700">'+ssEscHtml(c.prodCd)+'</span>'
          +   '<span style="display:inline-block;width:330px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;vertical-align:bottom" title="'+ssEscHtml(c.prodNm)+'">'+ssEscHtml(c.prodNm)+'</span>'
          +   '<span style="display:inline-block;width:170px;color:#6b7a89;font-size:12px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;vertical-align:bottom">'+ssEscHtml(c.extSpec||'')+'</span>'
          +   '<span style="display:inline-block;width:80px;text-align:right" title="판매단가">'+_num(c.salePrice)+'</span>'
          +   '<span style="display:inline-block;width:70px;text-align:right" title="현재고">'+_num(c.curQty)+'</span>'
          +   '<span style="display:inline-block;width:60px;text-align:right;color:#6b7a89" title="최근 출고">'+_dt(c.lastOutDt)+'</span>'
          +   '<span style="display:inline-block;width:100px;color:#b3760f;font-size:12px;font-weight:600;padding-left:10px">'+ssEscHtml(c.matchWhy||'')+'</span>'
          +   '<span class="xa-b" onclick="xaPick('+i+','+c.prodSeq+',\''+ssEscHtml(c.prodCd)+'\')">연결</span>'
          + '</td></tr>';
      }).join('')
      + '<tr class="xa-sub" data-for="'+i+'"><td colspan="10" style="padding:2px 26px 6px">'
      +   '<span style="display:inline-block;width:14px"></span>'
      +   '<span class="xa-b" onclick="xaAct('+i+',\'find\')">직접 찾기…</span></td></tr>';
    }
    tr.insertAdjacentHTML('afterend', html);
  }
  /* 펼침/접힘에 따라 버튼 글자를 바꾼다 — 같은 버튼이 토글이라는 걸 글자로 보여 준다 */
  function xaBtnState(i, open){
    var tr=document.getElementById('xa-r-'+i); if(!tr) return;
    var b=tr.querySelector('.xa-b[data-act="link"]'); if(!b) return;
    var gb=((xaAll[i]||{}).matchWhy||'').slice(0,1);
    b.textContent = open ? '접기 ▴' : (gb==='①' ? '연결 ▾' : '수정 ▾');
  }
  /* 도움말 — 접힘이 기본, 펼쳐 뒀으면 다음에도 그대로(업로드 모달 도움말과 같은 방식) */
  function xaHelp(show){
    var box=document.getElementById('xaHelp'), btn=document.getElementById('xaHelpBtn'); if(!box) return;
    var on = (show===undefined) ? (box.style.display==='none') : !!show;
    box.style.display = on ? 'block' : 'none';
    if(btn) btn.textContent = on ? '✕ 도움말 닫기' : 'ℹ️ 도움말';
    try{ localStorage.setItem('xaHelpOpen', on?'1':'0'); }catch(e){}
  }
  function xaCollapseAll(){
    Array.prototype.forEach.call(document.querySelectorAll('tr.xa-sub'), function(t){ t.parentNode.removeChild(t); });
    Array.prototype.forEach.call(document.querySelectorAll('#xaBody .xa-b[data-act="link"]'), function(b){
      var tr=b.closest ? b.closest('tr') : null; if(!tr) return;
      var i=+String(tr.id||'').replace('xa-r-','');
      var gb=((xaAll[i]||{}).matchWhy||'').slice(0,1);
      b.textContent = (gb==='①' ? '연결 ▾' : '수정 ▾');
    });
  }
  function xaExpand(i){
    if(document.querySelector('tr.xa-sub[data-for="'+i+'"]')){ xaSubRemove(i); xaBtnState(i,false); return; }   // 토글 = 접기
    var o=xaAll[i]; if(!o) return;
    xaBtnState(i,true);
    if(xaCand[o.extItemCd]){ xaSubDraw(i, xaCand[o.extItemCd]); return; }
    xaSubDraw(i, null);
    fetch(KONET_CTX+'/prod/xrefCandidates.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'extItemCd='+encodeURIComponent(o.extItemCd)+'&extItemNm='+encodeURIComponent(o.extItemNm||'') })
      .then(function(r){ return r.json(); })
      .then(function(j){ var c=(j&&j.data)||[]; xaCand[o.extItemCd]=c; xaSubDraw(i, c); })
      .catch(function(){ xaCand[o.extItemCd]=[]; xaSubDraw(i, []); });
  }
  /* 펼쳐진 후보에서 바로 연결 */
  function xaPick(i, prodSeq, prodCd){
    var o=xaAll[i]; if(!o) return;
    ssXrefSaveNow({ code:o.extItemCd, item:o.extItemNm||'', xrefSeq:o.xrefSeq||null }, prodSeq, prodCd, '',
                  function(){ xaRowDone(i, prodCd); });
  }
  /* 처리한 줄 공통 표시 — 확인/해제도 연결과 같은 방식으로 제자리에서 끝낸다 */
  function xaRowMark(i, txt, col){
    xaSubRemove(i);
    var o=xaAll[i]; if(o) o._done=txt;
    var tr=document.getElementById('xa-r-'+i); if(!tr) return;
    tr.style.background='#f7f9fa'; tr.style.opacity='.75';
    var td=tr.children;
    if(td.length>=10){
      td[8].innerHTML='<span style="color:'+(col||'#137a6c')+'">'+txt+' — [새로고침] 하면 목록에서 빠집니다</span>';
      td[9].innerHTML='<span style="color:'+(col||'#137a6c')+';font-weight:700">✔ 완료</span>';
    }
  }
  function xaAct(i, act){
    var o=xaAll[i]; if(!o) return;
    if(act==='link'){ xaExpand(i); return; }              // 팝업 대신 행 밑에 펼친다
    if(act==='find'){                                     // 후보가 없거나 더 찾고 싶을 때만 팝업
      ssXrefOpenFor({ code:o.extItemCd, item:o.extItemNm||'', zone:o.vendorNm||'',
                      xrefSeq:o.xrefSeq || null,
                      cur: o.prodCd ? { prodCd:o.prodCd, prodNm:o.prodNm||'' } : null }, true);
      return;
    }
    if(act==='confirm'){
      _xaPost('/prod/xrefConfirm.do', { xrefSeq:o.xrefSeq }).then(function(x){
        if(!x.ok){ ssToast('⚠️ '+x.t); return; }
        if(window._toast) _toast('확인했습니다 — '+o.extItemCd,'ok');
        xaRowMark(i, '확인 완료');
      });
      return;
    }
    if(act==='unlink'){
      ssConfirm('연결을 해제할까요?<br><b>'+ssEscHtml(o.extItemCd)+'</b> → '+ssEscHtml(o.prodCd||'')
        +'<div style="margin-top:6px;font-size:12.5px;color:#5a6b7a">이 코드로 반영된 출고·정산도 함께 되돌리고 재고를 다시 계산합니다.</div>',
        function(){
          _xaPost('/prod/xrefDelete.do', { xrefSeq:o.xrefSeq }).then(function(x){
            if(!x.ok){ ssToast('⚠️ '+x.t); return; }
            if(window._toast) _toast('해제했습니다 — '+o.extItemCd,'ok');
            xaRowMark(i, '연결 해제됨', '#c0392b');
          });
        });
    }
  }
  function xaBind(){
    var w=document.getElementById('xaWrap'); if(!w||xaBound) return; xaBound=true;
    w.addEventListener('scroll', function(){
      if(xaShown>=xaView.length) return;
      if(w.scrollTop + w.clientHeight >= w.scrollHeight - 40) xaMore();
    });
    /* 줄 선택 표시 (2026-08-07 요청) — 줄이 많아 가로로 눈이 흐르면 어느 줄을 보던 중인지 놓친다.
       ★위임으로 건다 — 줄은 스크롤에 따라 이어 붙으므로(xaMore) 줄마다 걸면 새 줄에는 안 걸린다.
       [연결 ▾] 같은 작업 글자에는 각자 onclick 이 따로 있고, 눌러도 줄 표시가 같이 되는 게 자연스럽다. */
    w.addEventListener('click', function(e){
      var tr=e.target; while(tr && tr.tagName!=='TR') tr=tr.parentNode;
      if(!tr || !tr.id || tr.id.indexOf('xa-r-')!==0) return;
      var prev=w.querySelector('tbody tr.xa-on'); if(prev) prev.classList.remove('xa-on');
      tr.classList.add('xa-on');
    });
  }

  /* ===== 미매핑 품목 연결 (2026-08-01) =====================================================
     거래처(출고장)는 같은 물건을 자기 코드·자기 품명으로 요청한다. 종전에는 그 표기마다
     상품마스터에 '가상코드'를 새로 등록해야 했고 그래서 재고가 갈라졌다.
     이제 코네트 품목은 하나로 두고 (거래처 코드 → 우리 품목) 매핑만 TBL_PROD_XREF 에 쌓는다.

     화면이 하는 일은 '해석되지 않는 코드를 저장 전에 알려주고 그 자리에서 연결'하는 것뿐이다.
       · 해석 규칙은 서버와 동일 : ① XREF 에 등록된 거래처 코드 ② 우리 PROD_CD 와 같은 코드
         → 둘 다 아니면 미매핑. (②가 있어서 코드가 같은 품목은 등록이 아예 필요 없다)
       · ★저장을 막지 않는다. 원본은 그대로 들어가고 그 행만 재고 반영이 보류된다.
       · 연결하면 서버(saveXref)가 과거 업로드분까지 소급으로 채우고 재고를 다시 만든다.
     ========================================================================================= */
  var ssXrefSet=null;      // 해석 가능한 코드 집합 (XREF 등록분 ∪ 우리 품목코드)
  var ssXrefUnmap=[];      // 이번 파일의 미매핑 [{code,item}]
  var ssXrefProds=null;    // 우리 품목 목록(연결 팝업 검색용 — 처음 열 때 1회)

  /* ssXrefSet = 해석 가능한 코드 전체(연결분 ∪ 우리 품목코드) — 미매핑 판정용
     ssXrefMap = 그중 **연결(XREF)로 잡힌 것만** — 이 파일에서 연결해 둔 내역을 보여주고
                 거기서 바로 수정·해제하려면 xrefSeq 까지 들고 있어야 한다(2026-08-01 요청) */
  var ssXrefMap={};
  /* ssXrefExt = 상품코드등록 화면에서 붙여 둔 **거래처 매칭코드**(TBL_EXT_ITEM_MST) — 2026-08-01 추가.
     서버 해석이 XREF → 매칭코드 → 코드직결 3패스로 바뀌었으므로, 미리보기도 매칭코드를 알아야
     '해석될 코드'를 미연결이라고 잘못 경고하지 않는다. 여기 있는 코드는 '연결됨'으로 본다. */
  var ssXrefExt={};
  function ssXrefLoad(cb){
    var ctx=KONET_CTX+'', set={}, map={}, ext={}, left=3;
    function done(){ if(--left===0){ ssXrefSet=set; ssXrefMap=map; ssXrefExt=ext; if(cb) cb(); } }
    fetch(ctx+'/prod/extItemList.do', { method:'POST', credentials:'same-origin',
             headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){
        ((j&&j.data)||[]).forEach(function(o){
          var k=String(o.extItemCd||'').trim();
          if(!k || !o.prodCd) return;              // 상품을 안 고른 줄은 해석에 안 쓰인다(미연결 그대로)
          set[k]=1;
          ext[k]={ prodCd:o.prodCd, prodNm:o.prodNm||'', vendorNm:o.vendorNm||'', extItemNm:o.extItemNm||'' };
        });
        done();
      })
      .catch(function(){ done(); });
    fetch(ctx+'/prod/xrefList.do', { method:'POST', credentials:'same-origin',
             headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){
        ((j&&j.data)||[]).forEach(function(o){
          var k=String(o.extItemCd||'').trim(); if(!k) return;
          set[k]=1;
          map[k]={ xrefSeq:o.xrefSeq, prodCd:o.prodCd, prodNm:o.prodNm||'', confirmYn:o.confirmYn,
                   vendorNm:o.vendorNm||'', extItemNm:o.extItemNm||'' };
        });
        done();
      })
      .catch(function(){ done(); });   // 조회 실패해도 화면은 살려 둔다
    fetch(ctx+'/prod/prodList.do', { method:'POST', credentials:'same-origin',
             headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'findData=' })
      .then(function(r){ return r.json(); })
      .then(function(j){ ((j&&j.data)||[]).forEach(function(o){ var k=String(o.prodCd||'').trim(); if(k) set[k]=1; }); done(); })
      .catch(function(){ done(); });
  }

  /* 이번 파일에서 해석 안 되는 코드만 (코드별 1건으로 묶는다 — 행 단위로 늘어놓으면 수백 줄이 된다) */
  var ssXrefSeen=0;        // 이번 파일의 품목코드 종수(중복 제외) — 결과를 눈으로 확인시키기 위한 값
  var ssXrefLinked=[];     // 이 파일의 코드 중 '연결(XREF)로 잡힌 것' — 여기서 수정·해제한다
  var ssXrefExtHit=[];     // 이 파일의 코드 중 '거래처 매칭코드'로 해석되는 것 (2026-08-01)
                           //   ★수정·해제는 여기서 안 한다 — 상품코드등록 화면이 주인이다. 숫자로만 알린다.
  function ssXrefScan(rows){
    ssXrefUnmap=[]; ssXrefLinked=[]; ssXrefExtHit=[]; ssXrefSeen=0;
    if(!ssXrefSet) return;                       // 아직 목록이 안 왔으면 조용히 넘어간다
    var seen={}, all={};
    (rows||[]).forEach(function(r){
      var cd=(r.code||'').trim();
      if(!cd) return;                            // 품목코드가 없는 양식은 이 기능 대상이 아니다
      if(all[cd]) { if(seen[cd]) seen[cd].n++; return; }
      all[cd]=1; ssXrefSeen++;
      /* 연결로 잡힌 코드 — 우리 코드와 같아서 그냥 붙는 것(코드 직결)은 대상이 아니다.
         '사람이 이어 붙인 것'만 보여줘야 수정할 거리가 눈에 띈다. */
      if(ssXrefMap[cd]){ ssXrefLinked.push({code:cd, item:r.item||'', info:ssXrefMap[cd]}); return; }
      /* 거래처 매칭코드로 해석되는 코드 — 서버가 2차 패스에서 이 코드로 상품을 찾는다.
         미연결 경고 대상이 아니다(경고하면 '이미 등록했는데 또 물어본다'가 된다). */
      if(ssXrefExt[cd]){ ssXrefExtHit.push({code:cd, item:r.item||'', info:ssXrefExt[cd]}); return; }
      if(ssXrefSet[cd] || ssXrefPend[cd]) return;   // 코드 직결이거나 이번에 연결하기로 한 코드
      seen[cd]={code:cd, item:r.item||'', zone:r.zone||'', n:1};
      ssXrefUnmap.push(seen[cd]);
    });
  }

  /* ★연결용 그리드를 없애고 '미리보기 표' 안에서 끝낸다 (2026-08-01 요청).
       종전에는 위에 연결 전용 그리드가 따로 있어, 같은 품목코드를 위·아래 두 표에서 두 번 봐야 했다.
       이제 위에는 **숫자 한 줄**만 남기고, 아래 미리보기 표의 **품목코드 칸을 직접 누른다.**
         · 미연결   = 빨강 + 밑줄 (누를 수 있다는 신호)
         · 연결 예정 = 초록
         · 연결됨    = 옅은 청록 (수정·해제하러 들어갈 수 있다)
         · 코드직결  = 아무 표시 없음 — 우리 코드와 같아 그냥 붙는 것이라 손댈 거리가 아니다
       누르면 그 행 밑에 후보가 펼쳐진다(품목코드(매핑) 화면과 같은 방식). */
  /* '미연결 행만' 은 한 번 켜면 다음 파일·다음 날에도 켜져 있다 — 매일 하는 일이라 매번 다시 켜게 하면 번거롭다 */
  var ssXrefOnlyNew=(function(){ try{ return localStorage.getItem('sxOnlyNew')==='1'; }catch(e){ return false; } })();
  var ssXrefBadSet={};   // 미연결 코드 집합 — 미리보기 표가 칸을 칠할 때 본다
  var _sxLastNew=-1;     // 직전 미연결 종수 — 숫자가 바뀔 때만 깜박이게 하려고 기억한다
  var ssPvMaxC=0;        // 펼침 줄의 colspan 계산용

  /* 위쪽 한 줄 — 숫자와 '미연결 행만' 체크만 있다. 표는 아래 미리보기가 겸한다. */
  function ssXrefRender(){
    var box=document.getElementById('ssPvXref'); if(!box) return;
    if(!ssXrefSet){ box.innerHTML='<div style="font-size:12.5px;color:#8a9199;margin-bottom:8px">⏳ 품목 목록을 불러오는 중…</div>'; return; }

    ssXrefBadSet={};
    ssXrefUnmap.forEach(function(u){ ssXrefBadSet[u.code]=1; });
    var nNew=ssXrefUnmap.length, nPend=Object.keys(ssXrefPend).length, nLink=ssXrefLinked.length,
        nExt=ssXrefExtHit.length;

    if(!ssXrefSeen){
      box.innerHTML='<div class="ss-pverr dim" style="color:#8a9199">ℹ️ 품목코드 칸을 찾지 못해 매핑 검사를 건너뜁니다</div>';
      return;
    }
    /* ★숫자는 언제나 '이 파일 전체' 기준이다 — 체크를 켜도 그대로 (2026-08-01 요청).
         걸러진 목록 기준으로 바뀌면 '몇 개 남았나'를 볼 수가 없다. */
    var head = '<span style="font-weight:700">🔗 품목코드 연결</span>'
      + ' <span style="color:#8a97a3">이 파일 '+ssXrefSeen+'종</span>'
      /* ★미연결이 있으면 살짝 깜박인다 (2026-08-01 요청) — 이 줄은 '인식 완료' 초록 알림 바로 밑이라
           그냥 두면 다 잘된 줄 알고 [작성] 을 눌러 버린다. 이 프로젝트의 '이전 자료' 알림과 같은 방식:
           .ss-blink = 1초 × 10회 뒤 빨강 그대로 멈춘다(계속 깜박이면 눈에 거슬린다). */
      + (nNew  ? ' <span'+(nNew!==_sxLastNew?' class="ss-blink"':'')+' style="color:#c0392b;font-weight:700;margin-left:10px">⚠ 미연결 '+nNew+'</span>' : '')
      + (nPend ? ' <span style="color:#137a6c;font-weight:700;margin-left:10px">저장 예정 '+nPend+'</span>' : '')
      + (nLink ? ' <span style="color:#6b7a89;margin-left:10px">연결됨 '+nLink+'</span>' : '')
      /* 상품코드등록 화면에 붙여 둔 매칭코드로 풀리는 것 — 여기서 손댈 거리가 아니라 숫자로만 알린다 */
      + (nExt  ? ' <span style="color:#274b8f;margin-left:10px" title="상품코드등록 화면의 [거래처 매칭코드]로 상품이 정해집니다.">매칭코드 '+nExt+'</span>' : '')
      + (nNew  ? ' <span style="color:#7a3b34;margin-left:12px;font-size:13px">— 아래 표의 <b style="color:#c0392b">빨간 품목코드</b>를 누르면 연결합니다</span>'
               : ' <span style="color:#137a6c;margin-left:12px;font-size:13px">— 모두 우리 품목으로 연결됩니다</span>')
      + '<label style="margin-left:auto;font-size:13px;color:#5a6b7a;cursor:pointer;white-space:nowrap"'
      +   ' title="품목코드가 미연결·연결예정인 행만 남기고 감춥니다. 위 숫자는 파일 전체 기준 그대로입니다.">'
      +   '<input type="checkbox" id="sxOnlyNew"'+(ssXrefOnlyNew?' checked':'')+' onchange="ssXrefOnlyToggle(this)"'
      +   ' style="vertical-align:-2px;margin-right:5px;width:14px;height:14px">미연결 행만</label>';

    /* ★글자를 한 단계 키운다 (2026-08-01 요청) — .ss-pverr 기본 12.5px 는 오류내역 목록용 크기라
         이 줄처럼 '숫자를 읽는' 용도에는 작았다. 이 줄만 키우고 오류내역은 그대로 둔다. */
    box.innerHTML = '<div class="ss-pverr'+(nNew?' warn':' good')+'" style="margin-bottom:8px;font-size:14px">'
      + '<div style="display:flex;align-items:center;gap:8px">'+head+'</div></div>';
    /* 숫자가 바뀔 때만 다시 깜박인다 — '미연결 행만' 체크를 껐다 켤 때마다 재시작하면 거슬린다
       (이력 재렌더마다 재시작하지 않는 ssBackMsgUpd 와 같은 규칙). */
    _sxLastNew = nNew;
  }
  function ssXrefOnlyToggle(el){ ssXrefOnlyNew = !!(el && el.checked);
    try{ localStorage.setItem('sxOnlyNew', ssXrefOnlyNew?'1':'0'); }catch(e){}
    ssPvRender();          // 걸러내기는 미리보기 표가 한다
  }

  /* ===== 품목코드 칸을 누르면 그 행 밑에 후보가 펼쳐진다 =====================================
     품목코드(매핑) 화면(xaExpand)과 같은 방식이다. 매일 올리는 파일에서 서너 개씩 붙이는 일이라
     팝업을 띄우고·고르고·닫는 반복이 번거롭다는 지적(2026-08-01).
     후보가 마땅치 않을 때만 [직접 찾기…] 로 팝업을 연다.
     한 번 조회한 후보는 코드별로 캐시한다 — 같은 코드가 다음 파일에도 또 온다. */
  var ssXrefCand={};
  function ssXrefSubRemove(code){
    Array.prototype.forEach.call(document.querySelectorAll('#ssPvTbl tr.xrsub'+(code?'[data-code="'+code+'"]':'')),
      function(t){ t.parentNode.removeChild(t); });
  }
  function _sxQ(s){ return String(s==null?'':s).replace(/\\/g,'\\\\').replace(/'/g,"\\'"); }
  function _sxSub(code, inner){
    return '<tr class="xrsub" data-code="'+ssEscHtml(code)+'"><td class="rn"></td>'
         + '<td colspan="'+Math.max(1,ssPvMaxC)+'">'+inner+'</td></tr>';
  }
  function ssXrefSubDraw(r, code, cands){
    ssXrefSubRemove(code);
    var tr=document.getElementById('sspv-r-'+r); if(!tr) return;
    var pend=ssXrefPend[code], link=ssXrefMap[code], html;

    if(pend){                                     // 이미 고른 것 — 되돌리거나 다시 고른다
      var pl=(pend.op==='unlink')?'해제 예정':(pend.op==='relink'?'변경 예정':'연결 예정');
      html=_sxSub(code, '<span style="color:#137a6c;font-weight:700">'+pl+'</span>'
        + (pend.op==='unlink' ? ' <span style="color:#c0392b">연결 없음</span>'
                              : ' → <b style="color:#137a6c">'+ssEscHtml(pend.prodCd)+'</b> '+ssEscHtml(pend.prodNm))
        + ' <span style="color:#8a97a3;font-size:11.5px">· [작성] 할 때 저장됩니다</span>'
        + ' <span class="xr-b" style="margin-left:10px" onclick="ssXrefUndo(\''+_sxQ(code)+'\')">되돌리기</span>'
        + ' <span class="xr-b" onclick="ssXrefRepick('+r+',\''+_sxQ(code)+'\')">다시 고르기</span>');
      tr.insertAdjacentHTML('afterend', html); return;
    }
    if(link && !ssXrefBadSet[code]){               // 이미 연결된 코드 — 수정·해제
      html=_sxSub(code, '<span style="color:#137a6c">🔗 연결됨</span>'
        + ' → <b style="color:#137a6c">'+ssEscHtml(link.prodCd)+'</b> '+ssEscHtml(link.prodNm)
        + ' <span class="xr-b" style="margin-left:10px" onclick="ssXrefRepick('+r+',\''+_sxQ(code)+'\')">수정</span>'
        + ' <span class="xr-b" style="color:#c0392b" onclick="ssXrefUnlink(\''+_sxQ(code)+'\')">해제</span>');
      tr.insertAdjacentHTML('afterend', html); return;
    }
    if(cands===null){
      html=_sxSub(code, '<span style="color:#8a97a3">후보 찾는 중…</span>');
    } else if(!cands.length){
      html=_sxSub(code, '<span style="color:#8a97a3">비슷한 품목을 못 찾았습니다 — </span>'
        + '<span class="xr-b" onclick="ssXrefFindOpen(\''+_sxQ(code)+'\')">직접 찾기…</span>');
    } else {
      html=_sxSub(code, '<span style="color:#6b7a89">비슷한 품목 '+cands.length+'개 — 단가·재고를 보고 고르세요</span>'
            + ' <span class="xr-b" style="margin-left:8px" onclick="ssXrefSubRemove(\''+_sxQ(code)+'\')">접기 ▴</span>')
        + cands.map(function(c){
            var dead=(!c.curQty||Number(c.curQty)===0) && !c.lastOutDt;   // 재고도 거래도 없으면 옛 가상코드일 수 있다
            return _sxSub(code, (dead?'<span style="opacity:.55">':'<span>')
              +   '<span class="sx-c" style="width:14px;color:#9aa7b3">└</span>'
              +   '<span class="sx-c" style="width:106px;color:#137a6c;font-weight:700">'+ssEscHtml(c.prodCd)+'</span>'
              +   '<span class="sx-c" style="width:280px" title="'+ssEscHtml(c.prodNm)+'">'+ssEscHtml(c.prodNm)+'</span>'
              +   '<span class="sx-c" style="width:150px;color:#6b7a89">'+ssEscHtml(c.extSpec||'')+'</span>'
              +   '<span class="sx-c" style="width:76px;text-align:right" title="판매단가">'+_num(c.salePrice)+'</span>'
              +   '<span class="sx-c" style="width:64px;text-align:right" title="현재고">'+_num(c.curQty)+'</span>'
              +   '<span class="sx-c" style="width:56px;text-align:right;color:#6b7a89" title="최근 출고">'+_dt(c.lastOutDt)+'</span>'
              +   '<span class="sx-c" style="width:92px;color:#b3760f;font-weight:600;padding-left:10px">'+ssEscHtml(c.matchWhy||'')+'</span>'
              + '</span>'
              + '<span class="xr-b" onclick="ssXrefPick(\''+_sxQ(code)+'\','+c.prodSeq+',\''+_sxQ(c.prodCd)+'\',\''+_sxQ(c.prodNm)+'\')">연결</span>');
          }).join('')
        + _sxSub(code, '<span class="sx-c" style="width:14px"></span>'
            + '<span class="xr-b" onclick="ssXrefFindOpen(\''+_sxQ(code)+'\')">직접 찾기…</span>');
    }
    tr.insertAdjacentHTML('afterend', html);
  }
  /* 품목코드 칸 클릭 — 같은 코드가 이미 펼쳐져 있으면 접는다(토글).
     ★다른 코드는 접지 않는다 — 미연결은 열자마자 전부 펼쳐 두므로(ssXrefAutoExpand),
       하나 누를 때마다 나머지가 접히면 오히려 손이 더 간다. */
  function ssXrefCellClick(r, code){
    if(document.querySelector('#ssPvTbl tr.xrsub[data-code="'+code+'"]')){ ssXrefSubRemove(code); return; }
    if(ssXrefPend[code] || (ssXrefMap[code] && !ssXrefBadSet[code])){ ssXrefSubDraw(r, code, null); return; }
    if(ssXrefCand[code]){ ssXrefSubDraw(r, code, ssXrefCand[code]); return; }
    ssXrefSubDraw(r, code, null);
    var it=''; for(var i=0;i<ssXrefUnmap.length;i++) if(ssXrefUnmap[i].code===code) it=ssXrefUnmap[i].item||'';
    fetch(KONET_CTX+'/prod/xrefCandidates.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'extItemCd='+encodeURIComponent(code)+'&extItemNm='+encodeURIComponent(it) })
      .then(function(x){ return x.json(); })
      .then(function(j){ var c=(j&&j.data)||[]; ssXrefCand[code]=c; ssXrefSubDraw(r, code, c); })
      .catch(function(){ ssXrefCand[code]=[]; ssXrefSubDraw(r, code, []); });
  }
  /* ★「미연결 행만」을 켰을 때는 후보를 미리 펼쳐 둔다 (2026-08-01 요청).
       그 상태의 표에는 손볼 행밖에 없으니 후보로 덮일 원본 자료가 없다 — 빨간 칸을 하나씩
       찾아 누를 이유가 없고, 바로 고르기만 하면 된다.
       체크를 끄면(전체 보기) 펼치지 않는다 — 208행 사이에 후보가 끼어들면 원본을 못 읽는다.
       한 번 펼친 후보는 코드별로 캐시되므로 다시 그려도 서버를 또 부르지 않는다. */
  var SX_AUTO_MAX=20;   // 미연결이 이보다 많으면 펼치지 않는다(첫 업로드·대량 이관 때)
  function ssXrefAutoExpand(firstRow){
    if(!ssXrefOnlyNew) return;
    var codes=ssXrefUnmap.map(function(u){ return u.code; }).filter(function(c){ return firstRow[c]!=null; });
    if(!codes.length || codes.length>SX_AUTO_MAX) return;
    codes.forEach(function(c){ ssXrefCellClick(firstRow[c], c); });
  }
  /* 이미 고른 것을 다시 고른다 — 예정을 지우고 후보를 새로 펼친다 */
  function ssXrefRepick(r, code){
    delete ssXrefPend[code]; ssXrefSubRemove(code);
    if(ssXrefCand[code]) ssXrefSubDraw(r, code, ssXrefCand[code]);
    else ssXrefCellClick(r, code);
  }
  /* 펼친 후보에서 바로 고르기 — 저장이 아니라 '예정' 이다([작성] 때 적용) */
  function ssXrefPick(code, prodSeq, prodCd, prodNm){
    var it=''; for(var i=0;i<ssXrefUnmap.length;i++) if(ssXrefUnmap[i].code===code) it=ssXrefUnmap[i].item||'';
    window._ssXrefCur={ code:code, item:it }; window._ssXrefNow=false;
    ssXrefLink(prodSeq, prodCd, prodNm);      // 안에서 ssXrefRefresh 까지 한다
  }
  /* 후보가 마땅치 않을 때만 팝업 */
  function ssXrefFindOpen(code){
    var it='', cur=null;
    for(var i=0;i<ssXrefUnmap.length;i++) if(ssXrefUnmap[i].code===code) it=ssXrefUnmap[i].item||'';
    if(ssXrefMap[code]) cur=ssXrefMap[code];
    if(ssXrefPend[code]) cur={ prodCd:ssXrefPend[code].prodCd, prodNm:ssXrefPend[code].prodNm };
    ssXrefOpenFor({ code:code, item:it, zone:'', cur:cur });
  }

  /* 연결·해제·되돌리기 뒤 다시 그리기.
     ★표시가 미리보기 표의 품목코드 칸으로 옮겨졌으므로(2026-08-01) 미리보기까지 같이 그려야 한다.
       화면이 튀지 않도록 ssPvRender 안에서 #ssPvWrap 의 스크롤 위치를 보존한다. */
  function ssXrefRefresh(){
    if(!(ssPvCur && ssPvCur.aoa && ssPvCur.map)) return;
    ssXrefSubRemove();          // 펼쳐 둔 후보 줄은 접고 다시 그린다
    ssPvRender();               // 안에서 ssXrefScan + ssXrefRender 까지 한다
  }
  function ssEscHtml(s){ return (''+(s==null?'':s)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }

  /* 연결 팝업 — 후보(서버 추천) + 직접 검색.
     ★추천 근거는 단가·규격이 1순위고 품명은 보조다(서버 selectXrefCandidates). 자동 확정은 없다.
     ★공용 알림(_alertBox)이 아니라 전용 모달을 쓴다 — 340px 컴팩트라 품명이 세 줄로 접히고
       가로 스크롤이 생겨 고를 수가 없었다(2026-08-01 지적).
     ★바깥을 눌러도 닫히지 않는다 — 품목을 고르는 중에 실수로 닫히면 처음부터 다시 해야 한다.
       닫는 길은 헤더 ✕ 와 하단 [닫기] 뿐이다. */
  function _ssXrefPopEnsure(){
    var ov=document.getElementById('ssXrefPop');
    if(!ov){
      ov=document.createElement('div'); ov.className='ss-modal'; ov.id='ssXrefPop';
      ov.innerHTML=
        '<div class="box">'
        + '<div class="mh"><span>🔗 품목 연결</span>'
        +   '<span style="cursor:pointer;font-size:18px" onclick="ssXrefPopClose()" title="닫기">✕</span></div>'
        + '<div id="ssXrefBody" style="padding:16px 20px; overflow:auto; font-size:13px; text-align:left"></div>'
        + '<div style="padding:10px 20px 14px; border-top:1px solid var(--logi-border); text-align:right">'
        +   '<button class="ss-btn" onclick="ssXrefPopClose()">닫기</button></div>'
        + '</div>';
      /* 배경 클릭으로 닫지 않는다(핸들러를 아예 안 단다) — 상자 안 클릭이 배경으로 새는 것만 막는다 */
      document.body.appendChild(ov);
    } else if (ov.parentNode !== document.body) {
      document.body.appendChild(ov);      // 미리보기 모달이 body 로 옮겨질 때 같이 따라가게
    }
    return ov;
  }
  function ssXrefPopClose(){ var ov=document.getElementById('ssXrefPop'); if(ov) ov.classList.remove('on'); }

  /* ★비슷한 후보가 여럿일 때 고를 재료 (2026-08-01 지적).
       품명·규격이 같으면 근거만으로는 못 고른다 — 단가·재고·최근출고가 실제 판단 근거다.
       재고도 거래도 없는 쪽은 예전에 만든 가상코드일 가능성이 높다(흐리게 표시).
       ★추천 후보와 직접 찾기가 같이 쓰므로 바깥 범위에 둔다. */
  function _num(v){ return (v==null||v==='') ? '' : Number(v).toLocaleString(); }
  function _dt(v){ v=(''+(v||'')); return v.length===8 ? v.slice(4,6)+'-'+v.slice(6,8) : ''; }
  /* 품명에서 찾기 좋은 조각을 뽑는다 — 서버 추천(nk.core8)과 같은 규칙.
     맨 앞 괄호묶음(브랜드 표기)은 거래처마다 달라 빼고, 그 뒤 8자를 쓴다.
     예) (런던&레이&하이)줄무늬크라프트유산지,350*250MM → '줄무늬크라프트유' */
  function ssXrefFrag(nm){
    var n=String(nm||'').replace(/\s/g,'');
    var p=n.indexOf(')');
    if(p>=1 && p<=11) n=n.substring(p+1);
    n=n.replace(/^[,\-·]+/,'');
    return n.substring(0,8);
  }

  function ssXrefLinkOpen(i){ var u=ssXrefUnmap[i]; if(u) ssXrefOpenFor(u); }
  /* now=true 면 고르는 즉시 저장한다 — 점검 화면에는 [작성] 같은 확정 단계가 없다.
     업로드 미리보기(now 아님)는 예정으로만 담고 [작성] 때 적용한다. */
  function ssXrefOpenFor(u, now){
    window._ssXrefCur=u; window._ssXrefNow=!!now;
    var ctx=KONET_CTX+'';
    function row(o){
      var dead = (!o.curQty || Number(o.curQty)===0) && !o.lastOutDt;   // 재고·거래 둘 다 없음
      return '<div class="xr-row"'+(dead?' style="opacity:.62"':'')+'>'
        + '<span class="xr-cd">'+ssEscHtml(o.prodCd)+'</span>'
        + '<span class="xr-nm" title="'+ssEscHtml(o.prodNm)+'">'+ssEscHtml(o.prodNm)+'</span>'
        + '<span class="xr-sp" title="'+ssEscHtml(o.extSpec||'')+'">'+ssEscHtml(o.extSpec||'')+'</span>'
        + '<span class="xr-n" title="판매단가">'+_num(o.salePrice)+'</span>'
        + '<span class="xr-n" title="현재고">'+_num(o.curQty)+'</span>'
        + '<span class="xr-n" title="최근 출고">'+_dt(o.lastOutDt)+'</span>'
        + '<span class="xr-wy">'+ssEscHtml(o.matchWhy||'')+'</span>'
        + '<button class="ss-btn" style="height:24px;padding:0 10px;font-size:12px" '
        +   'onclick="ssXrefLink('+o.prodSeq+',\''+ssEscHtml(o.prodCd)+'\',\''+ssEscHtml(String(o.prodNm||'').replace(/'/g,'')) +'\')">연결</button>'
        + '</div>';
    }
    function paint(cands){
      var html=
          '<div style="padding:10px 12px;background:#f4f8f7;border:1px solid #d5e6e2;border-radius:7px;margin-bottom:12px;line-height:1.7">'
        +   '<span style="color:#6b7a89">거래처 코드</span> <b>'+ssEscHtml(u.code)+'</b>'
        +   '<span style="margin-left:16px;color:#6b7a89">거래처 품명</span> <b>'+ssEscHtml(u.item)+'</b>'
        +   (u.zone?'<span style="margin-left:16px;color:#6b7a89">출고장</span> '+ssEscHtml(u.zone):'')
        +   (u.cur?'<div style="margin-top:6px;padding-top:6px;border-top:1px solid #d5e6e2">'
                 + '<span style="color:#6b7a89">지금 연결</span> <b>'+ssEscHtml(u.cur.prodCd)+'</b> '
                 + ssEscHtml(u.cur.prodNm)+' <span style="color:#8a97a3">— 아래에서 다른 품목을 고르면 바뀝니다</span></div>':'')
        + '</div>'
        + '<div style="color:#c0392b;font-size:12px;margin-bottom:8px">'
        +   '⚠️ 거래처는 품명도 자기 식으로 보냅니다 — 이름이 아니라 <b>규격·단가</b>로 확인하세요.</div>';
      if(cands && cands.length){
        html += '<div style="font-weight:700;margin-bottom:2px">추천 후보</div>'
          + '<div class="xr-row" style="border:0;color:#8a97a3;font-size:11.5px;padding-bottom:0">'
          +   '<span class="xr-cd">품목코드</span><span class="xr-nm">품명</span><span class="xr-sp">규격</span>'
          +   '<span class="xr-n">판매단가</span><span class="xr-n">현재고</span><span class="xr-n">최근출고</span>'
          +   '<span class="xr-wy">근거</span><span style="flex:0 0 64px"></span></div>'
          + cands.map(row).join('');
      } else {
        html += '<div style="color:#8a97a3">추천할 후보가 없습니다 — 아래에 <b>품명 조각</b>을 넣어 뒀습니다. 지우고 다르게 쳐도 됩니다.</div>';
      }
      html += '<div style="margin-top:16px;font-weight:700">직접 찾기</div>'
        + '<input id="ssXrefQ" placeholder="품목코드 · 품명 · 규격" autocomplete="off"'
        +   ' style="width:100%;height:32px;border:1px solid #cfd8e3;border-radius:6px;padding:0 10px;margin:6px 0" oninput="ssXrefSearch()">'
        + '<div id="ssXrefRes"></div>';
      var ov=_ssXrefPopEnsure();
      document.getElementById('ssXrefBody').innerHTML = html;
      document.getElementById('ssXrefBody').style.maxHeight = '70vh';
      ov.classList.add('on');
      var q=document.getElementById('ssXrefQ');
      if(q){
        /* 추천이 비면 검색창을 비워 두지 않는다 — 사용자가 매번 품명에서 조각을 골라
           손으로 치고 있었다. 서버 추천과 같은 규칙(맨 앞 괄호묶음을 떼고 8자)으로 채워 준다. */
        if(!(cands && cands.length)){ q.value = ssXrefFrag(u.item); ssXrefSearch(); }
        q.focus(); q.select();
      }
    }
    /* ★코드도 보낸다 — 서버가 그 코드로 들어온 정산서에서 단가·규격을 찾아 1순위 근거로 쓴다.
         발주현황표에는 규격·단가가 없어서 품명만 보내면 못 믿는 근거로만 추천하게 된다. */
    fetch(ctx+'/prod/xrefCandidates.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'extItemCd='+encodeURIComponent(u.code)+'&extItemNm='+encodeURIComponent(u.item) })
      .then(function(r){ return r.json(); })
      .then(function(j){ paint((j&&j.data)||[]); })
      .catch(function(){ paint([]); });
  }
  function ssXrefSearch(){
    var q=((document.getElementById('ssXrefQ')||{}).value||'').trim().toLowerCase();
    var res=document.getElementById('ssXrefRes'); if(!res) return;
    function draw(){
      var l=(ssXrefProds||[]).filter(function(p){
        if(!q) return false;
        return [p.prodCd,p.prodNm,p.spec].some(function(x){ return String(x||'').toLowerCase().indexOf(q)>=0; });
      }).slice(0,30);
      /* 추천 후보와 같은 열 구성 — 여기서도 단가를 봐야 고를 수 있다(재고·최근출고는 목록에 없다) */
      res.innerHTML = l.length ? l.map(function(p){
        return '<div class="xr-row">'
          + '<span class="xr-cd">'+ssEscHtml(p.prodCd)+'</span>'
          + '<span class="xr-nm" title="'+ssEscHtml(p.prodNm)+'">'+ssEscHtml(p.prodNm)+'</span>'
          + '<span class="xr-sp" title="'+ssEscHtml(p.spec||'')+'">'+ssEscHtml(p.spec||'')+'</span>'
          + '<span class="xr-n" title="판매단가">'+_num(p.salePrice)+'</span>'
          + '<span class="xr-n"></span><span class="xr-n"></span>'
          + '<span class="xr-wy"></span>'
          + '<button class="ss-btn" style="height:24px;padding:0 10px;font-size:12px" onclick="ssXrefLink('+p.prodSeq+',\''+ssEscHtml(p.prodCd)+'\',\''+ssEscHtml(String(p.prodNm||'').replace(/'/g,''))+'\')">연결</button>'
          + '</div>';
      }).join('') : (q?'<div style="color:#8a97a3;padding:6px 0">결과가 없습니다.</div>':'');
    }
    if(ssXrefProds) { draw(); return; }
    fetch(KONET_CTX+'/prod/prodList.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'findData=' })
      .then(function(r){ return r.json(); })
      .then(function(j){ ssXrefProds=(j&&j.data)||[]; draw(); })
      .catch(function(){ res.innerHTML='<div style="color:#c0392b">품목 조회 오류</div>'; });
  }
  /* ★고른 것은 '예정' 으로만 담아 둔다 — 실제 저장은 [작성] 을 눌러야 한다 (2026-08-01 지적).
       이 모달은 '내용 확인 후 작성' 흐름인데 [연결]만 즉시 DB 에 쓰면 흐름이 어긋난다.
       [취소]로 나가면 아무것도 안 남아야 한다.
     거래처·출고장은 비워 공통 별칭으로 저장한다 — 품목코드는 출고장 7곳이 공유하므로
     출고장별로 나눠 걸면 같은 코드를 7번 등록하게 된다. 예외는 상품관리 탭에서 거래처를 지정해 추가. */
  var ssXrefPend={};   // 거래처코드 → {op:'link'|'relink'|'unlink', xrefSeq?, prodSeq, prodCd, prodNm}
  function ssXrefLink(prodSeq, prodCd, prodNm){
    var u=window._ssXrefCur; if(!u) return;
    /* 점검 화면에서 부른 경우 — 즉시 저장. 이미 연결이 있으면 지우고 새로 건다(UNIQUE 때문). */
    if(window._ssXrefNow){ ssXrefSaveNow(u, prodSeq, prodCd, prodNm); return; }
    var old = ssXrefMap[u.code];          // 이미 연결돼 있으면 '변경'이다 — 옛 연결을 지우고 새로 건다
    ssXrefPend[u.code] = { op: old ? 'relink' : 'link', xrefSeq: old ? old.xrefSeq : null,
                           prodSeq:prodSeq, prodCd:prodCd, prodNm:prodNm||'', extItemNm:u.item };
    ssXrefPopClose();
    if(window._toast) _toast((old?'변경':'연결')+' 예정 — '+u.code+' → '+prodCd+' · [작성] 할 때 적용됩니다','ok');
    ssXrefRefresh();
  }
  /* 이미 연결된 코드를 고친다 — 연결 팝업을 그대로 재사용하고, 고르면 위에서 relink 로 담긴다 */
  function ssXrefEditOpen(code){
    var L=null; for(var i=0;i<ssXrefLinked.length;i++) if(ssXrefLinked[i].code===code) L=ssXrefLinked[i];
    if(!L) return;
    ssXrefOpenFor({ code:L.code, item:L.item, zone:'', cur:L.info });
  }
  /* 연결 해제 — 즉시 지우지 않고 예정으로 담는다([작성] 때 적용, [취소]면 없던 일) */
  function ssXrefUnlink(code){
    var m=ssXrefMap[code]; if(!m) return;
    ssXrefPend[code] = { op:'unlink', xrefSeq:m.xrefSeq, prodCd:m.prodCd, prodNm:m.prodNm };
    if(window._toast) _toast('해제 예정 — '+code+' · [작성] 할 때 적용됩니다','warn');
    ssXrefRefresh();
  }
  function ssXrefUndo(code){ delete ssXrefPend[code]; ssXrefRefresh(); }
  function ssXrefPendClear(){ ssXrefPend={}; }
  function ssXrefLinkedToggle(){ window._ssXrefLinkOpen = !window._ssXrefLinkOpen; ssXrefRefresh(); }

  /* [작성] 직전에 예정분을 실제로 저장한다. 하나라도 실패하면 업로드를 진행하지 않는다
     — 매핑이 빠진 채로 저장되면 그 품목이 재고에서 조용히 빠지기 때문이다. */
  function ssXrefPendSave(){
    var keys=Object.keys(ssXrefPend);
    if(!keys.length) return Promise.resolve(true);
    var ctx=KONET_CTX+'';
    function post(url, body){
      return fetch(ctx+url, { method:'POST', credentials:'same-origin',
                 headers:{'Content-Type':'application/json'}, body: JSON.stringify(body) })
        .then(function(r){ return r.text().then(function(t){ return {ok:r.ok,t:t}; }); });
    }
    return keys.reduce(function(chain, cd){
      return chain.then(function(ok){
        if(!ok) return false;
        var p=ssXrefPend[cd];
        /* 해제·변경은 먼저 옛 연결을 지운다 — 서버가 그때 이미 반영된 출고·정산까지 되돌린다.
           변경은 '지우고 새로 걸기' 다(같은 코드에 두 연결이 생기면 UNIQUE 위반). */
        var first = (p.op==='unlink' || p.op==='relink')
          ? post('/prod/xrefDelete.do', { xrefSeq:p.xrefSeq })
          : Promise.resolve({ok:true, t:''});
        return first.then(function(x0){
          if(!x0.ok){ ssToast('⚠️ 연결 해제 실패 ('+cd+') — '+x0.t); return false; }
          if(p.op==='unlink') return true;
          return post('/prod/xrefSave.do', { prodSeq:p.prodSeq, prodCd:p.prodCd,
                       /* 연결 시점에는 규격·단가가 없어(발주현황표에 그 칸이 없다) 품명만 보고 고르게 된다.
                          그래서 '확인 필요' 상태로 저장하고, 정산서가 와서 대조가 되면 확정한다. */
                       extItemCd:cd, extItemNm:p.extItemNm, confirmYn:'N' })
            .then(function(x){
              if(!x.ok){ ssToast('⚠️ 품목 연결 저장 실패 ('+cd+') — '+x.t); return false; }
              return true;
            });
        });
      });
    }, Promise.resolve(true)).then(function(ok){
      if(ok){ ssXrefPendClear(); ssXrefLoad(function(){}); }   // 저장됐으니 예정 목록을 비우고 코드집합 갱신
      return ok;
    });
  }

  // 미리보기 렌더 (엑셀 내용 그대로 + 인식컬럼 하이라이트)
  function ssPvRender(){
    var aoa=ssPvAoa();
    var m=ssMapCols(aoa);
    ssPvCur={aoa:aoa, map:m};
    var info=document.getElementById('ssPvInfo');
    var errBox=document.getElementById('ssPvErr');
    var btn=document.getElementById('ssPvApplyBtn');
    var hlCols={}, dlvCol=-1, badRows={};
    if(errBox) errBox.innerHTML='';
    if(m){
      [m.cItem,m.cBiz,m.cBizCode,m.cZone,m.cQty,m.cCode,m.cInb,m.cCenter,m.cInb2,m.cZone2,m.cQty2].forEach(function(c){ if(c>=0) hlCols[c]=1; });
      if(m.cDate>=0){ dlvCol=m.cDate; }   // 납기일자 컬럼(구분 표시)
      var _exRows=ssExtractRows(aoa,m);
      var cnt=_exRows.length;
      // 출고일자 기본값 = 엑셀에서 읽은 날짜(코네트 양식 = 납기일자) 그대로 — 사용자가 고치지 않았으면 채움
      //  ★출고장(김해·제주 포함) 구분 없이 같은 값. 여러 날짜가 섞여 있으면 가장 늦은 날짜.
      var shpEl=document.getElementById('ssPvShpoutDt');
      if(shpEl){
        /* ★출고일자는 <담은 파일 전체에 하나>다 (2026-08-28 요청 「출고일자는 하나로」).
             · 파일을 바꿔 보거나 더 담아도 값이 흔들리지 않게, 담은 파일 <전부>의 납기일자 중 가장 늦은 날로 잡는다.
             · 사용자가 한 번 고치면(data-touched) 그 뒤로는 건드리지 않는다 — 해제는 [비우기](ssPvReset)에서만.
           ※종전에는 파일이 바뀔 때마다 data-touched 를 풀고 그 파일 날짜로 덮었다 —
             파일 두 개를 담으면 고쳐 둔 출고일자가 조용히 되돌아간다. */
        ssPvShpDtAuto(_exRows);
      }
      info.className='ss-pvinfo';
      if(m.fmt==='konet'){
        info.innerHTML=SS_PV_RST+'✅ 인식 완료 (코네트 발주현황표·출고장) — '
          + '<span class="tag">물류센터명+입고장 → 출고장</span>'
          + '<span class="tag">품목명() → 사업장</span>'
          + (m.cCode>=0?'<span class="tag">품목코드</span>':'')
          + '<span class="tag">수량 → 출고량</span>'
          + ' · 데이터 <b>'+cnt+'</b>건 (노란 칸이 반영 대상)';
      } else {
        info.innerHTML=SS_PV_RST+'✅ 인식 완료 — <span class="tag">품목명</span><span class="tag">사업장명</span>'
          + (m.cBizCode>=0?'<span class="tag">사업장코드</span>':'')
          + '<span class="tag">존(출고장)</span><span class="tag">수량</span>'
          + (m.cCode>=0?'<span class="tag">품목코드</span>':'')
          + ' · 데이터 <b>'+cnt+'</b>건 (노란 칸이 반영 대상)';
      }
      // 우리 품목으로 해석 안 되는 품목코드 — 저장은 막지 않고 알리기만(재고 반영만 보류된다)
      ssXrefScan(_exRows); ssXrefRender();
      // 양식은 맞아도 값이 빠진 행이 있으면 오류내역을 함께 (저장은 막지 않음)
      var _rd=ssRowDiag(aoa,m); badRows=_rd.bad;
      var _rh=ssRowErrHtml(_rd);
      if(errBox) errBox.innerHTML=_rh;
      if(_rh && (_rd.zone.length||_rd.qty.length) && ssPvBadFile!==ssPvName){
        ssPvBadFile=ssPvName;
        ssToast('⚠️ 오류내역 있음 — 출고장/수량이 빠진 행 '+(_rd.zone.length+_rd.qty.length)+'행 (미리보기 위쪽 확인)');
      }
      btn.removeAttribute('disabled'); btn.style.opacity='1';
      /* 물류센터가 빈 행이 있으면 형식 오류와 같은 모양으로 막는다 (2026-11-24) — 판정은 ssPvDcLack(서버에 보낼 줄 기준, [가져올 범위] 반영) */
      var _pf=ssPvList[ssPvIdx], _lack=ssPvDcLack({ cur:{aoa:aoa}, filter:(_pf&&_pf.filter)||'' });
      if(_lack){
        info.className='ss-pvinfo warn';
        info.innerHTML=SS_PV_RST+'⚠️ <b>반영할 수 없는 자료입니다</b> — '+ssEscHtml(_lack)+'.<br>물류센터(물류센터명·물류센터코드)가 모든 행에 있어야 합니다.';
        btn.setAttribute('disabled','disabled'); btn.style.opacity='.5';
        if(ssPvBadFile!==ssPvName){ ssPvBadFile=ssPvName; ssToast('⚠️ '+ssEscHtml(_lack)+' — 반영할 수 없습니다'); }
      }
    } else {
      ssXrefUnmap=[]; ssXrefRender();   // 양식부터 안 맞으면 미매핑을 따질 단계가 아니다
      info.className='ss-pvinfo warn';
      info.innerHTML=SS_PV_RST+'⚠️ <b>형식이 맞지 않는 자료입니다</b> — 발주현황표(출고) 양식이 아닙니다.<br>'
        + '헤더에 <b>물류센터명·품목명·입고장·현 발주</b>(코네트 발주현황표)가 있어야 합니다. <b>물류센터 칸이 없는 파일은 올릴 수 없습니다.</b> 시트를 바꿔 보세요.';
      if(errBox) errBox.innerHTML=ssFmtErrHtml(aoa);   // 무엇이 다른지 목록으로
      btn.setAttribute('disabled','disabled'); btn.style.opacity='.5';
      // 같은 파일엔 한 번만 팝업(시트 바꿀 때마다 반복 방지)
      if(ssPvBadFile!==ssPvName){ ssPvBadFile=ssPvName; ssToast('⚠️ 형식이 맞지 않는 자료입니다 — 오류내역을 확인하세요'); }
    }
    // ※ ssPvBadFile 은 '이 파일로 이미 알렸다' 표시 — 오류가 없을 때만 푼다(있으면 시트 바꿔도 재알림 안 함)
    if(m && !Object.keys(badRows).length && !_lack) ssPvBadFile=null;   /* 물류센터 빈 행 알림도 한 번만(2026-11-24) */
    // 미리보기 표 (전체 행 표시 — 모달 내 스크롤)
    var maxR=Math.min(aoa.length,2000), maxC=0;
    for(var i=0;i<maxR;i++) maxC=Math.max(maxC,(aoa[i]||[]).length);
    maxC=Math.min(maxC,40);
    ssPvMaxC=maxC;                                       // 펼침 줄 colspan
    var _wrap=document.getElementById('ssPvWrap'), _sc=_wrap?_wrap.scrollTop:0;
    var codeCol = m ? m.cCode : -1;                      // 품목코드 칸 — 여기를 누르면 연결한다
    var nHid=0, _firstRow={};                            // 코드별 첫 등장 행 — 후보를 그 아래 펼친다
    var html='';
    for(var r=0;r<maxR;r++){
      var isHdr = m && (r===m.h || r===m.h+1);
      /* ★'미연결 행만' — 손볼 거리가 있는 행만 남긴다. 208행 중 4행을 찾아 스크롤하지 않게.
           머리글 줄은 언제나 남긴다(칸이 뭔지 못 보면 표를 읽을 수 없다). */
      if(ssXrefOnlyNew && !isHdr && codeCol>=0){
        var _cv=String(ssCellDisp(aoa[r]&&aoa[r][codeCol])||'').trim();
        if(!(_cv && (ssXrefBadSet[_cv] || ssXrefPend[_cv]))){ nHid++; continue; }
      }
      /* ★값이 빠진 행(badrow)에도 id 를 준다 — 그 행의 품목코드를 눌렀을 때 펼칠 자리를 못 찾으면
           아무 반응이 없다(오류가 겹친 행일수록 손볼 일이 많다). */
      html+= isHdr ? '<tr class="hdr">' : '<tr id="sspv-r-'+r+'"'+(badRows[r]?' class="badrow"':'')+'>';
      html+='<td class="rn">'+(r+1)+'</td>';
      for(var c=0;c<maxC;c++){
        var v=ssCellDisp(aoa[r]&&aoa[r][c]);
        var cls = (c===dlvCol) ? 'dlv' : (hlCols[c] ? 'hl' : '');   // 납기일자=파란, 반영대상=노랑
        var extra='', pre='';
        if(!isHdr && c===codeCol && v){
          var cd=String(v).trim(), pn=ssXrefPend[cd], lk=ssXrefMap[cd];
          if(_firstRow[cd]==null) _firstRow[cd]=r;
          /* ★코드 앞에 상태를 글자로 붙인다 (2026-08-01 요청) — 색만으로는 '연결이 된 건지'를
               말해 주지 못한다. 딱지가 있으면 스크롤하며 훑어도 바로 읽힌다. */
          if(pn){
            cls='xrpend'; pre='<span class="xrchip">'+(pn.op==='unlink'?'해제':'연결')+'</span>';
            extra=' onclick="ssXrefCellClick('+r+',\''+_sxQ(cd)+'\')"'
              + ' title="'+(pn.op==='unlink'?'해제 예정':'연결 예정')+' → '+ssEscHtml(pn.prodCd||'')+' · [작성] 할 때 저장됩니다. 눌러서 되돌리기·다시 고르기"';
          } else if(ssXrefBadSet[cd]){
            cls='xrbad';  pre='<span class="xrchip">미연결</span>';
            extra=' onclick="ssXrefCellClick('+r+',\''+_sxQ(cd)+'\')"'
              + ' title="우리 품목을 찾지 못했습니다 — 연결 전까지 이 품목은 재고에서 빠집니다. 눌러서 연결하세요."';
          } else if(lk){
            cls='xrlnk';  pre='<span class="xrchip">연결</span>';
            extra=' onclick="ssXrefCellClick('+r+',\''+_sxQ(cd)+'\')"'
              + ' title="🔗 '+ssEscHtml(lk.prodCd||'')+' '+ssEscHtml(lk.prodNm||'')+' 로 연결돼 있습니다. 눌러서 수정·해제"';
          } else if(ssXrefExt[cd]){
            /* 상품코드등록 화면에 붙여 둔 거래처 매칭코드로 상품이 정해지는 코드 (2026-08-01).
               여기서는 누를 수 없다 — 고치려면 그 화면에서. 딱지로 '무엇으로 풀렸는지'만 알려 준다. */
            var ex=ssXrefExt[cd];
            cls='xrext';  pre='<span class="xrchip">매칭</span>';
            extra=' title="🔖 거래처 매칭코드 → '+ssEscHtml(ex.prodCd||'')+' '+ssEscHtml(ex.prodNm||'')
              + ' &#10;고치려면 기준정보 ▸ 상품코드등록 화면의 [거래처 매칭코드] 에서."';
          }
        }
        if(!extra) extra=' title="'+v.replace(/"/g,'&quot;')+'"';
        html+='<td'+(cls?' class="'+cls+'"':'')+extra+'>'+pre+v+'</td>';
      }
      html+='</tr>';
    }
    if(nHid) html+='<tr><td class="rn">…</td><td colspan="'+maxC+'" style="color:#9aa7b3">'
      + '연결이 끝난 '+nHid+'행은 감췄습니다 — 위 <b>미연결 행만</b> 체크를 끄면 전부 보입니다</td></tr>';
    if(aoa.length>2000) html+='<tr><td class="rn">…</td><td colspan="'+maxC+'" style="color:#9aa7b3">이하 '+(aoa.length-2000)+'행 생략 (작성 시 전체 반영)</td></tr>';
    document.getElementById('ssPvTbl').innerHTML=html;
    if(_wrap) _wrap.scrollTop=_sc;                       // 연결 뒤에도 보던 자리 유지
    ssXrefAutoExpand(_firstRow);                         // '미연결 행만' 일 때 후보를 미리 펼쳐 둔다
    ssBackMsgUpd();   // 마지막에 올린 자료보다 이전 출고일자면 하단에 알림(막지는 않음)
  }

  // 앱 스타일 확인 메시지 박스 (native confirm 대체)
  function ssConfirm(html, onYes, opts){
    opts=opts||{};
    var ov=document.getElementById('ssConfirmOv');
    if(!ov){
      ov=document.createElement('div'); ov.id='ssConfirmOv'; ov.className='ss-modal';
      ov.innerHTML='<div class="box" style="width:min(440px,90vw)">'
        +'<div class="mh"><h4 id="ssConfirmTitle">📋 반영 확인</h4><button class="x" onclick="ssConfirmClose()">&times;</button></div>'
        +'<div class="mbody" id="ssConfirmMsg" style="font-size:14px; line-height:1.6; color:#37475a"></div>'
        +'<div class="mfoot"><button class="btn-line" onclick="ssConfirmClose()">취소</button>'
        +'<button class="btn-teal" id="ssConfirmYes">반영</button></div></div>';
      document.body.appendChild(ov);
    }
    document.getElementById('ssConfirmTitle').textContent = opts.title || '📋 반영 확인';
    document.getElementById('ssConfirmMsg').innerHTML=html;
    var yes=document.getElementById('ssConfirmYes'); yes.textContent = opts.yes || '반영';
    yes.onclick=function(){ ssConfirmClose(); if(onYes) onYes(); };
    ov.classList.add('on');
  }
  function ssConfirmClose(){ var ov=document.getElementById('ssConfirmOv'); if(ov) ov.classList.remove('on'); }

  // 사업장·품목 직접 추가 (새 열 생성 → 칸에서 수량 입력)
  function ssAddItem(){
    var ov=document.getElementById('ssAddOv');
    if(!ov){
      ov=document.createElement('div'); ov.id='ssAddOv'; ov.className='ss-modal';
      ov.innerHTML='<div class="box" style="width:min(440px,92vw)">'
        +'<div class="mh"><h4>＋ 사업장·품목 추가</h4><button class="x" onclick="ssAddClose()">&times;</button></div>'
        +'<div class="mbody" style="font-size:13px">'
        +'<div style="margin-bottom:9px"><label style="display:block;color:#6b7a89;margin-bottom:3px">사업장(브랜드) — 기존 선택 또는 신규 입력</label><input id="ssAddBiz" list="ssAddBizDL" style="width:100%;height:34px;border:1px solid #dfe6e3;border-radius:6px;padding:0 10px;box-sizing:border-box" placeholder="기존 사업장 선택 또는 새 이름(비우면 기타·공통)"><datalist id="ssAddBizDL"></datalist></div>'
        +'<div style="margin-bottom:9px"><label style="display:block;color:#6b7a89;margin-bottom:3px">품목명 * — 기존 검색 또는 신규 입력</label><input id="ssAddName" list="ssAddNameDL" oninput="ssAddNamePick(this.value)" style="width:100%;height:34px;border:1px solid #dfe6e3;border-radius:6px;padding:0 10px;box-sizing:border-box" placeholder="품목명 검색 또는 새 품목명"><datalist id="ssAddNameDL"></datalist></div>'
        +'<div><label style="display:block;color:#6b7a89;margin-bottom:3px">품목코드(선택)</label><input id="ssAddCode" style="width:100%;height:34px;border:1px solid #dfe6e3;border-radius:6px;padding:0 10px;box-sizing:border-box" placeholder="없으면 품목명으로 매칭"></div>'
        +'<div style="margin-top:8px;color:#9aa7b3;font-size:12px">추가하면 새 열이 생기고, 당일 모드에서 칸에 수량을 입력하면 합계에 자동 합산됩니다.</div>'
        +'</div>'
        +'<div class="mfoot"><button class="btn-line" onclick="ssAddClose()">취소</button><button class="btn-teal" onclick="ssAddSave()">추가</button></div></div>';
      document.body.appendChild(ov);
    }
    document.getElementById('ssAddBiz').value=''; document.getElementById('ssAddName').value=''; document.getElementById('ssAddCode').value='';
    document.getElementById('ssAddBizDL').innerHTML=(window.ssBrandList||[]).map(function(b){ return '<option value="'+(''+b).replace(/"/g,'&quot;')+'">'; }).join('');
    document.getElementById('ssAddNameDL').innerHTML=(window.ssItemList||[]).map(function(it){ return '<option value="'+(''+it.name).replace(/"/g,'&quot;')+'">'+(it.brand||'')+(it.code?(' · '+it.code):'')+'</option>'; }).join('');
    ov.classList.add('on');
  }
  // 품목명 검색 선택 시 코드·사업장 자동 채움
  function ssAddNamePick(v){
    v=(v||'').trim(); if(!v) return;
    var hit=(window.ssItemList||[]).filter(function(it){ return it.name===v || it.full===v; })[0];
    if(hit){ document.getElementById('ssAddCode').value=hit.code||''; document.getElementById('ssAddBiz').value=hit.brand||''; }
  }
  function ssAddClose(){ var ov=document.getElementById('ssAddOv'); if(ov) ov.classList.remove('on'); }
  function ssAddSave(){
    var biz=(document.getElementById('ssAddBiz').value||'').trim();
    var name=(document.getElementById('ssAddName').value||'').trim();
    var code=(document.getElementById('ssAddCode').value||'').trim();
    if(!name){ ssToast('⚠️ 품목명을 입력하세요.'); return; }
    var fullName = (biz && !/^\(/.test(name)) ? ('('+biz+')'+name) : name;   // 브랜드 접두로 그룹 매칭
    var key = code ? code : ('NM:'+fullName);
    // 중복 체크 — 품목코드(있으면) / 없으면 품목명 기준
    var dup = (window.ssItemList||[]).some(function(it){ return code ? (it.code===code && code!=='') : (it.full===fullName); })
            || ssExtraItems.some(function(e){ return e.key===key; });
    if(dup){ ssToast('⚠️ 이미 등록된 품목입니다'+(code?(' (품목코드 '+code+')'):' (품목명 동일)')); return; }
    ssExtraItems.push({name:fullName, code:code, key:key});
    ssAddClose(); ssRender();
    ssToast('＋ 품목 추가: '+name+(biz?(' ['+biz+']'):'')+' — 칸에 수량을 입력하세요(당일 모드)');
  }

  // 존(출고장) 직접 추가
  function ssAddZone(){
    var ov=document.getElementById('ssZoneOv');
    if(!ov){
      ov=document.createElement('div'); ov.id='ssZoneOv'; ov.className='ss-modal';
      ov.innerHTML='<div class="box" style="width:min(400px,92vw)">'
        +'<div class="mh"><h4>＋ 출고장 추가</h4><button class="x" onclick="ssZoneClose()">&times;</button></div>'
        +'<div class="mbody" style="font-size:13px"><label style="display:block;color:#6b7a89;margin-bottom:3px">출고장 코드</label>'
        +'<input id="ssZoneCode" style="width:100%;height:34px;border:1px solid #dfe6e3;border-radius:6px;padding:0 10px;box-sizing:border-box" placeholder="예) A5, B1, F9 (앞 글자=입고장 그룹)">'
        +'<div style="margin-top:8px;color:#9aa7b3;font-size:12px">앞 글자(A·C·D·F)로 입고장 그룹에 들어갑니다. 당일 모드에서 칸에 수량 입력 → 합계 자동 합산.</div></div>'
        +'<div class="mfoot"><button class="btn-line" onclick="ssZoneClose()">취소</button><button class="btn-teal" onclick="ssZoneSave()">추가</button></div></div>';
      document.body.appendChild(ov);
    }
    document.getElementById('ssZoneCode').value='';
    ov.classList.add('on');
  }
  function ssZoneClose(){ var ov=document.getElementById('ssZoneOv'); if(ov) ov.classList.remove('on'); }
  // 추가 품목/존 삭제 (수량 없을 때만 ✕ 노출됨)
  function ssDelItem(e, el){ if(e){e.stopPropagation();e.preventDefault();} var k=el.getAttribute('data-dk'); ssExtraItems=(ssExtraItems||[]).filter(function(x){return x.key!==k;}); ssRender(); ssToast('🗑 추가 품목 삭제'); }
  function ssDelZone(e, el){ if(e){e.stopPropagation();e.preventDefault();} var z=el.getAttribute('data-dz'); ssExtraZones=(ssExtraZones||[]).filter(function(x){return x!==z;}); ssRender(); ssToast('🗑 추가 출고장 삭제: '+z); }
  // 출고장 그룹 삭제 — 그룹(앞글자 기준)에 속한 모든 출고장 데이터 제거
  function ssDelZoneGroup(e, el){
    if(e){e.stopPropagation();e.preventDefault();}
    var L=el.getAttribute('data-dgl'); if(!L) return;
    ssConfirm('<b>'+L+'출고장</b> 그룹 전체를 삭제하시겠습니까?'
      +'<br><br><span style="color:#b3760f">※ 이 그룹에 속한 모든 출고장이 삭제됩니다. 다른 그룹은 유지됩니다.</span>',
      function(){
        SHIP_DATA=SHIP_DATA.filter(function(r){ return ((''+(r.zone||'')).charAt(0)||'').toUpperCase()!==L; });
        ssExtraZones=(ssExtraZones||[]).filter(function(x){ return ((''+x).charAt(0)||'').toUpperCase()!==L; });
        delete ssZoneCollapsed[L];
        ssRender();
        ssToast('🗑 출고장 그룹 삭제: '+L+'출고장');
      });
  }
  // 개별 출고장 삭제 — 해당 출고장의 데이터만 제거(다른 출고장은 유지)
  function ssDelZoneData(e, el){
    if(e){e.stopPropagation();e.preventDefault();}
    var z=el.getAttribute('data-dz'); if(!z) return;
    ssConfirm('출고장 <b>'+z+'</b> 을(를) 삭제하시겠습니까?'
      +'<br><br><span style="color:#b3760f">※ 이 출고장 행만 삭제되고, 다른 출고장은 그대로 유지됩니다.</span>',
      function(){
        SHIP_DATA=SHIP_DATA.filter(function(r){ return (''+(r.zone||''))!==z; });
        ssExtraZones=(ssExtraZones||[]).filter(function(x){ return x!==z; });
        ssRender();
        ssToast('🗑 출고장 삭제: '+z);
      });
  }
  // 출고장 초기화 — 화면의 모든 데이터(샘플/업로드) 비우기
  function ssClearAll(){
    ssConfirm('출고장을 <b>초기화</b> 하시겠습니까?'
      +'<br><br><span style="color:#b3760f">※ 화면의 모든 출고장·품목 데이터(샘플·업로드 포함)가 비워집니다. 이후 엑셀 업로드로 출고장을 새로 채울 수 있습니다.</span>',
      function(){
        SHIP_DATA=[];
        ssExtraItems=[]; ssExtraZones=[];
        ssZoneCollapsed={};
        window.ssSrcUp=false; window.ssSrcInfo='';
        ssRender();
        ssToast('🔄 출고장 초기화 — 데이터를 모두 비웠습니다.');
      });
  }
  function ssZoneSave(){
    var z=(document.getElementById('ssZoneCode').value||'').trim().toUpperCase();
    if(!z){ ssToast('⚠️ 출고장 코드를 입력하세요.'); return; }
    if((window.ssZoneList||[]).indexOf(z)>=0 || ssExtraZones.indexOf(z)>=0){ ssToast('⚠️ 이미 있는 출고장입니다: '+z); return; }
    ssExtraZones.push(z);
    ssZoneClose(); ssRender();
    ssToast('＋ 출고장 추가: '+z+' — 칸에 수량을 입력하세요(당일 모드)');
  }

  // 작성(반영): 확인 메시지 후 실행
  function ssPvApply(){
    // 파일을 아직 안 고른 채로 열릴 수 있다(버튼이 곧바로 모달을 연다) → '형식 오류'와 구분해서 안내
    if(!ssPvList.length){ ssToast('⚠️ 먼저 <b>📄 파일 선택</b> 으로 발주현황표 엑셀을 여세요(여러 개 가능).'); return; }
    /* 담은 파일 중 하나라도 양식이 안 맞거나 비었으면 막는다 — 반쪽만 반영되면 더 헷갈린다.
       그 파일만 [제거]하고 나머지로 진행할 수 있다. */
    var _badF=ssPvList.filter(function(f){ return !!f.bad; });
    if(_badF.length){
      ssToast('⚠️ 담은 파일 중 반영할 수 없는 것이 있습니다 — <b>'
        + _badF.map(function(f){ return ssEscHtml(f.name)+'('+f.bad+')'; }).join(', ')
        + '</b><br>그 파일을 [제거]하거나 시트를 바꿔 주세요.');
      return;
    }
    /* 담은 파일 전부의 행을 합쳐 한 번에 반영한다(출고일자는 아래 한 칸으로 공통) */
    var rows=[]; ssPvList.forEach(function(f){ rows=rows.concat(f.rows); });
    if(!rows.length){ ssToast('⚠️ 데이터 행이 없습니다.'); return; }
    var sheetNm=ssPvWb.SheetNames[+(document.getElementById('ssPvSheet').value||0)];
    /* 파일이 많으면(한 달치 27개) 이름만으로 확인창이 꽉 차 정작 <반영 단추>가 안 보인다
       → 다섯 줄까지만 보이고 나머지는 스크롤 (2026-08-28 요청) */
    var _fLab = ssPvList.length>1
        ? ('파일 <b>'+ssPvList.length+'개</b>'
           /* 107px = 위아래 안쪽여백 12 + 한 줄 19 × 5 — 딱 다섯 줄이 보인다 */
           + '<div style="font-size:12.5px;color:#5a6b7a;margin-top:4px;max-height:107px;overflow-y:auto;'
           + 'border:1px solid #e6ecf0;border-radius:6px;padding:6px 9px;text-align:left;line-height:1.55">'
           + ssPvList.map(function(f){ return ssEscHtml(f.name)+' <span style="color:#9aa7b3">('+f.rows.length.toLocaleString()+'행)</span>'; }).join('<br>')+'</div>')
        : ('파일 <b>'+ssEscHtml(ssPvName)+'</b> · 시트 "<b>'+ssEscHtml(sheetNm)+'</b>"');
    var _upZ={}; rows.forEach(function(r){ if(r.zone) _upZ[r.zone]=1; }); var _zc=Object.keys(_upZ).length;
    // 출고일자 — 비어있으면 막는다(반영 확인창 하단에 이 값을 함께 표시)
    //  ★출고장 구분 없이 이 날짜 하나로 전 행이 저장된다(기본값 = 엑셀 납기일자, 여기서 수정 가능).
    var _shpEl=document.getElementById('ssPvShpoutDt'); var _shp=(_shpEl&&_shpEl.value)||'';
    if(!_shp){ ssToast('⚠️ 출고일자를 입력하세요.'); if(_shpEl) _shpEl.focus(); return; }
    // 김해·제주 출고장 포함 여부 — 조기출고(앞당겨 출고) 관행이 있어 확인창에서 출고일자 변경 여부를 물어본다(2026-07-31 요청).
    //  ★자동으로 날짜를 바꾸지는 않는다(2026-07-29 조기출고 예외 폐지 유지) — 알림만 하고 수정은 사용자가 확인창의 출고일자 칸에서.
    //  판정은 출고장 이름으로 — 업로드 행(ssExtractRows)에는 dcCd 가 없고 zone 이름(예: 김해물류센터1)뿐이다.
    var _kj = rows.some(function(r){ return /김해|제주/.test(''+(r.zone||'')); });
    // 반영 확인(단일) — 예전 1단계 '출고일자' 별도 창은 제거하고, 이 창 하단에 출고일자를 명시(2026-07-24 요청)
    //  ※ 종전의 "기존 화면 자료를 초기화한 뒤 … 이력으로 남고 새 버전이 활성화" 안내문은 사용자 요청으로 제거(2026-07-31)
    //     — 같은 내용이 도움말 「🔗 데이터 연계」 카드·업무설명서에 있다. 그 자리에 김해·제주 알림을 넣는다.
    ssConfirm(_fLab+'<br>발주 <b style="color:#137a6c">'+rows.length+'</b>건 · 출고장 <b style="color:#137a6c">'+_zc+'</b>곳을 반영하시겠습니까?'
      +(_kj ? '<div class="ss-blink" style="margin-top:12px;padding:9px 11px;border:1px solid #f0d9a8;background:#fff9ec;border-radius:6px;'
        /* 글자를 키운다 (2026-08-07 요청, 두 번째로 더) — 놓치면 출고일자가 틀린 채로 반영되는
           안내라 확인창에서 가장 먼저 읽혀야 한다. 12.5 → 17px, 아랫줄 15px. */
        +'font-size:17px;color:#8a6414;font-weight:800;line-height:1.6;text-align:left">⚠️ <b>김해·제주</b> 출고장이 포함되어 있습니다 — <b>출고일자 변경 여부</b>를 확인하세요.'
        +'<br><span style="font-weight:400;font-size:15px">김해·제주는 앞당겨 출고하는 경우가 있습니다. 변경이 필요하면 아래 <b>출고일자</b>를 수정한 뒤 [반영]을 누르세요.</span></div>' : '')
      /* ★칸과 안내문이 겹치던 것을 고침 (2026-08-28) —
           종전에는 <출고일자 + input> 이 한 줄의 <인라인>이었다. input 은 글자 18px+여백이라 약 35px 인데
           그 줄의 line-height 는 본문(13px) 기준 21px 뿐이라, input 이 줄 밖으로 삐져나와 <아래 안내문 위를 덮었다>.
           ⇒ 줄을 flex 로 만들어 칸 높이만큼 자리를 차지하게 한다(글자 크기를 줄이지 않아도 안 겹친다). */
      /* 「파일별 납품일자로」 를 켜 두면 출고일자 칸을 아예 보여 주지 않는다 — 쓰지 않는 값이라 헷갈린다.
         두 갈래 모두 자기 <div> 를 열고 닫으며 #ssConfirmBack 을 하나만 둔다(ssConfirmBackUpd 가 찾는 자리). */
      +(ssPvPerFileOn()
        ? ('<div style="margin-top:14px;padding-top:12px;border-top:1px solid #e6ecf0;text-align:center">'
           +'<b style="color:#137a6c;font-size:15px">📅 파일별 납품일자로 저장</b>'
           +'<div style="font-size:11.5px;color:#9aa7b3;margin-top:6px;line-height:1.6">출고일자를 하나로 통일하지 않고, <b>행마다 그 엑셀의 납품일자</b>가 출고일자가 됩니다.'
           +'<br>담은 파일 날짜 범위 '
           + (function(){ var d=[]; ssPvList.forEach(function(f){ (f.allDates||[]).forEach(function(x){ if(x) d.push(x); }); }); d.sort();
                var s={}; d.forEach(function(x){ s[x]=1; });
                return d.length ? ('<b>'+d[0]+'</b> ~ <b>'+d[d.length-1]+'</b> ('+Object.keys(s).length+'일)') : '-'; })()
           +'</div><div id="ssConfirmBack"></div></div>')
        : ('<div style="margin-top:14px;padding-top:12px;border-top:1px solid #e6ecf0">'
           +'<div style="display:flex;align-items:center;justify-content:center;gap:8px;line-height:1;margin-bottom:14px">'
           +'<span style="font-weight:700;color:#37475a;line-height:1">출고일자</span>'
           +'<input type="date" id="ssConfirmShpDt" value="'+_shp+'" oninput="ssConfirmBackUpd()"'
           +' title="담은 파일 전체가 이 날짜 하나로 저장됩니다. 기본값은 담은 파일 중 가장 이른 납기일자입니다."'
           /* ★오른쪽 여백 30px 은 <달력 아이콘 자리>다 — 공통 달력(ui-datenav.js)이 아이콘을 배경으로 그린다.
                인라인 padding 이 그 자리를 없애면 아이콘이 날짜 글자 위에 겹친다.
              ★칸 줄은 line-height:1 + margin-bottom 14px — 칸이 줄 밖으로 삐져나와 아래 안내문을 덮지 않게. */
           +' style="display:block;height:38px;box-sizing:border-box;font-size:18px;font-weight:700;color:#137a6c;text-align:center;border:1px solid #cdd7dd;border-radius:6px;padding:4px 30px 4px 12px;line-height:1">'
           +'</div>'
           +'<div style="font-size:11.5px;color:#9aa7b3;line-height:1.6;text-align:center">이 날짜로 <b>전 출고장</b>이 저장됩니다 — 필요하면 여기서 바로 수정하세요</div>'
           +'<div id="ssConfirmBack"></div></div>')),   // 마지막에 올린 자료보다 이전이면 여기 경고가 채워진다(ssConfirmBackUpd)
      function(){
        var _ce=document.getElementById('ssConfirmShpDt');
        var _nv=(_ce&&_ce.value)||_shp;                                   // 확인창에서 수정한 값 우선, 비었으면 원래 값
        var _pv=document.getElementById('ssPvShpoutDt'); if(_pv) _pv.value=_nv;   // ssDoApply 가 여기서 읽음
        /* ★품목 연결 '예정' 분을 먼저 저장한다 — 업로드 저장 직후 서버가 resolve 를 돌리므로
             그 전에 매핑이 들어가 있어야 이번 자료부터 바로 재고에 잡힌다.
             실패하면 업로드를 진행하지 않는다(매핑 빠진 채 저장되면 그 품목이 조용히 빠진다). */
        ssXrefPendSave().then(function(ok){ if(ok) ssDoApply(rows, sheetNm); });
      });
    ssConfirmBackUpd();   // 확인창을 그린 뒤 '이전 자료' 여부 판정(내용은 위 #ssConfirmBack 에 채워진다)
  }

  // 실제 반영 처리 — ★ 기존화면 자료 초기화 후 생성 (업로드 파일로 전체 교체) + 서버 저장
  function ssDoApply(rows, sheetNm){
    var upZones={}; rows.forEach(function(r){ if(r.zone) upZones[r.zone]=1; });
    var zoneList=Object.keys(upZones);
    // ★ 기존화면 자료 초기화 후 생성 (병합 아님)
    ssExtraItems=[]; ssExtraZones=[]; ssZoneCollapsed={};
    SHIP_DATA = rows.slice();
    var st=document.getElementById('ssBizSel'); if(st) st.value='__ALL__';
    // 출고일자(SHPOUT_DT): 프리뷰에서 확정한 값(엑셀기준·수정가능) 우선, 없으면 엑셀 계산값
    var upD=rows.map(function(r){ return r.date; }).filter(Boolean).sort();
    var _shpEl=document.getElementById('ssPvShpoutDt');
    var theDay = (_shpEl && _shpEl.value) ? _shpEl.value : (upD.length ? upD[upD.length-1] : SS_TODAY);
    /* 화면 표시·날짜필터 기준 (엑셀엔 납기일자만 있어 r.date=납기일자로 채워진다)
         · 기본        : 전 행을 theDay 하나로 통일 — 출고장 구분 없이 같은 날 출고.
         · 파일별 모드 : r.date(=그 엑셀의 납품일자)를 그대로 두고, 조회 날짜는 <가장 이른 날 ~ 가장 늦은 날>. */
    var _perFile = ssPvPerFileOn();
    if(_perFile){
      var _pd=SHIP_DATA.map(function(r){ return r.date; }).filter(Boolean).sort();
      ssSetVal('ssDateFrom', _pd.length?_pd[0]:theDay);
      ssSetVal('ssDateTo',   _pd.length?_pd[_pd.length-1]:theDay);
    } else {
      SHIP_DATA.forEach(function(r){ r.date = theDay; });
      ssSetVal('ssDateFrom', theDay); ssSetVal('ssDateTo', theDay);
    }
    window.ssSrcUp=true;
    window.ssSrcInfo='✅ 업로드(초기화 후 생성): '
      + (ssPvList.length>1 ? ('파일 '+ssPvList.length+'개 ('+ssPvList.map(function(f){ return f.name; }).join(', ')+')') : ssPvName)
      + ' · 출고장 '+zoneList.length+'곳 · '+rows.length+'건';
    ssRender();
    ssFlash();
    /* ★저장에 쓸 값은 <닫기 전에> 챙긴다 — 2026-08-28 부터 모달을 닫으면 담은 목록이 비워진다.
         닫은 뒤에 ssPvList 를 읽으면 빈 배열이라 <아무것도 저장되지 않는다>. */
    /* ★filter(가져올 범위)를 반드시 같이 넘긴다 — 빠뜨리면 ssSaveShipoutToDB 의 it.filter 가 undefined 라
         화면만 걸러지고 <DB 에는 뺀 자료가 그대로> 들어간다. 2026-08-28 실제 발생:
         08-29(김해·제주 제외) 파일의 김해 행과 08-31(김해·제주만) 파일의 나머지 행이 전부 저장됐다. */
    var _saveList=ssPvList.map(function(f){ return { aoa:(f.cur&&f.cur.aoa)||[], name:f.name, filter:(f.filter||'') }; });
    var _fileLab = ssPvList.length>1 ? ('파일 '+ssPvList.length+'개') : ssPvName;
    ssPvOpen(false);
    /* ★ 서버 저장(TBL_SHIPOUT_MST) — 원본 전체컬럼, 기존 활성배치 이력마감 후 신규배치 INSERT.
         담은 파일 전부를 <한 번의 요청>으로 보낸다 — 서버가 (납품일자+출고장)으로 나눠 배치를 만든다.
         나눠 보내면 그 사이에 실패할 경우 반쪽만 반영된다. */
    ssSaveShipoutToDB(_saveList, theDay, _perFile);
    // ★ 품목명 앞 () 없는 행의 사업장(코드→명)을 TBL_BIZI_MST 에 자동등록(없을때만) 후 분류 갱신
    ssSaveBiziFromRows(rows);
    ssToast('✅ <b>'+_fileLab+'</b> — 초기화 후 <b>'+rows.length+'</b>건 생성 (출고장 '+zoneList.length+'곳)');
    /* ★반영이 끝났으니 미리보기를 비운다 — 다시 열면 '파일을 고르세요' 상태다 (2026-08-01 요청).
         ssPvName 을 쓰는 위 두 줄(저장·토스트) 뒤에 두어야 한다. */
    ssPvSkipAutoPick=true; ssPvReset();
  }

  // 업로드 행 중 "품목명 앞 () 없는" 사업장만 distinct 수집 → 서버 자동등록(insert if absent) → 분류 최신화
  /* 업로드한 발주현황표에 나온 사업장을 TBL_BIZI_MST 에 <없을 때만> 넣는다(기존 이름은 안 건드림).
     ★[2026-08-28] 종전의 「품목명이 ( 로 시작하면 제외」 규칙을 없앴다 —
       그 규칙 때문에 576곳(배고픈덮밥이·파스타입니다·명동피자 …)이 영영 등록되지 않아
       거래처관리 목록에 없었고, 그래서 <공통 매칭코드를 줄 수가 없었다>.
     ⚠부작용을 알고 쓸 것 : 분류(ssRowBrand·d2Brand)는 사업장코드가 등록돼 있으면 <사업장명>으로,
       없으면 <품목명 괄호 브랜드>로 묶는다. 새로 등록되는 사업장은 그 시점부터 사업장명으로 묶인다.
       (이미 절반은 그렇게 묶이고 있었다 — 등록 여부로 갈리던 것이 이제 한 가지로 통일된다.) */
  function ssSaveBiziFromRows(rows){
    var seen={}, list=[];
    (rows||[]).forEach(function(r){
      var item=(''+(r.item||'')).trim(); if(!item) return;
      var bc=(''+(r.bizCode||'')).trim(); if(!bc || seen[bc]) return;
      seen[bc]=1; list.push({ bizCd:bc, bizNm:(''+(r.bizName||'')).trim() });
    });
    if(!list.length){ ssLoadBiziMst(function(){ ssRender(); }); return; }
    fetch(KONET_CTX+'/shipout/saveBiziAuto.do', {
      method:'POST', headers:{'Content-Type':'application/json'}, credentials:'same-origin',
      body: JSON.stringify(list)
    })
    .then(function(res){ return res.text().then(function(t){ return {ok:res.ok, t:t}; }); })
    .then(function(r){
      if(r.ok && (+r.t)>0) ssToast('🏢 신규 사업장 <b>'+r.t+'</b>곳 자동등록 (TBL_BIZI_MST)');
      ssLoadBiziMst(function(){ ssRender(); });        // 등록 반영해 재분류
    })
    .catch(function(){ ssLoadBiziMst(function(){ ssRender(); }); });
  }

  // ── 발주현황표(코네트 출고장) 원본 전체컬럼을 서버 TBL_SHIPOUT_MST 에 저장
  //    헤더 2행(1행=메인/2행=현발주 하위) → 컬럼 매핑 후 /shipout/saveShipoutMst.do POST
  //    복합키 = (DLV_DT 납품일자 + DC_CD 물류센터코드). 서버에서 조합별 그룹·버전관리
  //    ★출고일자(SHPOUT_DT)는 키에서 제외(2026-07-27) — 같은 납품일자·출고장을 다른 출고일자로 다시 올려도 기존 자료를 대체한다
  function ssBuildShipoutRows(aoa){
    function eq(arr,name){ for(var k=0;k<arr.length;k++){ if((''+arr[k]).trim()===name) return k; } return -1; }
    // 헤더행 탐색 (1행에 물류센터명+품목명)
    var h=-1, r1=[], r2=[];
    for(var i=0;i<Math.min(aoa.length,8);i++){
      var rr=(aoa[i]||[]).map(function(c){return (''+c).trim();});
      if(eq(rr,'물류센터명')>=0 && eq(rr,'품목명')>=0){ h=i; r1=rr; r2=(aoa[i+1]||[]).map(function(c){return (''+c).trim();}); break; }
    }
    if(h<0) return [];
    // 헤더명 → 컬럼인덱스 (1행 우선, 없으면 2행=현발주 하위)
    function idx(name){ var k=eq(r1,name); return k>=0?k:eq(r2,name); }
    /* ★가마감 / 현 발주 두 벌로 나오는 칸은 <현 발주 우선 · 비면 가마감> (2026-08-30 사용자 확정).
         종전에는 idx() 가 먼저 나오는 칸=가마감을 잡아, 가마감을 안 탄 직송 행이
         <수량 0 · 존 빈값 · 배송구분 빈값> 으로 저장됐다(택배출고관리가 보는 ZONE='직송' 도 안 찍혔다).
         COL = 현 발주 칸 / COL2 = 가마감 칸 — 값이 빈 행에서만 폴백한다.                       */
    var DUP={ inwh:1, zone:1, busNo:1, rtSeq:1, curQty:1, dlvGb:1, remark:1 };
    var MAP={
      rowNo:'No', inrsvYn:'입고예약', labelPrtGb:'라벨발행구분', dcCd:'물류센터코드', dcNm:'물류센터명',
      vendorCd:'협력업체코드', vendorNm:'협력업체명', itemCd:'품목코드', itemNm:'품목명', fsfdGb:'FS/FD 구분',
      dlvDt:'납기일자', statYn:'상황여부', prodKind:'상품종류', tempGb:'온도구분', ordGb:'발주구분',
      bizCd:'사업장코드', bizNm:'사업장명', boxQty:'Box입수량', labelQty:'라벨수량', unpaidLabelQty:'미납라벨수량',
      inwh:'입고장', zone:'존', busNo:'버스번호', rtSeq:'RT순번', curQty:'수량', dlvGb:'배송구분', remark:'특기사항',
      unit:'단위', indivId:'개체식별번호', ordNo:'발주번호', ordItemNo:'발주ITEM번호', jumunNo:'주문번호',
      jumunItemNo:'주문ITEM번호', sorter:'소터'
    };
    var COL={}, COL2={};
    for(var f in MAP){
      if(DUP[f]){ var g=ssDupIdx(r1,r2,MAP[f]); COL[f]=(g.cur>=0?g.cur:idx(MAP[f])); COL2[f]=g.tmp; }
      else      { COL[f]=idx(MAP[f]); COL2[f]=-1; }
    }
    var NUM={rowNo:1,boxQty:1,labelQty:1,unpaidLabelQty:1,curQty:1}, DT={dlvDt:1};
    function num(v){ var s=(''+(v==null?'':v)).replace(/[^0-9.\-]/g,''); return s===''?null:(parseInt(s,10)||0); }
    var out=[];
    for(var r=h+2; r<aoa.length; r++){
      var row=aoa[r]||[];
      var nm=(''+(COL.itemNm>=0?row[COL.itemNm]:'')).trim(); if(!nm) continue;   // 품목명 없으면 데이터 끝
      var obj={};
      for(var fld in COL){
        var c=COL[fld]; var cell=(c>=0)?row[c]:'';
        // 현 발주 칸이 비었으면 가마감 칸으로 (직송처럼 가마감을 안 탄 행은 반대로 비어 있다)
        if(DUP[fld] && (''+(cell==null?'':cell)).trim()==='' && COL2[fld]>=0) cell=row[COL2[fld]];
        if(NUM[fld]) obj[fld]=num(cell);
        else if(DT[fld]) obj[fld]=ssFmtDate(cell);            // yyyy-mm-dd (서버에서 '-' 제거 저장)
        else obj[fld]=(''+(cell==null?'':cell)).trim();
      }
      out.push(obj);
    }
    return out;
  }
  /* 발주현황표 서버저장 진행바 — 정산엑셀(slsProg)과 동일 원리: 업로드 실측(0~25%) → 서버추정(25~95%) → 완료(100%).
       이 저장은 프리뷰 모달이 닫힌 뒤 백그라운드로 도므로, 전용 중앙 오버레이로 표시한다(자체 <style> 포함·독립). */
  var SHP_PROG_UP=25, SHP_PROG_CEIL=95;
  var _shpProgTimer=null, _shpProgSrvStart=0, _shpProgTau=3000;
  function _shpProgEnsure(){
    var ov=document.getElementById('shpProgOv');
    if(!ov){
      ov=document.createElement('div'); ov.id='shpProgOv';
      ov.style.cssText='display:none;position:fixed;inset:0;z-index:100001;background:rgba(15,23,32,.35);align-items:center;justify-content:center';
      ov.innerHTML='<style>@keyframes shpProgFlow{0%{background-position:0 0}100%{background-position:34px 0}}'
        +'.shp-prog-indet{background-image:repeating-linear-gradient(45deg,rgba(255,255,255,.28) 0 9px,rgba(255,255,255,0) 9px 17px),linear-gradient(90deg,#17a589,#137a6c)!important;background-size:34px 34px,100% 100%!important;animation:shpProgFlow .7s linear infinite}</style>'
        +'<div style="background:#fff;width:min(420px,92vw);border-radius:12px;box-shadow:0 12px 40px rgba(0,0,0,.3);overflow:hidden">'
        +'<div id="shpProgTit" style="background:linear-gradient(135deg,#1f9b8e,#137a6c);color:#fff;padding:12px 18px;font-size:15px;font-weight:600">💾 발주현황표 저장</div>'
        +'<div style="padding:18px 20px 20px">'
        +'<div style="display:flex;justify-content:space-between;font-size:12px;color:#5a6b7a;margin-bottom:6px"><span id="shpProgLab">저장 준비 중…</span><span id="shpProgPct" style="font-weight:700;color:#137a6c"></span></div>'
        +'<div style="height:11px;background:#e6ecf0;border-radius:6px;overflow:hidden"><div id="shpProgFill" style="height:100%;width:0%;background:linear-gradient(90deg,#17a589,#137a6c);border-radius:6px;transition:width .2s ease"></div></div>'
        +'</div></div>';
      document.body.appendChild(ov);
    }
    return ov;
  }
  function _shpProgWidth(pct, stripe){
    pct=Math.max(0,Math.min(100,pct));
    var f=document.getElementById('shpProgFill'), p=document.getElementById('shpProgPct');
    if(f){ f.style.width=pct+'%'; if(stripe) f.classList.add('shp-prog-indet'); else f.classList.remove('shp-prog-indet'); }
    if(p) p.textContent=Math.round(pct)+'%';
  }
  /* 총량을 모르는 단계(품목 해석 등) — 막대를 꽉 채우고 줄무늬만 흐르게 한다.
     ★_shpProgWidth(0,true) 로 두면 폭이 0% 라 줄무늬가 보일 자리가 없어 '멈춘 화면'처럼 보인다
       (2026-08-01 실제 지적). 퍼센트도 0% 대신 '진행 중' 으로 적는다 — 아직 셀 수 없는 단계다. */
  function _shpProgIndet(lab){
    _shpProgWidth(100, true);
    var p=document.getElementById('shpProgPct'); if(p) p.textContent='진행 중';
    _shpProgLab(lab);
  }
  function _shpProgLab(t){ var l=document.getElementById('shpProgLab'); if(l && t!=null) l.textContent=t; }
  /* 제목은 부르는 쪽이 정한다 — 이 진행바를 발주현황표 저장과 재고 재집계가 함께 쓴다(2026-08-01).
     인자를 안 주면 종전 그대로 '발주현황표 저장' 이라 기존 호출부는 손댈 것이 없다. */
  function shpProgShow(lab, title){
    _shpProgEnsure().style.display='flex'; _shpProgWidth(0,false); _shpProgLab(lab||'저장 준비 중…');
    var t=document.getElementById('shpProgTit'); if(t) t.textContent = title || '💾 발주현황표 저장';
  }
  function shpProgUpload(frac, lab){ _shpProgWidth((+frac||0)*SHP_PROG_UP, false); _shpProgLab(lab); }
  function shpProgServerStart(rows){
    _shpProgTau=Math.max(1500, (+rows||0)*7);
    _shpProgSrvStart=Date.now();
    _shpProgWidth(SHP_PROG_UP, true);
    _shpProgLab('서버 반영 중… (이력마감·배치 저장)');
    if(_shpProgTimer) clearInterval(_shpProgTimer);
    _shpProgTimer=setInterval(function(){
      var t=Date.now()-_shpProgSrvStart;
      _shpProgWidth(SHP_PROG_UP + (SHP_PROG_CEIL-SHP_PROG_UP)*(t/(t+_shpProgTau)), true);
    }, 150);
  }
  function _shpProgStop(){ if(_shpProgTimer){ clearInterval(_shpProgTimer); _shpProgTimer=null; } }
  function shpProgDone(){ _shpProgStop(); _shpProgWidth(100,false); _shpProgLab('완료'); }
  function shpProgHide(){ _shpProgStop(); var ov=document.getElementById('shpProgOv'); if(ov) ov.style.display='none'; var f=document.getElementById('shpProgFill'); if(f){ f.classList.remove('shp-prog-indet'); f.style.width='0%'; } }
  /* 인자는 [{aoa, name}, …] — 담은 파일 전부를 한 번에 보낸다(2026-08-28).
     예전처럼 aoa 하나만 넘겨도 동작하도록 받아 준다(다른 곳에서 부를 때 대비). */
  function ssSaveShipoutToDB(fileList, baseDt, perFile){
    var list = (fileList && fileList.length && fileList[0] && fileList[0].aoa)
             ? fileList : [{ aoa:fileList, name:ssPvName }];
    var rows=[];
    list.forEach(function(it){
      var rs=ssBuildShipoutRows(it.aoa||[]);
      /* ★파일별 <가져올 범위>를 여기서도 적용한다 (2026-08-28) — 화면(ssPvApplyFilter)만 거르면
           DB 에는 뺀 자료가 그대로 들어간다. 판정 기준은 화면과 같게 출고장 이름(물류센터명+입고장). */
      if(it.filter){
        rs=rs.filter(function(o){
          var kj=ssPvIsKJ((''+(o.dcNm||''))+(o.inwh||'')+(o.zone||''));
          return it.filter==='only' ? kj : !kj;
        });
      }
      // 원본파일명은 <행마다> 그 행이 나온 파일로 — 나중에 어느 파일에서 온 자료인지 추적한다
      rs.forEach(function(o){ o.srcFile=it.name||''; });
      rows=rows.concat(rs);
    });
    /* ★0줄이면 알린다 (2026-11-24) — 종전엔 조용히 return 해 「✅ 생성」 만 보이고 DB 에는 안 들어갔다(물류센터 칸 없는 양식) */
    if(!rows.length){ (window._alertBox ? _alertBox('발주현황표가 <b>저장되지 않았습니다</b> — 물류센터(물류센터명·물류센터코드) 칸이 없는 양식입니다.<br>물류센터가 있는 발주현황표로 다시 올려 주세요.', {icon:'⛔'}) : alert('발주현황표가 저장되지 않았습니다 — 물류센터 칸이 없는 양식입니다.')); return; }
    var _noDc=rows.filter(function(o){ return !(''+(o.dcCd||'')).trim() && !(''+(o.dcNm||'')).trim(); }).length;
    if(_noDc){ (window._alertBox ? _alertBox('발주현황표가 <b>저장되지 않았습니다</b> — 물류센터가 빈 행이 <b>'+_noDc.toLocaleString()+'</b>건 있습니다.<br>물류센터를 채운 파일로 다시 올려 주세요.', {icon:'⛔'}) : alert('물류센터가 빈 행이 '+_noDc+'건 있어 저장하지 않았습니다.')); return; }
    // 복합키=(납품일자 DLV_DT 행별) + (물류센터 DC_CD 행별). 출고일자·사업장은 키 아님(출고일자는 값으로만 저장).
    //  ★출고일자 = baseDt(프리뷰 확정값 = 엑셀 납기일자) — 출고장·파일 구분 없이 전 행 동일(2026-07-29 확정).
    /* 출고일자(SHPOUT_DT) — perFile 이면 <행마다 그 엑셀의 납품일자>, 아니면 baseDt 하나로 통일.
       ⚠납품일자(DLV_DT)는 배치키라 절대 덮지 않는다 — 비어 있을 때만 baseDt 로 채운다. */
    rows.forEach(function(o){
      if(!o.dlvDt) o.dlvDt=baseDt;
      o.shpoutDt = perFile ? (o.dlvDt||baseDt) : baseDt;
    });
    var body=JSON.stringify(rows), nRows=rows.length;
    shpProgShow('업로드 중… (0 / '+nRows.toLocaleString()+'건)');
    var xhr=new XMLHttpRequest();
    xhr.open('POST', KONET_CTX+'/shipout/saveShipoutMst.do', true);
    xhr.setRequestHeader('Content-Type', 'application/json');
    xhr.withCredentials=true;
    // 1) 업로드 진행 — 실제 전송 바이트로 0~25% (건수는 근사표기)
    xhr.upload.onprogress=function(ev){
      if(!ev.lengthComputable) return;
      var frac=ev.loaded/ev.total;
      shpProgUpload(frac, '업로드 중… ('+Math.round(frac*nRows).toLocaleString()+' / '+nRows.toLocaleString()+'건)');
    };
    // 2) 업로드 완료 → 서버 반영 구간: 경과시간 추정 %로 25→95% 전진
    xhr.upload.onload=function(){ shpProgServerStart(nRows); };
    xhr.onload=function(){
      shpProgDone();                 // 실제 응답 → 100% 스냅
      setTimeout(shpProgHide, 500);
      var ok=(xhr.status>=200 && xhr.status<300), t=xhr.responseText;
      /* ★★재고 반영 실패를 «조용히» 넘기지 않는다 (2026-09-10 신설) —
           종전에는 서버가 재고연동 실패를 로그에만 남기고 저장은 성공으로 끝냈다.
           그러면 자료는 들어갔는데 재고만 안 맞고, 아무도 모른 채 나중에
           「재고조정도 안 했는데 재고가 틀어졌다」로 나타난다.
         응답 모양 : "<건수>|STOCKFAIL:<사유>" — 앞의 건수는 종전 그대로다. */
      /* ★사업장 자동 등록 결과 (2026-09-16 P2-c) — 응답 맨 끝 "|BIZ:{json}" 을 먼저 떼어 낸다(STOCKFAIL 보다 뒤에 붙는다).
           {newCnt: 새로 마스터에 넣은 사업장 수, noAddr:[{bizCd,bizNm}…]} = 주소 없는 직송 사업장 */
      var bizInfo=null;
      if(ok && t){ var _bi=t.lastIndexOf('|BIZ:'); if(_bi>=0){ try{ bizInfo=JSON.parse(t.slice(_bi+5)); }catch(e){ bizInfo=null; } t=t.slice(0,_bi); } }
      var stkFail='';
      if(ok && t && t.indexOf('|STOCKFAIL:')>=0){
        var _p=t.split('|STOCKFAIL:'); t=_p[0]; stkFail=_p[1]||'알 수 없는 오류';
      }
      /* 파일끼리 겹친 줄 (2026-11-24) — 응답 "<건수>|DUP:n" · 같은 날을 담은 파일 두 개를 함께 올리면 겹친 줄은 뒤 파일 것만 저장된다 */
      var dupN=0; if(ok && t && t.indexOf('|DUP:')>=0){ var _d=t.split('|DUP:'); t=_d[0]; dupN=+_d[1]||0; }
      if(ok){
        ssToast('💾 서버 저장 완료 — 출고일자 '+(perFile?'<b>파일별 납품일자</b>':baseDt)+' · <b>'+t+'</b>건 (기존 자료 초기화 후 생성)'
          +(dupN?(' · <span style="color:#a85700" title="함께 올린 파일끼리 같은 날 · 같은 물류센터 · 같은 발주번호 줄이 겹쳐, 뒤 파일 것만 저장했습니다(두 번 들어가는 것을 막음)">파일끼리 겹친 '+dupN.toLocaleString()+'건 한 번만</span>'):''));
        if(stkFail){
          /* 자료는 들어갔다 — 재고만 안 붙었다. 사람이 [출고반영 재집계] 한 번 눌러야 맞는다. */
          var _m='<div style="text-align:left;line-height:1.7">자료는 <b>저장됐습니다</b>. 그런데 <b style="color:#c0392b">재고 반영에 실패</b>했습니다.'
               + '<div style="margin:8px 0;font-size:12.5px;color:#5b6b7a">지금은 <b>올린 수량이 재고에서 빠지지 않은 상태</b>입니다 —'
               + ' 재고현황의 <b>[🔄 출고반영 재집계]</b> 를 한 번 눌러 주세요.</div>'
               + '<div style="font-size:12px;color:#8a97a3">사유 : '+String(stkFail).replace(/</g,'&lt;')+'</div></div>';
          if(window._alertBox) window._alertBox(_m, { icon:'⚠️' });
          else ssToast('⚠️ 재고 반영 실패 — [출고반영 재집계]를 눌러 주세요. ('+stkFail+')');
        }
        /* 새 사업장·주소 없는 직송 사업장 (2026-09-16 P2-c) — 종전엔 택배납기관리에서 「신규」 배지를 찾아다녀야 했다.
             주소가 없으면 택배 엑셀에 주소가 빈 채로 나간다 → 여기서 바로 알리고 [택배납기관리로] 단추로 보낸다(막지 않는다). */
        if(bizInfo && (Number(bizInfo.newCnt)>0 || (bizInfo.noAddr||[]).length)){
          var _na=bizInfo.noAddr||[], _esc=function(s){ return String(s==null?'':s).replace(/</g,'&lt;'); };
          var _bm='<div style="text-align:left;line-height:1.7">';
          if(Number(bizInfo.newCnt)>0) _bm+='새 사업장 <b>'+Number(bizInfo.newCnt)+'곳</b>을 사업장 마스터에 등록했습니다 <span style="font-size:12px;color:#8a97a3">(코드·이름만)</span>.';
          if(_na.length){
            _bm+=(Number(bizInfo.newCnt)>0?'<div style="margin-top:8px">':'<div>')+'<b style="color:#c0392b">주소가 없는 직송 사업장 '+_na.length+'곳</b> — 이대로면 택배 엑셀에 주소가 빈 채로 나갑니다.'
               +'<div style="margin:6px 0 0;font-size:12.5px;color:#5b6b7a">'+_na.slice(0,10).map(function(b){ return _esc(b.bizNm)+' <span style="color:#8a97a3">['+_esc(b.bizCd)+']</span>'; }).join(' · ')+(_na.length>10?' 외 '+(_na.length-10)+'곳':'')+'</div></div>';
          }
          _bm+='</div>';
          var _opt={ icon: _na.length?'📮':'✅' };
          if(_na.length && window.logiFrame){ _opt.okText='택배납기관리에서 주소 넣기'; _opt.onOk=function(){ logiFrame('parcelout', KONET_CTX+'/shipout/parcelOut.do', document.querySelector('.mi[data-key="parcelout"]')); }; }
          if(window._alertBox) window._alertBox(_bm, _opt);
          else ssToast((Number(bizInfo.newCnt)>0?'새 사업장 '+Number(bizInfo.newCnt)+'곳 등록 · ':'')+(_na.length?'주소 없는 직송 사업장 '+_na.length+'곳 — 택배납기관리에서 주소를 넣어 주세요':''));
        }
        ssContractCheck(rows);                                   // ★계약 만료·임박 품목 알림 (2026-10-27)
        if(window.ssLoadShipoutFromDB) ssLoadShipoutFromDB();   // 저장 끝나면 출고일자로 DB 조회 1회 자동 실행
        /* 납기출고현황표(iframe)도 다시 조회 (2026-12-26) — 종전엔 그 화면이 포커스를 받을 때마다 스스로 재조회했는데, 표를 누를 때도 돌아서 뺐다 */
        try{ var _f2=document.getElementById('if-shipstatus2'); if(_f2 && _f2.contentWindow) _f2.contentWindow.postMessage({type:'konetAsqRefresh'}, '*'); }catch(e){}
        if(window.ssUpHistLoad) ssUpHistLoad();                 // 방금 올린 배치가 좌측 '올린 이력' 맨 위로 올라오게
        if(window.ssArchiveApplied) ssArchiveApplied(srcFile);  // 반영 끝난 엑셀은 상단 목록에서 「_반영됨」으로 치운다
      }
      else ssToast('⚠️ 서버 저장 실패: '+(t||('HTTP '+xhr.status)));
    };
    xhr.onerror=function(){ shpProgHide(); ssToast('⚠️ 서버 저장 통신오류 — 네트워크를 확인하세요.'); };
    xhr.ontimeout=function(){ shpProgHide(); ssToast('⚠️ 저장 시간 초과 — 잠시 후 다시 시도하세요.'); };
    xhr.send(body);
  }

  /* ── 계약 만료·임박 알림 (2026-10-27 사용자 「계약 만료가 다가오면 삼성 출고장 받을 때 알 수 있게」) ──────────────
     발주현황표를 저장한 뒤, 이번에 올린 품목코드 가운데 «지금 계약»(납품 시작이 오늘 이전인 계약 중 가장 늦은 것)이
     ① 이미 만료(납품 종료 < 오늘) ② 60일(두 달) 안에 만료되는 품목을 모아 알린다(2026-11-10 사용자 「한 달 전 → 두 달로」, 종전 30일). 기준은 상품코드 등록의 「만료·임박」 배지와 같다(ctPick·ctState).
     · 단가는 만료돼도 그대로다(다음 계약 전까지 마지막 계약단가) — 알림은 «계약 갱신을 챙기라»는 뜻이지 막는 장치가 아니다.
     · [상품코드 등록에서 보기] = 그 코드들만 목록에 남겨 연다(window.konetPcOnly 를 상품코드 등록 화면이 받아 간다).
     · 같은 알림창을 쓰는 다른 안내(재고 반영 실패·새 사업장)가 떠 있으면 그것을 닫은 뒤에 띄운다 — 알림창은 하나라 겹치면 앞 것이 사라진다.
     · 계약 표가 없거나 읽기 실패면 조용히 넘어간다(업로드는 이미 끝났다). */
  var SS_CT_SOON=60;   /* 임박 기준 일수 — 상품코드 등록 prodcd.jsp CT_SOON 과 같은 값 (2026-11-10 30 → 60) */
  function _ssYmd(dd){ return ''+dd.getFullYear()+('0'+(dd.getMonth()+1)).slice(-2)+('0'+dd.getDate()).slice(-2); }
  function _ssDt8(d){ d=String(d||''); return d.length===8 ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : d; }
  function ssContractCheck(rows){
    var seen={}, cds=[], nmOf={};
    (rows||[]).forEach(function(o){ var c=(''+(o.itemCd||'')).trim(); if(c && !seen[c]){ seen[c]=1; cds.push(c); nmOf[c]=o.itemNm||''; } });
    if(!cds.length) return;
    fetch(KONET_CTX+'/prod/contractList.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
      .then(function(r){ return r.json(); })
      .then(function(j){
        var by={}; ((j&&j.data)||[]).forEach(function(c){ var k=String(c.prodCd||''); if(seen[k]) (by[k]=by[k]||[]).push(c); });
        var t=_ssYmd(new Date()), lim=new Date(); lim.setDate(lim.getDate()+SS_CT_SOON); var t30=_ssYmd(lim), hit=[];
        cds.forEach(function(cd){ var a=by[cd]; if(!a) return; var cur=null, nxt=null;
          a.forEach(function(c){ var fr=String(c.frDt||''); if(fr<=t){ if(!cur||fr>String(cur.frDt)) cur=c; } else if(!nxt||fr<String(nxt.frDt)) nxt=c; });
          if(!cur || !cur.toDt) return;                                 /* 지금 계약이 없거나 종료일이 없으면 무기한 */
          if(nxt) return;                                               /* ★다음 계약이 이미 등록돼 있으면 알릴 것이 없다 (2026-10-28 사용자 「추가 계약정보가 없는 경우」) */
          var to=String(cur.toDt), k = to<t ? 'end' : (to<=t30 ? 'soon' : '');
          if(!k) return;
          var left=Math.round((new Date(+to.slice(0,4),+to.slice(4,6)-1,+to.slice(6,8)) - new Date(+t.slice(0,4),+t.slice(4,6)-1,+t.slice(6,8)))/864e5);
          hit.push({ cd:cd, nm:(cur.prodNm||nmOf[cd]||''), to:to, price:cur.contractPrice, k:k, left:left, nxt:nxt }); });
        if(!hit.length) return;
        hit.sort(function(a,b){ return a.to<b.to?-1:(a.to>b.to?1:0); });
        ssCtAlert(hit);
      })
      .catch(function(){});
  }
  function ssCtAlert(hit){
    var esc=function(v){ return String(v==null?'':v).replace(/&/g,'&amp;').replace(/</g,'&lt;'); };
    var nEnd=hit.filter(function(x){ return x.k==='end'; }).length, nSoon=hit.length-nEnd, MAX=15;
    var h='<div style="text-align:left;line-height:1.6">이번 발주현황표에 <b>계약 확인이 필요한 품목 '+hit.length+'개</b>가 있습니다'
      +' <span style="font-size:12px;color:#8a97a3">('+(nEnd?'만료 '+nEnd:'')+(nEnd&&nSoon?' · ':'')+(nSoon?SS_CT_SOON+'일 안 만료 '+nSoon:'')+')</span>'
      +'<div style="max-height:300px;overflow:auto;margin:8px 0;border:1px solid #dbe2ea;border-radius:8px"><table style="width:100%;border-collapse:collapse;font-size:12.5px">'
      +'<tr style="background:#eef3f6"><th style="padding:4px 6px;text-align:left;white-space:nowrap">품목코드</th><th style="padding:4px 6px;text-align:left;min-width:320px">품명</th><th style="padding:4px 6px;white-space:nowrap">납품 종료</th><th style="padding:4px 6px;text-align:right;white-space:nowrap">계약단가</th></tr>'   /* 품명 칸 넓게 (2026-11-20 「품명 칸도 넓게」) — 나머지 셋은 한 줄 고정 */
      +hit.slice(0,MAX).map(function(x){
         var st = x.k==='end' ? '<span style="color:#c0392b;font-weight:700">만료</span>' : '<span style="color:#b06a00;font-weight:700">'+x.left+'일 남음</span>';
         var nx = x.nxt ? '<div style="font-size:11px;color:#2f4f9a">다음 계약 '+_ssDt8(x.nxt.frDt)+' 부터 등록됨</div>' : '';   /* 2026-10-28 부터 nxt 가 있는 품목은 목록에 안 들어온다 — 옛 호환용 */
         return '<tr style="border-top:1px solid #eef1f4"><td style="padding:4px 6px;font-family:Consolas,monospace;white-space:nowrap">'+esc(x.cd)+'</td><td style="padding:4px 6px;min-width:320px">'+esc(x.nm)+nx+'</td>'
           +'<td style="padding:4px 6px;text-align:center;white-space:nowrap">'+_ssDt8(x.to)+'<br>'+st+'</td><td style="padding:4px 6px;text-align:right;white-space:nowrap">'+Number(x.price||0).toLocaleString()+'</td></tr>'; }).join('')
      +'</table></div>'
      +(hit.length>MAX?'<div style="font-size:12px;color:#8a97a3">… 외 '+(hit.length-MAX)+'개 — 상품코드 등록에서 모두 봅니다</div>':'')
      +'<div style="font-size:12px;color:#5b6b7a">다음 계약이 아직 없는 품목만 보입니다 · 만료돼도 단가는 마지막 계약단가 그대로 갑니다 — 새 계약이 오면 상품코드 등록 ▸ 계약정보 탭이나 [📄 계약 엑셀]로 넣으세요.</div></div>';
    var cds=hit.map(function(x){ return x.cd; });
    var opt={ icon:'📄', okText:'상품코드 등록에서 보기', onOk:function(){
      window.konetPcOnly={ cds:cds, label:'발주현황표 계약 확인 '+cds.length+'개' };
      var el=document.querySelector('.mi[data-key="prodcd"]');
      if(window.logiFrame) logiFrame('prodcd', KONET_CTX+'/prod/prodcd.do', el);
    } };
    /* 다른 알림이 떠 있으면 닫힐 때까지 기다린다(최대 10분) */
    var tries=0;
    (function show(){ var bd=document.getElementById('confirmBackdrop');
      if(bd && bd.style.display==='flex' && tries++<1500){ setTimeout(show, 400); return; }
      /* ★선택 사항이다 (2026-10-27 사용자 「사용자 선택이고 업무 진행 계속이죠」) — 단추 둘 : [닫기 — 업무 계속] / [상품코드 등록에서 보기].
           업로드는 이미 저장됐고, 닫아도 아무것도 바뀌지 않는다. 확인창의 취소 단추 글자를 잠시 바꿨다가 창이 닫히면 「취소」로 되돌린다(다른 화면 확인창에 남지 않게). */
      if(window._confirmBox){
        window._confirmBox({ msg:h, icon:'📄', okText:opt.okText, okColor:'blue', onOk:opt.onOk, onCancel:function(){} });
        var cc=document.getElementById('confirmCancel'), bd2=document.getElementById('confirmBackdrop');
        /* ★창 넓히기 + 오른쪽 끌어 늘리기 (2026-11-20 사용자 「우측 리사이징되게 · 우측 조금 확대」) — 공용 확인창(ui-message .cfm-box)은 폭 340px 고정이라
             표의 「납품 종료·계약단가」 칸이 오른쪽으로 잘려 가로 스크롤이 생겼다. 이 알림일 때만 760px 로 열고(품명 칸 넓게 — 같은 날 600 → 760) 오른쪽 아래 모서리를 끌면 더 넓어진다(resize).
             창이 닫히면 원래 모양으로 되돌린다 — 다른 화면의 확인창은 종전 그대로 */
        var bx=bd2 && bd2.querySelector('.cfm-box'), bxOld=bx ? [bx.style.width, bx.style.maxWidth, bx.style.minWidth, bx.style.resize, bx.style.overflow] : null;
        if(bx){ bx.style.width='760px'; bx.style.maxWidth='96vw'; bx.style.minWidth='340px'; bx.style.resize='horizontal'; bx.style.overflow='auto'; bx.title='오른쪽 아래 모서리를 끌면 넓어집니다'; }
        var restore=function(){ if(cc) cc.textContent='취소'; if(bx && bxOld){ bx.style.width=bxOld[0]; bx.style.maxWidth=bxOld[1]; bx.style.minWidth=bxOld[2]; bx.style.resize=bxOld[3]; bx.style.overflow=bxOld[4]; bx.title=''; } };
        if(cc) cc.textContent='닫기 — 업무 계속';
        (function back(){ if(bd2 && bd2.style.display==='flex'){ setTimeout(back, 300); return; } restore(); })();
      } else if(window._alertBox) window._alertBox(h, opt); else ssToast('📄 계약 확인 필요 '+hit.length+'개 (만료 '+nEnd+' · 임박 '+nSoon+') — 상품코드 등록 ▸ 「만료·임박만」');
    })();
  }
  window.ssContractCheck=ssContractCheck;

  // 일자별(단일 일자) 조건인지
  function ssIsSingleDay(){
    var f=(document.getElementById('ssDateFrom')||{}).value||'', t=(document.getElementById('ssDateTo')||{}).value||'';
    return !!(f && f===t) ? f : '';
  }

  // 해당일자 출고데이터 저장 (일자별 조건에서만)
  function ssSaveData(){
    var d=ssIsSingleDay();
    if(!d){ ssToast('⚠️ 출고데이타저장은 일자별(시작=종료) 조건에서만 가능합니다.'); return; }
    var ag=ssAggregate();
    if(!(ag.totQty>0)){ ssToast('⚠️ '+d+' 출고 데이터가 없습니다.'); return; }
    var items=Object.keys(ag.items).length;
    ssConfirm('<b>'+d+'</b> 출고데이터를 저장하시겠습니까?<br>품목 <b style="color:#137a6c">'+items+'</b>종 · 출고 <b style="color:#137a6c">'+ssNum(ag.totQty)+'</b> BOX'
      +'<br><br><span style="color:#9aa7b3">※ 데모: 브라우저에 저장됩니다. 실제 운영 시 서버 출고테이블에 저장됩니다.</span>',
      function(){
        try{ localStorage.setItem('ssSaved_'+d, JSON.stringify({date:d, qty:ag.totQty, items:items})); }catch(e){}
        ssToast('💾 <b>'+d+'</b> 출고데이터 저장 완료 (품목 '+items+'종 · '+ssNum(ag.totQty)+' BOX)');
      });
  }

  // 출고현황표 → 엑셀(.xlsx) : 데이터 모델에서 깔끔한 숫자표로 재구성(날짜 오인 방지) + 상단 출고일자
  function ssDownload(){
    if(typeof XLSX==='undefined'){ ssToast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
    var ag=ssAggregate();
    var keys=Object.keys(ag.items).sort(function(a,b){ var A=ag.items[a],B=ag.items[b]; return A.brand.localeCompare(B.brand,'ko')||A.name.localeCompare(B.name,'ko'); });
    if(!keys.length){ ssToast('⚠️ 출력할 데이터가 없습니다.'); return; }
    var zones=Object.keys(ag.zoneSet).sort();
    var f=(document.getElementById('ssDateFrom')||{}).value||'', t=(document.getElementById('ssDateTo')||{}).value||'';
    var dlab=(f&&f===t)?f:(f+' ~ '+t);
    var colTot={}; zones.forEach(function(z){ keys.forEach(function(k){ colTot[k]=(colTot[k]||0)+((ag.matrix[z]&&ag.matrix[z][k])||0); }); });
    function cv(v){ return v?v:''; }                 // 0은 공백(숫자형 유지)
    function row(label, getv){
      var cells=[], sum=0;
      keys.forEach(function(k){ var v=getv(k)||0; sum+=v; cells.push(cv(v)); });
      return ssSumFront ? [label, sum].concat(cells) : [label].concat(cells, [sum]);
    }
    var aoa=[];
    aoa.push(['출고현황표']);
    aoa.push(['출고일자', dlab]);
    aoa.push([]);
    // 헤더 2행 (사업장 / 품목(코드))
    var h1=ssSumFront?['출고장 \\ 품목','합계']:['출고장 \\ 품목'];
    var h2=ssSumFront?['','']:[''];
    for(var i=0;i<keys.length;){
      var br=ag.items[keys[i]].brand, j=i; while(j<keys.length && ag.items[keys[j]].brand===br) j++;
      h1.push(br); for(var x=i+1;x<j;x++) h1.push('');
      for(var p=i;p<j;p++){ var it=ag.items[keys[p]]; h2.push(ssShortName(it.name)+(it.code?(' ('+it.code+')'):'')); }
      i=j;
    }
    if(!ssSumFront){ h1.push('합계'); h2.push(''); }
    aoa.push(h1); aoa.push(h2);
    // 출고장 그룹별 (그룹순서 설정 반영 — 물류센터명 기준, 데시보드2와 공유)
    var byL={}, letters=[]; zones.forEach(function(z){ var L=(z.charAt(0)||'').toUpperCase(); if(!byL[L]){ byL[L]=[]; letters.push(L); } byL[L].push(z); });
    function _lblOf(L){ var _n=(''+(byL[L][0]||'')).replace(/\s*\d+\s*$/,'').trim(); return (_n.length>1)?_n:(L+'출고장'); }
    letters.sort(function(a,b){ var la=_lblOf(a), lb=_lblOf(b); var ia=ssGroupOrder.indexOf(la), ib=ssGroupOrder.indexOf(lb); if(ia>=0&&ib>=0) return ia-ib; if(ia>=0) return -1; if(ib>=0) return 1; return la.localeCompare(lb,'ko'); });
    /* ★화면과 같은 3단 소계(묶음 → 센터 → 입고장) + 묶음 합계는 머리줄 바로 밑 (2026-09-02 「연관 엑셀에도 적용」).
         ⚠이 표의 zones 는 위에서 단순 sort() 라 센터·입고장이 흩어져 있었다 — 묶음 안에서 화면과 같은 차례
           (센터 → 입고장번호 → 직송) 로 다시 세워야 소계가 제대로 묶인다.
         ⚠묶음 이름도 종전 `L+'출고장'`(= '평출고장' 처럼 첫 글자만) → 물류센터명(_lblOf)으로 바로잡았다. */
    letters.forEach(function(L){
      var _gl=_lblOf(L), zl=byL[L].slice().sort(function(a,b){
        var c=ssCenterOf(a).localeCompare(ssCenterOf(b),'ko'); if(c!==0) return c;
        var na=ssInwhNo(a), nb=ssInwhNo(b); if(na!==nb) return na-nb;
        var ja=/\s직송$/.test(a)?1:0, jb=/\s직송$/.test(b)?1:0; if(ja!==jb) return ja-jb;
        return a.localeCompare(b,'ko');
      });
      aoa.push(['▼ '+_gl]);
      var _gMark=aoa.length;                       // 묶음 합계가 들어갈 자리(머리줄 바로 밑)
      function _zt(z){ var t=0; keys.forEach(function(k){ t+=((ag.matrix[z]&&ag.matrix[z][k])||0); }); return t; }
      function _split(list){ var d=0,j=0; list.forEach(function(z){ var t=_zt(z); if(/\s직송$/.test(z)) j+=t; else d+=t; }); return (j>0)?(' (배송 '+ssNum(d)+' · 직송 '+ssNum(j)+')'):''; }
      function _sumRow(label, list){ return row(label, function(k){ var s=0; list.forEach(function(z){ s+=(ag.matrix[z]&&ag.matrix[z][k])||0; }); return s; }); }
      var _cCnt={}; zl.forEach(function(z){ var c=ssCenterOf(z); _cCnt[c]=(_cCnt[c]||0)+1; });
      var _cMulti=Object.keys(_cCnt).length>1;
      var _iCnt={}, _cIG={};
      zl.forEach(function(z){ var k=ssInwhKey(z); if(_iCnt[k]==null){ _iCnt[k]=0; var _c0=ssCenterOf(z); _cIG[_c0]=(_cIG[_c0]||0)+1; } _iCnt[k]++; });
      var _cCur=null,_cZl=[],_cIdx=0, _iCur=null,_iZl=[],_iIdx=0;
      function _cF(){ if(_cCur!==null && _cMulti && _cCnt[_cCur]>1) aoa.splice(_cIdx,0,_sumRow('  ▣ '+_cCur+' 합계'+_split(_cZl), _cZl)); _cZl=[]; }
      function _iF(){ if(_iCur!==null && _iCnt[_iCur]>1 && _cIG[ssCenterOf(_iZl[0])]>1) aoa.splice(_iIdx,0,_sumRow('   ▷ '+ssZoneBase(_iZl[0])+_split(_iZl), _iZl)); _iZl=[]; }
      zl.forEach(function(z){
        var _zc=ssCenterOf(z), _zi=ssInwhKey(z);
        if(_iCur!==null && _zi!==_iCur) _iF();      // ★센터보다 먼저
        if(_cCur!==null && _zc!==_cCur) _cF();
        if(!_cZl.length) _cIdx=aoa.length;
        if(!_iZl.length) _iIdx=aoa.length;
        _cCur=_zc; _cZl.push(z); _iCur=_zi; _iZl.push(z);
        /* 이름 옆 수량도 화면(td .z-qty)과 똑같이 (2026-09-02 「엑셀도 낱개 숫자」) */
        aoa.push(row('    '+ssZoneLabText(z)+'  '+ssNum(_zt(z)), function(k){ return (ag.matrix[z]&&ag.matrix[z][k])||0; }));   // 「평택 1 배송 7」(2026-09-02, 화면과 동일)
      });
      _iF(); _cF();
      aoa.splice(_gMark, 0, _sumRow('★ '+_gl+' 합계'+_split(zl), zl));
    });
    aoa.push(row('전체 출고장 합계', function(k){ return colTot[k]||0; }));
    if(ag.unassigned>0) aoa.push(row('미배정('+ag.unassigned+'건)', function(k){ return ag.unMatrix[k]||0; }));
    aoa.push([]);
    aoa.push(['■ 출고내역 · 재고량']);
    var base={}; keys.forEach(function(k){ var it=ag.items[k]; base[k]=30+(ssHash(it.code||it.name)%150); });
    aoa.push(row('재고량(기초)', function(k){ return base[k]; }));
    var selLbl=(f&&f===t)?(f===SS_TODAY?'당일 출고':'선택일 출고'):'기간 출고';
    aoa.push(row(selLbl, function(k){ return colTot[k]||0; }));
    var ym=SS_TODAY.slice(0,7), mTot={};
    SHIP_DATA.forEach(function(r){ if(!r.zone) return; if((''+(r.date||SS_TODAY)).slice(0,7)!==ym) return; var c=(''+(r.code||'')).trim(), kk=c?c:('NM:'+r.item); mTot[kk]=(mTot[kk]||0)+(+r.qty||0); });
    aoa.push(row('당월 출고('+ym+')', function(k){ return mTot[k]||0; }));
    aoa.push(row('현재고', function(k){ return base[k]-(colTot[k]||0); }));
    SS_MONTHS.forEach(function(mn){ aoa.push(row(mn+' 출고', function(k){ var it=ag.items[k]; return ssHash((it.code||it.name)+mn)%9; })); });

    var ws=XLSX.utils.aoa_to_sheet(aoa);
    ws['!cols']=[{wch:16}].concat(keys.map(function(){ return {wch:11}; })).concat([{wch:9}]);
    if(ssSumFront) ws['!cols'].splice(1,0,{wch:9});
    var wb=XLSX.utils.book_new(); XLSX.utils.book_append_sheet(wb, ws, '출고현황표');
    XLSX.writeFile(wb, '출고현황표_'+(f||'')+((t&&t!==f)?'~'+t:'')+'.xlsx');
    ssToast('📥 출고현황표 엑셀 저장 완료 (출고일자 '+dlab+')');
  }

  // xlsx-js-style(무료·MIT, SheetJS 스타일 지원 포크) 지연 로드 — 색·테두리 엑셀 전용.
  //   · 로컬(폐쇄망 대비) 우선 → 실패 시 CDN 순으로 시도
  //   · 읽기용 원본 XLSX 는 건드리지 않도록, 로드 후 window.XLSX 를 즉시 원복하고 스타일본만 캐시
  var _XLSXStyle=null;
  var _XLSXStyleSrcs=[
    /* ★?v= 를 반드시 붙인다 (2026-08-28) — 이 파일은 우리가 고쳐 쓴다(틀 고정 기능 추가분).
         버전이 없으면 브라우저가 <예전 파일을 캐시>해 고친 내용이 반영되지 않는다.
         실제로 A열 고정이 안 걸린다는 신고가 이것 때문이었다. 파일을 또 고치면 이 숫자도 올릴 것. */
    KONET_CTX+'/assets/vendor/xlsx-js-style/xlsx.bundle.js?v=20260903b',
    'https://cdn.jsdelivr.net/npm/xlsx-js-style@1.2.0/dist/xlsx.bundle.js'
  ];
  function ssLoadStyleXlsx(cb){
    if(_XLSXStyle){ cb(_XLSXStyle); return; }
    var prev=window.XLSX, i=0;
    (function tryNext(){
      if(i>=_XLSXStyleSrcs.length){ window.XLSX=prev; cb(null); return; }
      var s=document.createElement('script');
      s.src=_XLSXStyleSrcs[i++];
      s.onload=function(){ _XLSXStyle=window.XLSX; window.XLSX=prev; cb(_XLSXStyle); };
      s.onerror=function(){ window.XLSX=prev; tryNext(); };   // 다음 소스로 폴백
      document.head.appendChild(s);
    })();
  }

  // 출고장별 엑셀(.xlsx) : ★ 한 장(시트 1개)에 출고장을 위→아래로 구분해 쌓음 + 색/테두리(출고장 화면 스타일)
  //   · 각 출고장 블록에는 그 출고장에 '출고량이 있는 품목만' 나열(상품 없는 품목 제외)
  //   · 물건 없는 출고장은 블록 자체를 생략, 출고장 사이는 빈 줄로 구분
  function ssDownloadByZone(){
    ssLoadStyleXlsx(function(XLSXS){
      var LIB = XLSXS || window.XLSX;               // 스타일본 실패 시 원본(무색)으로라도 저장
      var styled = !!XLSXS;
      if(!LIB){ ssToast('⚠️ 엑셀 모듈을 불러오지 못했습니다(인터넷 필요).'); return; }
      var ag=ssAggregate();
      var f=(document.getElementById('ssDateFrom')||{}).value||'', t=(document.getElementById('ssDateTo')||{}).value||'';
      var dlab=(f&&f===t)?f:(f+' ~ '+t);
      // 매트릭스 key → 품목명/사업장/코드 (미배정 key 도 안전 처리)
      function kName(k){ return (ag.items[k]&&ag.items[k].name) || (String(k).indexOf('NM:')===0? String(k).slice(3): k); }
      function kBrand(k){ return (ag.items[k]&&ag.items[k].brand) || ''; }
      function kCode(k){ return (ag.items[k]&&ag.items[k].code) || (String(k).indexOf('NM:')===0? '': k); }
      function srt(a,b){ return kBrand(a).localeCompare(kBrand(b),'ko')||kName(a).localeCompare(kName(b),'ko'); }

      var COLS=5;                 // No | 사업장 | 품목명 | 품목코드 | 출고수량
      var aoa=[], merges=[], meta=[];   // meta[r] = 행 유형(스타일 적용용)
      function mergeRow(ri, e){ merges.push({s:{r:ri,c:0}, e:{r:ri,c:(e==null?COLS-1:e)}}); }
      function push(row, ty, mEnd){ aoa.push(row); meta.push(ty); if(mEnd!=null) mergeRow(aoa.length-1, mEnd); }
      /* 중간 끼워넣기 (2026-09-02 센터 합계 줄을 블록 맨 앞으로 — 화면과 같은 자리) — aoa·meta 를 같이 벌리고,
           ★이미 기록된 병합(merges)은 절대 행번호라 idx 이후 것을 한 줄씩 밀어야 한다(안 밀면 병합이 엉뚱한 줄에 걸린다). */
      function insertAt(idx, row, ty, mEnd){
        aoa.splice(idx,0,row); meta.splice(idx,0,ty);
        merges.forEach(function(m){ if(m.s.r>=idx){ m.s.r++; m.e.r++; } });
        if(mEnd!=null) merges.push({s:{r:idx,c:0}, e:{r:idx,c:mEnd}});
      }
      // 상단 제목
      push(['출고장별 출고현황'], 'title', COLS-1);
      push(['출고일자  '+dlab], 'date', COLS-1);
      push([], 'blank');

      // 출고장별 납기일자 집계 — SHIP_DATA 행에서 zone → 납기일자 distinct
      var zoneDlv={};
      (SHIP_DATA||[]).forEach(function(r){ if(!r||!r.zone) return; var d=(''+(r.dlvDt||'')).trim(); if(!d) return; (zoneDlv[r.zone]=zoneDlv[r.zone]||{})[d]=1; });
      function dlvLabelOf(z){ var a=Object.keys(zoneDlv[z]||{}).sort(); return a.length?('납기일자 '+a.join(', ')):''; }

      // 출고장 1개 블록을 아래로 이어붙임
      function block(zoneLabel, keys, get, extra, jik){
        var tot=0; keys.forEach(function(k){ tot+=(get(k)||0); });
        push(['▣ '+zoneLabel+'   (품목 '+keys.length+'종 · 출고 '+ssNum(tot)+(extra?(' · '+extra):'')+')'], jik?'zonej':'zone', COLS-1);   // 출고장 제목줄(직송=빨간 글씨)
        push(['No','사업장','품목명','품목코드','출고수량'], 'head');                                    // 컬럼 헤더
        keys.forEach(function(k,ix){ push([ix+1, kBrand(k), kName(k), kCode(k), get(k)||0], 'item'); }); // 품목행(수량>0만, 출고장별 1번부터)
        push(['소계','','','',tot], 'sub', COLS-2);                                                     // 소계(라벨 병합)
        push([], 'blank');                                                                              // 출고장 구분 빈 줄
      }

      // 출고장 정렬 — 그룹(물류센터명) 순서설정 반영 후, 그룹 내 이름순 (데시보드2와 공유)
      function _gidx(z){ var lbl=(''+z).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); var i=ssGroupOrder.indexOf(lbl); return i>=0?i:9999; }
      var _ctr0=function(z){ return (''+z).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); };
      var zones=Object.keys(ag.zoneSet).sort(function(a,b){ var d=_gidx(a)-_gidx(b); if(d!==0) return d;
        var c=_ctr0(a).localeCompare(_ctr0(b),'ko'); if(c!==0) return c;
        var na=ssInwhNo(a), nb=ssInwhNo(b); if(na!==nb) return na-nb;                        // ★입고장 번호 먼저(2026-09-01)
        var ja=/\s직송$/.test(a)?1:0, jb=/\s직송$/.test(b)?1:0; if(ja!==jb) return ja-jb;   // 같은 입고장 안에서만 직송이 아래
        return a.localeCompare(b,'ko'); });
      var made=0, skipped=0, grand=0;
      /* ★센터 합계 줄 (2026-08-30 「오산물류센터도 평택처럼 SUM — 엑셀도」) —
           한 센터가 블록 2개 이상(배송 1~4·직송)이면 마지막 블록 뒤에 ▣ 센터 합계 줄. */
      var _ctrNm=function(z){ return (''+z).replace(/\s*직송$/,'').replace(/\s*\d+\s*$/,'').trim(); };
      var _ctrCur=null, _ctrTot=0, _ctrBlk=0, _ctrIdx=0, _ctrZl=[];
      /* ★입고장 소계(isub)도 (2026-09-02 「연관 엑셀에도 적용」) — 화면과 같은 두 조건:
           ①그 입고장에 블록이 2개 이상 ②그 센터에 입고장이 2가지 이상(_cIG). */
      var _iCnt={}, _cIG={};
      zones.forEach(function(z){ var k=ssInwhKey(z); if(_iCnt[k]==null){ _iCnt[k]=0; var _c0=_ctrNm(z); _cIG[_c0]=(_cIG[_c0]||0)+1; } _iCnt[k]++; });
      var _iCur=null, _iTot=0, _iBlk=0, _iIdx=0, _iZl=[];
      function _zTot(z){ var mz=ag.matrix[z]||{}, t=0; Object.keys(mz).forEach(function(k){ t+=(mz[k]||0); }); return t; }
      function _split(list){ var d=0,j=0; list.forEach(function(z){ var t=_zTot(z); if(/\s직송$/.test(z)) j+=t; else d+=t; }); return (j>0)?(' (배송 '+ssNum(d)+' · 직송 '+ssNum(j)+')'):''; }
      /* 센터 합계 = 블록 <맨 앞>(2026-09-02, 화면과 동일) — 첫 출고장 ▣ 줄 바로 위에 끼운다.
           뒤 빈 줄은 출고장 블록마다 이미 있어 따로 안 넣는다. */
      function _ctrFlush(){
        if(_ctrCur!==null && _ctrBlk>1){
          insertAt(_ctrIdx, ['▣ '+_ctrCur+' 합계'+_split(_ctrZl),'','','',_ctrTot], 'sub', COLS-2);
        }
        _ctrTot=0; _ctrBlk=0; _ctrZl=[];
      }
      /* ⚠_iFlush 를 _ctrFlush 보다 먼저 — 나중에 부르면 입고장 소계가 다음 센터 영역으로 넘어간다 */
      function _iFlush(){
        if(_iCur!==null && _iBlk>1 && _cIG[_ctrNm(_iZl[0])]>1){
          insertAt(_iIdx, ['▷ '+ssZoneBase(_iZl[0])+_split(_iZl),'','','',_iTot], 'sub', COLS-2);
        }
        _iTot=0; _iBlk=0; _iZl=[];
      }
      zones.forEach(function(z){
        var mz=ag.matrix[z]||{};
        var keys=Object.keys(mz).filter(function(k){ return (mz[k]||0)>0; }); // 상품 없는(0) 품목 제외
        if(!keys.length){ skipped++; return; }                                // 물건 없는 출고장은 생략
        keys.sort(srt);
        var _c=_ctrNm(z), _zi=ssInwhKey(z);
        if(_iCur!==null && _zi!==_iCur) _iFlush();
        if(_ctrCur!==null && _c!==_ctrCur) _ctrFlush();
        if(!_ctrBlk) _ctrIdx=aoa.length;
        if(!_iBlk) _iIdx=aoa.length;
        _ctrCur=_c; _ctrZl.push(z); _iCur=_zi; _iZl.push(z);
        var _zt=0; keys.forEach(function(k){ grand+=(mz[k]||0); _zt+=(mz[k]||0); });
        _ctrTot+=_zt; _ctrBlk++; _iTot+=_zt; _iBlk++;
        block(ssZoneLabText(z), keys, function(k){ return mz[k]||0; }, dlvLabelOf(z), /\s직송$/.test(z));   // 「평택 1 배송」(2026-09-02, 화면과 동일)
        made++;
      });
      _iFlush();     // 마지막 입고장 소계 — ★센터보다 먼저
      _ctrFlush();   // 마지막 센터 합계
      // 미배정(출고장 미지정) 품목도 블록으로 (있을 때만)
      if(ag.unassigned>0){
        var uk=Object.keys(ag.unMatrix).filter(function(k){ return (ag.unMatrix[k]||0)>0; });
        if(uk.length){ uk.sort(srt); uk.forEach(function(k){ grand+=(ag.unMatrix[k]||0); }); block('미배정 · 출고장 미지정', uk, function(k){ return ag.unMatrix[k]||0; }); }
      }
      if(!made){ ssToast('⚠️ 출고량이 있는 출고장이 없습니다.'); return; }
      push(['전체 합계','','','',grand], 'grand', COLS-2);

      var ws=LIB.utils.aoa_to_sheet(aoa);
      ws['!cols']=[{wch:5},{wch:18},{wch:44},{wch:18},{wch:11}];
      ws['!merges']=merges;

      if(styled){
        var enc=LIB.utils.encode_cell;
        var LINE={style:'thin', color:{rgb:'DFE6E3'}};
        var box={top:LINE,bottom:LINE,left:LINE,right:LINE};
        var S={
          title:{ fill:{fgColor:{rgb:'178074'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          date:{ font:{color:{rgb:'1F2A37'},bold:true,sz:15}, alignment:{horizontal:'left',vertical:'center'} },
          zone:{ fill:{fgColor:{rgb:'1F9B8E'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          zonej:{ fill:{fgColor:{rgb:'FDECEA'}}, font:{color:{rgb:'C0392B'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },   // 직송 블록 제목(빨간 글씨, 2026-08-30)
          head:{ fill:{fgColor:{rgb:'E3F4EF'}}, font:{color:{rgb:'137A6C'},bold:true}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemL:{ font:{color:{rgb:'10161D'}}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          itemC:{ font:{color:{rgb:'6B7A89'}}, alignment:{horizontal:'center',vertical:'center'}, border:box },
          itemCB:{ font:{color:{rgb:'000000'}}, alignment:{horizontal:'center',vertical:'center'}, border:box }, // No·품목코드(검정)
          itemN:{ font:{color:{rgb:'1F2A37'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box }, // 출고수량 조금 크게
          subL:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'37475A'},bold:true}, alignment:{horizontal:'left',vertical:'center'}, border:box },
          subN:{ fill:{fgColor:{rgb:'F4F8F7'}}, font:{color:{rgb:'137A6C'},bold:true,sz:13}, alignment:{horizontal:'right',vertical:'center'}, border:box }, // 소계 값 크게
          grandL:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'FFFFFF'},bold:true,sz:12}, alignment:{horizontal:'left',vertical:'center'} },
          grandN:{ fill:{fgColor:{rgb:'1F2A37'}}, font:{color:{rgb:'AEF0E7'},bold:true,sz:14}, alignment:{horizontal:'right',vertical:'center'} } // 전체합계 값 크게
        };
        function put(r,c,st){ var ref=enc({r:r,c:c}); if(!ws[ref]) ws[ref]={t:'s',v:''}; ws[ref].s=st; }
        var rows=[];
        meta.forEach(function(ty,r){
          var h=null;
          if(ty==='title'){ put(r,0,S.title); h=26; }
          else if(ty==='date'){ put(r,0,S.date); h=24; }
          else if(ty==='zone'){ put(r,0,S.zone); h=22; }
          else if(ty==='zonej'){ put(r,0,S.zonej); h=22; }
          else if(ty==='head'){ for(var c=0;c<COLS;c++) put(r,c,S.head); h=20; }
          else if(ty==='item'){ put(r,0,S.itemCB); put(r,1,S.itemL); put(r,2,S.itemL); put(r,3,S.itemCB); put(r,4,S.itemN); } // 0=No, 3=품목코드 → 검정 가운데
          else if(ty==='sub'){ for(var c2=0;c2<COLS-1;c2++) put(r,c2,S.subL); put(r,COLS-1,S.subN); h=19; }
          else if(ty==='grand'){ for(var c3=0;c3<COLS-1;c3++) put(r,c3,S.grandL); put(r,COLS-1,S.grandN); h=22; }
          rows.push(h!=null?{hpt:h}:{});
        });
        ws['!rows']=rows;
      }

      var wb=LIB.utils.book_new();
      LIB.utils.book_append_sheet(wb, ws, '출고장별');
      LIB.writeFile(wb, '출고장별_'+(f||'')+((t&&t!==f)?'~'+t:'')+'.xlsx');
      ssToast('📥 출고장별 엑셀(한 장'+(styled?', 색구분':'')+') 저장 완료 · 출고장 '+made+'개'+(skipped?(' (물건없는 '+skipped+'개 제외)'):'')+' · 출고일자 '+dlab);
    });
  }

  // 출고현황표 → PDF 파일 저장 (jsPDF + html2canvas, 한글 안전)
  function ssPdf(){
    var jsPDF = window.jspdf && window.jspdf.jsPDF;
    if(!jsPDF || !window.html2canvas){ ssToast('⚠️ PDF 라이브러리 로딩 중입니다(인터넷 필요). 잠시 후 다시 시도하세요.'); return; }
    var tbl=document.getElementById('ssWideTbl'); if(!tbl){ ssToast('⚠️ 표가 없습니다.'); return; }
    var f=(document.getElementById('ssDateFrom')||{}).value||'', t=(document.getElementById('ssDateTo')||{}).value||'';
    var dlab=(f&&f===t)?f:(f+' ~ '+t);
    var clone=tbl.cloneNode(true);
    [].slice.call(clone.querySelectorAll('tr')).forEach(function(tr){ if(tr.style && tr.style.display==='none' && tr.parentNode) tr.parentNode.removeChild(tr); });
    [].slice.call(clone.querySelectorAll('.bx,.caret,.zcaret,.delx')).forEach(function(e){ if(e.parentNode) e.parentNode.removeChild(e); });
    [].slice.call(clone.querySelectorAll('[contenteditable]')).forEach(function(e){ e.removeAttribute('contenteditable'); });
    [].slice.call(clone.querySelectorAll('td,th')).forEach(function(c){ c.style.position='static'; });   // sticky 해제(캡처 정확)
    clone.style.width='auto';
    var wrap=document.createElement('div');
    wrap.style.cssText='position:fixed;left:-100000px;top:0;background:#fff;padding:14px;font-family:\"Malgun Gothic\",sans-serif;';
    wrap.innerHTML='<div style="font-size:18px;font-weight:700;margin-bottom:4px">출고현황표</div>'
      +'<div style="font-size:12px;color:#555;margin-bottom:8px">출고일자 : '+dlab+'</div>';
    wrap.appendChild(clone);
    document.body.appendChild(wrap);
    ssToast('📄 PDF 생성 중…');
    window.html2canvas(wrap, {scale:2, backgroundColor:'#ffffff'}).then(function(canvas){
      if(wrap.parentNode) wrap.parentNode.removeChild(wrap);
      var pdf=new jsPDF('l','mm','a4');
      var mg=8, pw=pdf.internal.pageSize.getWidth()-mg*2, ph=pdf.internal.pageSize.getHeight()-mg*2;
      var iw=pw, ih=canvas.height*iw/canvas.width;
      if(ih<=ph){
        pdf.addImage(canvas.toDataURL('image/png'),'PNG',mg,mg,iw,ih);
      } else {
        // 세로로 페이지 분할
        var sliceHpx=Math.floor(canvas.width*ph/pw), y=0, page=0;
        while(y<canvas.height){
          var hpx=Math.min(sliceHpx, canvas.height-y);
          var c2=document.createElement('canvas'); c2.width=canvas.width; c2.height=hpx;
          c2.getContext('2d').drawImage(canvas,0,y,canvas.width,hpx,0,0,canvas.width,hpx);
          if(page>0) pdf.addPage();
          pdf.addImage(c2.toDataURL('image/png'),'PNG',mg,mg,iw,hpx*iw/canvas.width);
          y+=hpx; page++;
        }
      }
      pdf.save('출고현황표_'+(f||'')+((t&&t!==f)?'~'+t:'')+'.pdf');
      ssToast('📄 PDF 저장 완료 (출고일자 '+dlab+')');
    }).catch(function(e){ if(wrap.parentNode) wrap.parentNode.removeChild(wrap); ssToast('⚠️ PDF 생성 오류: '+e.message); });
  }

  // ── 날짜 유틸 / 당일 기준
  function ssPad(n){ return (n<10?'0':'')+n; }
  function ssFmtDate(v){
    if(v instanceof Date && !isNaN(v)) return v.getFullYear()+'-'+ssPad(v.getMonth()+1)+'-'+ssPad(v.getDate());
    var s=''+(v==null?'':v); var m=s.match(/(\d{4})[-.\/](\d{1,2})[-.\/](\d{1,2})/);
    return m ? (m[1]+'-'+ssPad(+m[2])+'-'+ssPad(+m[3])) : '';
  }
  var SS_TODAY=(function(){ var d=new Date(); return d.getFullYear()+'-'+ssPad(d.getMonth()+1)+'-'+ssPad(d.getDate()); })();
  function ssAllDates(){
    var f={}; SHIP_DATA.forEach(function(r){ var d=r.date||SS_TODAY; f[d]=(f[d]||0)+1; });
    return Object.keys(f).sort().map(function(d){ return {d:d, n:f[d]}; });
  }
  // 날짜 입력 클릭 시 달력 팝업 즉시 열기 (지원 브라우저)
  function ssOpenCal(el){ try{ if(el && el.showPicker) el.showPicker(); }catch(e){} }
  // 적용 시 KPI 깜빡임(갱신 알림)
  function ssFlash(){ var s=document.querySelector('#panel-shipstatus .tb-stats'); if(s){ s.classList.remove('ss-flash'); void s.offsetWidth; s.classList.add('ss-flash'); } }
  function ssSetVal(id,v){ var e=document.getElementById(id); if(e) e.value=v; }
  function ssToday(){ ssSetVal('ssDateFrom',SS_TODAY); ssSetVal('ssDateTo',SS_TODAY); ssLoadShipoutFromDB(); }
  function ssThisMonth(){
    var d=new Date(), y=d.getFullYear(), m=d.getMonth(), last=new Date(y,m+1,0).getDate();
    ssSetVal('ssDateFrom', y+'-'+ssPad(m+1)+'-01');
    ssSetVal('ssDateTo',   y+'-'+ssPad(m+1)+'-'+ssPad(last));
    ssLoadShipoutFromDB();   // 당월=기간 합산 조회
  }

  // ── 출고현황표 DB 조회: 선택한 출고일자(단일)의 활성배치를 읽어와 표시. 없으면 빈 화면 ──
  //    DB행 → 화면 SHIP_DATA 매핑은 ssExtractRows(konet 포맷)와 동일:
  //      · 출고장(zone) = 물류센터명(DC_NM) + 입고장(INWH)  예) "평택물류센터1"
  //      · 사업장(biz)  = 사업장명 [사업장코드]
  // ── 대시보드1↔2 출고일자 조건 동기화 (localStorage 'logiShipDate' 공유 + storage 이벤트) ──
  var _ssDateSyncing=false;
  function ssSaveSharedDate(){
    try{ localStorage.setItem('logiShipDate', JSON.stringify({
      from:(document.getElementById('ssDateFrom')||{}).value||'',
      to:(document.getElementById('ssDateTo')||{}).value||'' })); }catch(e){}
  }
  function ssApplySharedDate(){   // 저장된 공유 날짜 적용(있으면 true)
    try{ var d=JSON.parse(localStorage.getItem('logiShipDate')||'null'); if(!d) return false;
      if(d.from!=null) ssSetVal('ssDateFrom', d.from); if(d.to!=null) ssSetVal('ssDateTo', d.to); return true;
    }catch(e){ return false; }
  }
  window.addEventListener('storage', function(e){   // 대시보드2에서 날짜 바꾸면 따라가기
    if(e.key!=='logiShipDate') return;
    try{ var d=JSON.parse(e.newValue||'null'); if(!d) return;
      var f=document.getElementById('ssDateFrom'), t=document.getElementById('ssDateTo'); if(!f||!t) return;
      if(f.value===(d.from||'') && t.value===(d.to||'')) return;
      _ssDateSyncing=true; f.value=d.from||''; t.value=d.to||''; ssLoadShipoutFromDB(); _ssDateSyncing=false;
    }catch(_){}
  });
  // ★속도 개선(2026-07-31): 분류표(selectBiziMst)와 출고 조회를 병렬로 — 종전엔 순차라 최초 진입이 합산 지연.
  //   대개 분류표(≈0.5s)가 출고(≈0.7s~)보다 먼저 끝나 렌더 시점엔 분류가 준비돼 있고,
  //   드물게 분류표가 늦으면 도착 시 ssRender() 한 번만 더(추가 조회 없음 — 분류 라벨 갱신).
  var _ssLoadSeq=0, _ssShipDone=false;
  /* ★옛 대시보드 조회 끄기 (2026-11-20 사용자 「옛 대시보드 조회 꺼줘」) — 이 패널(#panel-shipstatus)은 메뉴로 열 길이 없는 숨은 화면인데,
       로그인할 때(ssInit)·납기현황표에서 날짜를 바꾸거나 업로드를 열 때(demo1 → 부모 ssLoadShipoutFromDB)·공유 날짜가 바뀔 때(storage)·업로드 저장 뒤·
       알림 띠 자동 새로고침(ssLoadAsqBar)마다 납기현황표와 «같은» selectShipoutMst(+직전 배치)를 따로 돌려 서버 부담이 두 배였다(운영 실측 — 로그인 순간 같은 조회 3개).
     ⇒ 패널이 화면에 떠 있지 않으면 DB 를 안 부른다. 공유 날짜 저장(ssSaveSharedDate)은 종전대로 한다.
     ⚠알림 띠의 「대시보드1 요약」(d1)이 비게 된다 — 띠는 납기현황표 요약(d2)만으로 돈다(납기현황표 요약이 숨김일 때 대신 보여 주던 몫이 빠진다).
     되살리려면 SS_DB_OFF=false. */
  var SS_DB_OFF=true;
  function ssDbOff(){ return SS_DB_OFF && !document.querySelector('#panel-shipstatus.show'); }
  function ssLoadShipoutFromDB(){
    if(!_ssDateSyncing) ssSaveSharedDate();
    if(ssDbOff()){ ++_ssLoadSeq; if(typeof konetAsqSetDash1==='function') konetAsqSetDash1({hide:true}); return; }   /* 숨은 옛 대시보드 — 조회 안 함 (2026-11-20) */
    var seq=(++_ssLoadSeq); _ssShipDone=false;
    ssLoadBiziMst(function(){ if(seq===_ssLoadSeq && _ssShipDone) ssRender(); });
    _ssLoadShipoutInner();
  }
  function _ssLoadShipoutInner(){
    // 종착점 공용 렌더 — 분류표 병렬화의 재렌더 판정용 완료 표시를 함께 남긴다
    function _rend(){ _ssShipDone=true; ssRender(); }
    var f=(document.getElementById('ssDateFrom')||{}).value||'';
    var t=(document.getElementById('ssDateTo')||{}).value||'';
    // 단일일자=단일조회 / 기간(시작≠종료)=기간 전체 합산 조회 (둘 다 있어야 조회)
    if(!f || !t){ _rend(); if(typeof konetAsqSetDash1==='function') konetAsqSetDash1({hide:true}); return; }
    var _single=(f===t);
    fetch(KONET_CTX+'/shipout/selectShipoutMst.do', {
      method:'POST',
      headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'},
      credentials:'same-origin',
      body: _single ? ('shpoutDt='+encodeURIComponent(f))
                    : ('shpoutDtFrom='+encodeURIComponent(f)+'&shpoutDtTo='+encodeURIComponent(t))
    })
    .then(function(res){ return res.text().then(function(txt){ return {status:res.status, ok:res.ok, txt:txt}; }); })
    .then(function(r){
      // HTTP 오류(404=엔드포인트 미배포 / 500=서버오류 등) — 상태·본문을 그대로 노출
      if(!r.ok){
        window.ssSrcInfo='⚠️ DB 조회 HTTP '+r.status; SHIP_DATA=[]; _rend();
        if(window.ssToast) ssToast('⚠️ 출고 조회 실패 (HTTP '+r.status+')<br><span style="font-size:11px">'+(r.txt||'').replace(/[<>]/g,'').slice(0,300)+'</span>');
        return;
      }
      // 본문이 JSON 이 아니면(로그인 HTML 리다이렉트 등) 파싱 실패 — 본문 노출
      var j; try{ j=JSON.parse(r.txt); }catch(e){
        window.ssSrcInfo='⚠️ 응답형식 오류'; SHIP_DATA=[]; _rend();
        if(window.ssToast) ssToast('⚠️ 조회 응답이 JSON이 아닙니다<br><span style="font-size:11px">'+(r.txt||'').replace(/[<>]/g,'').slice(0,300)+'</span>');
        return;
      }
      var rows=(j&&j.data)||[];
      SHIP_DATA = rows.map(function(o){
        var dcNm=(''+(o.dcNm||'')).trim(), inwh=(''+(o.inwh||'')).trim();
        /* ★배송/직송 구분 (2026-08-30) — 직송 행(ZONE 또는 배송구분='직송')은 배송 입고장 줄에
           섞지 않고 '물류센터명 직송' 낱알로 따로 묶는다(센터 블록 맨 아래 줄). */
        var _rz=(''+(o.zone||'')).trim(), _dg=(''+(o.dlvGb||'')).trim();
        var _jik=(_rz==='직송'||_dg==='직송');
        var zone = dcNm ? (dcNm+inwh+(_jik?' 직송':'')) : _rz;   // ★직송도 입고장까지(2026-09-01 「배송조건과 똑같이」)
        var bizNm=(''+(o.bizNm||'')).trim(), bizCd=(''+(o.bizCd||'')).trim();
        var bizLbl = bizCd ? (bizNm ? (bizNm+' ['+bizCd+']') : ('['+bizCd+']')) : bizNm;
        var _dlv=(''+(o.dlvDt||'')).trim(); if(/^\d{8}$/.test(_dlv)) _dlv=_dlv.slice(0,4)+'-'+_dlv.slice(4,6)+'-'+_dlv.slice(6,8);
        var _sd=(''+(o.shpoutDt||'')).trim(); if(/^\d{8}$/.test(_sd)) _sd=_sd.slice(0,4)+'-'+_sd.slice(4,6)+'-'+_sd.slice(6,8);
        return { code:(''+(o.itemCd||'')).trim(), item:(''+(o.itemNm||'')).trim(),
                 biz:bizLbl, bizCode:bizCd, inb:inwh, zone:zone, dcCd:(''+(o.dcCd||'')).trim(),
                 qty:ssOutQty(o), dlvDt:_dlv, date:(_sd||f) };   // ★출고수량=라벨수량(2026-09-01) / 실제 출고일자(기간 합산 시 범위 필터·집계용) / dcCd=오산센터 그룹 판정용
      });
      window.ssSrcUp   = rows.length>0;
      var _lab=_single?f:(f+'~'+t+' 합산');
      window.ssSrcInfo = rows.length>0 ? ('🗄️ DB 조회 '+_lab+' · '+rows.length+'건') : ('🗄️ DB '+_lab+' — 데이터 없음');
      _rend();
      if(_single) ssLoadAsqBar(rows);   // 직전배치 대조 알림바는 단일일자만 · 방금 받은 현재 배치를 넘긴다(같은 조회를 또 부르지 않게 — 2026-11-20 속도)
      else if(typeof konetAsqSetDash1==='function') konetAsqSetDash1({hide:true});
    })
    .catch(function(e){ window.ssSrcInfo='⚠️ DB 통신오류'; SHIP_DATA=[]; _rend(); if(typeof konetAsqSetDash1==='function') konetAsqSetDash1({hide:true}); if(window.ssToast) ssToast('⚠️ 출고 조회 통신오류: '+e.message); });
  }

  // ── 하단 알림 바(대시보드1 자체) — 현재 SHIP_DATA vs 직전 배치 대조 요약 ──
  function _ssAsqEsc(s){ return (''+(s==null?'':s)).replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];}); }
  function _ssAsqNormCur(r){   // 현재 화면 데이터(SHIP_DATA) 정규화
    return { zone:(''+(r.zone||'')).trim(), biz:(''+(r.bizCode||'')).trim(),
             key:((''+(r.code||'')).trim()||('NM:'+(''+(r.item||'')).trim())), qty:+r.qty||0 };
  }
  function _ssAsqNormPrev(o){   // 직전 배치 DB행 정규화(현재와 동일 키 규칙: 사업장코드+품목)
    var dc=(''+(o.dcNm||'')).trim(), iw=(''+(o.inwh||'')).trim();
    var _rz=(''+(o.zone||'')).trim(), _jk=(_rz==='직송'||(''+(o.dlvGb||'')).trim()==='직송');
    var zn=dc?(dc+iw+(_jk?' 직송':'')):_rz;   // ★SHIP_DATA 매핑과 같은 직송 규칙 — 한쪽만 고치면 허위 차이 알림
    var c=(''+(o.itemCd||'')).trim();
    return { zone:zn, biz:(''+(o.bizCd||'')).trim(), key:(c||('NM:'+(''+(o.itemNm||'')).trim())), qty:ssOutQty(o) };   // ★출고수량=라벨수량 — SHIP_DATA 매핑과 같은 기준(한쪽만 고치면 허위 차이)
  }
  function _ssAsqGroup(list){   // zone → { (사업장|품목) : 수량합 }
    var z={};
    (list||[]).forEach(function(n){ if(n.qty<=0) return; var kk=n.biz+'|'+n.key; (z[n.zone]=z[n.zone]||{}); z[n.zone][kk]=(z[n.zone][kk]||0)+n.qty; });
    return z;
  }
  function ssBuildAsqSummary(curNorm, prevNorm){
    var cur=_ssAsqGroup(curNorm), prev=_ssAsqGroup(prevNorm);
    var zones=Object.keys(cur); Object.keys(prev).forEach(function(zn){ if(zones.indexOf(zn)<0) zones.push(zn); });
    zones.sort(function(a,b){ return (''+a).localeCompare(''+b,'ko'); });
    var items=[];
    zones.forEach(function(zn){
      var p=prev[zn];
      // ★ 직전 배치 없는 출고장(최초 업로드) = 신규/삭제 판정 보류 (대시보드1 line 1299와 동일).
      //   없으면 최초 배치 전량이 '신규'로 오탐됨 (예: 김해물류센터1 단일 배치 → 신규 37).
      if(!p) return;
      var c=cur[zn]||{}, nw=0,up=0,dn=0,dl=0;
      Object.keys(c).forEach(function(k){ if(!(k in p)) nw++; else if(c[k]!==p[k]){ (c[k]>p[k]?up++:dn++); } });
      Object.keys(p).forEach(function(k){ if(!(k in c)) dl++; });
      if(nw+up+dn+dl===0) return;
      var parts=[];
      if(nw) parts.push('<span class="tk-new">신규 '+nw+'</span>');
      if(up) parts.push('<span class="tk-up">▲증가 '+up+'</span>');
      if(dn) parts.push('<span class="tk-dn">▼감소 '+dn+'</span>');
      if(dl) parts.push('<span class="tk-del">삭제 '+dl+'</span>');
      items.push('<span class="tk-item" data-zone="'+_ssAsqEsc(zn)+'"><span class="z">'+_ssAsqEsc(zn)+'</span> '+parts.join(' · ')+'</span>');
    });
    if(!items.length) items.push('<span class="tk-item">✓ 직전 업로드 대비 변경 없음</span>');
    return { hide:false, html:'<span class="tk-spacer"></span>'+items.join('<span class="tk-sep">|</span>') };
  }
  // 현재+직전 배치를 모두 새로 조회해 요약 생성 → 셸 바로 전달 (그리드 SHIP_DATA는 건드리지 않음 → 리프레시에도 안전)
  /* rows = 방금 받은 현재 배치(DB 원본행). 넘기면 직전 배치만 새로 부른다 (2026-11-20 속도 — 표를 그린 바로 뒤에 같은 selectShipoutMst 를 또 불러 운영에서 2.2초를 더 썼다).
       자동 새로고침(konetAsqDoRefresh)처럼 인수 없이 부르면 종전대로 둘 다 새로 받는다 */
  function ssLoadAsqBar(rows){
    if(typeof konetAsqSetDash1!=='function') return;   // 셸 바 없으면(단독 접근) 스킵
    if(ssDbOff()){ konetAsqSetDash1({hide:true}); return; }   /* 숨은 옛 대시보드 — 자동 새로고침에서도 조회 안 함 (2026-11-20) */
    var f=(document.getElementById('ssDateFrom')||{}).value||'';
    var t=(document.getElementById('ssDateTo')||{}).value||'';
    if(!(f && f===t)){ konetAsqSetDash1({hide:true}); return; }   // 기간모드 제외
    var CTX=KONET_CTX+'';
    var opt={ method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin', body:'shpoutDt='+encodeURIComponent(f) };
    Promise.all([
      Array.isArray(rows) ? Promise.resolve(rows) : fetch(CTX+'/shipout/selectShipoutMst.do', opt).then(function(r){ return r.ok?r.text():''; }),
      fetch(CTX+'/shipout/selectShipoutPrev.do', opt).then(function(r){ return r.ok?r.text():''; })
    ]).then(function(txts){
      function pj(x){ if(Array.isArray(x)) return x; try{ var j=JSON.parse(x); return (j&&j.data)||[]; }catch(e){ return []; } }
      // 현재·직전 모두 DB 원본행 → 동일 정규화(_ssAsqNormPrev) 적용
      konetAsqSetDash1(ssBuildAsqSummary(pj(txts[0]).map(_ssAsqNormPrev), pj(txts[1]).map(_ssAsqNormPrev)));
    }).catch(function(){ konetAsqSetDash1({hide:true}); });
  }

  // 초기 렌더 (AJAX 주입/직접 접근 모두 대응) — 내장 데이터는 금일자로 간주
  function ssInit(){
    if(!document.getElementById('ssWideTbl')) return;
    if(!window.ssSrcInfo){ window.ssSrcInfo='내장 샘플 데이터 (당일 기준)'; window.ssSrcUp=false; }
    SHIP_DATA.forEach(function(r){ if(!r.date) r.date=SS_TODAY; });
    var f=document.getElementById('ssDateFrom'), t=document.getElementById('ssDateTo');
    /* ★진입(로그인) 날짜 = 내일 — 납기현황표(logistics_demo1 D2_TOMORROW)와 같은 규칙 (2026-10-13)
         「최초 로그인 때 납기현황표가 오늘로 뜨고, 다시 로그인하면 내일로 뜬다」의 원인 :
         셸 끝의 인라인 스크립트가 납기현황표 iframe 을 <파싱 중> 먼저 띄우는데 이 함수는 DOMContentLoaded 에 돈다.
         캐시가 빈 첫 로그인은 DOMContentLoaded 가 늦어 납기현황표가 먼저 「내일」로 뜬 뒤, 여기서 「오늘」을 공유 날짜(logiShipDate)에
         써서 storage 이벤트로 납기현황표를 오늘로 끌어내렸다. 다시 로그인하면 캐시 덕에 순서가 바뀌어 멀쩡했다.
         ⇒ ①같은 「내일」로 시작 ②진입 기본값은 공유하지 않는다(_ssDateSyncing) — 사람이 고른 날짜만 다른 화면으로 번진다.
         이 패널(데시보드1)은 메뉴로 안 열리는 숨은 화면이라 진입 날짜를 바꿔도 보이는 것은 없다(알림 바 기준일만 — 종전에도 곧 내일로 따라갔다). */
    var _ssD=new Date(); _ssD.setDate(_ssD.getDate()+1);
    var _ssTomorrow=_ssD.getFullYear()+'-'+ssPad(_ssD.getMonth()+1)+'-'+ssPad(_ssD.getDate());
    if(f) f.value=_ssTomorrow;
    if(t) t.value=_ssTomorrow;
    _ssDateSyncing=true;
    try{ ssLoadShipoutFromDB(); } finally { _ssDateSyncing=false; }   // 진입 시 = 내일 → DB에서 조회(공유 날짜는 안 건드린다)
    // 기본 화면 = 대시보드2 → iframe 자동 로드(한 번만). 직접/AJAX 로드 모두 커버
    var _if2=document.getElementById('if-shipstatus2');
    if(_if2){ var _c2=_if2.getAttribute('src')||''; if(!_c2 || _c2==='about:blank'){ _if2.src=KONET_CTX+'/admin/logistics_demo1.do'; } _if2.setAttribute('data-loaded','1'); }
  }
  /* ══════════════════════════════════════════════════════════════════════════
     매출(판매) 확정내역 업로드 — 출고장 제공 엑셀 → TBL_SALES_MST
      ★엑셀은 '출고장 기준'으로 쓰여 있어 우리 기준으로 뒤집어 담는다
          엑셀 '입고량'=우리 출고량 / '단가'=우리 판매단가 / '매입금액'=우리 매출액 / '입고일자'=우리 출고일자
      · 출고장(평택 등)은 엑셀 안에 없고 파일명에만 있다 → 파일명에서 뽑아 화면에서 확인·수정
      · 납품일자는 엑셀 안에 있으므로 엑셀 값을 쓴다(파일명 날짜는 참고용)
      · 파일 1개 = 1배치(납품일자+출고장). 재업로드 시 서버가 기존 배치 이력마감 후 신규 적재
     ══════════════════════════════════════════════════════════════════════════ */
  var _slsFiles=[];   // [{name, dcNm, rows:[...], err}]
  var _slsDone={};    // 이미 반영된 파일명 → {uploadDttm, dcNm}

  /* ══════════════════════════════════════════════════════════════════════════
     출고장(물류센터) 코드 ↔ 지역명 — 이 화면들의 단일 원천 (2026-07-22 통합)
       근거 = TBL_SHIPOUT_MST 실데이터의 DC_CD ↔ DC_NM
       거래처(TBL_VENDOR_MST) 대응 = E100:00273 E200:00275 E300:00274 E400:00276
                                     E500:00272 E600:00277 E700:00278

     ★센터가 추가·변경되면 아래 KONET_DC 한 곳만 고치면 된다.
       (종전에는 이름→코드 / 코드→이름 두 표와 정규화 로직이 따로 있어,
        한쪽만 고치면 조용히 어긋났다)
     ※ 대시보드·매출마감의 '오산센터 묶음'(CLOSE_DCGROUP / SS_DCGROUP)은
       성격이 다른 표(물류 동선용 그룹)이므로 여기와 합치지 않는다.
     ══════════════════════════════════════════════════════════════════════════ */
  var KONET_DC = window.konetDc.NAME;       // ★단일 원천 asset/js/dc-map.js(TBL_DC_MST) — 2026-09-16 통합(종전 이 자리의 표)
  var KONET_DC_R = window.konetDc.NAME_R;   // 지역명→코드

  // 표기 통일 : '평택물류센터'·'평택 1'·'평택출고장' → '평택'
  //   두 표가 서로 다르게 적는다 — 정산서는 파일명 유래 '평택', 발주현황표는 '평택물류센터'
  function konetDcShort(s){
    var v=(''+(s==null?'':s)).replace(/\s+/g,'');
    return v.replace(/\d+$/,'').replace(/(물류)?센터$/,'').replace(/출고장$/,'').replace(/\d+$/,'');
  }
  // 이름 → 코드. ①정규화 후 정확 매칭 우선 → ②실패 시 LIKE(지역명 포함) 매칭
  //   파일명이 규칙에서 벗어나(예: 날짜 누락 '2026.07._광주.xlsx') 출고장 칸에 통째로 들어와도
  //   그 안에 지역명(광주 등)이 있으면 해당 센터코드로 잡는다.
  function konetDcCd(nm){
    var hit=KONET_DC_R[konetDcShort(nm)];
    if(hit) return hit;                                              // ① 정확 매칭
    var v=(''+(nm==null?'':nm)).replace(/\s+/g,'');
    for(var region in KONET_DC_R){ if(region && v.indexOf(region)>=0) return KONET_DC_R[region]; }  // ② LIKE
    return '';
  }
  function konetDcNmOf(r){                                                     // 행 → 지역명 (DC_CD 우선)
    var cd=(''+((r&&r.dcCd)||'')).trim().toUpperCase();
    return KONET_DC[cd] || konetDcShort(r&&r.dcNm);
  }

  // 아래 3개는 기존 호출부 유지를 위한 얇은 별칭 — 실제 규칙은 위 4개 함수에만 있다
  function slsDcCd(nm){ return konetDcCd(nm); }     // 정산 엑셀 저장 시 DC_CD 채우기
  function _ohDc(s){ return konetDcShort(s); }      // 이름만 정규화
  function _ohDcOf(r){ return konetDcNmOf(r); }     // 대사 출고장키
  // 지역명 → 대시보드 물류센터 묶음 라벨 (매출마감 CLOSE_DCGROUP 재사용). 매출내역 4탭 공통(2026-07-22)
  function _ohDcGrp(dc){ return CLOSE_DCGROUP[KONET_DC_R[dc]||''] || dc; }

  /* 출고장 다중선택 드롭다운 — 데시보드1(D2_DCSEL/.dc-pop)과 같은 방식(2026-07-22).
     자유 입력이면 '평택물류센터'처럼 잘못 적어 0건이 나와도 이유를 모른다.
     1단 = 대표출고장(묶음) / 2단 = 개별 출고장. 둘 다 체크 가능하고, 아무것도 안 고르면 전체.
     ★목록은 KONET_DC 가 아니라 '조회된 자료에 실제로 있는 출고장'으로 만든다 —
       없는 곳을 고르면 0건이 나와 혼란스럽기 때문(대시보드도 dcAll 로 같은 방식). */
  var _ohDcSel={};   // { '오산센터':1, '평택':1 } — 비어 있으면 전체
  function ohDcOpen(ev){ if(ev) ev.stopPropagation(); var p=document.getElementById('ohDcPop'); if(p) p.classList.toggle('open'); }
  function ohDcToggle(k){ if(_ohDcSel[k]) delete _ohDcSel[k]; else _ohDcSel[k]=1; ohDcApply(); }
  function ohDcAll(){ _ohDcSel={}; ohDcApply(); }
  /* 선택을 화면에 반영 — 서버 재조회 없이 즉시. 원본(_ohSalesAll/_ohShipAll)은 그대로 두고
     걸러낸 결과만 _ohSales/_ohShip 에 담는다(집계 함수들이 이 둘을 본다). */
  function ohDcApply(){
    _ohSales=(_ohSalesAll||[]).filter(function(r){ return _ohDcHit(_ohDcOf(r)); });
    _ohShip =(_ohShipAll ||[]).filter(function(r){ return _ohDcHit(_ohDcOf(r)); });
    ohDcSync(); ohRender();
  }
  document.addEventListener('click', function(e){
    var w=document.getElementById('ohDcWrap'), p=document.getElementById('ohDcPop');
    if(p && p.classList.contains('open') && w && !w.contains(e.target)) p.classList.remove('open');
  });
  // 조회 자료에서 (묶음 → 개별) 목록을 뽑아 드롭다운·라벨을 다시 그린다
  function ohDcSync(){
    var pop=document.getElementById('ohDcPop'), lbl=document.getElementById('ohDcLbl');
    if(!pop) return;
    var grp={}, ord=[];
    // ★목록은 '선택 전 원본'으로 만든다 — 걸러진 결과로 만들면 한 곳을 고른 순간 나머지가 사라져 되돌릴 수 없다
    (_ohSalesAll||[]).concat(_ohShipAll||[]).forEach(function(r){
      var dc=_ohDcOf(r); if(!dc) return;
      var g=_ohDcGrp(dc);
      if(!grp[g]){ grp[g]={}; ord.push(g); }
      grp[g][dc]=1;
    });
    ord.sort(function(a,b){ return a.localeCompare(b,'ko'); });
    // 사라진 선택은 정리 (기간을 바꿔 그 출고장이 없어졌을 때)
    var live={}; ord.forEach(function(g){ live[g]=1; Object.keys(grp[g]).forEach(function(k){ live[k]=1; }); });
    Object.keys(_ohDcSel).forEach(function(k){ if(!live[k]) delete _ohDcSel[k]; });
    var n=Object.keys(_ohDcSel).length;
    if(lbl) lbl.textContent = n===0 ? '전체' : (n===1 ? Object.keys(_ohDcSel)[0] : n+'곳 선택');
    var h='<label class="all'+(n===0?' on':'')+'"><input type="checkbox"'+(n===0?' checked':'')
        + ' onchange="ohDcAll()"><span>전체 ('+ord.length+'개 물류센터)</span></label>';
    ord.forEach(function(g){
      var kids=Object.keys(grp[g]).sort(function(a,b){ return a.localeCompare(b,'ko'); });
      var on=!!_ohDcSel[g];
      h+='<label class="'+(on?'on':'')+'"><input type="checkbox"'+(on?' checked':'')
       + ' data-k="'+_cesc(g)+'" onchange="ohDcToggle(this.getAttribute(\'data-k\'))">'
       + '<span>🗂️ '+_cesc(g)+(kids.length>1?' <span style="color:#9aa7b3">('+kids.length+'곳)</span>':'')+'</span></label>';
      if(kids.length<2) return;                       // 혼자면 하위를 또 보여줄 필요 없다
      kids.forEach(function(k){
        var kon=!!_ohDcSel[k];
        h+='<label class="kid'+(kon?' on':'')+'"><input type="checkbox"'+(kon?' checked':'')
         + ' data-k="'+_cesc(k)+'" onchange="ohDcToggle(this.getAttribute(\'data-k\'))"><span>'+_cesc(k)+'</span></label>';
      });
    });
    pop.innerHTML=h;
  }
  /* ══ 출고장 표시이름 + 정정 (2026-07-27) ═══════════════════════════════════════════
       표시이름 : 7곳으로 인식되는 이름은 통일키(용인·평택…), 인식 안 되는 이름은 <원표기 그대로>.
         konetDcShort 가 끝 숫자를 떼기 때문에('평택물류센터1'→'평택') 잘못 저장된 이름은
         DB 값이 '15.24.51' 인데도 화면엔 '15.24.' 로 잘려 보였다(사용자 지적). 정정하려면 원표기가 보여야 한다.
       정정 : 저장된 DC_NM 을 7곳 중 하나로 바꾼다 → /sales/renameSalesDc.do
         ★UPDATE 대상은 정규화된 라벨이 아니라 <원표기(raw)> 다 — 라벨로 찾으면 한 건도 못 고친다.
         원표기가 여러 개 섞인 줄은 무엇을 고칠지 모호해 버튼을 내지 않는다(각 원표기가 각자 줄로 나올 때만).
         이미 7곳으로 인식되는 줄에도 내지 않는다(오조작 방지).                                */
  function _ohDcLabel(g){
    if(KONET_DC_R[g.dc]) return g.dc;                     // 용인·왜관·김해·광주·평택·제주·오산
    var raws=Object.keys(g.raw||{});
    return raws.length ? raws.join(' / ') : g.label;
  }
  function ohDcFixBtn(g){
    if(KONET_DC_R[g.dc]) return '';                       // 정상 인식되는 출고장은 버튼 없음
    /* ★직접판매(전표)는 정정 대상이 아니다 (2026-08-03 지적) — 판매등록 전표에는 출고장이 아예 없고
         '직접판매(전표)' 는 화면에서 붙인 고정 라벨이다. 7곳으로 인식되지 않으니 위 가드를 통과해
         '잘못 저장된 이름'처럼 버튼이 났지만, 고칠 DC_NM 이 TBL_SALES_MST 에 없어 눌러도 0행이다
         (renameSalesDc 는 정산서 전용). 라벨까지 함께 보는 이유 = 전표만 있는 묶음이면 g.trx 로 잡히지만
         라벨이 원표기로 들어오는 경로가 생겨도 안전하게. */
    if(g.trx || /직접판매/.test(''+(g.dc||''))) return '';
    var raws=Object.keys(g.raw||{});
    if(raws.length!==1) return '';                        // 원표기가 여러 개면 대상이 모호
    return ' <span onclick="event.stopPropagation();ohDcFix(\''+encodeURIComponent(raws[0])+'\')"'
      +' title="저장된 출고장 이름이 잘못됐습니다 — 눌러서 바로잡기"'
      +' style="cursor:pointer;color:#c0392b;font-weight:700;font-size:11.5px;border:1px solid #f0c9c2;border-radius:4px;padding:1px 6px;background:#fff;margin-left:6px">✏️ 출고장 고치기</span>';
  }
  function ohDcFix(rawEnc){
    var raw=decodeURIComponent(rawEnc);
    var f=(document.getElementById('slsFrom')||{}).value||'', t=(document.getElementById('slsTo')||{}).value||'';
    var names=[]; for(var cd in KONET_DC){ if(KONET_DC.hasOwnProperty(cd)) names.push(KONET_DC[cd]); }
    var sel='<select id="ohDcFixSel" style="height:34px;font-size:15px;font-weight:700;color:#137a6c;border:1px solid #cdd7dd;border-radius:6px;padding:0 10px">'
      +'<option value="">선택하세요</option>'
      +names.map(function(n){ return '<option value="'+_cesc(n)+'">'+_cesc(n)+'</option>'; }).join('')+'</select>';
    ssConfirm('저장된 <b>출고장 이름</b>을 바로잡습니다.<br><br>'
      +'현재 <b style="color:#c0392b;word-break:break-all">'+_cesc(raw)+'</b> &nbsp;→&nbsp; 바꿀 출고장 '+sel
      +'<div style="margin-top:12px;font-size:12px;color:#6b7a89;line-height:1.7">'
      +'대상 = 조회 기간 <b>'+_cesc(f||'전체')+' ~ '+_cesc(t||'전체')+'</b> 의 이 출고장 자료 전부(활성분 + 이력분)<br>'
      +'행수·수량·금액은 그대로이고 <b>출고장 이름·센터코드만</b> 바뀝니다.<br>'
      +'<span style="color:#a85700">같은 납품일자에 그 출고장 자료가 이미 있으면 정정하지 않습니다</span>(매출이 두 번 잡히므로).</div>',
      function(){
        var v=((document.getElementById('ohDcFixSel')||{}).value||'').trim();
        if(!v){ ssToast('⚠️ 바꿀 출고장을 고르세요.'); return; }
        fetch(KONET_CTX+'/sales/renameSalesDc.do', {
          method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded; charset=UTF-8'}, credentials:'same-origin',
          body:'dcNm='+encodeURIComponent(raw)+'&newDcNm='+encodeURIComponent(v)+'&newDcCd='+encodeURIComponent(konetDcCd(v)||'')
              +'&dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t)
        })
        .then(function(r){ return r.json(); })
        .then(function(j){
          if(j && j.ok){ ssToast('✏️ 출고장 정정 — <b>'+_cesc(raw)+'</b> → <b>'+_cesc(v)+'</b> ('+(+j.rows||0).toLocaleString()+'행)'); ohQuery(); return; }
          if(j && j.conflict){ ssToast('⚠️ 정정하지 않았습니다 — 같은 납품일자에 <b>'+_cesc(v)+'</b> 자료가 이미 있습니다.<br><span style="font-size:11px">이 경우는 이름 정정이 아니라 잘못 올린 자료를 지워야 합니다.</span>'); return; }
          ssToast('⚠️ 정정 실패: '+_cesc((j&&j.msg)||'알 수 없는 오류'));
        })
        .catch(function(){ ssToast('⚠️ 정정 통신오류 — 잠시 후 다시 시도하세요.'); });
      }, {title:'✏️ 출고장 정정', yes:'정정'});
  }

  // 이 행이 현재 선택에 걸리는가 — 묶음명·개별명 어느 쪽으로 체크했든 통한다
  function _ohDcHit(dc){
    if(!Object.keys(_ohDcSel).length) return true;    // 선택 없음 = 전체
    return !!(_ohDcSel[dc] || _ohDcSel[_ohDcGrp(dc)]);
  }

  // '2026.07.11_평택.xlsx' / '2026.07.11 오산.xlsx' → 출고장명
  function slsParseName(fname){
    var base=(''+fname).replace(/\.[^.]+$/,'');
    /* 같은 이름 파일을 다시 받을 때 브라우저·탐색기가 붙이는 꼬리를 뗀다 (2026-11-17 「출고장도 평택으로」 —
       「2026.11.05_평택 (1).xlsx」 가 출고장 「평택 (1)」 로 저장돼 정산실적에 따로 보였다) */
    base=base.replace(/\s*(\(\d+\)|-\s*(복사본|Copy)(\s*\(\d+\))?)\s*$/i,'');
    var m=base.match(/(\d{4})[.\-\/](\d{1,2})[.\-\/](\d{1,2})[\s_\-]*(.*)$/);
    if(m) return { dt:m[1]+'-'+ssPad(+m[2])+'-'+ssPad(+m[3]), dc:(m[4]||'').trim() };
    // 날짜가 불완전한 파일명(일 누락 등)도 앞 날짜류 접두어를 걷어내고 지역명만 취한다.
    //   예: '2026.07._광주' → 날짜 인식 실패 → dc='광주' (통째로 남지 않게)
    var d=base.replace(/^\s*\d{4}[.\-\/]\d{1,2}(?:[.\-\/]\d{0,2})?[\s._\-]*/,'').trim();
    return { dt:'', dc:(d||base.trim()) };
  }
  function slsStr(v){ return (''+(v==null?'':v)).trim(); }
  function slsNum(v){
    if(v==null||v==='') return null;
    var s=(''+v).replace(/,/g,'').trim(); if(s==='') return null;
    var n=Number(s); return isNaN(n)?null:n;
  }
  // 엑셀 시트(2차원) → 우리 관점 행 목록
  function slsBuildRows(aoa){
    function eq(arr,name){ for(var k=0;k<arr.length;k++){ if(slsStr(arr[k])===name) return k; } return -1; }
    var h=-1, hr=[];
    for(var i=0;i<Math.min(aoa.length,10);i++){
      var rr=(aoa[i]||[]).map(slsStr);
      if(eq(rr,'발주번호')>=0 && eq(rr,'품목코드')>=0){ h=i; hr=rr; break; }
    }
    if(h<0) return { rows:[], err:'헤더(발주번호·품목코드)를 찾지 못했습니다.' };
    var C={ rowNo:eq(hr,'No'), ordNo:eq(hr,'발주번호'), ordItemNo:eq(hr,'발주항번'),
            itemCd:eq(hr,'품목코드'), itemNm:eq(hr,'품목명'), spec:eq(hr,'규격'), unit:eq(hr,'단위'),
            ordQty:eq(hr,'발주량'), settleQty:eq(hr,'정산수량'), settleAmt:eq(hr,'정산금액'),
            dlvDt:eq(hr,'납품일자'), outDt:eq(hr,'입고일자'), outQty:eq(hr,'입고량'),
            salePrice:eq(hr,'단가'), saleAmt:eq(hr,'매입금액'), dlvType:eq(hr,'납품유형'),
            taxGb:eq(hr,'면과세 구분') };
    if(C.taxGb<0) C.taxGb=eq(hr,'면과세구분');
    /* ★헤더 이름 변형 대응 (2026-08-02) — eq() 는 완전일치라 '정산 수량'처럼 띄어쓰기 하나만 달라도 못 읽고,
         그러면 정산수량·정산금액이 통째로 0 으로 저장된다(화면에서는 '정산이 안 온 것'처럼 보인다).
         면과세구분이 이미 같은 이유로 대체 이름을 두고 있어 같은 방식으로 넓힌다.
       ★찾은 이름이 있을 때만 덮으므로, 원래 이름이 있는 파일에는 아무 영향이 없다. */
    if(C.settleQty<0) C.settleQty=eq(hr,'정산 수량');
    if(C.settleQty<0) C.settleQty=eq(hr,'확정수량');
    if(C.settleAmt<0) C.settleAmt=eq(hr,'정산 금액');
    if(C.settleAmt<0) C.settleAmt=eq(hr,'확정금액');
    if(C.outQty<0)    C.outQty   =eq(hr,'입고 수량');
    if(C.outQty<0)    C.outQty   =eq(hr,'입고수량');
    /* ★못 찾은 칸을 조용히 넘기지 않는다 (2026-08-02).
         종전에는 머리글 이름이 조금만 달라도 그 칸이 통째로 0 으로 저장되고 아무 말이 없어서,
         화면에서 "정산금액이 왜 0이냐"를 한참 뒤에야 알게 됐다.
         여기서 '엑셀에 실제로 있던 머리글'을 같이 넘겨 업로드 화면에 그대로 보여 준다. */
    var _miss=[];
    if(C.settleQty<0) _miss.push('정산수량');
    if(C.settleAmt<0) _miss.push('정산금액');
    if(C.outQty<0)    _miss.push('입고량');
    if(C.salePrice<0) _miss.push('단가');
    if(C.saleAmt<0)   _miss.push('매입금액');
    var g=function(row,i){ return i>=0 ? row[i] : ''; };
    var out=[], lastOrd='';
    /* ★오류 행은 아예 담지 않는다(2026-07-26 사용자 확정) — 담아서 경고만 하던 것을 '저장 안 함'으로 바꿨다.
         사유는 화면에 길게 늘어놓지 않고 확인창에 '오류 N행 제외 (사유 개수)' 한 줄로만 알린다.
         · 담기지 않으므로 파일 목록의 행수·출고량·매출액 = 실제로 저장될 값이 된다(어긋날 여지 없음). */
    var nBad=0, badWhy={};
    var _mark=function(w){ nBad++; badWhy[w]=(badWhy[w]||0)+1; };
    for(var r=h+1;r<aoa.length;r++){
      var row=aoa[r]||[];
      var cd=slsStr(g(row,C.itemCd));
      if(!cd) continue;                       // 품목코드 없는 행 = 합계행/빈행 → 제외(오류 아님)
      var ono=slsStr(g(row,C.ordNo));
      if(ono) lastOrd=ono; else ono=lastOrd;  // 발주번호 병합셀(B3:B63) → 위 값 승계
      var _dlv=ssFmtDate(g(row,C.dlvDt));
      var _rq=slsStr(g(row,C.outQty)), _ra=slsStr(g(row,C.saleAmt));
      var _q=slsNum(g(row,C.outQty)), _p=slsNum(g(row,C.salePrice)), _a=slsNum(g(row,C.saleAmt));
      if(!_dlv){                    _mark('납품일자'); continue; }   // 배치키(납품일자+출고장)가 안 섬
      if(!ono){                     _mark('발주번호'); continue; }   // 위에도 값이 없어 승계 실패
      if(_rq==='' || _q===null){    _mark('입고량');   continue; }
      if(_ra==='' || _a===null){    _mark('매입금액'); continue; }
      if(_p!==null && Math.abs(_a - _q*_p) > 1){ _mark('매입금액≠입고량×단가'); continue; }   // 원본 검산
      out.push({
        rowNo:slsNum(g(row,C.rowNo)), ordNo:ono, ordItemNo:slsStr(g(row,C.ordItemNo)),
        itemCd:cd, itemNm:slsStr(g(row,C.itemNm)), spec:slsStr(g(row,C.spec)), unit:slsStr(g(row,C.unit)),
        ordQty:slsNum(g(row,C.ordQty)), settleQty:slsNum(g(row,C.settleQty)), settleAmt:slsNum(g(row,C.settleAmt)),
        dlvDt:ssFmtDate(g(row,C.dlvDt)), outDt:ssFmtDate(g(row,C.outDt)),
        outQty:slsNum(g(row,C.outQty)), salePrice:slsNum(g(row,C.salePrice)), saleAmt:slsNum(g(row,C.saleAmt)),
        dlvType:slsStr(g(row,C.dlvType)), taxGb:slsStr(g(row,C.taxGb))
      });
    }
    // 한 행도 못 담았으면 이유를 err 로 — 목록 상태칸에 그대로 뜬다(문구는 종전처럼 한 줄)
    var e0 = out.length ? ''
           : (nBad ? ('모든 행에 오류가 있어 저장할 수 없습니다 ('+nBad.toLocaleString()+'행)')
                   : '품목코드가 있는 데이터행이 없습니다.');
    return { rows:out, err:e0, nBad:nBad, badWhy:badWhy,
             miss:_miss, hdr:hr.filter(function(x){ return x; }) };
  }
  // 오류 행 사유 요약 한 줄 — "매입금액 12 · 납품일자 3" (확인창·상태칸용, 목록으로 늘어놓지 않는다)
  function slsBadWhy(f){
    var w=(f&&f.badWhy)||{}, a=[];
    for(var k in w){ if(w.hasOwnProperty(k)) a.push({k:k, n:w[k]}); }
    a.sort(function(x,y){ return y.n-x.n; });
    return a.map(function(x){ return x.k+' '+x.n.toLocaleString(); }).join(' · ');
  }
  /* ★이 파일이 저장에서 빠지는 이유 — 없으면 ''. 목록 상태칸(slsRender)과 저장(slsSave)이 같은 판정을 쓰도록 한 곳에 둔다.
       여기 걸린 파일만 제외되고 나머지는 저장된다(2026-07-26 'A안' — 종전에는 하나만 걸려도 전체가 막혔다). */
  function slsSkipWhy(f){
    if(!f) return '';
    if(!f.rows.length)        return f.err || '저장할 행 없음';   // 오류 행은 이미 rows 에서 빠져 있다
    var _dc=(f.dcNm||'').trim();
    if(!_dc)                  return '출고장이 비어 있음';
    /* ★출고장을 물류센터로 알아보지 못한 파일도 저장하지 않는다 (2026-07-27 사용자 지시).
         종전에는 '미확인'이어도 DC_CD 를 빈값으로 두고 저장했다 → 그 자료는 출고장으로 묶이지 않아
         대사·출고장별 집계에서 통째로 빠지고, 파일명에서 잘못 딴 값(예: '09.49.30')이 그대로 남았다.
         형식오류와 같은 급으로 막고, 출고장 칸을 고치면 곧바로 저장 가능해진다(입력값으로 재판정). */
    if(!slsDcCd(_dc))         return '출고장 미확인 — 용인·왜관·김해·광주·평택·제주·오산 중 선택';
    return '';
  }
  // 이미 반영된 파일명 목록 (재업로드=기존배치 대체 임을 화면에 알림)
  function slsLoadDone(){
    fetch(KONET_CTX+'/sales/selectSalesSrcFiles.do', { method:'POST', credentials:'same-origin' })
      .then(function(r){ return r.json(); })
      .then(function(j){ _slsDone={}; ((j&&j.data)||[]).forEach(function(o){ _slsDone[o.srcFile]={uploadDttm:o.uploadDttm, dcNm:o.dcNm}; }); slsRender(); })
      .catch(function(){});
  }
  /* 정산 엑셀 고르기 진입점 (2026-08-01) — 버튼을 판매등록 화면(salesReg.jsp, iframe)으로 옮기면서 만든 것.
     iframe 쪽에서 parent.konetSlsExcelPick() 로 부른다. 파일 input·확인 저장 팝업은 여기(부모)에 그대로 두었다 —
     팝업은 화면 전체를 덮는 오버레이라 어느 화면을 보고 있든 그 위에 뜬다. */
  function konetSlsExcelPick(){
    var f=document.getElementById('slsFile');
    if(!f){ if(typeof ssToast==='function') ssToast('⚠️ 정산 엑셀 입력을 찾지 못했습니다.'); return false; }
    f.click(); return true;
  }
  window.konetSlsExcelPick = konetSlsExcelPick;   // iframe(판매등록)에서 부르므로 window 에 명시 등록
  function slsUpload(input){
    var fs=input.files; if(!fs||!fs.length) return;
    if(typeof XLSX==='undefined'){ ssToast('⚠️ 엑셀 파서를 불러오지 못했습니다(인터넷 필요).'); input.value=''; return; }
    var list=Array.prototype.slice.call(fs), done=0;
    var fin=function(){ if(++done===list.length){ slsRender(); slsSyncDates(); slsLoadDone(); slsUpOpen(); } };   // 고르면 확인·저장 팝업을 연다
    list.forEach(function(f){
      var rd=new FileReader();
      rd.onload=function(e){
        ssReadXlsx(e.target.result, function(wb){
          try{
            var ws=wb.Sheets[wb.SheetNames[0]];
            var aoa=ws?XLSX.utils.sheet_to_json(ws,{header:1,defval:''}):[];
            var b=slsBuildRows(aoa);
            _slsFiles=_slsFiles.filter(function(x){ return x.name!==f.name; });   // 같은 파일 다시 고르면 교체
            _slsFiles.push({ name:f.name, dcNm:slsParseName(f.name).dc, rows:b.rows, err:b.err, nBad:b.nBad, badWhy:b.badWhy,
                             miss:b.miss, hdr:b.hdr });
          }catch(err){ _slsFiles.push({ name:f.name, dcNm:'', rows:[], err:err.message }); }
          fin();
        }, function(err){ _slsFiles.push({ name:f.name, dcNm:'', rows:[], err:err.message }); fin(); });
      };
      rd.readAsArrayBuffer(f);
    });
    input.value='';
  }
  function slsSetDc(i, v){ if(_slsFiles[i]) _slsFiles[i].dcNm=(''+v).trim(); }
  function slsDrop(i){ _slsFiles.splice(i,1); slsRender(); }
  function slsClear(){ _slsFiles=[]; slsRender(); slsUpClose(); }
  function slsDates(f){   // 파일 안 납품일자 distinct
    var s={}, o=[]; f.rows.forEach(function(r){ if(r.dlvDt && !s[r.dlvDt]){ s[r.dlvDt]=1; o.push(r.dlvDt); } }); return o.sort();
  }
  /* 파일 목록·미리보기·저장은 전부 팝업(ss-modal)으로 — 본 화면에는 안 깔린다(2026-07-22 요청).
     미리보기는 <details> 로 접어두어 필요할 때만 펼친다. */
  function _slsUpEnsure(){
    var ov=document.getElementById('slsUpOv');
    if(!ov){
      ov=document.createElement('div'); ov.id='slsUpOv'; ov.className='ss-modal';
      ov.innerHTML='<div class="box" style="width:min(1150px,90vw)">'
        +'<style>@keyframes slsProgFlow{0%{background-position:0 0}100%{background-position:34px 0}}'
        +'.sls-prog-indet{background-image:repeating-linear-gradient(45deg,rgba(255,255,255,.28) 0 9px,rgba(255,255,255,0) 9px 17px),linear-gradient(90deg,#17a589,#137a6c)!important;background-size:34px 34px,100% 100%!important;animation:slsProgFlow .7s linear infinite}</style>'
        +'<div class="mh"><h4>📥 정산 엑셀 저장</h4><button class="x" onclick="slsUpClose()">&times;</button></div>'
        +'<div class="mbar"><span id="slsUpSum"></span></div>'
        +'<div class="mbody" id="slsUpWrap"></div>'
        +'<div id="slsProg" style="display:none;padding:8px 16px 2px">'
        +'  <div style="display:flex;justify-content:space-between;font-size:12px;color:#5a6b7a;margin-bottom:5px">'
        +'    <span id="slsProgLab">저장 중…</span><span id="slsProgPct" style="font-weight:700;color:#137a6c"></span></div>'
        +'  <div style="height:11px;background:#e6ecf0;border-radius:6px;overflow:hidden">'
        +'    <div id="slsProgFill" style="height:100%;width:0%;background:linear-gradient(90deg,#17a589,#137a6c);border-radius:6px;transition:width .2s ease"></div>'
        +'  </div></div>'
        +'<div class="mfoot">'
        +'<button class="btn-line" style="margin-right:auto" onclick="document.getElementById(\'slsFile\').click()">📁 파일 추가</button>'
        +'<button class="btn-line" onclick="slsClear()">🧹 비우기</button>'
        +'<button class="btn-line" onclick="slsUpClose()">닫기</button>'
        +'<button class="btn-teal" id="slsSaveBtn" onclick="slsSave()">💾 저장</button>'
        +'</div></div>';
      document.body.appendChild(ov);
      // ※ 바깥 클릭으로는 안 닫는다(요청 2026-07-22) — 고른 파일이 실수로 날아가는 걸 막기 위함.
      //    닫으려면 ✕ / [닫기] 를 눌러야 한다.
    }
    return ov;
  }
  function slsUpOpen(){ _slsUpEnsure().classList.add('on'); slsRender(); }
  function slsUpClose(){ var ov=document.getElementById('slsUpOv'); if(ov) ov.classList.remove('on'); }
  // 본 화면 버튼: 대기 파일이 있을 때만 보인다 (닫아도 다시 열 수 있게)
  function _slsUpChip(){
    var c=document.getElementById('slsUpChip'); if(!c) return;
    if(!_slsFiles.length){ c.style.display='none'; return; }
    c.style.display=''; c.innerHTML='📄 대기 <b>'+_slsFiles.length+'</b>개 — 저장하기';
  }
  function slsRender(){
    _slsUpEnsure();
    var wrap=document.getElementById('slsUpWrap'), sum=document.getElementById('slsUpSum');
    _slsUpChip();
    if(!wrap) return;
    if(!_slsFiles.length){ sum.textContent=''; wrap.innerHTML='<div style="padding:24px;text-align:center;color:#9aa7b3">고른 파일이 없습니다. <b>📁 파일 추가</b> 로 정산 엑셀을 선택하세요.</div>'; return; }
    var tQ=0, tA=0, tR=0;
    _slsFiles.forEach(function(f){ f.rows.forEach(function(r){ tR++; tQ+=(+r.outQty||0); tA+=(+r.saleAmt||0); }); });
    var tB=_slsFiles.reduce(function(s,f){ return s+(+f.nBad||0); }, 0);       // 오류로 빠진 행(rows 에 이미 없음)
    sum.innerHTML='파일 <b>'+_slsFiles.length+'</b>개 · 행 <b>'+tR.toLocaleString()+'</b> · 출고량 <b>'+_cnum(tQ)+'</b> · 매출액 <b style="color:#137a6c">'+_cnum(tA)+'</b>'
      + (tB?(' · <span style="color:#c0392b">오류 <b>'+tB.toLocaleString()+'</b>행 제외</span>'):'');
    var h='<table class="logi-tb sls-ftb"><thead><tr><th>파일명</th><th>출고장</th><th>센터코드</th><th>납품일자</th>'
        + '<th style="text-align:right">행</th><th style="text-align:right">출고량</th><th style="text-align:right">매출액</th><th>상태</th><th></th></tr></thead><tbody>';
    _slsFiles.forEach(function(f,i){
      var q=0,a=0; f.rows.forEach(function(r){ q+=(+r.outQty||0); a+=(+r.saleAmt||0); });
      var ds=slsDates(f), dlab=ds.length?(ds[0]+(ds.length>1?(' 외 '+(ds.length-1)+'일'):'')):'<span style="color:#c0392b">없음</span>';
      // 저장에서 빠지는 파일은 이유를 한 줄로 — 나머지 파일은 그대로 저장된다(전체가 막히지 않음)
      var _sw=slsSkipWhy(f), st;
      if(_sw) st='<span style="color:#c0392b">⚠ '+_cesc(_sw)+'</span>';
      else {
        st = _slsDone[f.name] ? '<span style="color:#a85700">↻ 이미 반영됨 ('+_cesc(_slsDone[f.name].uploadDttm||'')+') — 저장 시 대체</span>'
                              : '<span style="color:#137a6c">신규</span>';
        if(+f.nBad) st+=' <span style="color:#c0392b">· 오류 '+(+f.nBad).toLocaleString()+'행 제외</span>';
      }
      /* ★못 찾은 머리글을 여기서 알린다 (2026-08-02).
           이 경고가 없어서, 엑셀에 '정산금액' 칸이 있는데도 이름이 조금 달라 못 읽고
           DB 에 0 으로 저장된 것을 한참 뒤에야 알았다.
           엑셀에 **실제로 있던 머리글**을 hover 로 그대로 보여 주므로, 어떤 이름을 추가하면 되는지 바로 알 수 있다. */
      if(f.miss && f.miss.length){
        st += '<br><span style="color:#c0392b;font-weight:700;cursor:help" title="'
            + _cesc('엑셀에서 이 머리글을 찾지 못했습니다: ' + f.miss.join(', ')
                   + '&#10;→ 해당 칸은 0 으로 저장됩니다.'
                   + '&#10;&#10;[이 파일의 실제 머리글]&#10;' + (f.hdr||[]).join(' | '))
            + '">⚠ 머리글 못 찾음: ' + _cesc(f.miss.join(', ')) + ' <u>(실제 머리글 보기)</u></span>';
      }
      h+='<tr><td class="txt-l">'+_cesc(f.name)+'</td>'
        // 출고장을 고치면 칸을 벗어날 때(onchange) 다시 그려 센터코드·상태를 즉시 재판정한다.
        //   oninput 마다 재그리면 입력 중 포커스가 날아가므로 값 갱신만 한다.
        +'<td><input class="cq" style="width:120px;height:26px'+(slsDcCd(f.dcNm)?'':';border-color:#c0392b')+'" value="'+_cesc(f.dcNm)+'" oninput="slsSetDc('+i+',this.value)" onchange="slsSetDc('+i+',this.value);slsRender()" placeholder="예: 평택"></td>'
        +'<td>'+(slsDcCd(f.dcNm)
                 ? '<b style="color:#137a6c">'+slsDcCd(f.dcNm)+'</b>'
                 : '<span style="color:#c0392b" title="출고장명으로 물류센터코드를 찾지 못했습니다. 용인·왜관·김해·광주·평택·제주·오산 중 하나로 적어주세요.&#10;★이 파일은 저장되지 않습니다 — 출고장 칸을 고치면 곧바로 저장 대상이 됩니다.">미확인</span>')+'</td>'
        +'<td>'+dlab+'</td>'
        +'<td style="text-align:right">'+f.rows.length.toLocaleString()+'</td>'
        +'<td style="text-align:right">'+_cnum(q)+'</td>'
        +'<td style="text-align:right;font-weight:700;color:#137a6c">'+_cnum(a)+'</td>'
        +'<td>'+st+'</td>'
        +'<td><button class="btn-line" style="height:26px;padding:0 8px" onclick="slsDrop('+i+')">제거</button></td></tr>';
    });
    h+='</tbody></table>';
    // 미리보기(첫 파일 최대 15행) — 기본 접힘. 확인이 필요할 때만 펼친다
    var f0=_slsFiles[0];
    if(f0 && f0.rows.length){
      h+='<details style="margin-top:12px"><summary style="cursor:pointer;font-size:12.5px;font-weight:700;color:#5a6b7a;padding:6px 0">'
        +'🔎 미리보기 — '+_cesc(f0.name)+' <span style="font-weight:400;color:#9aa7b3">(앞 15행 / 총 '+f0.rows.length.toLocaleString()+'행)</span></summary>'
        +'<table class="logi-tb"><thead><tr><th>No</th><th>발주번호</th><th>항번</th><th>품목코드</th><th>품목명</th>'
        +'<th style="text-align:right">발주량</th><th style="text-align:right">출고량</th>'
        +'<th style="text-align:right">판매단가</th><th style="text-align:right">매출액</th><th>납품일자</th><th>출고일자</th></tr></thead><tbody>';
      f0.rows.slice(0,15).forEach(function(r){
        h+='<tr><td>'+(r.rowNo==null?'':r.rowNo)+'</td><td>'+_cesc(r.ordNo)+'</td><td>'+_cesc(r.ordItemNo)+'</td>'
          +'<td>'+_cesc(r.itemCd)+'</td><td class="txt-l">'+_cesc(r.itemNm)+'</td>'
          +'<td style="text-align:right">'+(r.ordQty==null?'':r.ordQty)+'</td>'
          +'<td style="text-align:right;'+((+r.outQty||0)<0?'color:#c0392b':'')+'">'+(r.outQty==null?'':r.outQty)+'</td>'
          +'<td style="text-align:right">'+_cnum(r.salePrice)+'</td>'
          +'<td style="text-align:right;font-weight:700;color:#137a6c">'+_cnum(r.saleAmt)+'</td>'
          +'<td>'+_cesc(r.dlvDt)+'</td><td>'+_cesc(r.outDt)+'</td></tr>';
      });
      h+='</tbody></table></details>';
    }
    wrap.innerHTML=h;
  }
  /* 저장 진행바 — 업로드(실측 바이트 0~25%) → 서버 반영(경과시간 추정 25~95%) → 완료(100%)
       서버가 진행률을 안 알려주므로 서버 구간은 경과시간으로 %를 계산한다.
         p = UP + (CEIL-UP) * t/(t+tau)   (tau=행수 기반 예상시간)
       추정이 빗나가도 상한(CEIL)에 점근할 뿐 넘지 않고, 실제 응답이 오면 100%로 스냅 → 거짓 완료 없음. */
  var SLS_PROG_UP=25, SLS_PROG_CEIL=95;
  var _slsProgTimer=null, _slsProgSrvStart=0, _slsProgTau=3000;
  function _slsProgWidth(pct, stripe){
    pct=Math.max(0,Math.min(100,pct));
    var f=document.getElementById('slsProgFill'), p=document.getElementById('slsProgPct');
    if(f){ f.style.width=pct+'%'; if(stripe) f.classList.add('sls-prog-indet'); else f.classList.remove('sls-prog-indet'); }
    if(p) p.textContent=Math.round(pct)+'%';
  }
  function _slsProgLab(t){ var l=document.getElementById('slsProgLab'); if(l && t!=null) l.textContent=t; }
  function slsProgShow(lab){ var b=document.getElementById('slsProg'); if(b) b.style.display=''; _slsProgWidth(0,false); _slsProgLab(lab||'저장 준비 중…'); }
  // 업로드 실측 — bytes 비율(0~1) → 0~UP%
  function slsProgUpload(frac, lab){ _slsProgWidth((+frac||0)*SLS_PROG_UP, false); _slsProgLab(lab); }
  // 서버 반영 — 경과시간 추정 %로 계속 전진(줄무늬 애니메이션 병행)
  function slsProgServerStart(rows){
    _slsProgTau=Math.max(1500, (+rows||0)*7);          // 대략 행당 7ms 가정(느린 편 — 빗나가도 자기보정)
    _slsProgSrvStart=Date.now();
    _slsProgWidth(SLS_PROG_UP, true);
    _slsProgLab('서버 반영 중… (이력마감·단가이력 처리)');
    if(_slsProgTimer) clearInterval(_slsProgTimer);
    _slsProgTimer=setInterval(function(){
      var t=Date.now()-_slsProgSrvStart;
      _slsProgWidth(SLS_PROG_UP + (SLS_PROG_CEIL-SLS_PROG_UP)*(t/(t+_slsProgTau)), true);
    }, 150);
  }
  function _slsProgStop(){ if(_slsProgTimer){ clearInterval(_slsProgTimer); _slsProgTimer=null; } }
  function slsProgDone(){ _slsProgStop(); _slsProgWidth(100, false); _slsProgLab('완료'); }
  function slsProgHide(){ _slsProgStop(); var b=document.getElementById('slsProg'), f=document.getElementById('slsProgFill'); if(b) b.style.display='none'; if(f){ f.classList.remove('sls-prog-indet'); f.style.width='0%'; } }
  function slsSaveBtnBusy(on){ var b=document.getElementById('slsSaveBtn'); if(b){ b.disabled=!!on; b.style.opacity=on?'0.55':''; b.style.pointerEvents=on?'none':''; } }
  /* 저장 뒤 정리 — 저장에 들어간 파일만 목록에서 빼고, 제외된 파일은 남겨 고쳐서 다시 저장할 수 있게 한다.
       남은 게 없으면 종전대로 팝업을 닫는다. 반환 = 목록에 남은(제외된) 파일 수. */
  function _slsAfterSave(savedNames){
    _slsFiles=_slsFiles.filter(function(f){ return !savedNames[f.name]; });
    var left=_slsFiles.length;
    slsLoadDone();                       // 반영 파일 목록 갱신(내부에서 slsRender)
    if(_spTab==='imp'){ spImpLoad(); spBdLoad(); }   // 정산실적 ▸ 가져오기 탭의 이력·한눈 표도 새로 (2027-01-02)
    try{ Array.prototype.forEach.call(document.querySelectorAll('iframe'), function(fr){ try{ var w=fr.contentWindow; if(w && typeof w.dcPoAfterSettle==='function') w.dcPoAfterSettle(); }catch(e){} }); }catch(e){}   // DC 발주 등록이 열려 있으면 그 목록(정산서 칸)도 새로 (2027-01-02)
    slsQuery();
    if(left) slsRender(); else slsUpClose();
    return left;
  }
  function slsSave(){
    if(!_slsFiles.length){ ssToast('⚠️ 업로드된 파일이 없습니다.'); return; }
    /* ★저장 가능한 파일만 저장한다(2026-07-26 요청) — 종전에는 한 파일이라도 문제가 있으면 전체가 막혔다.
         문제 파일은 payload 에서 빼고 `bad` 에 사유를 남겨 확인창에 보여준 뒤, 저장 후에도 목록에 남긴다. */
    var payload=[], bad=[], okFiles=[];
    _slsFiles.forEach(function(f){
      var why=slsSkipWhy(f);
      if(why){ bad.push(f.name+' — '+why); return; }
      var dc=(f.dcNm||'').trim(), dcc=slsDcCd(dc);   // 물류센터코드 — 여기 온 파일은 slsSkipWhy 를 통과했으므로 항상 값이 있다
      f.rows.forEach(function(o){          // rows 에는 오류 행이 이미 없다(slsBuildRows 에서 제외)
        payload.push({ srcFile:f.name, dcNm:dc, dcCd:dcc,
          rowNo:o.rowNo, ordNo:o.ordNo, ordItemNo:o.ordItemNo, itemCd:o.itemCd, itemNm:o.itemNm,
          spec:o.spec, unit:o.unit, ordQty:o.ordQty, settleQty:o.settleQty, settleAmt:o.settleAmt,
          dlvDt:o.dlvDt, outDt:o.outDt, outQty:o.outQty, salePrice:o.salePrice, saleAmt:o.saleAmt,
          dlvType:o.dlvType, taxGb:o.taxGb });
      });
      okFiles.push(f);
    });
    if(!payload.length){ ssToast('⚠️ 저장할 수 있는 파일이 없습니다.'+(bad.length?('<br>'+bad.map(_cesc).join('<br>')):'')); return; }
    var q=0,a=0; payload.forEach(function(r){ q+=(+r.outQty||0); a+=(+r.saleAmt||0); });
    var dup=okFiles.filter(function(f){ return _slsDone[f.name]; }).length;
    var savedNames={}; okFiles.forEach(function(f){ savedNames[f.name]=1; });   // 저장 뒤 목록에서 뺄 파일
    // 오류 행은 파싱 단계에서 이미 빠져 있다 → 몇 행이 왜 빠졌는지만 한 줄로 알린다
    var nBad=okFiles.reduce(function(s,f){ return s+(+f.nBad||0); }, 0);
    var whys={}; okFiles.forEach(function(f){ for(var k in (f.badWhy||{})) whys[k]=(whys[k]||0)+f.badWhy[k]; });
    var whyTxt=slsBadWhy({badWhy:whys});
    ssConfirm('매출 확정내역 <b>'+payload.length.toLocaleString()+'</b>행을 저장하시겠습니까?<br>'
      +'파일 <b>'+okFiles.length+'</b>개 · 출고장 <b>'+_cesc(okFiles.map(function(f){return f.dcNm;}).join(', '))+'</b>'
      +' · 출고량 <b style="color:#137a6c">'+_cnum(q)+'</b> · 매출액 <b style="color:#137a6c">'+_cnum(a)+'</b>'
      +(nBad?('<br><span style="color:#c0392b">※ 오류 '+nBad.toLocaleString()+'행은 저장하지 않습니다'+(whyTxt?(' ('+_cesc(whyTxt)+')'):'')+'.</span>'):'')
      +(dup?('<br><span style="color:#a85700">※ 이미 반영된 파일 '+dup+'개 — 같은 (납품일자+출고장) 기존 자료는 이력마감 후 새로 적재됩니다.</span>'):'')
      +(bad.length?('<br><span style="color:#c0392b">※ '+bad.length+'개 파일은 저장 제외 — '+bad.map(_cesc).join(' / ')+'</span>'):''),
      function(){
        var body=JSON.stringify(payload);
        var nRows=payload.length;
        slsSaveBtnBusy(true);
        slsProgShow('업로드 중… (0 / '+nRows.toLocaleString()+'행)');
        var xhr=new XMLHttpRequest();
        xhr.open('POST', KONET_CTX+'/sales/saveSalesMst.do', true);
        xhr.setRequestHeader('Content-Type', 'application/json');
        xhr.withCredentials=true;
        // 1) 업로드 진행 — 실제 전송 바이트로 0~25% (행수는 근사표기)
        xhr.upload.onprogress=function(ev){
          if(!ev.lengthComputable) return;
          var frac=ev.loaded/ev.total;
          slsProgUpload(frac, '업로드 중… ('+Math.round(frac*nRows).toLocaleString()+' / '+nRows.toLocaleString()+'행)');
        };
        // 2) 업로드 완료 → 서버 반영 구간: 경과시간 추정 %로 25→95% 전진
        xhr.upload.onload=function(){ slsProgServerStart(nRows); };
        xhr.onload=function(){
          slsProgDone();                 // 실제 응답 → 100% 스냅
          setTimeout(slsProgHide, 500);
          slsSaveBtnBusy(false);
          var ok=(xhr.status>=200 && xhr.status<300), t=xhr.responseText;
          if(!ok){ ssToast('⚠️ 저장 실패: '+(t||('HTTP '+xhr.status))); return; }
          // 응답 = {saved:행수, price:판매단가 이력 반영 품목수, none:변화없음, skip:단가 충돌로 제외}
          //  · 문자열로 한 번 더 감싸져 오면(서버가 String 으로 반환하면) 풀어준다 — 안 그러면 전부 0으로 보임
          var j=null; try{ j=JSON.parse(t); }catch(e){}
          if(typeof j==='string'){ try{ j=JSON.parse(j); }catch(e){ j=null; } }
          // 저장된 파일만 목록에서 빠지고, 제외된 파일은 남는다 → 남은 수를 알림에 덧붙인다
          var _leftMsg=function(n){ return n?(' · <span style="color:#c0392b">제외 '+n+'개 파일은 목록에 남김</span>'):''; };
          if(!j || typeof j!=='object'){ var l0=_slsAfterSave(savedNames); ssToast('💾 저장 완료 — <b>'+_cesc(t)+'</b>'+_leftMsg(l0)); return; }
          var msg='💾 저장 완료 — <b>'+(+j.saved||0).toLocaleString()+'</b>행 · 판매단가 이력 <b>'+(+j.price||0)+'</b>종 반영';
          if(+j.none)  msg+=' · <span style="color:#9aa7b3">변화없음 '+j.none+'종</span>';
          if(+j.skip)  msg+=' · <span style="color:#a85700">단가충돌 '+j.skip+'종 제외</span>';
          if(+j.dupSkip) msg+=' · <span style="color:#a85700" title="함께 올린 파일끼리 같은 날 · 같은 출고장 · 같은 발주번호 줄이 겹쳐, 뒤 파일 것만 저장했습니다(두 번 들어가 재고·매출이 두 배가 되는 것을 막음)">파일끼리 겹친 '+(+j.dupSkip).toLocaleString()+'행 한 번만</span>';   /* 2026-11-24 */
          msg+=_leftMsg(_slsAfterSave(savedNames));
          ssToast(msg);
          /* ★★재고원장 동기화 실패를 «조용히» 넘기지 않는다 (2026-09-10 신설) —
               서버는 예전부터 `ledgerErr` 를 실어 보냈는데 화면이 안 봤다(주석에 「화면은 몰라도 무해」로 남아 있다).
               정산서가 재고에 안 붙으면 그 날 출고는 <발주현황표 몫 그대로>거나 아예 안 빠진 채로 남는다.
             ⇒ 자료 저장은 이미 끝난 것이라 되돌리지 않고, [출고반영 재집계]를 권한다. */
          if(j.ledgerErr){
            var _m2='<div style="text-align:left;line-height:1.7">정산서는 <b>저장됐습니다</b>. 그런데 <b style="color:#c0392b">재고 반영에 실패</b>했습니다.'
                  + '<div style="margin:8px 0;font-size:12.5px;color:#5b6b7a">그 날 출고가 <b>정산서 수량으로 대체되지 않은 상태</b>입니다 —'
                  + ' 재고현황의 <b>[🔄 출고반영 재집계]</b> 를 한 번 눌러 주세요.</div>'
                  + '<div style="font-size:12px;color:#8a97a3">사유 : '+String(j.ledgerErr).replace(/</g,'&lt;')+'</div></div>';
            if(window._alertBox) window._alertBox(_m2, { icon:'⚠️' });
            else ssToast('⚠️ 재고 반영 실패 — [출고반영 재집계]를 눌러 주세요. ('+j.ledgerErr+')');
          }
        };
        xhr.onerror=function(){ slsProgHide(); slsSaveBtnBusy(false); ssToast('⚠️ 통신오류 — 네트워크를 확인하세요.'); };
        xhr.ontimeout=function(){ slsProgHide(); slsSaveBtnBusy(false); ssToast('⚠️ 저장 시간 초과 — 잠시 후 다시 시도하세요.'); };
        xhr.send(body);
      });
  }
  /* ══════════════════════════════════════════════════════════════════════════
     출고내역 (매입·재고관리 ▸ 출고내역) — 정산서 × 출고내역 대사
       · 정산서   = TBL_SALES_MST   (출고장이 준 엑셀. 출고장에 들어간 물품값 = 우리가 받을 금액)
       · 출고내역 = TBL_SHIPOUT_MST (발주현황표 업로드분. 실제 나간 수량)
       · 짝 맞추기 = 발주번호(ORD_NO) + 발주항번(ORD_ITEM_NO)  ← 두 표가 같은 값을 쓴다
       · 기간 기준 = 납품일자(=납기일자 DLV_DT). 출고내역은 SHPOUT_DT 로만 조회되는데
         먼 지역은 발주분을 하루 당겨 출고하므로 ±7일 넉넉히 읽어 DLV_DT 로 다시 거른다.
     ══════════════════════════════════════════════════════════════════════════ */
  /* 매출내역 4탭 표시 방식 — 한 번에 18행(KONET_GRID_ROWS)씩, 나머지는 스크롤로 자동 이어붙임 — 2026-07-25 요청.
       "한 화면 18행으로 하되 페이지 버튼으로 넘기지 말고 자동 스크롤"
       · 2026-07-24 의 'OH_ROWS 를 크게 잡아 전체 행 표시'를 대체한다. 전체 렌더는 4천행에서 표가 무거웠고,
         그 전의 페이저는 페이지를 넘겨가며 봐야 했다. 둘 다 없애는 방식이 이것이다.
       · 화면 아래로 넘치지 않게 표 높이는 18행으로 맞추되, 창이 낮으면 뷰포트에서 자른다(_ohFit).
       · 입고내역 INB_PAGE·재고현황 STK_PAGE 등 다른 화면의 페이징에는 영향 없음. */
  var _ohSales=[], _ohShip=[], _ohTab='dc', _ohCol={}, _ohAllCol=false, OH_ROWS=KONET_GRID_ROWS;
  var _ohCustQ=0;  // 검색어가 직접판매 거래처코드·거래처명으로 걸린 줄 수 (2026-12-25)
  var _ohBizQ=0;   // 검색어가 사업장코드·사업장명으로 걸린 출고행 수 (2026-12-25)
  var _ohSalesAll=[], _ohShipAll=[];   // 출고장 선택 전 원본 — 선택은 화면에서만 거르므로 재조회 없이 되돌릴 수 있다

  /* 수량차이 칸 — 값의 부호로 색을 정한다 (2026-08-02 요청).
       음수(정산<출고) = 보냈는데 청구가 덜 됨 → **빨강** (돈을 못 받는 쪽이라 제일 급하다)
       양수(정산>출고) = 청구가 더 됨(과청구·출고기록 누락) → 남색
       0                = 일치 → 초록
     ★왜 class 가 아니라 inline + !important 인가
       합계줄 `tr.close-total td { color:#fff !important }`, 그룹줄 `tr.close-grp td { color:#137a6c }`
       가 특이성으로 .oh-gap(0,1,0) 을 눌러 버려서, 마이너스인데 흰색·초록으로 보였다.
       inline !important 만이 그 둘을 다 이긴다. 클래스로 되돌리지 말 것.
     blankZero=true 면 0 을 빈칸으로 둔다(품목 줄은 0 을 안 찍던 종전 동작 유지). */
  function _ohGapCell(v, blankZero){
    var n=Number(v)||0, z=Math.abs(n)<1e-6;
    var c = z ? '#137a6c' : (n<0 ? '#c0392b' : '#274b8f');
    return '<td style="text-align:right;font-weight:800;color:'+c+' !important">'
         + ((z && blankZero) ? '' : _ohQ(n)) + '</td>';
  }
  function _ohQ(v){   // 수량 — 소수·음수 보존(반품행 0.49/-0.49)
    var n=Number(v); if(!isFinite(n)) return '';
    return (Math.abs(n%1)<1e-9) ? n.toLocaleString() : n.toLocaleString(undefined,{maximumFractionDigits:3});
  }
  function _ohYmd(s){ return (''+(s==null?'':s)).replace(/-/g,'').trim(); }         // '2026-07-11'|'20260711' → '20260711'
  /* 출고장 통일키(_ohDc / _ohDcOf)는 위쪽 KONET_DC 블록에 있다 — 여기 있던 중복 정의 제거(2026-07-22).
     ※ DC_CD 는 정산서에 2026-07-22부터 저장되므로 그 전 자료는 이름으로 잡힌다 — 둘 다 '평택'으로 수렴한다. */
  /* ★대사키 = 납기일자 + 출고장 + 품목코드 (2026-07-22 사용자 확정)
       발주번호+항번을 쓰다가 바꿨다. 이유:
         · 발주현황표의 ORD_NO 가 절반(1145행 중 573행) 비어 있어 그만큼 영영 대사 불가였다
           (병합셀 아님 — ORD_NO·ORD_ITEM_NO 가 함께 비고 JUMUN_NO 만 100% 차 있다. 원본이 그렇다)
         · 정산서에는 주문번호 칸이 없어(엑셀 17컬럼 실측) 주문번호로도 못 잇는다
         · 이 세 칸은 양쪽 다 100% 채워져 있다 → 빠지는 행이 없다
       성격: 행 대 행이 아니라 **합계 대 합계**.
         정산서 105행 → 103키 / 출고 1145행 → 888키 (출고는 사업장이 자동 합산된다) */
  function _ohKey(o){
    /* 판매전표(직접판매)는 대사 대상이 아니다 — 출고장 발주현황표에 짝이 있을 수 없다.
       키를 안 만들어야 '출고미상'(정산엔 있는데 출고가 없음)으로 오분류되지 않는다(2026-07-25). */
    if(o && o.trxYn==='Y') return '';
    var d=_ohYmd(o&&o.dlvDt), dc=_ohDcOf(o), it=(''+((o&&o.itemCd)||'')).trim();
    return (d&&dc&&it) ? (d+'|'+dc+'|'+it) : '';   // 셋 중 하나라도 비면 키가 안 선다(실측 0건)
  }
  function _ohShift(d, days){   // 'yyyy-mm-dd' ± n일
    if(!d) return '';
    var p=d.split('-'); if(p.length<3) return '';
    var t=new Date(+p[0], +p[1]-1, +p[2]+days);
    return t.getFullYear()+'-'+ssPad(t.getMonth()+1)+'-'+ssPad(t.getDate());
  }

  function ohEnter(){   // 메뉴 진입 — 기간 기본값 → 첫 진입이면 자동 조회
    slsInit();
    if(!_ohSales.length && !_ohShip.length){ slsLoadDone(); ohQuery(); }
  }
  function ohTab(t){
    _ohTab=t;
    document.querySelectorAll('#ohTabs .ctab').forEach(function(b){ b.classList.toggle('on', b.getAttribute('data-t')===t); });
    ohRender();
  }
  // ①탭 출고장 줄 클릭 → ②(품목)탭으로 드릴다운. 그 출고장만 펼치고 나머지는 접는다
  //   — '차이'가 어느 품목 때문인지 한 클릭에 보이게(2026-07-22 요청).
  //   출고장이 7곳뿐이라 접힌 머리행이 전부 1페이지에 들어와 대상이 항상 바로 보인다.
  function ohDrill(k){
    k=decodeURIComponent(k);
    _ohAllCol=true; _ohCol={}; _ohCol['i:'+k]=false;
    ohTab('item');
  }
  function ohToggleAll(){
    _ohAllCol=!_ohAllCol; _ohCol={}; _ohUpdAllBtn(); ohRender();   // 표시행이 통째로 바뀌므로 처음 18행부터 다시
  }
  function _ohUpdAllBtn(){ var b=document.getElementById('ohAllBtn'); if(b) b.innerHTML=_ohAllCol?'⊞ 전체 펼치기':'⊟ 전체 접기'; }
  // 접기/펼치기 — 키에 탭 접두사를 붙여 ②(i:)와 ④(s:/b:)가 서로 간섭하지 않게 한다
  function _ohIsCol2(k, def){ return (k in _ohCol) ? _ohCol[k] : def; }
  function ohGrp(k){
    k=decodeURIComponent(k);
    var def = (k==='dtsec')         ? true            // ①탭 일자별 구획 = 기본 접힘
            : (k.indexOf('gq:')===0)? true            // ⑤탭 품목 하위(출고 원본행) = 기본 접힘
            : (k.indexOf('b:')===0) ? true            // 사업장 하위(원본행) = 기본 접힘
            : (/^d\d*:/.test(k))    ? false           // 물류센터 묶음(d:①/d2:②/d3:③/d4:④) = 기본 펼침 (_ohAllCol 영향 안 받음)
            : _ohAllCol;
    _ohCol[k] = !_ohIsCol2(k, def);
    _ohKeepScroll(ohRender);   // ★접기/펼치기 후 화면이 맨 위로 튀지 않게 (2026-07-27 지적)
  }
  /* 접기/펼치기는 표를 innerHTML 로 통째로 다시 그린다(lzMount) → #ohWrap 의 scrollTop 이 0으로 초기화되면서
     보고 있던 줄이 화면 밖으로 사라진다. 그래서 위치를 저장했다가 되돌린다.
      · 다시 그리면 앞 N행만 붙고 나머지는 스크롤할 때 채워지므로(lzFill), 저장한 위치가 보일 만큼 먼저 채운다.
      · 페이지 자체 스크롤(window)도 함께 되돌린다 — 표 높이가 바뀌면 페이지가 밀릴 수 있다. */
  function _ohKeepScroll(fn){
    var w=document.getElementById('ohWrap');
    var top=w?w.scrollTop:0, winY=(window.pageYOffset||document.documentElement.scrollTop||0);
    fn();
    w=document.getElementById('ohWrap');
    if(w){
      for(var g=0; w._lz && w._lz.from<w._lz.list.length && w.scrollHeight < top+w.clientHeight && g<400; g++) lzFill(w);
      w.scrollTop=top;
    }
    if(winY) window.scrollTo(0, winY);
  }
  function _ohIsCol(k){ return _ohIsCol2('i:'+k, _ohAllCol); }

  // 정산(TBL_SALES_MST) + 출고내역(TBL_SHIPOUT_MST) 동시 조회
  function ohQuery(){
    var f=(document.getElementById('slsFrom')||{}).value||'', t=(document.getElementById('slsTo')||{}).value||'';
    var ic=((document.getElementById('slsItemCd')||{}).value||'').trim();
    var sum=document.getElementById('ohSum'); if(sum) sum.textContent='조회 중…';
    _ohHintHtml=''; _ohHintSeq++;
    qBusy('ohWrap','ohPager','정산서와 출고내역을 맞춰 보는 중입니다…');
    var post=function(url, body){
      return fetch(KONET_CTX+''+url, { method:'POST',
        headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin', body:body })
        .then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||[]; });
    };
    /* 출고장은 서버에 넘기지 않고 화면에서 거른다 —
       ①묶음('G:오산센터')은 서버가 모르는 개념이고
       ②DC_NM 표기가 두 표에서 다르다('평택' vs '평택물류센터'). 양쪽을 같은 규칙(_ohDcHit)으로 걸러야 어긋나지 않는다. */
    var pSales=post('/sales/selectSalesMst.do',
      'dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t)+'&itemCd='+encodeURIComponent(ic));
    /* 출고내역은 SHPOUT_DT 로만 조회되므로 넉넉히 읽어 아래에서 DLV_DT 로 재필터한다.
       ★창 밖으로 벗어난 행은 '경고 없이' 빠지고 화면은 그대로 '일치'로 보인다 —
         이 화면에서 가장 나쁜 실패 방식이라, 감지 로직을 붙이는 대신 창을 한 달로 넓혔다(2026-07-22).
         실측 편차는 0일(1,312행)·-1일(41행)뿐이지만 여유를 크게 두는 쪽이 안전하다.
       (자료가 몇 년치 쌓여 응답이 무거워지면 서버에서 DLV_DT 로 거르도록 바꿔야 한다 — WAR 재빌드) */
    var OH_WIN=31;
    var pShip = (f && t)
      ? post('/shipout/selectShipoutMst.do', 'dcYn=Y&shpoutDtFrom='+encodeURIComponent(_ohShift(f,-OH_WIN))+'&shpoutDtTo='+encodeURIComponent(_ohShift(t,OH_WIN))
             +'&dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t)
             +(ic ? '&ohFind='+encodeURIComponent(ic) : ''))   /* 검색어도 서버가 먼저 거른다 (2026-12-31 속도 — 「대상」 14줄을 보려고 두 달치 9,490줄을 받던 것). 옛 서버는 무시하고, 아래 화면 거르기는 그대로라 결과는 같다 */
             /* ★납품일자 범위는 서버가 거른다 (2026-11-20 속도 — 하루 조회에 두 달치 5,053줄·6.3MB 를 받아 209줄만 쓰던 것 → 209줄, 서버 1.7→0.33초). 옛 서버는 이 값을 무시하고 아래 화면 거르기가 종전대로 맞춘다 */
      : post('/shipout/selectShipoutMst.do', 'dcYn=Y');
    /* ★dcYn=Y (2026-09-17) — DC 발주(입고예약서·발주서로 넣은 PROD_KIND='DC')도 대사에 넣는다. 대시보드·납기현황은 이 값을 안 보내 뺀다. */
    /* 판매전표(직접판매) — 정산서 밖에서 직접 판 건. 서버가 정산서 행과 같은 모양으로 준다(2026-07-25 요청).
       출고장이 아니라 '직접판매(전표)' 라는 별도 묶음으로 서고, trxYn='Y' 표시가 붙어 온다.
       그 표시가 있으면 _ohKey 가 대사키를 만들지 않는다 — 출고 자료에 짝이 있을 수 없어서
       그냥 넣으면 전부 '출고미상'(빨간 경고)으로 잡히기 때문. */
    var pTrx=post('/mangr/salesTrxHist.do',
      'fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t)+'&findData='+encodeURIComponent(ic))
      .catch(function(){ return []; });
    /* 직접판매는 거래처(custCd·custNm)로도 찾는다 (2026-12-25) — 서버 findData 는 품목만 보므로, 검색어가 있을 때만 전체를 한 번 더 읽어 화면에서 거래처로 거른다(서버 무변경). */
    var pTrxAll = ic ? post('/mangr/salesTrxHist.do', 'fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t)).catch(function(){ return []; }) : Promise.resolve([]);
    Promise.all([pSales, pShip, pTrx, pTrxAll]).then(function(a){
      var fY=_ohYmd(f), tY=_ohYmd(t), icQ=ic.toLowerCase();
      _ohCustQ=0;
      if(icQ){ var tk=function(r){ return [r.dlvDt,r.dcNm,r.custCd,r.ordNo,r.ordItemNo,r.itemCd].join('|'); }, have={};
        (a[2]||[]).forEach(function(r){ have[tk(r)]=1; });
        (a[3]||[]).forEach(function(r){
          /* 묶음 이름(직접판매(대상)·(동원홈푸드)·(토더)·(전표))으로도 찾는다 — 그 묶음 안의 줄이 모두 나온다 (2026-12-31 「대상, 동원 검색되게 … 토더 마찬가지로」) */
          if((''+(r.custCd||'')).toLowerCase().indexOf(icQ)<0 && (''+(r.custNm||'')).toLowerCase().indexOf(icQ)<0 && (''+(r.dcNm||'')).toLowerCase().indexOf(icQ)<0) return;
          if(have[tk(r)]) return;
          a[2].push(r); _ohCustQ++; }); }
      _ohSalesAll=(a[0]||[]).concat(a[2]||[]);
      /* 서브코드로 쳐도 같은 주코드(prodCd) 줄을 함께 — 친 코드와 똑같은 품목코드 줄의 주코드를 모은다 (2026-11-17) */
      var icMain={}; if(icQ) (a[1]||[]).concat(_ohSalesAll).forEach(function(r){ if((''+(r.itemCd||'')).toLowerCase()===icQ && r.prodCd) icMain[r.prodCd]=1; });
      /* 사업장코드·사업장명으로도 찾는다 (2026-12-25 사용자 「사업장코드, 사업장명으로 검색되게」) — 사업장은 발주현황표(출고)에만 있다.
         정산서에는 사업장 칸이 없어 사업장으로 걸린 줄은 출고내역만 나온다(_ohBizQ = 요약줄 안내용 건수). */
      _ohBizQ=0; _ohFindQ=icQ||'';
      _ohShipAll=(a[1]||[]).filter(function(r){
        var d=_ohYmd(r.dlvDt)||_ohYmd(r.shpoutDt);
        if(fY && tY && (d<fY || d>tY)) return false;
        if(icQ && (''+(r.itemCd||'')).toLowerCase().indexOf(icQ)<0
               && (''+(r.itemNm||'')).toLowerCase().indexOf(icQ)<0
               && (''+(r.prodCd||'')).toLowerCase().indexOf(icQ)<0
               && !icMain[r.prodCd]){   /* 서브코드(삼성 코드) 줄도 주코드로 (2026-11-17) */
          if((''+(r.bizCd||'')).toLowerCase().indexOf(icQ)<0 && (''+(r.bizNm||'')).toLowerCase().indexOf(icQ)<0) return false;
          _ohBizQ++;
        }
        return true;
      });
      ohDcApply();   // 출고장 선택 반영 + 드롭다운 목록 갱신 + 렌더
      if(ic && f && t && !_ohSalesAll.length && !_ohShipAll.length) _ohFindHint(ic, f, t);   // 이 기간엔 없음 → 언제부터 조회해야 나오는지
    }).catch(function(e){ qFail('ohWrap','조회 오류 — '+_cesc(e.message)); ssToast('⚠️ 조회 오류: '+e.message); });
  }
  /* 검색어가 조회 기간에 하나도 없을 때 — 그 자료가 있는 날짜를 찾아 «언제부터 조회해야 나오는지» 알려 준다
     (2026-12-31 사용자 「검색 기간내 없으면 언제부터 검색해야 나온다고 메세지」). 서버 /mangr/salesFindRange.do (읽기 전용) — 옛 서버면 조용히 넘어간다. */
  var _ohHintHtml='', _ohHintSeq=0;
  function _ohFindHint(ic, f, t){
    var my=_ohHintSeq, wrap=document.getElementById('ohWrap'), e=(typeof _cesc==='function') ? _cesc : function(v){ return String(v).replace(/[&<>"']/g,''); };
    var box=function(h){ return '<div style="margin:18px auto;max-width:760px;padding:18px 22px;border:1px solid #f0d9a8;border-radius:10px;background:#fffaf0;color:#37475a;font-size:13.5px;line-height:1.9;text-align:center">'+h+'</div>'; };
    var dt=function(v){ v=String(v||''); return v.length===8 ? v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6) : v; };
    var btn=function(a,b,lb){ return ' <button type="button" class="btn btn-teal" style="height:30px;padding:0 14px;font-size:13px;margin-left:6px" onclick="ohHintGo(\''+a+'\',\''+b+'\')">'+lb+'</button>'; };
    var put=function(h){ if(my!==_ohHintSeq) return; _ohHintHtml=h; if(wrap && !_ohSales.length && !_ohShip.length) wrap.innerHTML=h; };
    put(box('🔎 「<b>'+e(ic)+'</b>」 자료가 어느 날짜에 있는지 찾는 중입니다…'));
    fetch(KONET_CTX+'/mangr/salesFindRange.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t)+'&findData='+encodeURIComponent(ic) })
      .then(function(r){ if(!r.ok) throw new Error('x'); return r.json(); })
      .then(function(j){
        var d=j && j.data; if(!d || j.error){ put(''); return; }
        var n=+d.cnt||0, hd='「<b>'+e(ic)+'</b>」 — 조회 기간(<b>'+e(f)+' ~ '+e(t)+'</b>)에는 자료가 없습니다.<br>';
        if(!n){ put(box('「<b>'+e(ic)+'</b>」 — <b style="color:#c0392b">어느 기간에도 자료가 없습니다.</b><br>검색어(품목·사업장·거래처 이름이나 코드)를 확인해 주세요.')); return; }
        var h='';
        if(d.prevDt) h+='가장 가까운 앞 자료는 <b style="color:#0e6657">'+dt(d.prevDt)+'</b> 입니다 → 시작일을 <b>'+dt(d.prevDt)+'</b> 로 당기면 나옵니다.'+btn(dt(d.prevDt), '', dt(d.prevDt)+' 부터 조회')+'<br>';
        if(d.nextDt) h+='가장 가까운 뒤 자료는 <b style="color:#0e6657">'+dt(d.nextDt)+'</b> 입니다 → 종료일을 <b>'+dt(d.nextDt)+'</b> 까지 늘리면 나옵니다.'+btn('', dt(d.nextDt), dt(d.nextDt)+' 까지 조회')+'<br>';
        if(!h){ put(''); return; }
        put(box(hd+h+'<span style="font-size:12.5px;color:#7a8794">이 검색어의 전체 자료 : '+dt(d.minDt)+' ~ '+dt(d.maxDt)+' · '+n.toLocaleString()+'줄</span>'));
      }).catch(function(){ put(''); });
  }
  window.ohHintGo=function(a, b){
    var F=document.getElementById('slsFrom'), T=document.getElementById('slsTo');
    if(a && F) F.value=a; if(b && T) T.value=b; ohQuery();
  };
  /* 같은 안내를 정산실적·매출마감에도 (2026-12-31 사용자 「정산실적도 특정검색없으면 메세지, 매출마감도」).
     konetFindHint(o) — 표 자리에 넣을 안내 HTML 을 바로 돌려준다(처음엔 「찾는 중」, 답이 오면 o.put() 으로 다시 그리게 한다 · 같은 조건은 기억).
       o.id 화면('sp'/'cs') · o.scr 서버 구분(settle/close) · o.ic 검색어 · o.f/o.t 기간 · o.month 달 단위 단추(매출마감) · o.wait 치는 중 기다림(ms) */
  var _fhC={}, _fhT={};
  window.konetFindHint=function(o){
    var e=(typeof _cesc==='function') ? _cesc : function(v){ return String(v).replace(/[&<>"']/g,''); };
    var key=[o.id,o.ic,o.f,o.t].join('|'); if(_fhC[key]!=null) return _fhC[key];
    var box=function(h){ return '<div style="margin:18px auto;max-width:760px;padding:18px 22px;border:1px solid #f0d9a8;border-radius:10px;background:#fffaf0;color:#37475a;font-size:13.5px;line-height:1.9;text-align:center">'+h+'</div>'; };
    var dt=function(v){ v=String(v||''); return v.length===8 ? v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6) : v; };
    var btn=function(js, lb){ return ' <button type="button" class="btn btn-teal" style="height:30px;padding:0 14px;font-size:13px;margin-left:6px" onclick="'+js+'">'+lb+'</button>'; };
    var near=function(d, back){
      var y=dt(d), ym=y.slice(0,7), go=o.month ? btn("konetHintGo('"+o.id+"','"+ym+"','')", ym.slice(0,4)+'년 '+(+ym.slice(5))+'월 마감 보기')
              : (back ? btn("konetHintGo('"+o.id+"','"+y+"','')", y+' 부터 조회') : btn("konetHintGo('"+o.id+"','','"+y+"')", y+' 까지 조회'));
      return '가장 가까운 '+(back?'앞':'뒤')+' 자료는 <b style="color:#0e6657">'+y+'</b> 입니다'+(o.month ? '.' : (back ? ' → 시작일을 그 날짜로 당기면 나옵니다.' : ' → 종료일을 그 날짜까지 늘리면 나옵니다.'))+go+'<br>';
    };
    clearTimeout(_fhT[o.id]);
    _fhT[o.id]=setTimeout(function(){
      fetch(KONET_CTX+'/mangr/salesFindRange.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'},
          body:'fromDt='+encodeURIComponent(o.f)+'&toDt='+encodeURIComponent(o.t)+'&findData='+encodeURIComponent(o.ic)+'&scr='+encodeURIComponent(o.scr||'') })
        .then(function(r){ if(!r.ok) throw new Error('x'); return r.json(); })
        .then(function(j){
          var d=j && j.data, h='';
          if(d && !j.error){
            var n=+d.cnt||0;
            if(!n) h=box('「<b>'+e(o.ic)+'</b>」 — <b style="color:#c0392b">어느 기간에도 자료가 없습니다.</b><br>검색어(품목·사업장·거래처 이름이나 코드)를 확인해 주세요.');
            else{
              var b=(d.prevDt?near(d.prevDt,true):'')+(d.nextDt?near(d.nextDt,false):'');
              if(b) h=box('「<b>'+e(o.ic)+'</b>」 — '+(o.month?'이 마감 기간':'조회 기간')+'(<b>'+e(o.f)+' ~ '+e(o.t)+'</b>)에는 자료가 없습니다.<br>'+b
                    +'<span style="font-size:12.5px;color:#7a8794">이 검색어의 전체 자료 : '+dt(d.minDt)+' ~ '+dt(d.maxDt)+'</span>');
            }
          }
          _fhC[key]=h; if(o.put) o.put();
        }).catch(function(){ _fhC[key]=''; if(o.put) o.put(); });
    }, o.wait||0);
    return box('🔎 「<b>'+e(o.ic)+'</b>」 자료가 어느 날짜에 있는지 찾는 중입니다…');
  };
  window.konetHintGo=function(id, a, b){
    var set=function(i, v){ var el=document.getElementById(i); if(el && v) el.value=v; };
    if(id==='sp'){ set('spFrom', a); set('spTo', b); spLoad(); }
    else if(id==='cs'){ set('closeSalesYm', a); if(typeof salesYmSync==='function') salesYmSync(); if(typeof closeLoad==='function') closeLoad('sales'); }
  };
  function slsQuery(){ ohQuery(); }   // 저장 직후 재조회 (기존 호출부 유지)

  // 출고장 → {정산 합계, 출고 합계} 로 접어 담기 (탭 공통 소스)
  function _ohRoll(){
    var m={}, ord=[];
    var pick=function(r0, nm){
      var k=_ohDcOf(r0)||'(출고장 미지정)';
      // 라벨은 통일키(평택), 원래 표기(평택/평택물류센터)는 hover 로 남긴다
      // sKeys/oKeys = 대사키 집합. 수량 합계만 보면 '정산에만 5개 + 출고에만 5개'가 상쇄돼
      //               차이 0 = 일치 로 오진하므로, 짝 없는 키를 따로 센다.
      if(!m[k]){ m[k]={ dc:k, label:k, raw:{}, sRows:0, sQty:0, sAmt:0, oRows:0, oQty:0, eQty:0, eAmt:0,
                        items:{}, itemOrd:[], sKeys:{}, oKeys:{}, sOnly:0, oOnly:0 }; ord.push(k); }
      if(nm) m[k].raw[nm]=1;
      return m[k];
    };
    var item=function(g, cd, nm){
      var k=cd||'(품목코드 없음)';
      /* dts = 납품일자별 낟알 { '20260722':{oQty,sQty,price} } — ②탭에서 '어느 날짜 자료인지'를 보이려고 담는다.
         (2026-08-02 요청: 기간을 며칠로 잡으면 합산돼 어디까지가 22일인지 알 수 없었다) */
      if(!g.items[k]){ g.items[k]={ itemCd:k, itemNm:nm||'', sQty:0, sAmt:0, oQty:0, eQty:0, eAmt:0, price:null, dts:{} }; g.itemOrd.push(k); }
      var it=g.items[k]; if(!it.itemNm && nm) it.itemNm=nm; return it;
    };
    _ohSales.forEach(function(r){
      var g=pick(r, r.dcNm); g.sRows++; g.sQty+=(+r.outQty||0); g.sAmt+=(+r.saleAmt||0);
      if(r.trxYn==="Y") g.trx=true;   // 직접판매 묶음 표시 — 대사 대상이 아니라는 뜻
      var kk=_ohKey(r); if(kk) g.sKeys[kk]=1;
      var it=item(g, r.itemCd, r.itemNm); it.sQty+=(+r.outQty||0); it.sAmt+=(+r.saleAmt||0);
      if(r.trxYn==="Y") it.trx=true;  // 직접판매 품목 — 정산−출고 대사에서 뺀다(2026-12-01)
      (function(){ var d=_ohYmd(r.dlvDt)||'', e=it.dts[d]||(it.dts[d]={oQty:0,sQty:0,price:null});
                   e.sQty+=(+r.outQty||0); if(e.price==null && r.salePrice!=null) e.price=+r.salePrice; })();
      it.sRows=(it.sRows||0)+1;   // [⑤차이탭] '정산서가 온 품목'인지 판정용 — 수량이 0인 정산행도 온 것으로 본다
      if(it.price==null && r.salePrice!=null) it.price=+r.salePrice;
    });
    /* ★정산서가 아직 안 온 출고의 매출금액 — 마감관리와 같은 방식으로 채운다(2026-07-25 요청).
         · 대상 = 대사키가 정산서에 없는 출고행(= 미정산). 키가 아예 안 서는 행(일자·출고장·품목 중 빈칸)도 포함.
         · 금액 = 출고수량 × saleUnit. saleUnit 은 서버가 selectClosing 과 똑같은 규칙으로 붙여 준다
           (판매단가 이력 APPLY_DT ≤ 납품일자 공통가 최신 → 없으면 상품마스터 SALE_PRICE).
         · 정산서가 온 건은 손대지 않는다 — 그건 실제 '받을 금액'이고 이건 추정이다. 구분은 상태 칸(미정산 뱃지).
       ※ 위 _ohSales 루프가 먼저 돌아 g.sKeys 가 이미 다 차 있으므로 여기서 바로 판정할 수 있다. */
    _ohShip.forEach(function(r){
      var g=pick(r, r.dcNm); g.oRows++; g.oQty+=ssOutQty(r);
      var kk=_ohKey(r); if(kk) g.oKeys[kk]=1;
      var it=item(g, r.itemCd, r.itemNm), q=ssOutQty(r);
      it.oQty+=q;
      (function(){ var d=_ohYmd(r.dlvDt)||'', e=it.dts[d]||(it.dts[d]={oQty:0,sQty:0,price:null});
                   e.oQty+=q; if(e.price==null && r.saleUnit) e.price=+r.saleUnit; })();
      if(!kk || !g.sKeys[kk]){
        var u=(+r.saleUnit||0), amt=q*u;
        g.eQty+=q; g.eAmt+=amt; it.eQty+=q; it.eAmt+=amt;
        if(it.price==null && u) it.price=u;   // 정산단가가 없으면 추정단가라도 보여준다
      }
    });
    // 짝 없는 대사키 집계 — oOnly=보냈는데 청구 안 됨(미정산) / sOnly=보낸 적 없는데 청구됨(출고미상)
    ord.forEach(function(k){
      var g=m[k];
      Object.keys(g.sKeys).forEach(function(x){ if(!g.oKeys[x]) g.sOnly++; });
      Object.keys(g.oKeys).forEach(function(x){ if(!g.sKeys[x]) g.oOnly++; });
    });
    return ord.sort(function(a,b){ return a.localeCompare(b,'ko'); }).map(function(k){ return m[k]; });
  }
  function _ohDateFmt(d){ d=''+(d==null?'':d); return d.length===8 ? d.slice(0,4)+'-'+d.slice(4,6)+'-'+d.slice(6,8) : d; }
  /* 일자(납품일자 DLV_DT) → 출고장 로 접어 담기 — ①탭 '일자별' 구획 소스.
       _ohRoll 과 같은 규칙(대사키 date|dc|item 이 이미 날짜 포함)이라 날짜로 한 겹 더 나눠도 미정산/출고미상이 일관.
       ※ 납품일자 없는 행(키없음)은 날짜 배치가 안 되므로 이 구획에서 빠진다 → 일자합 총합 ≤ 총합계(정상). */
  function _ohRollByDate(){
    var dm={};
    var pick=function(r0, nm){
      var d=_ohYmd(r0 && r0.dlvDt) || '';
      var k=_ohDcOf(r0)||'(출고장 미지정)';
      if(!dm[d]) dm[d]={ date:d, m:{}, ord:[] };
      var D=dm[d];
      if(!D.m[k]){ D.m[k]={ dc:k, label:k, raw:{}, sRows:0,sQty:0,sAmt:0, oRows:0,oQty:0, eQty:0,eAmt:0, sKeys:{}, oKeys:{}, sOnly:0, oOnly:0 }; D.ord.push(k); }
      if(nm) D.m[k].raw[nm]=1;
      return D.m[k];
    };
    _ohSales.forEach(function(r){ var g=pick(r, r.dcNm); g.sRows++; g.sQty+=(+r.outQty||0); g.sAmt+=(+r.saleAmt||0);
      if(r.trxYn==='Y') g.trx=true; var kk=_ohKey(r); if(kk) g.sKeys[kk]=1; });
    _ohShip.forEach(function(r){ var g=pick(r, r.dcNm); g.oRows++; g.oQty+=ssOutQty(r); var kk=_ohKey(r); if(kk) g.oKeys[kk]=1;
      if(!kk || !g.sKeys[kk]){ var q=ssOutQty(r); g.eQty+=q; g.eAmt+=q*(+r.saleUnit||0); }   // 미정산 = 추정매출(위 _ohRoll 과 같은 규칙)
    });
    var dates=Object.keys(dm).filter(function(d){ return d; }).sort().reverse();   // YYYYMMDD 최근순
    return dates.map(function(d){
      var D=dm[d];
      var kids=D.ord.sort(function(a,b){ return a.localeCompare(b,'ko'); }).map(function(k){
        var g=D.m[k];
        Object.keys(g.sKeys).forEach(function(x){ if(!g.oKeys[x]) g.sOnly++; });
        Object.keys(g.oKeys).forEach(function(x){ if(!g.sKeys[x]) g.oOnly++; });
        return g;
      });
      var tot={ oRows:0,oQty:0,sRows:0,sQty:0,sAmt:0,eQty:0,eAmt:0,sOnly:0,oOnly:0, tQty:0, tRows:0 };
      kids.forEach(function(g){ tot.oRows+=g.oRows; tot.oQty+=g.oQty; tot.sRows+=g.sRows; tot.sQty+=g.sQty; tot.sAmt+=g.sAmt; tot.eQty+=g.eQty; tot.eAmt+=g.eAmt; tot.sOnly+=g.sOnly; tot.oOnly+=g.oOnly;
        if(g.trx){ tot.tQty+=g.sQty; tot.tRows+=g.sRows; } });
      /* ★직접판매(판매전표 · 대상·토더·동원홈푸드 발주 등록)는 정산서도 발주현황표 출고도 오지 않는다(2026-10-31 사용자 「정산서가 안 옴 — 직접판매도 마찬가지」).
           날짜 합계의 수량차이·상태는 그 몫을 뺀 나머지(정산서 ↔ 출고)로만 재고, 그 날이 전부 직접판매면 상태를 「전표」로 — 종전엔 날짜 줄이 「−2,550 · 출고내역 없음」(빨강)으로 떠 어긋난 것처럼 보였다. */
      tot.trx = kids.length>0 && kids.every(function(g){ return !!g.trx; });
      return { date:d, kids:kids, tot:tot };
    });
  }
  // 발주번호+항번 → 상대편 행 (상세 2탭의 대사 열). a=정산금액(정산서 인덱스일 때만 값이 있다)
  function _ohIndex(rows, qtyField){
    // qtyField = 필드명 문자열 또는 함수(행→수량) — 출고 쪽은 ssOutQty(라벨수량) 함수를 넘긴다(2026-09-01)
    var get=(typeof qtyField==='function') ? qtyField : function(r){ return +r[qtyField]||0; };
    var m={}; rows.forEach(function(r){
      var k=_ohKey(r); if(!k) return;
      var e=m[k] || (m[k]={n:0,q:0,a:0,r:r});
      e.n++; e.q+=get(r); e.a+=(+r.saleAmt||0);
    });
    return m;
  }
  /* 출고장 ▸ 사업장 ▸ 출고원본행 3단 — ③탭 전용. 출고수량만 다루고 금액은 얹지 않는다.
       ★사업장별 정산금액은 만들지 않는다(2026-07-22 사용자 확정).
         정산서는 '발주' 단위, 출고는 '발주 × 사업장' 단위라 1:N —
         실측 572행이 발주번호+항번 352개(정산서는 105행=105키 1:1).
         정산서에 사업장 칸이 없으니 사업장으로 쪼개면 어떤 방식이든 추정이 된다.
         → 금액은 ①②(출고장·품목 단위)에서만 보고, 여기서는 '대사 상태'만 사실로 표시. */
  function _ohRollBiz(){
    var idx=_ohIndex(_ohSales,'outQty'), m={}, ord=[];
    _ohShip.forEach(function(r){
      var dk=_ohDcOf(r)||'(출고장 미지정)';
      var g=m[dk]; if(!g){ g=m[dk]={ dc:dk, label:dk, oRows:0, oQty:0, hit:0, noKey:0, unpaid:0, bizOrd:[], biz:{} }; ord.push(dk); }
      var bnm=(''+(r.bizNm||'')).trim()||'(사업장 미지정)', bk=(''+(r.bizCd||''))+'|'+bnm;
      var b=g.biz[bk]; if(!b){ b=g.biz[bk]={ key:bk, bizCd:r.bizCd||'', bizNm:bnm, rows:[], oQty:0, hit:0, noKey:0, unpaid:0 }; g.bizOrd.push(bk); }
      var k=_ohKey(r), hit=k?!!idx[k]:false, oq=ssOutQty(r);
      b.rows.push({ r:r, hit:hit, k:k });
      b.oQty+=oq; g.oQty+=oq; g.oRows++;
      if(hit){ b.hit++; g.hit++; } else if(!k){ b.noKey++; g.noKey++; } else { b.unpaid++; g.unpaid++; }
    });
    ord.sort(function(a,b){ return a.localeCompare(b,'ko'); });
    ord.forEach(function(k){ m[k].bizOrd.sort(function(a,b){ return m[k].biz[a].bizNm.localeCompare(m[k].biz[b].bizNm,'ko'); }); });
    return ord.map(function(k){ return m[k]; });
  }
  
  // 대사 상태 요약 — 건수만(금액 아님). noKey 는 세 칸 중 하나가 빈 이상행(실측 0건)
  function _ohStat(o){
    return (o.hit  ? ' <span style="font-weight:700;color:#137a6c">대사 '+o.hit+'</span>' : '')
         + (o.unpaid ? ' <span style="font-weight:700;color:#c0392b">· 미정산 '+o.unpaid+'</span>' : '')
         + (o.noKey  ? ' <span style="font-weight:600;color:#9aa7b3">· 키없음 '+o.noKey+'</span>' : '');
  }

  /* 탭별 원천 — 요약줄 맨 앞에 칩으로 붙인다(전용 줄을 두면 상단이 무거워짐. 자세한 건 탭 버튼 hover).
     ①②는 정산서 기준이 아니라 양쪽 합집합이다(한쪽만 있어도 줄이 생겨야 '정산 미도착'을 잡는다). */
  var OH_DESC={ dc:'정산서 ∪ 출고내역', item:'정산서 ∪ 출고내역 · 품목축', gap:'정산서 온 품목 · 수량 불일치만', ship:'출고내역 · 사업장축', settle:'정산서 단독' };
  function _ohSrcChip(){
    return '<span style="display:inline-block;padding:1px 8px;margin-right:6px;border-radius:999px;background:#eaf3f1;color:#137a6c;font-size:11.5px;font-weight:700"'
      + ' title="이 탭이 어느 표에서 줄을 가져오는지. 자세한 설명은 탭 이름에 마우스를 올려 보세요.">'+(OH_DESC[_ohTab]||'')+'</span>';
  }
  /* 같은 대사키에 '단가가 다른 정산서 행'이 섞였는지 감지 (2026-07-25 요청).
       대사키는 납품일자+출고장+품목이라 그 안에 발주가 여러 건 들어올 수 있다. 발주별 단가가 같으면
       마감의 사업장별 안분(출고수량 비율)이 발주 단위로 나눈 것과 똑같아서 문제가 없다.
       단가가 다른 순간부터 안분이 틀어지므로, 그 조건이 생기면 알려만 준다.
       ※ 2026-07 실측 = 0건. 발주키로 대사를 바꾸는 대신 이 감지를 두기로 확정
         (발주번호는 출고 자료의 10%가 비어 있어 대사키로 쓰면 매칭률이 88%→82%로 떨어진다). */
  function _ohPriceMix(){
    var m={}, hit=[], amt=0;
    _ohSales.forEach(function(r){
      var k=_ohKey(r); if(!k) return;
      var e=m[k] || (m[k]={ p:{}, amt:0, r:r });
      e.p[''+(+r.salePrice||0)]=1; e.amt+=(+r.saleAmt||0);
    });
    Object.keys(m).forEach(function(k){
      var e=m[k]; if(Object.keys(e.p).length<2) return;
      hit.push({ k:k, r:e.r, amt:e.amt, prices:Object.keys(e.p) }); amt+=e.amt;
    });
    hit.sort(function(a,b){ return b.amt-a.amt; });
    return { n:hit.length, amt:amt, list:hit };
  }
  function _ohMixNote(){
    var x=_ohPriceMix(); if(!x.n) return '';
    var tip='같은 대사키(납품일자+출고장+품목)에 단가가 서로 다른 정산서 행이 섞였습니다.\n'
      +'이 경우 매출마감의 사업장별 안분(출고수량 비율)이 발주 단위로 나눈 값과 달라집니다.\n'
      +'총액·출고장별 금액은 영향이 없고, 사업장별 배분만 어긋납니다.\n\n금액 큰 순:\n';
    x.list.slice(0,5).forEach(function(o){
      var p=o.k.split('|');
      tip += '· '+_ohDateFmt(p[0])+' '+p[1]+' '+(o.r.itemNm||p[2])+' — 단가 '+o.prices.join(' / ')+' · '+_cnum(o.amt)+'원\n';
    });
    if(x.n>5) tip += '… 외 '+(x.n-5)+'건';
    return ' · <span style="color:#c47f17;font-weight:700" title="'+_cesc(tip)+'">⚠ 키당 단가 혼재 '+x.n+'건 · '+_cnum(x.amt)+'원</span>';
  }
  function ohRender(){
    var wrap=document.getElementById('ohWrap'), sum=document.getElementById('ohSum'), pg=document.getElementById('ohPager');
    if(!wrap) return;
    // ⊟ 전체 접기 — 그룹이 있는 탭에서만. ④(settle)도 출고장별 묶음이 생겼으므로 포함(2026-07-22)
    //   빠뜨리면 그룹은 접힌 채인데 펼칠 수단이 없어진다
    // 접기 버튼은 트리가 있는 탭에서만 — ①(1단만)·⑤(평면 목록)에는 접을 것이 없다
    var btn=document.getElementById('ohAllBtn'); if(btn) btn.style.display=(_ohTab==='dc'||_ohTab==='gap')?'none':'';
    _ohUpdAllBtn();   // 라벨(접기/펼치기)이 현재 상태와 어긋나지 않게 매 렌더마다 맞춘다
    if(!_ohSales.length && !_ohShip.length){
      sum.innerHTML=_ohSrcChip()+'조회된 자료가 없습니다. (정산 엑셀 저장분·발주현황표 출고 모두 없음)';
      wrap.innerHTML=_ohHintHtml||''; wrap._lz=null; if(pg) pg.innerHTML=''; return;   // 남아있던 '더 붙일 행'도 함께 버린다
    }
    /* sQ/sA = 정산수량·정산금액(직접판매 포함).
       tQ/tA = 그중 직접판매(전표)분. 수량차이는 대사 대상만 봐야 하므로 sQ 에서 tQ 를 뺀 값으로 잰다
       — 안 그러면 전표를 넣는 순간 없던 '수량차이'가 생긴 것처럼 보인다(2026-07-25). */
    var sQ=0,sA=0,oQ=0,noKey=0,tQ=0,tA=0,tRows=0;
    _ohSales.forEach(function(r){
      sQ+=(+r.outQty||0); sA+=(+r.saleAmt||0);
      if(r.trxYn==='Y'){ tQ+=(+r.outQty||0); tA+=(+r.saleAmt||0); tRows++; }
    });
    _ohShip.forEach(function(r){ oQ+=ssOutQty(r); if(!_ohKey(r)) noKey++; });
    var gapQ = (sQ - tQ) - oQ;   // 대사용 수량차이 = 정산 − 출고 (2026-08-02 확정). 직접판매는 빼고 잰다
    var G=_ohRoll();
    var eA=0; G.forEach(function(g){ eA+=(+g.eAmt||0); });   // 정산서 안 온 출고의 추정매출 합
    sum.innerHTML=_ohSrcChip()+'출고장 <b>'+G.length+'</b>곳 · 출고내역 <b>'+_ohShip.length.toLocaleString()+'</b>행/<b>'+_ohQ(oQ)+'</b>'
      +' · 정산 <b>'+_ohSales.length.toLocaleString()+'</b>행/<b>'+_ohQ(sQ)+'</b>'
      +' · <span style="color:#137a6c">정산금액 <b>'+_cnum(sA+eA)+'</b></span> '+_ohVatTxt(sA+eA)
      +(eA?' <span style="color:#a85700" title="정산서가 아직 안 온 출고를 판매단가(마감관리와 같은 규칙)로 채운 금액입니다.">(정산 '+_cnum(sA)+' + 추정 '+_cnum(eA)+')</span>':'')
      +(tRows ? ' · <span style="color:#1a73c7;font-weight:700" title="판매등록 전표 + 발주 등록(대상·토더·동원홈푸드)으로 들어온 매출(2026-10-31). 출고장 대사 대상이 아니라 수량차이 계산에서 빠집니다.">직접판매 '+tRows.toLocaleString()+'행/'+_cnum(tA)+'</span>' : '')
      +(Math.abs(gapQ)>1e-6 ? ' · <span class="oh-gap">수량차이 '+_ohQ(gapQ)+'</span>' : ' · <span class="oh-ok">수량 일치</span>')
      // 짝 없는 대사키 — 수량이 상쇄돼 '일치'로 보일 수 있으므로 건수를 따로 띄운다
      +(function(){ var so=0,oo=0; G.forEach(function(g){ so+=g.sOnly; oo+=g.oOnly; });
          return (oo?' · <span style="color:#c0392b;font-weight:700" title="보냈는데 정산서에 없는 품목(청구 누락 후보)">미정산 '+oo+'품목</span>':'')
               + (so?' · <span style="color:#a85700;font-weight:700" title="정산서에는 있는데 출고내역에 없는 품목">출고미상 '+so+'품목</span>':'')
               + ((!oo&&!so&&_ohSales.length&&_ohShip.length)?' · <span class="oh-ok">품목 전건 대사</span>':''); })()
      +(noKey ? ' · <span style="color:#c47f17;font-weight:700" title="납기일자·출고장·품목코드 중 빈 칸이 있어 대사키가 서지 않는 출고행입니다.">키 없는 출고 '+noKey.toLocaleString()+'행</span>' : '')
      +(!_ohShip.length && _ohSales.length ? ' · <span style="color:#c47f17;font-weight:700">이 기간 출고내역(발주현황표) 자료가 없습니다</span>' : '')
      +(_ohBizQ ? ' · <span style="color:#1a73c7;font-weight:700" title="사업장코드·사업장명은 발주현황표(출고내역)에만 있습니다. 정산서에는 사업장 칸이 없어, 사업장으로 찾은 줄은 출고내역만 나오고 정산 쪽은 비어 보입니다(금액은 추정).">🔎 사업장으로 찾음 '+_ohBizQ.toLocaleString()+'행 (출고내역만)</span>' : '')
      +(_ohCustQ ? ' · <span style="color:#1a73c7;font-weight:700" title="직접판매(판매전표·발주 등록)의 묶음 이름(대상·토더·동원홈푸드·전표)이나 거래처코드·거래처명으로 찾은 줄입니다. 거래처별 매출은 「출고장 ▸ 사업장」 탭 아래 직접판매 묶음에서 봅니다.">🔎 직접판매 묶음·거래처로 찾음 '+_ohCustQ.toLocaleString()+'행</span>' : '')
      +_ohMixNote();
    if(_ohTab==='dc')          _ohRenderDc(G, wrap, oQ, sQ, sA);
    else if(_ohTab==='item')   _ohRenderItem(G, wrap, oQ, sQ, sA);
    else if(_ohTab==='gap')    _ohRenderGap(G, wrap);
    else if(_ohTab==='settle') _ohRenderSettle(wrap, sQ, sA);
    else                       _ohRenderShip(wrap, oQ);
  }

  /* ⑤ 수량차이 품목 (2026-07-27 요청) — "정산서 온 것 기준으로, 출고수량과 정산수량이 다른 품목".
       ①②의 트리에 필터를 걸면 소계가 필터 전/후로 갈려 읽기 나빠지므로, 별도 탭에 평면 목록으로 뽑는다.
       ★대상 기준 = <정산서에 온 품목>(it.sRows>0). "정산서 온 것만 대사" (2026-07-27 사용자 확정).
         · 정산서에 아예 없는 품목은 대사 대상이 아니다 → 목록에 넣지 않는다.
           (그건 '차이'가 아니라 청구가 안 된 것 = 미정산. ①탭 상태 칸에서 본다.)
         · 다만 몇 건이 그렇게 빠졌는지는 총합계 줄에 숫자로만 알려 준다 — 조용히 빠지면 다 본 줄 알기 때문.
       정렬 = 차이 절대값 큰 순. 부호로 방향을 구분한다.
         · +  출고 > 정산 = 보냈는데 청구가 덜 됐다(청구 누락 후보)
         · −  정산 > 출고 = 청구가 더 됐다(과청구·출고기록 누락 후보)                          */
  /* ★[미정산 같이 보기] (2026-07-28 요청) — 기본은 끔.
       켜면 <정산서에 없는 품목>(=미정산)까지 같은 표에 회색·호박색으로 섞어 보여 준다.
       · 이때는 **정산서가 통째로 안 온 출고장**까지 훑는다 — 미정산은 거기 몰려 있기 때문이다.
       · 미정산 줄은 '차이'가 아니므로 (정산 많음 · 출고 많음) 건수에는 넣지 않는다. 따로 센다.
       · 제외 건수(skipNB)는 켜고 끄고에 상관없이 **항상 전체 기준**으로 센다 — 안 그러면 같은 화면에서
         숫자가 오락가락한다(종전엔 정산서 온 출고장 안에서만 세어 실제보다 적게 나왔다). */
  var _ohGapNB=false;
  function ohGapNB(){ _ohGapNB=!_ohGapNB; ohRender(); }
  /* ②탭 [일자별로 나누기] (2026-08-02 요청) — 기본 끔(종전 화면 = 품목 단위 집계 유지) */
  var _ohItemByDate=false;
  function ohItemByDate(){ _ohItemByDate=!_ohItemByDate; ohRender(); }

  function _ohRenderGap(G, wrap){
    /* ★수량차이 = <정산수량 − 출고수량> (2026-07-27 사용자 확정). 정산서 기준 탭이라 정산서를 앞에 둔다.
         ①②③탭은 반대(출고−정산)라 부호가 뒤집혀 보인다 — 이 탭은 정산서 기준이라는 뜻이므로 헷갈리지 않게
         컬럼도 '정산수량 → 출고수량' 순으로 놓고, 머리글·툴팁에 계산식을 적어 둔다.
           +  정산 > 출고 = 청구가 더 됐다(과청구·출고기록 누락 후보)
           −  출고 > 정산 = 보냈는데 청구가 덜 됐다(청구 누락 후보) */
    var rows=[], tO=0, tS=0, sMore=0, oMore=0, skipNB=0, dcN=0, nbN=0;
    G.forEach(function(g){
      if(g.trx) return;                                           // 직접판매는 판매가 곧 출고 — 정산−출고 차이 대상이 아니다(2026-12-01)
      var hasS=(g.sRows>0);                                        // 이 출고장에 정산서가 왔는가
      if(hasS) dcN++;
      g.itemOrd.forEach(function(k){
        var it=g.items[k];
        var d=(+it.sQty||0)-(+it.oQty||0);                         // 정산수량 − 출고수량
        if(Math.abs(d)<=0.0001) return;                            // 수량이 맞는 품목 제외
        if(!(it.sRows>0)){                                         // 정산서에 없는 품목 = 미정산(대사 대상 아님)
          skipNB++;                                                //   전체 기준으로 항상 센다
          if(!_ohGapNB) return;                                    //   [미정산 같이 보기] 꺼져 있으면 여기까지
          nbN++;
          rows.push({ dc:g.label, it:it, d:d, nb:true });
          tO+=(+it.oQty||0); tS+=(+it.sQty||0);
          return;
        }
        if(!hasS) return;                                          // 방어 — 정산행이 있으면 hasS 가 참이어야 한다
        rows.push({ dc:g.label, it:it, d:d });
        tO+=(+it.oQty||0); tS+=(+it.sQty||0);
        if(d>0) sMore++; else oMore++;
      });
    });
    /* [통합해서 본 것도 표시] 총합계(전체) → 출고장별 소계 → 그 출고장의 차이 품목.
         차이가 큰 출고장부터, 그 안에서도 차이가 큰 품목부터 나온다. */
    var gm={}, gs=[];
    rows.forEach(function(r){
      var e=gm[r.dc];
      if(!e){ e=gm[r.dc]={ dc:r.dc, its:[], oQty:0, sQty:0, d:0, nb:0 }; gs.push(e); }
      e.its.push(r); e.oQty+=(+r.it.oQty||0); e.sQty+=(+r.it.sQty||0); e.d+=r.d;
      if(r.nb) e.nb++;
    });
    gs.forEach(function(e){ e.its.sort(function(a,b){ return Math.abs(b.d)-Math.abs(a.d); }); });
    gs.sort(function(a,b){ return Math.abs(b.d)-Math.abs(a.d) || String(a.dc).localeCompare(String(b.dc),'ko'); });
    /* 품목 줄을 누르면 그 아래에 <출고 원본행>을 펼친다(다시 누르면 접힘) — 눈으로 대사하기 위한 것.
         같은 주문번호(JUMUN_NO)가 출고일자 두 곳에 걸쳐 있으면 재저장 후보라 배지로 표시한다.
         출고 조회가 이미 ordNo·jumunNo·zone·inwh·bizCd·srcFile 을 주므로 서버 변경 없이 만들 수 있다. */
    var list=[];
    gs.forEach(function(e){
      list.push({ t:'g', e:e });
      e.its.forEach(function(r){
        var key='gq:'+r.dc+'|'+r.it.itemCd;
        var col=_ohIsCol2(key, true);
        list.push({ t:'it', r:r, key:key, col:col });
        if(col) return;
        // 정산서 원본행 먼저 — 납기일자(DLV_DT)·출고일자(OUT_DT)를 보여 출고 쪽 날짜와 나란히 대사한다(2026-07-27 요청)
        var sraw=_ohSales.filter(function(x){ return (_ohDcOf(x)||'(출고장 미지정)')===r.dc && (''+(x.itemCd||''))===r.it.itemCd; });
        sraw.sort(function(a,b){ return String(a.dlvDt||'').localeCompare(String(b.dlvDt||'')) || String(a.ordNo||'').localeCompare(String(b.ordNo||'')); });
        sraw.forEach(function(x){ list.push({ t:'sraw', x:x }); });
        var raw=_ohShip.filter(function(x){ return (_ohDcOf(x)||'(출고장 미지정)')===r.dc && (''+(x.itemCd||''))===r.it.itemCd; });
        raw.sort(function(a,b){ return String(a.shpoutDt||'').localeCompare(String(b.shpoutDt||'')) || String(a.zone||'').localeCompare(String(b.zone||'')); });
        var jm={};   // 주문번호별 출고일자 집합 — 2개 이상이면 재저장 후보
        raw.forEach(function(x){ var j=(''+(x.jumunNo||'')).trim(); if(!j) return; (jm[j]=jm[j]||{})[(''+(x.shpoutDt||''))]=1; });
        raw.forEach(function(x){
          var j=(''+(x.jumunNo||'')).trim();
          list.push({ t:'raw', x:x, dup:!!(j && Object.keys(jm[j]||{}).length>1) });
        });
        if(!raw.length) list.push({ t:'none' });
      });
    });

    var RED='color:#c0392b;font-weight:800';
    var h='<table class="logi-tb"><thead><tr><th>출고장</th><th>품목코드</th><th>품목명</th>'
        +'<th style="text-align:right">정산수량</th><th style="text-align:right">출고수량</th>'
        +'<th style="text-align:right" title="정산수량 − 출고수량&#10;+ 정산이 많음 = 청구가 더 됨(과청구·출고기록 누락 후보)&#10;− 출고가 많음 = 보냈는데 청구가 덜 됨(청구 누락 후보)">수량차이<br><span style="font-weight:400;font-size:10.5px">정산−출고</span></th>'
        +'<th style="text-align:right">판매단가</th>'
        +'<th style="text-align:right" title="정산서 금액 + 정산서가 안 온 출고의 추정매출(판매단가).">정산금액</th></tr></thead><tbody>';
    /* [미정산 같이 보기] 스위치 — 합계줄 안에 둔다(표 밖에 두면 페이저가 다시 그릴 때 사라진다) */
    var nbBtn = '<span onclick="ohGapNB()" title="'
      + (_ohGapNB ? '미정산 품목을 숨기고 수량차이만 봅니다'
                  : '정산서에 없는 품목(미정산)까지 같은 표에 섞어 봅니다 — 정산서가 아예 안 온 출고장도 포함')
      + '" style="cursor:pointer;user-select:none;font-weight:700;font-size:11.5px;'
      + 'border:1px solid rgba(255,255,255,.55);border-radius:6px;padding:1px 8px;margin-left:8px;'
      + (_ohGapNB ? 'background:#ffe9c9;color:#7a4b0a' : 'color:#ffe9c9') + '">'
      + (_ohGapNB ? '☑' : '☐') + ' 미정산 같이 보기'+(skipNB?(' '+skipNB+'건'):'')+'</span>';
    h+='<tr class="close-total"><td colspan="3">■ 차이 품목 '+(rows.length-nbN).toLocaleString()+'건'
      +((rows.length-nbN)?(' <span style="font-weight:600">(정산 많음 '+sMore+' · 출고 많음 '+oMore+' · 출고장 '+gs.length+'곳)</span>'):'')
      +(nbN?(' <span style="font-weight:700;font-size:11.5px;color:#ffe9c9">+ 미정산 '+nbN+'건</span>'):'')
      +' <span style="font-weight:600;font-size:11.5px">— 정산서 온 출고장 '+dcN+'곳'+(_ohGapNB?'':' · 정산서에 있는 품목만 대사')+'</span>'
      + nbBtn
      +(skipNB && !_ohGapNB ?('<br><span style="font-weight:600;font-size:11.5px;color:#ffe9c9">※ 정산서에 없는 품목 '+skipNB+'건은 대사 대상이 아니라 제외 — 위 [미정산 같이 보기] 또는 ①탭 상태 칸의 <b>미정산</b>에서 확인</span>'):'')
      +'</td>'
      +'<td style="text-align:right">'+_ohQ(tS)+'</td><td style="text-align:right">'+_ohQ(tO)+'</td>'
      +'<td style="text-align:right">'+_ohQ(tS-tO)+'</td><td></td><td></td></tr>';
    if(!rows.length){
      _ohMount(wrap, h+_ohEmptyRow(8, (dcN ? '수량이 어긋난 품목이 없습니다' : '이 기간 정산서 자료가 없습니다'),
        (dcN
          ? '정산서가 온 출고장 <b>'+dcN+'곳</b>에서 정산서에 있는 품목은 <b>출고수량과 정산수량이 모두 일치</b>합니다.'
            +(skipNB?('<br>정산서에 없는 품목 <b>'+skipNB+'건</b>은 대사 대상이 아니라 제외했습니다 — 위 <b>[미정산 같이 보기]</b>를 누르면 여기 같이 나옵니다(①탭 <b>미정산</b>과 같은 것).'):'')
          : '비교할 정산서가 없어 차이를 낼 수 없습니다.<br>정산 엑셀을 올린 뒤 다시 조회하거나, 정산서가 안 온 건은 ①탭 상태 칸에서 <b>미정산</b>으로 확인하세요.')), [], _ohIdent);
      return;
    }
    // 출고장 소계(통합) 줄 — 빨간색은 품목 줄에만 쓴다(2026-07-27 요청). 소계는 기본 색.
    var gRow=function(e){
      var up=e.d>0;
      return '<tr class="close-grp" style="cursor:default"><td colspan="3">🏭 '+_cesc(e.dc)
        +' <span style="font-weight:600;color:#5a6b7a">(차이 '+(e.its.length-e.nb)+'품목'
        +(e.nb?(' · <span style="color:#c47f17">미정산 '+e.nb+'품목</span>'):'')+')</span></td>'
        +'<td style="text-align:right">'+_ohQ(e.sQty)+'</td><td style="text-align:right">'+_ohQ(e.oQty)+'</td>'
        +'<td style="text-align:right">'+(up?'+':'')+_ohQ(e.d)+'</td><td></td><td></td></tr>';
    };
    // 품목 줄 — 여기만 빨간색. 누르면 아래에 출고 원본행이 펼쳐진다.
    var itRow=function(r, key, col){
      var it=r.it, up=r.d>0;
      /* ★미정산 줄은 **빨강이 아니라 호박색**으로 — '수량이 어긋난 것'과 '아직 청구가 안 된 것'은
           성격이 달라 같은 빨강으로 두면 대사할 것이 뒤섞여 보인다(2026-07-28). */
      var nb=!!r.nb, CLR=nb?'color:#c47f17;font-weight:700':RED;
      // ★펼치기/접기는 <화살표를 눌렀을 때만> 동작한다(2026-07-27 요청) — 줄 전체 클릭은 쓰지 않는다.
      //   품목명·수치를 마우스로 긁어 복사할 때 표가 접히거나 펼쳐지는 것을 막기 위한 것.
      return '<tr'+(nb?' style="background:#fffaf1"':'')+' title="'
        + (nb?'정산서에 이 품목이 없습니다 — 아직 청구가 안 된 것(미정산). 수량차이가 아닙니다'
            : up?'정산이 출고보다 많음 — 과청구·출고기록 누락 여부 확인':'출고가 정산보다 많음 — 청구 누락 여부 확인')+'">'
        + '<td class="txt-l" style="color:#8a95a1">'+_cesc(r.dc)+'</td>'
        + '<td style="'+CLR+'">'
        +   '<span onclick="event.stopPropagation();ohGrp(\''+encodeURIComponent(key)+'\')"'
        +   ' title="'+(col?'출고 원본행 펼치기':'출고 원본행 접기')+'"'
        +   ' style="'+(nb?'color:#c47f17':'color:#c0392b')+';cursor:pointer;display:inline-block;width:20px;text-align:center;'
        +   'user-select:none;-webkit-user-select:none">'+(col?'▶':'▼')+'</span> '
        +   _cesc(it.itemCd)+'</td>'
        // '펼치기/접기' 글자 배지는 제거(2026-07-27 요청) — 줄을 클릭하면 되고, 상태는 왼쪽 캐럿(▶/▼)으로 보인다
        + '<td class="txt-l" style="'+CLR+'">'
        +   (nb?'<span style="font-size:10.5px;border:1px solid #e3c08a;background:#fdf5e6;color:#7a4b0a;'
        +       'border-radius:9px;padding:1px 6px;margin-right:5px;font-weight:700">미정산</span> ':'')
        +   _cesc(it.itemNm)+'</td>'
        + '<td style="text-align:right">'+_ohQ(it.sQty)+'</td>'
        + '<td style="text-align:right">'+_ohQ(it.oQty)+'</td>'
        + '<td style="text-align:right;'+CLR+'">'+(up?'+':'')+_ohQ(r.d)+'</td>'
        + '<td style="text-align:right">'+(it.price==null?'':_cnum(it.price))+'</td>'
        + _ohAmtCell(it)+'</tr>';
    };
    /* 정산서 원본행.
         ★대사는 <납품일자>만 비교한다(2026-07-27 사용자 확정). 출고일자는 정산서(출고장이 적어 준 값)와
           우리 출고자료가 서로 다를 수 있다 — 특히 2026-07-28 이전 업로드분은 김해·제주에 '납기 2일 전'
           규칙이 적용돼 있었다(2026-07-29 폐지). 그래서 출고일자는 참고로만 회색·괄호로 두고,
           '날짜 다름' 같은 경고 표시는 붙이지 않는다(정상을 오류로 보이게 하므로).
         수량은 <정산수량 칸>에 놓아(출고행은 출고수량 칸) 어느 쪽 자료인지 위치로 구분된다.
         ※ 정산서에는 사업장·주문번호 칸이 없다(출고 자료에만 있음). */
    var srawRow=function(x){
      var ord=(''+(x.ordNo||'')).trim();
      return '<tr style="background:#f4fbf8">'
        + '<td></td>'
        + '<td colspan="2" class="txt-l" style="padding-left:26px;color:#137a6c;font-size:12.5px">'
        //   출고일자도 읽히게 진하게 둔다(2026-07-27) — 대사 기준은 아니지만 날짜 확인에 자주 본다.
        +   '↳ <b>정산서</b> · 납품일자 <b>'+_cesc(_ohDateFmt(x.dlvDt))+'</b>'
        +   ' <span style="color:#5a6b7a">(출고일자 <b>'+_cesc(_ohDateFmt(x.outDt))+'</b>)</span>'
        + '</td>'
        + '<td style="text-align:right;color:#137a6c;font-weight:700">'+_ohQ(x.outQty)+'</td>'
        + '<td></td>'
        + '<td colspan="3" class="txt-l" style="color:#9aa7b3;font-size:11.5px">'
        +   '발주 '+(ord?_cesc(ord):'<span style="color:#c47f17">없음</span>')
        +   (x.ordItemNo?('-'+_cesc(x.ordItemNo)):'')
        +   (x.ordQty!=null?(' · 발주량 '+_ohQ(x.ordQty)):'')
        +   (x.srcFile?(' · '+_cesc(x.srcFile)):'')
        + '</td></tr>';
    };
    /* 출고 원본행 — 무엇 때문에 차이가 났는지 눈으로 대사하는 줄.
         출고일자·차수 / 입고장·존·사업장 / 수량 / 발주번호·주문번호·원본파일.
         같은 주문번호가 출고일자 두 곳에 있으면 '중복 합산' 배지 — 이게 이중계상의 정체다.
         (날짜를 비교해서 붙이는 게 아니다 — 대사 기준은 납품일자뿐이라 출고일자 차이는 오류가 아니다.) */
    var rawRow=function(x, dup){
      var inwh=(''+(x.inwh||'')).trim(), zone=(''+(x.zone||'')).trim();
      var biz=(''+(x.bizNm||x.bizCd||'')).trim();
      var ord=(''+(x.ordNo||'')).trim(), jum=(''+(x.jumunNo||'')).trim();
      return '<tr style="background:#fcfdfe">'
        + '<td></td>'
        + '<td colspan="2" class="txt-l" style="padding-left:26px;color:#5a6b7a;font-size:12.5px">'
        //   ★대사 기준은 납품일자뿐이다. 출고일자는 참고 — 정산서의 출고일자와 다를 수 있고
        //     (2026-07-28 이전 김해·제주 조기출고 저장분 포함) 그것 자체는 오류가 아니다(회색 괄호로 둔다).
        +   '↳ <b>출고내역</b> · 납품일자 <b>'+_cesc(_ohDateFmt(x.dlvDt))+'</b>'
        +   ' <span style="color:#5a6b7a">(출고일자 <b>'+_cesc(_ohDateFmt(x.shpoutDt))+'</b>'+(x.jobSeq?(' '+x.jobSeq+'차'):'')+')</span>'
        +   (inwh?(' · 입고장 '+_cesc(inwh)):'')+(zone?(' · 존 '+_cesc(zone)):'')+(biz?(' · '+_cesc(biz)):'')
        /* ★배지 문구 주의(2026-07-27) — '재저장 의심'이라고 쓰니 "출고일자가 달라서 오류"로 읽혔다.
             출고일자 차이 자체는 오류가 아니다(대사 기준은 납품일자). 이 배지가 뜻하는 것은
             <같은 주문번호가 서로 다른 배치에 활성으로 남아 출고수량이 두 번 더해졌다>는 것뿐이다.
             그래서 날짜를 가리키지 않는 말('중복 합산')로 바꾸고, 툴팁에 이유를 적는다. */
        +   (dup?' <span title="같은 주문번호가 서로 다른 배치에 활성으로 남아 있어 출고수량이 두 번 더해졌습니다.&#10;'
                 +'※ 출고일자가 다른 것 자체는 오류가 아닙니다(대사 기준은 납품일자). 문제는 같은 주문이 두 번 저장된 것입니다."'
                 +' style="font-size:11px;font-weight:700;color:#c0392b;border:1px solid #f0c9c2;background:#fff7f6;border-radius:4px;padding:0 5px;cursor:help">중복 합산</span>':'')
        + '</td>'
        + '<td></td>'
        + '<td style="text-align:right;color:#37475a">'+_ohQ(ssOutQty(x))+'</td>'
        + '<td colspan="3" class="txt-l" style="color:#9aa7b3;font-size:11.5px">'
        +   '발주 '+(ord?_cesc(ord):'<span style="color:#c47f17">없음</span>')
        +   (x.ordItemNo?('-'+_cesc(x.ordItemNo)):'')
        +   ' · 주문 '+(jum?_cesc(jum):'-')
        +   (x.srcFile?(' · '+_cesc(x.srcFile)):'')
        + '</td></tr>';
    };
    _ohMount(wrap, h, list, function(x){
      return x.t==='g'    ? gRow(x.e)
           : x.t==='it'   ? itRow(x.r, x.key, x.col)
           : x.t==='sraw' ? srawRow(x.x)
           : x.t==='raw'  ? rawRow(x.x, x.dup)
           : '<tr style="background:#fcfdfe"><td></td><td colspan="7" class="txt-l" style="padding-left:26px;color:#9aa7b3;font-size:12px">↳ 이 기간 출고 원본행이 없습니다(정산서만 온 건).</td></tr>';
    });
  }

  // 개별 출고장 상태 뱃지 — ①탭 1·2단 공용
  function _ohStBadge(g){
    /* 직접판매(판매등록 전표)는 출고장 발주현황표와 맞출 대상이 아니다.
       출고내역이 없는 게 정상이라 '출고내역 없음'·'출고미상' 을 띄우면 오해를 부른다(2026-07-25). */
    if(g.trx) return '<span class="badge b-done" title="판매등록 전표 또는 발주 등록(대상·토더·동원홈푸드)으로 들어온 매출입니다.&#10;정산서도 발주현황표 출고도 오지 않는 자료라 대사 대상이 아니고, 수량차이·출고미상이 잡히지 않습니다.">전표</span>';
    var gap=g.oQty-g.sQty, ok=Math.abs(gap)<1e-6;
    // ★수량 합계만 보면 안 된다 — '정산에만 5개 + 출고에만 5개' 가 상쇄돼 차이 0 이 될 수 있다.
    //   짝 없는 대사키가 하나라도 있으면 '일치'로 부르지 않는다.
    var clean = ok && !g.sOnly && !g.oOnly;
    var st = (!g.sRows) ? '<span class="badge b-wait">정산 미도착</span>'
           : (!g.oRows) ? '<span class="badge b-wait">출고내역 없음</span>'
           : (clean ? '<span class="badge b-done">일치</span>' : '<span class="badge b-ship">차이</span>');
    if(g.oOnly) st+=' <span style="color:#c0392b;font-weight:700;font-size:11.5px" title="보냈는데 정산서에 없는 품목 수(납기일자+출고장+품목코드 기준).&#10;청구 누락 후보입니다. ②탭에서 정산수량이 0인 품목을 보세요.">미정산 '+g.oOnly+'</span>';
    if(g.sOnly) st+=' <span style="color:#a85700;font-weight:700;font-size:11.5px" title="정산서에는 있는데 출고내역에 없는 품목 수.&#10;보낸 적 없는데 청구된 건일 수 있으니 확인이 필요합니다. ②탭에서 출고수량이 0인 품목을 보세요.">출고미상 '+g.sOnly+'</span>';
    return st;
  }
  /* 상태 칸(td) — 여기만 클릭하면 ②탭 드릴다운. 줄 전체를 클릭 대상으로 두면
     숫자를 드래그해 확인하려다 실수로 탭이 바뀌어서, 클릭 영역을 이 칸으로 좁혔다(2026-07-22 요청). */
  function _ohStCell(g){
    return '<td class="oh-st" onclick="ohDrill(\''+encodeURIComponent(g.dc)+'\')"'
      + ' title="클릭 → ② 출고장 ▸ 품목 탭에서 '+_cesc(g.label)+'만 펼쳐 어느 품목이 어긋났는지 봅니다">'
      + _ohStBadge(g)+'</td>';
  }
  // 묶음/일자 머리행의 상태칸 — 표시 전용. 클릭 미적용(접기·드릴 모두 없음).
  //   줄 전체가 접기 토글이라, 이 칸 클릭이 접기로 이어지지 않게 stopPropagation 만 건다.
  function _ohStCellGrp(gg){
    return '<td onclick="event.stopPropagation()" style="cursor:default"'
      + ' title="묶음 합계 상태 (이 칸은 클릭·접기 없음)">'
      + _ohStBadge(gg)+'</td>';
  }
  /* 매출금액 = 정산금액(정산서) + 추정매출(정산서가 안 온 출고 × 판매단가).
     둘을 한 칸에 합쳐 보여준다 — 구분은 상태 칸 뱃지(정산 미도착·미정산 N)로 이미 되고 있다(2026-07-25 요청).
     hover 하면 얼마가 확정이고 얼마가 추정인지 나온다. */
  function _ohAmt(o){ return (+o.sAmt||0) + (+o.eAmt||0); }
  function _ohAmtQ(o){ return (+o.sQty||0) + (+o.eQty||0); }   // 평균단가 분모 — 금액이 잡힌 수량만
  function _ohAmtCell(o, bold){
    var s=(+o.sAmt||0), e=(+o.eAmt||0);
    var tip = e ? ('정산서 '+_cnum(s)+' + 추정 '+_cnum(e)+'&#10;추정 = 정산서가 안 온 출고 × 판매단가(마감관리와 같은 단가)')
                : ('정산서 기준 실제 받을 금액');
    return '<td style="text-align:right;'+(bold?'font-weight:800;':'font-weight:700;')+'color:#137a6c" title="'+tip+'">'
      +_cnum(s+e)+(e?' <span style="color:#a85700;font-weight:600;font-size:11px">추정</span>':'')+'</td>';
  }
  /* 직접판매 수량차이 칸 — 판매전표·발주 등록은 그 판매가 곧 출고라 정산−출고로 재지 않는다(2026-12-01 「직접판매는 정산−출고가 아님」) */
  function _ohTrxDash(){ return '<td style="text-align:right;color:#9aa7b3" title="직접판매(판매전표·발주 등록)는 판매가 곧 출고입니다 — 정산−출고로 재지 않습니다">—</td>'; }
  function _ohTrxQty(g){ return g && g.trx ? (+g.sQty||0) : 0; }   // 묶음 안 직접판매 정산수량(빼고 잰다)
  // 숫자 칸 8개(출고건수~정산금액) — ①탭 1·2단 공용
  function _ohDcCells(o){
    var gap=o.sQty-o.oQty, ok=Math.abs(gap)<1e-6, aq=_ohAmtQ(o);
    // 직접판매는 출고 짝이 없는 게 정상 — 수량차이를 숫자로 띄우면 어긋난 것처럼 보인다
    var gapCell = o.trx ? _ohTrxDash() : _ohGapCell(gap);
    return '<td style="text-align:right">'+o.oRows.toLocaleString()+'</td><td style="text-align:right">'+_ohQ(o.oQty)+'</td>'
      +'<td style="text-align:right">'+o.sRows.toLocaleString()+'</td><td style="text-align:right">'+_ohQ(o.sQty)+'</td>'
      +gapCell
      +'<td style="text-align:right">'+(aq?_cnum(_ohAmt(o)/aq):'')+'</td>'
      +_ohAmtCell(o,true);
  }
  /* ① 출고장별 합계 — 대시보드처럼 2단 (2026-07-22 사용자 요청)
       1단 = 물류센터 묶음(CLOSE_DCGROUP: 왜관·김해·광주·제주·오산 → 오산센터. 매출마감과 동일 규칙)
       2단 = 개별 출고장 (정산서·거래처가 출고장별이므로 돈은 여기가 기준 — 클릭하면 ②품목 드릴다운)
       묶음이 실제로 생기는 그룹(2곳 이상)만 머리행을 만들고, 용인·평택처럼 혼자인 곳은 그냥 한 줄.
       접기키 'd:' + 그룹라벨, 기본 = 펼침(개별 출고장·상태가 바로 보이는 게 이 표의 목적이라). */
  /* 검색어가 «사업장·거래처 이름(코드)»로 걸린 줄 — 출고장 이름 뒤에 그 이름을 붙여 왜 나왔는지 보이게
     (2026-12-31 사용자 「우리는 검색이유」 → 「매출내역도 사업장 이름 보이게」). 이 탭은 출고장·날짜 합계라 사업장 칸이 없다.
     품목코드·품목명으로 걸린 줄에는 붙이지 않는다. 표시만 — 수량·금액은 그대로. 열쇠 = 출고장 / 날짜|출고장 */
  var _ohFindQ='';
  function _ohWhyMap(){
    var q=_ohFindQ, m={}; if(!q) return m;
    var has=function(v){ return (''+(v||'')).toLowerCase().indexOf(q)>=0; };
    var add=function(r, nm){ nm=(''+(nm||'')).trim(); if(!nm) return;
      var k=_ohDcOf(r)||'(출고장 미지정)', d=_ohYmd(r.dlvDt)||'';
      (m[k]=m[k]||{})[nm]=1; (m[d+'|'+k]=m[d+'|'+k]||{})[nm]=1; };
    _ohShip.forEach(function(r){ if(has(r.itemCd) || has(r.itemNm) || has(r.prodCd)) return; if(has(r.bizNm) || has(r.bizCd)) add(r, r.bizNm||r.bizCd); });
    _ohSales.forEach(function(r){ if(r.trxYn!=='Y' || has(r.itemCd) || has(r.itemNm)) return; if(has(r.custNm) || has(r.custCd)) add(r, r.custNm||r.custCd); });
    return m;
  }
  function _ohWhyTag(w){
    var a=w ? Object.keys(w) : []; if(!a.length) return '';
    var txt=a.slice(0,2).join(', ')+(a.length>2 ? ' 외 '+(a.length-2)+'곳' : '');
    return ' <span style="color:#b26a00;font-size:11.5px;font-weight:500" title="검색어가 사업장·거래처 이름(코드)에 걸려 나온 줄입니다 — '+_cesc(a.join(', ')).replace(/"/g,'&quot;')+'">🏢 '+_cesc(txt)+'</span>';
  }
  function _ohRenderDc(G, wrap, oQ, sQ, sA){
    var WHY=_ohWhyMap();
    // 출고장 칸 넓히기(2026-07-27) — 머리글(th)은 그대로 두고 자료칸(tbody td)에만 최소폭을 준다.
    //   테이블 클래스 oh-dc 로 이 표만 겨냥한다(.logi-tb 는 다른 표와 공용이라 전역으로 주면 안 된다).
    var h='<table class="logi-tb oh-dc"><thead><tr><th>출고장</th>'
        +'<th style="text-align:right">출고건수</th><th style="text-align:right">출고수량</th>'
        +'<th style="text-align:right">정산행수</th><th style="text-align:right">정산수량</th>'
        +'<th style="text-align:right" title="정산수량 − 출고수량&#10;+ 정산이 많음 = 청구가 더 됨(과청구·출고기록 누락 후보)&#10;− 출고가 많음 = 보냈는데 청구가 덜 됨(청구 누락 후보)">수량차이<br><span style="font-weight:400;font-size:10.5px">정산−출고</span></th><th style="text-align:right">평균단가</th>'
        +'<th style="text-align:right" title="정산서 금액 + 정산서가 안 온 출고의 추정매출(판매단가). 추정이 섞인 줄에는 &quot;추정&quot; 표시가 붙습니다.">정산금액(받을 금액)</th><th>상태</th></tr></thead><tbody>';
    var T={ sAmt:0, eAmt:0, sQty:sQ, eQty:0 };   // 총합계 줄도 개별 줄과 같은 셀 함수를 쓴다
    var tQ2=0;                                    // 직접판매 정산수량 — 총합계 수량차이에서 뺀다
    G.forEach(function(g){ T.sAmt+=(+g.sAmt||0); T.eAmt+=(+g.eAmt||0); T.eQty+=(+g.eQty||0); if(g.trx) tQ2+=(+g.sQty||0); });
    h+='<tr class="close-total"><td>■ 총합계</td>'
      +'<td style="text-align:right">'+_ohShip.length.toLocaleString()+'</td><td style="text-align:right">'+_ohQ(oQ)+'</td>'
      +'<td style="text-align:right">'+_ohSales.length.toLocaleString()+'</td><td style="text-align:right">'+_ohQ(sQ)+'</td>'
      +'<td style="text-align:right" title="정산수량 − 출고수량 (직접판매 '+_ohQ(tQ2)+' 은 빼고 잼)">'+_ohQ((sQ-tQ2)-oQ)+'</td>'
      +'<td style="text-align:right">'+(_ohAmtQ(T)?_cnum(_ohAmt(T)/_ohAmtQ(T)):'')+'</td>'
      +_ohAmtCell(T,true)+'<td></td></tr>';
    // 지역명 → 대시보드 그룹 (KONET_DC_R 로 코드 환원 후 CLOSE_DCGROUP 조회 — 매핑 원천 재사용)
    //   ②③④와 같이 표시행을 배열(R)에 모은다 — 18행씩 자동 스크롤로 붙이려면 행이 낱개로 있어야 한다
    var R=[], GM={}, GL=[];
    G.forEach(function(g){
      var lbl = _ohDcGrp(g.dc);
      // eQty/eAmt(추정분)도 반드시 같이 더한다 — 빠뜨리면 묶음 머리행만 정산분으로 표시돼 하위 합과 안 맞는다
      var gg=GM[lbl]; if(!gg){ gg=GM[lbl]={ label:lbl, kids:[], oRows:0, oQty:0, sRows:0, sQty:0, sAmt:0, eQty:0, eAmt:0, sOnly:0, oOnly:0 }; GL.push(gg); }
      gg.kids.push(g); gg.oRows+=g.oRows; gg.oQty+=g.oQty; gg.sRows+=g.sRows; gg.sQty+=g.sQty; gg.sAmt+=g.sAmt;
      gg.eQty+=(+g.eQty||0); gg.eAmt+=(+g.eAmt||0); gg.sOnly+=g.sOnly; gg.oOnly+=g.oOnly;
      if(g.trx) gg.trx=true;   // 묶음 머리행도 '전표' 로 — 하위가 직접판매면 대사 대상이 아니다
    });
    GL.sort(function(a,b){ return a.label.localeCompare(b.label,'ko'); });
    // 줄 전체가 아니라 '상태' 칸을 눌렀을 때만 ②탭으로 이동한다(2026-07-22 요청) — 실수 이동 방지
    var kidRow=function(g, indent){
      return '<tr title="원표기: '+_cesc(Object.keys(g.raw).join(' / '))+'">'
        +'<td class="txt-l"'+(indent?' style="padding-left:26px"':'')+'><b>'+_cesc(_ohDcLabel(g))+'</b>'+ohDcFixBtn(g)+_ohWhyTag(WHY[g.dc])+'</td>'
        +_ohDcCells(g)+_ohStCell(g)+'</tr>';
    };
    GL.forEach(function(gg){
      if(gg.kids.length<2){ R.push(kidRow(gg.kids[0], false)); return; }   // 혼자인 곳은 묶음 머리 없이 한 줄
      var col=_ohIsCol2('d:'+gg.label, false);   // 기본 펼침
      // 묶음 머리행은 클릭=접기/펼치기. 상태 칸은 그 자체가 클릭 대상이 아니므로 뱃지만 표시
      R.push('<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent('d:'+gg.label)+'\')" title="클릭 → 소속 출고장 '+gg.kids.length+'곳 접기/펼치기">'
        +'<td><span class="ccar">'+(col?'▶':'▼')+'</span> 🗂️ '+_cesc(gg.label)
        +' <span style="font-weight:600;color:#5a6b7a">('+gg.kids.length+'곳)</span></td>'
        +_ohDcCells(gg)+_ohStCellGrp(gg)+'</tr>');
      if(!col) gg.kids.forEach(function(g){ R.push(kidRow(g, true)); });
    });
    // ── 일자별 (최근순) 구획 — 원래 기간합(위) 다음에 배치. 기본 접힘, 캐럿으로 펼치기(2026-07-24 요청)
    //     날짜 머리행 = 접기/펼치기(캐럿). 상태 칸은 클릭 미적용(_ohStCellGrp). 개별 출고장은 드릴 가능(_ohStCell).
    var DBYD=_ohRollByDate();
    if(DBYD.length){
      var dsecCol=_ohIsCol2('dtsec', true);   // 구획 전체 = 기본 접힘
      R.push('<tr class="close-grp" onclick="ohGrp(\'dtsec\')" title="클릭 → 일자별 구획 접기/펼치기">'
        +'<td colspan="9"><span class="ccar">'+(dsecCol?'▶':'▼')+'</span> 📅 <b>일자별 합계</b>'
        +' <span style="font-weight:600;color:#5a6b7a">(최근순 · '+DBYD.length+'일 · 납품일자 기준'+(dsecCol?' · 접힘, 클릭해 펼치기':'')+')</span></td></tr>');
      if(!dsecCol) DBYD.forEach(function(D){
        var dk='dt:'+D.date, dCol=_ohIsCol2(dk, false), dgap=(D.tot.sQty-(D.tot.tQty||0))-D.tot.oQty;   /* 정산−출고(머리글과 같은 부호, 2026-12-01 바로잡음) */   /* 직접판매 몫은 뺀다(2026-10-31) */
        var dSt=D.tot.trx ? D.tot : { oRows:D.tot.oRows, oQty:D.tot.oQty, sRows:D.tot.sRows-(D.tot.tRows||0), sQty:D.tot.sQty-(D.tot.tQty||0), sOnly:D.tot.sOnly, oOnly:D.tot.oOnly };   /* 상태 판정도 정산서 몫만 */
        R.push('<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent(dk)+'\')" title="클릭 → '+_ohDateFmt(D.date)+' 소속 출고장 접기/펼치기">'
          +'<td style="padding-left:22px"><span class="ccar">'+(dCol?'▶':'▼')+'</span> 🗓️ '+_ohDateFmt(D.date)
          +' <span style="font-weight:600;color:#5a6b7a">('+D.kids.length+'곳)</span></td>'
          +'<td style="text-align:right">'+D.tot.oRows.toLocaleString()+'</td><td style="text-align:right">'+_ohQ(D.tot.oQty)+'</td>'
          +'<td style="text-align:right">'+D.tot.sRows.toLocaleString()+'</td><td style="text-align:right">'+_ohQ(D.tot.sQty)+'</td>'
          +(D.tot.trx ? _ohTrxDash() : _ohGapCell(dgap))
          +'<td style="text-align:right">'+(_ohAmtQ(D.tot)?_cnum(_ohAmt(D.tot)/_ohAmtQ(D.tot)):'')+'</td>'
          +_ohAmtCell(D.tot,true)
          +_ohStCellGrp(dSt)+'</tr>');
        if(!dCol) D.kids.forEach(function(g){
          R.push('<tr title="원표기: '+_cesc(Object.keys(g.raw).join(' / '))+'">'
            +'<td class="txt-l" style="padding-left:40px"><b>'+_cesc(_ohDcLabel(g))+'</b>'+_ohWhyTag(WHY[D.date+'|'+g.dc])+'</td>'
            +_ohDcCells(g)+_ohStCell(g)+'</tr>');
        });
      });
    }
    _ohMount(wrap, h, R, _ohIdent);
  }

  /* ② 출고장 ▸ 품목 (그룹 접기/펼치기 + 소계)
     표시행을 평평하게(list) 늘어놓고 _ohMount 에 넘긴다 — 18행씩 이어붙이는 일은 거기서.
     ※ 예전 페이저 때 있던 '페이지가 그룹 중간에서 시작하면 소속 헤더를 문맥으로 먼저 찍기'는 뺐다.
       이어붙이기는 끊김 없이 연속이라 머리행이 이미 위에 있다(중복으로 두 번 찍히는 문제만 생긴다). */
  function _ohRenderItem(G, wrap, oQ, sQ, sA){
    /* ★칸 수 주의 — 머리글 8칸 = 자료줄 8칸.
         납품일자 th 를 빠뜨렸다가 자료가 한 칸씩 밀려 **날짜가 출고수량 자리**에 찍혔다(2026-08-02).
         이 표의 칸: 품목코드 · 품목명 · 납품일자 · 출고수량 · 정산수량 · 수량차이 · 판매단가 · 정산금액
         그룹/소계 줄은 앞 3칸을 colspan="3" 으로 묶는다 — 여기 칸을 늘리면 그쪽도 같이 고칠 것. */
    var h='<table class="logi-tb"><thead><tr><th>품목코드</th><th>품목명</th>'
        +'<th style="width:96px" title="이 줄이 어느 날짜 자료인지.&#10;여러 날이 섞이면 [N일] 로 묶어 보여 주고, 마우스를 올리면 날짜별 수량이 나옵니다.&#10;날짜마다 한 줄로 펴려면 총합계 줄의 [일자별로 나누기] 를 켜세요.">납품일자</th>'
        +'<th style="text-align:right">출고수량</th><th style="text-align:right">정산수량</th>'
        +'<th style="text-align:right" title="정산수량 − 출고수량&#10;+ 정산이 많음 = 청구가 더 됨(과청구·출고기록 누락 후보)&#10;− 출고가 많음 = 보냈는데 청구가 덜 됨(청구 누락 후보)">수량차이<br><span style="font-weight:400;font-size:10.5px">정산−출고</span></th><th style="text-align:right">판매단가</th>'
        +'<th style="text-align:right" title="정산수량 × 판매단가&#10;정산서가 안 온 출고의 추정매출은 넣지 않습니다 — 여기는 실제로 청구된 금액만 봅니다.&#10;(추정까지 포함한 금액은 [출고장별 합계액] 탭과 위 요약줄에 있습니다)">정산금액<br><span style="font-weight:400;font-size:10.5px">정산수량×단가</span></th></tr></thead><tbody>';
    /* ★이 탭의 정산금액 = 정산수량 × 판매단가 (2026-08-02 확정).
         종전에는 `정산서금액 + 추정매출` 이라, 출고 6·정산 1 인 품목이 6×단가 로 찍혀
         "정산수량 1 인데 금액은 6개분" 으로 보였다(사용자 지적).
       ★소계·총합계도 같은 식(품목별 정산수량×단가의 합)으로 내야 한다 —
         g.sAmt 를 그대로 쓰면 합이 품목 줄들과 안 맞는다. */
    /* ★정산금액 = 정산서 원본 금액(SALE_AMT) 을 그대로 쓴다 (2026-08-02, 정산실적 화면과 기준 일치).
         종전에는 정산수량×판매단가로 다시 계산했는데, 할인·반올림이 섞이면 원본과 어긋난다.
         it.sAmt 는 _ohRoll 이 r.saleAmt 를 그대로 누적한 값이다(= 정산실적의 '정산금액/매입금액' 과 같은 원천). */
    var _setAmt = function(it){ return (+it.sAmt||0); };
    var _setAmtG = function(g){ var s=0; g.itemOrd.forEach(function(k){ s+=_setAmt(g.items[k]); }); return s; };
    var _amtCell = function(v, bold){
      return '<td style="text-align:right;'+(bold?'font-weight:800;':'font-weight:700;')+'color:#137a6c"'
           + ' title="정산서 원본 금액(SALE_AMT) 합계 — 부가세 포함&#10;공급가 '+_cnum(_ohVat(v).sup)+' · 부가세 '+_cnum(_ohVat(v).vat)+' (÷1.1 환산)">'+_cnum(v)+'</td>';
    };
    /* ── 납품일자 (2026-08-02 요청) ──────────────────────────────────────────
       기간을 며칠로 잡으면 이 표가 기간 전체를 합산해서, 한 줄이 22일 것인지 27일 것인지 알 수 없었다.
         · 기본(끔) : 날짜 칸에 그 품목의 날짜를 적고, 여러 날이면 [N일] + 마우스오버로 날짜별 수량
         · 켜면     : 품목을 **날짜마다 한 줄로** 펴고 수량·금액도 그 날짜 것만 보여 준다
       ★기본을 '끔' 으로 두는 이유 = 종전 화면(품목 단위 집계)을 그대로 쓰던 흐름을 깨지 않기 위해서다. */
    var _dts = function(it){ return Object.keys(it.dts||{}).filter(function(d){ return d; }).sort(); };
    var _dtLbl = function(d){ return d && d.length===8 ? d.slice(4,6)+'-'+d.slice(6,8) : (d||''); };
    var _dtCell = function(it){
      var ds=_dts(it);
      if(!ds.length) return '<td style="color:#c8ced4">-</td>';
      if(ds.length===1) return '<td style="white-space:nowrap;color:#37475a">'+_dtLbl(ds[0])+'</td>';
      var tip=ds.map(function(d){ var e=it.dts[d];
        return _ohDateFmt(d)+'  출고 '+_ohQ(e.oQty)+' · 정산 '+_ohQ(e.sQty); }).join('&#10;');
      return '<td style="white-space:nowrap" title="'+tip+'">'
           + '<span style="font-weight:800;color:#274b8f;cursor:help">'+ds.length+'일</span></td>';
    };
    /* [일자별로 나누기] 스위치 — ⑤탭 [미정산 같이 보기] 와 같은 방식으로 총합계 줄 안에 둔다
       (표 밖에 두면 목록을 다시 그릴 때 사라진다) */
    var dBtn = '<span onclick="ohItemByDate()" title="'
      + (_ohItemByDate ? '날짜를 합쳐 품목 한 줄로 봅니다'
                       : '품목을 납품일자마다 한 줄로 펴서 봅니다 — 어느 날 자료인지 바로 구분됩니다')
      + '" style="cursor:pointer;user-select:none;font-weight:700;font-size:11.5px;'
      + 'border:1px solid rgba(255,255,255,.55);border-radius:6px;padding:1px 8px;margin-left:8px;'
      + (_ohItemByDate ? 'background:#ffe9c9;color:#7a4b0a' : 'color:#ffe9c9') + '">'
      + (_ohItemByDate ? '☑' : '☐') + ' 일자별로 나누기</span>';
    /* [일자별] 품목 한 줄 — 그 날짜의 수량만 쓴다.
       단가는 그 날짜에 잡힌 단가가 있으면 그것을, 없으면 품목 대표단가(정산이 없는 날은 추정단가).
       ★날짜 그룹 렌더보다 **먼저** 정의해야 한다 — 아래 일자별 분기에서 바로 쓰기 때문. */
    var _itRowD=function(gi,k,dt){
      var it=G[gi].items[k], e=it.dts[dt]||{oQty:0,sQty:0,price:null};
      var oq=+e.oQty||0, sq=+e.sQty||0, pr=(e.price!=null?e.price:it.price);
      var d=sq-oq, dok=Math.abs(d)<1e-6;
      return '<tr><td>'+_cesc(it.itemCd)+'</td><td class="txt-l">'+_cesc(it.itemNm)+'</td>'
        +'<td style="white-space:nowrap;color:#37475a" title="'+_ohDateFmt(dt)+'">'+_dtLbl(dt)+'</td>'
        +'<td style="text-align:right">'+_ohQ(oq)+'</td>'
        +'<td style="text-align:right;'+(sq<0?'color:#c0392b':'')+'">'+_ohQ(sq)+'</td>'
        +(it.trx ? _ohTrxDash() : _ohGapCell(d, true))
        +'<td style="text-align:right">'+(pr==null?'':_cnum(pr))+'</td>'
        +_amtCell(sq*(+pr||0))+'</tr>';
    };
    var TA=0, TQ=0; G.forEach(function(g){ TA+=_setAmtG(g); TQ+=_ohTrxQty(g); });   // TQ = 직접판매 정산수량(수량차이에서 뺀다)
    h+='<tr class="close-total"><td colspan="3">■ 총합계'+dBtn+'</td>'
      +'<td style="text-align:right">'+_ohQ(oQ)+'</td><td style="text-align:right">'+_ohQ(sQ)+'</td>'
      +'<td style="text-align:right" title="정산수량 − 출고수량 (직접판매 '+_ohQ(TQ)+' 은 빼고 잼)">'+_ohQ((sQ-TQ)-oQ)+'</td><td></td>'
      +_amtCell(TA,true).replace('</td>', '<br><span style="font-weight:400;font-size:11.5px">'+_ohVatTxt(TA)+'</span></td>')+'</tr>';
    /* ══ [일자별로 나누기] 켜짐 = 날짜를 맨 위 그룹으로 (2026-08-02 사용자 확정) ══
         납품일자 ▸ 출고장 ▸ 품목. 물류센터 묶음(🗂️) 단계는 이 모드에서 뺀다 —
         날짜까지 넣어 4단이 되면 접었다 펴는 것만으로 지쳐서 못 쓴다.
       ★날짜별 소계도 그 날짜 것만으로 다시 낸다(품목 줄과 단위를 맞춘다).
       ★납품일자가 없는 자료는 맨 아래 '(납품일자 없음)' 으로 모은다 — 없는 날짜를 지어낼 수는 없다. */
    if(_ohItemByDate){
      var DM={}, dOrd=[];
      G.forEach(function(g,gi){
        g.itemOrd.forEach(function(k){
          var it=g.items[k], dd=it.dts||{};
          Object.keys(dd).forEach(function(d){
            var e=dd[d], pr=(e.price!=null?e.price:it.price)||0, amt=(+e.sQty||0)*pr;
            var D=DM[d]; if(!D){ D=DM[d]={ date:d, gs:{}, gOrd:[], oQty:0, sQty:0, tQty:0, amt:0, items:0 }; dOrd.push(d); }
            var GG=D.gs[gi]; if(!GG){ GG=D.gs[gi]={ gi:gi, keys:[], oQty:0, sQty:0, amt:0 }; D.gOrd.push(gi); }
            GG.keys.push(k); GG.oQty+=(+e.oQty||0); GG.sQty+=(+e.sQty||0); GG.amt+=amt;
            D.oQty+=(+e.oQty||0); D.sQty+=(+e.sQty||0); D.amt+=amt; D.items++; if(it.trx) D.tQty+=(+e.sQty||0);
          });
        });
      });
      /* 최근 날짜부터 위로 (2026-08-02 요청) — 빈 날짜는 그대로 맨 뒤
         (내림차순이라 빈 날짜는 '00000000' 으로 낮춰 잡아야 아래로 간다) */
      dOrd.sort(function(a,b){ return (b?b:'00000000').localeCompare(a?a:'00000000'); });
      var dlist=[];
      dOrd.forEach(function(d){
        var D=DM[d];
        dlist.push({t:'D', d:d});
        if(_ohIsCol2('dt:'+d, _ohAllCol)) return;                       // 날짜 접힘
        D.gOrd.sort(function(a,b){ return G[a].label.localeCompare(G[b].label,'ko'); });
        D.gOrd.forEach(function(gi){
          dlist.push({t:'Dg', d:d, gi:gi});
          if(_ohIsCol2('dtg:'+d+'|'+gi, _ohAllCol)) return;             // 그 날짜의 출고장 접힘
          DM[d].gs[gi].keys.slice().sort(function(a,b){ return a.localeCompare(b,'ko'); })
            .forEach(function(k){ dlist.push({t:'itd', gi:gi, k:k, d:d}); });
        });
      });
      var _dRow=function(d){
        var D=DM[d], col=_ohIsCol2('dt:'+d,_ohAllCol), gap=(D.sQty-D.tQty)-D.oQty;   // 직접판매 몫은 뺀다
        return '<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent('dt:'+d)+'\')"><td colspan="3">'
          +'<span class="ccar">'+(col?'▶':'▼')+'</span> 📅 <b>'+(d?_ohDateFmt(d):'(납품일자 없음)')+'</b>'
          +' <span style="font-weight:600;color:#5a6b7a">('+D.gOrd.length+'곳 · '+D.items+'품목)</span></td>'
          +'<td style="text-align:right">'+_ohQ(D.oQty)+'</td><td style="text-align:right">'+_ohQ(D.sQty)+'</td>'
          +_ohGapCell(gap)+'<td></td>'
          +_amtCell(D.amt)+'</tr>';
      };
      var _dGrpRow=function(d, gi){
        var GG=DM[d].gs[gi], col=_ohIsCol2('dtg:'+d+'|'+gi,_ohAllCol), gap=GG.sQty-GG.oQty, gtrx=!!G[gi].trx;
        return '<tr class="close-sub" style="cursor:pointer" onclick="ohGrp(\''+encodeURIComponent('dtg:'+d+'|'+gi)+'\')">'
          +'<td colspan="3" style="padding-left:24px">'
          +'<span class="ccar">'+(col?'▶':'▼')+'</span> 🏭 '+_cesc(G[gi].label)
          +' <span style="font-weight:600;color:#5a6b7a">('+GG.keys.length+'품목)</span></td>'
          +'<td style="text-align:right">'+_ohQ(GG.oQty)+'</td><td style="text-align:right">'+_ohQ(GG.sQty)+'</td>'
          +(gtrx ? _ohTrxDash() : _ohGapCell(gap))+'<td></td>'
          +_amtCell(GG.amt)+'</tr>';
      };
      _ohMount(wrap, h, dlist, function(r){
        return (r.t==='D')  ? _dRow(r.d)
             : (r.t==='Dg') ? _dGrpRow(r.d, r.gi)
             :                _itRowD(r.gi, r.k, r.d);
      });
      return;
    }

    // 표시행 평면화 (접힘 반영) — 1단 물류센터 묶음(d2:) → 2단 출고장(i:) → 품목. 묶음이 2곳 이상일 때만 머리행
    var L0s=[], lm={};
    G.forEach(function(g,gi){
      var lbl=_ohDcGrp(g.dc);
      var e=lm[lbl]; if(!e){ e=lm[lbl]={ label:lbl, gis:[], oQty:0, sQty:0, sAmt:0, eQty:0, eAmt:0, items:0 }; L0s.push(e); }
      e.gis.push(gi); e.oQty+=g.oQty; e.sQty+=g.sQty; e.sAmt+=g.sAmt; e.eQty+=g.eQty; e.eAmt+=g.eAmt; e.items+=g.itemOrd.length;
      e.tQty=(e.tQty||0)+_ohTrxQty(g); if(g.trx) e.trxN=(e.trxN||0)+1;
    });
    L0s.sort(function(a,b){ return a.label.localeCompare(b.label,'ko'); });
    var sorted=[], list=[];
    L0s.forEach(function(e){
      var multi=e.gis.length>1;
      if(multi){ list.push({t:'G',e:e}); if(_ohIsCol2('d2:'+e.label,false)) return; }
      e.gis.forEach(function(gi){
        var g=G[gi];
        sorted[gi]=g.itemOrd.slice().sort(function(a,b){ return a.localeCompare(b,'ko'); });
        list.push({t:'g',gi:gi,e:multi?e:null});
        if(_ohIsCol(g.dc)) return;
        sorted[gi].forEach(function(k){
          if(!_ohItemByDate){ list.push({t:'it',gi:gi,k:k,e:multi?e:null}); return; }
          // 켜짐 — 그 품목의 납품일자마다 한 줄. 날짜가 아예 없는 자료는 종전처럼 한 줄로 둔다.
          var ds=_dts(g.items[k]);
          if(!ds.length){ list.push({t:'it',gi:gi,k:k,e:multi?e:null}); return; }
          ds.forEach(function(d){ list.push({t:'itd',gi:gi,k:k,d:d,e:multi?e:null}); });
        });
      });
    });
    var L0Row=function(e){
      var col=_ohIsCol2('d2:'+e.label,false), gap=(e.sQty-(e.tQty||0))-e.oQty, allT=(e.trxN||0)===e.gis.length;
      return '<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent('d2:'+e.label)+'\')"><td colspan="3">'
        +'<span class="ccar">'+(col?'▶':'▼')+'</span> 🗂️ '+_cesc(e.label)+' <span style="font-weight:600;color:#5a6b7a">('+e.gis.length+'곳 · '+e.items+'품목)</span></td>'
        +'<td style="text-align:right">'+_ohQ(e.oQty)+'</td><td style="text-align:right">'+_ohQ(e.sQty)+'</td>'
        +(allT ? _ohTrxDash() : _ohGapCell(gap))+'<td></td>'
        +_amtCell(e.gis.reduce(function(s,gi){ return s+_setAmtG(G[gi]); },0))+'</tr>';
    };
    var grpRow=function(gi, ind){
      var g=G[gi], col=_ohIsCol(g.dc), gap=g.sQty-g.oQty;
      return '<tr class="close-sub" style="cursor:pointer" onclick="ohGrp(\''+encodeURIComponent('i:'+g.dc)+'\')"><td colspan="3"'+(ind?' style="padding-left:24px"':'')+'>'
        +'<span class="ccar">'+(col?'▶':'▼')+'</span> 🏭 '+_cesc(g.label)+' <span style="font-weight:600;color:#5a6b7a">('+g.itemOrd.length+'품목)</span></td>'
        +'<td style="text-align:right">'+_ohQ(g.oQty)+'</td><td style="text-align:right">'+_ohQ(g.sQty)+'</td>'
        +(g.trx ? _ohTrxDash() : _ohGapCell(gap))+'<td></td>'
        +_amtCell(_setAmtG(g))+'</tr>';
    };
    var itRow=function(gi,k){
      var it=G[gi].items[k], d=it.sQty-it.oQty, dok=Math.abs(d)<1e-6;
      return '<tr><td>'+_cesc(it.itemCd)+'</td><td class="txt-l">'+_cesc(it.itemNm)+'</td>'
        +_dtCell(it)
        +'<td style="text-align:right">'+_ohQ(it.oQty)+'</td>'
        +'<td style="text-align:right;'+(it.sQty<0?'color:#c0392b':'')+'">'+_ohQ(it.sQty)+'</td>'
        +(it.trx ? _ohTrxDash() : _ohGapCell(d, true))
        +'<td style="text-align:right">'+(it.price==null?'':_cnum(it.price))+'</td>'
        +_amtCell(_setAmt(it))+'</tr>';
    };
    _ohMount(wrap, h, list, function(r){
      return (r.t==='G')  ? L0Row(r.e)
           : (r.t==='g')  ? grpRow(r.gi, !!r.e)
           : (r.t==='itd')? _itRowD(r.gi, r.k, r.d)
           :                itRow(r.gi, r.k);
    });
  }

  // 한쪽 원천이 통째로 없을 때 — 빈 표 대신 왜 비었는지 알려준다
  function _ohEmptyRow(cols, title, desc){
    return '<tr><td colspan="'+cols+'" style="padding:34px 16px;text-align:center;color:#5a6b7a;background:#fbfcfc">'
      +'<div style="font-size:13.5px;font-weight:800;color:#c47f17;margin-bottom:6px">'+title+'</div>'
      +'<div style="font-size:12.5px;line-height:1.7">'+desc+'</div></td></tr>';
  }
  /* ④ 정산서 원본(엑셀) — 출고장별로 묶고 접기/펼치기 + 소계 (②③과 동일한 방식)
       ★출고수량 소계는 '행별 값의 합'이 아니라 '대사키 distinct 합'이다.
         정산서 2행이 같은 (납기일자·출고장·품목)이면 두 행 모두 같은 출고합계를 표시하므로
         그대로 더하면 이중계상된다. used 로 키당 1회만 더한다. */
  /* 공급가·부가세 환산 (2026-11-11 사용자 「정산서 금액은 부가세 포함 맞음, 매출내역에도 환산 붙여줘요」) —
     정산서 엑셀에는 세액 칸이 없어 금액 ÷ 1.1(반올림)을 공급가, 나머지를 부가세로 본다. 종합 실적 상세(perfSummary.jsp psNorm)와 같은 규칙. */
  function _ohVat(a){ a=(+a||0); var sup=Math.round(a/1.1); return { sup:sup, vat:a-sup }; }
  function _ohVatCells(a, bold){ var v=_ohVat(a), st='text-align:right;color:#6b7a89'+(bold?';font-weight:700':''); return '<td style="'+st+'" title="공급가 — 정산금액 ÷ 1.1 환산">'+_cnum(v.sup)+'</td><td style="'+st+'" title="부가세 — 정산금액 − 공급가(환산)">'+_cnum(v.vat)+'</td>'; }
  function _ohVatTxt(a){ var v=_ohVat(a); return '<span style="color:#6b7a89" title="정산서 금액은 부가세 포함 — ÷1.1 환산">(공급가 '+_cnum(v.sup)+' · 부가세 '+_cnum(v.vat)+')</span>'; }
  function _ohRenderSettle(wrap, sQ, sA){
    var idx=_ohIndex(_ohShip, ssOutQty);   // ★출고수량 = 라벨수량(2026-09-01)
    var h='<table class="logi-tb"><thead><tr><th>납품일자</th><th>출고장</th><th>발주번호</th><th>항번</th><th>품목코드</th><th>품목명</th>'
        +'<th style="text-align:right">발주량</th><th style="text-align:right">정산수량</th>'
        +'<th style="text-align:right">출고수량</th>'
        +'<th style="text-align:right">판매단가</th><th style="text-align:right" title="정산금액 ÷ 1.1 (정산서 금액은 부가세 포함)">공급가</th><th style="text-align:right" title="정산금액 − 공급가">부가세</th><th style="text-align:right">정산금액</th><th>원본파일</th></tr></thead><tbody>';
    if(!_ohSales.length){
      h+='<tr class="close-total"><td colspan="6">■ 총합계</td><td></td>'
        +'<td style="text-align:right">'+_ohQ(sQ)+'</td><td></td><td></td>'+_ohVatCells(sA,true)
        +'<td style="text-align:right">'+_cnum(sA)+'</td><td></td></tr>';
      _ohMount(wrap, h+_ohEmptyRow(14, '이 기간 정산서(엑셀) 자료가 없습니다',
        '이 탭은 <b>출고장이 보내준 정산 엑셀의 원본 행</b>을 그대로 보여줍니다.<br>'
        +'조회기간에 저장된 정산서가 없어 띄울 행이 없습니다'
        +(_ohShip.length ? ' — 출고는 <b>'+_ohShip.length.toLocaleString()+'행</b> 있으니 <b>정산서가 아직 안 온 날</b>입니다.' : '.')
        +'<br><b>매출 관리 ▸ 판매 등록</b> 화면의 <b>📥 정산서 가져오기</b> 로 해당 날짜 파일을 올리면 여기에 채워집니다.'), [], _ohIdent);
      return;
    }
    // 출고장별로 묶기
    var S=[], sm={}, tO=0, tUsed={};
    _ohSales.forEach(function(r){
      var k=_ohDcOf(r)||'(출고장 미지정)';
      var g=sm[k]; if(!g){ g=sm[k]={ dc:k, label:k, rows:[], sQty:0, sAmt:0, oQty:0, miss:0, used:{} }; S.push(g); }
      g.rows.push(r); g.sQty+=(+r.outQty||0); g.sAmt+=(+r.saleAmt||0);
      var kk=_ohKey(r), hit=kk?idx[kk]:null;
      if(hit){
        if(!g.used[kk]){ g.used[kk]=1; g.oQty+=hit.q; }
        if(!tUsed[kk]){ tUsed[kk]=1; tO+=hit.q; }
      } else if(r.trxYn!=='Y') g.miss++;   // 직접판매는 출고 짝이 없는 게 정상 — 출고미상으로 세지 않는다
    });
    S.sort(function(a,b){ return a.dc.localeCompare(b.dc,'ko'); });
    h+='<tr class="close-total"><td colspan="6">■ 총합계</td><td></td>'
      +'<td style="text-align:right">'+_ohQ(sQ)+'</td>'
      +'<td style="text-align:right">'+_ohQ(tO)+'</td><td></td>'+_ohVatCells(sA,true)
      +'<td style="text-align:right">'+_cnum(sA)+'</td><td></td></tr>';
    // 표시행 평면화 (3단: 물류센터 묶음(d4:) → 출고장(t:) → 정산행. 접힘 반영. 묶음이 2곳 이상일 때만 머리행)
    var L0s=[], lm={};
    S.forEach(function(g,gi){
      var lbl=_ohDcGrp(g.dc);
      var e=lm[lbl]; if(!e){ e=lm[lbl]={ label:lbl, gis:[], rowsN:0, sQty:0, sAmt:0, oQty:0, miss:0 }; L0s.push(e); }
      e.gis.push(gi); e.rowsN+=g.rows.length; e.sQty+=g.sQty; e.sAmt+=g.sAmt; e.oQty+=g.oQty; e.miss+=g.miss;
    });
    L0s.sort(function(a,b){ return a.label.localeCompare(b.label,'ko'); });
    var list=[];
    L0s.forEach(function(e){
      var multi=e.gis.length>1;
      if(multi){ list.push({t:'G',e:e}); if(_ohIsCol2('d4:'+e.label,false)) return; }
      e.gis.forEach(function(gi){
        var g=S[gi];
        list.push({t:'g',gi:gi,e:multi?e:null});
        if(_ohIsCol2('t:'+g.dc, _ohAllCol)) return;
        g.rows.forEach(function(r,ri){ list.push({t:'r',gi:gi,ri:ri,e:multi?e:null}); });
      });
    });
    var L0Row=function(e){
      var col=_ohIsCol2('d4:'+e.label,false);
      return '<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent('d4:'+e.label)+'\')"><td colspan="6">'
        +'<span class="ccar">'+(col?'▶':'▼')+'</span> 🗂️ '+_cesc(e.label)
        +' <span style="font-weight:600;color:#5a6b7a">('+e.gis.length+'곳 · '+e.rowsN.toLocaleString()+'행)</span>'
        +(e.miss?' <span style="font-weight:700;color:#c0392b">· 출고미상 '+e.miss+'</span>':'')+'</td>'
        +'<td></td><td style="text-align:right">'+_ohQ(e.sQty)+'</td>'
        +'<td style="text-align:right">'+_ohQ(e.oQty)+'</td><td></td>'+_ohVatCells(e.sAmt,true)
        +'<td style="text-align:right">'+_cnum(e.sAmt)+'</td><td></td></tr>';
    };
    var grpRow=function(gi, ind){
      var g=S[gi], col=_ohIsCol2('t:'+g.dc, _ohAllCol);
      return '<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent('t:'+g.dc)+'\')"><td colspan="6"'+(ind?' style="padding-left:24px"':'')+'>'
        +'<span class="ccar">'+(col?'▶':'▼')+'</span> 🏭 '+_cesc(g.label)
        +' <span style="font-weight:600;color:#5a6b7a">('+g.rows.length.toLocaleString()+'행)</span>'
        +(g.miss?' <span style="font-weight:700;color:#c0392b" title="출고내역에 짝이 없는 정산행(보낸 적 없는데 청구된 건일 수 있음)">· 출고미상 '+g.miss+'</span>':'')+'</td>'
        +'<td></td><td style="text-align:right">'+_ohQ(g.sQty)+'</td>'
        +'<td style="text-align:right">'+_ohQ(g.oQty)+'</td><td></td>'+_ohVatCells(g.sAmt,true)
        +'<td style="text-align:right">'+_cnum(g.sAmt)+'</td><td></td></tr>';
    };
    var detRow=function(gi,ri){
      var r=S[gi].rows[ri], k=_ohKey(r), m=k?idx[k]:null, oq=m?m.q:null;
      return '<tr><td>'+_cesc(r.dlvDt)+'</td><td>'+_cesc(r.dcNm)+'</td><td>'+_cesc(r.ordNo)+'</td><td>'+_cesc(r.ordItemNo)+'</td>'
        +'<td>'+_cesc(r.itemCd)+'</td><td class="txt-l">'+_cesc(r.itemNm)+'</td>'
        +'<td style="text-align:right">'+(r.ordQty==null?'':_ohQ(r.ordQty))+'</td>'
        +'<td style="text-align:right;'+((+r.outQty||0)<0?'color:#c0392b':'')+'">'+(r.outQty==null?'':_ohQ(r.outQty))+'</td>'
        +'<td style="text-align:right" title="같은 납기일자·출고장·품목코드의 출고 합계입니다(사업장 여러 곳이면 합쳐진 값).">'
        +(r.trxYn==='Y' ? '<span style="color:#1a73c7" title="직접판매(판매전표·발주 등록) — 판매가 곧 출고입니다">직접판매</span>' : oq==null?'<span style="color:#c0392b">출고미상</span>':_ohQ(oq))+'</td>'
        +'<td style="text-align:right">'+_cnum(r.salePrice)+'</td>'+_ohVatCells(r.saleAmt,false)
        +'<td style="text-align:right;font-weight:700;color:#137a6c">'+_cnum(r.saleAmt)+'</td>'
        +'<td class="txt-l" style="color:#9aa7b3">'+_cesc(r.srcFile)+'</td></tr>';
    };
    _ohMount(wrap, h, list, function(x){
      return (x.t==='G') ? L0Row(x.e) : (x.t==='g') ? grpRow(x.gi, !!x.e) : detRow(x.gi,x.ri);
    });
  }


  /* ④ 출고장 ▸ 사업장 — ②(품목축)와 겹치지 않는 유일한 축.
     정산서에 없는 '어느 점포로 나갔나'를 세우고, 사업장을 펼치면 출고 원본행이 나온다. */
  function _ohRenderShip(wrap, oQ){
    var h='<table class="logi-tb"><thead><tr><th>사업장 / 품목</th><th>품목코드</th><th>발주번호</th><th>항번</th><th>출고일자</th>'
        +'<th style="text-align:right">출고수량</th><th style="text-align:right" title="직접판매(판매전표·발주 등록)만 거래처별 매출액을 보입니다. 출고장(정산서) 쪽은 사업장별 금액을 만들지 않습니다 — 금액은 합계·품목 탭.">매출액</th><th>정산 대사</th></tr></thead><tbody>';
    /* 직접판매(판매전표 · 발주 등록 TD) = 거래처(사업장)별 매출 (2026-12-25 사용자 「직접판매에 사업장 얼마 매출인지 보고자 함」).
       그 줄은 거래처(custCd·custNm)와 금액을 제 것으로 들고 와 추정이 아니다 — 출고장 쪽 「사업장별 정산금액은 안 만든다」(2026-07-22) 와 부딪히지 않는다.
       묶음 = 직접판매(전표|대상…) ▸ 거래처(매출액 큰 순) ▸ 전표 줄. 접기키 ts:(묶음) · b:T|(거래처, 기본 접힘). */
    var T=(function(){
      var m={}, ord=[];
      _ohSales.forEach(function(r){
        if(r.trxYn!=='Y') return;
        var dk=(''+(r.dcNm||'')).trim()||'직접판매';
        var g=m[dk]; if(!g){ g=m[dk]={ dc:dk, rows:0, qty:0, amt:0, cOrd:[], c:{} }; ord.push(dk); }
        var cn=(''+(r.custNm||'')).trim()||'(거래처 미지정)', ck=(''+(r.custCd||''))+'|'+cn;
        var c=g.c[ck]; if(!c){ c=g.c[ck]={ key:ck, cd:r.custCd||'', nm:cn, rows:[], qty:0, amt:0 }; g.cOrd.push(ck); }
        var q=(+r.outQty||0), a=(+r.saleAmt||0);
        c.rows.push(r); c.qty+=q; c.amt+=a; g.rows++; g.qty+=q; g.amt+=a;
      });
      ord.sort(function(a,b){ return a.localeCompare(b,'ko'); });
      ord.forEach(function(k){ m[k].cOrd.sort(function(a,b){ return (m[k].c[b].amt-m[k].c[a].amt) || m[k].c[a].nm.localeCompare(m[k].c[b].nm,'ko'); }); });
      return ord.map(function(k){ return m[k]; });
    })();
    var tQ=0, tA=0; T.forEach(function(g){ tQ+=g.qty; tA+=g.amt; });
    var TRX='<span style="color:#1a73c7;font-weight:700" title="판매등록 전표 · 발주 등록(대상·토더·동원홈푸드)으로 들어온 매출입니다. 그 판매가 곧 출고라 정산서 대사 대상이 아닙니다.">직접판매</span>';
    if(!_ohShip.length && !T.length){
      _ohMount(wrap, h+_ohEmptyRow(8, '이 기간 출고내역(발주현황표) 자료가 없습니다',
        '이 탭은 출고를 <b>출고장 ▸ 사업장(점포)</b> 으로 묶어, 어느 점포로 얼마나 나갔는지 보여줍니다.<br>'
        +'조회기간에 저장된 출고가 없어 띄울 행이 없습니다'
        +(_ohSales.length ? ' — 정산서는 <b>'+_ohSales.length.toLocaleString()+'행</b> 있으니 <b>발주현황표가 아직 안 올라온 날</b>입니다.' : '.')
        +'<br>기간은 <b>납품일자(=납기일자)</b> 기준입니다.'), [], _ohIdent);
      return;
    }
    var B=_ohRollBiz(), tT={hit:0,unpaid:0,noKey:0};
    B.forEach(function(g){ tT.hit+=g.hit; tT.unpaid+=g.unpaid; tT.noKey+=g.noKey; });
    h+='<tr class="close-total"><td colspan="5">■ 총합계 <span style="font-weight:600" title="출고장 쪽은 사업장별 정산금액을 만들지 않습니다. 정산서는 발주 단위, 출고는 발주×사업장 단위라 쪼개면 추정이 됩니다. 금액은 「출고장별 합계액」·「출고장 ▸ 품목」 탭에서 보세요.&#10;직접판매는 거래처별 매출액을 그대로 보입니다(출고수량 합계에는 넣지 않습니다).">(출고장 = 출고수량 전용 · 금액은 합계·품목 탭'+(T.length?' / 직접판매 = 거래처별 매출 · 판매수량 '+_ohQ(tQ):'')+')</span></td>'
      +'<td style="text-align:right">'+_ohQ(oQ)+'</td><td style="text-align:right">'+(T.length?_cnum(tA):'')+'</td><td>'+_ohStat(tT)+'</td></tr>';
    // 표시행 평면화 (4단: 물류센터 묶음(d3:) → 출고장(s:) → 사업장(b:) → 출고 원본행. 접힘 반영. 묶음이 2곳 이상일 때만 머리행)
    var L0s=[], lm={};
    B.forEach(function(g,gi){
      var lbl=_ohDcGrp(g.dc);
      var e=lm[lbl]; if(!e){ e=lm[lbl]={ label:lbl, gis:[], oRows:0, oQty:0, hit:0, unpaid:0, noKey:0, bizN:0 }; L0s.push(e); }
      e.gis.push(gi); e.oRows+=g.oRows; e.oQty+=g.oQty; e.hit+=g.hit; e.unpaid+=g.unpaid; e.noKey+=g.noKey; e.bizN+=g.bizOrd.length;
    });
    L0s.sort(function(a,b){ return a.label.localeCompare(b.label,'ko'); });
    var list=[];
    L0s.forEach(function(e){
      var multi=e.gis.length>1;
      if(multi){ list.push({t:'G',e:e}); if(_ohIsCol2('d3:'+e.label,false)) return; }
      e.gis.forEach(function(gi){
        var g=B[gi];
        list.push({t:'g',gi:gi,e:multi?e:null});
        if(_ohIsCol2('s:'+g.dc, _ohAllCol)) return;
        g.bizOrd.forEach(function(bk,bi){
          list.push({t:'b',gi:gi,bi:bi,e:multi?e:null});
          if(_ohIsCol2('b:'+g.dc+'|'+bk, true)) return;          // 사업장 하위(원본행)는 기본 접힘
          g.biz[bk].rows.forEach(function(x,xi){ list.push({t:'r',gi:gi,bi:bi,xi:xi,e:multi?e:null}); });
        });
      });
    });
    T.forEach(function(g,ti){
      list.push({t:'tg',ti:ti});
      if(_ohIsCol2('ts:'+g.dc, _ohAllCol)) return;
      g.cOrd.forEach(function(ck,ci){
        list.push({t:'tb',ti:ti,ci:ci});
        if(_ohIsCol2('b:T|'+g.dc+'|'+ck, true)) return;          // 거래처 하위(전표 줄)는 기본 접힘
        g.c[ck].rows.forEach(function(x,xi){ list.push({t:'tr',ti:ti,ci:ci,xi:xi}); });
      });
    });
    var tGrpRow=function(ti){
      var g=T[ti], gk='ts:'+g.dc, gcol=_ohIsCol2(gk, _ohAllCol);
      return '<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent(gk)+'\')"><td colspan="5">'
        +'<span class="ccar">'+(gcol?'▶':'▼')+'</span> 🧾 '+_cesc(g.dc)
        +' <span style="font-weight:600;color:#5a6b7a">('+g.cOrd.length+'개 거래처 · '+g.rows.toLocaleString()+'행)</span></td>'
        +'<td style="text-align:right">'+_ohQ(g.qty)+'</td><td style="text-align:right">'+_cnum(g.amt)+'</td><td>'+TRX+'</td></tr>';
    };
    var tBizRow=function(ti,ci){
      var g=T[ti], ck=g.cOrd[ci], c=g.c[ck], k='b:T|'+g.dc+'|'+ck, col=_ohIsCol2(k, true);
      return '<tr class="close-sub" style="cursor:pointer" onclick="ohGrp(\''+encodeURIComponent(k)+'\')">'
        +'<td class="txt-l" style="padding-left:24px"><span class="ccar">'+(col?'▶':'▼')+'</span> 🏢 '+_cesc(c.nm)
        +' <span style="font-weight:600;color:#5a6b7a">('+c.rows.length+'행)</span></td>'
        +'<td colspan="4" style="color:#9aa7b3">'+_cesc(c.cd)+'</td>'
        +'<td style="text-align:right">'+_ohQ(c.qty)+'</td><td style="text-align:right;font-weight:700">'+_cnum(c.amt)+'</td><td>'+TRX+'</td></tr>';
    };
    var tDetRow=function(ti,ci,xi){
      var g=T[ti], r=g.c[g.cOrd[ci]].rows[xi];
      return '<tr><td class="txt-l" style="padding-left:46px">'+_cesc(r.itemNm)+((''+(r.trxGb||'')).indexOf('반품')>=0?' <span style="color:#c0392b">('+_cesc(r.trxGb)+')</span>':'')+'</td>'
        +'<td>'+_cesc(r.itemCd)+'</td>'
        +'<td>'+(_cesc(r.ordNo)||'<span style="color:#c9d2d0">—</span>')+'</td><td>'+_cesc(r.ordItemNo)+'</td>'
        +'<td>'+_cesc(r.outDt||r.dlvDt)+'</td>'
        +'<td style="text-align:right">'+_ohQ(+r.outQty||0)+'</td><td style="text-align:right">'+_cnum(+r.saleAmt||0)+'</td>'
        +'<td>'+TRX+'</td></tr>';
    };
    var L0Row=function(e){
      var col=_ohIsCol2('d3:'+e.label,false);
      return '<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent('d3:'+e.label)+'\')"><td colspan="5">'
        +'<span class="ccar">'+(col?'▶':'▼')+'</span> 🗂️ '+_cesc(e.label)
        +' <span style="font-weight:600;color:#5a6b7a">('+e.gis.length+'곳 · '+e.bizN+'개 사업장 · '+e.oRows.toLocaleString()+'행)</span></td>'
        +'<td style="text-align:right">'+_ohQ(e.oQty)+'</td><td></td><td>'+_ohStat(e)+'</td></tr>';
    };
    var grpRow=function(gi, ind){
      var g=B[gi], gk='s:'+g.dc, gcol=_ohIsCol2(gk, _ohAllCol);
      return '<tr class="close-grp" onclick="ohGrp(\''+encodeURIComponent(gk)+'\')"><td colspan="5"'+(ind?' style="padding-left:24px"':'')+'>'
        +'<span class="ccar">'+(gcol?'▶':'▼')+'</span> 🏭 '+_cesc(g.label)
        +' <span style="font-weight:600;color:#5a6b7a">('+g.bizOrd.length+'개 사업장 · '+g.oRows.toLocaleString()+'행)</span></td>'
        +'<td style="text-align:right">'+_ohQ(g.oQty)+'</td><td></td><td>'+_ohStat(g)+'</td></tr>';
    };
    var bizRow=function(gi,bi,ind){
      var g=B[gi], bk=g.bizOrd[bi], b=g.biz[bk], bcol=_ohIsCol2('b:'+g.dc+'|'+bk, true);
      return '<tr class="close-sub" style="cursor:pointer" onclick="ohGrp(\''+encodeURIComponent('b:'+g.dc+'|'+bk)+'\')">'
        +'<td class="txt-l" style="padding-left:'+(ind?44:24)+'px"><span class="ccar">'+(bcol?'▶':'▼')+'</span> 🏢 '+_cesc(b.bizNm)
        +' <span style="font-weight:600;color:#5a6b7a">('+b.rows.length+'행)</span></td>'
        +'<td colspan="4" style="color:#9aa7b3">'+_cesc(b.bizCd)+'</td>'
        +'<td style="text-align:right">'+_ohQ(b.oQty)+'</td><td></td><td>'+_ohStat(b)+'</td></tr>';
    };
    var detRow=function(gi,bi,xi,ind){
      var g=B[gi], x=g.biz[g.bizOrd[bi]].rows[xi], r=x.r;
      // 이 행의 (납기일자·출고장·품목코드)가 정산서에 있느냐 — 사실만 표시(사업장별 금액 배분은 하지 않는다)
      var st = x.hit ? '<span style="color:#137a6c;font-weight:700" title="이 행의 납기일자·출고장·품목코드가 정산서에 있습니다.&#10;금액은 품목 합계 단위라 「출고장별 합계액」·「출고장 ▸ 품목」 탭에서 보세요.">대사됨</span>'
                     : (x.k ? '<span style="color:#c0392b;font-weight:700" title="보냈는데 정산서에 이 납기일자·출고장·품목이 없습니다 — 청구 누락 후보.">미정산</span>'
                            : '<span style="color:#9aa7b3" title="납기일자·출고장·품목코드 중 빈 칸이 있어 키가 서지 않습니다(정상 자료에는 없습니다).">키없음</span>');
      return '<tr><td class="txt-l" style="padding-left:'+(ind?66:46)+'px">'+_cesc(r.itemNm)+'</td>'
        +'<td>'+_cesc(r.itemCd)+'</td>'
        +'<td>'+(_cesc(r.ordNo)||'<span style="color:#c9d2d0">—</span>')+'</td><td>'+_cesc(r.ordItemNo)+'</td>'
        +'<td>'+_cesc(r.shpoutDt)+(_ohYmd(r.shpoutDt)!==_ohYmd(r.dlvDt)?' <span style="color:#c47f17" title="납기일자 '+_cesc(r.dlvDt)+' — 먼 지역은 하루 당겨 출고합니다">*</span>':'')+'</td>'
        +'<td style="text-align:right">'+_ohQ(ssOutQty(r))+'</td><td></td>'
        +'<td>'+st+'</td></tr>';
    };
    _ohMount(wrap, h, list, function(r2){
      return (r2.t==='tg') ? tGrpRow(r2.ti) : (r2.t==='tb') ? tBizRow(r2.ti,r2.ci) : (r2.t==='tr') ? tDetRow(r2.ti,r2.ci,r2.xi)
           : (r2.t==='G') ? L0Row(r2.e)
           : (r2.t==='g') ? grpRow(r2.gi, !!r2.e)
           : (r2.t==='b') ? bizRow(r2.gi,r2.bi, !!r2.e)
           : detRow(r2.gi,r2.bi,r2.xi, !!r2.e);
    });
  }

  /* ══ 재고현황 ① [🏷 매입처별] 묶어 보기 (2026-09-13 「거래처별 재고 현황」) ══════════
       ★여기(logi-oh.js)에 둔 이유 : demo2 JSP 는 _jspService 65,535 바이트 한계에 붙어 있어 JS 를 늘리면 안 된다(이 파일 머리말).
         JSP(stkStatusRender)에는 기존 줄만 고쳐 걸었다 — list/rowFn · 요약줄 · 단추(줄 수 불변).
       · 대표 매입처 = 서버 selectStockMstList 의 vendorCd·vendorNm : 가장 최근 입고 매입처 → 없으면 상품마스터 거래처.
       · 묶음 순서 = 매입처 이름순, 「매입처 없음」은 맨 아래. 묶음 안은 종전 순서(품목코드).
       · 머리줄 = 품목수·입고·출고·현재고·재고금액 소계, 누르면 그 묶음만 접힌다. 켜기/끄기는 localStorage(konetStkVen) 에 기억.
       · ⚠머리줄 tr 에는 onclick 을 달지 않는다 — ① 키보드 이동(_stkKeyBind)이 tr[onclick] 을 품목 줄로 본다(첫 칸 td 에 단다).
       · ⚠칸 수 9 = ①표 머리글(품목코드·품목명·입고·출고·현재고·이동평균단가·재고금액·최근입고·최근출고)과 같아야 한다. */
  var _stkVen = (function(){ try{ return localStorage.getItem('konetStkVen')==='1'; }catch(e){ return false; } })();
  var _stkVenFold = {}, _stkVenFoldAll = false;          // _stkVenFold[매입처코드] = true 면 접힘
  function _stkVenOpen(k){ var v=_stkVenFold[k]; return (v===undefined) ? !_stkVenFoldAll : !v; }
  function _stkVenKey(r){ return String((r&&r.vendorCd)||'').trim(); }
  function _stkVenPaint(){
    var b=document.getElementById('stkVenBtn'), f=document.getElementById('stkVenFoldBtn');
    if(b){ b.innerHTML=_stkVen?'🏷 매입처별 ✓':'🏷 매입처별'; b.style.color='#0f6b5e'; b.style.fontWeight='800';
           b.style.background=_stkVen?'#c3e2d8':'#e3f2ee'; b.style.borderColor=_stkVen?'#7fbfae':'#b9dccf'; }
    if(f){ f.style.display=_stkVen?'':'none'; f.innerHTML=_stkVenFoldAll?'⊞ 매입처 펼치기':'⊟ 매입처 접기'; }
    var qi=document.getElementById('stkVenQ'); if(qi) qi.style.display=_stkVen?'':'none';
  }
  /* 표시 목록 = [매입처 머리줄, 그 품목들…] 을 이어 붙인 것. 꺼져 있으면 받은 목록 그대로 */
  function stkVenList(view){
    _stkVenPaint();
    if(!_stkVen) return view;
    var g={}, order=[];
    view.forEach(function(r){
      var k=_stkVenKey(r), o=g[k];
      if(!o){ o=g[k]={ __vg:1, k:k, nm:(k ? (String(r.vendorNm||'').trim()||k) : '(매입처 없음)'), rows:[], inQ:0, retQ:0, outQ:0, curQ:0, amt:0 }; order.push(o); }
      o.rows.push(r); o.inQ+=(+r.inQty||0); o.retQ+=(+r.retQty||0); o.outQ+=(+r.outQty||0); o.curQ+=(+r.curQty||0); o.amt+=(+r.stockAmt||0);
    });
    order.sort(function(a,b){ if(!a.k !== !b.k) return a.k ? -1 : 1; return a.nm.localeCompare(b.nm,'ko'); });
    var out=[];
    order.forEach(function(o){ o.open=_stkVenOpen(o.k); out.push(o); if(o.open) Array.prototype.push.apply(out, o.rows); });
    return out;
  }
  function stkVenHead(g){
    var bg='background:#dcefe7;', k=String(g.k).replace(/['"\\<>]/g,'');
    /* data-main="g" : 옆 줄을 「다음 품목 줄(data-main)까지」 따라가는 코드(_stkTopFitSel·_stkScrollTop)가 여기서 멈추게 —
         없으면 매입처 머리줄을 앞 품목의 ↳ 줄로 세어 ②펼치기 때 ① 높이가 한 줄 커졌다(2026-09-13) */
    return '<tr class="stk-vgrp" data-main="g">'
      +'<td colspan="2" style="'+bg+'text-align:left;cursor:pointer;font-weight:800;color:#0b5246" onclick="stkVenFold(\''+k+'\')" title="눌러서 이 매입처 품목 접기/펼치기">'
      +(g.open?'▼':'▶')+' 🏷 '+_cesc(g.nm)+(g.k?' <span style="font-weight:500;color:#4c6a8a">('+_cesc(g.k)+')</span>':'')
      +' <span style="font-size:11.5px;font-weight:600;color:#4c6a8a">· '+g.rows.length.toLocaleString()+'품목</span></td>'
      +'<td style="'+bg+'text-align:right;font-weight:700;color:#137a6c">'+_cnum(g.inQ)+'</td>'
      +'<td style="'+bg+'text-align:right;font-weight:700;color:#c0392b">'+(g.retQ?_cnum(g.retQ):'')+'</td>'   /* 반품 (2026-11-13) */
      +'<td style="'+bg+'text-align:right;font-weight:700;color:#b06a00">'+_cnum(g.outQ)+'</td>'
      +'<td style="'+bg+'text-align:right;font-weight:800;color:'+(g.curQ<0?'#c0392b':'#0b5246')+'">'+_cnum(g.curQ)+'</td>'
      /* 입고예정·적정·단가 는 비우고 재고금액 자리에 합 — 종전엔 적정 칸(9월 추가) 몫이 빠져 재고금액이 한 칸 왼쪽(적정 아래)에 섰다 (2026-11-13 바로잡음) */
      +'<td style="'+bg+'"></td><td style="'+bg+'"></td><td style="'+bg+'"></td><td style="'+bg+'"></td><td style="'+bg+'"></td><td style="'+bg+'text-align:right;font-weight:700">'+_cnum(g.amt)+'</td>'   /* +2 빈 칸 = 본사 재고·본사 적정 (2026-12-17) */
      +'<td style="'+bg+'"></td><td style="'+bg+'"></td></tr>';
  }
  /* 요약줄 꼬리 — 켜져 있을 때만 「· 매입처 N곳」 */
  function stkVenSumTxt(view){
    var sw=stkSwTxt();   /* 서브코드 → 주코드 줄로 바꿔 보인 개수 (2026-09-30) */
    if(!_stkVen) return sw;
    var s={}; view.forEach(function(r){ s[_stkVenKey(r)]=1; });
    return sw+' · <b style="color:#0f6b5e">매입처별</b> <b>'+Object.keys(s).length.toLocaleString()+'</b>곳'
      +(_stkVenQ ? ' <span style="color:#b06a00">(매입처 「'+_cesc(_stkVenQ)+'」 검색'+(view.length?'':' — 없음')+')</span>' : '');
  }
  /* ── 매입처 검색 (2026-09-13 「매입처별로 했을 때 매입처 검색도」) ──
       매입처별이 켜져 있을 때만 걸린다. 이름·코드 부분일치(띄어쓰기·대소문자 무시), 「없음」 = 매입처 없는 품목.
       ★JSP(stkStatusRender)의 view 에 걸리므로 총합계·요약줄·건수도 걸러진 것만 센다.
       영타로 쳐도 한글로 바꿔 한 번 더 본다(engToKor 가 화면에 있을 때 — vendor-pick.js 와 같은 요령). */
  var _stkVenQ = '', _stkVenQT = null;
  function _stkVenNorm(s){ return String(s||'').replace(/\s+/g,'').toLowerCase(); }
  function stkVenFilter(v){
    if(!_stkVen || !_stkVenQ) return v;
    var qs=[_stkVenNorm(_stkVenQ)];
    if(typeof engToKor==='function'){ try{ var k=_stkVenNorm(engToKor(_stkVenQ)); if(k && k!==qs[0]) qs.push(k); }catch(e){} }
    return v.filter(function(r){
      var t=_stkVenNorm((r.vendorCd ? (r.vendorNm||'')+' '+r.vendorCd : '(매입처 없음) 없음'));
      for(var i=0;i<qs.length;i++) if(t.indexOf(qs[i])>=0) return true;
      return false;
    });
  }
  function stkVenQIn(el, ev){
    if(ev && ev.key==='Escape'){ el.value=''; ev.stopPropagation(); }   // 화면 전체 Esc(②펼치기 접기)까지 번지지 않게
    else if(ev && ev.type==='keydown') return;          // Esc 말고 키 누름은 input 이벤트가 받는다
    clearTimeout(_stkVenQT);
    _stkVenQT=setTimeout(function(){ _stkVenQ=String(el.value||'').trim(); _stkVenFold={}; stkStatusRender(); }, 180);
  }
  function stkVenToggle(){
    _stkVen=!_stkVen; _stkVenFold={}; _stkVenFoldAll=false;
    _stkVenQ=''; var qi=document.getElementById('stkVenQ'); if(qi) qi.value='';   // 끄면 검색도 비운다 — 숨은 칸이 목록을 몰래 거르지 않게
    try{ localStorage.setItem('konetStkVen', _stkVen?'1':'0'); }catch(e){}
    stkStatusRender();
  }
  function stkVenFold(k){ _stkVenFold[k]=_stkVenOpen(k); stkStatusRender(); }
  function stkVenFoldAll(){ _stkVenFoldAll=!_stkVenFoldAll; _stkVenFold={}; stkStatusRender(); }

  /* ══ 재고현황 ① 품목코드·품목명 칸 — 서브코드 줄은 「[주] 주코드 위 · [서브] 제 코드 아래」 (2026-09-30 「품목별재고현황도 상품코드등록처럼 주코드에 서브로」) ══
       · 서브코드 = 이 줄의 품목코드가 다른 상품의 매칭코드·연결로 등록돼 있는 것(역방향 표 rev = JSP 의 _stkAliasRev — 매칭표가 늦게 오면 그때 다시 그린다).
       · ★주코드는 <표시 전용>이다 — 누르면 다른 칸과 똑같이 그 줄이 골라진다(② 수불 내역). 글자에 재조회를 걸었다가 두 번 뺀 자리다(2026-08-06·08-07).
       · ★정렬·검색·선택·② 수불은 전부 이 줄 자신의 코드 그대로 — 보이는 차례만 바뀐다(상품코드등록 2026-09-22 · 재고 일괄조정 2026-09-23 과 같은 규칙).
       · 품목명 밑에 「마스터 : 주코드 품명」 한 줄. 주코드가 여럿이면 매칭(상품코드등록) 것을 먼저 쓰고 나머지는 +N(툴팁에 전부).
       · JSP(stkStatusRender)의 품목 줄 앞 두 칸을 이 함수가 통째로 돌려준다 — demo2 는 _jspService 65,535 한계라 거기 글자를 늘리지 않는다. */
  /* [주]/[서브] 배지 한 개 — ①표 품목 줄(▼ 앞)과 ↳ 하위 줄(JSP stkAliasRows)이 같이 쓴다 (2026-09-30 「화살표 앞에 주 표시」·「주 서브표시」).
       main 이 참이면 주(청록) · 아니면 서브(빨강). ↳ 줄에서는 대표코드 직접출고 줄 = 주, 매칭코드 줄 = 서브. */
  function stkBdg(main, tip){
    return '<span style="display:inline-block;padding:0 5px;border-radius:8px;font-size:12px;font-weight:700;margin-right:4px;'
      + (main?'background:#e3f2ee;color:#0f6b5e':'background:#fdecea;color:#c0392b')+'"'+(tip?(' title="'+tip+'"'):'')+'>'+(main?'주':'서브')+'</span>';
  }
  /* ↳ 하위 줄 첫 칸의 정렬 (2026-09-30 「이런 경우도 조금 뒤로」) — ①표에서는 [주] ▼ 줄과 <같은 왼쪽 기준>으로 세우고 ↳ 줄만 14px 들여쓴다.
       종전엔 ▼ 줄은 가운데·↳ 줄은 오른쪽 맞춤이라 [서브] 가 [주] 보다 오히려 앞으로 나왔다. 두 숫자(STK_PADM·STK_PADS)는 한 짝 — 같이 고친다.
       on = ①표(stkAliasRows 의 withSrch) 일 때만. [입·출고 나누어보기] 팝업은 종전 오른쪽 맞춤 그대로. */
  var STK_PADM=48, STK_PADS=62;
  function stkSubAl(on){ return on ? ('text-align:left;padding-left:'+STK_PADS+'px;') : 'text-align:right;padding-right:14px;'; }
  function stkSubMains(cd, rev){
    var k=String(cd||'').trim(), l=(rev && rev[k]) || [], seen={}, out=[];
    l.forEach(function(o){ var c=String((o&&o.cd)||'').trim(); if(!c || c===k || seen[c]) return; seen[c]=1; out.push(o); });
    out.sort(function(a,b){ return (a.via==='매칭'?0:1)-(b.via==='매칭'?0:1); });   // 매칭코드(상품코드등록)로 붙은 주코드가 먼저
    return out;
  }
  /* 품목코드 칸의 상품 사진 (2026-12-24) — 칸 왼쪽 빈 자리(padding-left 48px)에 놓아 코드 글자는 제자리. 사진은 이 줄 자신의 코드(r.prodCd) 것 */
  var STK_PH_ST='margin-left:-24px;margin-right:7px';
  function stkPhAttr(cd){ var k=String(cd||'').trim(); return k ? ' data-ppc="'+_cesc(k)+'" data-pps="'+STK_PH_ST+'"' : ''; }
  function stkPhImg(cd){ return window.ppvThumb ? window.ppvThumb(cd, STK_PH_ST) : ''; }
  function stkCdTd(r, rev, caret, nSub, open){
    var more=(nSub&&!open) ? ' <span style="color:#b06a00;font-size:11px;font-weight:700">+'+nSub+'</span>' : '';
    var nmTd=_cesc(r.prodNm)+(window.stkNoIoTag?stkNoIoTag(r):'')+stkSwTag(r.prodCd);
    var ms=stkSubMains(r.prodCd, rev);
    /* ▼/▶ 가 붙은 줄 = 밑에 ↳ 코드별 출고가 딸린 <주코드> — 화살표 앞에 [주] 배지 (2026-09-30 「화살표 앞에 주 표시」). 하위 줄이 없는 보통 줄은 종전 그대로 */
    /* ★배지 없는 단독 줄도 같은 왼쪽 기준에 세운다 (2026-09-30 「단독도 주에 맞게」) — 종전엔 단독 줄만 칸 가운데라 [주] 줄들과 세로로 안 맞았다.
         보이지 않는 [주] 배지(같은 폭)를 앞에 두어 코드 글자가 [주] 옆 주코드 글자와 같은 자리에서 시작한다. */
    var mb=caret ? stkBdg(1,'주코드 — 아래 ↳ 줄은 이 코드에 딸린 코드별 출고입니다')
                 : '<span style="display:inline-block;padding:0 5px;font-size:12px;font-weight:700;visibility:hidden">주</span> ';
    if(!ms.length) return '<td'+stkPhAttr(r.prodCd)+' style="white-space:nowrap;text-align:left;padding-left:'+STK_PADM+'px">'+stkPhImg(r.prodCd)+mb+(caret||'')+_cesc(r.prodCd)+more+'</td><td class="txt-l">'+nmTd+'</td>';
    var m=ms[0], bdg='display:inline-block;padding:0 5px;border-radius:8px;font-size:12px;font-weight:700;';
    var tip=('이 코드는 아래 주코드의 서브코드(매칭코드)입니다.\n'+ms.map(function(o){ return '  '+o.cd+(o.nm?(' · '+o.nm):'')+(o.via?(' ('+o.via+')'):''); }).join('\n')
            +'\n재고·출고는 주코드로 잡힙니다.').replace(/&/g,'&amp;').replace(/"/g,'&quot;').replace(/</g,'&lt;').replace(/\n/g,'&#10;');
    /* ★칸 가운데가 아니라 [주] ▼ 줄과 같은 왼쪽 기준(STK_PADM) — 가운데에 두면 ▼ 묶음보다 더 들어가 보여 「위 묶음에 딸린 서브」로 읽혔다(2026-09-30 「표시 부분을 앞으로」) */
    return '<td'+stkPhAttr(r.prodCd)+' style="white-space:nowrap;text-align:left;padding-left:'+STK_PADM+'px" title="'+tip+'">'+stkPhImg(r.prodCd)+'<div style="display:inline-block;text-align:left">'
      + '<div>'+(caret||'')+'<span style="'+bdg+'background:#e3f2ee;color:#0f6b5e">주</span> '
      +   '<b style="color:#1f7a4d">'+_cesc(m.cd)+'</b>'+(ms.length>1?(' <b style="color:#274b8f;font-size:11px">+'+(ms.length-1)+'</b>'):'')+'</div>'
      + '<div style="margin:2px 0 0 12px"><span style="'+bdg+'background:#fdecea;color:#c0392b">서브</span> '+_cesc(r.prodCd)+more+'</div></div></td>'   /* 서브 줄은 12px 들여쓴다 — 주코드 밑에 딸린 코드로 읽히게(2026-09-30) */
      /* ★품목명도 코드 칸과 같은 차례 (2026-09-30 「주코드하고 서브코드 명칭이 틀리다」) — 종전엔 위 = 이 줄(서브) 품명 · 아래 = 「마스터 : 주코드 품명」이라
           코드 칸(위 주 · 아래 서브)과 <엇갈려> [주] 코드 옆에 서브 품명이, [서브] 코드 옆에 주코드 품명이 놓였다. 이제 위 = 주코드 품명 · 아래 = 서브(이 줄) 품명.
           「입출고 없음」 표시는 이 줄(서브코드) 것이라 아래 줄에 붙는다. 주코드 품명을 모르면(등록표에 없음) 종전대로 제 품명 한 줄. */
      + '<td class="txt-l">'+(m.nm ? ('<div title="주코드 '+_cesc(m.cd)+' 의 품명">'+_cesc(m.nm)+'</div><div style="margin:2px 0 0 12px;color:#5a6b7a" title="서브코드 '+_cesc(r.prodCd)+' 의 품명">'+nmTd+'</div>') : nmTd)+'</td>';
  }

  /* ══ 재고현황 ① 숫자 칸 9개(입고·출고·현재고·입고예정·적정·이동평균단가·재고금액·최근입고·최근출고) (2026-09-30) ══
       ★서브코드 줄은 <두 줄>로 보인다 : 윗줄 = 주코드의 재고(코드 칸의 [주] 줄과 같은 줄) · 아랫줄 = 이 서브코드 자신의 것(흐리게).
         고객 캡처 「여기도 입고·출고·재고·적정재고 등 표시 가능한 건 모두 표시」 + 「입출고 없어도 현재고·적정재고 있으면 표시」 —
         재고는 주코드로 합쳐 잡히므로 서브코드 줄은 늘 0·0·0 이었고, 윗줄에 주코드가 보여 「주코드 재고가 0」으로 읽혔다.
       · 주코드 줄은 ①지금 목록(_stkRows)에 있으면 그것 ②없으면 <검색어 없는 전체 목록>을 한 번 읽어(같은 기준일·창고) 거기서
         ③거기도 없으면(원장 기록이 없는 주코드) 그 코드로 한 번 찾는다 — 검색은 입출고 없는 상품도 0 줄로 돌려줘 적정재고를 얻을 수 있다(40개까지).
         읽는 동안은 윗줄에 … 를 두고, 도착하면 표를 다시 그린다. [조회]를 다시 하면(_stkRows 가 바뀌면) 전부 버리고 새로 읽는다.
       · ★총합계·요약줄·[적정재고 미달만]은 종전대로 <그 줄 자신의 값>으로만 센다 — 윗줄(주코드 값)은 보여 주기만 한다(주코드 줄이 따로 있어 더하면 두 번 센다).
       · 보통 줄(서브코드가 아닌 줄)은 종전 JSP 가 만들던 글자 그대로다. 주코드를 어디서도 못 찾으면 종전처럼 한 줄. */
  var _stkFull={ rows:null };
  function _stkIdx(){
    if(_stkFull.rows!==_stkRows){                       // 새로 조회했다 → 주코드 캐시를 통째로 버린다
      var F={ rows:_stkRows, here:{}, map:null, st:0, one:{}, nOne:0, t:null };
      (_stkRows||[]).forEach(function(r){ F.here[String(r.prodCd||'').trim()]=r; });
      _stkFull=F;
    }
    return _stkFull;
  }
  /* ★기준일이 «오늘 이후»면 지금 재고(원장 전체)로 본다 (2026-11-25 사용자 그림 — 1000808776 : 기준일 11-25 로 5 · 월별 출고현황 「현재고 (지금)」 4 → 「네, 맞춰줘」).
       원장 날짜는 납기일자라, 내일 납기로 «오늘 이미 올라온» 출고는 「오늘까지」로 자르면 안 잡힌다 — 창고에서는 이미 빠진 수량이다.
       재고 일괄조정(2026-09-13 「기준일자 오늘 이후 = 전체」) · 월별 출고현황(2026-11-22 「끝날짜가 오늘 이후면 지금 재고」)과 같은 규칙.
       지난 날짜는 종전대로 그날까지. 돌려주는 값 = 서버에 보낼 기준일('' = 전체). 인자를 안 주면 화면의 기준일 칸을 읽는다.
       쓰는 곳 = JSP stkStatusLoad(①표 조회·이름표) · 아래 _stkFetch(주코드 줄 다시 찾기) · stkExcel(조건 글·파일 이름). ⚠납기현황표(대시보드)는 이 규칙이 아니다(보고 있는 납기일까지). */
  function stkAsOfEff(v){
    v=String(v==null ? ((document.getElementById('stkAsOf')||{}).value||'') : v).trim(); if(!v) return '';
    var d=new Date(), p=function(n){ return ('0'+n).slice(-2); }, t=d.getFullYear()+'-'+p(d.getMonth()+1)+'-'+p(d.getDate());
    return v>=t ? '' : v;
  }
  function _stkFetch(find, cb){
    var asOf=stkAsOfEff(), wh=(document.getElementById('stkWh')||{}).value||'';
    fetch(KONET_CTX+'/prod/stockStatusList.do', { method:'POST', headers:{'Content-Type':'application/x-www-form-urlencoded'}, credentials:'same-origin',
            body:'findData='+encodeURIComponent(find)+'&asOfDt='+encodeURIComponent(asOf)+'&whCd='+encodeURIComponent(wh) })
      .then(function(r){ return r.json(); }).then(function(j){ cb((j&&j.data)||[]); }).catch(function(){ cb(null); });
  }
  function _stkRepaint(F){ clearTimeout(F.t); F.t=setTimeout(function(){ if(_stkFull===F && typeof stkStatusRender==='function') stkStatusRender(); }, 80); }
  /* 주코드 cd 의 재고 줄 — 줄 객체 / null(읽는 중 — 도착하면 다시 그린다) / false(어디에도 없다) */
  function stkMainRow(cd){
    var F=_stkIdx(), k=String(cd||'').trim();
    if(!k) return false;
    if(F.here[k]) return F.here[k];
    if(F.one[k]!==undefined) return F.one[k];
    if(F.st===0){
      if(!String((document.getElementById('stkSrch')||{}).value||'').trim()){ F.map=F.here; F.st=2; }   // 검색어가 없으면 지금 목록이 곧 전체다
      else { F.st=1; _stkFetch('', function(l){ if(_stkFull!==F) return; F.map={}; (l||[]).forEach(function(r){ F.map[String(r.prodCd||'').trim()]=r; }); F.st=2; _stkRepaint(F); }); }
    }
    if(F.st===1) return null;
    if(F.map[k]) return F.map[k];
    if(F.nOne>=40){ F.one[k]=false; return false; }
    F.nOne++; F.one[k]=null;
    _stkFetch(k, function(l){ if(_stkFull!==F) return; var hit=false; (l||[]).forEach(function(r){ if(String(r.prodCd||'').trim()===k) hit=r; }); F.one[k]=hit; _stkRepaint(F); });
    return null;
  }
  /* 한 줄(x)의 숫자 칸 9개 — a = <td 뒤에 붙는 속성 글자, h = 칸 안 글자. ★종전 JSP 가 만들던 글자와 한 글자도 다르지 않게(시험으로 대조) */
  /* ══ 본사 재고 · 본사 적정 (2026-12-17 사용자 그림 「여기에도 본사재고, 본사적정 그리고 하단 세부도 본사재고 표시」) ══
       · 본사 재고 = 창고별 재고현황과 같은 조회(/prod/whStockList.do, 같은 기준일 규칙 stkAsOfEff)에서 «본사 창고»(창고 관리 hqYn Y — 하나도 없으면 기본창고)만 더한 값.
         ①의 「현재고」는 종전대로 고른 창고(전 창고면 합)다 — 본사 재고는 창고 칸과 상관없이 늘 본사 몫.
       · 본사 적정 = 창고별 재고현황에서 넣는 값(/prod/safeHqMap.do). 고치는 곳도 그 화면뿐(여기는 보기만).
       · [조회]마다(_stkRows 가 바뀌면) 한 번 다시 읽고, 도착하면 표를 다시 그린다. 못 받으면 칸이 빈다(나머지는 종전대로).
       · 본사 창고 목록(set)은 아래 ② 수불 내역도 쓴다 — 머리 줄 「본사 재고」 · 달 합계 줄 「본사」(그 달 말까지 본사 창고 줄만 더한 값). */
  var _stkHqS={ rows:undefined, st:0, q:null, safe:null, set:null, nm:'' };
  function stkHq(){
    var H=_stkHqS, rows=(typeof _stkRows!=='undefined') ? _stkRows : null;
    if(H.rows===rows && H.st) return H;
    H=_stkHqS={ rows:rows, st:1, q:null, safe:null, set:null, nm:'' };
    var ctx=(typeof KONET_CTX==='string' ? KONET_CTX : ''), post=function(u, b){ return fetch(ctx+u, { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:b||'' }).then(function(x){ if(!x.ok) throw new Error('HTTP '+x.status); return x.json(); }); };
    var asOf=(typeof stkAsOfEff==='function') ? stkAsOfEff() : '';
    Promise.all([ post('/prod/whStockList.do', 'findData=&asOfDt='+encodeURIComponent(asOf)).catch(function(){ return null; }),
                  post('/prod/safeHqMap.do', '').catch(function(){ return null; }) ]).then(function(got){
      if(_stkHqS!==H) return;
      var w=got[0], sm=got[1];
      if(w){ var set={}, nm=[], wh=(w.wh||[]);
        wh.forEach(function(x){ if(x.hqYn==='Y'){ set[x.whCd]=1; nm.push(x.whNm); } });
        if(!nm.length) wh.forEach(function(x){ if(x.defaultYn==='Y'){ set[x.whCd]=1; nm.push(x.whNm); } });
        var q={}; (w.data||[]).forEach(function(d){ if(set[d.whCd]){ var k=String(d.prodCd||'').trim(); if(k) q[k]=(q[k]||0)+(+d.curQty||0); } });
        H.q=q; H.set=set; H.nm=nm.join('·'); }
      H.safe=(sm && sm.ok==='Y') ? (sm.data||{}) : null;
      H.st=2;
      if(typeof stkStatusRender==='function') stkStatusRender();
      if(typeof _stkLedPaint==='function' && typeof _stkLedRaw!=='undefined' && _stkLedRaw && _stkLedRaw.length) _stkLedPaint();
    });
    return H;
  }
  function stkHqQty(cd){ var H=stkHq(); return H.q ? Math.round(H.q[String(cd||'').trim()]||0) : null; }
  function stkHqSafe(cd){ var H=stkHq(); return H.safe ? Math.round(+H.safe[String(cd||'').trim()]||0) : 0; }
  window.stkHq=stkHq; window.stkHqQty=stkHqQty; window.stkHqSafe=stkHqSafe;
  /* ①총합계 줄의 본사 재고 합 — 지금 보는 목록(view) 기준 (서브코드 줄은 제 코드 몫이라 그대로 더한다 — 현재고 합과 같은 셈) */
  window.stkHqTot=function(view){ var H=stkHq(); if(!H.q) return ''; var t=0; (view||[]).forEach(function(r){ if(r && !r.__vg) t+=(stkHqQty(r.prodCd)||0); }); return _cnum(t); };
  function _stkCells(x, neg, sh){
    var po=(+x.poRemainQty||0)>0, safe=Math.round(Number(x.safeStock)||0)>0;
    return [
      { a:' style="text-align:right;color:#137a6c"', h:_cnum(x.inQty) },
      /* 반품 (2026-11-13) — 매입 반품(음수 입고)을 양수로. 0 이면 비운다(대부분 0 이라 0 을 다 찍으면 시끄럽다) */
      { a:' style="text-align:right;color:#c0392b"'+((+x.retQty||0)?' title="매입 반품 — 매입처로 되돌려 보낸 수량(현재고에서 빠짐)"':''), h:((+x.retQty||0)?_cnum(x.retQty):'') },
      { a:' style="text-align:right;color:#b06a00"', h:_cnum(x.outQty) },
      { a:' style="text-align:right;font-weight:700;color:'+((neg||sh)?'#c0392b':'#137a6c')+'"'+(sh?' title="적정재고 미달 — 적정 '+_cnum(sh.safe)+' · 가용 '+_cnum(sh.avail)+'(현재고+입고예정) · 부족 '+_cnum(sh.short)+'\n발주서 관리 [⚠ 추천 발주] 에서 한 번에 담을 수 있습니다"':'')+' ',
        h:_cnum(x.curQty)+(sh?' <span style="font-size:11px;font-weight:800">▼'+_cnum(sh.short)+'</span>':'') },
      /* 입고예정 (2026-09-16 P1-b 2단계) — 0 이면 비워 둔다(눈에 걸리는 건 「들어올 게 있다」 뿐이라서) */
      { a:' style="text-align:right;color:#b06a00"'+(po?' title="발주했는데 아직 안 들어온 수량 — 발주서 관리에서 잔량을 봅니다"':''), h:(po?_cnum(x.poRemainQty):'') },
      /* 적정재고 (2026-09-16) — 0(미설정)이면 비운다. 미달이면 현재고 칸이 빨강이 된다 */
      { a:' style="text-align:right;color:#6b7a89"', h:(safe?_cnum(x.safeStock):'') },
      /* 본사 재고 · 본사 적정 (2026-12-17) — 본사 창고 몫. 못 받았으면 비운다 */
      (function(){ var hq=stkHqQty(x.prodCd), H=stkHq(); return { a:' style="text-align:right;background:#f3f8fe;font-weight:700;color:'+((hq||0)<0?'#c0392b':'#1b4f86')+'"'+(H.nm?' title="본사 창고('+_cesc(H.nm)+') 재고 — 창고 칸과 상관없이 본사 몫"':''), h:(hq==null?'':_cnum(hq)) }; })(),
      (function(){ var hs=stkHqSafe(x.prodCd); return { a:' style="text-align:right;background:#f3f8fe;color:#4c6a8a" title="본사 적정재고 — 창고별재고관리 ▸ 창고별 재고현황에서 넣습니다"', h:(hs>0?_cnum(hs):'') }; })(),
      { a:' style="text-align:right"', h:_cnum(x.avgInPrice) },
      { a:' style="text-align:right"', h:_cnum(x.stockAmt) },
      { a:'', h:_fmtYmd(x.lastInDt) },
      { a:'', h:_fmtYmd(x.lastOutDt) }
    ];
  }
  /* ══ 품목별재고현황 ① 엑셀 출력 (2026-10-13 사용자 「품목별재고현황 엑셀출력 만들어줘」) ══
       · 내보내는 줄 = <지금 화면이 보는 목록 그대로>(stkStatusRender 가 남긴 window._stkView) — 검색어·창고·기준일·[매칭코드 있는 것만]·[적정재고 미달만]·매입처 검색이 그대로 걸린다.
         ★화면은 스크롤로 이어 붙이지만(264 / 844행) 엑셀은 <전부> 담는다 — DOM 이 아니라 자료에서 만든다.
       · 서브코드 줄 = 「서브」 + 주코드 칸(화면의 [주]/[서브] 두 줄 모양 대신 한 줄에 칸으로). 합계는 화면 총합계와 같은 셈(자기 줄만).
       · 맨 위 두 줄 = 제목·조회조건, 그 다음 머리줄·자료·총합계. 숫자는 숫자로(엑셀에서 다시 더할 수 있게). */
  /* ①엑셀·인쇄가 함께 쓰는 자료 (2026-12-17 사용자 「수정내용 (엑셀, 인쇄)도 적용」) — 머리·줄·소계·총합계를 한 번에 만든다. 인쇄가 엑셀과 다른 숫자를 찍지 않게 한 곳에서. */
  function _stkSheetData(){
    var view=window._stkView||[];
    if(!view.length){ (window._alertBox||alert)('내보낼 품목이 없습니다. 먼저 조회해 주세요.'); return null; }
    var rev=(typeof _stkAliasRev!=='undefined') ? _stkAliasRev : null;
    var num=function(v){ var x=Number(v); return isFinite(x) ? x : 0; };
    var ymd=function(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length>=8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : ''; };
    var val=function(id){ var e=document.getElementById(id); return e ? String(e.value||'').trim() : ''; };
    var chk=function(id){ var e=document.getElementById(id); return !!(e && e.checked); };
    var wch=function(s){ var w=0; String(s||'').split('').forEach(function(ch){ w+=(ch.charCodeAt(0)>255?1.8:1); }); return w; };
    var whE=document.getElementById('stkWh'), whOn=!!(whE && whE.value), whNm=(whE && whE.selectedIndex>=0) ? whE.options[whE.selectedIndex].text : '전 창고';
    var asOf=stkAsOfEff(val('stkAsOf')), q=val('stkSrch');   /* 오늘 이후 = 지금 재고(「현재」) */
    var compE=document.querySelector('.side-comp'), comp=compE ? String(compE.textContent||'').replace(/^[^0-9A-Za-z가-힣(]+/,'').trim() : '';
    var now=new Date(), p2=function(n){ return ('0'+n).slice(-2); };
    var today=now.getFullYear()+'-'+p2(now.getMonth()+1)+'-'+p2(now.getDate()), stamp=today+' '+p2(now.getHours())+':'+p2(now.getMinutes());
    var cond=['기준일 '+(asOf||'현재'), '창고 '+whNm];
    if(q) cond.push('검색 「'+q+'」');
    if(chk('stkOnlyAlias')) cond.push('매칭코드 있는 것만');
    if(chk('stkOnlyShort')) cond.push('적정재고 미달만');
    var grouped=(typeof _stkVen!=='undefined' && !!_stkVen);   // 화면이 [🏷 매입처별]이면 엑셀도 매입처마다 묶고 소계(보라)를 단다
    if(grouped && typeof _stkVenQ!=='undefined' && _stkVenQ) cond.push('매입처 「'+_stkVenQ+'」');
    var NC=18, E=function(n){ var a=[]; for(var i=0;i<n;i++) a.push(''); return a; };   /* 15→16 : 「반품」 열 (2026-11-13) */
    /* 마감장(거래처 매출장·마감 xlsClose)과 같은 꼴 — 맑은 고딕 10 · 제목 15 굵게(두 줄 병합) · 조회조건(밑줄) · 정보줄·머리글 하늘 · 소계 보라 · 총합계 크림 */
    var aoa=[ ['품목별재고현황'+(whOn?' ['+whNm+']':'')].concat(E(NC-1)), E(NC),
              ['조회조건 : '+cond.join(' · ')].concat(E(NC-1)),
              ['기준일 : '+(asOf||today+' (현재)'),'','','창고',whNm,'품목 '+view.length.toLocaleString()+'개','','','','','','','','','출력일자 : '+stamp,'','',comp],
              ['매입처','구분','주코드','품목코드','품목명','입고','반품','출고','현재고','입고예정','적정재고','미달','본사 재고','본사 적정','이동평균단가','재고금액','최근입고','최근출고'] ];   /* +본사 재고·본사 적정 (2026-12-17) */
    var kinds=['t','t','p','h','h'], red=[false,false,false,false,false], nmW=30, venW=10;
    var T={ i:0, r:0, o:0, c:0, p:0, a:0, h:0 };
    var push=function(r, venCell){
      var ms=(rev && typeof stkSubMains==='function') ? stkSubMains(r.prodCd, rev) : [];
      var sh=(typeof stkShortOf==='function') ? stkShortOf(r) : null, safe=Math.round(num(r.safeStock));
      aoa.push([ venCell, ms.length ? '서브' : '', ms.length ? ms[0].cd : '', String(r.prodCd||''), String(r.prodNm||''),
                 num(r.inQty), num(r.retQty)||'', num(r.outQty), num(r.curQty), num(r.poRemainQty)||'', safe>0 ? safe : '', sh ? num(sh.short) : '', (stkHqQty(r.prodCd)==null ? '' : stkHqQty(r.prodCd)), (stkHqSafe(r.prodCd)>0 ? stkHqSafe(r.prodCd) : ''),
                 num(r.avgInPrice), num(r.stockAmt), ymd(r.lastInDt), ymd(r.lastOutDt) ]);
      kinds.push('row'); red.push(num(r.curQty)<0 || !!sh);
      nmW=Math.max(nmW, Math.min(56, wch(r.prodNm)+2));
      T.i+=num(r.inQty); T.r+=num(r.retQty); T.o+=num(r.outQty); T.c+=num(r.curQty); T.p+=num(r.poRemainQty); T.a+=num(r.stockAmt); T.h+=(stkHqQty(r.prodCd)||0);
    };
    if(grouped){
      var g={}, order=[];
      view.forEach(function(r){ var k=String((r&&r.vendorCd)||'').trim(); if(!g[k]){ g[k]={ k:k, nm:(k ? (String(r.vendorNm||'').trim()||k) : '(매입처 없음)'), rows:[] }; order.push(g[k]); } g[k].rows.push(r); });
      order.sort(function(a,b){ if(!a.k !== !b.k) return a.k ? -1 : 1; return a.nm.localeCompare(b.nm,'ko'); });   // 화면 매입처별과 같은 차례
      order.forEach(function(o){
        var s={ i:T.i, r:T.r, o:T.o, c:T.c, p:T.p, a:T.a, h:T.h };
        o.rows.forEach(function(r, ix){ push(r, ix===0 ? o.nm : ''); });   // 매입처 이름은 묶음 첫 줄에만(마감장의 거래처 칸처럼)
        venW=Math.max(venW, Math.min(30, wch(o.nm)+2));
        aoa.push(['소계','','','',o.rows.length.toLocaleString()+'품목', T.i-s.i, (T.r-s.r)||'', T.o-s.o, T.c-s.c, (T.p-s.p)||'', '', '', (stkHq().q ? T.h-s.h : ''), '', '', T.a-s.a, '', '']);
        kinds.push('sub'); red.push(false);
      });
    } else {
      view.forEach(function(r){ push(r, String(r.vendorNm||'')); venW=Math.max(venW, Math.min(24, wch(r.vendorNm)+2)); });
    }
    aoa.push(['총합계','','','',view.length.toLocaleString()+'품목', T.i, T.r||'', T.o, T.c, T.p||'', '', '', (stkHq().q ? T.h : ''), '', '', T.a, '', '']); kinds.push('tot'); red.push(false);
    return { view:view, aoa:aoa, kinds:kinds, red:red, NC:NC, nmW:nmW, venW:venW, grouped:grouped, asOf:asOf, today:today, stamp:stamp, whOn:whOn, whNm:whNm, cond:cond, comp:comp };
  }
  function stkExcel(){
    ssLoadStyleXlsx(function(XLSXS){
      var LIB=XLSXS || window.XLSX, styled=!!XLSXS;            // 서식본을 못 불러오면 원본(무색)으로라도 저장
      if(!LIB || !LIB.utils){ (window._alertBox||alert)('엑셀 도구를 불러오지 못했습니다 — 화면을 새로 고친 뒤 다시 해 보세요.'); return; }
      var D=_stkSheetData(); if(!D) return;
      var view=D.view, aoa=D.aoa, kinds=D.kinds, red=D.red, NC=D.NC, nmW=D.nmW, venW=D.venW, grouped=D.grouped, asOf=D.asOf, today=D.today, whOn=D.whOn, whNm=D.whNm;
      var ws=LIB.utils.aoa_to_sheet(aoa);
      if(styled){
        var bd={ style:'thin', color:{ rgb:'000000' } }, box={ top:bd, bottom:bd, left:bd, right:bd }, FILL={ sub:'ECC7FF', tot:'FCF8E3' };
        for(var r=0;r<aoa.length;r++){ var k=kinds[r];
          for(var cc=0;cc<NC;cc++){ var ref=LIB.utils.encode_cell({ r:r, c:cc }); if(!ws[ref]) ws[ref]={ t:'s', v:'' };
            var st={ font:{ name:'맑은 고딕', sz:10 }, alignment:{ vertical:'center', wrapText:true } };
            if(k==='t'){ st.font={ name:'맑은 고딕', sz:15, bold:true }; st.alignment.horizontal='center'; }
            else if(k==='p'){ st.alignment.horizontal='left'; st.border={ bottom:bd }; }
            else if(k==='h'){ st.font.bold=true; st.alignment.horizontal='center'; st.fill={ fgColor:{ rgb:'D9EDF7' } }; st.border=box; }
            else {
              st.border=box; st.fill={ fgColor:{ rgb:(k==='row'?'FFFFFF':FILL[k]) } };
              st.alignment.horizontal = (cc>=5 && cc<=15) ? 'right' : ((k==='row' && (cc===0 || cc===4)) ? 'left' : 'center');   /* 숫자 칸 5~13 (반품 열로 한 칸 늘었다, 2026-11-13) */
              if(k!=='row') st.font.bold=true;
              if(k==='row' && cc===8 && red[r]) st.font.color={ rgb:'C0392B' };          // 현재고(8) — 음수·적정재고 미달은 빨강(화면과 같다)
              if(k==='row' && cc===6 && ws[ref].v!=='') st.font.color={ rgb:'C0392B' };  // 반품(6) — 빨강 (2026-11-13)
              if(k==='row' && cc===11 && ws[ref].v!=='') st.font.color={ rgb:'C0392B' }; // 미달(11)
              if(k==='row' && cc===12 && typeof ws[ref].v==='number' && ws[ref].v<0) st.font.color={ rgb:'C0392B' }; // 본사 재고(12) 음수 — 빨강 (2026-12-17)
              if(k==='row' && cc===1 && ws[ref].v==='서브') st.font.color={ rgb:'B06A00' };
              if(grouped && k==='row' && cc===0){ st.border= ws[ref].v ? { top:bd, left:bd, right:bd } : { left:bd, right:bd }; }   // 매입처 칸 = 묶음 안에서는 가로줄 없이
              if(ws[ref].t==='n') ws[ref].z='#,##0';
            }
            ws[ref].s=st; } }
      } else {
        for(var r2=5;r2<aoa.length;r2++) for(var c2=5;c2<=15;c2++){ var rf=LIB.utils.encode_cell({ r:r2, c:c2 }); if(ws[rf] && ws[rf].t==='n') ws[rf].z='#,##0'; }
      }
      ws['!merges']=[ { s:{ r:0, c:0 }, e:{ r:1, c:NC-1 } }, { s:{ r:2, c:0 }, e:{ r:2, c:NC-1 } },
                      { s:{ r:3, c:0 }, e:{ r:3, c:2 } }, { s:{ r:3, c:5 }, e:{ r:3, c:13 } }, { s:{ r:3, c:14 }, e:{ r:3, c:16 } } ];
      ws['!cols']=[{ wch:venW },{ wch:5 },{ wch:12 },{ wch:12 },{ wch:nmW },{ wch:9 },{ wch:8 },{ wch:9 },{ wch:9 },{ wch:9 },{ wch:8 },{ wch:6 },{ wch:9 },{ wch:9 },{ wch:11 },{ wch:13 },{ wch:10.5 },{ wch:10.5 }];
      ws['!rows']=aoa.map(function(a,i){ return { hpt:(i<2?18.75:16.5) }; });
      var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, '품목별재고현황');
      LIB.writeFile(wb, '품목별재고현황_'+(asOf||today).replace(/-/g,'')+(whOn ? '_'+whNm : '')+(grouped ? '_매입처별' : '')+'.xlsx');
      if(window._toast) _toast('📥 품목별재고현황 '+view.length.toLocaleString()+'품목을 엑셀로 저장했습니다'+(grouped?' (매입처별 소계)':'')+(styled?'':' — 서식 없이'),'success');
    });
  }
  window.stkExcel=stkExcel;
  /* ══ 인쇄 (2026-12-17 사용자 「수정내용 (엑셀, 인쇄)도 적용」) — 셸 iframe 이라 새 창에 그린다(trxStat·empWorkLog 와 같은 요령) ══
       · ① stkPrint = 엑셀과 같은 자료(_stkSheetData) — 본사 재고·본사 적정 포함, 매입처별이면 소계(보라)·총합계(크림).
       · ② stkLedPrint/stkLedXls = 화면에 그려진 ② 표를 그대로(기간·매칭코드 거름·달 합계 줄의 해당월재고·본사 포함). 머리 줄(본사 재고 등)은 조건 줄에. */
  function _stkPrintWin(title, html){
    var w=window.open('', '_blank'); if(!w){ (window._alertBox||alert)('팝업이 막혀 인쇄 창을 열지 못했습니다 — 이 사이트의 팝업을 허용해 주세요.'); return; }
    w.document.write('<!DOCTYPE html><html><head><meta charset="UTF-8"><title>'+_cesc(title)+'</title><style>'
      +'@page{size:A4 landscape;margin:8mm}body{font-family:"맑은 고딕","Malgun Gothic",sans-serif;font-size:10px;margin:0;color:#111}'
      +'h1{text-align:center;font-size:17px;margin:2px 0 6px}.per{margin:0 0 4px;font-size:10.5px;display:flex;justify-content:space-between;gap:10px}'
      +'table{border-collapse:collapse;width:100%}th,td{border:1px solid #8c96a0;padding:2px 4px;vertical-align:middle}td{white-space:nowrap}'
      +'th{background:#d9edf7;font-weight:700}thead{display:table-header-group}tr{page-break-inside:avoid}'
      +'td.r{text-align:right}td.c{text-align:center}td.l{text-align:left;white-space:normal}.red{color:#c0392b;font-weight:700}.hq{background:#eef5fd;color:#1b4f86}'
      +'tr.sub td{background:#ecc7ff;font-weight:700}tr.tot td{background:#fcf8e3;font-weight:800}tr.led-mon td{background:#fcf8e3!important}'
      +'button,.noprint{display:none!important}*{-webkit-print-color-adjust:exact;print-color-adjust:exact}'
      +'</style></head><body>'+html+'</body></html>');
    w.document.close(); setTimeout(function(){ w.focus(); w.print(); }, 300);
  }
  function stkPrint(){
    var D=_stkSheetData(); if(!D) return;
    var H=D.aoa[4], NUM=function(c){ return c>=5 && c<=15; }, HQ={12:1, 13:1};
    var fmt=function(v){ return (typeof v==='number') ? v.toLocaleString() : _cesc(v==null?'':v); };
    var body='';
    for(var r=5;r<D.aoa.length;r++){ var k=D.kinds[r], a=D.aoa[r];
      body+='<tr class="'+(k==='row'?'':k)+'">'+a.map(function(v, c){
        var cls=NUM(c) ? 'r' : ((k==='row' && (c===0||c===4)) ? 'l' : 'c');
        if(HQ[c]) cls+=' hq';
        if(k==='row' && ((c===8 && D.red[r]) || ((c===6||c===11) && v!=='') || (c===12 && typeof v==='number' && v<0))) cls+=' red';
        return '<td class="'+cls+'">'+fmt(v)+'</td>'; }).join('')+'</tr>'; }
    _stkPrintWin('품목별재고현황', '<h1>품목별재고현황'+(D.whOn?' ['+_cesc(D.whNm)+']':'')+'</h1>'
      +'<div class="per"><span>조회조건 : '+_cesc(D.cond.join(' · '))+' · 품목 '+D.view.length.toLocaleString()+'개</span><span>출력일자 : '+_cesc(D.stamp)+(D.comp?' · '+_cesc(D.comp):'')+'</span></div>'
      +'<table><thead><tr>'+H.map(function(t, c){ return '<th'+(HQ[c]?' style="background:#cfe2f7"':'')+'>'+_cesc(t)+'</th>'; }).join('')+'</tr></thead><tbody>'+body+'</tbody></table>');
  }
  window.stkPrint=stkPrint;
  /* ② 화면 표 → 칸 격자(rowspan·colspan 을 펴서) — 엑셀·인쇄 공용 */
  function _stkLedGrid(){
    var tb=document.querySelector('#stkLedgerBody table');
    if(!tb || !tb.tBodies.length || !tb.tBodies[0].rows.length){ (window._alertBox||alert)('위 ① 표에서 품목을 먼저 고르세요 — 그 품목의 수불 내역을 내보냅니다.'); return null; }
    var rows=[].slice.call(tb.rows), occ=[], grid=[], merges=[], kinds=[];
    var txt=function(td){ var c=td.cloneNode(true); [].forEach.call(c.querySelectorAll('button,.noprint'), function(b){ b.parentNode.removeChild(b); }); return String(c.textContent||'').replace(/\s+/g,' ').trim(); };
    rows.forEach(function(tr, ri){ grid[ri]=grid[ri]||[]; occ[ri]=occ[ri]||[];
      kinds[ri]=tr.parentNode.tagName==='THEAD' ? 'h' : (tr.classList.contains('led-mon') ? 'mon' : 'row');
      var ci=0;
      [].forEach.call(tr.cells, function(td){
        while(occ[ri][ci]) ci++;
        var rs=td.rowSpan||1, cs=td.colSpan||1, v=txt(td);
        if(/^-?[\d,]+(\.\d+)?$/.test(v) && /\d/.test(v)) v=Number(v.replace(/,/g,''));
        for(var y=0;y<rs;y++) for(var x=0;x<cs;x++){ occ[ri+y]=occ[ri+y]||[]; occ[ri+y][ci+x]=1; grid[ri+y]=grid[ri+y]||[]; grid[ri+y][ci+x]=(y||x)?'':v; }
        if(rs>1||cs>1) merges.push({ s:{ r:ri, c:ci }, e:{ r:ri+rs-1, c:ci+cs-1 } });
        ci+=cs; }); });
    var nc=0; grid.forEach(function(g){ nc=Math.max(nc, g.length); }); grid.forEach(function(g){ for(var i=0;i<nc;i++) if(g[i]==null) g[i]=''; });
    var hd=document.getElementById('stkLedgerHead'), ht='';
    if(hd){ var c=hd.cloneNode(true); [].forEach.call(c.querySelectorAll('button,a'), function(b){ b.parentNode.removeChild(b); }); ht=String(c.textContent||'').replace(/\s+/g,' ').trim(); }
    var on=document.querySelector('#stkLedMonBox .btn-teal'), per=on ? String(on.textContent||'').trim() : '';
    return { tb:tb, grid:grid, merges:merges, kinds:kinds, nc:nc, head:ht, per:per };
  }
  function stkLedPrint(){
    var G=_stkLedGrid(); if(!G) return;
    var c=G.tb.cloneNode(true);
    [].forEach.call(c.querySelectorAll('button,.noprint'), function(b){ b.parentNode.removeChild(b); });
    [].forEach.call(c.querySelectorAll('a'), function(a){ var s=document.createElement('span'); s.textContent=a.textContent; a.parentNode.replaceChild(s, a); });
    var now=new Date(), p2=function(n){ return ('0'+n).slice(-2); };
    _stkPrintWin('선택 품목 수불 내역', '<h1>선택 품목 수불 내역</h1>'
      +'<div class="per"><span>'+_cesc(G.head)+(G.per?' · 기간 '+_cesc(G.per):'')+'</span><span>출력일자 : '+now.getFullYear()+'-'+p2(now.getMonth()+1)+'-'+p2(now.getDate())+' '+p2(now.getHours())+':'+p2(now.getMinutes())+'</span></div>'
      +c.outerHTML);
  }
  window.stkLedPrint=stkLedPrint;
  function stkLedXls(){
    var G=_stkLedGrid(); if(!G) return;
    ssLoadStyleXlsx(function(XLSXS){
      var LIB=XLSXS || window.XLSX, styled=!!XLSXS;
      if(!LIB || !LIB.utils){ (window._alertBox||alert)('엑셀 도구를 불러오지 못했습니다 — 화면을 새로 고친 뒤 다시 해 보세요.'); return; }
      var NC=G.nc, E=function(n){ var a=[]; for(var i=0;i<n;i++) a.push(''); return a; };
      var now=new Date(), p2=function(n){ return ('0'+n).slice(-2); }, stamp=now.getFullYear()+'-'+p2(now.getMonth()+1)+'-'+p2(now.getDate())+' '+p2(now.getHours())+':'+p2(now.getMinutes());
      var aoa=[ ['선택 품목 수불 내역'].concat(E(NC-1)), E(NC), [G.head+(G.per?' · 기간 '+G.per:'')+' · 출력일자 '+stamp].concat(E(NC-1)) ].concat(G.grid);
      var off=3, ws=LIB.utils.aoa_to_sheet(aoa);
      ws['!merges']=[ { s:{ r:0, c:0 }, e:{ r:1, c:NC-1 } }, { s:{ r:2, c:0 }, e:{ r:2, c:NC-1 } } ]
        .concat(G.merges.map(function(m){ return { s:{ r:m.s.r+off, c:m.s.c }, e:{ r:m.e.r+off, c:m.e.c } }; }));
      if(styled){
        var bd={ style:'thin', color:{ rgb:'000000' } }, box={ top:bd, bottom:bd, left:bd, right:bd };
        for(var r=0;r<aoa.length;r++){ var k=(r<off) ? (r<2?'t':'p') : G.kinds[r-off];
          for(var cc=0;cc<NC;cc++){ var ref=LIB.utils.encode_cell({ r:r, c:cc }); if(!ws[ref]) ws[ref]={ t:'s', v:'' };
            var s2={ font:{ name:'맑은 고딕', sz:10 }, alignment:{ vertical:'center', wrapText:true } };
            if(k==='t'){ s2.font={ name:'맑은 고딕', sz:15, bold:true }; s2.alignment.horizontal='center'; }
            else if(k==='p'){ s2.alignment.horizontal='left'; s2.border={ bottom:bd }; }
            else if(k==='h'){ s2.font.bold=true; s2.alignment.horizontal='center'; s2.fill={ fgColor:{ rgb:'D9EDF7' } }; s2.border=box; }
            else { s2.border=box; s2.alignment.horizontal=(ws[ref].t==='n') ? 'right' : 'left';
              if(k==='mon'){ s2.fill={ fgColor:{ rgb:'FCF8E3' } }; s2.font.bold=true; }
              if(ws[ref].t==='n'){ ws[ref].z='#,##0'; if(ws[ref].v<0) s2.font.color={ rgb:'C0392B' }; } }
            ws[ref].s=s2; } }
      }
      var W=[]; for(var c2=0;c2<NC;c2++){ var w=6; G.grid.forEach(function(g, gi){ if(G.kinds[gi]!=='mon'){ var t=String(g[c2]==null?'':g[c2]); var n=0; t.split('').forEach(function(ch){ n+=(ch.charCodeAt(0)>255?1.8:1); }); w=Math.max(w, Math.min(40, n+2)); } }); W.push({ wch:w }); }
      ws['!cols']=W;
      var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, '수불내역');
      var cd=(String(G.head).match(/^\S+/)||[''])[0];
      LIB.writeFile(wb, '수불내역_'+cd+'_'+stamp.slice(0,10).replace(/-/g,'')+'.xlsx');
      if(window._toast) _toast('📥 수불 내역 '+(G.grid.length-1).toLocaleString()+'줄을 엑셀로 저장했습니다'+(styled?'':' — 서식 없이'),'success');
    });
  }
  window.stkLedXls=stkLedXls;
  function stkNumTds(r, neg, sh){
    var own=_stkCells(r, neg, sh);
    var ms=stkSubMains(r.prodCd, (typeof _stkAliasRev!=='undefined') ? _stkAliasRev : null);
    var M = ms.length ? stkMainRow(ms[0].cd) : false;
    if(!ms.length || M===false) return own.map(function(c){ return '<td'+c.a+'>'+c.h+'</td>'; }).join('');
    var top = M ? _stkCells(M, (+M.curQty||0)<0, stkShortOf(M)) : null;
    var tip=' title="윗줄 = 주코드 '+_cesc(ms[0].cd)+' 의 재고 · 아랫줄 = 서브코드 '+_cesc(r.prodCd)+' 자신의 것 (합계에는 아랫줄만 들어갑니다)"';
    return own.map(function(c, i){
      var t=top ? top[i] : { a:c.a.replace(/ title="[^"]*"/,'').replace(/color:#c0392b/,'color:#137a6c'), h:'<span style="color:#9aa7b3;font-weight:400">…</span>' };
      var red=(i===3 && neg) ? '#c0392b' : '#8a97a4';   /* 3 = 현재고 칸 (반품 열이 끼어 2→3, 2026-11-13) */
      return '<td'+t.a+(/ title="/.test(t.a)?'':tip)+'><div>'+(t.h||'&nbsp;')+'</div>'
           + '<div style="margin-top:2px;color:'+red+';font-weight:400">'+(c.h||'&nbsp;')+'</div></td>';
    }).join('');
  }

  /* ══ 재고현황 ① — 검색에 <서브코드 상품>이 걸리면 그 <주코드 줄>로 바꿔 보인다 (2026-09-30 「주코드 찾을 때처럼 동일하게」) ══
       코드(1000782041)로 찾으면 stkStatusLoad 가 주코드로 바꿔 찾아 「[주] ▼ 9904012901 558·497·61 + [서브] ↳」 로 나오는데,
       이름(뜨돈)으로 찾으면 서버가 <이름이 걸린 상품> = 서브코드 상품을 그대로 돌려줘 0·0·0 줄로 보였다 — 같은 물건인데 찾는 말에 따라 화면이 달랐다.
       · stkStatusRender 가 그릴 때마다 부른다 : _stkRows 안의 서브코드 줄을 주코드 줄(stkMainRow — 지금 목록 → 전체 목록 → 그 코드로 한 번)로 <제자리에서> 갈아 끼운다.
         같은 주코드에 서브가 여럿 걸려도 주코드 줄은 하나. 주코드 줄이 이미 목록에 있으면 서브 줄만 뺀다.
       · ★배열을 새로 만들지 않고 내용만 바꾼다(_stkRows 가 그대로여야 _stkIdx 가 캐시를 안 버린다 — 새 배열이면 끝없이 다시 읽는다).
       · ★서브코드 자신에게 입고·출고·재고가 남아 있는 줄은 <빼지 않는다> — 갈라진 재고라 숨기면 안 된다(주코드 줄 뒤에 종전 두 줄 모양으로 남는다).
       · 주코드 줄을 읽는 동안·못 찾은 서브 줄은 그대로 둔다(종전 두 줄 모양). 도착하면 _stkRepaint 가 다시 그리며 그때 바뀐다.
       · 총합계·요약줄·② 수불 내역(줄 클릭)은 _stkRows 를 보므로 바뀐 주코드 줄 기준이 된다 = 주코드로 찾았을 때와 같다.
       · 어느 서브코드 때문에 나온 줄인지 : 요약줄 끝(stkSwTxt)과 품목명 옆 작은 표시(stkSwTag). */
  function stkMainize(){
    var rev=(typeof _stkAliasRev!=='undefined') ? _stkAliasRev : null;
    if(!rev || typeof _stkRows==='undefined' || !_stkRows || !_stkRows.length) return;
    var F=_stkIdx(), has={}, out=[], chg=false;
    F.sw=F.sw||{};                                      // 주코드 → [바꿔 넣은 서브코드]
    _stkRows.forEach(function(r){ has[String(r.prodCd||'').trim()]=1; });
    var put={};                                         // 이번에 out 에 넣은 코드
    _stkRows.forEach(function(r){
      var k=String(r.prodCd||'').trim(), ms=stkSubMains(k, rev);
      if(!ms.length){ if(!put[k]){ put[k]=1; out.push(r); } else chg=true; return; }
      var M=stkMainRow(ms[0].cd);
      if(!M){ if(!put[k]){ put[k]=1; out.push(r); } return; }          // 읽는 중(null) · 못 찾음(false) → 그대로
      var mk=String(M.prodCd||'').trim();
      if(!put[mk] && !has[mk]){ put[mk]=1; out.push(M); F.here[mk]=M; chg=true; }   // 주코드 줄이 목록에 없으면 이 자리에 넣는다(이미 있으면 제 자리에서 나온다)
      var l=F.sw[mk]||(F.sw[mk]=[]); if(l.indexOf(k)<0) l.push(k);
      if((+r.inQty||0) || (+r.retQty||0) || (+r.outQty||0) || (+r.curQty||0) || (+r.stockAmt||0)){ if(!put[k]){ put[k]=1; out.push(r); } }   // 제 재고가 남은 서브 줄은 남긴다
      else chg=true;
    });
    if(!chg) return;
    _stkRows.length=0; for(var i=0;i<out.length;i++) _stkRows.push(out[i]);
  }
  function _stkSw(){ return (_stkFull && typeof _stkRows!=='undefined' && _stkFull.rows===_stkRows && _stkFull.sw) || null; }
  /* 요약줄 끝 — 「서브코드 N개 → 주코드 줄로 보여 줍니다」 (툴팁에 짝 목록) */
  function stkSwTxt(){
    var sw=_stkSw(); if(!sw) return '';
    var n=0, tip=[]; Object.keys(sw).forEach(function(m){ sw[m].forEach(function(s){ n++; if(tip.length<20) tip.push(s+' → '+m); }); });
    if(!n) return '';
    return ' · <span style="color:#b06a00" title="'+_cesc(tip.join(String.fromCharCode(10))+(n>tip.length?(String.fromCharCode(10)+'… 외 '+(n-tip.length)+'개'):'')).replace(/"/g,'&quot;')
         +'">서브코드 <b>'+n+'</b>개는 주코드 줄로 보여 줍니다</span>';
  }
  /* 품목명 옆 — 이 주코드 줄이 어느 서브코드 때문에 나왔는지 */
  function stkSwTag(cd){
    var sw=_stkSw(), l=sw && sw[String(cd||'').trim()];
    if(!l || !l.length) return '';
    return ' <span style="color:#b06a00;font-size:11px;border:1px solid #f0d9b5;border-radius:8px;padding:0 6px;white-space:nowrap" title="찾은 말이 이 주코드의 서브코드에 걸렸습니다 — 재고는 주코드로 잡히므로 주코드 줄로 보여 줍니다&#10;'
         + _cesc(l.join(', '))+'">서브 '+_cesc(l[0])+(l.length>1?(' 외 '+(l.length-1)):'')+' 로 찾음</span>';
  }

  /* ══ 재고현황 ① ↔ ② 높이 막대 (2026-09-30 「이 부분 막대로 하단 조절 가능하게」) ══
       ①표 아래 행수 안내줄(#stkStatusPager) 밑에 막대 — 아래로 끌면 ①이 늘고(②가 줄고) 위로 끌면 ①이 준다. [▲ 줄이기][▼ 늘리기] 120px · 더블클릭 = 자동.
       · 종전(자동) : _stkLedFit(JSP)이 ② 내용이 쓰는 만큼(상한 380)을 떼고 나머지를 ①에 줬다 — ② 내용이 많으면 ①이 240px 까지 줄어 고른 줄이 밀렸다.
       · 막대로 고르면 그 높이가 ①의 상한(max-height)이 된다 — localStorage konetStkTopH(CSS px). ②는 종전대로 남은 화면을 채운다(_stkLedFit 뒷부분).
         ★height 가 아니라 max-height — 줄이 적으면 표는 그만큼만 차지한다(빈 상자를 만들지 않는다). 공용 ui-gridgrip.js 를 안 쓴 이유 : 그쪽은 height!important 를 걸어
           [위로 펼치기](_stkTopFitSel — ①을 고른 줄만 남게 줄임)가 안 먹는다. 높이를 정하는 곳은 여전히 _stkLedFit 하나다(이 함수는 값만 돌려준다).
       · 범위 = 110px ~ (② 가 최소 180px + 제목·머리줄을 쓸 수 있는 데까지). 창이 작아지면 그만큼만 줄여 보이고 저장값은 그대로.
       · 끄는 거리 = 화면 px ÷ 글자 배율(--kz) — 패널에 zoom 이 걸려 있다.
     ★고른 줄이 가려지지 않게 (같은 날 「하단 내용이 많으면 위로 올라와 상단 선택 내용이 가려짐」) — 줄을 누르면 ②가 채워지며 ①이 줄어 방금 고른 줄이 상자 밖으로 나갔다.
       ⇒ ① 높이를 잡을 때마다(stkSelKeep) 고른 줄(.stk-on)과 그에 딸린 ↳ 줄이 머리글·총합계 줄 밑 ~ 상자 바닥 사이에 들어오게 <모자란 만큼만> 스크롤한다. 이미 보이면 안 움직인다. */
  var STK_TOPKEY='konetStkTopH', STK_TOPMIN=110, STK_TOPSTEP=120, _stkTopDrag=null;
  function _stkTopUser(){ if(_stkTopDrag!=null) return _stkTopDrag; try{ var v=parseFloat(localStorage.getItem(STK_TOPKEY)); return (v>0)?v:null; }catch(e){ return null; } }
  function _stkTopSave(v){ try{ if(v==null) localStorage.removeItem(STK_TOPKEY); else localStorage.setItem(STK_TOPKEY, String(Math.round(v))); }catch(e){} }
  function _stkTopClamp(v, avail){ return Math.round(Math.max(STK_TOPMIN, Math.min(v, Math.max(STK_TOPMIN, avail-310)))); }   /* 310 = ② 제목·머리줄 130 + 최소 180 — 자동 배분이 ①에 주는 최대와 같다(자동보다 크게는 못 늘린다) */
  /* _stkLedFit(JSP) 이 부른다 : auto = 자동 배분 값 · avail = ① 상자 꼭대기에서 화면 바닥까지(CSS px). 돌려주는 값 = ①의 max-height(px) */
  function stkTopH(w, auto, avail){
    stkTopBar(w);
    setTimeout(function(){ stkSelKeep(w); }, 0);          // 높이가 바뀐 <뒤에> 고른 줄 자리를 본다
    var u=_stkTopUser(), b=document.getElementById('stkTopGrip');
    if(b) b.className='stk-grip'+((u>0)?' fix':'')+((_stkTopDrag!=null)?' on':'');
    return (u>0) ? _stkTopClamp(u, avail) : auto;
  }
  function stkTopBar(w){
    if(document.getElementById('stkTopGrip')) return;
    var pg=document.getElementById('stkStatusPager'); if(!w || !pg || !pg.parentNode) return;
    if(!document.getElementById('stkGripCss')){
      var st=document.createElement('style'); st.id='stkGripCss';
      st.textContent='.stk-grip{position:relative;height:16px;margin-top:3px;display:flex;align-items:center;justify-content:center;cursor:ns-resize;user-select:none;border-radius:6px;background:#f3f6f8}'
        +'.stk-grip:hover,.stk-grip.on{background:#dff0eb}'
        +'.stk-grip i{display:block;width:64px;height:4px;border-radius:2px;background:#b9c6d2;pointer-events:none}'
        +'.stk-grip:hover i,.stk-grip.on i,.stk-grip.fix i{background:#137a6c}'
        +'.stk-grip em{position:absolute;left:8px;top:0;line-height:16px;font-size:11px;font-style:normal;font-weight:700;color:#0f6b5e;display:none;pointer-events:none;white-space:nowrap}'
        +'.stk-grip.fix em{display:block}'
        +'.stk-grip span{position:absolute;right:4px;top:0;display:flex;gap:4px}'
        +'.stk-grip b{height:16px;line-height:14px;padding:0 7px;font-size:11px;font-weight:700;color:#37475a;background:#fff;border:1px solid #cfd8e3;border-radius:4px;cursor:pointer;white-space:nowrap}'
        +'.stk-grip b:hover{border-color:#137a6c;color:#137a6c}';
      (document.head||document.documentElement).appendChild(st);
    }
    var bar=document.createElement('div'); bar.id='stkTopGrip'; bar.className='stk-grip';
    bar.title='끌어서 위(① 현재고)·아래(② 수불 내역) 높이 조절 — 아래로 = 위 표 늘리기 · 위로 = 줄이기 · 더블클릭 = 자동';
    bar.innerHTML='<em>높이 고정 · 더블클릭 = 자동</em><i></i><span><b data-d="-1" title="위 표 줄이기 (120px) — 아래 수불 내역이 그만큼 늘어납니다">▲ 줄이기</b>'
      +'<b data-d="1" title="위 표 늘리기 (120px) — 아래 수불 내역이 그만큼 줄어듭니다">▼ 늘리기</b></span>';
    pg.parentNode.insertBefore(bar, pg.nextSibling);
    function cur(){ var r=w.getBoundingClientRect(); return (r.height>0) ? r.height/kzF() : (parseFloat(w.style.maxHeight)||240); }   // 지금 <보이는> 높이(CSS px)
    function fit(){ if(typeof _stkLedFit==='function') _stkLedFit(); }
    function busy(){ return w._savedMax!=null; }        // [위로 펼치기] 중 — ①은 고른 줄만 남게 줄여 둔 상태라 건드리지 않는다
    bar.addEventListener('mousedown', function(e){
      if(e.button!==0 || busy()) return;
      if(e.target && e.target.closest && e.target.closest('b')) return;
      e.preventDefault();
      var sy=e.clientY, h0=cur(), kz=kzF();
      _stkTopDrag=h0; document.body.style.cursor='ns-resize';
      function mv(ev){ _stkTopDrag=Math.max(STK_TOPMIN, h0+(ev.clientY-sy)/kz); fit(); }
      function up(){
        document.removeEventListener('mousemove', mv); document.removeEventListener('mouseup', up);
        document.body.style.cursor='';
        var v=_stkTopDrag, moved=Math.abs(v-h0)>=2; _stkTopDrag=null;
        if(moved) _stkTopSave(parseFloat(w.style.maxHeight)||v);   // 실제로 걸린(범위 안으로 조인) 값을 남긴다. 안 움직였으면(그냥 누름·더블클릭) 저장 안 함
        fit();
      }
      document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up);
    });
    bar.addEventListener('click', function(e){
      var b=e.target && e.target.closest && e.target.closest('b[data-d]'); if(!b || busy()) return;
      _stkTopSave(Math.max(STK_TOPMIN, cur()+parseInt(b.getAttribute('data-d'),10)*STK_TOPSTEP)); fit();
      _stkTopSave(parseFloat(w.style.maxHeight)||null);           // 범위에 걸려 덜 움직였으면 그 값으로
    });
    bar.addEventListener('dblclick', function(e){
      if(e.target && e.target.closest && e.target.closest('b')) return;
      if(busy()) return;
      _stkTopSave(null); fit();
    });
  }
  /* ★② 선택 품목 수불 내역 — 달마다 합계 줄 (2026-11-18 사용자 그림 「해당 품목코드 월별마다 합계 찍어줘요 — 헤더 표시 수량합계」 : 머리글 수량·단가·금액에 밑줄).
       줄(rows)은 그대로 두고, 그 달의 첫 줄 앞에 그 달의 «구분별» 합계 줄을 끼운다 — 입고·출고·조정·반품은 뜻이 달라 한 숫자로 안 합친다(구분마다 한 줄).
       칸은 머리글 그대로 : 일자 자리 「▣ 2026-10 합계」 · 품목코드 자리 「총합계」 · 구분 · 수량 합 · (단가 빈 칸) · 금액 합 · 「n건」. 13칸 = 1 + 1 + 1 + 1 + 1 + 1 + 7.
       ★총합계(같은 날 사용자 그림 — 달 이름 옆 빈 칸에 표시 「표시에 총합계 표시」) = 그 달의 «재고 증감» = 입고 − 출고 ± 조정 ± 반품.
         부호는 현재고를 세는 SQL 과 같다(IO_GB I·R·A 는 +수량, O 는 −수량 — selectStockMstList·recalcStockMst). 구분 줄을 그냥 더한 값이 아니다
         (입고 96,000 · 출고 36,700 · 조정 50,546 → 96,000 − 36,700 + 50,546 = 109,846). 셈 식은 칸의 말풍선에 적는다.
       · 줄 차례가 최근 날짜부터라 합계 줄이 그 달 맨 위에 선다(이 프로그램의 소계 자리 = 묶음 맨 앞).
       · ↳ 대체출고 하위 줄은 윗줄을 나눠 보인 것이라 안 센다(rowFn 이 그린다 — 여기서는 rows 만 센다).
       · 기간 단추·매칭코드로 거른 상태면 «화면에 보이는 줄»만 센다(_stkLedPaint 가 거른 rows 를 준다).
       JSP(_stkLedPaint)는 rows.map(…).join('') 을 stkLedMon(rows, …) 으로 바꿔 부를 뿐이다(줄 수 불변 — _jspService 한계). */
  function stkLedMon(rows, rowFn){
    var ym=function(l){ return String((l&&l.trxDt)||'').replace(/[^0-9]/g,'').slice(0,6); };
    var sums={}, ord={}, net={};
    rows.forEach(function(l){ var k=ym(l), g=stkLedIo(l);   /* 창고 이동은 「이동출고 / 이동입고」로 따로 묶는다 (2026-12-16) */
      net[k]=(net[k]||0)+((l.ioGb==='O') ? -(+l.qty||0) : (+l.qty||0));   /* 재고 증감 — 출고만 빼고 나머지(입고·반품·조정)는 수량의 부호대로 */
      var m=sums[k]||(sums[k]={}), o=ord[k]||(ord[k]=[]);
      if(!m[g]){ m[g]={q:0, a:0, n:0, l:l, sg:0}; o.push(g); }
      m[g].q+=(+l.qty||0); m[g].a+=(+l.amt||0); m[g].n++; m[g].sg+=((l.ioGb==='O') ? -(+l.qty||0) : (+l.qty||0));
      /* 조정 줄의 «전 → 후»(서버 adjBef·adjAft) — 달 합계 줄의 「조정 +58」 옆에 수정재고를 적으려고 모은다. 줄 차례가 최근부터라 [0] 이 그 달의 마지막 조정 */
      if(l.ioGb==='A' && l.adjBef!=null && l.adjAft!=null) (m[g].adj||(m[g].adj=[])).push({d:String(l.trxDt||''), b:+l.adjBef||0, a:+l.adjAft||0}); });
    /* ★해당월재고 (2026-11-22 사용자 그림 — 달 합계 줄 오른쪽 빈 자리에 동그라미 「그때 그때 입고, 출고 현재고 표시」 · 「현재고 → 해당월재고 로」)
         = 그 달 말까지의 재고 = 원장 «전체»(_stkLedRaw)를 처음부터 그 달까지 더한 값(입고·반품·조정 +, 출고 −).
         화면에 보이는 줄(rows)이 아니라 전체로 센다 — 기간 단추(1~12개월)로 옛 달을 가려도 그 달 말 재고는 같아야 한다.
         매칭코드로 걸러 보는 중(_stkLedExt)이거나 원장을 못 받았으면 재고는 안 보이고 입고·출고만 보인다. */
    var bal=null, hqBal=null, raw=(typeof _stkLedRaw!=='undefined' && _stkLedRaw) || null;
    if(raw && raw.length && !(typeof _stkLedExt!=='undefined' && _stkLedExt)){
      var mv={}; raw.forEach(function(l){ var k=ym(l); mv[k]=(mv[k]||0)+((l.ioGb==='O') ? -(+l.qty||0) : (+l.qty||0)); });
      var acc=0; bal={}; Object.keys(mv).sort().forEach(function(k){ acc+=mv[k]; bal[k]=acc; });
      /* 본사 몫 (2026-12-17) — 같은 셈을 본사 창고 줄만 */
      var H=(typeof stkHq==='function') ? stkHq() : null;
      if(H && H.set){ var hv={}; Object.keys(mv).forEach(function(k){ hv[k]=0; }); raw.forEach(function(l){ if(H.set[String(l.whCd||'')]){ var k=ym(l); hv[k]+=((l.ioGb==='O') ? -(+l.qty||0) : (+l.qty||0)); } });
        var ha=0; hqBal={}; Object.keys(hv).sort().forEach(function(k){ ha+=hv[k]; hqBal[k]=ha; }); }
    }
    var done={}, h='';
    rows.forEach(function(l, i){ var k=ym(l);
      if(!done[k]){ done[k]=1; h+=stkLedMonHead(k, sums[k], ord[k], net[k]||0, (bal && k.length===6 && bal[k]!=null) ? bal[k] : null, (hqBal && k.length===6 && hqBal[k]!=null) ? hqBal[k] : null); }
      h+=rowFn(l, i); });
    return h;
  }
  /* ★② 수불 내역 수량 칸 — 조정 줄은 «전 → 후» 를 앞에 붙인다 (2026-11-22 사용자 「수불 내역에 조정 전 → 후 수량도 보이게」).
       조정 줄의 수량은 «증감»이다(재고 30 을 31 로 맞추면 1) — 그대로 두면 「1 을 입력했다」로 읽힌다(실제로 그렇게 물어 왔다).
       서버가 조정 이력에서 가져온 adjBef·adjAft 가 있을 때만 「30 → 31」 알약 + 부호 붙은 증감(+1), 없으면(옛 서버·이력 없는 조정·다른 구분) 종전 글자 그대로.
       JSP 는 그 칸의 _cnum(l.qty) 를 이 함수로 바꿔 부를 뿐이다(줄 수 불변). */
  /* ★「수정재고에 포함」 — 최근 조정 «위»에 보이지만 조정할 때 이미 재고에서 빠져 있던 출고 (2026-11-22 사용자 「조정 때 이미 반영된 출고 표시해줘」).
       원장 일자는 납기일자라, 납기 하루 전에 올라온 발주현황표의 출고는 조정 줄(조정한 날) 위에 보여도 그 조정의 「전」 재고에 이미 들어 있다
       (1000713440 : 09-18 납기분이 09-17 08:55 에 올라옴 · 조정 09:48 — 「후 26 − 위 출고 2 = 24」로 읽혔는데 현재고는 25).
       판별 = 그 줄의 원천(발주현황표·정산서)이 «처음 올라온 때»(서버 srcDttm) < 최근 조정을 저장한 때(그 조정 줄의 regDttm) · 그리고 목록에서 그 조정 줄보다 위.
       원장 줄의 regDttm 은 정산서로 바뀌거나 재집계 때마다 새로 찍혀 못 쓴다(그래서 서버가 원천의 첫 등록 시각을 따로 준다). srcDttm 이 없으면(옛 서버·판매전표) 표시 없음.
       · stkLedLast = 가장 최근 조정 줄(전·후 값이 있는 첫 조정)과 그 자리 · stkLedIsPre = 위 판별 · stkLedPre = 수량 앞 회색 표. */
  function stkLedLast(){
    var raw=(typeof _stkLedRaw!=='undefined' && _stkLedRaw) || [];
    for(var i=0;i<raw.length;i++){ var x=raw[i]; if(x && x.ioGb==='A' && x.adjBef!=null && x.adjAft!=null) return { row:x, idx:i, raw:raw }; }
    return null;
  }
  function stkLedIsPre(l, L){
    if(!l || l.ioGb!=='O' || !l.srcDttm || !L || !L.row.regDttm) return false;
    if(String(l.srcDttm) >= String(L.row.regDttm)) return false;                 /* 'YYYY-MM-DD HH:MM:SS' 글자 비교 */
    for(var i=0;i<L.idx;i++){ var x=L.raw[i]; if(x===l || (x && l.ledgerSeq!=null && String(x.ledgerSeq)===String(l.ledgerSeq))) return true; }
    return false;                                                                 /* 조정 줄보다 아래(더 옛 일자)는 원래 「전」 몫이라 표시할 일이 없다 */
  }
  function stkLedPre(l){
    var L=stkLedLast(); if(!stkLedIsPre(l, L)) return '';
    return '<span class="led-pre" style="display:inline-block;margin-right:6px;padding:0 5px;border-radius:9px;background:#eef1f4;color:#5a6b7a;border:1px solid #cfd8e3;font-size:10.5px;font-weight:700;white-space:nowrap"'
         + ' title="이 출고는 '+String(l.srcDttm).slice(0,16)+' 에 이미 올라와 있었습니다 — 최근 조정('+String(L.row.regDttm).slice(0,16)+') 전이라, 그때 맞춘 수정재고에 이미 들어 있습니다. 재고를 셀 때 다시 빼지 않습니다.">수정재고에 포함</span>';
  }
  /* ★② 수불 내역 등록일시 칸 — 출고 줄은 «처음 올린 시간»을 앞에, 재고 줄이 다시 만들어진 때는 뒤에 작게 「↻ 09-21 11:13」
       (2026-11-22 사용자 그림 「표시가 21일 나중인데 맞나요 — 이전이라고 했는데」 → 「네, 같이 표시」).
       원장 출고 줄의 regDttm 은 정산서가 오거나 [출고반영 재집계]를 돌릴 때마다 새로 찍힌다 — 09-17 08:55 에 올라온 09-18 납기분이 「09-21 11:13」으로 보여
       «조정(09-17 09:48) 뒤에 나간 출고»로 읽혔다. 처음 올린 시간(서버 srcDttm)이 있고 regDttm 보다 이르면(분 단위) 그것을 앞에 진하게,
       같거나 없으면(옛 서버 · 판매전표 · 입고·조정 줄) 종전 글자 그대로. JSP 는 그 칸의 _cesc(l.regDttm) 을 이 함수로 바꿔 부를 뿐이다(줄 수 불변). */
  function stkLedReg(l){
    var esc=function(v){ v=(v==null?'':String(v)); return (typeof _cesc==='function') ? _cesc(v) : v; };
    if(!l) return '';
    var r=String(l.regDttm||''), s=String(l.srcDttm||'');
    if(l.ioGb!=='O' || !s || !r || s.slice(0,16) >= r.slice(0,16)) return esc(r);
    return '<span style="white-space:nowrap"><span class="led-src" style="color:#48606f;font-weight:600" title="이 출고의 발주현황표·정산서를 처음 올린 시간 '+esc(s)+' — 재고에서는 이때부터 빠져 있었습니다">'+esc(s)+'</span>'
         + ' <span class="led-re" style="font-size:11px" title="이 재고 줄이 다시 만들어진 때 '+esc(r)+' (정산서 도착 · 출고반영 재집계) — 출고가 이때 나간 것이 아닙니다">↻ '+esc(r.slice(5,16))+'</span></span>';
  }
  /* ★② 수불 내역 등록자 칸 — 출고 줄은 «처음 올린 사람»을 앞에, 재고 줄을 다시 만든 사람(정산서를 올렸거나 재집계를 돌린 사람)은 뒤에 작게 「↻ 마스터」
       (2026-11-22 사용자 그림 「자동출고 마스터로 되었는데 맞는지」 → 「네, 같이 보여줘」). 등록일시 칸(stkLedReg)과 같은 모양·같은 뜻이다 —
       앞 = 발주현황표·정산서를 처음 올린 때/사람 · 뒤 ↻ = 재고 줄이 다시 만들어진 때/사람. 두 사람이 같거나 처음 올린 사람을 모르면(옛 서버 · 판매전표 · 입고·조정 줄) 종전 글자 그대로.
       JSP 는 그 칸의 _cesc(l.regUserNm||l.regUser||'') 을 이 함수로 바꿔 부를 뿐이다(줄 수 불변). */
  function stkLedUser(l){
    var esc=function(v){ v=(v==null?'':String(v)); return (typeof _cesc==='function') ? _cesc(v) : v; };
    if(!l) return '';
    var ru=String(l.regUser||'').trim(), su=String(l.srcUser||'').trim(), nm=esc(l.regUserNm||l.regUser||'');
    if(l.ioGb!=='O' || !su || su===ru) return nm;
    return '<span style="white-space:nowrap"><span class="led-src" style="color:#48606f;font-weight:600" title="이 출고의 발주현황표·정산서를 처음 올린 사람 ('+esc(su)+')">'+esc(l.srcUserNm||su)+'</span>'
         + ' <span class="led-re" style="font-size:11px" title="이 재고 줄을 다시 만든 사람 ('+esc(ru)+') — 정산서를 올렸거나 출고반영 재집계를 돌린 사람">↻ '+nm+'</span></span>';
  }
  /* 최근 조정 뒤에 «실제로 새로 반영된» 입출고 합(재고 증감) — 조정 줄보다 위의 줄 가운데 「수정재고에 포함」이 아닌 것. 최근재고 말풍선의 검산에 쓴다 */
  function stkLedAfter(L){
    var d=0, n=0; if(!L) return { d:0, n:0 };
    for(var i=0;i<L.idx;i++){ var x=L.raw[i]; if(!x || stkLedIsPre(x, L)) continue; d+=((x.ioGb==='O') ? -(+x.qty||0) : (+x.qty||0)); n++; }
    return { d:Math.round(d), n:n };
  }
  /* ★최근 조정 뒤 줄마다 «그때 재고» (2026-11-25 사용자 그림 — 최근재고 줄 위 출고 줄들의 수량 칸 빈 자리에 동그라미
       「재고조정 후 … 수정재고 후 몇 개 출고 → 당월재고인지 갯수를 세어 봐야 함」). 2026-11-22 에 「줄마다 재고는 요청이 오면」으로 남겨 둔 일.
       · 대상 = 가장 최근 조정 줄(stkLedLast)보다 «위»의 줄 가운데 「수정재고에 포함」이 아닌 것 — 그 줄까지 반영한 재고를 수량 앞에 「재고 n」.
       · 셈 = 시작(base) 에서 조정 뒤 새로 반영된 입출고를 옛 줄부터 차례로 더하고 뺀다. **맨 윗줄 = 원장 전체 합 = 지금 현재고 = 그 달 「해당월재고」.**
         base = 원장 전체 합 − 조정 뒤 새로 반영된 입출고 합 = «지금 원장 기준으로 조정 직후의 재고». 보통은 수정재고와 같다.
         다르면(조정한 뒤에 조정일 이전 날짜의 전표를 지우거나 수량을 고친 것 — 1000808776 : 수정재고 116 · 그 뒤 09-16 매입 105 삭제 → base 11)
         조정 줄에 빨간 「지금 11」을 붙여 어디서부터 세는지 알린다(그래야 116 → 9 로 건너뛰어 보이지 않는다).
       · 「수정재고에 포함」 줄(조정 전에 이미 올라와 있던 출고)은 base 에 들어 있어 표시하지 않는다. 조정 줄 아래(옛 줄)에도 표시하지 않는다
         (그때 재고는 조정으로 덮였다 — 원장 누계를 적으면 「전 12」와 다른 숫자가 나온다).
       · 매칭코드로 걸러 보는 중(_stkLedExt) · 조정 줄이 없을 때는 아무것도 안 그린다. ②표에서만(stkLedQty 의 둘째 인자) — 나누어보기 창은 표가 갈려 있어 차례가 안 맞는다.
       같은 원장(_stkLedRaw)으로는 한 번만 센다(_stkRunC). */
  var _stkRunC={ raw:null, n:0, idx:-1, m:null };
  function stkLedRunMap(){
    if(typeof _stkLedExt!=='undefined' && _stkLedExt) return null;
    var L=stkLedLast(); if(!L) return null;
    if(_stkRunC.raw===L.raw && _stkRunC.n===L.raw.length && _stkRunC.idx===L.idx && _stkRunC.m) return _stkRunC.m;
    var sg=function(x){ return x ? ((x.ioGb==='O') ? -(+x.qty||0) : (+x.qty||0)) : 0; };
    var tot=0, post=0, pre=[], i; L.raw.forEach(function(x){ tot+=sg(x); });
    for(i=0;i<L.idx;i++){ pre[i]=stkLedIsPre(L.raw[i], L); if(!pre[i]) post+=sg(L.raw[i]); }
    var m={ base:Math.round(tot-post), tot:Math.round(tot), aft:Math.round(+L.row.adjAft||0), rows:[], vals:[], seq:{} }, acc=tot-post;
    for(i=L.idx-1;i>=0;i--){ var x=L.raw[i]; if(!x || pre[i]) continue; acc+=sg(x); m.rows.push(x); m.vals.push(Math.round(acc)); if(x.ledgerSeq!=null) m.seq[String(x.ledgerSeq)]=Math.round(acc); }
    _stkRunC={ raw:L.raw, n:L.raw.length, idx:L.idx, m:m };
    return m;
  }
  function stkLedRun(l){
    var m=stkLedRunMap(); if(!m || !l) return '';
    var k=m.rows.indexOf(l), v=(k>=0) ? m.vals[k] : ((l.ledgerSeq!=null && m.seq[String(l.ledgerSeq)]!=null) ? m.seq[String(l.ledgerSeq)] : null);
    if(v==null) return '';
    var num=function(x){ return (typeof _cnum==='function') ? _cnum(x) : String(Math.round(+x||0)); };
    return '<span class="led-run" style="display:inline-block;cursor:help;margin-right:8px;padding:0 6px;border-radius:9px;background:'+(v<0 ? '#fdecea' : '#fff6dd')+';color:'+(v<0 ? '#a6241c' : '#7a5200')+';border:1px solid '+(v<0 ? '#e7a9a3' : '#e3c26a')+';font-size:11px;font-weight:700;white-space:nowrap"'
         + ' title="이 줄까지 반영한 재고입니다.&#10;'
         + '최근 조정(수정재고 '+num(m.aft)+(m.base!==m.aft ? ' · 지금 기준 '+num(m.base) : '')+')에서 그 뒤 입고·출고를 차례로 더하고 뺀 값 — 맨 윗줄이 지금 현재고('+num(m.tot)+')입니다">재고 '+num(v)+'</span>';
  }
  /* ⚠「변동」 말풍선의 「바뀐 줄(추정) : 10-03 출고 2 (10-07 14:41 등록)」 한 줄과 줄 자체의 빨간 「조정 뒤 등록」 표는 둘 다 뺐다 (2026-11-25 사용자 「그럼 빨간 표는 빼줘」 → 「말풍선의 바뀐 줄(추정)도 빼줘」).
       «조정 뒤에 다시 만들어졌다»는 사실만 말하는 글이 «그 줄의 수량이 달랐다(3개였다)»로 읽혔다(1000727644 의 10-03 출고는 남은 기록으로 조정 때도 2 였다).
       출고 원장은 다시 만들 때 옛 줄을 남기지 않아 어느 기록이 달라졌는지는 짚을 수 없다 — 지운 전표는 맨 위 「🗑 삭제된 입고·출고」 줄(「조정 뒤 삭제」 꼬리)이 따로 알린다. 다시 넣자는 얘기가 나오면 이 왕복부터. */
  function stkLedQty(l, run){
    var num=function(v){ return (typeof _cnum==='function') ? _cnum(v) : String(Math.round(+v||0)); };
    if(!l) return '';
    if(l.ioGb!=='A' || l.adjBef==null || l.adjAft==null){ var pre=(l.ioGb==='O' && l.srcDttm) ? stkLedPre(l) : '', rn=(run && !pre) ? stkLedRun(l) : ''; return (pre || rn) ? ('<span style="white-space:nowrap">'+pre+rn+num(l.qty)+'</span>') : num(l.qty); }
    var d=Math.round(+l.qty||0), b=num(l.adjBef), a=num(l.adjAft);
    /* ★가장 최근 조정 줄에는 「최근 재고」 표 (2026-11-22 사용자 그림 — 맨 위 조정 줄에 동그라미 「조정에서 최근 것을 최근재고 표시」).
         조정이 여러 번이면 어느 「후」가 마지막으로 맞춘 재고인지 한눈에 안 들어온다 — 그 줄만 알약을 청록으로 칠하고 앞에 「최근 재고」.
         최근 = 받아 둔 원장(_stkLedRaw · 최근 일자부터)에서 전·후 값이 있는 첫 조정 줄. 기간 단추로 그 줄이 화면 밖이면 표도 없다. */
    var LL=stkLedLast(), last=LL ? LL.row : null;
    var top=!!last && (last===l || (l.ledgerSeq!=null && String(last.ledgerSeq)===String(l.ledgerSeq)));
    /* 검산 글 — 「그 뒤 새로 반영된 입출고 −1 → 25」. 위 ①표의 현재고와 같으면 「= 지금 현재고」까지 */
    var chk=''; if(top){ var af=stkLedAfter(LL), ex=Math.round(+l.adjAft||0)+af.d, cq=(typeof _stkLedRow!=='undefined' && _stkLedRow) ? Math.round(+_stkLedRow.curQty||0) : null;
      chk=' · 조정 뒤 새로 반영된 입출고 '+(af.d>0 ? '+' : '')+num(af.d)+' → '+num(ex)+((cq!=null && cq===ex) ? ' = 지금 현재고' : ''); }
    return '<span style="white-space:nowrap;padding-left:10px">' + (top ? '<span class="led-last" style="display:inline-block;margin-right:3px;padding:0 5px;border-radius:9px;background:#137a6c;color:#fff;font-size:10.5px;font-weight:800;white-space:nowrap"'
                  + ' title="최근에 수정한 현재고 '+a+' — 이 조정 뒤에 «등록된» 입고·출고를 더하고 빼면 지금 현재고입니다 (일자가 조정일보다 뒤여도 조정할 때 이미 올라와 있던 출고는 「전」 재고에 들어 있고 「수정재고에 포함」 표가 붙습니다)'+chk+'">최근재고</span>' : '')   /* ★글자 = 「최근재고」 확정 (2026-11-22 사용자 「최근재고로 다시 변경 — 사용자에게 최근 수정한 현재고라고 각인시키기 위해」). 왕복 = 최근 재고 → 재고 → 현재고 → 최근재고 → 최근조정 → 최근재고 */
         + '<span class="led-adj" style="display:inline-block;margin-right:4px;padding:0 5px;border-radius:9px;'+(top ? 'background:#d9efe9;color:#0f6b5e;border:1px solid #137a6c' : 'background:#eef4fb;color:#2f5f9e')+';font-size:11px;font-weight:700;white-space:nowrap"'
         + ' title="조정 전 재고 '+b+' → 수정재고(조정 후 재고) '+a+' (화면에 넣은 수량 = '+a+' · 오른쪽 숫자는 그 차이)">전 '+b+' → 수정재고 '+a+'</span>'
         +(l.adjFixYn==='Y' ? '<span class="led-fix" style="cursor:help;margin-right:3px" title="이 수정재고는 기준으로 고정됩니다.&#10;현재고 = 수정재고 + 조정한 날짜부터의 입고·출고.&#10;조정한 날짜보다 앞 날짜의 전표를 지우거나 고쳐도 현재고는 그대로입니다.">🔒</span>' : '')
         + '<span title="증감 = 조정 후 − 조정 전" style="white-space:nowrap;font-size:12px">(증감 '+(d>0 ? '+' : '')+num(d)+')</span>'
         + (function(){   /* 조정한 뒤에 조정일 이전 전표가 지워지거나 고쳐져 «조정 직후 재고»가 수정재고와 달라졌으면 — 지금은 어디서부터 세는지 (2026-11-25) */
             if(!top) return ''; var m=stkLedRunMap(); if(!m || m.base===m.aft || l.adjFixYn==='Y') return '';   /* 고정된 조정(🔒 · 2026-11-25)은 서버가 현재고를 지키므로 「변동」이 없다 */
             var df=m.base-m.aft;
             return ' <span class="led-now" style="display:inline-block;cursor:help;margin-left:3px;padding:0 5px;border-radius:9px;background:#fdecea;color:#a6241c;border:1px solid #e7a9a3;font-size:11px;font-weight:800;white-space:nowrap"'
                  /* 말풍선 = 줄바꿈(&#10;)한 차례 설명 (2026-11-25 사용자 「마우스 대면 설명부탁」) — ①조정할 때 ②그 뒤 달라진 것 ③그래서 어디서부터 세나 + 까닭 찾는 곳 */
                  /* ★글 = «맞춰 둔 재고가 흐트러졌다»는 알림으로 (같은 날 사용자 「③ … 재고조정해도 알아서 확인한다는 이야기로 들리는데 이해가 안 감」 — ①②③ 차례 설명은 프로그램이 알아서 고친다는 말로 읽혔다) */
                  + ' title="재고조정으로 '+a+' 에 맞췄는데, 지금은 '+num(m.base)+' 입니다 (재고가 '+num(Math.abs(df))+(df<0 ? ' 줄었습니다' : ' 늘었습니다')+').&#10;'
                  + '조정한 뒤에 그 앞 날짜의 입고·출고가 바뀐 것입니다.&#10;'
                  + '실물과 다르면 재고 일괄조정으로 다시 맞추세요.">변동 '+(df>0 ? '+' : '')+num(df)+' → '+num(m.base)+'</span>'; })()   /* 글자 = 「변동 ±d → n」 (2026-11-25 사용자 「지금 3 의미 — 재고조정했는데」 : 「지금 3」만으로는 수정재고 2 와 무슨 사이인지 안 읽혔다) */
         + '</span>';   /* 글자를 붙인다 — 숫자만 두면 증감이 재고처럼 읽혔다(2026-11-22) */
  }
  /* ★② 수불 내역 맨 위 «승인 대기» 줄 (2026-11-22 사용자 「수불 내역에 승인 대기 줄도 보이게 해줘」).
       직원이 재고 일괄조정에서 저장한 것은 관리자가 승인해야 원장에 조정 줄이 생긴다 — 그 사이엔 수불 내역에 아무것도 없어
       「저장했는데 왜 안 보이나」가 된다. 대기 중인 요청(TBL_STOCK_ADJ_REQ · 상태 P)에서 그 품목의 줄을 꺼내 표 맨 위에 보여 준다.
       · 자료 = 재고 일괄조정 화면과 같은 /prod/stockAdjReqList.do (pendOnly=Y) — 서버 변경 없음. 요청의 조정 줄(payload JSON)은 화면이 푼다
         (이 DB 는 SQL Server 2012 라 SQL 로는 JSON 을 못 푼다). 품목은 prodSeq 또는 품목코드로 맞춘다. 증감 0 인 줄은 뺀다.
       · 30초 동안은 받아 둔 것을 쓴다. 처음 그릴 때·묵었을 때 다시 읽고, 내용이 달라졌을 때만 수불 내역을 다시 그린다(되풀이 방지).
         못 읽으면(옛 서버·로그인 끊김) 줄 없이 종전 화면 그대로 — 60초 뒤에 다시 물어본다.
       · ★원장 줄이 아니다 — 현재고·달 합계(▣)에 안 들어간다(줄에 「아직 재고에 반영 안 됨」). 승인되면 이 줄은 사라지고 진짜 조정 줄이 생긴다.
       · 매칭코드로 걸러 보는 중(_stkLedExt)에는 안 그린다(그때는 그 코드의 출고만 보는 표).
       JSP 는 표 몸통 앞에 stkLedPend(row) 를 붙여 부를 뿐이다(줄 수 불변). */
  var _stkPend={ t:0, list:null, busy:false, sig:'[]' };   /* sig 처음 값 = 빈 목록 — 대기 요청이 없거나 못 읽었을 때 쓸데없이 다시 그리지 않는다 */
  function stkLedPendLoad(){
    if(_stkPend.busy) return;
    if(_stkPend.list && (Date.now()-_stkPend.t) < 30000) return;
    _stkPend.busy=true;
    var done=function(list, wait){
      var sig=JSON.stringify(list.map(function(q){ return [q.reqSeq, q.payload]; }));
      var chg=(sig!==_stkPend.sig);
      _stkPend.list=list; _stkPend.sig=sig; _stkPend.busy=false;
      _stkPend.t=Date.now()+(wait ? 30000 : 0);                 /* 실패면 60초 뒤에야 다시 묻는다 */
      if(chg && typeof _stkLedPaint==='function'){ try{ _stkLedPaint(); }catch(e){} }
      /* [입·출고 나누어보기] 창이 열려 있으면 그 창도 다시 그린다(승인 대기 묶음이 그 안에 있다 — stkSplitPend) */
      if(chg && typeof stkSplitOpen==='function'){ try{ var sp=document.getElementById('stkSplitPop'); if(sp && sp.classList.contains('on')) stkSplitOpen(); }catch(e){} }
    };
    try{
      fetch((typeof KONET_CTX==='string' ? KONET_CTX : '')+'/prod/stockAdjReqList.do', { method:'POST', credentials:'same-origin',
              headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'pendOnly=Y' })
        .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
        .then(function(d){ if(!d || d.result!=='OK') throw new Error('x');
          done((d.data||[]).filter(function(q){ return q && q.statGb==='P'; }), false); })
        .catch(function(){ done([], true); });
    }catch(e){ done([], true); }
  }
  function stkLedPend(row){
    if(!row) return '';
    if(typeof _stkLedExt!=='undefined' && _stkLedExt) return '';
    stkLedPendLoad();
    var L=_stkPend.list||[]; if(!L.length) return '';
    var num=function(v){ return (typeof _cnum==='function') ? _cnum(v) : String(Math.round(+v||0)); };
    var esc=function(v){ v=(v==null ? '' : String(v)); return v.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); };
    var ymd=function(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; };
    var bg='background:#fff8e6;border-top:1px dashed #e0b24a;border-bottom:1px dashed #e0b24a', h='';
    L.forEach(function(q){
      var its=[]; try{ its=JSON.parse(q.payload||'[]')||[]; }catch(e){ its=[]; }
      its.forEach(function(it){
        if(!it) return;
        var same=(row.prodSeq!=null && it.prodSeq!=null && String(it.prodSeq)===String(row.prodSeq)) || (row.prodCd && String(it.prodCd||'')===String(row.prodCd));
        if(!same) return;
        var pk=(+it.packQty||0) < 1 ? 1 : (+it.packQty), bef=Math.round(+it.befQty||0), aft=Math.round((+it.aftBox||0)*pk+(+it.aftEa||0)), d=aft-bef;
        if(!d) return;
        var tip='승인 대기 중인 재고 조정 요청 #'+q.reqSeq+' — 총괄관리자·부관리자가 승인하면 재고에 반영됩니다. 지금 현재고와 달 합계에는 들어 있지 않습니다.';
        h+='<tr class="led-pend" data-req="'+esc(q.reqSeq)+'" title="'+esc(tip)+'">'
          +'<td style="'+bg+'">'+esc(ymd(q.baseDt))+'</td>'
          +'<td style="'+bg+';color:#37475a">'+esc(it.prodCd||'')+'</td>'
          +'<td style="'+bg+'"><span style="display:inline-block;padding:0 7px;border-radius:9px;background:#f6c453;color:#5c3d00;font-size:11.5px;font-weight:800;white-space:nowrap">⏳ 승인 대기</span></td>'
          +'<td style="'+bg+';text-align:right;color:#8a5a00;white-space:nowrap">'
          +  '<span style="display:inline-block;margin-right:4px;padding:0 5px;border-radius:9px;background:#fdecc4;color:#8a5a00;font-size:11px;font-weight:700;white-space:nowrap">전 '+num(bef)+' → 후 '+num(aft)+'</span>'
          +  '<span style="white-space:nowrap">(증감 '+(d>0 ? '+' : '')+num(d)+')</span></td>'
          +'<td style="'+bg+'"></td><td style="'+bg+'"></td><td style="'+bg+'"></td><td style="'+bg+'"></td>'
          +'<td style="'+bg+'">요청</td>'
          +'<td style="'+bg+'">#'+esc(q.reqSeq)+'</td>'
          +'<td style="'+bg+'">'+esc(q.remark||'')+' <span style="color:#b06a00;font-weight:700;white-space:nowrap">· 아직 재고에 반영 안 됨</span></td>'
          +'<td style="'+bg+';color:#9aa7b3">'+esc(q.reqDttm||'')+'</td>'
          +'<td style="'+bg+';color:#9aa7b3" title="'+esc(q.reqUser||'')+'">'+esc(q.reqUserNm||q.reqUser||'')+'</td></tr>';
      });
    });
    return h;
  }
  /* ★[입·출고 나누어보기] 창의 «승인 대기» 묶음 (2026-11-22 사용자 「나누어보기 팝업에도 승인 대기 줄 보이게 해줘」).
       ② 수불 내역의 승인 대기 줄(stkLedPend)과 같은 자료·같은 규칙 — 그 창은 표가 입고·출고·기타로 갈려 있어 맨 위 요약표 바로 밑에 따로 한 묶음으로 세운다.
       칸은 그 창의 입고 표와 같은 11칸(No · 일자 · 품목코드 · 품목명 · 수량 · 단가 · 금액 · 매입처 · 근거구분 · 근거번호 · 비고) — 매입처 칸에 요청자.
       대기 요청이 없으면 묶음 자체가 없다(빈 제목을 세우지 않는다). 매칭코드로 걸러 보는 중(_splitExt)에는 안 그린다. 원장 줄이 아니라 위 요약·합계에는 안 든다.
       JSP 는 _stkSplitTop(…) 뒤에 stkSplitPend(r) 를 붙여 부를 뿐이다(줄 수 불변). */
  function stkSplitPend(row){
    if(!row) return '';
    if(typeof _splitExt!=='undefined' && _splitExt) return '';
    stkLedPendLoad();
    var L=_stkPend.list||[]; if(!L.length) return '';
    var num=function(v){ return (typeof _cnum==='function') ? _cnum(v) : String(Math.round(+v||0)); };
    var esc=function(v){ v=(v==null ? '' : String(v)); return v.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); };
    var ymd=function(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; };
    var bg='background:#fff8e6', h='', n=0, sum=0;
    L.forEach(function(q){
      var its=[]; try{ its=JSON.parse(q.payload||'[]')||[]; }catch(e){ its=[]; }
      its.forEach(function(it){
        if(!it) return;
        var same=(row.prodSeq!=null && it.prodSeq!=null && String(it.prodSeq)===String(row.prodSeq)) || (row.prodCd && String(it.prodCd||'')===String(row.prodCd));
        if(!same) return;
        var pk=(+it.packQty||0) < 1 ? 1 : (+it.packQty), bef=Math.round(+it.befQty||0), aft=Math.round((+it.aftBox||0)*pk+(+it.aftEa||0)), d=aft-bef;
        if(!d) return;
        n++; sum+=d;
        h+='<tr class="led-pend" data-req="'+esc(q.reqSeq)+'" title="'+esc('승인 대기 중인 재고 조정 요청 #'+q.reqSeq+' — 총괄관리자·부관리자가 승인하면 재고에 반영됩니다. 위 요약과 현재고에는 들어 있지 않습니다.')+'">'
          +'<td style="'+bg+';text-align:center;color:#8a97a4;font-weight:700">'+n+'</td>'
          +'<td style="'+bg+'">'+esc(ymd(q.baseDt))+'</td>'
          +'<td style="'+bg+'">'+esc(it.prodCd||'')+'</td>'
          +'<td class="txt-l" style="'+bg+'">'+esc(it.prodNm||row.prodNm||'')+'</td>'
          +'<td style="'+bg+';text-align:right;color:#8a5a00;white-space:nowrap">'
          +  '<span style="display:inline-block;margin-right:4px;padding:0 5px;border-radius:9px;background:#fdecc4;color:#8a5a00;font-size:11px;font-weight:700;white-space:nowrap">전 '+num(bef)+' → 후 '+num(aft)+'</span>'
          +  '<span style="white-space:nowrap">(증감 '+(d>0 ? '+' : '')+num(d)+')</span></td>'
          +'<td style="'+bg+'"></td><td style="'+bg+'"></td>'
          +'<td style="'+bg+'" title="'+esc(q.reqUser||'')+'">'+esc(q.reqUserNm||q.reqUser||'')+' <span style="color:#9aa7b3">'+esc(String(q.reqDttm||'').slice(5,16))+'</span></td>'
          +'<td style="'+bg+'">요청</td>'
          +'<td style="'+bg+'">#'+esc(q.reqSeq)+'</td>'
          +'<td style="'+bg+'">'+esc(q.remark||'')+' <span style="color:#b06a00;font-weight:700;white-space:nowrap">· 아직 재고에 반영 안 됨</span></td></tr>';
      });
    });
    if(!n) return '';
    return '<div class="sp-pend" style="display:flex;align-items:baseline;gap:10px;margin:12px 0 6px">'
         +   '<b style="font-size:16.5px;color:#8a5a00">⏳ 승인 대기</b>'
         +   '<span style="color:#37475a;font-size:14px;font-weight:600"><b>'+n+'</b>건 · 증감 합 <b>'+(sum>0 ? '+' : '')+num(sum)+'</b> · 아직 재고에 반영 안 됨</span></div>'
         + '<div style="max-height:16vh;overflow:auto;border:1px dashed #e0b24a;border-radius:8px">'
         + '<table class="logi-tb sp-in"><thead><tr><th style="width:44px">No</th><th>일자</th><th>품목코드</th><th>품목명</th><th style="text-align:right">수량</th><th style="text-align:right">단가</th><th style="text-align:right">금액</th><th>요청자</th><th>근거구분</th><th>근거번호</th><th>비고</th></tr></thead>'
         + '<tbody>'+h+'</tbody></table></div>';
  }
  /* ★[입·출고 나누어보기] 창 — 표마다 높이 막대 (2026-11-22 사용자 그림 — 출고내역과 기타 표 사이에 동그라미 「여기도 막대표시 위아래 조정하게」).
       그 창의 표(승인 대기 · 입고내역 · 출고내역 · 기타)는 저마다 높이 상한이 박혀 있어(18vh · 58vh · 16vh) 기타 표가 서너 줄만 보였다.
       표 상자 바로 밑에 ①↔② 막대와 같은 모양(.stk-grip)의 막대 — 아래로 끌면 그 표가 늘고 위로 끌면 준다 · [▲ 줄이기][▼ 늘리기] 100px · 더블클릭 = 처음 높이.
       · 고른 높이 = 그 표의 max-height(px) — 줄이 적으면 표는 그만큼만(빈 상자를 만들지 않는다). localStorage konetSplitH.<in|out|etc|pend> 에 남아 다음에도 그대로.
       · 창은 열 때·매칭코드를 바꿀 때마다 통째로 다시 그려지므로(stkSplitOpen) 그때마다 다시 붙이고 저장한 높이를 되입힌다. 끈 거리 = 화면 px ÷ 글자 배율(--kz).
       JSP 는 창을 연 줄 끝에 stkSplitGrips() 를 부를 뿐이다(줄 수 불변). */
  var STK_SPK='konetSplitH.', STK_SPMIN=60, STK_SPSTEP=100;
  function stkSplitGrips(){
    var body=document.getElementById('stkSplitBody'); if(!body) return;
    if(!document.getElementById('stkGripCss') && typeof stkTopBar==='function'){   /* 막대 CSS 는 ①↔② 막대가 넣는다 — 아직 없으면 같은 것을 여기서 */
      var st=document.createElement('style'); st.id='stkGripCss';
      st.textContent='.stk-grip{position:relative;height:16px;margin-top:3px;display:flex;align-items:center;justify-content:center;cursor:ns-resize;user-select:none;border-radius:6px;background:#f3f6f8}'
        +'.stk-grip:hover,.stk-grip.on{background:#dff0eb}'
        +'.stk-grip i{display:block;width:64px;height:4px;border-radius:2px;background:#b9c6d2;pointer-events:none}'
        +'.stk-grip:hover i,.stk-grip.on i,.stk-grip.fix i{background:#137a6c}'
        +'.stk-grip em{position:absolute;left:8px;top:0;line-height:16px;font-size:11px;font-style:normal;font-weight:700;color:#0f6b5e;display:none;pointer-events:none;white-space:nowrap}'
        +'.stk-grip.fix em{display:block}'
        +'.stk-grip span{position:absolute;right:4px;top:0;display:flex;gap:4px}'
        +'.stk-grip b{height:16px;line-height:14px;padding:0 7px;font-size:11px;font-weight:700;color:#37475a;background:#fff;border:1px solid #cfd8e3;border-radius:4px;cursor:pointer;white-space:nowrap}'
        +'.stk-grip b:hover{border-color:#137a6c;color:#137a6c}';
      (document.head||document.documentElement).appendChild(st);
    }
    var kz=function(){ return (typeof kzF==='function') ? kzF() : 1; };
    [].slice.call(body.children).forEach(function(box){
      if(!box || box.tagName!=='DIV' || (box.className && String(box.className).indexOf('stk-grip')>=0)) return;
      if(!box.style || !box.style.maxHeight || !box.querySelector || !box.querySelector('table')) return;
      var hd=box.previousElementSibling, ttl=hd ? String(hd.textContent||'') : '';
      var key=/승인 대기/.test(ttl) ? 'pend' : (/입고내역/.test(ttl) ? 'in' : (/출고내역/.test(ttl) ? 'out' : (/기타/.test(ttl) ? 'etc' : '')));
      if(!key) return;
      var nx=box.nextElementSibling; if(nx && nx.className && String(nx.className).indexOf('stk-grip')>=0) return;
      var def=box.style.maxHeight, saved=0; try{ saved=parseFloat(localStorage.getItem(STK_SPK+key))||0; }catch(e){}
      var bar=document.createElement('div'); bar.className='stk-grip'+(saved>0 ? ' fix' : ''); bar.setAttribute('data-k', key);
      bar.title='끌어서 이 표의 높이 조절 — 아래로 = 늘리기 · 위로 = 줄이기 · 더블클릭 = 처음 높이';
      bar.innerHTML='<em>높이 고정 · 더블클릭 = 처음</em><i></i><span><b data-d="-1" title="이 표 줄이기 (100px)">▲ 줄이기</b><b data-d="1" title="이 표 늘리기 (100px)">▼ 늘리기</b></span>';
      box.parentNode.insertBefore(bar, box.nextSibling);
      if(saved>0) box.style.maxHeight=Math.round(saved)+'px';
      var cur=function(){ var r=box.getBoundingClientRect(); var mh=String(box.style.maxHeight||''); return (r && r.height>0) ? r.height/kz() : (/px$/.test(mh) ? parseFloat(mh) : 200); };   /* 지금 보이는 높이(CSS px) */
      var put=function(v, keep){ v=Math.round(Math.max(STK_SPMIN, Math.min(v, 3000))); box.style.maxHeight=v+'px'; bar.className='stk-grip fix';
        if(keep){ try{ localStorage.setItem(STK_SPK+key, String(v)); }catch(e){} } return v; };
      bar.addEventListener('mousedown', function(e){
        if(e.button!==0) return;
        if(e.target && e.target.closest && e.target.closest('b')) return;
        e.preventDefault();
        var sy=e.clientY, h0=cur(), z=kz(), last=h0, moved=false;
        bar.className='stk-grip on'+(saved>0 ? ' fix' : ''); document.body.style.cursor='ns-resize';
        function mv(ev){ var v=h0+(ev.clientY-sy)/z; if(Math.abs(v-h0)>=2){ moved=true; last=put(v, false); bar.className='stk-grip fix on'; } }
        function up(){
          document.removeEventListener('mousemove', mv); document.removeEventListener('mouseup', up);
          document.body.style.cursor='';
          if(moved){ saved=put(last, true); } else { bar.className='stk-grip'+(saved>0 ? ' fix' : ''); }   /* 안 움직였으면(그냥 누름·더블클릭) 저장 안 함 */
        }
        document.addEventListener('mousemove', mv); document.addEventListener('mouseup', up);
      });
      bar.addEventListener('click', function(e){
        var b=e.target && e.target.closest && e.target.closest('b[data-d]'); if(!b) return;
        saved=put(cur()+parseInt(b.getAttribute('data-d'),10)*STK_SPSTEP, true);
      });
      bar.addEventListener('dblclick', function(e){
        if(e.target && e.target.closest && e.target.closest('b')) return;
        saved=0; try{ localStorage.removeItem(STK_SPK+key); }catch(er){}
        box.style.maxHeight=def; bar.className='stk-grip';
      });
    });
  }
  /* ★② 수불 내역 맨 위 «삭제된 입고» 줄 — 지운 매입전표의 입고 (2026-11-25 사용자 「매입전표 삭제 후 재고조회 시 확인할 수 없나요」).
       지운 전표의 입고는 원장에서 흔적 없이 빠진다 → 「조정해 둔 재고가 왜 줄었나」를 화면으로 알 길이 없었다
       (2026-11-22 중복 매입전표 09-16-0002 삭제로 1000736038 이 250 낮아진 일 — 그때는 DB 를 직접 봐야 했다).
       자료 = /prod/prodDelPurchList.do (품목 하나 · 60초 캐시 · 내용이 달라졌을 때만 다시 그림 · 실패·옛 서버면 줄 없음).
       ★원장 줄이 아니다 — 현재고·달 합계에 안 들어간다(이미 빠진 수량이다). 승인 대기 줄(stkLedPend) 바로 밑에 그린다(13칸).
       최근 재고조정 «뒤에» 지운 것이면(조정 저장 시각 < 삭제 시각 · 매입일자 ≤ 조정 일자) 빨간 꼬리 「조정 뒤 삭제 — 그때 맞춘 재고가 n 줄었습니다」. */
  var _stkDel={};   /* 품목코드 → { t, list, busy, sig } */
  function stkLedDelLoad(cd){
    var c=_stkDel[cd] || (_stkDel[cd]={ t:0, list:null, busy:false, sig:'[]' });
    if(c.busy) return;
    if(c.list && (Date.now()-c.t) < 60000) return;
    c.busy=true;
    var done=function(list, wait, sales, off){
      sales=sales||[];   /* 지운 판매전표의 출고 줄 (2026-11-25) — 같은 응답의 sales */
      off=off||[];       /* 살아 있는 전표인데 «재고 미적용»한 줄 (2026-11-26) — 같은 응답의 off */
      var sig=JSON.stringify(list.map(function(x){ return [x.purchSeq, x.qty, x.delDttm, x.keepYn]; }).concat(sales.map(function(x){ return ['S', x.saleSeq, x.qty, x.delDttm, x.keepYn]; })).concat(off.map(function(x){ return ['X', x.ledgerSeq, x.qty]; })));
      var chg=(sig!==c.sig) || !!c.cfChg; c.cfChg=false;   /* cfChg = 단추를 보일지(관리자) · 전표 전체 미적용 목록이 달라졌다 */
      c.list=list; c.sales=sales; c.off=off; c.sig=sig; c.busy=false; c.t=Date.now()+(wait ? 60000 : 0);
      if(chg && typeof _stkLedPaint==='function'){ try{ _stkLedPaint(); }catch(e){} }
    };
    try{
      fetch((typeof KONET_CTX==='string' ? KONET_CTX : '')+'/prod/prodDelPurchList.do', { method:'POST', credentials:'same-origin',
              headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'prodCd='+encodeURIComponent(cd) })
        .then(function(r){ if(!r.ok) throw new Error('HTTP '+r.status); return r.json(); })
        .then(function(d){ if(typeof d==='string'){ d=JSON.parse(d); } if(!d || d.result!=='OK') throw new Error('x'); c.cfChg=stkChkCfgSet(d); done(d.data||[], false, d.sales||[], d.off||[]); })
        .catch(function(){ done([], true); });
    }catch(e){ done([], true); }
  }
  /* ★이 화면에서 바로 [재고 미적용]/[재고 적용] (2026-11-26 사용자 「여기에서 품목별재고현황/월별출고현황 재고 적용, 재고미적용 기능 추가해줘(여기서하면 직관적 일듯」).
       단추·사유 창·처리 = 공용 /asset/js/stock-chk-act.js(월별 출고현황과 같이 쓴다 — 여기서 한 번 불러 싣는다). 처리 = 재고 변동 확인과 같은 /prod/stockChkAct.do.
       · 관리자에게만 보인다(같은 응답 prodDelPurchList 의 admin — 서버도 같은 기준으로 막는다).
       · 어디에 붙나 : ①맨 위 「🗑 삭제된 입고·출고」 줄 = [재고 미적용](삭제를 재고에 적용 안 함) ↔ [재고 적용]  ②맨 위 회색 「재고 미적용」 줄(살아 있는 전표) = [재고 적용]
                       ③수불 줄 가운데 손으로 넣은 전표(근거구분 PURCH·SALE) = [재고 미적용] · 지운 전표를 되살려 둔 줄(PURCHK·SALEK) = [재고 적용].
       · 그 품목만 처리한다. 전표 전체를 미적용해 둔 전표(whole)는 [재고 적용] 도 전표 전체로 — 확인 창에 「이 전표의 품목 전부」라고 적힌다.
       · 끝나면 받아 둔 것(삭제·미적용 줄 · 수불 내역)을 버리고 목록과 열려 있는 수불 내역을 다시 읽는다. 나누어보기 창에는 단추를 안 붙인다(그 창은 다시 그리지 않는다). */
  function stkChkCfgSet(d){
    if(typeof window==='undefined') return false;
    var cf=window.stkChkCfg || (window.stkChkCfg={ ctx:'', admin:false, after:null });
    var was=(cf.admin ? 'A' : '')+JSON.stringify(cf.whole||[]);
    cf.admin=!!(d && d.admin==='Y'); cf.whole=(d && d.whole) || [];
    return was!==((cf.admin ? 'A' : '')+JSON.stringify(cf.whole));
  }
  function stkChkB(o){ return (typeof window!=='undefined' && typeof window.stkChkBtn==='function') ? window.stkChkBtn(o) : ''; }
  function stkChkW(gb, seq){ return (typeof window!=='undefined' && typeof window.stkChkWhole==='function') ? window.stkChkWhole(gb, seq) : false; }
  function stkLedAct(l){   /* 수불 줄(원장) 비고 칸 뒤 */
    if(!l) return '';
    var g=String(l.refGb||''), n=String(l.refNo||''), cd=String(l.prodCd||'').trim(), q=(l.ioGb==='O') ? -(+l.qty||0) : (+l.qty||0);
    if(g==='PURCH' || g==='SALE') return stkChkB({ act:'X', gb:g, no:n, cd:cd, q:q, nm:n });
    if(g==='PURCHK' || g==='SALEK'){ var b=g.slice(0, g.length-1), i=n.indexOf('#'), sq=(i>0) ? n.slice(i+1) : '';
      return stkChkB({ act:'U', gb:b, no:n, cd:(stkChkW(b, sq) ? '' : cd), del:1, q:q, nm:(i>0 ? n.slice(0,i) : n) }); }
    return '';
  }
  (function(){
    try{
      if(typeof window==='undefined') return;
      var cf=window.stkChkCfg || (window.stkChkCfg={ ctx:'', admin:false, after:null });
      cf.ctx=(typeof KONET_CTX==='string') ? KONET_CTX : '';
      cf.after=function(){
        _stkDel={};
        try{ if(typeof stkStatusLoad==='function') stkStatusLoad(); }catch(e){}   /* 목록(현재고) 다시 — 수불 내역 캐시도 여기서 비워진다 */
        try{ if(typeof _stkSelSeq!=='undefined' && _stkSelSeq && typeof stkLedgerDetail==='function') stkLedgerDetail(_stkSelSeq, null, (typeof _stkLedExt!=='undefined') ? _stkLedExt : ''); }catch(e){}
      };
      if(typeof window.stkChkBtn!=='function' && typeof document!=='undefined' && document.head && !document.getElementById('stkChkActJs')){
        var sc=document.createElement('script'); sc.id='stkChkActJs'; sc.src=cf.ctx+'/asset/js/stock-chk-act.js?v=20261126b'; sc.onload=function(){ try{ if(typeof _stkLedPaint==='function') _stkLedPaint(); }catch(e){} }; document.head.appendChild(sc);   /* 늦게 실리면 열려 있는 수불 내역을 다시 그려 단추를 붙인다 */
      }
    }catch(e){}
  })();
  function stkLedDel(row){
    if(!row || !row.prodCd) return '';
    if(typeof _stkLedExt!=='undefined' && _stkLedExt) return '';
    var cd=String(row.prodCd).trim();
    stkLedDelLoad(cd);
    var L=(_stkDel[cd] && _stkDel[cd].list) || [], SL=(_stkDel[cd] && _stkDel[cd].sales) || [], OF=(_stkDel[cd] && _stkDel[cd].off) || []; if(!L.length && !SL.length && !OF.length) return '';
    /* ★재고 미적용 표시 (2026-11-26 사용자 「재고미적용이면 표시도 틀려야함」) — 지운 전표인데 «삭제를 재고에 적용하지 않은»(keepYn Y) 줄은 「재고에서 빠짐」 이 아니다 :
         그 수량은 아래 수불에 그대로 들어 있다(근거구분 PURCHK·SALEK 줄). 파란 「재고 미적용」 표 + 「재고에 그대로」 글, 빨간 「조정 뒤 삭제 …」 꼬리는 안 붙인다. */
    var keepTag=' <span class="led-keep" style="display:inline-block;margin-left:3px;padding:0 6px;border-radius:9px;background:#e8f1fb;color:#1b4f86;border:1px solid #b9d2ee;font-size:11px;font-weight:800;white-space:nowrap">재고 미적용</span>';
    var num=function(v){ return (typeof _cnum==='function') ? _cnum(v) : String(Math.round(+v||0)); };
    var esc=function(v){ v=(v==null ? '' : String(v)); return v.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); };
    var ymd=function(s){ s=String(s||'').replace(/[^0-9]/g,''); return s.length===8 ? s.slice(0,4)+'-'+s.slice(4,6)+'-'+s.slice(6,8) : s; };
    var last=stkLedLast(), adjAt=(last && last.row.regDttm) ? String(last.row.regDttm) : '', adjDt=last ? String(last.row.trxDt||'').replace(/[^0-9]/g,'') : '';
    var fx=!!(last && last.row.adjFixYn==='Y');   /* 최근 조정이 고정(🔒)이면 그 날짜보다 앞 날짜의 전표를 지워도 현재고는 그대로 — 빨간 꼬리를 안 붙인다 (2026-11-25) */
    var bg='background:#f4f5f7;border-top:1px dashed #b9c0c9;border-bottom:1px dashed #b9c0c9', h='';
    L.forEach(function(x){
      var q=+x.qty||0; if(!q) return;
      var pd=String(x.purchDt||'').replace(/[^0-9]/g,''), del=String(x.delDttm||'');
      var keep=(x.keepYn==='Y');
      var after=!keep && !!(adjAt && del && del > adjAt && adjDt && pd && pd <= adjDt && !(fx && pd < adjDt));
      var tip=keep ? ('지운 매입전표 '+ymd(pd)+'-'+(x.purchNo||'')+' 의 입고 '+num(q)+' — '+del.slice(0,16)+' 에 삭제됐지만 «재고 미적용»(삭제를 재고에 적용하지 않음)이라 재고에 그대로 있습니다. 아래 수불의 그 날짜 입고 줄(근거구분 PURCH · 삭제 전표)이 이 수량입니다. 바꾸려면 재고 관리 ▸ 재고 변동 확인.')
             : '지운 매입전표 '+ymd(pd)+'-'+(x.purchNo||'')+' 의 입고 '+num(q)+' — '+del.slice(0,16)+' 에 삭제돼 재고에서 빠졌습니다. 지금 현재고와 달 합계에는 들어 있지 않습니다.'
             +(after ? ' 최근 재고조정('+adjAt.slice(0,16)+') 뒤에 지워, 그때 맞춘 재고가 '+num(q)+' 줄었습니다 — 재고 일괄조정으로 다시 맞추세요.' : '');
      h+='<tr class="led-del" data-purch="'+esc(x.purchSeq)+'" title="'+esc(tip)+'">'
        +'<td style="'+bg+';color:#6b7683">'+esc(ymd(pd))+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(x.prodCd||cd)+'</td>'
        +'<td style="'+bg+'"><span style="display:inline-block;padding:0 7px;border-radius:9px;background:#e3e6ea;color:#55606c;font-size:11.5px;font-weight:800;white-space:nowrap">🗑 삭제된 입고</span>'+(keep ? keepTag : '')+'</td>'
        +'<td style="'+bg+';text-align:right;color:#6b7683;white-space:nowrap">'+num(q)+'</td>'
        +'<td style="'+bg+';text-align:right;color:#9aa7b3">'+num(x.unitPrice)+'</td>'
        +'<td style="'+bg+';text-align:right;color:#9aa7b3">'+num(x.amt)+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(x.vendorNm||'')+'</td><td style="'+bg+'"></td>'
        +'<td style="'+bg+';color:#6b7683">PURCH</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(pd+'-'+(x.purchNo||''))+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+(keep ? '전표 삭제 — <b style="color:#1b4f86">재고 미적용 · 재고에 그대로</b>' : '전표 삭제 — 재고에서 빠짐')
        +  (after ? ' <span class="led-delw" style="color:#c0392b;font-weight:700;white-space:nowrap">· 조정 뒤 삭제 — 그때 맞춘 재고가 '+num(q)+' 줄었습니다</span>' : '')
        +  stkChkB({ act:(keep ? 'U' : 'X'), gb:'PURCH', seq:x.purchSeq, cd:((keep && stkChkW('PURCH', x.purchSeq)) ? '' : String(x.prodCd||cd)), del:1, q:q, nm:pd+'-'+(x.purchNo||'') })+'</td>'
        +'<td style="'+bg+';color:#9aa7b3;white-space:nowrap">'+esc(del)+'</td>'
        +'<td style="'+bg+';color:#9aa7b3" title="'+esc(x.delUser||'')+'">'+esc(x.delUserNm||x.delUser||'')+'</td></tr>';
    });
    /* ★지운 판매전표의 출고 줄 「🗑 삭제된 출고」 (2026-11-25 사용자 「판매등록 삭제는 상관없나요」) — 판매전표를 지우면 그 출고가 원장에서 빠져 재고가 그만큼 «는다».
         x.qty = 그 전표가 재고에서 뺐던 수량(반품 전표였으면 음수 = 지우면 재고가 준다). 조정 뒤에 지운 것이면 빨간 「조정 뒤 삭제 — 그때 맞춘 재고가 n 늘었습니다」. */
    SL.forEach(function(x){
      var q=+x.qty||0; if(!q) return;
      var sd=String(x.saleDt||'').replace(/[^0-9]/g,''), del=String(x.delDttm||''), back=q>0, aq=Math.abs(q);
      var keep=(x.keepYn==='Y');
      var after=!keep && !!(adjAt && del && del > adjAt && adjDt && sd && sd <= adjDt && !(fx && sd < adjDt));
      var eff=back ? '재고로 되돌아옴' : '재고에서 다시 빠짐', effN=back ? '늘었습니다' : '줄었습니다';
      var tip='지운 판매전표 '+ymd(sd)+'-'+(x.saleNo||'')+' 의 '+(back ? '출고 ' : '반품 ')+num(aq)+' — '+del.slice(0,16)+' 에 삭제돼 '+eff+'. 지금 현재고와 달 합계에는 들어 있지 않습니다.'
             +(after ? ' 최근 재고조정('+adjAt.slice(0,16)+') 뒤에 지워, 그때 맞춘 재고가 '+num(aq)+' '+effN+' — 재고 일괄조정으로 다시 맞추세요.' : '');
      h+='<tr class="led-del led-dels" data-sale="'+esc(x.saleSeq)+'" title="'+esc(tip)+'">'
        +'<td style="'+bg+';color:#6b7683">'+esc(ymd(sd))+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(x.prodCd||cd)+'</td>'
        +'<td style="'+bg+'"><span style="display:inline-block;padding:0 7px;border-radius:9px;background:#e3e6ea;color:#55606c;font-size:11.5px;font-weight:800;white-space:nowrap">🗑 삭제된 '+(back ? '출고' : '반품')+'</span>'+(keep ? keepTag : '')+'</td>'
        +'<td style="'+bg+';text-align:right;color:#6b7683;white-space:nowrap">'+num(aq)+'</td>'
        +'<td style="'+bg+';text-align:right;color:#9aa7b3">'+num(x.unitPrice)+'</td>'
        +'<td style="'+bg+';text-align:right;color:#9aa7b3">'+num(Math.abs(+x.amt||0))+'</td>'
        +'<td style="'+bg+'"></td><td style="'+bg+';color:#6b7683">'+esc(x.custNm||'')+'</td>'
        +'<td style="'+bg+';color:#6b7683">SALE</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(sd+'-'+(x.saleNo||''))+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+(keep ? ('판매전표 삭제 — <b style="color:#1b4f86">재고 미적용 · '+(back ? '출고 그대로' : '반품 그대로')+'</b>') : ('판매전표 삭제 — '+eff))
        +  (after ? ' <span class="led-delw" style="color:#c0392b;font-weight:700;white-space:nowrap">· 조정 뒤 삭제 — 그때 맞춘 재고가 '+num(aq)+' '+effN+'</span>' : '')
        +  stkChkB({ act:(keep ? 'U' : 'X'), gb:'SALE', seq:x.saleSeq, cd:((keep && stkChkW('SALE', x.saleSeq)) ? '' : String(x.prodCd||cd)), del:1, q:-q, nm:sd+'-'+(x.saleNo||'') })+'</td>'
        +'<td style="'+bg+';color:#9aa7b3;white-space:nowrap">'+esc(del)+'</td>'
        +'<td style="'+bg+';color:#9aa7b3" title="'+esc(x.delUser||'')+'">'+esc(x.delUserNm||x.delUser||'')+'</td></tr>';
    });
    /* ★살아 있는 전표인데 «재고 미적용»한 줄 (2026-11-26) — 원장에서 빠져(X) 아래 수불에는 안 나온다. 「있는데 재고엔 안 들어간」 줄임을 여기서 보인다(현재고·합계에 안 든다) */
    OF.forEach(function(x){
      var q=+x.qty||0, io=String(x.ioGb||''), pu=(String(x.refGb||'')==='PURCH');
      var kind=(io==='O') ? '출고' : ((io==='R') ? '반품' : '입고');
      var tip=(pu ? '매입' : '판매')+'전표 '+String(x.refNo||'')+' 의 '+kind+' '+num(Math.abs(q))+' — 전표는 살아 있지만 «재고 미적용»이라 현재고와 달 합계에 들어 있지 않습니다.'+(x.memo ? ' 사유 : '+x.memo : '')+' 바꾸려면 재고 관리 ▸ 재고 변동 확인.';
      h+='<tr class="led-del led-off" data-led="'+esc(x.ledgerSeq)+'" title="'+esc(tip)+'">'
        +'<td style="'+bg+';color:#6b7683">'+esc(ymd(x.trxDt))+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(x.prodCd||cd)+'</td>'
        +'<td style="'+bg+'"><span style="display:inline-block;padding:0 7px;border-radius:9px;background:#e3e6ea;color:#55606c;font-size:11.5px;font-weight:800;white-space:nowrap">'+kind+'</span>'+keepTag+'</td>'
        +'<td style="'+bg+';text-align:right;color:#9aa7b3;white-space:nowrap;text-decoration:line-through">'+num(Math.abs(q))+'</td>'
        +'<td style="'+bg+';text-align:right;color:#9aa7b3">'+num(x.unitPrice)+'</td>'
        +'<td style="'+bg+';text-align:right;color:#9aa7b3">'+num(Math.abs(+x.amt||0))+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+(pu ? esc(x.custNm||'') : '')+'</td><td style="'+bg+';color:#6b7683">'+(pu ? '' : esc(x.custNm||''))+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(x.refGb||'')+'</td>'
        +'<td style="'+bg+';color:#6b7683">'+esc(x.refNo||'')+'</td>'
        +'<td style="'+bg+';color:#6b7683"><b style="color:#1b4f86">재고 미적용 — 재고에 들어 있지 않음</b>'+(x.memo ? ' · '+esc(x.memo) : '')
        +  stkChkB({ act:'U', gb:String(x.refGb||''), seq:(x.refSeq==null ? '' : x.refSeq), no:String(x.refNo||''), cd:(stkChkW(String(x.refGb||''), x.refSeq) ? '' : String(x.prodCd||cd)), q:((io==='O') ? -q : q), nm:String(x.refNo||'') })+'</td>'
        +'<td style="'+bg+';color:#9aa7b3;white-space:nowrap">'+esc(x.chkDttm||'')+'</td>'
        +'<td style="'+bg+';color:#9aa7b3" title="'+esc(x.chkUser||'')+'">'+esc(x.chkUserNm||x.chkUser||'')+'</td></tr>';
    });
    return h;
  }
  /* 수불 줄의 근거구분·근거번호·비고 — 지운 전표인데 «재고 미적용»이라 되살려 둔 줄(근거구분 PURCHK·SALEK · 번호 뒤 #전표키)을 사람 말로 (2026-11-26).
       그 밖의 줄은 종전 글 그대로. 셸(logistics_demo2.jsp)의 수불 내역·나누어보기가 부른다 */
  function stkLedKeepRow(l){ var g=String((l && l.refGb) || ''); return g==='PURCHK' || g==='SALEK'; }
  function stkLedRefGb(l){ var g=String((l && l.refGb) || ''); var e=(typeof _cesc==='function') ? _cesc : function(v){ return String(v); };
    return stkLedKeepRow(l) ? (e(g.slice(0, g.length-1))+' <span style="color:#1b4f86;font-size:11px;font-weight:700;white-space:nowrap">삭제 전표</span>') : e(g); }
  function stkLedRefNo(l){ var n=String((l && l.refNo) || ''); var e=(typeof _cesc==='function') ? _cesc : function(v){ return String(v); };
    if(stkLedKeepRow(l)){ var i=n.indexOf('#'); if(i>0) n=n.slice(0,i); } return e(n); }
  function stkLedRmk(l){ var e=(typeof _cesc==='function') ? _cesc : function(v){ return String(v); }; var r=e((l && l.remark) || '');
    return stkLedKeepRow(l) ? ('<span style="display:inline-block;margin-right:4px;padding:0 6px;border-radius:9px;background:#e8f1fb;color:#1b4f86;border:1px solid #b9d2ee;font-size:11px;font-weight:800;white-space:nowrap" title="지운 전표의 줄입니다 — «재고 미적용»(삭제를 재고에 적용하지 않음)이라 재고에 그대로 들어 있습니다. 바꾸려면 재고 관리 ▸ 재고 변동 확인">삭제 전표 · 재고 미적용</span>'+r) : r; }
  var STK_LEDORD=['입고','출고','반품','반품(매출)','이동입고','이동출고','조정'];
  /* ★창고 이력 (2026-12-16 사용자 「이력 때문에 최초입고 어디인지 알아야 하고 그다음 본사로 출고할지 판단」 · 「이력 보기 진행해줘요」)
       ② 수불 내역의 줄마다 «어느 창고 것인지»를 구분 칸 꼬리표로 붙인다 — 입고 줄의 꼬리표가 곧 «처음 들어온 창고».
       · stkLedMove(l)  : 창고 이동 줄(REF_GB MOVE)인지 — 'out'(보내는 창고 · 수량 −) / 'in'(받는 창고 · +) / ''
       · stkLedIo(l)    : 구분 글자 — 이동이면 「이동출고」「이동입고」, 아니면 종전 _ioLbl
       · stkLedWhOn(raw): 꼬리표를 보일지 — 그 품목 원장이 «창고 둘 이상»에 걸쳐 있거나 기본창고가 아닌 창고 줄이 있을 때만(지금처럼 전부 기본창고면 종전 모양 그대로)
       · stkLedWhTag(l, raw) : 꼬리표 — 이동 줄은 짝(같은 REF_NO 의 반대 줄)을 찾아 「어비리 2A → 본사 1A」
       · stkLedWhBal(raw)    : 머리 줄에 붙이는 창고별 현재고(「본사 1A 30 · 어비리 2A 70」) + 처음 들어온 창고 */
  function stkLedMove(l){ return (l && String(l.refGb||'')==='MOVE') ? ((+l.qty||0) < 0 ? 'out' : 'in') : ''; }
  function stkLedIo(l){ var m=stkLedMove(l); if(m) return m==='out' ? '이동출고' : '이동입고';
    return (typeof _ioLbl==='function') ? _ioLbl(l) : String((l&&l.ioGb)||''); }
  function stkLedWhNm(l){ return String((l && (l.whNm || l.whCd)) || ''); }
  /* 같은 날 줄의 차례 = 올린 시각(처음 올린 때 srcDttm → 없으면 등록 시각) → 장부 번호, 최근이 앞 (2026-12-19 「수불 내역도 시각순으로」).
     출고 줄은 재집계 때 다시 만들어져 장부 번호가 뒤로 가므로, 번호 순서로는 먼저 빠진 출고가 같은 날 창고 이동·조정 위(나중)로 올라가 「재고 n」이 어긋났다. 날짜 차례는 서버가 준 그대로.
     월별 출고현황 somTimeSort 와 같은 규칙 — 고치면 둘 다 */
  function stkLedTimeSort(arr){
    var d8=function(v){ return String(v||'').replace(/[^0-9]/g,'').slice(0,8); }, tk=function(x){ return String(x.srcDttm||x.regDttm||''); };
    return (arr||[]).map(function(x,i){ return { x:x, i:i }; }).sort(function(a,b){
      var da=d8(a.x&&a.x.trxDt), db=d8(b.x&&b.x.trxDt); if(da!==db) return a.i-b.i;
      var ta=tk(a.x||{}), tb=tk(b.x||{}); if(ta && tb && ta!==tb) return ta<tb ? 1 : -1;
      var sa=Number(a.x&&a.x.ledgerSeq)||0, sb=Number(b.x&&b.x.ledgerSeq)||0; if(sa!==sb) return sb-sa;
      return a.i-b.i; }).map(function(o){ return o.x; }); }
  function stkLedWhOn(raw){ var seen={}, n=0, off=false;
    (raw||[]).forEach(function(l){ var c=String((l&&l.whCd)||''); if(!c) return; if(!seen[c]){ seen[c]=1; n++; } if(String(l.whDef||'')!=='Y') off=true; });
    return n>1 || off; }
  /* 줄의 창고 꼬리표는 창고가 하나뿐이어도 늘 보인다 (2026-12-19 — 본사 A1→A2→A3 순서 출고 뒤로 어느 창고에서 빠졌는지 봐야 한다). 머리 줄 창고별 재고(stkLedWhBal)는 종전대로 stkLedWhOn */
  function stkLedTagOn(raw){ return (raw||[]).some(function(l){ return !!(l && l.whCd); }); }
  function stkLedWhTag(l, raw){
    var e=(typeof _cesc==='function') ? _cesc : function(v){ return String(v); }, nm=stkLedWhNm(l); if(!nm) return '';
    var mv=stkLedMove(l), txt=e(nm), tip='이 줄의 창고';
    if(mv){ var other=null; (raw||[]).forEach(function(x){ if(!other && x!==l && String(x.refGb||'')==='MOVE' && String(x.refNo||'')===String(l.refNo||'') && stkLedMove(x)!==mv) other=x; });
      if(other){ txt = (mv==='out') ? (e(nm)+' → '+e(stkLedWhNm(other))) : (e(nm)+' ← '+e(stkLedWhNm(other))); }
      tip = (mv==='out') ? '창고 이동 — 이 창고에서 나가 다른 창고로 옮겨졌습니다(전체 재고는 그대로)' : '창고 이동 — 다른 창고에서 이 창고로 들어왔습니다(전체 재고는 그대로)'; }
    else if(l.ioGb==='I' && !((+l.qty||0)<0)) tip='이 입고가 처음 들어온 창고';
    else if(l.ioGb==='O'){ var sp=/본사 재고 순서/.test(String(l.remark||''));   /* 출고 줄 — 어느 창고에서 빠졌나 (2026-12-19) */
      tip = sp ? '이 창고에서 빠졌습니다 — 기본창고 재고가 모자라 본사 창고 순서(A1 → A2 → A3)대로 이 창고에서 뺐습니다' : '이 창고에서 빠졌습니다';
      return ' <span class="led-wh'+(sp?' led-whsp':'')+'" title="'+tip+'" style="display:inline-block;margin-left:4px;padding:0 6px;border-radius:8px;background:'+(sp?'#fff1dc':'#eef4f2')+';color:'+(sp?'#a85a00':'#27554c')+';border:1px solid '+(sp?'#f0c88a':'#cfe0da')+';font-size:11px;font-weight:700;white-space:nowrap">'+txt+(sp?' ↪':'')+'</span>'; }
    return ' <span class="led-wh" title="'+tip+'" style="display:inline-block;margin-left:4px;padding:0 6px;border-radius:8px;background:'+(mv?'#e8f1fb':'#eef4f2')+';color:'+(mv?'#1b4f86':'#27554c')+';border:1px solid '+(mv?'#b9d2ee':'#cfe0da')+';font-size:11px;font-weight:700;white-space:nowrap">'+txt+'</span>'; }
  /* ② 머리 줄 「본사 재고」 (2026-12-17) — 원장을 본사 창고 줄만 더한 값(창고가 하나뿐이어도 늘 보인다) */
  function stkLedHqOf(raw){ var H=(typeof stkHq==='function') ? stkHq() : null; if(!H || !H.set) return null; var q=0, any=false;
    (raw||[]).forEach(function(l){ if(H.set[String(l.whCd||'')]){ any=true; q+=(l.ioGb==='O') ? -(+l.qty||0) : (+l.qty||0); } }); return Math.round(q); }
  function stkLedHqChip(raw){ var q=stkLedHqOf(raw); if(q==null) return ''; var H=stkHq(), num=function(v){ return (typeof _cnum==='function') ? _cnum(v) : String(v); };
    return ' <span class="led-hq" style="display:inline-block;margin-left:6px;padding:0 8px;border-radius:10px;background:#e8f1fb;border:1px solid #b9d2ee;font-size:12px;white-space:nowrap" title="본사 창고('+((typeof _cesc==='function')?_cesc(H.nm):H.nm)+') 재고 — 이 품목 원장을 본사 창고 줄만 더한 값"><span style="font-weight:700;color:#4c6a8a;margin-right:5px">본사 재고</span><b style="color:'+(q<0?'#c0392b':'#1b4f86')+'">'+num(q)+'</b></span>'; }
  function stkLedWhBal(raw){
    if(!stkLedWhOn(raw)) return stkLedHqChip(raw);
    var e=(typeof _cesc==='function') ? _cesc : function(v){ return String(v); }, num=function(v){ return (typeof _cnum==='function') ? _cnum(v) : String(Math.round(+v||0)); };
    var by={}, ord=[], first=null;
    (raw||[]).forEach(function(l){ var c=String(l.whCd||''); if(!c) return; if(!by[c]){ by[c]={ nm:stkLedWhNm(l), q:0 }; ord.push(c); }
      by[c].q += (l.ioGb==='O') ? -(+l.qty||0) : (+l.qty||0);
      if(l.ioGb==='I' && (+l.qty||0)>0 && String(l.refGb||'')!=='MOVE'){ var d=String(l.trxDt||'').replace(/[^0-9]/g,''); if(!first || d<first.d || (d===first.d && (+l.ledgerSeq||0)<first.s)) first={ d:d, s:(+l.ledgerSeq||0), nm:stkLedWhNm(l) }; } });
    ord.sort();
    var chips=ord.map(function(c){ var q=Math.round(by[c].q); return '<span style="white-space:nowrap;margin-right:9px">'+e(by[c].nm)+' <b style="color:'+(q<0?'#c0392b':'#1f2a37')+'">'+num(q)+'</b></span>'; }).join('');
    return ' <span class="led-whbal" style="font-size:12px;color:#37475a;white-space:nowrap;margin-left:6px" title="창고별 현재고 — 이 품목 원장을 창고마다 더한 값(입고·반품·조정·이동입고 +, 출고·이동출고 −)">🏬 '+chips
      + (first ? '<span style="color:#5a6b7a">· 처음 입고 '+e(first.d.slice(0,4)+'-'+first.d.slice(4,6)+'-'+first.d.slice(6,8))+' '+e(first.nm)+'</span>' : '')+'</span>'+stkLedHqChip(raw); }
  function stkLedMonHead(k, m, o, net, bal, hqBal){
    var num=function(v){ return (typeof _cnum==='function') ? _cnum(v) : String(Math.round(+v||0)); };
    var esc=function(v){ return (typeof _cesc==='function') ? _cesc(v) : String(v); };
    var lab=(k.length===6) ? (k.slice(0,4)+'-'+k.slice(4,6)) : '(일자 없음)';
    var gs=(o||[]).slice().sort(function(a,b){ var x=STK_LEDORD.indexOf(a), y=STK_LEDORD.indexOf(b); return (x<0?99:x)-(y<0?99:y); });
    var bg='background:#fcf8e3;font-weight:800;border-top:2px solid #e3d6a3';
    /* 총합계 말풍선 — 구분마다 재고에 더해진 몫을 부호째 늘어놓는다 : 「입고 +96,000 · 출고 −36,700 · 조정 +50,546 = 109,846」 */
    var sgn=function(v){ v=Math.round(+v||0); return (v<0 ? '−' : '+')+num(Math.abs(v)); };
    var why=gs.map(function(g){ return g+' '+sgn(m[g].sg); }).join(' · ')+' = '+num(net);
    var nt=Math.round(+net||0);
    /* 달 합계 줄 오른쪽(사업장 칸부터 6칸 · 구분 줄 수만큼 세로로) — 「입고 33 · 출고 11 [· 조정 +170] → 해당월재고 39」.
       입고·출고는 그 달에 «보이는 줄»의 합(왼쪽 구분 줄과 같은 숫자), 해당월재고는 그 달 말까지의 원장 누계(bal — 없으면 안 그림) */
    var qOf=function(g){ return m[g] ? Math.round(+m[g].q||0) : 0; };
    var chip=function(nm, v, col){ return '<span style="white-space:nowrap;margin-right:12px"><span style="font-size:11.5px;font-weight:700;color:#8a7a3a;margin-right:5px">'+nm+'</span><span style="font-size:13.5px;color:'+col+'">'+v+'</span></span>'; };
    /* ★조정 옆 «수정재고» (2026-11-22 사용자 그림 — 「조정 +58」에 밑줄 「수정재고 얼마인지 표시가 없어서 헷갈림」) :
         +58 은 증감이라 «58 로 맞췄다»로 읽힌다 ⇒ 그 달 마지막 조정의 「전 -53 → 수정재고 5」를 바로 뒤에 적는다(서버 adjBef·adjAft 가 올 때만).
         그 달에 조정이 여럿이면 「n회 · 마지막 수정재고 b」 — 하나하나는 말풍선에. 수정재고 = 그 조정을 저장한 순간의 재고(그 뒤 출고는 해당월재고에 반영). */
    var adjOf=function(g){ var a=m[g] && m[g].adj; if(!a || !a.length) return '';
      var tip=a.map(function(x){ return x.d+' 전 '+num(x.b)+' → 후 '+num(x.a)+' (증감 '+sgn(x.a-x.b)+')'; }).join('&#10;');
      return '<span class="led-adjv" style="font-size:12px;font-weight:700;color:#0e6657;margin-left:5px" title="'+esc(g)+' — 수정재고 = 그 조정을 저장한 순간의 재고&#10;'+tip+'">('
        + (a.length>1 ? (a.length+'회 · 마지막 수정재고 '+num(a[0].a)) : ('전 '+num(a[0].b)+' → 수정재고 '+num(a[0].a)))+')</span>'; };
    var etc=gs.filter(function(g){ return g!=='입고' && g!=='출고'; }).map(function(g){ return chip(esc(g), sgn(m[g].sg)+adjOf(g), '#5c4a00'); }).join('');
    var balHtml='<td class="led-bal" colspan="6" rowspan="'+gs.length+'" style="'+bg+';text-align:left;padding-left:14px;white-space:nowrap"'
      + ' title="'+esc(lab)+' — 입고·출고 = 이 달에 보이는 줄의 합'+(bal!=null ? ' · 해당월재고 = 이 달 말까지의 재고(원장 전체를 처음부터 이 달까지 더한 값 : 입고·반품·조정 +, 출고 − · 기간 단추와 무관)' : '')+'">'
      + chip('입고', num(qOf('입고')), '#137a6c') + chip('출고', num(qOf('출고')), '#b06a00') + etc
      + (bal!=null ? '<span class="led-balv" style="white-space:nowrap;display:inline-block;padding:1px 9px;border-radius:10px;background:#fff;border:1px solid #d9c98a"><span style="font-size:11.5px;font-weight:800;color:#5c4a00;margin-right:6px">해당월재고</span>'
                     + '<span style="font-size:14.5px;color:'+(Math.round(+bal||0)<0?'#c0392b':'#1f2a37')+'">'+num(Math.round(+bal||0))+'</span></span>' : '')
      + (hqBal!=null ? ' <span class="led-hqv" style="white-space:nowrap;display:inline-block;padding:1px 9px;border-radius:10px;background:#e8f1fb;border:1px solid #b9d2ee" title="본사 재고 — 이 달 말까지 본사 창고 줄만 더한 값"><span style="font-size:11.5px;font-weight:800;color:#4c6a8a;margin-right:6px">본사</span>'
                     + '<span style="font-size:14.5px;color:'+(Math.round(+hqBal||0)<0?'#c0392b':'#1b4f86')+'">'+num(Math.round(+hqBal||0))+'</span></span>' : '')
      + '</td>';
    return gs.map(function(g, gi){
      var s=m[g], l=s.l, ret=(typeof _ioRet==='function') && _ioRet(l), col=ret ? '#c0392b' : (l.ioGb==='O' ? '#b06a00' : '#137a6c');
      return '<tr class="led-mon" data-ym="'+esc(k)+'" title="'+esc(lab)+' '+esc(g)+' 합계 — 이 달에 보이는 '+esc(g)+' 줄 '+s.n+'건의 수량·금액 합 (↳ 대체출고 줄은 윗줄을 나눈 것이라 안 셉니다)">'
        + (gi===0 ? '<td rowspan="'+gs.length+'" style="'+bg+';color:#5c4a00;white-space:nowrap;text-align:left;padding-left:10px">▣ '+esc(lab)+' 합계</td>'
                  + '<td class="led-net" rowspan="'+gs.length+'" style="'+bg+';white-space:nowrap;text-align:right;padding-right:10px" title="'+esc(lab)+' 총합계 = 그 달의 재고 증감 (입고 − 출고 ± 조정·반품)&#10;'+esc(why)+'">'
                  + '<span style="font-size:11.5px;font-weight:700;color:#8a7a3a;margin-right:6px">총합계</span>'
                  + '<span style="font-size:14px;color:'+(nt<0?'#c0392b':'#1f2a37')+'">'+num(nt)+'</span></td>' : '')
        + '<td style="'+bg+';color:'+col+'">'+esc(g)+'</td>'
        + '<td style="'+bg+';text-align:right;color:'+col+'">'+num(s.q)+'</td>'
        + '<td style="'+bg+'"></td>'
        + '<td style="'+bg+';text-align:right;color:#1f2a37">'+num(s.a)+'</td>'
        + '<td style="'+bg+';color:#8a7a3a;font-weight:600;text-align:left;padding-left:10px;white-space:nowrap">'+s.n+'건</td>'
        + (gi===0 ? balHtml : '') + '</tr>';
    }).join('');
  }
  function stkSelKeep(w){
    if(!w || w._savedMax!=null || !w.querySelector) return;
    var sel=w.querySelector('tbody tr.stk-on'); if(!sel) return;
    var kz=kzF(), wr=w.getBoundingClientRect(); if(!(wr.height>0)) return;
    var sr=sel.getBoundingClientRect(), top=sr.top, bot=sr.bottom, n=sel.nextElementSibling;
    while(n && !n.getAttribute('data-main')){ bot=n.getBoundingClientRect().bottom; n=n.nextElementSibling; }   // 딸린 ↳ 줄까지
    var th=w.querySelector('table thead'), tt=w.querySelector('tbody tr.close-total');
    var vTop=wr.top+(th?th.getBoundingClientRect().height:0)+(tt?tt.getBoundingClientRect().height:0), vBot=wr.bottom-2;
    if(top<vTop-1) w.scrollTop-=(vTop-top)/kz;
    else if(bot>vBot+1){ var d=Math.min(bot-vBot, top-vTop); if(d>0) w.scrollTop+=d/kz; }   // 묶음이 상자보다 길면 고른 줄이 맨 위에 오는 데까지만
  }

  /* ══ 표 공통 — N행씩 보여주고 나머지는 스크롤로 자동 이어붙이기(무한 스크롤) ══════════
       쓰는 곳 : 매출내역 4탭(18행) · 재고현황 ①품목별 현재고(10행)
       화면 쪽에서는 '표시행 목록(list)'과 '행 하나를 HTML 로 만드는 함수(rowFn)'만 넘긴다.
       행을 만드는 규칙(그룹 머리행·소계·접기 등)은 화면마다 그대로 두고, 자르고 이어붙이는 일만 여기서 한다.
         lzMount : 머리 N행을 찍고 스크롤 감시를 건다
         lzFill  : 다음 N행을 tbody 에 이어붙인다 (바닥 가까이 오면 자동 호출)
         lzFit   : 표 높이를 N행에 맞춘다 (창이 낮으면 뷰포트에서 자름 — 페이지 스크롤이 생기면 안 된다)
       ※ 페이지 버튼은 없앴다. 대신 하단에 '몇 행까지 나왔는지'와 [모두 표시]를 둔다
         (Ctrl+F 검색·전체 드래그 복사에는 전부 펼쳐야 하므로 수단은 남겨 둔다).
       ※ 상태(_lz)는 표 컨테이너에 붙여 둔다 — 화면마다 표가 따로 살아 있어야 하므로 전역 하나로는 안 된다. */
  function lzIdent(s){ return s; }   // list 가 이미 행 HTML 문자열인 표(①탭·재고현황)용
  function lzMount(o){               // {wrap, pager, head, list, rowFn, rows, capTop, fill}
    var wrap=(typeof o.wrap==='string')?document.getElementById(o.wrap):o.wrap; if(!wrap) return;
    var rows=o.rows||KONET_GRID_ROWS, list=o.list||[], rowFn=o.rowFn||lzIdent;
    var n=Math.min(rows, list.length), body='';
    for(var i=0;i<n;i++) body+=rowFn(list[i]);
    wrap.innerHTML=o.head+body+'</tbody></table>';
    wrap._lz={ list:list, from:n, rowFn:rowFn, rows:rows, pager:o.pager||'', capTop:o.capTop||214, fill:!!o.fill,
               head:o.head,         // 머리줄 HTML — [📥 엑셀출력](lzExcel)이 표를 다시 만들 때 쓴다 (2026-12-04)
               pad:o.pad||46,       // fill 표가 표 아래(행수 안내·설명줄)에 남겨 두는 CSS px (2026-08-28)
               noFit:!!o.noFit };   // noFit = 높이는 화면 쪽 코드가 잡는다(재고현황 ① — _stkLedFit). lzFit 은 손대지 않는다.
    lzFit(wrap); lzBind(wrap);
    // N행이 표 높이보다 짧으면(행이 얇거나 창이 큰 경우) 스크롤이 안 생겨 영영 안 채워지고,
    // fill 표는 화면을 채울 만큼 행이 필요하다 — 어느 쪽이든 찰 때까지 미리 붙인다
    // ★붙일 때마다 lzFit 도 다시 — 행수 상한(lim=z.rows/배율)은 행이 실제로 붙어야 높이에 반영된다(2026-08-28)
    for(var g=0; wrap._lz.from<list.length && wrap.scrollHeight<=wrap.clientHeight+2 && g<200; g++){ lzFill(wrap); lzFit(wrap); }
    lzInfo(wrap);
    lzStickyFit(wrap);
  }
  /* ★얼린 머리줄(thead) 높이를 재서 CSS 변수 --thh 로 넣는다 (2026-08-31).
       머리줄 밑에 붙는 <총합계> 줄이 top:var(--thh) 로 그 자리를 잡는다.
     ⚠종전엔 CSS 에 top:34px 로 박아 뒀다 — 화면 배율(가+/가-)이나 글꼴이 달라지면 머리줄 높이가
       34 와 어긋나서, 크면 총합계가 머리줄을 덮고 작으면 그 틈으로 <자료 줄이 지나가 보였다>.
       (마감현황에서 머리줄과 총합계 사이에 딴 줄이 끼어 보이던 것이 이것)
     ★lzMount 를 거치는 표 전부에 한 번에 걸린다 — 화면마다 따로 부를 필요가 없다. */
  function lzStickyFit(wrap){
    try{
      if(!wrap || !wrap.querySelector('tbody tr.close-total')) return;
      var th=wrap.querySelector('table thead');
      if(th && th.offsetHeight>0) wrap.style.setProperty('--thh', th.offsetHeight+'px');
    }catch(e){}
  }
  /* 창 크기가 바뀌면 머리줄 높이도 달라진다 — 열려 있는 표를 모두 다시 맞춘다 */
  window.addEventListener('resize', function(){
    var ws=document.querySelectorAll('[id$="Wrap"]');
    for(var i=0;i<ws.length;i++) lzStickyFit(ws[i]);
  });
  /* 글자 축소·확대(ui-fontsize.js)가 인라인 패널에 건 zoom 배율 — 화면 px ↔ 패널 CSS px 환산용.
     (2026-08-28 「재고현황도 글자 축소시 하단 빈공간」 — innerHeight 로 잰 값을 CSS px 로 박는 곳은
      전부 이 배율로 나눠야 축소 시 표가 화면 바닥까지 온다) */
  function kzF(){ var v=parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--kz')); return (v>0)?v:1; }
  function lzFit(wrap){
    var z=wrap._lz; if(!z) return;
    if(z.noFit) return;                                          // 높이는 화면 쪽(_stkLedFit 등)이 잡는다
    var cap=Math.max(240, window.innerHeight/kzF()-z.capTop);   // 창을 벗어나면 안 됨 (/kzF = 배율 역보정)
    /* ★fill 표(매출내역 탭들)는 <화면 바닥까지> 쓴다 (2026-08-04 "빈공간").
         N행 높이로 상한을 걸면 큰 화면에서 표 아래가 텅 비었다. 표 시작 위치를 실측해
         (창높이 − 시작위치 − 하단안내줄) 로 상한을 잡는다 — 행이 모자라면 표는 짧게 끝나고,
         남으면 lzMount 의 미리 붙이기가 바닥까지 채운다.
       재고현황처럼 표 두 개를 한 화면에 두는 곳은 fill 없이 종전(N행 상한) 그대로다. */
    if (z.fill && wrap.offsetParent){
      var top=wrap.getBoundingClientRect().top + (window.scrollY||window.pageYOffset||0);
      cap=Math.max(240, (window.innerHeight - top)/kzF() - (z.pad||46));   // /kzF = 배율 역보정 (innerHeight·top 은 실화면 px)
      wrap.style.maxHeight=cap+'px';
      return;
    }
    var tb=wrap.querySelector('table');
    if(!tb){ wrap.style.maxHeight=cap+'px'; return; }
    // 행 높이가 종류마다 달라(그룹 머리행·설명행) 계산하지 않고 실측한다. +1 = 맨 위 '■ 총합계' 줄
    /* ★행수 상한을 배율로 나눈다 (2026-08-28 「마감현황도 글자 폰트 축소시 빈공간」) —
       N행 상한은 100% 기준의 <화면에 맞는 높이>다. 축소하면 줄이 낮아져 N행이 화면의 일부만 쓰고
       아래가 빈다 → 80% 면 N/0.8 행까지 재서 렌더 높이를 100% 때와 같게 유지한다(cap 이 최종 안전망). */
    var lim=Math.ceil(z.rows / kzF());
    var px=(tb.tHead?tb.tHead.offsetHeight:0), rs=(tb.tBodies[0]?tb.tBodies[0].rows:[]);
    for(var i=0;i<rs.length && i<=lim;i++) px+=rs[i].offsetHeight;
    wrap.style.maxHeight=Math.min(px+2, cap)+'px';
  }
  function lzFill(wrap){
    var z=wrap&&wrap._lz; if(!z || z.from>=z.list.length) return;
    var tb=wrap.querySelector('tbody'); if(!tb){ wrap._lz=null; return; }
    var to=Math.min(z.from+z.rows, z.list.length), s='';
    for(var i=z.from;i<to;i++) s+=z.rowFn(z.list[i]);
    tb.insertAdjacentHTML('beforeend', s);
    z.from=to; lzInfo(wrap);
  }
  function lzShowAll(id){   // [모두 표시] — 남은 행을 한 번에 (검색·복사용)
    var wrap=document.getElementById(id), z=wrap&&wrap._lz; if(!z || z.from>=z.list.length) return;
    var tb=wrap.querySelector('tbody'); if(!tb) return;
    var s=''; for(var i=z.from;i<z.list.length;i++) s+=z.rowFn(z.list[i]);
    tb.insertAdjacentHTML('beforeend', s); z.from=z.list.length; lzInfo(wrap);
  }
  function lzBind(wrap){
    if(wrap._lzBound) return; wrap._lzBound=1;   // 컨테이너는 그대로 있고 안쪽만 갈리므로 한 번만 건다
    wrap.addEventListener('scroll', function(){
      var z=wrap._lz; if(!z || z.from>=z.list.length) return;
      if(wrap.scrollTop+wrap.clientHeight >= wrap.scrollHeight-60) lzFill(wrap);   // 바닥 60px 전에 미리 채운다
    });
    window.addEventListener('resize', function(){
      if(!(wrap._lz && wrap.querySelector('table'))) return;
      lzFit(wrap);
      /* 배율 축소(가－)도 resize 로 들어온다 — 높이가 커졌으면 모자란 행을 이어 붙여야 빈칸이 없다(2026-08-28) */
      for(var g=0; wrap._lz.from<wrap._lz.list.length && wrap.scrollHeight<=wrap.clientHeight+2 && g<200; g++){ lzFill(wrap); lzFit(wrap); }
    });
  }
  function lzInfo(wrap){
    var z=wrap._lz; if(!z || !z.pager) return;
    var pg=document.getElementById(z.pager); if(!pg) return;
    /* 행 수는 <자료 줄>만 센다 — 재고현황 [🏷 매입처별]의 매입처 머리줄(__vg)은 뺀다(2026-09-13). 다른 표는 __vg 가 없어 종전과 같다 */
    var _cnt=function(n){ var c=0; for(var i=0;i<n;i++){ var x=z.list[i]; if(!(x && x.__vg)) c++; } return c; };
    var tot=_cnt(z.list.length), shown=_cnt(Math.min(z.from, z.list.length));
    if(z.from>=z.list.length){ pg.innerHTML = tot>z.rows
        ? '<span style="color:#9aa7b3;font-size:12px">총 '+tot.toLocaleString()+'행 — 모두 표시됨</span>' : '';
      return; }
    pg.innerHTML='<span style="color:#5a6b7a;font-size:12px">'+shown.toLocaleString()+' / <b>'+tot.toLocaleString()+'</b>행'
      +' <span style="color:#9aa7b3">— 아래로 스크롤하면 이어서 나옵니다</span></span>'
      +' <button type="button" onclick="lzShowAll(\''+wrap.id+'\')" style="margin-left:8px" title="남은 행을 한 번에 펼칩니다(검색·복사용)">모두 표시</button>';
  }
  /* ══ 표 공통 — «지금 화면의 표 그대로» 엑셀 (2026-12-04 사용자 「입고내역 해당별 엑셀출력 추가(기존 스타일로)」 · 「매출내역도 추가해줘」) ══
       lzMount 로 그린 표는 무엇이든 낸다 : 머리줄(o.head) + 표시행 전부(list × rowFn — 스크롤로 아직 안 붙은 줄까지)를 떼어 낸 표로 만들고 칸을 읽는다.
       ⇒ 화면이 고른 묶음(일자 ▸ 매입처 / 매입처 ▸ 일자) · 탭 · 접힘이 «그대로» 나온다. 접어 둔 묶음은 합계 줄만 나온다(모두 접으면 묶음 합계표가 된다).
       · 줄 종류는 tr 의 클래스로 : close-total = 총합계(크림) · close-grp = 1단 묶음(보라) · close-sub = 2단 묶음(연두) · 그 밖 = 자료 줄. thead = 머리(하늘).
       · 서식은 마감장(거래처 매출장 · 마감 xlsClose) · 품목별재고현황(stkExcel)과 같은 꼴 — 맑은 고딕 10 · 제목 15 굵게(두 줄 병합) · 조회조건 줄(밑줄) · 테두리.
       · 숫자 = «오른쪽 맞춤 칸»이고 숫자 꼴(1,234 · -5 · 12.5)일 때만 숫자로 넣는다. 품목코드 · 매입처코드는 오른쪽 맞춤이 아니라 글자로 남는다(쉼표가 찍히지 않게).
       · colspan · rowspan 은 엑셀 병합으로. 칸 글자색(#rrggbb)은 자료 줄에만 옮긴다(차이 빨강 · 미정산 호박색).
       인자 { wrap, title, cond:[…], file, sheet } — 화면마다 얇은 함수(inbExcel · ohExcel)가 제목 · 조건 글만 만들어 넘긴다 */
  function lzExcel(o){
    var wrap=(typeof o.wrap==='string') ? document.getElementById(o.wrap) : o.wrap, z=wrap && wrap._lz;
    var warn=function(m){ if(typeof window._alertBox==='function') window._alertBox(m); else alert(m); };
    if(!z || !z.head || !z.list || !z.list.length || !wrap.querySelector('table')){ warn('엑셀로 낼 자료가 없습니다. 먼저 조회해 주세요.'); return; }
    ssLoadStyleXlsx(function(XLSXS){
      var LIB=XLSXS || window.XLSX, styled=!!XLSXS;            // 서식본을 못 불러오면 원본(무색)으로라도 저장
      if(!LIB || !LIB.utils){ warn('엑셀 도구를 불러오지 못했습니다 — 화면을 새로 고친 뒤 다시 해 보세요.'); return; }
      var html=z.head, i; for(i=0;i<z.list.length;i++) html+=z.rowFn(z.list[i]);
      var box=document.createElement('div'); box.innerHTML=(html+'</tbody></table>').replace(/<br\s*\/?>/gi, ' ');
      var tb=box.querySelector('table'); if(!tb){ warn('엑셀로 낼 표를 만들지 못했습니다.'); return; }
      var wch=function(s){ var w=0; String(s==null?'':s).split('').forEach(function(ch){ w+=(ch.charCodeAt(0)>255 ? 1.8 : 1); }); return w; };
      var TOP=3, aoa=[], kinds=[], meta=[], merges=[], occ={}, NC=0, W=[], nHead=0, nRow=0;
      var trs=tb.querySelectorAll('tr'), r, c, k, a, b;
      for(r=0;r<trs.length;r++){
        var tr=trs[r], inHead=!!(tr.parentNode && tr.parentNode.tagName==='THEAD'), cls=' '+(tr.className||'')+' ';
        var kind=inHead ? 'h' : (cls.indexOf(' close-total ')>=0 ? 'tot' : (cls.indexOf(' close-grp ')>=0 ? 'grp' : (cls.indexOf(' close-sub ')>=0 ? 'sub' : 'row')));
        var row=[], mrow=[], cells=tr.children; c=0;
        for(k=0;k<cells.length;k++){
          var td=cells[k]; if(td.tagName!=='TD' && td.tagName!=='TH') continue;
          while(occ[r+'|'+c]){ row[c]=''; mrow[c]=occ[r+'|'+c]; c++; }          // 윗줄 rowspan 이 차지한 칸
          var cs=Math.max(1, parseInt(td.getAttribute('colspan'), 10)||1), rs=Math.max(1, parseInt(td.getAttribute('rowspan'), 10)||1);
          var st=String(td.getAttribute('style')||'').toLowerCase().replace(/\s+/g, ''), tc=' '+(td.className||'')+' ';
          var txt=String(td.textContent||'').replace(/\s+/g, ' ').replace(/^[▶▼]\s*/, '').trim();   // 접기 화살표는 뺀다
          var right=st.indexOf('text-align:right')>=0, left=(tc.indexOf(' txt-l ')>=0 || st.indexOf('text-align:left')>=0);
          var cm=/(?:^|;)color:#([0-9a-f]{6})/.exec(st), v=txt, dec=false;
          if(!inHead && right && /^-?\d[\d,]*(\.\d+)?$/.test(txt)){ var nv=Number(txt.replace(/,/g, '')); if(isFinite(nv)){ v=nv; dec=txt.indexOf('.')>=0; } }
          var m={ al:(right ? 'right' : (left ? 'left' : 'center')), color:(cm ? cm[1].toUpperCase() : ''), dec:dec };
          row[c]=v; mrow[c]=m;
          for(b=1;b<cs;b++){ row[c+b]=''; mrow[c+b]=m; }
          for(a=1;a<rs;a++) for(b=0;b<cs;b++) occ[(r+a)+'|'+(c+b)]=m;
          if(cs>1 || rs>1) merges.push({ s:{ r:TOP+r, c:c }, e:{ r:TOP+r+rs-1, c:c+cs-1 } });
          if(cs===1) W[c]=Math.max(W[c]||0, (typeof v==='number') ? (txt.length+1) : wch(txt));
          c+=cs;
        }
        while(occ[r+'|'+c]){ row[c]=''; mrow[c]=occ[r+'|'+c]; c++; }
        NC=Math.max(NC, c); aoa.push(row); kinds.push(kind); meta.push(mrow);
        if(inHead) nHead++; else if(kind==='row') nRow++;
      }
      if(!NC){ warn('엑셀로 낼 자료가 없습니다.'); return; }
      var E=function(n){ var x=[]; for(var j=0;j<n;j++) x.push(''); return x; };
      aoa.forEach(function(x){ for(var j=0;j<NC;j++) if(x[j]===undefined) x[j]=''; });
      var now=new Date(), p2=function(n){ return ('0'+n).slice(-2); }, stamp=now.getFullYear()+'-'+p2(now.getMonth()+1)+'-'+p2(now.getDate())+' '+p2(now.getHours())+':'+p2(now.getMinutes());
      var compE=document.querySelector('.side-comp'), comp=compE ? String(compE.textContent||'').replace(/^[^0-9A-Za-z가-힣(]+/, '').trim() : '';
      var title=String(o.title||'표'), cond=(o.cond||[]).filter(function(x){ return !!x; });
      aoa=[ [title].concat(E(NC-1)), E(NC), ['조회조건 : '+cond.join(' · ')+'   |   출력일자 : '+stamp+(comp ? '   |   '+comp : '')].concat(E(NC-1)) ].concat(aoa);
      kinds=['t','t','p'].concat(kinds); meta=[[],[],[]].concat(meta);
      merges=[ { s:{ r:0, c:0 }, e:{ r:1, c:NC-1 } }, { s:{ r:2, c:0 }, e:{ r:2, c:NC-1 } } ].concat(merges);
      var ws=LIB.utils.aoa_to_sheet(aoa), rr, cc, ref;
      if(styled){
        var bd={ style:'thin', color:{ rgb:'000000' } }, bx={ top:bd, bottom:bd, left:bd, right:bd }, FILL={ grp:'ECC7FF', sub:'EEFFB9', tot:'FCF8E3' };
        for(rr=0;rr<aoa.length;rr++){ var kd=kinds[rr];
          for(cc=0;cc<NC;cc++){ ref=LIB.utils.encode_cell({ r:rr, c:cc }); if(!ws[ref]) ws[ref]={ t:'s', v:'' };
            var mm=(meta[rr] && meta[rr][cc]) || {}, s={ font:{ name:'맑은 고딕', sz:10 }, alignment:{ vertical:'center', wrapText:true } };
            if(kd==='t'){ s.font={ name:'맑은 고딕', sz:15, bold:true }; s.alignment.horizontal='center'; }
            else if(kd==='p'){ s.alignment.horizontal='left'; s.border={ bottom:bd }; }
            else if(kd==='h'){ s.font.bold=true; s.alignment.horizontal='center'; s.fill={ fgColor:{ rgb:'D9EDF7' } }; s.border=bx; }
            else {
              s.border=bx; s.fill={ fgColor:{ rgb:(kd==='row' ? 'FFFFFF' : FILL[kd]) } };
              s.alignment.horizontal=mm.al||'center';
              if(kd!=='row') s.font.bold=true;
              else if(mm.color) s.font.color={ rgb:mm.color };
              if(ws[ref].t==='n') ws[ref].z=(mm.dec ? '#,##0.##' : '#,##0');
            }
            ws[ref].s=s; } }
      } else {
        for(rr=TOP;rr<aoa.length;rr++) for(cc=0;cc<NC;cc++){ ref=LIB.utils.encode_cell({ r:rr, c:cc }); if(ws[ref] && ws[ref].t==='n') ws[ref].z='#,##0'; }
      }
      ws['!merges']=merges;
      var cols=[]; for(cc=0;cc<NC;cc++) cols.push({ wch:Math.max(6, Math.min(50, (W[cc]||8)+2)) });
      ws['!cols']=cols;
      ws['!rows']=aoa.map(function(x, j){ return { hpt:(j<2 ? 18.75 : 16.5) }; });
      ws['!freeze']={ xSplit:0, ySplit:TOP+nHead, topLeftCell:'A'+(TOP+nHead+1), activePane:'bottomLeft', state:'frozen' };   // 제목 · 조건 · 머리줄 고정
      var safe=function(t){ return String(t||'').replace(/[\\\/:*?"<>|\[\]]/g, ' ').replace(/\s+/g, ' ').trim(); };
      var wb=LIB.utils.book_new(); LIB.utils.book_append_sheet(wb, ws, (safe(o.sheet||title)||'Sheet1').slice(0, 31));
      LIB.writeFile(wb, (safe(o.file||title)||'엑셀')+'.xlsx');
      if(window._toast) _toast('📥 '+title+' — '+(nRow ? ('자료 '+nRow.toLocaleString()+'줄') : '묶음 합계 줄만(모두 접힌 상태)')+' 엑셀로 저장했습니다'+(styled ? '' : ' (서식 없이)'), 'success');
    });
  }
  window.lzExcel=lzExcel;
  /* 입고내역 [📥 엑셀출력] — 지금 묶음(일자 ▸ 매입처 / 매입처 ▸ 일자) · 접힘 그대로. 묶음 기준(_inbGrpBy)은 JSP 쪽 변수라 있을 때만 읽는다 */
  function inbExcel(){
    var v=function(id){ var e=document.getElementById(id); return e ? String(e.value||'').trim() : ''; };
    var ven=(typeof _inbGrpBy!=='undefined' && _inbGrpBy==='ven'), f=v('inbFrom'), t=v('inbTo'), q=v('inbSrch');
    var cond=['입고일 '+((f && t) ? (f+' ~ '+t) : '전체'), '묶음 '+(ven ? '매입처 ▸ 일자' : '일자 ▸ 매입처')]; if(q) cond.push('검색 「'+q+'」');
    lzExcel({ wrap:'inbWrap', title:'입고내역', cond:cond, sheet:'입고내역',
              file:'입고내역_'+((f && t) ? (f.replace(/-/g, '')+'-'+t.replace(/-/g, '')) : '전체')+'_'+(ven ? '매입처별' : '일자별') });
  }
  window.inbExcel=inbExcel;
  /* 매출내역(일자별/품목별 납품실적 조회) [📥 엑셀출력] — 지금 켜져 있는 탭 · 접힘 그대로 */
  function ohExcel(){
    var v=function(id){ var e=document.getElementById(id); return e ? String(e.value||'').trim() : ''; };
    var on=document.querySelector('#ohTabs .ctab.on'), tab=on ? String(on.textContent||'').replace(/[^0-9A-Za-z가-힣▸()·\s]/g, '').replace(/\s+/g, ' ').trim() : '';
    var f=v('slsFrom'), t=v('slsTo'), q=v('slsItemCd'), dcE=document.getElementById('ohDcLbl'), dc=dcE ? String(dcE.textContent||'').trim() : '';
    var cond=['납품일자 '+((f && t) ? (f+' ~ '+t) : (f||t||'전체')), '출고장 '+(dc||'전체')]; if(tab) cond.push('보기 '+tab); if(q) cond.push('품목·사업장 「'+q+'」');
    lzExcel({ wrap:'ohWrap', title:'일자별/품목별 납품실적 조회'+(tab ? ' — '+tab : ''), cond:cond, sheet:'매출내역',
              file:'매출내역_'+(tab ? tab.replace(/[▸·\s]+/g, '_')+'_' : '')+((f && t) ? (f.replace(/-/g, '')+'-'+t.replace(/-/g, '')) : '전체') });
  }
  window.ohExcel=ohExcel;
  // 매출내역 4탭 — 위 공통 표에 얹기 (호출부는 list/rowFn 만 넘긴다)
  function _ohIdent(s){ return s; }
  function _ohMount(wrap, head, list, rowFn){
    lzMount({ wrap:wrap, pager:'ohPager', head:head, list:list, rowFn:rowFn, rows:OH_ROWS, capTop:214, fill:true });
  }
  /* ══ 매출내역 기간 빠른 선택 (2026-07-27 요청) ═══════════════════════════════
     당일 / 1주일(오늘 포함 최근 7일) / 해당월(1일~오늘, 말일 아님) / 직접 입력.
     · 프리셋 3개는 누르는 즉시 조회, '직접 입력'은 날짜만 열어 두고 [조회]를 기다린다.
     · 모드는 `_ohRg` 에 담되 **날짜칸 값과 어긋나면 자동으로 '직접 입력'으로 내려간다**
       (`ohRangeSync`) — 손으로 날짜를 고치거나 업로드가 기간을 바꿔도(slsSyncDates)
       버튼 표시가 실제 조회기간과 거짓말하지 않게. ★버튼 색만 바꾸고 조회는 안 한다. */
  var _ohRg='d';                                   // 진입 기본 = 당일 (2026-07-27 사용자 요청, 종전 '해당월')
  function _ohDayShift(n){ var d=new Date(); d.setDate(d.getDate()+n); return d.getFullYear()+'-'+ssPad(d.getMonth()+1)+'-'+ssPad(d.getDate()); }
  function _ohRgRange(m){
    if(m==='d') return [SS_TODAY, SS_TODAY];
    if(m==='w') return [_ohDayShift(-6), SS_TODAY];            // 오늘 포함 7일
    if(m==='m') return [SS_TODAY.slice(0,7)+'-01', SS_TODAY];  // 이번 달 1일 ~ 오늘
    return null;                                               // 'c' = 직접 입력
  }
  function ohRangeSync(){
    var fe=document.getElementById('slsFrom'), te=document.getElementById('slsTo');
    if(!fe || !te) return;   // ★head 로드 시점엔 패널이 아직 없다 — 빈 값으로 비교하면 기본(당일)이 '직접 입력'으로 내려간다
    var f=fe.value||'', t=te.value||'';
    var r=_ohRgRange(_ohRg);
    if(r && (f!==r[0] || t!==r[1])) _ohRg='c';                 // 칸을 손대면 직접 입력으로
    [['d','ohRgD'],['w','ohRgW'],['m','ohRgM'],['c','ohRgC']].forEach(function(p){
      var b=document.getElementById(p[1]); if(b) b.className=(p[0]===_ohRg)?'btn-teal':'btn-line';
    });
  }
  function ohRange(m){
    _ohRg=m;
    var r=_ohRgRange(m);
    if(!r){ ohRangeSync(); var e=document.getElementById('slsFrom');   // 직접 입력 — 시작일 칸으로 넘긴다
            if(e){ e.focus(); if(e.showPicker){ try{ e.showPicker(); }catch(x){} } } return; }
    var a=document.getElementById('slsFrom'), b=document.getElementById('slsTo');
    if(a) a.value=r[0];
    if(b) b.value=r[1];
    ohRangeSync();
    ohQuery();                                                 // 프리셋은 누르는 즉시 조회
  }
  // 진입 기본값 = 당일(오늘 하루) — 기본 모드 `_ohRg='d'` 와 반드시 같아야 한다
  //  (어긋나면 ohRangeSync 가 곧바로 '직접 입력'으로 내려버린다)
  function slsInit(){
    var f=document.getElementById('slsFrom'), t=document.getElementById('slsTo');
    if(f && !f.value) f.value=SS_TODAY;
    if(t && !t.value) t.value=SS_TODAY;
    ohRangeSync();
  }
  // 업로드 후 = 엑셀 납품일자가 속한 '달 전체'(1일~말일)로 조회기간 셋팅
  //  · 여러 달이 섞이면 가장 이른 달 1일 ~ 가장 늦은 달 말일
  function slsSyncDates(){
    var all=[];
    _slsFiles.forEach(function(f){ f.rows.forEach(function(r){ if(r.dlvDt) all.push(r.dlvDt); }); });
    if(!all.length) return;
    all.sort();
    var a=all[0], z=all[all.length-1];
    var y1=+a.slice(0,4), m1=+a.slice(5,7);
    var y2=+z.slice(0,4), m2=+z.slice(5,7);
    var last=new Date(y2, m2, 0).getDate();
    var f=document.getElementById('slsFrom'), t=document.getElementById('slsTo');
    if(f) f.value=y1+'-'+ssPad(m1)+'-01';
    if(t) t.value=y2+'-'+ssPad(m2)+'-'+ssPad(last);
    ohRangeSync();   // 업로드가 기간을 바꿨으니 기간 버튼 표시도 맞춘다(대개 '직접 입력'으로 내려감)
  }
  document.addEventListener('DOMContentLoaded', function(){ ssInit(); slsInit(); });
  (function(){ ssInit(); slsInit(); })();

  /* ══════════════════════════════════════════════════════════════════════════
     정산실적 (2026-08-02 요청) — 좌측 메뉴 [매출 관리 ▸ 정산실적]
     출고장이 준 **정산서 원본(TBL_SALES_MST)** 을 일자별·품목별로 그대로 펴서 본다.
     거래처(웰스토리) 쪽 '일자별/품목별납품실적조회' 화면과 같은 칸 구성.

     ★새 수집이 없다 — selectSalesMst 가 이미 전부 내려준다
       (발주량 ORD_QTY · 입고량 OUT_QTY · 정산수량 SETTLE_QTY · 납품유형 DLV_TYPE · 규격 · 단위 · 입고일자 OUT_DT).
     ★'매입금액' 칸은 만들지 않았다 — 우리 DB에 없는 값이다. 그 화면의 매입금액은
       거래처가 우리에게 줄 돈이라 우리 입장에서는 정산금액이 곧 받을 돈이다.
       매입가 이력으로 추정치를 넣을 수는 있지만 실제 청구액이 아니라 오해를 부른다.
     ★입고량이 음수(반품)면 금액도 음수로 온다 — 원본 그대로 보여 주고 색만 붉게 준다.
     ══════════════════════════════════════════════════════════════════════════ */
  var _spRows=[];
  /* 정산실적 전용 접기 상태 — ★ohGrp/_ohCol 을 쓰면 안 된다. 그건 매출내역(ohRender)을 다시 그려서
     이 화면이 통째로 사라진다. 키는 g1:묶음 / g2:묶음|출고장. 기본은 둘 다 펼침. */
  var _spCol={}, _spAllCol=false;                 // _spAllCol = 전체 접힘 여부(기본 펼침)
  /* 개별 지정(_spCol)이 있으면 그것을, 없으면 전체 상태(_spAllCol)를 따른다 —
     매출내역의 _ohIsCol2 와 같은 방식이라 조작감이 같다. */
  function _spIsCol(k){ return (k in _spCol) ? _spCol[k] : _spAllCol; }
  function spGrp(k){
    k=decodeURIComponent(k);
    _spCol[k]=!_spIsCol(k);
    _ohKeepScroll(spRender);        // 접었다 펴도 화면이 맨 위로 튀지 않게
  }
  /* 전체 접기/펼치기 — 개별 지정을 지우고 전체 상태만 남긴다(안 지우면 한두 개가 반대로 남는다) */
  function spAllToggle(){
    _spAllCol=!_spAllCol; _spCol={};
    _ohKeepScroll(spRender);
  }
  function _spUpdAllBtn(){
    var b=document.getElementById('spAllBtn');
    if(b) b.innerHTML = _spAllCol ? '⊞ 전체 펼치기' : '⊟ 전체 접기';
  }
  function spEnter(){
    spTabsEnsure();
    var f=document.getElementById('spFrom');
    if(f && !f.value){ spRange('m'); return; }     // 첫 진입 = 이번 달
    if(!_spRows.length) spLoad();
  }
  /* ══ 정산실적 ▸ 「정산실적 가져오기」 탭 (2027-01-02 사용자 「정산실적 메뉴에 정산실적가져오기 탭추가 · 가져온 이력 및 가져오기 추가」) ══
     · 가져오기 = 판매 등록의 [📥 정산서 가져오기] 와 같은 것(konetSlsExcelPick → 확인·저장 창). 판매 등록 쪽 단추는 그대로 둔다(사용자 「설명 후 결정」).
     · 이력 = /sales/salesImpHist.do (읽기 전용) — 파일 하나의 한 번 가져오기가 한 줄. 같은 파일을 다시 가져와 바뀐 앞의 것은 회색 「바뀜」.
     ★셸 JSP 에 글을 더 못 넣어(_jspService 65,535) 탭·내용을 여기서 만든다. */
  var _spTab='list', _spImpRows=[], _spImpBusy=false;
  function _spYmd(d){ return d.getFullYear()+'-'+('0'+(d.getMonth()+1)).slice(-2)+'-'+('0'+d.getDate()).slice(-2); }
  function _spD8(v){ v=''+(v||''); return v.length===8 ? v.slice(0,4)+'-'+v.slice(4,6)+'-'+v.slice(6,8) : v; }
  function spTabsEnsure(){
    if(document.getElementById('spTabs')) return;
    var pn=document.getElementById('panel-settlePerf'), hd=pn && pn.querySelector('.logi-head'); if(!hd) return;
    var tb=document.createElement('div'); tb.className='close-tabs'; tb.id='spTabs'; tb.style.marginTop='0';
    tb.innerHTML='<button type="button" class="ctab on" data-t="list" onclick="spTab(\'list\')">🧾 정산실적 조회</button>'
                +'<button type="button" class="ctab" data-t="imp" onclick="spTab(\'imp\')">📥 정산실적 관리</button>';
    hd.parentNode.insertBefore(tb, hd.nextSibling);
    var bx=document.createElement('div'); bx.id='spImpBox'; bx.style.display='none';
    bx.innerHTML=
       '<div class="card" style="padding-top:10px; padding-bottom:10px">'
      +  '<div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap; margin-bottom:6px">'
      +    '<b style="font-size:15px; color:#137a6c">📊 발주현황표 대비 정산서</b>'
      +    '<button type="button" class="btn-line" style="height:30px; padding:0 9px" onclick="spBdMove(-1)" title="앞 달">◀</button>'
      +    '<input type="month" id="spBdYm" onchange="spBdLoad()" style="height:30px; border:1px solid #dfe6e3; border-radius:6px; padding:0 6px; font-family:inherit; font-size:13.5px">'
      +    '<button type="button" class="btn-line" style="height:30px; padding:0 9px" onclick="spBdMove(1)" title="다음 달">▶</button>'
      +    '<span id="spBdSum" style="font-size:13.5px; color:#37475a"></span>'
      +    '<span style="margin-left:auto; font-size:12.5px; color:#5a6b7a; white-space:nowrap">'
      +      '<i style="display:inline-block; width:12px; height:12px; border-radius:3px; background:#3fa98f; vertical-align:-1px"></i> 정산서 옴 &nbsp;'
      +      '<i style="display:inline-block; width:12px; height:12px; border-radius:3px; background:#e05a5a; vertical-align:-1px"></i> 안 옴 &nbsp;'
      +      '<i style="display:inline-block; width:12px; height:12px; border-radius:3px; background:#f0b64a; vertical-align:-1px"></i> 정산서만 있음 &nbsp;'
      +      '<i style="display:inline-block; width:12px; height:12px; border-radius:3px; background:#cfd8e2; vertical-align:-1px"></i> 납기 전</span>'
      +  '</div>'
      +  '<div style="display:flex; align-items:center; gap:16px; flex-wrap:wrap">'
      +    '<div id="spBdWrap" style="flex:0 1 auto; min-width:0; overflow-x:auto"></div>'
      +    '<div style="flex:1 1 260px; display:flex; flex-direction:column; align-items:center; justify-content:center; gap:8px; padding:8px 0">'
      +      '<button type="button" style="height:42px; padding:0 22px; font-size:15px; font-weight:800; font-family:inherit; color:#fff; background:#e8792b; border:1px solid #d96a1c; border-radius:8px; cursor:pointer; white-space:nowrap" onclick="konetSlsExcelPick()" title="출고장이 준 정산 엑셀을 고릅니다(여러 개 가능). 고르면 확인·저장 창이 열립니다.">📥 정산서 가져오기</button>'
      +      '<span style="font-size:13.5px; color:#5a6b7a; line-height:1.5; text-align:center">출고장이 보내준 <b>정산서</b> 엑셀을 고르면 확인·저장 창이 열립니다 (여러 개 가능).<br>출고장은 파일명에서 인식합니다 — 2026.07.11_평택.xlsx → 평택</span>'
      +    '</div>'
      +  '</div>'
      +'</div>'
      +'<div class="card">'
      +  '<div class="form-row" style="margin-bottom:6px; align-items:flex-end">'
      +    '<div class="fld" style="flex:0 0 auto"><label>&nbsp;</label><b style="display:block; height:36px; line-height:36px; font-size:15px; color:#137a6c">🕘 가져온 이력</b></div>'
      +    '<div class="fld" style="flex:0 0 120px"><label>기준</label><select id="spImpBase" onchange="spImpBaseChg()"><option value="dlv" selected>납기일자</option><option value="reg">가져온 날</option></select></div>'
      +    '<div class="fld" style="flex:0 0 150px"><label id="spImpFromL">납기일자(시작)</label><input type="date" id="spImpFrom"></div>'
      +    '<div class="fld" style="flex:0 0 150px"><label id="spImpToL">납기일자(종료)</label><input type="date" id="spImpTo"></div>'
      +    '<div class="fld" style="flex:0 0 auto"><label>기간</label><div style="display:flex; gap:4px">'
      +      '<button type="button" class="btn-line" style="height:36px; padding:0 12px" onclick="spImpRange(0)">오늘</button>'
      +      '<button type="button" class="btn-line" style="height:36px; padding:0 12px" onclick="spImpRange(7)">1주일</button>'
      +      '<button type="button" class="btn-line" style="height:36px; padding:0 12px" onclick="spImpRange(30)">1개월</button>'
      +      '<button type="button" class="btn-line" style="height:36px; padding:0 12px" onclick="spImpRange(90)">3개월</button></div></div>'
      +    '<div class="fld" style="flex:0 0 200px"><label>파일·출고장</label><input type="search" id="spImpQ" placeholder="전체 (부분검색)" oninput="spImpRender()"></div>'
      +    '<div class="fld" style="flex:0 0 90px"><button type="button" class="btn-teal" style="width:100%" onclick="spImpLoad()">조회</button></div>'
      +    '<label style="flex:0 0 auto; display:inline-flex; align-items:center; gap:5px; height:36px; margin:0 0 0 4px; cursor:pointer; font-size:13.5px; color:#37475a; white-space:nowrap"><input type="checkbox" id="spImpOld" checked onchange="spImpRender()" style="flex:0 0 15px; width:15px; height:15px; margin:0; padding:0"> 다시 가져와 바뀐 것도 보기</label>'
      +  '</div>'
      +  '<div class="close-summary" id="spImpSum" style="margin:0 0 6px"></div>'
      +  '<div id="spImpWrap" style="max-height:calc(100vh / var(--kz,1) - 490px); min-height:180px; overflow:auto"></div>'
      +'</div>';
    pn.appendChild(bx);
  }
  function spTab(t){
    spTabsEnsure(); _spTab = (t==='imp') ? 'imp' : 'list';
    var pn=document.getElementById('panel-settlePerf'); if(!pn) return;
    Array.prototype.forEach.call(pn.querySelectorAll('#spTabs .ctab'), function(b){ b.classList.toggle('on', b.getAttribute('data-t')===_spTab); });
    Array.prototype.forEach.call(pn.children, function(el){ if(el.classList.contains('card')) el.style.display = (_spTab==='imp') ? 'none' : ''; });
    document.getElementById('spImpBox').style.display = (_spTab==='imp') ? '' : 'none';
    if(_spTab==='imp'){ if(!document.getElementById('spImpFrom').value) spImpRange(30); else spImpLoad(); spBdLoad(); }
  }
  function spImpRange(n){
    var t=new Date(), f=new Date(); f.setDate(f.getDate()-n);
    document.getElementById('spImpFrom').value=_spYmd(f); document.getElementById('spImpTo').value=_spYmd(t);
    spImpLoad();
  }
  function _spImpBase(){ var e=document.getElementById('spImpBase'); return (e && e.value==='reg') ? 'reg' : 'dlv'; }
  function spImpBaseChg(){   /* 기준을 바꾸면 날짜 칸 이름을 맞추고 다시 조회 (2027-01-02) */
    var nm=(_spImpBase()==='reg') ? '가져온 날짜' : '납기일자';
    document.getElementById('spImpFromL').textContent=nm+'(시작)'; document.getElementById('spImpToL').textContent=nm+'(종료)';
    spImpLoad();
  }
  var _spImpBy='dlv';   /* 지금 목록이 어떤 기준으로 조회된 것인지 */
  function spImpLoad(){
    var f=document.getElementById('spImpFrom').value, t=document.getElementById('spImpTo').value, w=document.getElementById('spImpWrap');
    var by=_spImpBase();
    if(!f || !t){ ssToast('⚠️ '+(by==='reg' ? '가져온 날짜' : '납기일자')+'(시작·종료)를 넣어 주세요.'); return; }
    if(f>t){ ssToast('⚠️ 시작 날짜가 종료 날짜보다 뒤입니다.'); return; }
    if(_spImpBusy) return; _spImpBusy=true;
    document.getElementById('spImpSum').textContent='불러오는 중…';
    fetch(KONET_CTX+'/sales/salesImpHist.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'},
            body:'fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t)+'&base='+by })
      .then(function(r){ return r.json(); })
      .then(function(j){ _spImpBusy=false;
        if(!j || j.error){ _spImpRows=[]; document.getElementById('spImpSum').textContent=''; w.innerHTML='<div style="padding:24px; text-align:center; color:#b23b3b">'+ssHistEsc((j && j.error) || '이력을 읽지 못했습니다.')+'</div>'; return; }
        _spImpRows=j.data||[]; _spImpBy=by; spImpRender(); })
      .catch(function(){ _spImpBusy=false; _spImpRows=[]; document.getElementById('spImpSum').textContent=''; w.innerHTML='<div style="padding:24px; text-align:center; color:#b23b3b">이력을 읽지 못했습니다. 잠시 뒤 다시 [조회]를 눌러 주세요.</div>'; });
  }
  function spImpRender(){
    var w=document.getElementById('spImpWrap'), sum=document.getElementById('spImpSum'); if(!w) return;
    var q=(document.getElementById('spImpQ').value||'').trim().toLowerCase(), old=document.getElementById('spImpOld').checked;
    var rows=_spImpRows.filter(function(r){
      if(!old && r.useYn!=='Y') return false;
      return !q || (''+(r.srcFile||'')).toLowerCase().indexOf(q)>=0 || (''+(r.dcNm||'')).toLowerCase().indexOf(q)>=0;
    });
    if(!rows.length){
      sum.textContent='';
      w.innerHTML='<div style="padding:28px; text-align:center; color:#9aa7b3">'+(_spImpRows.length ? '검색에 맞는 이력이 없습니다.' : (_spImpBy==='reg' ? '이 기간에 가져온 정산서가 없습니다. 기간을 넓혀 보세요.' : '납기일자가 이 기간인 정산서가 없습니다. 기간을 넓혀 보세요.'))+'</div>';
      return;
    }
    var nY=0, nN=0, tR=0, tA=0, days={}, byD=(_spImpBy!=='reg');
    var dayOf=function(r){ return byD ? _spD8(r.dlvTo) : (''+(r.upDttm||'')).slice(0,10); };
    rows.forEach(function(r){ if(r.useYn==='Y'){ nY++; tR+=(+r.rowCnt||0); tA+=(+r.saleAmt||0); } else nN++; days[dayOf(r)]=1; });
    sum.innerHTML=(byD ? '납기일자 ' : '가져온 날 ')+'<b>'+Object.keys(days).length+'</b>일 · 정산서 <b>'+nY+'</b>건 · 행 <b>'+tR.toLocaleString()+'</b> · 정산금액 <b style="color:#137a6c">'+_cnum(tA)+'</b>원'
                 +(nN ? ' &nbsp;<span style="color:#7d8b9c">(다시 가져와 바뀐 것 '+nN+'건은 합계에서 뺌)</span>' : '')
                 +(_spImpRows.length>=1000 ? ' &nbsp;<span style="color:#9a4b00">· 1000건까지만 보입니다 — 기간을 줄여 보세요</span>' : '');
    var h='<table class="logi-tb" style="width:100%"><thead><tr>'
         +'<th style="width:230px; text-align:left">파일명</th><th style="width:110px">출고장</th><th style="width:200px">출고일자</th><th style="width:200px">납기일자</th>'
         +'<th style="width:80px; text-align:right">행 수</th><th style="width:100px; text-align:right">출고량</th><th style="width:130px; text-align:right">정산금액</th>'
         +'<th style="width:110px">작업자</th><th style="width:80px">상태</th><th style="width:160px">작업일시</th></tr></thead><tbody>', day='';
    h=h.replace(/<th style="/g, '<th style="position:sticky; top:0; z-index:2; box-shadow:inset 0 -1px 0 #dfe6e3; ');   /* 스크롤해도 머리줄 고정 (2027-01-02) */
    rows.forEach(function(r){
      var d=dayOf(r), on=(r.useYn==='Y'), fr=_spD8(r.dlvFr), to=_spD8(r.dlvTo), ofr=_spD8(r.outFr), oto=_spD8(r.outTo);
      if(d!==day){ day=d; h+='<tr><td colspan="10" style="background:#eef4fb; border-left:4px solid #5b84b8; font-weight:800; color:#37475a; text-align:left; padding:5px 10px">'+(byD ? '납기일자 '+ssHistEsc(d) : ssHistEsc(d)+' 가져옴')+'</td></tr>'; }
      var dfS=(ofr && fr && (ofr!==fr || (oto||ofr)!==(to||fr))) ? '; background:#fff3dc'+(on ? '; color:#8a4a00' : '')+'" title="출고일자와 납기일자가 다릅니다' : '';   /* 출고일자 ≠ 납기일자 → 두 칸을 옅은 주황으로 (2027-01-02) */
      var dfC=dfS ? '; background:#fff3dc'+(on ? '; color:#8a4a00' : '') : '';   /* 파일·출고장 칸도 같은 색 (2027-01-02) */
      h+='<tr style="'+(on?'':'color:#9aa7b3')+'">'
        +'<td style="text-align:left; padding-left:18px; max-width:230px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap'+dfC+'" title="'+ssHistEsc(r.srcFile||'')+'">'+ssHistEsc(r.srcFile||'')+'</td>'
        +'<td style="text-align:center'+dfC+'">'+ssHistEsc(r.dcNm||'')+((+r.dcCnt||0)>1 ? ' 외 '+((+r.dcCnt)-1) : '')+'</td>'
        +'<td style="text-align:center; white-space:nowrap'+dfS+'">'+ssHistEsc(ofr)+(oto && oto!==ofr ? ' ~ '+ssHistEsc(oto) : '')+'</td>'
        +'<td style="text-align:center; white-space:nowrap'+dfS+'">'+ssHistEsc(fr)+(to && to!==fr ? ' ~ '+ssHistEsc(to) : '')+'</td>'
        +'<td style="text-align:right">'+(+r.rowCnt||0).toLocaleString()+'</td>'
        +'<td style="text-align:right">'+_cnum(r.outQty)+'</td>'
        +'<td style="text-align:right; font-weight:'+(on?'700':'400')+'">'+_cnum(r.saleAmt)+'</td>'
        +'<td style="text-align:center">'+ssHistEsc(r.regNm || r.regUser || '')+'</td>'
        +'<td style="text-align:center">'+(on ? '<span style="padding:1px 8px; border-radius:9px; background:#e3f3ee; color:#137a6c; font-weight:700; font-size:12.5px">반영</span>'
                                              : '<span style="padding:1px 8px; border-radius:9px; background:#eef1f4; color:#7d8b9c; font-size:12.5px" title="같은 파일을 다시 가져와서 이 내용은 새 것으로 바뀌었습니다">바뀜</span>')+'</td>'
        +'<td style="text-align:center; white-space:nowrap">'+ssHistEsc(r.workDttm || r.upDttm || '')+'</td>'
        +'</tr>';
    });
    w.innerHTML=h+'</tbody></table>';
  }
  /* ── 발주현황표 대비 정산서 한눈 표 (2027-01-02 사용자 「발주현황표에 대하여 정산실적 가져온 것 한눈에 볼 수 있게」) ──
     줄 = 출고장(물류센터) · 칸 = 그 달의 날짜(납기일자). 초록 = 발주현황표도 있고 정산서도 옴 · 빨강 = 발주현황표는 있는데 정산서 안 옴 ·
     주황 = 정산서만 있음(발주현황표 없음) · 회색 = 납기일이 아직 안 지남(오늘 포함). 자료 /sales/salesImpBoard.do (읽기 전용 — DC 발주 포함 · 토더·대상·동원 제외) */
  var _spBdReq=0;
  function spBdMove(n){
    var el=document.getElementById('spBdYm'), v=el.value||_spYmd(new Date()).slice(0,7), d=new Date(+v.slice(0,4), +v.slice(5,7)-1+n, 1);
    el.value=_spYmd(d).slice(0,7); spBdLoad();
  }
  function spBdLoad(){
    var el=document.getElementById('spBdYm'), w=document.getElementById('spBdWrap'), sm=document.getElementById('spBdSum'); if(!el) return;
    if(!el.value) el.value=_spYmd(new Date()).slice(0,7);
    var ym=el.value, my=++_spBdReq; sm.textContent='불러오는 중…';
    fetch(KONET_CTX+'/sales/salesImpBoard.do', { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'ym='+encodeURIComponent(ym) })
      .then(function(r){ return r.json(); })
      .then(function(j){ if(my!==_spBdReq) return;
        if(!j || j.error){ sm.textContent=''; w.innerHTML='<div style="padding:14px; text-align:center; color:#b23b3b">'+ssHistEsc((j && j.error) || '읽지 못했습니다.')+'</div>'; return; }
        spBdRender(ym, j.data||[]); })
      .catch(function(){ if(my!==_spBdReq) return; sm.textContent=''; w.innerHTML='<div style="padding:14px; text-align:center; color:#b23b3b">읽지 못했습니다. 달을 다시 골라 주세요.</div>'; });
  }
  function spBdRender(ym, rows){
    var w=document.getElementById('spBdWrap'), sm=document.getElementById('spBdSum');
    if(!rows.length){ sm.textContent=''; w.innerHTML='<div style="padding:14px; text-align:center; color:#9aa7b3">이 달에는 발주현황표도 정산서도 없습니다.</div>'; return; }
    var y=+ym.slice(0,4), m=+ym.slice(5,7), last=new Date(y, m, 0).getDate(), today=_spYmd(new Date()).replace(/-/g,''), WD=['일','월','화','수','목','금','토'];
    var dcs={}, ord=[];
    rows.forEach(function(r){ var k=r.dcCd||''; if(!dcs[k]){ dcs[k]={ cd:k, nm:'', cell:{}, amt:0, miss:0 }; ord.push(k); }
      var o=dcs[k]; if(r.dcNm && (!o.nm || (''+r.dcNm).length<o.nm.length)) o.nm=''+r.dcNm;   /* 짧은 이름(정산서 쪽 「평택」)을 쓴다 */
      o.cell[+(''+r.dlvDt).slice(6,8)]=r; o.amt+=(+r.setAmt||0); });
    ord.sort();
    var nOk=0, nMiss=0, nOnly=0, nWait=0, missTxt=[];
    var h='<table style="border-collapse:separate; border-spacing:2px; font-size:12.5px; white-space:nowrap"><thead><tr><th style="text-align:left; padding:0 8px 0 2px; color:#5a6b7a; font-weight:700">출고장</th>';
    for(var d=1; d<=last; d++){ var wd=new Date(y, m-1, d).getDay();
      h+='<th style="width:30px; min-width:30px; padding:0; font-weight:700; line-height:1.15; color:'+(wd===0?'#c0392b':(wd===6?'#2f6fd6':'#5a6b7a'))+'">'+d+'<br><span style="font-weight:400; font-size:11px">'+WD[wd]+'</span></th>'; }
    h+='<th style="text-align:right; padding:0 2px 0 10px; color:#5a6b7a; font-weight:700">정산금액</th></tr></thead><tbody>';
    ord.forEach(function(k){ var o=dcs[k];
      h+='<tr><td style="text-align:left; padding:0 8px 0 2px; font-weight:700; color:#37475a">'+ssHistEsc(o.nm||k||'(출고장 없음)')+'</td>';
      for(var d=1; d<=last; d++){
        var r=o.cell[d], ds=ym+'-'+('0'+d).slice(-2);
        if(!r){ h+='<td style="height:26px; background:#f6f8fa; border-radius:4px"></td>'; continue; }
        var ol=+r.ordLn||0, sl=+r.setLn||0, bg, tx, ofr=_spD8(r.outFr), oto=_spD8(r.outTo);
        var tip='납기일자 '+ds+(ofr ? ' · 출고일자 '+ofr+(oto && oto!==ofr ? ' ~ '+oto : '') : '')+' · '+(o.nm||k)+' — ';   /* 출고일자도 팁에 (2027-01-02) */
        if(ol && sl){ bg='#3fa98f'; tx='✔'; nOk++; tip+='정산서 옴 · '+_cnum(r.setAmt)+'원 ('+sl+'줄) · 발주현황표 '+ol+'줄'+(r.upDttm ? ' · 가져온 때 '+r.upDttm : ''); }
        else if(ol && (''+r.dlvDt)>=today){ bg='#cfd8e2'; tx='·'; nWait++; tip+='납기 전 · 발주현황표 '+ol+'줄 (정산서는 아직 올 때가 아님)'; }
        else if(ol){ bg='#e05a5a'; tx='✖'; nMiss++; o.miss++; missTxt.push((o.nm||k)+' '+m+'/'+d); tip+='정산서 안 옴 · 발주현황표 '+ol+'줄'; }
        else { bg='#f0b64a'; tx='!'; nOnly++; tip+='정산서만 있음 · '+_cnum(r.setAmt)+'원 ('+sl+'줄) · 발주현황표 없음'+(r.upDttm ? ' · 가져온 때 '+r.upDttm : ''); }
        if(+r.dcLn) tip+=' · DC 발주 '+(+r.dcLn)+'줄 포함';
        h+='<td style="height:26px; text-align:center; background:'+bg+'; color:#fff; font-weight:800; border-radius:4px; cursor:default" title="'+ssHistEsc(tip)+'">'+tx+'</td>';
      }
      h+='<td style="text-align:right; padding:0 2px 0 10px; font-weight:700; color:#137a6c">'+_cnum(o.amt)+'</td></tr>';
    });
    w.innerHTML=h+'</tbody></table>';
    sm.innerHTML='정산서 옴 <b style="color:#137a6c">'+nOk+'</b> · 안 옴 <b style="color:'+(nMiss?'#c0392b':'#37475a')+'">'+nMiss+'</b>'
                +(nOnly ? ' · 정산서만 <b style="color:#9a4b00">'+nOnly+'</b>' : '')+(nWait ? ' · 납기 전 '+nWait : '')
                +(nMiss ? ' &nbsp;<span style="color:#c0392b">→ '+ssHistEsc(missTxt.slice(0,6).join(', '))+(missTxt.length>6 ? ' 외 '+(missTxt.length-6)+'곳' : '')+'</span>' : '');
  }
  function spRange(k){
    var r=_ohRgRange(k==='d'?'d':(k==='w'?'w':'m'));
    var f=document.getElementById('spFrom'), t=document.getElementById('spTo');
    if(f) f.value=r[0]; if(t) t.value=r[1];
    spLoad();
  }
  /* 매입단가 맵 — 매입원가 칸의 원천 (2026-08-02 요청 → ★2026-09-16 P2-f «납품일자 시점 단가»로).
       ★종전 한계 : 이력 조회(selectInpriceList)가 PROD_SEQ 1건씩이라 그리드에서 못 써 <최신 단가>(TBL_PROD_MST.IN_PRICE)를 썼고,
         기간 중 단가가 바뀌면 그만큼 어긋났다. ⇒ 새 조회 /prod/inpriceHstAll.do(회사 전체 이력, 품목·적용일·단가 1,250쌍)를
         한 번 받아 두고 줄마다 **납품일자(dlvDt) 이하의 최신 적용일** 단가를 고른다 — 마감(selectClosing)과 같은 규칙.
         이력이 그 날짜 앞에 하나도 없으면 종전대로 마스터 IN_PRICE(= 최신 입력값)로 물러선다. 옛 서버(조회 없음)면 전부 마스터 = 종전 동작.
       ★정산서의 품목코드는 거래처 코드일 수 있어 매칭코드·연결코드 → 주코드 표(alias)를 함께 든다.
         종전엔 세 조회가 병렬로 와서 매칭코드 줄이 먼저 오면 m[e] 가 null 로 굳는 결함이 있었다 — 이제 읽을 때(_spPrice) 푼다. */
  var _spInPrice=null, _spInHst=null, _spAlias=null;
  function _spLoadInPrice(cb){
    if(_spInPrice){ cb(); return; }
    var m={}, hst={}, alias={}, left=4;
    var done=function(){ if(--left===0){ _spInPrice=m; _spInHst=hst; _spAlias=alias; cb(); } };
    var post=function(u){ return fetch(KONET_CTX+u, { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:'' })
        .then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||[]; }); };
    post('/prod/prodList.do').then(function(a){
      a.forEach(function(o){ var c=String(o.prodCd||'').trim(); if(!c) return;
        m[c]=(o.inPrice==null?null:+o.inPrice); }); done();
    }).catch(done);
    post('/prod/extItemList.do').then(function(a){
      a.forEach(function(o){ var e=String(o.extItemCd||'').trim(), p=String(o.prodCd||'').trim();
        if(e && p && !(e in alias)) alias[e]=p; }); done();
    }).catch(done);
    post('/prod/xrefList.do').then(function(a){
      a.forEach(function(o){ var e=String(o.extItemCd||'').trim(), p=String(o.prodCd||'').trim();
        if(e && p && !(e in alias)) alias[e]=p; }); done();
    }).catch(done);
    /* 시점 단가 — 서버가 (품목, 적용일) 차례로 준다. 적용일은 8자리(하이픈 없음) */
    post('/prod/inpriceHstAll.do').then(function(a){
      a.forEach(function(o){ var c=String(o.prodCd||'').trim(), d=String(o.applyDt||'').replace(/-/g,'');
        if(!c || d.length!==8 || o.inPrice==null) return;
        (hst[c]=hst[c]||[]).push({d:d, p:+o.inPrice}); });
      Object.keys(hst).forEach(function(c){ hst[c].sort(function(x,y){ return x.d<y.d?-1:(x.d>y.d?1:0); }); });
      done();
    }).catch(done);
  }
  /* 줄의 매입단가 — {v:단가, src:'이력'|'마스터'} 또는 null. 코드는 주코드로 풀고(alias), 이력은 납품일자 이하 최신. */
  function _spPriceOf(r){
    if(!_spInPrice) return null;
    var c=String(r.itemCd||'').trim(), main=(_spAlias&&_spAlias[c])||c;
    var dt=String(r.dlvDt||'').replace(/-/g,'');
    var L=_spInHst&&_spInHst[main];
    if(L && L.length && dt.length===8){
      var hit=null;
      for(var i=0;i<L.length;i++){ if(L[i].d<=dt) hit=L[i]; else break; }
      if(hit && !isNaN(hit.p)) return {v:+hit.p, src:'이력', d:hit.d};
    }
    var v=_spInPrice[main]; if(v==null) v=_spInPrice[c];
    return (v==null || isNaN(v)) ? null : {v:+v, src:'마스터'};
  }
  function _spPrice(r){ var o=_spPriceOf(r); return o?o.v:null; }

  /* ═══ 매입가 없는 품목 목록 (2026-09-16 P2-f) — 마감현황(월계표)·매출마감의 «원가 0 인 채 계산된 매출» ═══
       마감 조회(selectClosing)는 줄마다 inSrc 배지를 준다. '매입가없음' = 이력·마스터 어디에도 매입단가가 없어 매입액 0 으로 잡힌 줄
       (2026-07 실측 306품목 미등록, 45개가 당월 판매). 종전엔 줄의 배지뿐이라 «얼마나 부풀었나»를 볼 수 없었다.
       ⇒ 요약줄에 빨간 경고(품목 수 · 그 매출 합) + 누르면 목록 창(매출 큰 순) · 줄 클릭 = 상품코드등록에서 그 품목 · [📋 코드 복사].
       ★서버 무변경 — 이미 온 줄을 화면에서 모은다. 함수는 여기(logi-oh.js) — demo2 는 _jspService 65,535 한계라 기존 줄만 고쳐 걸었다.
       ★kind 별로 줄을 들고 있는다(sales = 매출마감 · stat = 마감현황) — 두 화면이 각자 다른 기간을 보고 있을 수 있다. */
  var _ncRows={}, _ncKind='';
  function closeNoCostAgg(rows){
    var m={}, L=[], tot=0;
    (rows||[]).forEach(function(r){
      if(String(r.inSrc||'')!=='매입가없음') return;
      var k=String(r.itemCd||'').trim()||'(코드 없음)';
      var o=m[k]; if(!o){ o=m[k]={itemCd:k, itemNm:'', qty:0, amt:0, n:0}; L.push(o); }
      if(!o.itemNm && r.itemNm) o.itemNm=r.itemNm;
      o.qty+=(+r.outQty||0); o.amt+=(+r.salesAmt||0); o.n++; tot+=(+r.salesAmt||0);
    });
    L.sort(function(a,b){ return Math.abs(b.amt)-Math.abs(a.amt); });
    return {list:L, amt:tot};
  }
  function closeNoCostNote(rows, kind){
    kind=kind||'x'; _ncRows[kind]=rows||[];
    var a=closeNoCostAgg(rows); if(!a.list.length) return '';
    var tip='매입단가가 상품마스터에도 이력에도 없는 품목입니다.\n매입액이 0 으로 잡혀 이 매출만큼 매출총이익·마진율이 부풀어 있습니다.\n누르면 목록이 뜹니다 — 상품코드등록의 매입가 이력에 넣거나 매입등록을 하면 다음 조회부터 반영됩니다.\n\n매출 큰 순:\n';
    a.list.slice(0,5).forEach(function(o){ tip+='· '+(o.itemNm||o.itemCd)+' ['+o.itemCd+'] — '+_cnum(o.amt)+'원\n'; });
    if(a.list.length>5) tip+='… 외 '+(a.list.length-5)+'품목';
    return ' · <span style="color:#c0392b;font-weight:800;cursor:pointer;text-decoration:underline" onclick="closeNoCostOpen(\''+kind+'\')"'
      +' title="'+_cesc(tip)+'">⚠ 매입가 없음 '+a.list.length.toLocaleString()+'품목 · 원가 0 인 채 매출 '+_cnum(a.amt)+'원</span>';
  }
  function _ncPop(){
    var p=document.getElementById('closeNoCostPop'); if(p) return p;
    p=document.createElement('div'); p.className='ss-modal'; p.id='closeNoCostPop';
    p.innerHTML='<div class="box" style="width:min(980px,96vw);margin-top:3vh;max-height:92vh">'
      +'<div style="padding:11px 16px;border-bottom:1px solid var(--logi-border);display:flex;align-items:baseline;gap:12px;flex-wrap:wrap">'
      +'<b style="font-size:15px;white-space:nowrap">⚠ 매입가 없는 품목</b><span id="ncSum" style="color:#37475a"></span>'
      +'<span style="margin-left:auto;display:flex;gap:6px">'
      +'<button class="btn-line" onclick="closeNoCostCopy()" style="height:36px" title="품목코드를 한 줄에 하나씩 복사합니다 — 상품코드등록 검색칸이나 엑셀에 붙여 넣기 좋게">📋 코드 복사</button>'
      +'<button class="btn-line" onclick="closeNoCostClose()" style="padding:0 18px;height:36px;font-size:14.5px;font-weight:800;white-space:nowrap;border-width:2px;border-color:#b06a00;color:#b06a00">닫기 ✕</button></span></div>'
      +'<div style="padding:8px 16px 0;font-size:12.5px;color:#6b7c86">매입액이 <b>0</b> 으로 잡힌 품목입니다 — 이 매출만큼 매출총이익·마진율이 실제보다 큽니다. '
      +'줄을 누르면 <b>상품코드등록</b>에서 그 품목을 엽니다(매입가 이력에 넣거나 매입등록을 하면 다음 조회부터 반영).</div>'
      +'<div id="ncBody" style="padding:10px 16px 14px;overflow:auto;font-size:13.5px"></div></div>';
    document.body.appendChild(p); return p;
  }
  function closeNoCostOpen(kind){
    _ncKind=kind||'x';
    var a=closeNoCostAgg(_ncRows[_ncKind]||[]), p=_ncPop();
    document.getElementById('ncSum').innerHTML='<b>'+a.list.length.toLocaleString()+'</b>품목 · 원가 0 인 채 계산된 매출 <b style="color:#c0392b">'+_cnum(a.amt)+'</b>원';
    var h='<table class="logi-tb"><thead><tr><th style="width:40px">#</th><th style="width:130px">품목코드</th><th>품목명</th>'
      +'<th style="text-align:right;width:90px">출고수량</th><th style="text-align:right;width:120px">매출액</th><th style="text-align:right;width:60px">줄수</th></tr></thead><tbody>';
    if(!a.list.length) h+='<tr><td colspan="6" style="text-align:center;color:#8a99a3;padding:14px">매입가 없는 품목이 없습니다.</td></tr>';
    a.list.forEach(function(o,i){
      var cd=String(o.itemCd||'').replace(/[^0-9A-Za-z_\-]/g,'');
      h+='<tr style="cursor:pointer" title="상품코드등록에서 이 품목 열기" onclick="closeNoCostGo(\''+cd+'\')">'
        +'<td style="text-align:center">'+(i+1)+'</td><td>'+_cesc(o.itemCd)+'</td><td>'+_cesc(o.itemNm)+'</td>'
        +'<td style="text-align:right">'+_ohQ(o.qty)+'</td><td style="text-align:right;font-weight:700">'+_cnum(o.amt)+'</td><td style="text-align:right">'+o.n+'</td></tr>';
    });
    document.getElementById('ncBody').innerHTML=h+'</tbody></table>';
    p.classList.add('on');
  }
  function closeNoCostClose(){ var p=document.getElementById('closeNoCostPop'); if(p) p.classList.remove('on'); }
  function closeNoCostCopy(){
    var a=closeNoCostAgg(_ncRows[_ncKind]||[]), txt=a.list.map(function(o){ return o.itemCd; }).join('\n');
    var ok=function(){ if(window._toast) _toast(a.list.length+'개 품목코드를 복사했습니다.','ok'); };
    var fb=function(){ var ta=document.createElement('textarea'); ta.value=txt; document.body.appendChild(ta); ta.select(); try{ document.execCommand('copy'); }catch(e){} document.body.removeChild(ta); ok(); };
    if(navigator.clipboard && navigator.clipboard.writeText) navigator.clipboard.writeText(txt).then(ok, fb); else fb();
  }
  /* 줄 클릭 → 상품코드등록(iframe, 셸 메뉴 click 그대로)을 열고 검색칸(#q)에 코드를 넣어 거른다.
     화면이 아직 안 떴으면 12초까지 기다린다. 목록이 나중에 와도 pcLoad 가 끝에서 pcFilter() 를 부르므로 검색어가 먹는다. */
  function closeNoCostGo(code){
    closeNoCostClose();
    var mi=document.querySelector('.mi[data-key="prodcd"]'); if(!mi) return; mi.click();
    var t0=Date.now();
    (function poll(){
      var f=document.getElementById('if-prodcd'), w=f&&f.contentWindow, d=null;
      try{ d=f&&f.contentDocument; }catch(e){}
      var q=d&&d.getElementById('q');
      if(q && w && typeof w.pcFilter==='function' && !d.getElementById('userId')){
        q.value=code; try{ w.pcFilter(); }catch(e){} try{ q.focus(); }catch(e){} return;
      }
      if(Date.now()-t0<12000) setTimeout(poll,250);
    })();
  }
  /* 검색어가 사업장·거래처·묶음 이름으로 걸린 줄 — 품목명 뒤에 그 이름을 붙인다 (2026-12-31 사용자 「정산실적도 품목명 뒤에 사업장 이름 붙여줘」).
     · 정산서 줄(_why) = 발주현황표에서 그 사업장으로 나간 줄과 대사키가 같은 것 → 그 사업장 이름
     · 직접판매 줄(tdYn) = 그 줄의 거래처. 품목코드·품목명에 검색어가 든 줄에는 붙이지 않는다. 표시만 — 수량·금액 그대로. */
  function _spWhy(r){
    var q=((_spHint && _spHint.ic) || '').toLowerCase(); if(!q) return [];
    if(r._why && r._why.length) return r._why;
    var has=function(v){ return (''+(v||'')).toLowerCase().indexOf(q)>=0; };
    if(r.tdYn==='Y' && r.custNm && !has(r.itemCd) && !has(r.itemNm)) return [r.custNm];
    return [];
  }
  function _spWhyTag(r){
    var a=_spWhy(r); if(!a.length) return '';
    return ' <span style="color:#b26a00;font-size:11.5px;font-weight:500">🏢 '+_cesc(a.slice(0,2).join(', ')+(a.length>2 ? ' 외 '+(a.length-2)+'곳' : ''))+'</span>';
  }
  var _spHint=null;   // 지금 조회의 검색어·기간 — 결과가 없으면 「언제 자료가 있는지」 안내에 쓴다 (2026-12-31)
  var _spBizN=0, _spCustN=0;   // 검색어가 사업장(출고 대사키) · 직접판매 거래처로 걸린 줄 수 (2026-12-25)
  function spLoad(){
    var f=(document.getElementById('spFrom')||{}).value||'';
    var t=(document.getElementById('spTo')||{}).value||'';
    var ic=(document.getElementById('spItem')||{}).value||'';
    var sum=document.getElementById('spSum'); if(sum) sum.textContent='조회 중…';
    _spHint={ ic:ic.trim(), f:f, t:t };
    if(typeof qBusy==='function') qBusy('spWrap','spPager','정산실적을 불러오는 중입니다…');   // 진행바 (2026-12-31)
    var pS=fetch(KONET_CTX+'/sales/selectSalesMst.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t)+'&itemCd='+encodeURIComponent(ic) })
      .then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||[]; });
    /* ★발주 등록(토더·대상·동원홈푸드 = TD) + 판매등록 전표도 정산실적에 (2026-10-31 사용자 「정산 오는 것 + 토더 + 대상 + 동원도」 → 같은 날 「정산실적에 직접판매는 안 나오나요」로 전표까지).
         매출내역과 같은 조회(salesTrxHist — 2026-10-31 부터 TD 줄을 「직접판매(출고장)」 로 준다)의 trxYn 줄 전부를 정산서 행 모양으로 바꿔 붙인다.
         출고장 칸 = 토더/대상/동원홈푸드/판매전표 · 원본 파일 칸 = 「발주 등록(…)」/「판매등록 전표」 · 매입원가는 정산서 줄과 같은 식(입고량 × 매입가). */
    var pT=fetch(KONET_CTX+'/mangr/salesTrxHist.do', { method:'POST', credentials:'same-origin',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t)+'&findData='+encodeURIComponent(ic) })
      .then(function(r){ return r.json(); }).then(function(j){ return ((j&&j.data)||[]).filter(function(r){ return r.trxYn==='Y'; })
        .map(spTrxMap); })
      .catch(function(){ return []; });   /* 못 읽어도 정산서만으로 그린다 */
    function spTrxMap(r){ var nm=(''+(r.dcNm||'')).replace(/^직접판매\(/,'').replace(/\)$/,''); if(nm==='전표' || !nm) nm='판매전표';
          return { dlvDt:r.dlvDt, outDt:r.outDt, dcNm:nm, dcCd:'', ordNo:r.ordNo, ordItemNo:r.ordItemNo, itemCd:r.itemCd, itemNm:r.itemNm, spec:r.spec||'', unit:'',
                   ordQty:r.outQty, settleQty:r.settleQty, settleAmt:r.saleAmt, outQty:r.outQty, salePrice:r.salePrice, saleAmt:r.saleAmt,
                   dlvType:(/반품/.test(''+(r.trxGb||''))?'반품':'납품'), srcFile:(nm==='판매전표'?'판매등록 전표':'발주 등록('+nm+')'), uploadDttm:'', custNm:r.custNm||'', custCd:r.custCd||'', tdYn:'Y' }; }
    /* ★사업장(코드·이름)으로도 찾는다 (2026-12-25 사용자 「여기에서 사업장 검색되게」) — 서버 무변경, 검색어가 있을 때만 세 가지를 더 읽어 화면에서 거른다.
         · 정산서에는 사업장 칸이 없다 → 발주현황표(출고)에서 그 사업장으로 나간 (납품일자+출고장+품목) 을 찾아, 같은 열쇠의 정산서 줄을 보인다(매출내역 대사키 _ohKey 와 같은 규칙).
           ⚠그 줄의 수량·금액은 «그 발주 전체» 다 — 같은 날 같은 품목이 다른 사업장에도 나갔으면 함께 들어 있다(요약줄에 알린다).
         · 직접판매(판매전표·발주 등록)는 거래처코드·거래처명으로 바로 찾는다(그 줄은 거래처 몫 그대로). */
    var icQ=ic.trim().toLowerCase(), pX=Promise.resolve(null);
    _spBizN=0; _spCustN=0;
    if(icQ){
      var pj=function(url, body){ return fetch(KONET_CTX+url, { method:'POST', credentials:'same-origin', headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:body })
        .then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||[]; }).catch(function(){ return []; }); };
      pX=Promise.all([
        pj('/shipout/selectShipoutMst.do', 'dcYn=Y&shpoutDtFrom='+encodeURIComponent(_ohShift(f,-31))+'&shpoutDtTo='+encodeURIComponent(_ohShift(t,31))+'&dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t)),
        pj('/sales/selectSalesMst.do', 'dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t)),
        pj('/mangr/salesTrxHist.do', 'fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t)) ]);
    }
    Promise.all([pS,pT,pX]).then(function(a){ _spRows=(a[0]||[]).concat(a[1]||[]);
        if(a[2]){
          var has=function(v){ return (''+(v||'')).toLowerCase().indexOf(icQ)>=0; };
          var keys={}, kn=0; (a[2][0]||[]).forEach(function(r){ if(!has(r.bizCd) && !has(r.bizNm)) return; var k=_ohKey(r); if(!k) return; if(!keys[k]){ keys[k]={}; kn++; }
            var bn=(''+(r.bizNm||r.bizCd||'')).trim(); if(bn) keys[k][bn]=1; });   /* 걸린 사업장 이름도 모은다 — 품목명 뒤에 붙인다 (2026-12-31) */
          if(kn){ var seen={}; (a[0]||[]).forEach(function(r){ if(r.salesSeq!=null) seen[r.salesSeq]=1; });
            (a[2][1]||[]).forEach(function(r){ if(seen[r.salesSeq] || !keys[_ohKey(r)]) return; r._bizHit=1; r._why=Object.keys(keys[_ohKey(r)]); _spRows.push(r); _spBizN++; }); }
          var tk=function(r){ return [r.dlvDt,r.custNm,r.ordNo,r.ordItemNo,r.itemCd].join('|'); }, th={};
          (a[1]||[]).forEach(function(r){ th[tk(r)]=1; });
          (a[2][2]||[]).forEach(function(r){ if(r.trxYn!=='Y' || (!has(r.custCd) && !has(r.custNm) && !has(r.dcNm)) || th[tk(r)]) return; _spRows.push(spTrxMap(r)); _spCustN++; });
        }
        /* 매입단가는 늦게 와도 화면을 막지 않는다 — 먼저 그리고, 도착하면 표만 다시 그린다 */
        spRender(); _spLoadInPrice(function(){ spRender(); }); })
      .catch(function(e){ if(sum) sum.textContent='통신오류: '+e.message; if(typeof qFail==='function') qFail('spWrap','조회 오류 — '+e.message); });
  }
  /* 납품유형 — **입고량 부호로만** 판정한다 (2026-08-02 사용자 확정: "마이너스만 반품").
       ★정산서 원본의 DLV_TYPE 은 판정에 쓰지 않는다 — 비어 오거나 실제 부호와 어긋나는 자료가 있어,
         그대로 믿으면 반품 건수·필터가 수량과 안 맞는다. 원본 값은 칸의 hover 로만 남긴다. */
  function _spType(r){ return ((+r.outQty||0) < 0) ? '반품' : '납품'; }
  function _spTypeTip(r){
    var v=(''+(r.dlvType||'')).trim(), t=_spType(r);
    if(!v)     return '정산서 원본에 납품유형이 비어 있어 입고량 부호로 판정했습니다';
    if(v!==t)  return '정산서 원본 표기: ' + v + ' (입고량 부호로는 ' + t + ')';
    return '정산서 원본 표기와 같습니다';
  }
  /* ══ 정산실적 전용 출고장 다중선택 (2026-08-02 요청) ══════════════════════
       대시보드·매출내역과 같은 방식(1단 묶음 / 2단 개별, 아무것도 안 고르면 전체).
       ★상태(_spDcSel)와 DOM id 를 매출내역(_ohDcSel/ohDc*)과 따로 둔다 —
         같이 쓰면 한 화면에서 고른 출고장이 다른 화면 조회까지 바꿔 버린다.
       ★목록은 '조회된 자료에 실제로 있는 출고장'으로 만든다(없는 곳을 고르면 0건이라 혼란).
       ★거르기는 서버 재조회 없이 화면에서만 한다 — 원본 _spRows 는 그대로 두고 그릴 때 거른다. */
  /* ══ 매출마감 · 마감현황 출고장 다중선택 (2026-11-18 사용자 그림 「1번 자리에 대시보드처럼 콤보로 전체 · 다중체크 · 단일체크로 조회」) ══
       자리 = 매출마감 탭 줄의 🔎 검색칸 바로 뒤(#slcDcWrap). 모양(.ohdc-wrap/.ohdc-pop)은 매출내역·정산실적 것을 그대로 쓰고 상태·id 만 따로 둔다
       (같이 쓰면 한 화면에서 고른 출고장이 다른 화면까지 거른다).
       · 목록 = 조회된 매출마감 자료(_salesRows)에 실제로 있는 출고장 — 1단 = 표의 대표 출고장(_zoneGroup : 오산센터·직접판매(전표)·대상 …),
         2단 = 그 안의 개별 출고장(dcCd|dcNm — 표의 둘째 단과 같은 열쇠). 2곳 이상인 묶음만 2단을 편다.
       · 아무것도 안 고르면 전체 · 하나만 체크 = 그 한 곳 · 여럿 체크 = 고른 곳들의 합(묶음을 체크하면 그 안 전부).
       · 거르기는 서버 재조회 없이 화면에서 — _salesView(JSP)가 slcDcView 를 먼저 거치므로 세 탭(출고장별·사업장별·품목코드)의 총합계·요약·묶음이 다 같이 바뀐다.
         ⚠위 경고(출고미상·매입가 없음)는 그 달 전체 기준 그대로다.
       · 열쇠 앞머리 'G|'(묶음) · 'D|'(개별) — 묶음 이름과 개별 출고장 이름이 같을 수 있다(「평택」). 달을 바꿔 사라진 선택은 스스로 지운다. */
  /* ★두 화면이 같은 콤보를 쓴다 (같은 날 이어서 「마감현황에도 출고장 콤보 넣어줘」) — 한 벌을 베끼지 않고 공장 함수 _dcCmbMake(앞머리, 자료, 다시 그리기)로 두 벌을 만든다 :
       매출마감 = slcDc*(#slcDcWrap · _salesRows) / 마감현황 = stcDc*(#stcDcWrap · _statRows). 선택(sel)은 화면마다 따로다(한쪽에서 골라도 다른 쪽은 그대로).
       만들어지는 전역 함수 = <앞머리>DcView · DcNote · DcOpen · DcToggle · DcAll · DcSync · DcLab — JSP 의 _salesView/_statView·요약 줄·렌더 첫머리가 부른다. */
  function slcEsc(v){ return (''+(v==null?'':v)).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }
  function slcDcGrp(r){ return (typeof _zoneGroup==='function') ? _zoneGroup(r) : ((''+((r&&r.dcNm)||'')).trim()||'(출고장 미지정)'); }
  function slcDcKid(r){ return (''+((r&&r.dcCd)||'')).trim()+'|'+(''+((r&&r.dcNm)||'')).trim(); }
  function slcDcKidLab(k){ var p=String(k).split('|'), cd=p[0], nm=p.slice(1).join('|'); return (nm||'(미지정)')+(cd?(' ('+cd+')'):''); }
  function _dcCmbMake(pre, getRows, redraw){
    var sel={};
    var el=function(x){ return document.getElementById(pre+x); };
    var isOn=function(){ return Object.keys(sel).length>0; };
    var lab=function(){
      var ks=Object.keys(sel); if(!ks.length) return '전체';
      if(ks.length>1) return ks.length+'곳 선택';
      return ks[0].charAt(0)==='G' ? ks[0].slice(2) : slcDcKidLab(ks[0].slice(2));
    };
    window[pre+'DcLab']=lab;
    window[pre+'DcView']=function(rows){
      if(!isOn()) return rows;
      return (rows||[]).filter(function(r){ return !!(sel['G|'+slcDcGrp(r)] || sel['D|'+slcDcKid(r)]); });
    };
    window[pre+'DcNote']=function(){ return isOn() ? ' · <span style="color:#8a5a00;font-weight:700" title="탭 줄의 🏬 출고장 콤보로 거르는 중입니다 — 「전체」를 체크하면 풀립니다">🏬 출고장 '+slcEsc(lab())+'만</span>' : ''; };
    window[pre+'DcOpen']=function(ev){ if(ev) ev.stopPropagation(); var p=el('DcPop'); if(p) p.classList.toggle('open'); };
    window[pre+'DcToggle']=function(k){ if(sel[k]) delete sel[k]; else sel[k]=1; redraw(); };
    window[pre+'DcAll']=function(){ sel={}; redraw(); };
    document.addEventListener('click', function(e){
      var w=el('DcWrap'), p=el('DcPop');
      if(p && p.classList.contains('open') && w && !w.contains(e.target)) p.classList.remove('open');
    });
    /* 렌더 첫머리에서 부른다 — 목록·라벨을 지금 자료에 맞추고, 사라진 선택을 지운다(거르기보다 먼저) */
    window[pre+'DcSync']=function(){
      var pop=el('DcPop'), lbl=el('DcLbl'), btn=el('DcBtn');
      var rows=getRows() || [];
      var grp={}, ord=[];
      rows.forEach(function(r){ var g=slcDcGrp(r), k=slcDcKid(r); if(!grp[g]){ grp[g]={}; ord.push(g); } grp[g][k]=1; });
      ord.sort(function(a,b){ return a.localeCompare(b,'ko'); });
      if(rows.length){ var live={}; ord.forEach(function(g){ live['G|'+g]=1; Object.keys(grp[g]).forEach(function(k){ live['D|'+k]=1; }); });
        Object.keys(sel).forEach(function(k){ if(!live[k]) delete sel[k]; }); }
      var n=Object.keys(sel).length;
      if(lbl) lbl.textContent=lab();
      if(btn){ btn.style.borderColor=n?'#b06a00':''; btn.style.background=n?'#fff7e6':''; }   /* 거르는 중이면 단추가 눈에 띄게 */
      if(!pop) return;
      var cb=function(k, on){ return '<input type="checkbox"'+(on?' checked':'')+' data-k="'+slcEsc(k)+'" onchange="'+pre+'DcToggle(this.getAttribute(&#39;data-k&#39;))">'; };
      var h='<label class="all'+(n===0?' on':'')+'"><input type="checkbox"'+(n===0?' checked':'')+' onchange="'+pre+'DcAll()"><span>전체 ('+ord.length+'개 출고장)</span></label>';
      ord.forEach(function(g){
        var kids=Object.keys(grp[g]).sort(function(a,b){ return slcDcKidLab(a).localeCompare(slcDcKidLab(b),'ko'); });
        var on=!!sel['G|'+g];
        h+='<label class="'+(on?'on':'')+'">'+cb('G|'+g, on)+'<span>🗂️ '+slcEsc(g)+(kids.length>1?' <span style="color:#9aa7b3">('+kids.length+'곳)</span>':'')+'</span></label>';
        if(kids.length<2) return;
        kids.forEach(function(k){ var kon=!!sel['D|'+k];
          h+='<label class="kid'+(kon?' on':'')+'">'+cb('D|'+k, kon)+'<span>'+slcEsc(slcDcKidLab(k))+'</span></label>'; });
      });
      if(!ord.length) h+='<div style="padding:8px 10px;color:#9aa7b3;font-size:12px">[조회]를 먼저 하세요.</div>';
      pop.innerHTML=h;
    };
  }
  /* 매출마감 — 묶음 차례가 바뀌므로 접기 상태(순번 열쇠)는 검색 때처럼 비운다 */
  _dcCmbMake('slc', function(){ return (typeof _salesRows!=='undefined' && _salesRows) || []; }, function(){
    try{ _salesCollapsed={}; _salesAllCollapsed=false; if(typeof _salesUpdAllBtn==='function') _salesUpdAllBtn(); }catch(e){}
    if(typeof salesRenderTab==='function') salesRenderTab();
  });
  /* 마감현황(월계표) — 위 KPI 카드(매출·매입·총이익·비용·순마진)는 그 달 전체 그대로, 아래 세 탭의 표만 거른다(검색칸과 같은 규칙) */
  _dcCmbMake('stc', function(){ return (typeof _statRows!=='undefined' && _statRows) || []; }, function(){
    try{ _statCollapsed={}; _statAllCollapsed=false; if(typeof statUpdAllBtn==='function') statUpdAllBtn(); }catch(e){}
    if(typeof statRenderTab==='function') statRenderTab();
  });
  var _spDcSel={};
  function spDcOpen(ev){ if(ev) ev.stopPropagation(); var p=document.getElementById('spDcPop'); if(p) p.classList.toggle('open'); }
  function spDcToggle(k){ if(_spDcSel[k]) delete _spDcSel[k]; else _spDcSel[k]=1; spRender(); }
  function spDcAll(){ _spDcSel={}; spRender(); }
  function _spDcHit(dc){
    if(!Object.keys(_spDcSel).length) return true;
    return !!(_spDcSel[dc] || _spDcSel[_ohDcGrp(dc)]);
  }
  document.addEventListener('click', function(e){
    var w=document.getElementById('spDcWrap'), p=document.getElementById('spDcPop');
    if(p && p.classList.contains('open') && w && !w.contains(e.target)) p.classList.remove('open');
  });
  function spDcSync(){
    var pop=document.getElementById('spDcPop'), lbl=document.getElementById('spDcLbl');
    if(!pop) return;
    var grp={}, ord=[];
    (_spRows||[]).forEach(function(r){
      var dc=_ohDcOf(r); if(!dc) return;
      var g=_ohDcGrp(dc);
      if(!grp[g]){ grp[g]={}; ord.push(g); }
      grp[g][dc]=1;
    });
    ord.sort(function(a,b){ return a.localeCompare(b,'ko'); });
    var live={}; ord.forEach(function(g){ live[g]=1; Object.keys(grp[g]).forEach(function(k){ live[k]=1; }); });
    Object.keys(_spDcSel).forEach(function(k){ if(!live[k]) delete _spDcSel[k]; });   // 기간을 바꿔 사라진 선택 정리
    var n=Object.keys(_spDcSel).length;
    if(lbl) lbl.textContent = n===0 ? '전체' : (n===1 ? Object.keys(_spDcSel)[0] : n+'곳 선택');
    var h='<label class="all'+(n===0?' on':'')+'"><input type="checkbox"'+(n===0?' checked':'')
        + ' onchange="spDcAll()"><span>전체 ('+ord.length+'개 물류센터)</span></label>';
    ord.forEach(function(g){
      var kids=Object.keys(grp[g]).sort(function(a,b){ return a.localeCompare(b,'ko'); });
      var on=!!_spDcSel[g];
      h+='<label class="'+(on?'on':'')+'"><input type="checkbox"'+(on?' checked':'')
       + ' data-k="'+_cesc(g)+'" onchange="spDcToggle(this.getAttribute(&#39;data-k&#39;))">'
       + '<span>🗂️ '+_cesc(g)+(kids.length>1?' <span style="color:#9aa7b3">('+kids.length+'곳)</span>':'')+'</span></label>';
      if(kids.length<2) return;
      kids.forEach(function(k){
        var kon=!!_spDcSel[k];
        h+='<label class="kid'+(kon?' on':'')+'"><input type="checkbox"'+(kon?' checked':'')
         + ' data-k="'+_cesc(k)+'" onchange="spDcToggle(this.getAttribute(&#39;data-k&#39;))"><span>'+_cesc(k)+'</span></label>';
      });
    });
    pop.innerHTML=h;
  }
  function spRender(){
    var wrap=document.getElementById('spWrap'), sum=document.getElementById('spSum');
    if(!wrap) return;
    spDcSync();                                   // 고를 수 있는 출고장 목록·라벨 갱신
    var ty=(document.getElementById('spType')||{}).value||'';
    var rows=_spRows.filter(function(r){
      if(ty && _spType(r)!==ty) return false;
      return _spDcHit(_ohDcOf(r));                // 출고장 선택 (없으면 전체)
    });
    /* ★금액 두 가지를 섞지 말 것 (2026-08-02 확정)
         입고금액 = saleAmt  ← 정산서 엑셀의 '매입금액' 칸 (입고량 × 단가). 거래처가 우리에게 줄 돈.
         정산금액 = settleAmt ← 정산서 엑셀의 '정산금액' 칸 (정산수량 × 단가).
       처음에 정산금액 자리에 saleAmt 를 넣어 두 값이 뒤바뀌어 있었다. */
    /* ★정산서는 '정산 전'과 '정산 후' 두 시점에 올 수 있다 (2026-08-02 확정).
         · 정산 후(확정본) : SETTLE_QTY/SETTLE_AMT 에 값이 있다  → 그 값을 쓴다
         · 정산 전         : 두 칸이 0 이고 OUT_QTY/SALE_AMT 만 있다 → 그것으로 대체해 보여 준다
       ★컬럼(정산수량·정산금액)은 **항상 고정**이다 — 파일에 따라 칸이 생겼다 사라지면 못 쓴다.
         대체로 채운 값은 회색으로 표시하고 hover 로 근거를 남긴다(확정값과 눈으로 구분되게). */
    var _setQ=function(r){ var v=+r.settleQty||0;
      return Math.abs(v)>1e-9 ? {v:v, est:false} : {v:(+r.outQty||0), est:true}; };
    var _setA=function(r){ var v=+r.settleAmt||0;
      return Math.abs(v)>1e-9 ? {v:v, est:false} : {v:(+r.saleAmt||0), est:true}; };
    var tOrd=0,tIn=0,tInAmt=0,tSet=0,tAmt=0,tCost=0, nRet=0, noCost=0, nEst=0;
    rows.forEach(function(r){
      tOrd+=(+r.ordQty||0); tIn+=(+r.outQty||0); tInAmt+=(+r.saleAmt||0);
      var eq=_setQ(r), ea=_setA(r);
      tSet+=eq.v; tAmt+=ea.v; if(ea.est) nEst++;
      /* ★매입원가 기준수량 = **입고량**(2026-08-02 확정) — 매입금액(=입고량×단가)과 같은 기준이라야
           둘을 나란히 놓고 마진을 볼 수 있다. 정산수량 기준이면 미정산 구간에서 원가가 0 이 되어 비교가 안 된다. */
      var pc=_spPrice(r);
      if(pc==null){ if(_spInPrice) noCost++; } else tCost+=(+r.outQty||0)*pc;
      if(_spType(r)==='반품') nRet++;
    });
    if(sum) sum.innerHTML='총 <b>'+rows.length.toLocaleString()+'</b>행'
      +(nRet?(' · <span style="color:#c0392b;font-weight:800">반품 '+nRet.toLocaleString()+'행</span>'):'')
      +' · 발주량 <b>'+_ohQ(tOrd)+'</b> · 입고량 <b>'+_ohQ(tIn)+'</b> · 정산수량 <b>'+_ohQ(tSet)+'</b>'
      +' · <span style="color:#137a6c">정산금액 <b>'+_cnum(tAmt)+'</b></span>'
      +(nEst?(' <span style="color:#9aa7b3;font-size:11.5px" title="정산서에 정산금액이 아직 없어 입고금액(매입금액)으로 대신 잡은 행입니다.">(정산 전 '+nEst.toLocaleString()+'행 포함)</span>'):'')
      +' · 매입금액 <b>'+_cnum(tInAmt)+'</b>'
      +' · <span style="color:#a85700">매입원가 <b>'+_cnum(tCost)+'</b></span>'
      +(noCost?(' <span style="color:#c0392b;font-size:11.5px">※ 매입가 없는 품목 '+noCost+'행 제외</span>'):'')
      +(_spBizN?(' · <span style="color:#1a73c7;font-weight:700" title="정산서에는 사업장 칸이 없습니다. 발주현황표(출고)에서 그 사업장으로 나간 납품일자·출고장·품목을 찾아, 같은 정산서 줄을 보여 줍니다.&#10;※ 그 줄의 수량·금액은 그 발주 전체입니다 — 같은 날 같은 품목이 다른 사업장에도 나갔으면 함께 들어 있습니다.">🔎 사업장으로 찾음 '+_spBizN.toLocaleString()+'행 (수량·금액은 발주 전체)</span>'):'')
      +(_spCustN?(' · <span style="color:#1a73c7;font-weight:700" title="판매전표·발주 등록(대상·토더·동원홈푸드) 줄을 묶음 이름(대상·토더·동원홈푸드·전표)이나 거래처코드·거래처명으로 찾았습니다.">🔎 직접판매 묶음·거래처로 찾음 '+_spCustN.toLocaleString()+'행</span>'):'')

    /* 칸 14개 — 머리글과 자료줄 수가 어긋나면 값이 통째로 밀린다(2026-08-02에 실제로 겪음). 늘릴 때 같이 고칠 것. */
    /* 칸 순서는 거래처(웰스토리) 화면과 같게 맞춘다 (2026-08-02 요청) —
         … 발주량 · 입고량 · 정산수량 · 단가 · 정산금액 · 매입금액 · 매입원가 · 납품유형
       ★'매입금액' 은 정산서 엑셀의 그 칸(saleAmt) 이름 그대로다 = 입고량 × 단가 (우리가 받을 돈).
         '매입원가' 는 코네트가 사 온 값(매입가 이력) × 정산수량 (우리가 쓴 돈). 이름이 비슷하니 섞지 말 것.
       ★칸 16개(항번 제외, 2026-08-02) — 머리글/총합계/그룹줄/자료줄 수가 어긋나면 값이 통째로 밀린다. 늘릴 때 네 곳 다 고칠 것. */
    var head='<table class="logi-tb"><thead><tr>'
      +'<th>납품일자</th><th>입고일자</th><th>출고장</th><th>발주번호</th>'
      +'<th>품목코드</th><th>품목명</th><th>규격</th><th>단위</th>'
      +'<th style="text-align:right">발주량</th>'
      +'<th style="text-align:right" title="정산서 원본의 &quot;입고량&quot; — 거래처가 받은 수량입니다. 반품이면 음수로 옵니다.">입고량</th>'
      +'<th style="text-align:right" title="정산 확정본(SETTLE_QTY)이 오면 그 값, 아직이면 입고량(OUT_QTY)으로 대체해 보여 줍니다.&#10;대체된 값은 회색으로 표시됩니다.">정산수량</th>'
      +'<th style="text-align:right">단가</th>'
      +'<th style="text-align:right" title="정산 확정본(SETTLE_AMT)이 오면 그 값, 아직이면 매입금액(SALE_AMT=입고량×단가)으로 대체해 보여 줍니다.&#10;대체된 값은 회색으로 표시됩니다.">정산금액</th>'
      +'<th style="text-align:right" title="정산서 원본의 &quot;매입금액&quot; 칸 = 입고량 × 단가.&#10;거래처가 우리에게 줄 돈입니다(우리 매출).">매입금액</th>'
      +'<th style="text-align:right" title="입고량 × 매입단가 (매입금액과 같은 수량 기준)&#10;매입단가는 상품코드등록의 매입가 이력 중 «납품일자 이하의 최신 적용일» 단가입니다(마감현황과 같은 규칙) = 코네트가 사 온 값.&#10;그 날짜 앞에 이력이 없으면 상품 매입가(마스터 IN_PRICE)로 대신합니다 — 칸을 올려 두면 어느 쪽인지 보입니다.&#10;※ 매입가를 안 넣은 품목은 - 로 둡니다.">매입원가<br><span style="font-weight:400;font-size:10.5px">입고량×매입가</span></th>'
      +'<th>납품유형</th>'
      /* 올린 사람 (2026-11-16 사용자 「평택(1) 올린 사람 끝에 보여줘」) — 정산서를 올린 로그인 ID · 올린 시각. 「평택 (1)」처럼 출고장 이름에 (1)이 붙은 것은
           파일 이름(예: 2026.11.05_평택 (1).xlsx)에서 출고장을 읽어서 생긴 것 — 누가 언제 올렸는지 여기서 본다. ★칸이 17개가 됐다 — 머리글·총합계·그룹줄·자료줄 네 곳 */
      +'<th title="이 정산서를 올린 사람의 사번(로그인 ID) — 칸에 올리면 파일 이름·올린 시각">사번</th></tr></thead><tbody>';
    /* ★[전체 접기/펼치기] 버튼은 표 안이 아니라 요약줄 오른쪽 끝(#spAllBtn)에 있다 —
         매출내역(#ohAllBtn)과 같은 자리로 맞춘 것(2026-08-02). 여기서는 글자만 갱신한다. */
    _spUpdAllBtn();
    var totRow='<tr class="close-total"><td colspan="8">■ 총합계</td>'
      +'<td style="text-align:right">'+_ohQ(tOrd)+'</td>'
      +'<td style="text-align:right">'+_ohQ(tIn)+'</td>'
      +'<td style="text-align:right">'+_ohQ(tSet)+'</td>'
      +'<td></td>'
      +'<td style="text-align:right">'+_cnum(tAmt)+'</td>'
      +'<td style="text-align:right">'+_cnum(tInAmt)+'</td>'
      +'<td style="text-align:right">'+_cnum(tCost)+'</td><td></td><td></td></tr>';
    /* ── 출고장 그룹 (2026-08-02 요청) ────────────────────────────────────
         1단 = 물류센터 묶음(_ohDcGrp) — ★오산센터(왜관·김해·광주·제주·오산)처럼
               여러 출고장을 하나로 묶는 규칙을 다른 화면과 **같은 함수**로 쓴다.
               여기서 따로 만들면 화면마다 묶음이 달라져 숫자가 안 맞아 보인다.
         2단 = 개별 출고장.  묶음에 출고장이 1곳뿐이면 1단 머리행은 만들지 않는다(줄만 늘어난다).
       ★접기/펼치기는 ohGrp 를 쓰면 안 된다 — 그건 매출내역(ohRender)을 다시 그린다. 전용 spGrp 사용. */
    var L=[], lm={};
    rows.forEach(function(r){
      var dc=_ohDcOf(r)||'(출고장 미지정)', lbl=_ohDcGrp(dc);
      var e=lm[lbl]; if(!e){ e=lm[lbl]={ label:lbl, gs:{}, gOrd:[], ord:0, inq:0, inamt:0, set:0, amt:0, cost:0, n:0 }; L.push(e); }
      var g=e.gs[dc]; if(!g){ g=e.gs[dc]={ dc:dc, rows:[], ord:0, inq:0, inamt:0, set:0, amt:0, cost:0 }; e.gOrd.push(dc); }
      var pc=_spPrice(r), c=(pc==null?0:(+r.outQty||0)*pc);      // 매입원가 = 입고량 × 매입가
      var q2=_setQ(r).v, a2=_setA(r).v;                            // 정산 확정값, 없으면 입고량/매입금액으로 대체
      g.rows.push(r);
      g.ord+=(+r.ordQty||0); g.inq+=(+r.outQty||0); g.inamt+=(+r.saleAmt||0); g.set+=q2; g.amt+=a2; g.cost+=c;
      e.ord+=(+r.ordQty||0); e.inq+=(+r.outQty||0); e.inamt+=(+r.saleAmt||0); e.set+=q2; e.amt+=a2; e.cost+=c; e.n++;
    });
    L.sort(function(a,b){ return a.label.localeCompare(b.label,'ko'); });
    L.forEach(function(e){ e.gOrd.sort(function(a,b){ return a.localeCompare(b,'ko'); }); });

    var list=[];
    L.forEach(function(e){
      var multi=e.gOrd.length>1;
      if(multi){ list.push({t:'G',e:e}); if(_spIsCol('g1:'+e.label)) return; }
      e.gOrd.forEach(function(dc){
        list.push({t:'g',e:e,dc:dc,ind:multi});
        if(_spIsCol('g2:'+e.label+'|'+dc)) return;
        e.gs[dc].rows.forEach(function(r){ list.push({t:'r',r:r}); });
      });
    });

    if(!rows.length){
      /* ★앞 조회의 표 기억(_lz)을 지운다 (2026-12-07) — 여기는 lzMount 를 안 거치므로 그대로 두면
           [📥 엑셀출력](lzExcel)이 <앞 조회 자료>를 내보냈다(화면 0행인데 엑셀 120줄 — 실측). 스크롤해도 옛 줄이 다시 붙지 않게 된다. */
      wrap._lz=null;
      wrap.innerHTML=head+totRow+'<tr><td colspan="17" style="text-align:center;color:#9aa7b3;padding:22px">'
        +'조회된 정산서 자료가 없습니다. (기간·품목·납품유형을 확인하세요)</td></tr></tbody></table>'
        +((!_spRows.length && _spHint && _spHint.ic && _spHint.f && _spHint.t)
            ? konetFindHint({ id:'sp', scr:'settle', ic:_spHint.ic, f:_spHint.f, t:_spHint.t, put:function(){ if(!_spRows.length) spRender(); } }) : '');
      var pg0=document.getElementById('spPager'); if(pg0) pg0.innerHTML='';
      return;
    }
    var _num=function(v,red){ return '<td style="text-align:right'+((red&&(+v||0)<0)?';color:#c0392b !important;font-weight:800':'')+'">'+_ohQ(v)+'</td>'; };
    var _amt=function(v){ return '<td style="text-align:right'+((+v||0)<0?';color:#c0392b !important;font-weight:800':'')+'">'+_cnum(v)+'</td>'; };
    var gRow=function(o, kind, label, ind, cnt){
      var col=_spIsCol(kind), car=col?'▶':'▼';
      var q=String.fromCharCode(39);   // 작은따옴표 — 문자열 안에서 이스케이프하지 않으려고 코드로 만든다
      return '<tr class="'+(ind===null?'close-grp':'close-sub')+'" style="cursor:pointer" onclick="spGrp('+q+encodeURIComponent(kind)+q+')">'
        +'<td colspan="8"'+(ind?' style="padding-left:24px"':'')+'>'
        +'<span class="ccar">'+car+'</span> '+(ind===null?'🗂️':'🏭')+' '+_cesc(label)
        +' <span style="font-weight:600;color:#5a6b7a">('+cnt+')</span></td>'
        +_num(o.ord)+_num(o.inq,true)+_num(o.set,true)+'<td></td>'
        +_amt(o.amt)+_amt(o.inamt)+_amt(o.cost)+'<td></td><td></td></tr>';
    };
    var rowFn=function(x){
      if(x.t==='G') return gRow(x.e, 'g1:'+x.e.label, x.e.label, null, x.e.gOrd.length+'곳 · '+x.e.n+'행');
      if(x.t==='g'){ var g=x.e.gs[x.dc]; return gRow(g, 'g2:'+x.e.label+'|'+x.dc, x.dc, x.ind, g.rows.length+'행'); }
      var r=x.r;
      var ret=(_spType(r)==='반품'), neg=function(v){ return (+v||0)<0 ? ';color:#c0392b !important;font-weight:800' : ''; };
      /* 납품일자 칸에 '어느 정산서 파일에서 온 행인지'를 hover 로 붙인다 (2026-08-02 요청).
         이 화면은 정산서 테이블만 읽으므로 모든 행이 정산서에서 온 것이지만,
         미정산 행을 보면 "정산서가 온 게 맞나?" 를 반복해서 묻게 된다 — 근거를 바로 볼 수 있게 둔다.
         칸을 새로 만들지 않는 이유 = 이미 16칸이라 가로가 빠듯하다. */
      var srcTip = '정산서 파일: ' + (r.srcFile || '(파일명 없음)')
                 + (r.uploadDttm ? ('&#10;업로드: ' + r.uploadDttm) : '')
                 + '&#10;이 화면의 모든 행은 정산서에서 온 것입니다.';
      return '<tr><td title="'+_cesc(srcTip)+'" style="cursor:help">'+_cesc(_ohDateFmt(r.dlvDt))+'</td><td>'+_cesc(_ohDateFmt(r.outDt))+'</td>'
        +'<td>'+_cesc(r.dcNm||'')+'</td><td>'+_cesc(r.ordNo||'')+'</td>'
        +'<td>'+_cesc(r.itemCd||'')+'</td>'
        +'<td class="txt-l sp-nm" title="'+_cesc(r.itemNm||'')+(_spWhy(r).length ? '&#10;🏢 '+_cesc(_spWhy(r).join(', ')).replace(/"/g,'&quot;') : '')+'">'+_cesc(r.itemNm||'')+_spWhyTag(r)+'</td>'
        +'<td class="txt-l sp-spec" title="'+_cesc(r.spec||'')+'">'+_cesc(r.spec||'')+'</td>'
        +'<td>'+_cesc(r.unit||'')+'</td>'
        +'<td style="text-align:right">'+_ohQ(r.ordQty)+'</td>'
        +'<td style="text-align:right'+neg(r.outQty)+'">'+_ohQ(r.outQty)+'</td>'
        +(function(){ var q=_setQ(r);
            return '<td style="text-align:right;'+(q.est?'color:#8a95a1':'')+neg(q.v)
              +'" title="'+(q.est?'정산 확정 전 — 입고량으로 대체':'정산 확정값(SETTLE_QTY)')+'">'+_ohQ(q.v)+'</td>'; })()
        +'<td style="text-align:right">'+_cnum(r.salePrice)+'</td>'
        +(function(){ var a=_setA(r);
            return '<td style="text-align:right;'+(a.est?'color:#8a95a1':'')+neg(a.v)
              +'" title="'+(a.est?'정산 확정 전 — 매입금액(입고량×단가)으로 대체':'정산 확정값(SETTLE_AMT)')+'">'+_cnum(a.v)+'</td>'; })()
        +'<td style="text-align:right'+neg(r.saleAmt)+'">'+_cnum(r.saleAmt)+'</td>'
        +(function(){
            var po=_spPriceOf(r), pc=po?po.v:null;
            if(pc==null) return '<td style="text-align:right;color:#c8ced4" title="이 품목은 매입가가 등록돼 있지 않습니다">-</td>';
            var v=(+r.outQty||0)*pc;      // 매입금액과 같은 기준(입고량) — 미정산이어도 원가가 나온다
            /* 단가 출처(2026-09-16 P2-f) — 이력이면 적용일, 마스터면 그 날짜 앞 이력이 없다는 뜻 */
            var srcTip=(po.src==='이력') ? ('매입가 이력 '+_ohDateFmt(po.d)+' 적용분(납품일자 시점)') : '상품 매입가(마스터) — 납품일자 앞 이력 없음';
            return '<td style="text-align:right'+neg(v)+'" title="입고량 '+_ohQ(r.outQty)+' × 매입가 '+_cnum(pc)+' ('+srcTip+')&#10;매입금액(입고량×단가)과 같은 수량 기준이라 두 금액을 그대로 비교할 수 있습니다.">'+_cnum(v)+'</td>'; })()
        +'<td title="'+_cesc(_spTypeTip(r))+'">'+(ret?'<span style="color:#c0392b;font-weight:800">반품</span>':_cesc(_spType(r)))+'</td>'
        +'<td style="white-space:nowrap" title="'+_cesc('정산서 파일: '+(r.srcFile||'(파일명 없음)')+(r.uploadDttm?(' · 올린 시각 '+r.uploadDttm):''))+'">'+_cesc(r.regUser||'-')+'</td></tr>';   /* 사번만 (2026-11-16 「사번만 추가」) — 올린 시각·파일은 칸 title */
    };
    lzMount({ wrap:wrap, pager:'spPager', head:head+totRow, list:list, rowFn:rowFn,
              rows:KONET_GRID_ROWS, capTop:214, fill:true });

  }
  /* 정산실적 [📥 엑셀출력] (2026-12-07 사용자 「정산실적에서 엑셀기능 구성해줘 기존 스타일로」) —
       입고내역(inbExcel) · 매출내역(ohExcel)과 **같은 공통 함수**(lzExcel)를 쓴다. 화면의 표를 그대로 내므로
       출고장 묶음 · 소계 · 총합계 17칸이 보이는 대로 나오고, 접어 둔 묶음은 합계 줄만 나온다(스크롤로 아직 안 붙은 줄까지 전부).
     ★엑셀용 표를 따로 만들지 않는다 — 따로 만들면 화면 칸(17개)이 바뀔 때 한쪽만 고쳐 값이 통째로 밀린다(2026-08-02에 겪은 그 결함).
     ★조회조건 줄은 이 화면의 거르개 넷(기간 · 출고장 · 납품유형 · 품목)을 그대로 적는다 — 받은 사람이 무슨 자료인지 알 수 있게. */
  function spExcel(){
    var v=function(id){ var e=document.getElementById(id); return e ? String(e.value||'').trim() : ''; };
    var f=v('spFrom'), t=v('spTo'), it=v('spItem'), ty=v('spType');
    var dcE=document.getElementById('spDcLbl'), dc=dcE ? String(dcE.textContent||'').trim() : '';
    var cond=['납품일자 '+((f && t) ? (f+' ~ '+t) : (f||t||'전체')), '출고장 '+(dc||'전체'), '납품유형 '+(ty||'전체')];
    if(it) cond.push('품목·사업장 「'+it+'」');
    lzExcel({ wrap:'spWrap', title:'일자별/품목별 납품실적조회(발주번호)', cond:cond, sheet:'정산실적',
              file:'정산실적_'+((f && t) ? (f.replace(/-/g, '')+'-'+t.replace(/-/g, '')) : '전체')
                   +(ty ? '_'+ty : '')+((dc && dc!=='전체') ? '_'+dc.replace(/[\s]+/g, '') : '') });
  }
  window.spExcel=spExcel;

  /* ══════════════════════════════════════════════════════════════════════════
     매출 그래프 탭 (2026-08-02) — 종전 화면 2개(salesChartDay/salesChart)를 iframe 그대로 탭으로.
     ★화면 자체는 안 건드렸다 — 셸에서 갈아끼우기만 한다. 각 탭은 처음 열 때 한 번만 로드(상태 유지).
     ══════════════════════════════════════════════════════════════════════════ */
  function scTabGo(v){
    var fd=document.getElementById('if-saleschartday'), fm=document.getElementById('if-saleschart');
    var bd=document.getElementById('scTabD'), bm=document.getElementById('scTabM');
    if(!fd||!fm) return;
    var on='background:var(--logi-teal);color:#fff;border-color:var(--logi-teal)';
    if(bd) bd.style.cssText='height:32px;padding:0 16px;'+(v==='d'?on:'');
    if(bm) bm.style.cssText='height:32px;padding:0 16px;'+(v==='m'?on:'');
    var f=(v==='d')?fd:fm, url=KONET_CTX+((v==='d')?'/shipout/salesChartDay.do':'/shipout/salesChart.do');
    fd.style.display=(v==='d')?'block':'none';
    fm.style.display=(v==='d')?'none':'block';
    if(!f.getAttribute('src')) f.src=url;          // 처음 열 때만 로드 — 탭을 오가도 조회 상태가 유지된다
  }
  function scTabEnter(){ scTabGo('d'); }           // 진입 기본 = 일자별 (사용자 나열 순서)

  /* ══════════════════════════════════════════════════════════════════════════
     정산 그래프 (2026-08-02) — 정산서(TBL_SALES_MST)의 SALE_AMT 를 일자별/월별로.
       매출  = SALE_AMT 합 (정산실적 화면의 정산금액/매입금액 과 같은 원천 — 화면끼리 숫자가 같아야 한다)
       원가  = 입고량 × 코네트 매입가 (정산실적 매입원가 와 같은 규칙, _spPrice 재사용)
       마진  = 매출 − 원가.  매입가 없는 품목은 원가 0 으로 잡히므로 마진이 부풀 수 있다 — 요약줄에 알린다.
     ★Chart.js 는 셸에 없어서 처음 열 때 /js/Chart.min.js 를 심는다(매출 그래프 화면과 같은 2.7.2).
     ══════════════════════════════════════════════════════════════════════════ */
  var _sgTab='d', _sgChart=null, _sgDcChart=null, _sgRows=[], _sgAgg=null, _sgDone=false;   /* _sgAgg = 월별 탭의 서버 합계(2026-10-07) · _sgDone = 한 번이라도 받았나 */
  function _sgChartJs(cb){
    if(window.Chart){ cb(); return; }
    var sc=document.createElement('script');
    sc.src=KONET_CTX+'/js/Chart.min.js';
    sc.onload=function(){ if(window.Chart){ Chart.defaults.global.defaultFontColor='#1f2a37'; Chart.defaults.global.defaultFontSize=12; } cb(); };
    sc.onerror=function(){ var el=document.getElementById('sgSum'); if(el) el.textContent='Chart.min.js 를 불러오지 못했습니다.'; };
    document.head.appendChild(sc);
  }
  function sgEnter(){
    var f=document.getElementById('sgFrom');
    if(f && !f.value){
      var r=_ohRgRange('w'); f.value=r[0];   // 일자별 기본 = 최근 1주 (2026-08-02 요청, 매출 그래프(일자별)와 동일)
      var t=document.getElementById('sgTo'); if(t) t.value=r[1];
      sgTab('d'); return;
    }
    if(!_sgDone) sgLoad();
  }
  /* 기간 빠른 선택 — 매출 그래프(일자별) sdQuick/sdMonth 와 같은 계산.
     차이 하나: 거기는 날짜만 바꾸고 [조회]를 기다리지만, 여기는 누르는 즉시 조회한다(정산실적과 같은 조작감). */
  function sgQuick(days){
    var f=document.getElementById('sgFrom'), t=document.getElementById('sgTo');
    if(f) f.value=_ohDayShift(-(days-1));
    if(t) t.value=SS_TODAY;
    sgLoad();
  }
  function sgMonth(){
    var f=document.getElementById('sgFrom'), t=document.getElementById('sgTo');
    if(f) f.value=SS_TODAY.slice(0,7)+'-01';
    if(t) t.value=SS_TODAY;
    sgLoad();
  }
  /* 월별 탭 빠른선택 — 매출 그래프(월별) scQuick/scYear 와 같은 계산.
       올해 = 1월~이번 달 · 최근 N개월 = 이번 달 포함 N개월 · 전체 = 기간 비움(서버가 전 기간 반환).
       여기는 누르는 즉시 조회한다(일자별 빠른선택과 같은 조작감). */
  function _sgThisM(){ return SS_TODAY.slice(0,7); }
  function _sgShiftM(n){                       // 이번 달에서 n개월 전 'YYYY-MM'
    var y=+SS_TODAY.slice(0,4), mo=+SS_TODAY.slice(5,7)-1+n;
    var d=new Date(y, mo, 1);
    return d.getFullYear()+'-'+ssPad(d.getMonth()+1);
  }
  function sgMQuick(n){
    var f=document.getElementById('sgMFrom'), t=document.getElementById('sgMTo');
    if(f) f.value = n ? _sgShiftM(-(n-1)) : '';
    if(t) t.value = n ? _sgThisM() : '';
    sgLoad();
  }
  function sgMYear(){
    var f=document.getElementById('sgMFrom'), t=document.getElementById('sgMTo');
    if(f) f.value=SS_TODAY.slice(0,4)+'-01';
    if(t) t.value=_sgThisM();
    sgLoad();
  }
  function sgTab(v){
    _sgTab=v;
    var on='background:var(--logi-teal);color:#fff;border-color:var(--logi-teal)';
    var bd=document.getElementById('sgTabD'), bm=document.getElementById('sgTabM');
    if(bd) bd.style.cssText='height:36px;padding:0 14px;'+(v==='d'?on:'');
    if(bm) bm.style.cssText='height:36px;padding:0 14px;'+(v==='m'?on:'');
    var D=(v==='d');
    ['sgFromWrap','sgToWrap','sgBtnDWrap','sgQuickWrap'].forEach(function(id){ var e=document.getElementById(id); if(e) e.style.display=D?'':'none'; });
    ['sgMFromWrap','sgMToWrap','sgBtnMWrap','sgMQuickWrap'].forEach(function(id){ var e=document.getElementById(id); if(e) e.style.display=D?'none':''; });
    var dcCard=document.getElementById('sgDcCard'); if(dcCard) dcCard.style.display=D?'none':'';
    var tit=document.getElementById('sgMainTit');
    if(tit) tit.innerHTML=(D?'🗓️ 일자별':'🗓️ 월별')+' 매입원가·마진 <span style="font-weight:400; color:#9aa7b3">(합=매출)'+(D?'':' · 최근 달부터')+'</span>';
    if(!D){   // 월별 첫 진입 기본 = 올해 1월~이번 달 (매출 그래프(월별)와 같은 기본값 — 최근 12개월은 빈 달이 많다)
      var f=document.getElementById('sgMFrom');
      if(f && !f.value){ f.value=SS_TODAY.slice(0,4)+'-01'; var t=document.getElementById('sgMTo'); if(t) t.value=_sgThisM(); }
    }
    sgLoad();
  }
  function sgLoad(){
    var sum=document.getElementById('sgSum'); if(sum) sum.textContent='조회 중…';
    var f,t;
    if(_sgTab==='d'){ f=(document.getElementById('sgFrom')||{}).value||''; t=(document.getElementById('sgTo')||{}).value||''; }
    else {
      var mf=(document.getElementById('sgMFrom')||{}).value||'', mt=(document.getElementById('sgMTo')||{}).value||'';
      f = mf ? (mf+'-01') : '';
      t = mt ? (mt+'-31') : '';    // 문자열 비교(YYYYMMDD)라 짧은 달도 '31'이 상한으로 안전하다
    }
    /* 직접판매(판매전표 + 발주 등록 대상·토더·동원홈푸드 — 2026-10-31) 포함 (2026-08-02 요청) — 매출내역과 같은 API.
         서버가 정산서 행과 같은 모양으로 주고 trxYn='Y'·출고장='직접판매(전표)'/'직접판매(대상)' … 로 온다.
         ★추정(정산서 미도착 출고)은 여기 안 넣는다 — 출고내역 대사까지 필요해 화면이 무거워지고,
           그 용도는 매출 그래프가 이미 담당한다. */
    var _post=function(url, body){
      return fetch(KONET_CTX+url, { method:'POST', credentials:'same-origin',
          headers:{'Content-Type':'application/x-www-form-urlencoded'}, body:body })
        .then(function(r){ return r.json(); }).then(function(j){ return (j&&j.data)||[]; });
    };
    /* ★월별 = 서버가 (달 · 출고장) 합계만 준다 (2026-10-07 사용자 「월별은 서버에서 합계로」) — 종전엔 1월부터 10월까지면 정산서 30,588줄(약 14MB)을 다 받아 화면에서 더했다.
         계산 규칙은 서버(UserServiceImpl.selectSettleChartMonth)가 이 화면의 _spPriceOf·sgRender 와 같게 옮겨 갔다. 일자별은 종전대로 줄을 받는다(한 주 = 수백 줄).
         직접판매(판매전표)는 두 탭 모두 줄로 받아 여기서 더한다(1년치 200줄 안팎). */
    var isM=(_sgTab==='m');
    Promise.all([
      isM ? _post('/sales/settleChartMonth.do', 'dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t))
          : _post('/sales/selectSalesMst.do', 'dlvDtFrom='+encodeURIComponent(f)+'&dlvDtTo='+encodeURIComponent(t)+'&itemCd='),
      _post('/mangr/salesTrxHist.do',   'fromDt='+encodeURIComponent(f)+'&toDt='+encodeURIComponent(t)+'&findData=').catch(function(){ return []; })
    ]).then(function(a){
      _sgDone=true;
      if(isM){ _sgAgg=a[0]||[]; _sgRows=a[1]||[]; } else { _sgAgg=null; _sgRows=(a[0]||[]).concat(a[1]||[]); }
      _sgChartJs(function(){ _spLoadInPrice(function(){ sgRender(); }); });
    }).catch(function(e){ if(sum) sum.textContent='통신오류: '+e.message; });
  }
  function sgRender(){
    /* ★묶음(unit)으로 센다 (2026-10-07) — 줄 하나 = 묶음 하나(n=1), 월별 탭의 서버 합계 한 줄 = (달 · 출고장) 묶음 하나(n=그 줄 수).
         그래서 아래 계산(달별 · 반품 · 직접판매 · 출고장별 · 행수)은 줄로 받든 합계로 받든 같은 결과가 된다. */
    var units=[];
    (_sgAgg||[]).forEach(function(a){
      units.push({ d:String(a.ym||''), dcCd:a.dcCd, dcNm:a.dcNm, n:+a.n||0, amt:+a.amt||0, cost:+a.cost||0, noCost:+a.noCost||0,
                   retN:+a.retN||0, retAmt:+a.retAmt||0, trxN:0, trxAmt:0 }); });
    _sgRows.forEach(function(r){
      var q=(+r.outQty||0), a=(+r.saleAmt||0), pc=_spPrice(r), tx=(r.trxYn==='Y');
      units.push({ d:_ohYmd(r.dlvDt)||'', dcCd:r.dcCd, dcNm:r.dcNm, n:1, amt:a, cost:(pc==null?0:q*pc), noCost:((pc==null&&_spInPrice)?1:0),
                   retN:(q<0?1:0), retAmt:(q<0?a:0), trxN:(tx?1:0), trxAmt:(tx?a:0) }); });
    var nRows=0; units.forEach(function(u){ nRows+=u.n; });
    /* 일자별 = YYYYMMDD 그대로, 월별 = YYYYMM 으로 접는다 */
    var m={}, ord=[], noCost=0;
    units.forEach(function(u){
      var d=u.d; if(!d) return;
      var k=(_sgTab==='d')?d:d.slice(0,6);
      var e=m[k]; if(!e){ e=m[k]={ amt:0, cost:0, n:0 }; ord.push(k); }
      e.amt+=u.amt; e.n+=u.n; e.cost+=u.cost; noCost+=u.noCost;
    });
    ord.sort().reverse();   // ★최근 것부터(왼쪽이 최신) — 매출 그래프와 같은 방향(2026-08-02 요청)
    /* 축 라벨 = 07-27(월) · 표 라벨 = 2026-07-27 (월) — 매출 그래프(일자별)와 같은 표기(2026-08-02 요청) */
    var _WD=['일','월','화','수','목','금','토'];
    var _wd=function(k){ return _WD[new Date(+k.slice(0,4), +k.slice(4,6)-1, +k.slice(6,8)).getDay()]; };
    var labels=ord.map(function(k){ return (_sgTab==='d') ? (k.slice(4,6)+'-'+k.slice(6,8)+'('+_wd(k)+')') : (k.slice(0,4)+'-'+k.slice(4,6)); });
    var labelsFull=ord.map(function(k){ return (_sgTab==='d') ? (k.slice(0,4)+'-'+k.slice(4,6)+'-'+k.slice(6,8)+' ('+_wd(k)+')') : (k.slice(0,4)+'-'+k.slice(4,6)); });
    var amt=ord.map(function(k){ return Math.round(m[k].amt); });
    var cost=ord.map(function(k){ return Math.round(m[k].cost); });
    var tA=0,tC=0; ord.forEach(function(k){ tA+=m[k].amt; tC+=m[k].cost; });
    /* ── KPI 카드 (2026-08-02 요청) — 매출 그래프(일자별)의 카드 줄을 정산 용어로.
         · 반품 = 입고량 음수 행(정산실적의 반품 판정과 같은 규칙). 금액도 그 행의 SALE_AMT 합(음수).
         · 일평균/월평균 = 정산이 있는 구간만으로 나눈다(빈 날을 끼우면 평균이 실제보다 작아 보인다).
         · 최고 = 금액이 가장 큰 구간(일자별=하루, 월별=한 달). */
    (function(){
      var kp=document.getElementById('sgKpi'); if(!kp) return;
      var nRet=0, retAmt=0, tTrx=0, nTrx=0;
      units.forEach(function(u){ nRet+=u.retN; retAmt+=u.retAmt; nTrx+=u.trxN; tTrx+=u.trxAmt; });
      var bestK='', bestV=-1;
      ord.forEach(function(k,i){ if(m[k].amt>bestV){ bestV=m[k].amt; bestK=labels[i]; } });
      var unit=(_sgTab==='d')?'일':'월';
      var card=function(nm,val,cls){ return '<div class="k"><span>'+nm+'</span><b'+(cls?(' class="'+cls+'"'):'')+'>'+val+'</b></div>'; };
      kp.innerHTML =
          card('매출 합계', _cnum(tA))
        + card('정산서', _cnum(tA-tTrx))
        + card('직접판매(전표·발주 등록)', nTrx?(_cnum(tTrx)):'0')
        + card('매입원가', _cnum(tC), 'amber')
        + card('마진', _cnum(tA-tC), (tA-tC)<0?'warn':'')
        + card('마진율', tA?(((tA-tC)/tA*100).toFixed(1)+'%'):'-')
        + card('반품', nRet?(nRet.toLocaleString()+'행 · '+_cnum(retAmt)):'없음', nRet?'warn':'')
        + card(_sgTab==='d'?'정산 있는 일':'자료 있는 달', ord.length?(ord.length.toLocaleString()+(_sgTab==='d'?'일':'개월')):'-')
        + card(unit+'평균 (정산 있는 '+unit+')', ord.length?_cnum(Math.round(tA/ord.length)):'-')
        + card('최고 '+(_sgTab==='d'?'하루':'달'), bestV>=0?(_cnum(Math.round(bestV))+' <span style="display:inline;font-size:11px;color:#9aa7b3">('+bestK+')</span>'):'-');
    })();
    var sum=document.getElementById('sgSum');
    var _tTrx2=0; units.forEach(function(u){ _tTrx2+=u.trxAmt; });
    if(sum) sum.innerHTML=(_sgTab==='d'?'일자별':'월별')+' <b>'+ord.length+'</b>구간 · 행 <b>'+nRows.toLocaleString()+'</b>'
      +' · <span style="color:#137a6c">매출 <b>'+_cnum(tA)+'</b></span>'
      +(_tTrx2?(' <span style="color:#1a73c7">(정산서 '+_cnum(tA-_tTrx2)+' + 직접판매 '+_cnum(_tTrx2)+')</span>'):'')
      +' · <span style="color:#a85700">매입원가 <b>'+_cnum(tC)+'</b></span>'
      +' · 마진 <b>'+_cnum(tA-tC)+'</b>'+(tA?(' ('+((tA-tC)/tA*100).toFixed(1)+'%)'):'')
      +(noCost?(' <span style="color:#c0392b;font-size:11.5px">※ 매입가 없는 품목 '+noCost.toLocaleString()+'행은 원가 미포함 — 마진이 실제보다 커 보일 수 있음</span>'):'');
    var box=document.getElementById('sgCanvas'); if(!box || !window.Chart) return;
    if(_sgChart){ _sgChart.destroy(); _sgChart=null; }   // 안 지우면 겹쳐 그려지고 툴팁이 두 번 뜬다(매출 그래프와 동일)
    /* 막대 값 라벨 (2026-08-02 요청: 항상 표시) — 막대가 좁으면 **세로로 돌려** 막대 위에 쓴다.
         종전에는 폭<30px 이면 생략했는데, 일자별은 한 달만 잡아도 좁아져 라벨이 하나도 안 보였다.
       ★shortAmt 는 salesChart.jsp 안의 함수라 여기(외부 JS)엔 없다 — 그대로 부르면 ReferenceError 로
         차트가 통째로 죽는다(폭 가드 덕에 조용했던 지뢰). 자체 축약(_sgAmtS)을 쓴다. */
    var _sgAmtS=function(v){
      v=Math.round(+v||0);
      var a=Math.abs(v), sg=v<0?'-':'';
      if(a>=100000000) return sg+(a/100000000).toFixed(1).replace(/\.0$/,'')+'억';
      if(a>=10000)     return sg+Math.round(a/10000).toLocaleString()+'만';
      return v.toLocaleString();
    };
    var lbl={ afterDatasetsDraw:function(ch){
      var ctx=ch.ctx; ctx.save();
      ctx.font='700 12.5px Malgun Gothic,sans-serif';   /* 매출 그래프와 같은 크기 (2026-08-02) */
      /* 조각 안 = 그 조각 값(들어갈 때만) · 막대 꼭대기 = 매출 합계(좁으면 세로) — 매출 그래프와 같은 읽기 방식 */
      var m0=ch.getDatasetMeta(0), m1=ch.getDatasetMeta(1);
      ch.data.labels.forEach(function(_, i){
        var e0=m0.data[i], e1=m1.data[i]; if(!e0) return;
        var c=+ch.data.datasets[0].data[i]||0, mg=+ch.data.datasets[1].data[i]||0, tot=c+mg;
        if(!tot && !c) return;
        [ [e0,c,'#7a4b0a'], [e1,mg,'#0d5c30'] ].forEach(function(seg){
          var el=seg[0], v=seg[1]; if(!el || !v) return;
          var md=el._model, h=Math.abs(md.base-md.y);
          if(h>=16 && md.width>=34){
            ctx.fillStyle=seg[2]; ctx.textAlign='center'; ctx.textBaseline='middle';
            ctx.fillText(_sgAmtS(v), md.x, (md.base+md.y)/2);
          }
        });
        var top=(e1&&e1._model)?e1._model:e0._model;   // 마진 조각이 숨김이면 원가 꼭대기
        ctx.fillStyle='#1f2a37';
        if(top.width>=46){
          ctx.textAlign='center'; ctx.textBaseline='bottom';
          ctx.fillText(_sgAmtS(tot), top.x, top.y-3);
        } else {
          ctx.save();
          ctx.translate(top.x, top.y-4); ctx.rotate(-Math.PI/2);
          ctx.textAlign='left'; ctx.textBaseline='middle';
          ctx.fillText(_sgAmtS(tot), 0, 0);
          ctx.restore();
        }
      });
      ctx.restore();
    }};
    _sgChart=new Chart(box.getContext('2d'), {
      type:'bar', plugins:[lbl],
      /* 한 막대 쌓기 (2026-08-02 요청) — 매출 그래프의 [매입·마진] 보기와 같은 구성.
           매입원가(주황) 아래 + 마진(초록) 위 → 막대 전체 높이 = 매출(정산서). */
      data:{ labels:labels, datasets:[
        { label:'매입원가', backgroundColor:'#F5A623', data:cost },
        { label:'마진',     backgroundColor:'#2E9E4F', data:amt.map(function(v,i){ return v-cost[i]; }) }
      ]},
      options:{
        responsive:true, maintainAspectRatio:false,
        layout:{ padding:{ top:52 } },   /* 세로 라벨(최대 '9,999만')이 막대 위로 서므로 그만큼 띄운다 */
        legend:{ position:'bottom', labels:{ usePointStyle:true, boxWidth:8, padding:14, fontSize:12, fontColor:'#1f2a37', fontStyle:'700' } },
        tooltips:{ mode:'index', intersect:false, callbacks:{
          label:function(ti,d){ return d.datasets[ti.datasetIndex].label+' : '+_cnum(ti.yLabel)+'원'; },
          footer:function(tis){ var c=+tis[0].yLabel||0, mg=(tis[1]?+tis[1].yLabel:0)||0, a=c+mg;
            return '매출(정산서) : '+_cnum(a)+'원'+(a?(' · 마진율 '+(mg/a*100).toFixed(1)+'%'):''); }
        }},
        scales:{
          xAxes:[{ stacked:true, gridLines:{ display:false, drawBorder:true, color:'#1f2a37' },
                   ticks:{ fontSize:12, fontColor:'#2b3a48', fontStyle:'700', autoSkip:_sgTab==='d', maxRotation:60 } }],
          yAxes:[{ stacked:true, display:false, gridLines:{ display:false }, ticks:{ beginAtZero:true } }]
        }
      }
    });
    /* ── 아래 표 — 매출 그래프(일자별)와 같은 모양 (2026-08-02 요청) ─────────────
         · 요일 칸 분리, 주말 줄 배경색(일=빨강 글씨·토=파랑 글씨)
         · **조회기간의 모든 날짜를 나열**하고 정산 없는 날은 0 으로 — 빠진 날이 안 보이면 "왜 없지"를 못 잡는다
           (그래프는 매출 그래프처럼 자료 있는 날만 그린다 — 빈 막대로 채우면 옆으로만 길어진다)
         · 스크롤은 CSS(#sgTbl sticky) — 표가 길어도 머리글이 남는다 */
    var tb=document.getElementById('sgTbl');
    if(tb){
      var isD=(_sgTab==='d');
      /* 기간 전체 날짜 나열(일자별) — 기간칸이 비면(전체 등) 자료 있는 날만 */
      var tOrd=ord;
      if(isD){
        var f0=_ohYmd((document.getElementById('sgFrom')||{}).value||''), t0=_ohYmd((document.getElementById('sgTo')||{}).value||'');
        if(f0 && t0 && f0<=t0){
          tOrd=[]; var cur=new Date(+f0.slice(0,4), +f0.slice(4,6)-1, +f0.slice(6,8));
          var end=new Date(+t0.slice(0,4), +t0.slice(4,6)-1, +t0.slice(6,8));
          for(var g=0; cur<=end && g<400; g++){
            tOrd.push(''+cur.getFullYear()+ssPad(cur.getMonth()+1)+ssPad(cur.getDate()));
            cur.setDate(cur.getDate()+1);
          }
        }
      }
      var h='<table class="logi-tb"><thead><tr><th>'+(isD?'일자':'월')+'</th>'
          +(isD?'<th style="width:52px">요일</th>':'')
          +'<th style="text-align:right">행수</th>'
          +'<th style="text-align:right">매출(정산서)</th><th style="text-align:right">매입원가</th>'
          +'<th style="text-align:right">마진</th><th style="text-align:right">마진율</th>'
          +'<th style="text-align:right">비중</th></tr></thead><tbody>';
      h+='<tr class="close-total"><td'+(isD?' colspan="2"':'')+'>■ 합계</td><td style="text-align:right">'+nRows.toLocaleString()+'</td>'
        +'<td style="text-align:right">'+_cnum(tA)+'</td><td style="text-align:right">'+_cnum(tC)+'</td>'
        +'<td style="text-align:right">'+_cnum(tA-tC)+'</td><td style="text-align:right">'+(tA?((tA-tC)/tA*100).toFixed(1)+'%':'')+'</td>'
        +'<td style="text-align:right">100%</td></tr>';
      /* 일자별 달력 나열(tOrd)은 오름차순으로 만들어져 뒤집고, 월별(tOrd=ord)은 이미 최신순이라 그대로 */
      (isD ? tOrd.slice().reverse() : tOrd.slice()).forEach(function(k){
        var e=m[k]||{amt:0,cost:0,n:0};
        var wd=isD?_wd(k):'', we=(wd==='토'||wd==='일');
        var wdc = wd==='일' ? 'color:#c0392b !important;font-weight:800' : (wd==='토' ? 'color:#1a6fb3 !important;font-weight:800' : '');
        var la = isD ? (k.slice(0,4)+'-'+k.slice(4,6)+'-'+k.slice(6,8)) : (k.slice(0,4)+'-'+k.slice(4,6));
        h+='<tr'+(we?' class="sg-we"':'')+'><td>'+la+'</td>'
          +(isD?('<td style="text-align:center;'+wdc+'">'+wd+'</td>'):'')
          +'<td style="text-align:right">'+(e.n?e.n.toLocaleString():'0')+'</td>'
          +'<td style="text-align:right">'+_cnum(e.amt)+'</td><td style="text-align:right">'+_cnum(e.cost)+'</td>'
          +'<td style="text-align:right'+((e.amt-e.cost)<0?';color:#c0392b !important;font-weight:800':'')+'">'+_cnum(e.amt-e.cost)+'</td>'
          +'<td style="text-align:right">'+(e.amt?((e.amt-e.cost)/e.amt*100).toFixed(1)+'%':'—')+'</td>'
          +'<td style="text-align:right">'+(tA?(e.amt/tA*100).toFixed(1)+'%':'0.0%')+'</td></tr>';
      });
      tb.innerHTML=h+'</tbody></table>';
    }
    /* ── 출고장별 블록 (월별 탭 전용, 2026-08-02) — 매출 그래프(월별)의 왼쪽 블록과 같은 구성.
         묶음 규칙은 다른 화면과 같은 _ohDcGrp(오산센터 = 왜관·김해·광주·제주·오산). */
    if(_sgDcChart){ _sgDcChart.destroy(); _sgDcChart=null; }
    if(_sgTab==='m'){
      var dm={}, dOrd=[];
      units.forEach(function(u){
        var g=_ohDcGrp(_ohDcOf(u)||'(출고장 미지정)');   /* _ohDcOf 는 dcCd·dcNm 만 본다 — 묶음에도 그 둘이 있다 */
        var e=dm[g]; if(!e){ e=dm[g]={ amt:0, cost:0, n:0 }; dOrd.push(g); }
        e.amt+=u.amt; e.n+=u.n; e.cost+=u.cost;
      });
      dOrd.sort(function(x,y){ return dm[y].amt-dm[x].amt; });   // 매출 큰 곳부터 — 매출 그래프와 같은 정렬
      var dBox=document.getElementById('sgDcCanvas');
      if(dBox && window.Chart){
        _sgDcChart=new Chart(dBox.getContext('2d'), {
          type:'bar', plugins:[lbl],
          data:{ labels:dOrd, datasets:[
            { label:'매입원가', backgroundColor:'#F5A623', data:dOrd.map(function(g){ return Math.round(dm[g].cost); }) },
            { label:'마진',     backgroundColor:'#2E9E4F', data:dOrd.map(function(g){ return Math.round(dm[g].amt-dm[g].cost); }) }
          ]},
          options:{
            responsive:true, maintainAspectRatio:false,
            layout:{ padding:{ top:52 } },
            legend:{ position:'bottom', labels:{ usePointStyle:true, boxWidth:8, padding:14, fontSize:12, fontColor:'#1f2a37', fontStyle:'700' } },
            tooltips:{ mode:'index', intersect:false, callbacks:{
              label:function(ti,d){ return d.datasets[ti.datasetIndex].label+' : '+_cnum(ti.yLabel)+'원'; },
              footer:function(tis){ var c=+tis[0].yLabel||0, mg=(tis[1]?+tis[1].yLabel:0)||0, a2=c+mg;
                return '매출(정산서) : '+_cnum(a2)+'원'+(a2?(' · 마진율 '+(mg/a2*100).toFixed(1)+'%'):''); }
            }},
            scales:{
              xAxes:[{ stacked:true, gridLines:{ display:false, drawBorder:true, color:'#1f2a37' },
                       ticks:{ fontSize:12, fontColor:'#2b3a48', fontStyle:'700', autoSkip:false, maxRotation:40 } }],
              yAxes:[{ stacked:true, display:false, gridLines:{ display:false }, ticks:{ beginAtZero:true } }]
            }
          }
        });
      }
      var dtb=document.getElementById('sgDcTbl');
      if(dtb){
        var dh='<table class="logi-tb"><thead><tr><th>출고장</th><th style="text-align:right">행수</th>'
            +'<th style="text-align:right">매출(정산서)</th><th style="text-align:right">매입원가</th>'
            +'<th style="text-align:right">마진</th><th style="text-align:right">마진율</th>'
            +'<th style="text-align:right">비중</th></tr></thead><tbody>';
        dh+='<tr class="close-total"><td>■ 합계</td><td style="text-align:right">'+nRows.toLocaleString()+'</td>'
          +'<td style="text-align:right">'+_cnum(tA)+'</td><td style="text-align:right">'+_cnum(tC)+'</td>'
          +'<td style="text-align:right">'+_cnum(tA-tC)+'</td><td style="text-align:right">'+(tA?((tA-tC)/tA*100).toFixed(1)+'%':'')+'</td>'
          +'<td style="text-align:right">100%</td></tr>';
        dOrd.forEach(function(g){
          var e=dm[g];
          dh+='<tr><td class="txt-l">'+_cesc(g)+'</td><td style="text-align:right">'+e.n.toLocaleString()+'</td>'
            +'<td style="text-align:right">'+_cnum(e.amt)+'</td><td style="text-align:right">'+_cnum(e.cost)+'</td>'
            +'<td style="text-align:right'+((e.amt-e.cost)<0?';color:#c0392b !important;font-weight:800':'')+'">'+_cnum(e.amt-e.cost)+'</td>'
            +'<td style="text-align:right">'+(e.amt?((e.amt-e.cost)/e.amt*100).toFixed(1)+'%':'—')+'</td>'
            +'<td style="text-align:right">'+(tA?(e.amt/tA*100).toFixed(1)+'%':'0.0%')+'</td></tr>';
        });
        dtb.innerHTML=dh+'</tbody></table>';
      }
    } else {
      var dtb0=document.getElementById('sgDcTbl'); if(dtb0) dtb0.innerHTML='';
    }
  }

/* ══ 좌측 메뉴 접기 · 펼치기 — 2026-08-05 요청 ═══════════════════════════════
     왜 : 상단에 <자주 쓰는 메뉴> 줄이 생겨 자주 보는 화면은 좌측 메뉴 없이도 갈 수 있다.
          그래서 236px(노트북 208px) 짜리 메뉴를 접어 본문을 넓게 쓴다.
     버튼 : <자주 쓰는 메뉴> 줄 맨 앞 #sideFoldBtn <하나>가 접기·펼치기를 겸한다.
            접으나 펴나 자리가 같아야 "메뉴가 사라졌다"가 안 된다.
     보관 : localStorage(브라우저별) — 다음에 들어와도 접어 둔 대로 열린다.
            첫 그림에서 폈다 접히는 깜빡임이 없게, 몸통 클래스는 JSP 의 <body> 첫 줄에서 미리 입힌다.
     ★메뉴는 <폭만> 0 이 된다. DOM 에서 빼면 안 된다 —
       상단 칩(favRun)이 원래 메뉴의 onclick 을 그대로 부르는 구조라 메뉴가 없으면 화면이 안 열린다.
     ★태블릿(폭 ≤1100px)에서는 버튼을 숨긴다(CSS) — 거기서는 이미 메뉴가 화면 밖에 서 있고
       ☰(konetSideToggle)로 꺼내 쓴다. 두 방식이 겹치면 메뉴가 아예 안 나온다. */
var LOGI_FOLD_KEY='konetLogiSideFold';
function logiSideFoldSet(on, save){
  document.body.classList.toggle('logi-side-fold', !!on);
  var b=document.getElementById('sideFoldBtn');
  if(b){
    b.innerHTML = on ? '<span class="fi">☰</span>메뉴 펼치기' : '<span class="fi">◀</span>메뉴 접기';
    b.title = on ? '좌측 메뉴를 다시 펼칩니다' : '좌측 메뉴를 접어 본문을 넓게 씁니다';
  }
  if(save!==false){ try{ localStorage.setItem(LOGI_FOLD_KEY, on?'1':'0'); }catch(e){} }
  /* 본문 폭이 바뀐 것을 iframe 안 화면에도 알린다 — 그래프(canvas)는 스스로 다시 그려야 넓어진 폭을 쓴다.
     CSS 전환(.16s)이 끝난 뒤에 보내야 <바뀐 폭>이 읽힌다. */
  setTimeout(function(){
    try{ window.dispatchEvent(new Event('resize')); }catch(e){}
    document.querySelectorAll('.logi-main iframe').forEach(function(f){
      try{ f.contentWindow.dispatchEvent(new Event('resize')); }catch(e){}
    });
  }, 200);
}
function logiSideFoldToggle(){ logiSideFoldSet(!document.body.classList.contains('logi-side-fold')); }
function logiSideFoldInit(){
  var on=false; try{ on = localStorage.getItem(LOGI_FOLD_KEY)==='1'; }catch(e){}
  logiSideFoldSet(on, false);        // 저장은 하지 않는다 — 읽어서 그대로 입히는 것뿐
}
if(document.readyState==='loading') document.addEventListener('DOMContentLoaded', logiSideFoldInit);
else logiSideFoldInit();

/* ============================================================================
   자동 로그아웃 · 재배포 감지 (2026-09-19 「프로그램 사용 안 하면 로그아웃 · 재배포했는데 세션이 안 끊겨 오작동」)
   ① 미사용 30분 = 자동 로그아웃 — 마지막 손놀림(마우스·키·휠·터치, iframe 안까지)에서 30분이 지나면
      /user/loginOutAct.do 로 보낸다(세션 무효화 → 로그인 화면). 29분에 빨간 예고줄 — 아무거나 움직이면 유지.
      ★서버 세션(톰캣 기본 30분)은 아래 ②의 확인 호출이 계속 살려 두므로, 미사용 판정은 <화면의 손놀림>으로만 한다.
   ② 재배포·재기동 감지 — /user/sessionChk.do 의 boot(서버가 뜰 때마다 새로 만드는 식별자)가 처음 본 값과
      달라지거나 login=N(세션이 서버에서 사라짐)이면 그 자리에서 로그아웃 → 로그인 화면.
      «죽은 세션·옛 화면으로 계속 두드리다 생기는 오작동»(재고조정 REG_USER NULL 사고 등)을 끊는 장치다.
      확인 시점 = 5분마다 + 창에 다시 포커스가 올 때(자리 비웠다 돌아온 그 순간이 가장 위험하다).
      ⚠fetch 실패(재기동 중 네트워크 오류·옛 서버 404)는 로그아웃하지 않는다 — 다음 확인에서 새 boot 로 잡힌다.
   ★셸(logistics_demo2)에서만 돈다(.logi-wrap 판정) — demo1 등 iframe 문서가 이 파일을 실어도 감시는 셸 하나뿐.
   ========================================================================== */
var KONET_IDLE_MIN = 30;   /* 미사용 자동 로그아웃(분) — 바꾸려면 이 값 하나 */
var _kIdleLast = Date.now(), _kBoot = '', _kSesBusy = false, _kIdleWarned = false;
function _kAct(){
  _kIdleLast = Date.now();
  if(_kIdleWarned){ _kIdleWarned = false; var w = document.getElementById('kIdleWarn'); if(w && w.parentNode) w.parentNode.removeChild(w); }
}
function _kBindDoc(doc){
  try{
    if(!doc || doc.__kIdleBound) return; doc.__kIdleBound = true;
    ['mousedown','keydown','wheel','touchstart'].forEach(function(ev){ doc.addEventListener(ev, _kAct, true); });
  }catch(e){}
}
function _kOut(){ try{ location.replace(KONET_CTX + '/user/loginOutAct.do'); }catch(e){ location.href = KONET_CTX + '/user/loginOutAct.do'; } }
function _kIdleWarnShow(){
  if(_kIdleWarned) return; _kIdleWarned = true;
  var d = document.createElement('div'); d.id = 'kIdleWarn';
  d.style.cssText = 'position:fixed;left:50%;top:14px;transform:translateX(-50%);z-index:2147483000;background:#c0392b;color:#fff;font-weight:800;font-size:14px;padding:10px 18px;border-radius:9px;box-shadow:0 6px 20px rgba(0,0,0,.3)';
  d.textContent = '⏰ 1분 뒤 자동 로그아웃됩니다 — 계속 쓰시려면 마우스나 키보드를 움직여 주세요';
  document.body.appendChild(d);
}
function konetSesChk(){
  if(_kSesBusy) return; _kSesBusy = true;
  fetch(KONET_CTX + '/user/sessionChk.do', { method:'POST', credentials:'same-origin', cache:'no-store' })
    .then(function(r){ if(!r.ok) throw 0; return r.json(); })
    .then(function(j){
      _kSesBusy = false;
      /* ⚠서버(Jackson)가 String 응답을 한 번 더 JSON 문자열로 감싼다(2026-09-19 재기동 뒤 실측 — "{\"boot\"…}") — 문자열이면 한 겹 더 푼다.
         안 풀면 j.login 이 undefined 라 로그인 4초 뒤 무조건 로그아웃되는 사고가 난다. 못 푸는 응답은 판단 보류. */
      if(typeof j === 'string'){ try{ j = JSON.parse(j); }catch(e){ j = null; } }
      if(!j || typeof j !== 'object') return;
      if(j.login !== 'Y'){ _kOut(); return; }                 /* 세션이 서버에서 사라짐(재기동·타임아웃) — 죽은 화면으로 못 두드리게 */
      if(!_kBoot){ _kBoot = j.boot || ''; return; }           /* 처음 본 boot 를 기억 */
      if(j.boot && j.boot !== _kBoot) _kOut();                /* 재배포·재기동됨 — 새 화면·새 로그인으로 */
    })
    .catch(function(){ _kSesBusy = false; });                 /* 판단 보류 — 재기동 중일 수 있다 */
}
(function(){
  var init = function(){
    if(!document.querySelector('.logi-wrap')) return;         /* 셸에서만 */
    _kBindDoc(document);
    setInterval(function(){                                   /* 30초마다 : 새로 뜬 iframe 에 손놀림 감지 걸기 + 미사용 판정 */
      var fs2 = document.querySelectorAll('iframe');
      for(var i = 0; i < fs2.length; i++){ try{ _kBindDoc(fs2[i].contentDocument); }catch(e){} }
      var idle = Date.now() - _kIdleLast;
      if(idle >= KONET_IDLE_MIN * 60000) _kOut();
      else if(idle >= (KONET_IDLE_MIN - 1) * 60000) _kIdleWarnShow();
    }, 30000);
    setInterval(konetSesChk, 5 * 60000);
    window.addEventListener('focus', konetSesChk);
    document.addEventListener('visibilitychange', function(){ if(!document.hidden) konetSesChk(); });
    setTimeout(konetSesChk, 4000);                            /* 뜬 직후 boot 값 확보 */
  };
  if(document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();

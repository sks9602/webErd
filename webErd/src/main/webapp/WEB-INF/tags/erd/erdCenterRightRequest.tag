<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>
	
                           {   xtype : 'gridpanel',
                               region: 'center',
                               columnLines: true,
                               title : '요청목록',
                               <tagErd:store type="store" id="requestListStore" idProperty="ENTITY_ID" url="/entity/request/list.do" rootProperty="data" expanded="true" params=""  autoLoad="false">
                                    // fields: store.tag로 이동
                               </tagErd:store>
                               columns: [
                                   { xtype: 'rownumberer'},
                                   { header: '<div style="text-align:center;width:100%;">요청구분</div>', dataIndex: 'ENTITY_REQ_DCD_NM', minWidth : 50, },
                                   { header: '<div style="text-align:center;width:100%;">대상 테이블 논리 명</div>', dataIndex: 'TABL_NM', flex: 1, minWidth : 100,
                                       renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                           var link = new Array();
                                           link.push('<span class="link" id="entity_'+ record.data.ENTITY_NM +'">'+ record.data.TABL_NM +'</span>');
                            
                                           return link.join(' ');
                                       },
                                   },
                                   { header: '<div style="text-align:center;width:100%;">대상 테이블 물리 명</div>', dataIndex: 'ENTITY_NM', flex: 1, minWidth : 120, },
                                   { header: '<div style="text-align:center;width:100%;">신청자</div>', align:'center',  dataIndex: 'APLY_USR_NM', width:65, },
                                   { header: '<div style="text-align:center;width:100%;">신청일자</div>', align:'center',  dataIndex: 'APLY_DT_FMT', width:105, },
                                   { header: '<div style="text-align:center;width:100%;">처리상태</div>', align:'center',  dataIndex: 'TRT_SCD_NM', width:66, 
                                         renderer: function(value, metaData, record) {
                                                       switch (record.get("TRT_SCD")) {
                                                               case 'REQ_TRT_SCD_SAVE': // 저장
                                                                   return "<font color=''>"+value+"</font>";
                                                               case 'REQ_TRT_SCD_APLY': // 신청
                                                                   return "<font color='#6c3483'>"+value+"</font>";
                                                               case 'REQ_TRT_SCD_CNCL': // 신청취소
                                                                   return "<font color=''>"+value+"</font>";
                                                               case 'REQ_TRT_SCD_CHCK': // 검토중
                                                                   return "<font color='orange'>"+value+"</font>";
                                                               case 'REQ_TRT_SCD_RJCT': // 반려
                                                                   return "<font color='red'>"+value+"</font>";
                                                               case 'REQ_TRT_SCD_APRV': // 승인
                                                                   return "<font color='green'>"+value+"</font>";
                                                               case 'REQ_TRT_SCD_RFLT': // 반영완료
                                                                   return "<font color='green'>"+value+"</font>";
                                                               default:
                                                                   return "";
                                                       }
                                                       
                                                   },
                                   
                                   },
                                   { header: '<div style="text-align:center;width:100%;">처리일자</div>', align:'center',  dataIndex: 'TRT_DT_FMT', width:105, },
                               ]
                           },
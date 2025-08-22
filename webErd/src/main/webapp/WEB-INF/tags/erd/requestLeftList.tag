<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

                    {
                        xtype: 'panel',
                        layout: 'border',
                        border : false,
                        // title : '요청목록',
                        items : [
                            {
                                region: 'north',
                                title: '요청 검색조건',
                                height : 50+(24*4),
                                xtype : 'formPanel_ux',
                                collapsible : true,
                                id : 'tableForm',
                                border : false,
                                bbar : ['->',
                                        <tagErd:button type="button" label="검색" iconCls="search" cls="btn_segmentedbutton">
                                            listeners : {
                                                click : function(_this, e, eOpts) { 
                                                    // sendMessage("socket... 검색.........");
                                                    if( this.up('form').getForm().isValid() ) {
                                                        var me = this;  
                                                        var store = Ext.getStore("requestListStore").load({page : 1, limit : 999999 , params: me.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = me.up('form').getForm().getFieldValues(false);
                                                    }
                                                }
                                            }
                                        </tagErd:button>
                                        '|',
                                        <tagErd:button type="button" label="신규 신청" iconCls="search" cls="btn_segmentedbutton">
                                            listeners : {
                                                click : function(_this, e, eOpts) { 
                                                    var form = Ext.getCmp('requestCenterTable_topForm');
                                                    form.reset(true);
                                                    Ext.getStore("columnAplyListStore").removeAll();
                                                    
                                                    Ext.getCmp("REQEUST_ENTITY_ID").setDisabled(false);
                                                    Ext.getCmp("REQEUST_TABL_NM").setDisabled(false);
                                                    Ext.getCmp("REQEUST_ENTITY_NM").setDisabled(false);
                                                    
                                                    for( var i=0 ;i < 4 ; i++ ) {
                                                       Ext.getCmp("UP_ENTITY_ID_" + i).setDisabled(false);
                                                       Ext.getCmp("RELATION_TYPE_" + i).setDisabled(false);
                                                       Ext.getCmp("RELATION_DCD_" + i).setDisabled(false);
                                                    }
                                                }
                                            }
                                        
                                        </tagErd:button>
                                ],
                                items : [
                                    <tagErd:itemText type="textfield_ux" label="테이블" name="ENTITY_NMS" value="" placeholder="';'로 구분하면 다건조회 가능">
                                        listeners : {
                                            'render' : function(cmp) {
                                                cmp.getEl().on('keypress', function(e) {
                                                    if (cmp.value != '' && e.getKey() == e.ENTER) {
                                                        var me = this;
                                                        var store = Ext.getStore("requestListStore").load({page : 1, limit : 999999 , params: cmp.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = cmp.up('form').getForm().getFieldValues(false);
                                                    }
                                                });
                                            },
                                        }
                                    </tagErd:itemText>
                                    <tagErd:itemCheckbox type="checkbox_ux" name="EXACT_YN" boxLabel="정확히 일치하는 테이블만 조회" value="Y" checked="false"></tagErd:itemCheckbox>
							        {
							            xtype: 'fieldcontainer',
							            fieldLabel: '신청기간',
							            labelSeparator : '',
							            layout: 'hbox',
							            height : 23,
							            padding : '1 0 0 0',
							            style : {padding : "0 0 0 1"},
							            labelWidth : 100,
							            defaults: {
							                hideLabel: 'true'
							            },
				                        items: [
				                            {
								                xtype: 'datefield',
								                value: Ext.Date.add(new Date(), Ext.Date.MONTH, -1) ,
                                                name : 'START_YMD',
                                                id : 'START_YMD',
								                width : 90,
                                                dateFormat : 'Ymd',
                                                format : 'Y-m-d',
								                altFormats : 'Ymd|Y/m/d|Y-m-d|y-m-d|md|m-d',
                                                submitFormat: 'Ymd',
								            },
								            {
								                value : ' ~ ',
								                width : 20,
								                height : 20,
								                style : {padding : "0 5 0 5"},
								                xtype : 'displayfield_ux',
								            },
                                            {
                                                xtype: 'datefield',
                                                value: new Date(),
                                                name : 'END_YMD',
                                                id : 'END_YMD',
                                                width : 90,
                                                dateFormat : 'Ymd',
                                                format : 'Y-m-d',
                                                altFormats : 'Ymd|Y/m/d|Y-m-d|y-m-d|md|m-d',
                                                submitFormat: 'Ymd',
                                            },
								        
								        ]
                                    },
                                ]
                           }, 
                           {   xtype : 'gridpanel',
                               region: 'center',
                               columnLines: true,
                               title : '요청목록',
                               <tagErd:store type="store" id="requestListStore" idProperty="ENTITY_ID" url="/entity/request/list.do" rootProperty="data" expanded="true" params="START_YMD : Ext.Date.format(Ext.Date.add(new Date(), Ext.Date.MONTH, -1), 'Ymd'), END_YMD : Ext.Date.format(new Date(), 'Ymd')">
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
                                       listeners : {
                                           click : function(_this, cell, rowIndex, cellIndex, e, record, tr) {
                                                Ext.getStore("columnAplyListStore").load({page : 1, limit : 999999 , params: { 'REQ_SEQ' : record.get("REQ_SEQ")}});
                                                
									            var store = Ext.create('Ext.data.Store', {
									                id : "reqEntityDetailStore",
									                fields: [
														  { name : "PROJECT_ID", type : "string"}
														, { name : "ENTITY_ID", type : "string"}
														, { name : "REQ_SEQ", type : "string"}
														, { name : "ENTITY_REQ_DCD", type : "string"}
														, { name : "TRT_SCD", type : "string"}
														, { name : "ENTITY_TCD", type : "string"}
														, { name : "ENTITY_NM", type : "string"}
														, { name : "TABL_NM", type : "string"}
														, { name : "TABL_DESC", type : "string"}
														, { name : "REQ_MEMO", type : "string"}
														, { name : "TRT_MEMO", type : "string"}
														, { name : "APLY_USR_UID", type : "string"}
														//, { name : "APLY_DT", type :  "date", format : "Y-m-d H:i:s"},
														//, { name : "TRT_DT", type :  "date", format : "Y-m-d H:i:s"},
														, { name : "SUBJECT_ID_1", type : "string"}
														, { name : "SUBJECT_ID_2", type : "string"}
														, { name : "SUBJECT_ID_3", type : "string"}
														, { name : "SUBJECT_ID_4", type : "string"}
														, { name : "TRT_USR_UID", type : "string"}
														, { name : "RELATION_DCD_1", type : "string"}
														, { name : "UP_ENTITY_ID_1", type : "string"}
														, { name : "RELATION_TYPE_1", type : "string"}
														, { name : "RELATION_DCD_2", type : "string"}
														, { name : "UP_ENTITY_ID_2", type : "string"}
														, { name : "RELATION_TYPE_2", type : "string"}
														, { name : "RELATION_DCD_3", type : "string"}
														, { name : "UP_ENTITY_ID_3", type : "string"}
														, { name : "RELATION_TYPE_3", type : "string"}
														, { name : "RELATION_DCD_4", type : "string"}
														, { name : "UP_ENTITY_ID_4", type : "string"}
														, { name : "RELATION_TYPE_4", type : "string"}
                                                        , { name : "VIEW_CLAUSE", type : "string"}
                                                        , { name : "TRT_SCD_NOW", type : "string"}
									                ], 
									                proxy : {
									                    type : 'ajax',
									                    url : '/entity/request/entityInfo.do',
									                    reader : {
									                        type : 'json',
									                        rootProperty : 'data',
									                        totalProperty: 'totalCount' 
									                    },
									                    extraParams: {
									                        
									                    }
									                }
									            });
									            
									            store.load({params: { 'REQ_SEQ' : record.get("REQ_SEQ")} });
									            store.on("load", function(_this, _records, _successful, _eOpts ) {
									                var entityStore = Ext.getCmp("REQEUST_ENTITY_ID").getStore();
									               
									                var form = Ext.getCmp('requestCenterTable_topForm');
                                                    
                                                    var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                                    var columns = grid.getColumns().map(col => col.initialConfig);
                                                   
                                                     // 반영완료
                                                     
                                                     console.log( _records[0].get("TRT_SCD_NOW") );
                                                     
                                                     if( _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_RFLT" ) {
                                                        Ext.getCmp("btn_save").setText("신청정보 반영완료");
                                                     } 
                                                     // 
                                                     else {
                                                         Ext.getCmp("btn_save").setText("신청정보 저장");
                                                     }
                                                     
                                                     console.log( ">> ", Ext.getCmp("btn_save").getText() ); 
                                                     
                                                    if( _records[0].get("TRT_SCD_NOW")== "REQ_TRT_SCD_RFLT" ) {
                                                        Ext.getCmp("btn_addColumnByRelation").setDisabled(true);
                                                        Ext.getCmp("btn_tableColumnPopup").setDisabled(true);
                                                        Ext.getCmp("btn_tableColumnAdd").setDisabled(true);
                                                        Ext.getCmp("btn_tableColumnDelete").setDisabled(true);
                                                        Ext.getCmp("btn_tableColumnChangeColor").setDisabled(true);
                                                        Ext.getCmp("btn_save").setDisabled(true);
                                                        
                                                        Ext.getStore("store_REQUEST_TRT_SCD").clearFilter();
                                                        Ext.getCmp("REQUEST_TRT_SCD").setDisabled(true);
                                                        
                                                        
                                                    } else {      
                                                        var storeRequestTrtScd = Ext.getStore("store_REQUEST_TRT_SCD");
                                                        
                                                        storeRequestTrtScd.clearFilter();
                                                        
                                                        storeRequestTrtScd.filterBy(function(storeRecord) { 
                                                            <c:choose>
                                                                <c:when test="${sessionScope._sessionVO.auth == 'MODELER' || sessionScope._sessionVO.auth == 'MANAGER'}">
			                                                        Ext.getCmp("btn_addColumnByRelation").setDisabled(false);
			                                                        Ext.getCmp("btn_tableColumnPopup").setDisabled(false);
			                                                        Ext.getCmp("btn_tableColumnAdd").setDisabled(false);
			                                                        Ext.getCmp("btn_tableColumnDelete").setDisabled(false);
			                                                        Ext.getCmp("btn_tableColumnChangeColor").setDisabled(false);
			                                                        Ext.getCmp("btn_save").setDisabled(false);
			                                                        
			                                                        Ext.getCmp("REQUEST_TRT_SCD").setDisabled(false);

                                                                    // Ext.getCmp("btn_save").setText("신청정보 저장");
                                                                    
                                                                    // 저장
                                                                    if( _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_SAVE" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_SAVE" || storeRecord.get("CD") == "REQ_TRT_SCD_APLY" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    } 
                                                                    // 신청
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_APLY" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_APLY" || storeRecord.get("CD") == "REQ_TRT_SCD_RJCT" || storeRecord.get("CD") == "REQ_TRT_SCD_APRV" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    } 
                                                                    // 신청취소
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_CNCL" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_SAVE" || storeRecord.get("CD") == "REQ_TRT_SCD_APLY" || storeRecord.get("CD") == "REQ_TRT_SCD_CNCL" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    } 
                                                                    // 검토중
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_CHCK" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_CHCK" || storeRecord.get("CD") == "REQ_TRT_SCD_RJCT" || storeRecord.get("CD") == "REQ_TRT_SCD_APRV" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                    // 반려
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_RJCT" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_CHCK" || storeRecord.get("CD") == "REQ_TRT_SCD_RJCT" || storeRecord.get("CD") == "REQ_TRT_SCD_APRV" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                    // 승인
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_APRV" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_CHCK" || storeRecord.get("CD") == "REQ_TRT_SCD_RJCT" || storeRecord.get("CD") == "REQ_TRT_SCD_APRV"  || storeRecord.get("CD") == "REQ_TRT_SCD_RFLT" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                    // 반영
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_RFLT" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_RFLT" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                    // 기타
                                                                    else {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_SAVE" || storeRecord.get("CD") == "REQ_TRT_SCD_APLY") {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                </c:when>
                                                                <c:otherwise>
                                                                    Ext.getCmp("btn_addColumnByRelation").setDisabled('${sessionScope._sessionVO.usrUid}' != _records[0].get("APLY_USR_UID"));
                                                                    Ext.getCmp("btn_tableColumnPopup").setDisabled('${sessionScope._sessionVO.usrUid}' != _records[0].get("APLY_USR_UID"));
                                                                    Ext.getCmp("btn_tableColumnAdd").setDisabled('${sessionScope._sessionVO.usrUid}' != _records[0].get("APLY_USR_UID"));
                                                                    Ext.getCmp("btn_tableColumnDelete").setDisabled('${sessionScope._sessionVO.usrUid}' != _records[0].get("APLY_USR_UID"));
                                                                    Ext.getCmp("btn_tableColumnChangeColor").setDisabled('${sessionScope._sessionVO.usrUid}' != _records[0].get("APLY_USR_UID"));
                                                                    Ext.getCmp("btn_save").setDisabled('${sessionScope._sessionVO.usrUid}' != _records[0].get("APLY_USR_UID"));
                                                                    
                                                                    Ext.getCmp("REQUEST_TRT_SCD").setDisabled('${sessionScope._sessionVO.usrUid}' != _records[0].get("APLY_USR_UID"));

                                                                    // 저장
                                                                    if( _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_SAVE" ) {
                                                                        if( storeRecord.get("CD") ==  _records[0].get("TRT_SCD_NOW")  || storeRecord.get("CD") == "REQ_TRT_SCD_APLY") {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    } 
                                                                    // 신청
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_APLY" ) {
                                                                        console.log( _records[0].get("TRT_SCD_NOW"), "-", storeRecord.get("CD") )
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_CNCL") {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    } 
                                                                    // 신청취소
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_CNCL" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_SAVE" || storeRecord.get("CD") == "REQ_TRT_SCD_APLY" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    } 
                                                                    // 검토중
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_CHCK" ) {
                                                                        return false;
                                                                    }
                                                                    // 반려
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_RJCT" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_SAVE" || storeRecord.get("CD") == "REQ_TRT_SCD_APLY" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                    // 승인
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_APRV" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_APRV" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                    // 반영완료
                                                                    else if(  _records[0].get("TRT_SCD_NOW") == "REQ_TRT_SCD_RFLT" ) {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_RFLT" ) {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                    // 기타
                                                                    else {
                                                                        if( storeRecord.get("CD") == "REQ_TRT_SCD_SAVE" || storeRecord.get("CD") == "REQ_TRT_SCD_APLY") {
                                                                            return true;
                                                                        } else {
                                                                            return false;
                                                                        }
                                                                    }
                                                                </c:otherwise>
                                                            </c:choose >
                                                            
                                                        });
                                                        
                                                    }
                                                    
                                                    
                                                    form.loadRecord(_records[0]);
                                                    
                                                    if( _records[0].get("TRT_SCD_NOW") === "" || _records[0].get("TRT_SCD_NOW") === "REQ_TRT_SCD_SAVE" ) {
                                                        columns = columns.filter(col => (col.xtype != 'checkcolumn' && col.isCheckerHd != true &&  col.dataIndex !== "TRT_TCD" && col.dataIndex !== "TRT_MEMO" ) );
                                                        
                                                        grid.reconfigure(grid.getStore(), columns);
						                            
						                            } else {
							                            
							                            // columns.forEach(col=> console.log(col) );
							                            // 컬럼 삭제
							                            columns = columns.filter(col => (col.xtype != 'checkcolumn' && col.isCheckerHd != true && col.dataIndex !== "TRT_TCD" && col.dataIndex !== "TRT_MEMO") );
							                            grid.reconfigure(grid.getStore(), columns);
							                            
							                            /* 컬럼 추가 */
							                            columns.push({ text: '검토결과', header: '<div style="text-align:center;width:100%;"><div class="grid-header-combogrid"></div>검토결과</div>', dataIndex: 'TRT_TCD', width : 80,  menuDisabled : true,  resizable : false, 
								                            getEditor: function(record){
								                                if( record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT" || record.get("REQ_DCD") == "DEL" ) {
								                                    return Ext.create('Ext.grid.CellEditor', {
								                                                field : {
								                                                    xtype: 'combobox',
								                                                    forceSelection: true,
								                                                    editable: false,
								                                                    triggerAction: 'all',
								                                                    allowBlank: false,
								                                                    valueField: 'CD',
								                                                    displayField: 'NM',
								                                                    store: Ext.create('Ext.data.Store', {
								                                                        fields: ['NM', 'CD'],
								                                                        data: [{
                                                                                            NM: '-선택-',
                                                                                            CD: ''
                                                                                        },{
								                                                            NM: '확인완료',
								                                                            CD: 'CFRM'
								                                                        }, {
                                                                                            NM: '수정반영',
                                                                                            CD: 'RFLT'
                                                                                        }, {
                                                                                            NM: '수정요청',
                                                                                            CD: 'RJCT'
                                                                                        }]
								                                                    })
								                                                }
								                                    
								                                    
								                                            });
								                                  } else {
								                                    return false;
								                                  }
								
								                            },
								                            renderer: function(value, metaData, record) {
								                                if( record.get("REQ_DCD") == "UPD" ) {
								                                    return "";
								                                } else {
									                                switch (value) {
	                                                                    case 'CFRM':
	                                                                        return "확인완료";
	                                                                    case 'RFLT':
	                                                                        return "수정반영";
									                                    case 'RJCT':
									                                        return "수정요청";
									                                    default:
									                                        return "";
									                                }
									                            }
								                            },
								                        });
	                        
							                            columns.push({ text: '처리비고',  header: '<div style="text-align:center;width:100%;"><div class="grid-header-textarea"></div>처리비고</div>',dataIndex: 'TRT_MEMO', flex: 1, minWidth :100, width : 100, visible : false, sort : false, cellWrap: true, 
							                                getEditor: function(record){
							                                    if( record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT" ) {
							                                        return Ext.create('Ext.grid.CellEditor', {
							                                                               field : {
							                                                                            xtype: 'textarea', // 'htmleditor',
							                                                                            grow : true,
							                                                                            enableColors: true,
							                                                                            enableAlignments: false
							                                                                       }
							                                                          });
							                                    } else {
							                                        return false;
							                                    }
							                                },
							                            });
							                          
							                            grid.reconfigure(grid.getStore(), columns);
                                                  }

                                                   /*
									               entityStore.load({});
									               entityStore.on("load", function() {
									                   
									               });
									               */
                                                   // Ext.getCmp("REQEUST_ENTITY_ID").setValue(_records[0].get("ENTITY_ID"));
									            });
									            
                                            }
                                       }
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
                           }
                         ]
                      },
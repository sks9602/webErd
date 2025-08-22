<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>

                {   xtype : 'gridpanel',
                    region: 'center',
                    columnLines: true,
                    //enableDragDrop: true,
                    enableLocking:true,
                    selType: 'checkboxmodel',
                    height : Ext.getBody().getViewSize().height - (53+(23*3))-32,
                    id : 'centerRightTableColumn_gridpanel',
                    selModel: {
                        checkOnly: false,
                        injectCheckbox: 0,
                        mode: 'MULTI',
				        listeners: {
				            
				            deselect : function( selModel, record, index, eOpts ) {
				                if( record.get("REQ_DCD") == "UPD_NEXT" || record.get("REQ_DCD") == "UPD" || record.get("REQ_DCD") == "UPD_REL" || record.get("REQ_DCD") == "UPD_REL_NEXT") {
				                    var relatedRecords = Ext.getStore("columnAplyListStore").query('COLMN_ID', record.get('COLMN_ID'));
                                    
                                    relatedRecords.each(function(relatedRecord) {
                                        if (selModel.isSelected(relatedRecord)) { // record.get('id')!= relatedRecord.get('id') && 
                                            selModel.deselect(relatedRecord, true); // 관련된 record 선택
                                        }
                                    });
                                }
				            }, 
                            beforeselect : function( selModel, record, index, eOpts ) {
                                if( record.get("REQ_DCD") == "UPD_NEXT" || record.get("REQ_DCD") == "UPD_REL_NEXT" ) {
                                    
                                    var relatedRecord = Ext.getStore("columnAplyListStore").getAt(index-1);
                                    
                                    selModel.select(relatedRecord, true); // 관련된 record 선택
                                 }
                            },
				            select : function( selModel, record, index, eOpts ) {
				                if( record.get("REQ_DCD") == "UPD" || record.get("REQ_DCD") == "UPD_REL" ) {
				                    var relatedRecord = Ext.getStore("columnAplyListStore").getAt(index+1);
				                    
				                    selModel.select(relatedRecord, true); // 관련된 record 선택
				                }
				                /*
                                if( record.get("REQ_DCD") == "UPD_NEXT" || record.get("REQ_DCD") == "UPD") {
                                    var relatedRecords = Ext.getStore("columnAplyListStore").query('COLMN_ID', record.get('COLMN_ID'));
                                    
                                    relatedRecords.each(function(relatedRecord) {
                                        if (!selModel.isSelected(relatedRecord)) {  // record.get('id')!= relatedRecord.get('id') && 
                                            selModel.select(relatedRecord, true); // 관련된 record 선택
                                        }
                                    });
                                 }
                                 */
				            },
				        }
                    },
                    plugins: {
                        cellediting: {
                            editing : true,
                            clicksToEdit: 1
                        }
                    },
                    // scrollable:true,
                    title: '컬럼목록',
                    <tagErd:store type="store" id="columnAplyListStore" idProperty="COLMN_ID" url="/entity/request/columnList.do" rootProperty="data" expanded="false" params="PROJECT_ID : 'PROJECT', ENTITY_ID : ''" autoLoad="true">
                      // fields: store.tag로 이동
                    </tagErd:store>
                    // reference: 'grid1',
                    tbar : ['->',
                        <tagErd:button type="button" label="관계 컬럼 추가" iconCls="search" cls="btn_segmentedbutton" id="btn_addColumnByRelation">
                            listeners : {
                                click : function(_this, e, eOpts) { 

                                    var erdRequestVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
                                    if( !erdRequestVal || erdRequestVal == 'ENTITY_DROP' ) {
                                        Ext.Msg.alert('안내', '요청구분이 선택되지 않았거나, 테이블삭제일 경우에는 컬럼 추가 할 수 없습니다.', function() {
                                        
                                        });
                                        return;
                                    }

                                    var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                    
                                    var idx = -1;
                                    do {
                                        idx = grid.getStore().find ( "REQ_DCD", "INS_REL");
                                        
                                        if( idx >= 0) {
                                            var record = grid.getStore().getAt(idx);
                                            grid.getStore().removeAt(idx);
                                        }
                                    }while(idx >= 0);
                                    
                                    idx = -1;
                                    do {
                                        idx = grid.getStore().find ( "REQ_DCD", "UPD_REL");
                                        
                                        if( idx >= 0) {
                                            grid.getStore().removeAt ( idx );
                                        }
                                    }while(idx  >= 0 );
                                    
                                    idx = -1;
                                    do {
                                        idx = grid.getStore().find ( "REQ_DCD", "DEL_REL");

                                        if( idx >= 0) {
                                            grid.getStore().removeAt ( idx );
                                        }
                                    }while(idx  >= 0 );
                                    
                                    var store = Ext.getStore("relationColumnListStore");
                                    store.load({page : 1, limit : 999999 , params: Ext.getCmp("requestCenterTable_topForm").getValues(false, false, false, false)});
                                    store.on("load", function(_this, _records, _successful, _eOpts ) {
                                        var records = new Array();
                                        
                                        var _store = Ext.getStore("columnAplyListStore");
                                        
                                        for( var i=0; i < _records.length; i++ ) {
		                                    var idx = _store.find("COLMN_NM", _records[i].get("COLMN_NM")) ;
		                                    
		                                    if( idx >= 0 ) {
		                                          var record = _store.getAt(idx);
		                                          
                                                  record.set("FK_ENTITY_ID", _records[i].get("FK_ENTITY_ID"));
                                                  record.set("FK_ENTITY_ID", _records[i].get("FK_ENTITY_ID"));
                                                  record.set("FK_COLMN_ID", _records[i].get("FK_COLMN_ID"));
                                                  record.set("FK_COLMN_NM", _records[i].get("FK_COLMN_NM"));
                                                  record.set("PK_YN", _records[i].get("PK_YN"));
                                                  record.set("PK_YN_BOOL", _records[i].get("PK_YN_BOOL"));
		                                    }else {
			                                    var entity_id = Ext.getCmp('REQEUST_ENTITY_ID').getValue();
			                                    
			                                    var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
			                                    var selectedRecord = grid.getSelectionModel().getSelection()[0];
			                                    
			                                    var row = _store.getTotalCount();
			                                    
			                                    
			                                    if( _records[i].get("RELATION_DCD") == "ADD" ) {
			                                       //var record = store.add(_records[i]);
			                                       //record[record.length-1].set("REQ_DCD", "INS_REL");   
			                                         
			                                       _records[i].set("REQ_DCD", "INS_REL");     
			                                       records.push( _records[i]);
		                                        } else if( _records[i].get("RELATION_DCD") == "DEL") {
                                                   _records[i].set("REQ_DCD", "DEL_REL");     
                                                   records.push( _records[i]);
		                                        
		                                        } else if( _records[i].get("RELATION_DCD") == "UPD" ) {
		                                           var cloneRecord = _records[i].clone();
		                                           
		                                           _records[i].set("REQ_DCD", "UPD_REL");
		                                           records.push( _records[i]);
		                                           
		                                           cloneRecord.id = _records[i].id+"_1";
		                                           cloneRecord.set("REQ_DCD", "UPD_REL_NEXT");
		                                           cloneRecord.set("PK_YN", _records[i].get("PK_UPD_YN"));

                                                   records.push( cloneRecord);
		                                        }
		                                     }
                                        }
                                        
                                        _store.insert(0, records);
                                    });
                                }
                            },
                        </tagErd:button>
                        <tagErd:button type="button" label="수정/삭제 컬럼 선택" iconCls="search" cls="btn_segmentedbutton" id="btn_tableColumnPopup">
                            listeners : {
                                click : function(_this, e, eOpts) { 
                                     var reqVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue(); 
                                     var val = Ext.getCmp("REQEUST_ENTITY_ID").getValue();
                                     
                                     if( !reqVal || !val ) {
                                        var msg = '';
                                        if(!reqVal && !val ) {
                                            msg = '요청구분, 대상 테이블을 선택하세요';
                                        } else if(!reqVal && val ) {
                                            msg = '요청구분을 선택하세요';
                                        } else if(reqVal && !val ) {
                                            msg = '대상 테이블을 선택하세요';
                                        }
                                        
                                        Ext.Msg.alert('안내', msg, function() {
                                        
	                                        if(!reqVal && !val ) {
	                                            Ext.getCmp("REQEUST_ERD_REQUEST").focus();
	                                        } else if(!reqVal && val ) {
                                                Ext.getCmp("REQEUST_ENTITY_ID").focus();
	                                        } else if(reqVal && !val ) {
                                                Ext.getCmp("REQEUST_ERD_REQUEST").focus();
	                                        }
                                        });
                                        return ;
                                     }
                                     if( val ) {
                                          ErdAppFunction.loadTableInfoForMakeQuery("btn_tableColumnPopup");
                                     }
                                }
                            },
                        </tagErd:button>
                        <tagErd:button type="splitbutton" label="컬럼 추가" iconCls="search" cls="btn_segmentedbutton" id="btn_tableColumnAdd">
                            disabled : false ,
                            listeners : {
                                click : function(_this, e, eOpts) { 
                                    var erdRequestVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
                                    if( !erdRequestVal || erdRequestVal == 'ENTITY_DROP' ) {
                                        Ext.Msg.alert('안내', '요청구분이 선택되지 않았거나, 테이블삭제일 경우에는 컬럼 추가 할 수 없습니다.', function() {
                                        
                                        });
                                        return;
                                    }
                                    
                                    var store = Ext.getStore("columnAplyListStore");
                                    var entity_id = Ext.getCmp('REQEUST_ENTITY_ID').getValue();
                                    
                                    var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                    var selectedRecord = grid.getSelectionModel().getSelection()[0];
                                    
                                    var row = store.getTotalCount();
                                    
                                    // store.insert(row+1, {"REQ_DCD" : "INS", "ENTITY_ID": entity_id, "COLMN_NM" : "", "USE_YN" : "Y", "DML_TCD" : "DML_TCD_C", "DML_TCD_NM" : "추가", "DML_DT_FMT" : "" });
                                    var record = store.add({"REQ_DCD" : "", "ENTITY_ID": entity_id, "COLMN_NM" : "", "USE_YN" : "Y", "DML_TCD" : "DML_TCD_C", "DML_TCD_NM" : "추가", "DML_DT_FMT" : "" });
                                    record[record.length-1].set("REQ_DCD", "INS");
                                }
                            },
                            menu: {
                                plain: true,
                                items: [ 
                                        {text: '3건 추가', id : 'erdCenterRightColumn_addColumn3',
                                            disabled : false ,
                                            handler : function(_this, ev) {
                                                 var erdRequestVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
			                                     if( !erdRequestVal || erdRequestVal == 'ENTITY_DROP' ) {
			                                         Ext.Msg.alert('안내', '요청구분이 선택되지 않았거나, 테이블삭제일 경우에는 컬럼 추가 할 수 없습니다.', function() {
			                                        
			                                         });
			                                         return;
			                                     }
                                                 // console.log( Ext.getCmp("centerRightTableColumn_gridpanel").getSelection() );
                                                 var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                                 var selectedRecord = grid.getSelectionModel().getSelection()[0];
                                                 
                                                 var store = Ext.getStore("columnAplyListStore");
                                                 var row = store.getTotalCount();
                                                 
                                                 var entity_id = Ext.getCmp('REQEUST_ENTITY_ID').getValue();
                                                 for(var i=0; i < 3 ; i++){
                                                     var record = store.add({"REQ_DCD" : "", "ENTITY_ID": entity_id, "COLMN_NM" : "", "USE_YN" : "Y", "DML_TCD" : "DML_TCD_C", "DML_TCD_NM" : "추가", "DML_DT_FMT" : "" });
                                                     record[record.length-1].set("REQ_DCD", "INS");
                                                 }
                                            }
                                        },
                                        {text: '5건 추가', id : 'erdCenterRightColumn_addColumn5',
                                            disabled : false ,
                                            handler : function(_this, ev) {
                                                 var erdRequestVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
                                                 if( !erdRequestVal || erdRequestVal == 'ENTITY_DROP' ) {
                                                     Ext.Msg.alert('안내', '요청구분이 선택되지 않았거나, 테이블삭제일 경우에는 컬럼 추가 할 수 없습니다.', function() {
                                                    
                                                     });
                                                     return;
                                                 }
                                                 var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                                 var selectedRecord = grid.getSelectionModel().getSelection()[0];
                                                 
                                                 var store = Ext.getStore("columnAplyListStore");
                                                 var row = store.getTotalCount();
                                                 
                                                 var entity_id = Ext.getCmp('REQEUST_ENTITY_ID').getValue();
                                                 for(var i=0; i < 5 ; i++){
                                                     var record = store.add({"REQ_DCD" : "", "ENTITY_ID": entity_id, "COLMN_NM" : "", "USE_YN" : "Y", "DML_TCD" : "DML_TCD_C", "DML_TCD_NM" : "추가", "DML_DT_FMT" : "" });
                                                     record[record.length-1].set("REQ_DCD", "INS");
                                                 }
                                            }
                                        },
                                        {text: '10건 추가', id : 'erdCenterRightColumn_addColumn10',
                                            disabled : false ,
                                            handler : function(_this, ev) {
                                                 var erdRequestVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
                                                 if( !erdRequestVal || erdRequestVal == 'ENTITY_DROP' ) {
                                                     Ext.Msg.alert('안내', '요청구분이 선택되지 않았거나, 테이블삭제일 경우에는 컬럼 추가 할 수 없습니다.', function() {
                                                    
                                                     });
                                                     return;
                                                 }
                                                 var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                                 var selectedRecord = grid.getSelectionModel().getSelection()[0];
                                                 
                                                 var store = Ext.getStore("columnAplyListStore");
                                                 var row = store.getTotalCount();
                                                 
                                                 var entity_id = Ext.getCmp('REQEUST_ENTITY_ID').getValue();
                                                 for(var i=0; i < 10 ; i++){
                                                     var record = store.add({"REQ_DCD" : "", "ENTITY_ID": entity_id, "COLMN_NM" : "", "USE_YN" : "Y", "DML_TCD" : "DML_TCD_C", "DML_TCD_NM" : "추가", "DML_DT_FMT" : "" });
                                                     record[record.length-1].set("REQ_DCD", "INS");
                                                 }
                                            }
                                        },
                                        {text: '다건 추가', id : 'erdCenterRightColumn_addColumnMulti',
                                            disabled : false ,
                                            handler : function(_this, ev) {
                                                                
                                                 var erdRequestVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
                                                 if( !erdRequestVal || erdRequestVal == 'ENTITY_DROP' ) {
                                                     Ext.Msg.alert('안내', '요청구분이 선택되지 않았거나, 테이블삭제일 경우에는 컬럼 추가 할 수 없습니다.', function() {
                                                    
                                                     });
                                                     return;
                                                 }
                                                /*
                                                console.log( arguments );
                                                
                                                Ext.MessageBox.show({
                                                   title: 'Please wait',
                                                   msg: 'File Uploading...',
                                                   animateTarget: _this,
                                                   prompt: { xtype: 'numberfield', }
                                                })
                                                */
                                                Ext.MessageBox.prompt('입력', '추가 할 컬럼 수(숫자만입력, 1~15사이 숫자):', function(btn, text) {
                                                        var rowCnt = text.replace(/[^0-9]/g,'');
                                                        
                                                        if( btn == 'ok') {
                                                            if( rowCnt > 15 || rowCnt < 1) {
                                                                Ext.MessageBox.alert('알림', '숫자는 1~15사이의 숫자를 입력하세요.')
                                                            } else {
                                                                 var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                                                 var selectedRecord = grid.getSelectionModel().getSelection()[0];
                                                                 
                                                                 var store = Ext.getStore("columnAplyListStore");
                                                                 var row = store.getTotalCount()-1;
                                                                 var entity_id = Ext.getCmp('REQEUST_ENTITY_ID').getValue();
                                                                
                                                                 for(var i=0; i < rowCnt ; i++){
                                                                     store.insert(row+i+1, {"REQ_DCD" : "INS", "ENTITY_ID": entity_id, "COLMN_NM" : "", "USE_YN" : "Y", "DML_TCD" : "DML_TCD_C", "DML_TCD_NM" : "추가", "DML_DT_FMT" : "" });
                                                                 }
                                                            }
                                                        }
                                                    }, this, false, '10', {
                                                        prompt : { xtype: 'numberfield',
                                                                   minValue: 0, 
                                                                   maxValue: 100 
                                                                 }
                                                    }
                                                );
                                                
                                            }
                                        },
                                        {text: '공통컬럼 추가', id : 'erdCenterRightColumn_addColumnCommon',
                                            disabled : false ,
                                            handler : function(_this, ev) {
                                                 var erdRequestVal = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
                                                 if( !erdRequestVal || erdRequestVal == 'ENTITY_DROP' ) {
                                                     Ext.Msg.alert('안내', '요청구분이 선택되지 않았거나, 테이블삭제일 경우에는 컬럼 추가 할 수 없습니다.', function() {
                                                    
                                                     });
                                                     return;
                                                 }
                                                 
                                                 var store = Ext.getStore("columnAplyListStore");
                                                 var entity_id = Ext.getCmp('CENTER_RIGHT_TABLE_ENTITY_ID').getValue();
                                                 
                                                 var commonColumnListStore = Ext.create('Ext.data.Store', {
                                                        storeId: 'commonColumnListStore',
                                                        idProperty : 'data',
                                                                                      
                                                        fields: [
                                                            
                                                            { name : 'ATTR_NM', type : 'string', format : '' },
                                                            
                                                            { name : 'COLMN_ID', type : 'string', format : '' },
                                                            
                                                            { name : 'COLMN_NM', type : 'string', format : '' },
                                                            
                                                            { name : 'DEFAULT_VAL', type : 'string', format : '' },
                                                            
                                                            { name : 'DOMAIN_DATA_TYPE', type : 'string', format : '' },
                                                            
                                                            { name : 'DATA_TYPE', type : 'string', format : '' },
                                                            
                                                            { name : 'DOMAIN_ID', type : 'string', format : '' },
                                                            
                                                            { name : 'PROJECT_ID', type : 'string', format : '' },
                                                            
                                                            { name : 'USE_YN', type : 'string', format : '' },
                                                            
                                                            { name : 'VERSN', type : 'string', format : '' },
                                                            
                                                        ],
                                                        
                                                        autoLoad:  true ,
                                                        proxy : {
                                                               type : 'ajax',
                                                               url : '/column/data/commonColumnList.do',
                                                               reader : {
                                                                   type : 'json',
                                                                   rootProperty : 'data',
                                                                   totalProperty: 'totalCount' 
                                                               },
                                                               extraParams: {
                                                                   PROJECT_ID : 'PROJECT'
                                                               }
                                                           },
                                                           root: {
                                                                expanded:  true ,
                                                        },
                                                        listeners : {
                                                            load : function( _this, records, successful, operation, eOpts) {
                                                            
				                                                 for( var i=0; i < records.length ; i++) {
				                                                    console.log( records[i] );
				                                                    var row = records.length ;
				                                                    var record = records[i];
				                                                    if( store.find("COLMN_ID", record.get("COLMN_ID")) > 0 ) {
				                                                        continue;
				                                                    }
				                                                    record.set("REQ_DCD", "INS");
				                                                    store.add(record);
				                                                    //store.insert(row+i+1, {"ENTITY_ID": entity_id, "ATTR_NM" : record.get("ATTR_NM"), "COLMN_NM" : record.get("COLMN_NM"), "COLMN_ID" : record.get("COLMN_ID"), "DOMAIN_NM" : record.get("DOMAIN_NM"), "DOMAIN_DATA_TYPE" : record.get("DOMAIN_DATA_TYPE"), "DATA_TYPE" : record.get("DOMAIN_DATA_TYPE"), "DOMAIN_ID" : record.get("DOMAIN_ID"), "DEFAULT_VAL" : record.get("DEFAULT_VAL"), "USE_YN" : "Y", "DML_TCD" : "DML_TCD_C", "DML_TCD_NM" : "추가", "DML_DT_FMT" : "" });
				                                                 }
                                                            }
                                                        
                                                        }
                                                 }); 
                                                 

                                            }
                                        },
                                ],
                                /*
                                listeners: {
                                    click: function (menu, item) {


                                    }
                                }
                                */
                            },
                        </tagErd:button>
                        <tagErd:button type="button" label="컬럼 삭제" iconCls="search" cls="btn_segmentedbutton"  id="btn_tableColumnDelete">
                            disabled : false ,
                            listeners : {
                                click : function(_this, e, eOpts) { 
                                    var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                    var selectedRecords = grid.getSelectionModel().getSelection();
                                   
                                    var isFK = false;
                                    var store = Ext.getStore("columnAplyListStore");

                                    for( var i=0; i < selectedRecords.length; i++) {
                                        if( selectedRecords[i].get("REQ_DCD") == "INS" || selectedRecords[i].get("REQ_DCD") == "DEL") {
                                             grid.getStore().remove(selectedRecords[i]);
                                        } else {
	                                        for( var j=0;j<2;j++) {
	                                            var idx = store.find( "COLMN_ID", selectedRecords[i].get("COLMN_ID"));
	                                            
	                                            if( idx >= 0 ) {
	                                                grid.getStore().remove(store.getAt(idx));
	                                            }
	                                        }
	                                    }
                                    }
                                }
                            },
                        </tagErd:button>
                        <tagErd:button type="button" label="글자색 변경" iconCls="search" cls="btn_segmentedbutton" id="btn_tableColumnChangeColor">
                            disabled : false ,
                            listeners : {
                                click : function(_this, e, eOpts) { 
                                     Ext.create('Ext.menu.ColorPicker', {
                                           listeners : {
                                               select : function ( _this, color, eOpts ) {
                                                   var grid = Ext.getCmp("centerRightTableColumn_gridpanel");
                                                   var selectedRecords = grid.getSelectionModel().getSelection();
                                                   for( var i=0; i < selectedRecords.length; i++) {
                                                       selectedRecords[i].set("COLOR", color);
                                                       /*
                                                        var row = grid.store.indexOf(selectedRecords[i]);
                                                        // console.log( row, selectedRecords[i]);
                                                        grid.getStore().remove(selectedRecords[i]);
                                                        */
                                                   }
                                               }
                                           }
                                                 
                                      }).showAt([_this.getBox().x, _this.getBox().y+_this.getBox().height]);
                                  

                                }
                            }
                        </tagErd:button>
                        '|',
                        <tagErd:button type="button" label="신청정보 저장" cls="btn_segmentedbutton" id="btn_save">
                            listeners : {
                                click : function(_this, e, eOpts) { 
                                    var redRequestCd = Ext.getCmp("REQEUST_ERD_REQUEST").getValue()
                                    var entityId = Ext.getCmp("REQEUST_ENTITY_ID").getValue();
                                    var columnAplyListStore = Ext.getStore("columnAplyListStore");
                                    if( !redRequestCd ) {
                                        Ext.Msg.alert('안내', '요청구분을 선택하세요', function() {
                                            Ext.getCmp("REQEUST_ERD_REQUEST").focus();
                                        });
                                        return;
                                    }

                                    var isInvalid = false;
                                    if( redRequestCd == "COLUMN_MNG"  ) {
                                        if( !entityId ) {
                                            Ext.Msg.alert('안내', '대상 테이블을 선택하세요', function() {
                                                Ext.getCmp("REQEUST_ENTITY_ID").focus();
                                            });
                                            return;
                                        }
                                        if(columnAplyListStore.getCount() == 0 ) {
                                            Ext.Msg.alert('안내', '추가/수정/삭제 신청 할 컬럼을 추가 하세요.', function() {
                                                
                                            });
                                            return;
                                        }
                                    } else if(redRequestCd == "ENTITY_ADD"  ) {
                                        var reqTablNm = Ext.getCmp("REQEUST_TABL_NM").getValue().replace(/\s/ig,'');
                                        var reqEntityNm = Ext.getCmp("REQEUST_ENTITY_NM").getValue().replace(/\s/ig,'');
                                        if( !reqTablNm ) {
                                            Ext.Msg.alert('안내', '수정할 테이블 논리명을 입력하세요.', function() {
                                                Ext.getCmp("REQEUST_TABL_NM").focus();
                                            });
                                            return;
                                        }
                                        if( !reqEntityNm ) {
                                            Ext.Msg.alert('안내', '수정할 테이블 물리명을 입력하세요', function() {
                                                Ext.getCmp("REQEUST_ENTITY_NM").focus();
                                            });
                                            return;
                                        }
                                        if(columnAplyListStore.getCount() == 0 ) {
                                            Ext.Msg.alert('안내', '추가할 컬럼을 추가 하세요.', function() {
                                                
                                            });
                                            return;
                                        }
                                    } else if(redRequestCd == "ENTITY_MOD"  ) {
                                        if( !entityId ) {
                                            Ext.Msg.alert('안내', '대상 테이블을 선택하세요.', function() {
                                                Ext.getCmp("REQEUST_ENTITY_ID").focus();
                                            });
                                            return;
                                        }
                                        var reqTablNm = Ext.getCmp("REQEUST_TABL_NM").getValue().replace(/\s/ig,'');
                                        var reqEntityNm = Ext.getCmp("REQEUST_ENTITY_NM").getValue().replace(/\s/ig,'');
                                        if( !reqTablNm ) {
                                            Ext.Msg.alert('안내', '수정할 테이블 논리명을 입력하세요.', function() {
                                                Ext.getCmp("REQEUST_TABL_NM").focus();
                                            });
                                            return;
                                        }
                                        if( !reqEntityNm ) {
                                            Ext.Msg.alert('안내', '수정할 테이블 물리명을 입력하세요', function() {
                                                Ext.getCmp("REQEUST_ENTITY_NM").focus();
                                            });
                                            return;
                                        }
                                    } else if(redRequestCd == "ENTITY_DROP"  ) {
                                        if( !entityId ) {
                                            Ext.Msg.alert('안내', '대상 테이블을 선택하세요', function() {
                                                Ext.getCmp("REQEUST_ENTITY_ID").focus();
                                            });
                                            return;
                                        }
                                    
                                    } 
                                    // 상태(요청)
                                    var requestTrtScd = Ext.getCmp("REQUEST_TRT_SCD").getValue();
                                    
                                    if( Ext.getCmp("NOW_TRT_SCD_NM").getValue() =="승인" && requestTrtScd == "REQ_TRT_SCD_RFLT" ) {
                                        Ext.getCmp('requestCenterTable_topForm').submit({
                                            msgConfirm : '요청사항을 반영하시겠습니까?<br>* 관계추가/수정에 따른 컬럼은 반영되지 않습니다.<br>* 업무영역/관계변경정보는 ERD에서 처리하시기 바랍니다.',
                                            url: '/entity/request/reflect.do',
                                            success: function(form, action) {
                                                Ext.Msg.alert('성공', action.result.message, function() {
                                                
                                                });
                                            },
                                            failure: function(form, action) {
		                                           switch (action.failureType) {
		                                               case Ext.form.action.Action.CLIENT_INVALID:
		                                                   Ext.Msg.alert(
		                                                       '오류',
		                                                       '입력값을 확인하세요.'
		                                                   );
		                                                   break;
		                                               case Ext.form.action.Action.CONNECT_FAILURE:
		                                                   Ext.Msg.alert('실패', '저장에 실패했습니다.');
		                                                   break;
		                                               case Ext.form.action.Action.SERVER_INVALID:
		                                                  Ext.Msg.alert('실패', action.result.errorMessage);
		                                          }
                                            }
                                        });
                                    } else {
	                                    submitFormGrid('requestCenterTable_topForm', 'centerRightTableColumn_gridpanel', '/entity/request/save.do',  'all'
	                                          , function(response) { // successFn
	                                                var resText = Ext.decode(response.responseText); 
	                                                if( resText.success == true) {
	                                                    Ext.Msg.alert('성공', '요청사항을 저장했습니다.');
	                                                    Ext.getCmp("REQ_SEQ").setValue(resText.REQ_SEQ);
	                                                    
	                                                    var store = Ext.getStore("requestListStore").load({page : 1, limit : 999999 , params: Ext.getCmp("tableForm").getValues(false, false, false, false)}); store.currentPage = 1; store.params = Ext.getCmp("tableForm").getForm().getFieldValues(false);
	                                                    
	                                                    Ext.getStore("columnAplyListStore").reload();
	                                                    /*
	                                                    var columnStore = Ext.getStore("columnAplyListStore");
	                                                    columnStore.each(function(record) { record.commit(); });
	                                                    */
	                                               
	                                               
	                                                } else {
	                                                    Ext.Msg.alert('실패', '요청사항 등록에 실패했습니다.');
	                                                }   
	                                              
	                                          }
	                                          , function() { // failureFn
	                                              Ext.Msg.alert('실패', '요청사항 등록에 실패했습니다.');
	                                          }
	                                    );
	                                }
                                }
                            },
                        </tagErd:button>
                    ],
                    viewConfig: {
                        plugins: {
                            gridviewdragdrop: {
                                containerScroll: true,
                                // copy : true,
                                // allowCopy : true,
                                autoGenId : true,
                                dragText: '\'컬럼수정 전/수정 후\' 사이에는 drop할 수 없습니다.',
                                dragGroup: 'dd-grid-to-grid-group2',
                                dropGroup: 'dd-grid-to-grid-group2',
                                //ddGroup: 'destination1',
                            }
                        },
                        listeners: {
                            beforedrop : function ( node, data, overModel, dropPosition, dropHandlers, eOpts )  {
                                if( overModel && ((overModel.get("REQ_DCD") == "UPD_NEXT" && dropPosition == "before")
                                                   || (overModel.get("REQ_DCD") == "UPD" && dropPosition == "after")) ) {
                                    return false;
                                }
                                
                                for( var i=0; i < data.records.length; i++) {
                                    var dropRec = data.records[i];
                                    /*
                                    dropRec.set("ENTITY_ID", Ext.getCmp("REQEUST_ENTITY_ID").getValue());
                                    if( dropRec.get("ENTITY_UNIQUE_NM") ) {
	                                    dropRec.set('PK_YN', '');
	                                    dropRec.set('PK_YN_BOOL', false);
                                    
	                                    dropRec.set('FK_COLMN_ID', '');
	                                    dropRec.set('FK_ENTITY_NM', '');
	                                    dropRec.set('FK_COLMN_NM', '');
	                                    // dropRec.set('COLMN_ID', '');
                                    }
                                    
                                    if( !dropRec.get("ATTR_NM") && dropRec.get("DOMAIN_NM") ) {
                                        dropRec.set("ATTR_NM",dropRec.get("DOMAIN_NM"));
                                        
                                        ErdAppFunction.getWord( dropRec.get("DOMAIN_NM"), 'COLUMN', function(_value) {
                                            dropRec.set('COLMN_NM', _value);// getSelection()[0]
                                        });
                                    }
                                    if( !dropRec.get("DOMAIN_DATA_TYPE")) {
                                        dropRec.set("DOMAIN_DATA_TYPE",dropRec.get("DATA_TYPE"));
                                    }
                                    
                                    if( typeof(dropRec.get("PK_YN_BOOL")) == 'string') {
                                        if( dropRec.get("PK_YN_BOOL") == "true") {
                                            dropRec.set("PK_YN_BOOL", true) 
                                        } else {
                                            dropRec.set("PK_YN_BOOL", false) 
                                        }
                                    }
                                    if( typeof(dropRec.get("NOTNOLL_YN_BOOL")) == 'string') {
                                        if( dropRec.get("NOTNOLL_YN_BOOL") == "true") {
                                            dropRec.set("NOTNOLL_YN_BOOL", true) 
                                        } else {
                                            dropRec.set("NOTNOLL_YN_BOOL", false) 
                                        }
                                    }
                                    dropRec.set("DML_TCD", "DML_TCD_C");
                                    dropRec.set("DML_TCD_NM", "추가");
                                    */
                                    // data.records[i].set("REQ_DCD", "INS");
                                    /*
                                    if( overModel ) {
                                        overModel.set("REQ_DCD", "INS");
                                    }
                                    */
                                }
                            },
                            drop: function(node, data, dropRec, dropPosition) {
                                //console.log( node )
                                //console.log( data )
                                //console.log( data.records )
                                //console.log( dropRec )
                                //console.log( dropPosition )
                                //console.log( (dropRec.get("REQ_DCD") == "UPD_NEXT" && dropPosition == "before"), (dropRec.get("REQ_DCD") == "UPD" && dropPosition == "after") )
                                if( dropRec && ((dropRec.get("REQ_DCD") == "UPD_NEXT" && dropPosition == "before")
                                                 || (dropRec.get("REQ_DCD") == "UPD" && dropPosition == "after")) ) {
                                    
                                    Ext.Msg.alert('이동 실패', '\'컬럼수정 전/수정 후\' 사이에는 drop할 수 없습니다.');
                                    
                                    return false;
                                }
                                
                                for(var i=0;i < data.records.length; i++ ) {
                                    if(data.records[i].get("REQ_DCD") != "UPD_NEXT" && data.records[i].get("REQ_DCD") != "UPD" && data.records[i].get("REQ_DCD") != "DEL") {
                                        data.records[i].set("REQ_DCD", "INS");

	                                    var dropRec = data.records[i];
	                                    
	                                    dropRec.set("ENTITY_ID", Ext.getCmp("REQEUST_ENTITY_ID").getValue());
	                                    if( dropRec.get("ENTITY_UNIQUE_NM") ) {
	                                        dropRec.set('PK_YN', '');
	                                        dropRec.set('PK_YN_BOOL', false);
	                                    
	                                        dropRec.set('FK_COLMN_ID', '');
	                                        dropRec.set('FK_ENTITY_NM', '');
	                                        dropRec.set('FK_COLMN_NM', '');
	                                        // dropRec.set('COLMN_ID', '');
	                                    }
	                                    
	                                    if( !dropRec.get("ATTR_NM") && dropRec.get("DOMAIN_NM") ) {
	                                        dropRec.set("ATTR_NM",dropRec.get("DOMAIN_NM"));
	                                        
	                                        ErdAppFunction.getWord( dropRec.get("DOMAIN_NM"), 'COLUMN', function(_value) {
	                                            dropRec.set('COLMN_NM', _value);// getSelection()[0]
	                                        });
	                                    }
	                                    if( !dropRec.get("DOMAIN_DATA_TYPE")) {
	                                        dropRec.set("DOMAIN_DATA_TYPE",dropRec.get("DATA_TYPE"));
	                                    }
	                                    
	                                    if( typeof(dropRec.get("PK_YN_BOOL")) == 'string') {
	                                        if( dropRec.get("PK_YN_BOOL") == "true") {
	                                            dropRec.set("PK_YN_BOOL", true) 
	                                        } else {
	                                            dropRec.set("PK_YN_BOOL", false) 
	                                        }
	                                    }
	                                    if( typeof(dropRec.get("NOTNOLL_YN_BOOL")) == 'string') {
	                                        if( dropRec.get("NOTNOLL_YN_BOOL") == "true") {
	                                            dropRec.set("NOTNOLL_YN_BOOL", true) 
	                                        } else {
	                                            dropRec.set("NOTNOLL_YN_BOOL", false) 
	                                        }
	                                    }
	                                    dropRec.set("DML_TCD", "DML_TCD_C");
	                                    dropRec.set("DML_TCD_NM", "추가");

                                    }
                                } 
                            }
                        }
                    },
                    columns: [
                        { xtype: 'rownumberer', },
                        
                        { text: '요청구분', header: '<div style="text-align:center;width:100%;"><div class="grid-header-combogrid"></div>요청구분</div>', dataIndex: 'REQ_DCD', width : 90,  menuDisabled : true,  locked : true, resizable : false, 
                            /*
                            getEditor: function(record){
                                if( record.get("REQ_DCD") == "UPD" || record.get("REQ_DCD") == "DEL"  ) {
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
				                                            NM: '컬럼수정',
				                                            CD: 'UPD'
				                                        }, {
				                                            NM: '컬럼삭제',
				                                            CD: 'DEL'
				                                        }]
				                                    })
	                                            }
	                                
	                                
	                                        });
                                  } else {
                                    return false;
                                  }

						    },
						    */
						    renderer: function(value, metaData, record) {
						        switch (value) {
						            case 'INS':
						                return "<span style='font-weight: bold;'>컬럼추가</span>";
                                    case 'UPD':
                                        return "컬럼수정 전";
                                    case 'UPD_NEXT':
                                        return "<span style='font-weight: bold;'>&nbsp-> 수정 후</span>";
                                    case 'DEL':
                                        return "<span style='font-weight: bold;'>컬럼삭제</span>";
                                    case 'INS_REL':
                                        return "<span style='font-weight: bold;'>컬럼추가(관계)</span>";
                                    case 'UPD_REL':
                                        return "<span style='font-weight: bold;'>컬럼수정(관계)</span>";
                                    case 'UPD_REL_NEXT':
                                        return "<span style='font-weight: bold;'>&nbsp-> 수정 후</span>";
                                    case 'DEL_REL':
                                        return "<span style='font-weight: bold;'>컬럼삭제(관계)</span>";
						            default:
						                return "선택";
						        }
						    },
					    },
                        { text: 'PK', header: '<div style="text-align:center;width:100%;"><div class="grid-header-combogrid"></div>COLMN_ID</div>', dataIndex: 'COLMN_ID', width : 250, menuDisabled : true,  locked : true, resizable : true, sort : false},
                        { text: 'PK', header: '<div style="text-align:center;width:100%;"><div class="grid-header-combogrid"></div>PK</div>', dataIndex: 'PK_YN', width : 50, menuDisabled : true,  locked : true, resizable : false, sort : false,
                              listeners : {
                                  checkchange : function( _this, rowIndex, checked, record, e, eOpts ) {
                                      record.set("NOTNULL_YN_BOOL", checked);
                                  }
                              },
                              getEditor: function(record){
                                    console.log( record.get("ETT_TRT_SCD") );
	                                if(  record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT" || (record.get("RELATION_TYPE") == "relNonIden" && (record.get("REQ_DCD") == "INS_REL" || record.get("REQ_DCD") == "UPD_REL_NEXT") )) ) {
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
		                                                        NM: 'Y',
		                                                        CD: 'Y'
		                                                    }, {
		                                                        NM: 'N',
		                                                        CD: ''
		                                                    }]
		                                                })
	                                                        }
	                                           });
	                                } else {
	                                    return false;
	                                }
	                           },
	                           
	                           renderer : function(value, meta, record){
							        if ( record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT" ) {
							            if(record.get("PK_YN")== "Y" ) {
							                 return "Y";
							            } else {
							                 return "";
							            }
							        } else {
							            return value == "Y" ? "Y" : "";
							        }
							        /*
							        if ( record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT" ) {
							            var tempVal = '',
							                me = this;
							            if (record.get("PK_YN_BOOL") === true) {
							                tempVal = 'checked';
							            }
							            return "<input style='margin-top:0px;margin-bottom:0px;' name=" + record.get('COLMN_ID') + "_" + record.get('COLMN_ID') + " type='checkbox'" + tempVal + ">";
							        }else {
							            return "";
							        }
							        */
							    }
							    
                        },
                        { text: '컬럼 논리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-textfield"></div>컬럼 논리 명</div>', dataIndex: 'ATTR_NM', width : 120, minWidth : 100, locked : true, sort : false,
                            getEditor: function(record){
                                if( record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT") ) {
                                    return Ext.create('Ext.grid.CellEditor', {
                                                xtype: 'textfield_ux',
                                                allowBlank: false,
                                                selectOnFocus: false,
                                                
				                                listeners : {
				                                    focusleave : function( _this, event, eOpts ) {
				                                        var newValue = _this.getValue();
				                                        var record = Ext.getCmp("centerRightTableColumn_gridpanel").getSelectionModel().getLastSelected();
				
				                                        ErdAppFunction.getWord( newValue, 'COLUMN', function(_value) {
				                                            record.set('COLMN_NM', _value);// getSelection()[0]
				                                        });
				                                    }
				                                }
                                           });
                                } else {
                                    return false;
                                }
                            
                                /*
                                if( record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD" || record.get("REQ_DCD") == "DEL" ){
                                    return Ext.create('Ext.grid.CellEditor', {
                                        field: Ext.create( 'Ext.form.field.ComboBox', {
                                            valueField: 'COLMN_ID',
                                            displayField: 'ATTR_NM',
                                            displayTpl: '{ATTR_NM} ({COLMN_NM})',
                                            filterPickList: true,
                                            listConfig: {
                                                itemTpl: new Ext.XTemplate(
                                                    '<div>',
                                                    '{ATTR_NM} / {COLMN_NM}',
                                                    '</div>'
                                                )
                                            },
                                            forceSelection: true,
                                            store : Ext.getStore("columnListStore").load({page : 1, limit : 999999 , params: { 'ENTITY_ID' : Ext.getCmp("REQEUST_ENTITY_ID").getValue()}})
                                        })
                                    })
                                } else {
						          return false;
						        }
						        */
						    },
                            /*
                            editor: {
                                allowBlank: false,
                                selectOnFocus: false,
                                listeners : {
                                    focusleave : function( _this, event, eOpts ) {
                                        var newValue = _this.getValue();
                                    //change : function( _this, newValue, oldValue, eOpts ) {   
                                        var record = Ext.getCmp("centerRightTableColumn_gridpanel").getSelectionModel().getLastSelected();

                                        if( record.get("COLMN_ID") != "" && record.get("DML_TCD").indexOf("_D") < 0 ) {
                                            record.set("DML_TCD", "DML_TCD_U");
                                            record.set("DML_TCD_NM", '수정');
                                            record.set("DML_DT_FMT", "");
                                        }
                                        ErdAppFunction.getWord( newValue, 'COLUMN', function(_value) {
                                            record.set('COLMN_NM', _value);// getSelection()[0]
                                        });
                                    }
                                }
                            },
                            */
                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                var fRecord = Ext.getStore("columnListStore").findRecord('COLMN_ID', value);
                                
                                return fRecord ? fRecord.get('ATTR_NM') : value;

                                /*
                                var link = new Array();
                                if( record.get("USE_YN") == "N") {
                                    link.push('<span style="color:'+record.get("COLOR")+'"><del>'+ value +'</del></span>');
                                } else {
                                    link.push('<span style="color:'+record.get("COLOR")+'">'+ value +'</span>');
                                }
                                return link.join(' ');
                                */
                            }
                        },
                        { text: '컬럼 물리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-textfield"></div>컬럼 명</div>', width : 120, sortable: true, dataIndex: 'COLMN_NM' , minWidth : 100,  locked : true, sort : false,
                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                var link = new Array();
                                if( record.get("USE_YN") == "N") {
                                    link.push('<span id="column_'+ record.data.COLMN_NM +'"><del>'+ record.data.COLMN_NM +'</del></span>');
                                } else {
                                    link.push('<span id="column_'+ record.data.COLMN_NM +'">'+ record.data.COLMN_NM +'</span>');
                                }
                                
                                return link.join(' ');
                            },
                            getEditor: function(record){
                                if( record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT") ) {
                                    return Ext.create('Ext.grid.CellEditor', {
                                                xtype: 'textfield_ux',
                                                allowBlank: false,
                                                selectOnFocus: false,
                                           });
                                } else {
                                    return false;
                                }
                            },
                        },
                        { text: '도메인', header: '<div style="text-align:center;width:100%;"><div class="grid-header-combogrid"></div>도메인</div>', dataIndex: 'DOMAIN_NM', width : 90, sort : false,
                             getEditor: function(record){
                                if( record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT") ) {
                                    return Ext.create('Ext.grid.CellEditor', {
                                                field :  {
			                                        xtype: 'combotreegrid_domain',
			                                        // id : 'centerRight_combotreegrid_domain_picker',
			                                        listeners :{
			                                            change : function(_this, newValue, oldValue, eOpts) {
			                                                console.log( _this )
			                                                var recordSelected = Ext.getCmp("centerRightTableColumn_gridpanel").getSelectionModel().getLastSelected();
			                                                if( !recordSelected.get("ATTR_NM") ) {
			                                                    recordSelected.set('ATTR_NM', _this.getRawValue());
			                                                }
			                                                if( !recordSelected.get("COLMN_NM") ) {
			                                                    recordSelected.set('COLMN_NM', ErdAppFunction.getWord(_this.getRawValue(), 'DOMAIN'));
			                                                }
			                                                recordSelected.set('DOMAIN_ID',_this.getDomainId());// getSelection()[0]
			                                                recordSelected.set('DOMAIN_DATA_TYPE',_this.getDataType());// getSelection()[0]
			                                                recordSelected.set('DATA_TYPE',_this.getDataType());// getSelection()[0]
			                                                recordSelected.set('DEFAULT_VAL',_this.getDefaultVal());// getSelection()[0]
			                                                
			                                            },
			                                        }
		                                        },
		                                   });
		                         } else {
		                            return false;
		                         }
                            },
                        },
                        { text: '도메인 데이터 타입', dataIndex: 'DOMAIN_DATA_TYPE', width : 110, hidden : true,  sort : false,},
                        { text: '데이터 타입', header: '<div style="text-align:center;width:100%;"><div class="grid-header-combogrid"></div>데이터 타입</div>', dataIndex: 'DATA_TYPE', width : 90,  sort : false, 
                            renderer : function (value, metaData, record , rowIndex, colIndex, store, view ){
                                if( record.get("DOMAIN_ID") && record.get("DOMAIN_DATA_TYPE") != value) {
                                    return '<span style="color:red;" id="column_data_type'+ record.get("COLMN_NM") +'">'+ value +'</span>';
                                } else {
                                    return value;
                                }
                            },
                            getEditor: function(record){
                                if( record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT") ) {
                                    return Ext.create('Ext.grid.CellEditor', {
                                                field :  {
					                                xtype: 'combotreegrid_dataType',
					                                vtype : '${sessionScope._sessionVO.dbase}DataTypeScale', // 'MariaDBDataTypeScale',
					                                
					                                listeners :{
					                                    /*
					                                    change : function(_this, newValue, oldValue, eOpts) {
					                                        if( newValue != oldValue && Ext.getCmp("centerRightTableColumn_gridpanel").getSelectionModel().getLastSelected().get('COLMN_ID') ) {
					                                            Ext.getCmp("centerRightTableColumn_gridpanel").getSelectionModel().getLastSelected().set('DML_TCD', "DML_TCD_U");// getSelection()[0]
					                                            Ext.getCmp("centerRightTableColumn_gridpanel").getSelectionModel().getLastSelected().set('DML_TCD_NM', "수정");// getSelection()[0]
					                                        }
					                                    }
					                                    */
					                                    keyup : function(_this, e, eOpts) {
					                                        _this.setValue( _this.getValue().toUpperCase().replace(/ /ig, "") )
					                                    }
					                                }
					                                
					                            }
					                            ,
                                           });
                                 } else {
                                    return false;
                                 }
                            },
                        },
                        { text: 'Not널', dataIndex: 'NOTNULL_YN_BOOL', xtype: 'checkcolumn', align: "center", width : 50, menuDisabled : true, resizable : false,  sort : false,
                              listeners : {
                                  checkchange : function( _this, rowIndex, checked, record, e, eOpts ) {
                                      if( record.get("PK_YN_BOOL")==true ) {
                                          record.set("NOTNULL_YN", record.get("PK_YN_BOOL" ));
                                      }
                                      
                                  }
                              }
                        },
                        {
                            text: '기본값', dataIndex: 'DEFAULT_VAL', header: '<div style="text-align:center;width:100%;"><div class="grid-header-textfield"></div>기본값</div>', width : 100, menuDisabled : true,  sort : false,
                            getEditor: function(record){
                                if( record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT") ) {
                                    return Ext.create('Ext.grid.CellEditor', {
                                                           xtype: 'textfield',
                                                      });
                                } else {
                                    return false;
                                }
                            },
                            renderer : function (value, metaData, record , rowIndex, colIndex, store, view ){
                                return value;
                            }
                        },
                        { text: 'Foreign Key', header: '<div style="text-align:center;width:100%;">Foreign Key</div>',  dataIndex: 'FK', align: "left", width : 100,  sort : false,
                           renderer : function(value, metaData, record , rowIndex, colIndex, store, view) {
                              if( record.data.FK_ENTITY_NM && record.data.FK_COLMN_NM) {
                                  return  record.data.FK_ENTITY_NM+"."+record.data.FK_COLMN_NM;
                              } else {
                                  return "";
                              }
                          }},
                        { text: '[코드]/채번방식',  header: '<div style="text-align:center;width:100%;"><div class="grid-header-textfield"></div>코드/채번방식</div>',dataIndex: 'NUMB_MTH', width : 120, visible : false, align : 'left', sort : false,
                           renderer : function(value, metaData, record , rowIndex, colIndex, store, view) {
                              if( !record.data.USE_CD && record.data.NUMB_MTH ) {
                                  return record.data.NUMB_MTH;
                              } else if( record.data.USE_CD && !record.data.NUMB_MTH ) {
                                  return "["+record.data.USE_CD+"]";
                              } else if( record.data.USE_CD && record.data.NUMB_MTH ) {
                                  return "["+record.data.USE_CD+"]/" + record.data.NUMB_MTH;
                              } else {
                                  return "";
                              }
                            },
                            getEditor: function(record){
                                if( record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT") ) {
                                    return Ext.create('Ext.grid.CellEditor', {
							                               field : { xtype: 'textarea',
							                                         grow : true,
							                                       }
                                                      });
                                } else {
                                    return false;
                                }
                            },
                        },
                        { text: 'NOTE',  header: '<div style="text-align:center;width:100%;"><div class="grid-header-textarea"></div>Note</div>',dataIndex: 'COLMN_DESC', flex: 1, minWidth :100, width : 100, visible : false, sort : false, cellWrap: true, 
                            getEditor: function(record){
                                if( record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_RFLT" && record.get("ETT_TRT_SCD") != "REQ_TRT_SCD_APRV" && (record.get("REQ_DCD") == "INS" || record.get("REQ_DCD") == "UPD_NEXT") ) {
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
                        },
                        <c:if test="${sessionScope._sessionVO.modelerRole == true }">
                        /*
                        { text: '검토결과', header: '<div style="text-align:center;width:100%;"><div class="grid-header-combogrid"></div>검토결과</div>', dataIndex: 'TRT_TCD', width : 80,  menuDisabled : true,  resizable : false, 
                            getEditor: function(record){
                                if( record.get("TRT_TCD") == "INS" || record.get("TRT_TCD") == "UPD_NEXT" || record.get("TRT_TCD") == "DEL" ) {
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
                                                            NM: '신청',
                                                            CD: 'APLY'
                                                        }, {
                                                            NM: '확인완료',
                                                            CD: 'CFRM'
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
                                switch (value) {
                                    case 'APLY':
                                        return "신청";
                                    case 'CFRM':
                                        return "확인완료";
                                    case 'RJCT':
                                        return " 수정요청";
                                    default:
                                        return "신규";
                                }
                            },
                        },
                        
                        { text: '처리비고',  header: '<div style="text-align:center;width:100%;"><div class="grid-header-textarea"></div>처리비고</div>',dataIndex: 'TRT_MEMO', flex: 1, minWidth :100, width : 100, visible : false, sort : false, cellWrap: true, 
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
                        },
                        */
                        </c:if>
                    ]
                }, 
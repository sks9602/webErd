<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>

                    {
                        xtype: 'panel',
                        layout: 'border',
                        border : false,
                        bbar : [
	                        '->',

                        ],
                        items : [
                                   {
	                                    
	                                    xtype: 'formPanel_ux',
                                        region: 'north',
	                                    height : 80+(23*7),
	                                    id : 'requestCenterTable_topForm',
	                                    border : false,
	                                    scrollable : true,
	                                    autoScroll : true,
	                                    collapsible: true,
	                                    layout: { type: 'table' , columns: 3 },
	                                    items : [
	                                        <tagErd:itemCode type="ext-js-combobox" label="요청구분" name="ENTITY_REQ_DCD" id="REQEUST_ERD_REQUEST" cdGrp="ENTITY_REQ_DCD" firstText="선택" value="" width="263">
	                                           listeners : {
	                                               change : function(_this, newValue, oldValue, e) {
	                                                   var store = Ext.getStore("columnAplyListStore");
                                                       
	                                                   if( newValue == "COLUMN_MNG"  ) {
                                                           Ext.getCmp("REQEUST_ENTITY_ID").setDisabled(false);
                                                           Ext.getCmp("REQEUST_TABL_NM").setDisabled(true);
                                                           Ext.getCmp("REQEUST_ENTITY_NM").setDisabled(true);
                                                           /*
                                                           for( var i=1 ;i < 4 ; i++ ) {
                                                              Ext.getCmp("REQEUST_SUBJECT_" + i).setDisabled(true);
                                                           }
                                                           */
                                                           for( var i=0 ;i < 4 ; i++ ) {
                                                              Ext.getCmp("UP_ENTITY_ID_" + i).setDisabled(false);
                                                              Ext.getCmp("RELATION_TYPE_" + i).setDisabled(false);
                                                              Ext.getCmp("RELATION_DCD_" + i).setDisabled(false);
                                                              //Ext.getCmp("RELATION_FS_" + i).setDisabled(true);
                                                           }
                                                           
                                                           var val = Ext.getCmp("REQEUST_ENTITY_ID").getValue();
                                                           if( val ) {
                                                                // ErdAppFunction.loadTableInfoForMakeQuery("REQEUST_ENTITY_ID");
                                                           }
	                                                   } else if( newValue == "ENTITY_ADD" ) {
	                                                       Ext.getCmp("REQEUST_ENTITY_ID").setValue("");
	                                                       Ext.getCmp("REQEUST_ENTITY_ID").setDisabled(true);
                                                           Ext.getCmp("REQEUST_TABL_NM").setDisabled(false);
                                                           Ext.getCmp("REQEUST_ENTITY_NM").setDisabled(false);
                                                           /*
                                                           for( var i=1 ;i <= 4 ; i++ ) {
                                                              Ext.getCmp("REQEUST_SUBJECT_" + i).setDisabled(false);
                                                           }
                                                           */
                                                           
                                                           for( var i=0 ;i < 4 ; i++ ) {
                                                              Ext.getCmp("UP_ENTITY_ID_" + i).setDisabled(false);
                                                              Ext.getCmp("RELATION_TYPE_" + i).setDisabled(false);
                                                              Ext.getCmp("RELATION_DCD_" + i).setDisabled(false);
                                                              //Ext.getCmp("RELATION_FS_" + i).setDisabled(false);
                                                           }
                                                           store.removeAll();
                                                       } else if( newValue == "ENTITY_MOD") {
                                                           Ext.getCmp("REQEUST_ENTITY_ID").setDisabled(false);
                                                           Ext.getCmp("REQEUST_TABL_NM").setDisabled(false);
                                                           Ext.getCmp("REQEUST_ENTITY_NM").setDisabled(false);
                                                           /*
                                                           for( var i=1 ;i <= 4 ; i++ ) {
                                                              Ext.getCmp("REQEUST_SUBJECT_" + i).setDisabled(false);
                                                           }
                                                           */
                                                           for( var i=0 ;i < 4 ; i++ ) {
                                                              Ext.getCmp("UP_ENTITY_ID_" + i).setDisabled(true);
                                                              Ext.getCmp("RELATION_TYPE_" + i).setDisabled(true);
                                                              Ext.getCmp("RELATION_DCD_" + i).setDisabled(true);
                                                              //Ext.getCmp("RELATION_FS_" + i).setDisabled(true);
                                                           }
                                                           store.removeAll();
                                                       } else if( newValue == "ENTITY_DROP") {
                                                           Ext.getCmp("REQEUST_ENTITY_ID").setDisabled(false);
                                                           Ext.getCmp("REQEUST_TABL_NM").setDisabled(true);
                                                           Ext.getCmp("REQEUST_ENTITY_NM").setDisabled(true);
                                                           /*
                                                           for( var i=1 ;i <= 4 ; i++ ) {
                                                              Ext.getCmp("REQEUST_SUBJECT_" + i).setDisabled(true);
                                                           }
                                                           */
                                                           for( var i=0 ;i < 4 ; i++ ) {
                                                              Ext.getCmp("UP_ENTITY_ID_" + i).setDisabled(true);
                                                              Ext.getCmp("RELATION_TYPE_" + i).setDisabled(true);
                                                              Ext.getCmp("RELATION_DCD_" + i).setDisabled(true);
                                                              //Ext.getCmp("RELATION_FS_" + i).setDisabled(true);
                                                           }
                                                           store.removeAll();
                                                       } else {
                                                           Ext.getCmp("REQEUST_TABL_NM").setDisabled(false);
                                                           Ext.getCmp("REQEUST_ENTITY_NM").setDisabled(false);
                                                           /*
                                                           for( var i=1 ;i < 4 ; i++ ) {
                                                              Ext.getCmp("REQEUST_SUBJECT_" + i).setDisabled(false);
                                                           }
                                                           */
                                                           for( var i=0 ;i < 4 ; i++ ) {
                                                              Ext.getCmp("UP_ENTITY_ID_" + i).setDisabled(true);
                                                              Ext.getCmp("RELATION_TYPE_" + i).setDisabled(true);
                                                              Ext.getCmp("RELATION_DCD_" + i).setDisabled(true);
                                                              //Ext.getCmp("RELATION_FS_" + i).setDisabled(true);
                                                           }
                                                       }
                                                       
                                                       
	                                               },
	                                           },
	                                        </tagErd:itemCode>
		                                    {
		                                        xtype: 'fieldcontainer',
		                                        fieldLabel: '상태(현재 > 요청)',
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
		                                                xtype: 'displayfield_ux',
		                                                id : 'NOW_TRT_SCD_NM',
		                                                name : 'TRT_SCD_NM',
		                                                width : 60,
		                                                value : '신규'
		                                            },
	                                        
	                                                {
		                                                value : ' > ',
		                                                width : 20,
		                                                height : 20,
		                                                style : {padding : "0 5 0 5"},
		                                                xtype : 'displayfield_ux',
	                                                },
									               <tagErd:itemCode type="ext-js-combobox" label="" name="TRT_SCD" id="REQUEST_TRT_SCD" cdGrp="REQ_TRT_SCD" value="" width="80" usedef2="${(sessionScope._sessionVO.auth == 'MODELER' || sessionScope._sessionVO.auth == 'MANAGER') ? '' : 'DEVELOPER'}"  usedef3="${(sessionScope._sessionVO.auth == 'MODELER' || sessionScope._sessionVO.auth == 'MANAGER') ? 'MODELER' : ''}">
									                   listeners : {
									                       afterrender : function(_this) {
									                           // console.log( _this )
									                           _this.getStore().filterBy(function(storeRecord) { 
									                               console.log( storeRecord.get("CD") )
									                               if( storeRecord.get("CD") == "REQ_TRT_SCD_SAVE" || storeRecord.get("CD") == "REQ_TRT_SCD_APLY") {
									                                   return true;
									                               } else {
									                                   return false;
									                               }
									                           });
									                       },
									                       change : function(_this, newValue, oldValue, e) {
									                            <c:choose>
                                                                    <c:when test="${sessionScope._sessionVO.auth == 'MODELER' || sessionScope._sessionVO.auth == 'MANAGER'}">
                                                                        if( Ext.getCmp("NOW_TRT_SCD_NM").getValue() =="승인" && newValue == "REQ_TRT_SCD_RFLT" ) {
                                                                            Ext.getCmp("btn_save").setText("신청정보 반영");
                                                                        } else if( Ext.getCmp("NOW_TRT_SCD_NM").getValue() == "반영완료" && newValue == "REQ_TRT_SCD_RFLT" ) {
                                                                            Ext.getCmp("btn_save").setText("신청정보 반영완료");
                                                                        }  else {
                                                                            // Ext.getCmp("btn_save").setText("신청정보 저장");
                                                                        }
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                    
                                                                    </c:otherwise>
                                                                </c:choose>
									                       }
									                   },
									               </tagErd:itemCode>
									           ]
                                            },
	                                        <tagErd:itemText type="textarea" label="요청 메모" id="ERD_REQ_MEMO" name="REQ_MEMO" rowspan="5" ></tagErd:itemText>
						                    
						                    {  
						                        fieldLabel : '대상 테이블',
						                        xtype: 'combo_ux', // '', // combotipple_ux, tagfield
						                        // labelCls : 'x-form-item-label x-form-item-label-required',
						                        id : "REQEUST_ENTITY_ID",
						                        name: 'ENTITY_ID',
						                        msgTarget: 'side',
						                        allowBlank: true,
						                        queryMode: 'local', // remote
						                        anyMatch: true,
						                        minChar : 2,
						                        colspan : 2,
						                        anchor: '100%',
						                        value : '',
						                        width : 450,
						                        style : {padding : "0 3 0 1"},
						                        flex: 5,
						                        valueField : 'ENTITY_ID',
						                        displayField: 'TABL_NM',
						                        forceSelection: true,
						                        editable: true,
						                        autocomplete: false,
						                        // displayTpl: '{TABL_NM} ({ENTITY_NM})',
							                    displayTpl: new Ext.XTemplate(
							                        '<tpl for=".">',
							                            '{TABL_NM} (ENTITY_NM)',
							                        '</tpl>'
							                    ),
						                        filterPickList: true,
						                        listConfig: {
						                            itemTpl: new Ext.XTemplate(
						                                '<div>',
						                                    '<tpl if="TABL_NM == \'\'">',
						                                        
						                                    '<tpl else>',
						                                        '{TABL_NM} ({ENTITY_NM})',
						                                    '</tpl>',
						                                '</div>'
						                            )
						                        },
						                        store : Ext.create('Ext.data.Store', {
									                        fields: Ext.getStore("entityListStore").getModel().getFields(),
									                        id : "requestCenterTableStore",
									                        data: Ext.Array.clone(Ext.getStore("entityListStore").getData().items).map(record => record.getData())
									                    }), 
									                    /*
									                    Ext.create('Ext.data.Store',{
											            idProperty : 'data',
											            fields: [                
											                { name : 'ENTITY_ID', type : 'string', format : '' },
											                { name : 'ENTITY_NM', type : 'string', format : '' },
											                { name : 'TABL_NM', type : 'string', format : '' },
											                
											            ],
											            autoLoad:  true ,
											            proxy : {
											                   type : 'ajax',
											                   url : '/entity/data/list.do',
											                   reader : {
											                       type : 'json',
											                       rootProperty : 'data',
											                       totalProperty: 'totalCount' 
											                   },
											                   extraParams: {
											                       BLANK : 'Y',
											                       CCCC : 'CCC'
											                   }
											               },
											               root: {
											                    expanded:  true ,
											            },
											    }),
											    */
						                        listeners : {
						                            change : function(_this, newValue, oldValue, e) {
                                                       
                                                       for( var idx=0;idx < 4; idx++) {
                                                            Ext.getCmp("RELATION_DCD_"+idx).setValue("");
                                                            Ext.getCmp("UP_ENTITY_ID_"+idx).setValue("");
                                                            Ext.getCmp("RELATION_TYPE_"+idx).setValue("");
                                                            Ext.getCmp("RELATION_TYPE_"+idx).setDisabled(false);
                                                            /*
                                                            if( Ext.getCmp("UP_ENTITY_ID_"+idx).getValue() == newValue ) {
                                                                Ext.getCmp("RELATION_TYPE_"+idx).setValue("relNonIden");
                                                                Ext.getCmp("RELATION_TYPE_"+idx).setDisabled(true);
                                                            } else {
                                                                Ext.getCmp("RELATION_TYPE_"+idx).setDisabled(false);
                                                            }
                                                            */
                                                       }
                                                       
                                                       Ext.getStore("relationParentEntityListStore").load({page : 1, limit : 999999 , params: {ENTITY_ID : newValue}});
                                                       
                                                       
						                                 /*
						                                 var requestCd = Ext.getCmp("REQEUST_ERD_REQUEST").getValue();
						                                 if( requestCd && requestCd == "COLUMN_MNG" ) {
	                                                         var columnAplyListStore = Ext.getStore("columnAplyListStore");
	                                                         var rowCnt = columnAplyListStore.getCount();
	                                                         
							                                 if(oldValue && newValue && newValue != oldValue ){
							                                      if( rowCnt > 0 ) {
								                                      hoConfirm( '이전에 입력된 항목이 삭제됩니다. 다시 선택하시겠습니까?' , function(btn, text, opt) { 
								                                          if( btn == 'yes' ) {
								                                               columnAplyListStore.removeAll();
								                                               ErdAppFunction.loadTableInfoForMakeQuery(_this.id);
								                                          } else {
								                                               // _this.setValue( oldValue );
								                                          }
								                                       });
								                                   } else {
								                                       ErdAppFunction.loadTableInfoForMakeQuery(_this.id);
								                                   }
							                                 } else if( newValue ) {
							                                     ErdAppFunction.loadTableInfoForMakeQuery(_this.id);
							                                 }
							                             }
							                             */
						                            }
						                        },
						                    },  
                                            <tagErd:itemText type="textfield_ux" label="테이블 논리 명" name="TABL_NM" id="REQEUST_TABL_NM" value="" width="300">

                                                listeners: {
                                                    afterrender: function(field) {
                                                        field.focus();
                                                        
                                                    }, 
                                                    change : function( _this, newValue, oldValue, eOpts ) {
                                                        // console.log( newValue + ": " + oldValue)
                                                    },
                                                    focusleave : function( _this, event, eOpts ) {
                                                        
                                                        ErdAppFunction.getWord( _this.getValue(), 'ENTITY', function(_value) {
                                                            console.log( _value );
                                                            Ext.getCmp('REQEUST_ENTITY_NM').setValue( _value );
                                                        });
                                                    }
                                                },
                                            
                                            </tagErd:itemText>
                                            <tagErd:itemText type="textfield_ux" label="테이블 물리 명" name="ENTITY_NM" id="REQEUST_ENTITY_NM" value="" width="300"></tagErd:itemText>
						                    {  
						                        fieldLabel : '추가 업무영역1',
						                        xtype: 'combo_ux', // '', // combotipple_ux,  tagfield
						                        labelCls : 'x-form-item-label', //  x-form-item-label-required
						                        name: 'SUBJECT_ID_1',
						                        msgTarget: 'side',
						                        allowBlank: true,
						                        labelSeparator : '',
						                        queryMode: 'local', // remote
						                        anyMatch: true,
						                        minChar : 2,
						                        anchor: '100%',
						                        value : '',
						                        labelWidth : 100,
						                        width : 300,
						                        style : {padding : "0 3 0 1"},
						                        flex: 5,
						                        id : 'REQEUST_SUBJECT_1',
						                        valueField : 'SUBJECT_ID',
						                        displayField: 'SUBJECT_NM',
						                        forceSelection: true,
						                        editable: true,
						                        autocomplete: false,
						                        filterPickList: true,
						                        store : {
						                            xtype : 'store',
						                            storeId: 'requestSubjectListStore_1',
						                            idProperty : 'data',
						                           
						                            fields: [
						                                { name : 'SUBJECT_NM', type : 'string', format : '' },
						                                { name : 'SUBJECT_ID', type : 'string', format : '' },
						                                
						                            ],
						                            
						                            autoLoad:  true ,
						                            proxy : {
						                                   type : 'ajax',
						                                   url : '/subject/data/list.do',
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
						                                  load : function(_this, records, successful, operation, eOpts ) {
                                                              Ext.getStore("requestSubjectListStore_2").loadData(records);
                                                              Ext.getStore("requestSubjectListStore_3").loadData(records);
						                                  
						                                  }
						                            
						                            }
						                        },
						                    }, 
                                            {  
                                                fieldLabel : '추가 업무영역2',
                                                xtype: 'combo_ux', // '', // combotipple_ux, tagfield
                                                labelCls : 'x-form-item-label', //  x-form-item-label-required
                                                name: 'SUBJECT_ID_2',
                                                msgTarget: 'side',
                                                allowBlank: true,
                                                labelSeparator : '',
                                                queryMode: 'local', // remote
                                                anyMatch: true,
                                                minChar : 2,
                                                anchor: '100%',
                                                value : '',
                                                labelWidth : 100,
                                                width : 300,
                                                style : {padding : "0 3 0 1"},
                                                flex: 5,
                                                id : 'REQEUST_SUBJECT_2',
                                                valueField : 'SUBJECT_ID',
                                                displayField: 'SUBJECT_NM',
                                                forceSelection: true,
                                                editable: true,
                                                autocomplete: false,
                                                filterPickList: true,
                                                store : Ext.create('Ext.data.Store', {
							                        fields: [
                                                        { name : 'SUBJECT_NM', type : 'string', format : '' },
                                                        { name : 'SUBJECT_ID', type : 'string', format : '' },
                                                        
                                                    ],
							                        id : 'requestSubjectListStore_2',
							                    }), 
                                                /*
                                                {
                                                    xtype : 'store',
                                                    storeId: 'requestSubjectListStore',
                                                    idProperty : 'data',
                                                   
                                                    fields: [
                                                        { name : 'SUBJECT_NM', type : 'string', format : '' },
                                                        { name : 'SUBJECT_ID', type : 'string', format : '' },
                                                        
                                                    ],
                                                    
                                                    autoLoad:  true ,
                                                    proxy : {
                                                           type : 'ajax',
                                                           url : '/subject/data/list.do',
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
                                                },
                                                */
                                            }, 
                                            {  
                                                fieldLabel : '추가 업무영역3',
                                                xtype: 'combo_ux', // '', // combotipple_ux, tagfield
                                                labelCls : 'x-form-item-label', //  x-form-item-label-required
                                                name: 'SUBJECT_ID_3',
                                                msgTarget: 'side',
                                                allowBlank: true,
                                                labelSeparator : '',
                                                queryMode: 'local', // remote
                                                anyMatch: true,
                                                minChar : 2,
                                                anchor: '100%',
                                                value : '',
                                                labelWidth : 100,
                                                width : 300,
                                                style : {padding : "0 3 0 1"},
                                                flex: 5,
                                                id : 'REQEUST_SUBJECT_3',
                                                valueField : 'SUBJECT_ID',
                                                displayField: 'SUBJECT_NM',
                                                forceSelection: true,
                                                editable: true,
                                                autocomplete: false,
                                                filterPickList: true,
                                                store : Ext.create('Ext.data.Store', {
                                                    fields: [
                                                        { name : 'SUBJECT_NM', type : 'string', format : '' },
                                                        { name : 'SUBJECT_ID', type : 'string', format : '' },
                                                        
                                                    ],
                                                    id : 'requestSubjectListStore_3',
                                                }), 
                                                /*{
                                                    xtype : 'store',
                                                    storeId: 'requestSubjectListStore',
                                                    idProperty : 'data',
                                                   
                                                    fields: [
                                                        { name : 'SUBJECT_NM', type : 'string', format : '' },
                                                        { name : 'SUBJECT_ID', type : 'string', format : '' },
                                                        
                                                    ],
                                                    autoLoad:  true ,
                                                    proxy : {
                                                           type : 'ajax',
                                                           url : '/subject/data/list.do',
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
                                                },
                                                */
                                            }, 
                                            
                                            <tagErd:itemText type="textfield_ux" label="새 업무영역" name="SUBJECT_NM" id="REQEUST_SUBJECT_NM" value="" width="300"></tagErd:itemText>
                                            /*
                                            {  
                                                fieldLabel : '추가 업무영역4',
                                                xtype: 'tagfield', // '', // combotipple_ux, 
                                                labelCls : 'x-form-item-label', //  x-form-item-label-required
                                                name: 'SUBJECT_ID_4',
                                                msgTarget: 'side',
                                                allowBlank: true,
                                                labelSeparator : '',
                                                queryMode: 'local', // remote
                                                anyMatch: true,
                                                minChar : 2,
                                                anchor: '100%',
                                                value : '',
                                                labelWidth : 100,
                                                width : 300,
                                                style : {padding : "0 3 0 1"},
                                                flex: 5,
                                                id : 'REQEUST_SUBJECT_4',
                                                valueField : 'SUBJECT_ID',
                                                displayField: 'SUBJECT_NM',
                                                forceSelection: true,
                                                editable: true,
                                                autocomplete: false,
                                                filterPickList: true,
                                                store : {
                                                    xtype : 'store',
                                                    storeId: 'requestSubjectListStore',
                                                    idProperty : 'data',
                                                   
                                                    fields: [
                                                        { name : 'SUBJECT_NM', type : 'string', format : '' },
                                                        { name : 'SUBJECT_ID', type : 'string', format : '' },
                                                        
                                                    ],
                                                    
                                                    autoLoad:  true ,
                                                    proxy : {
                                                           type : 'ajax',
                                                           url : '/subject/data/list.do',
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
                                                },
                                            }, 
                                            */
	                                        // request.jsp에 선언됨
	                                        <tagErd:fieldcontainerRelationObject idx="0"></tagErd:fieldcontainerRelationObject>
                                            <tagErd:itemText type="textarea" label="처리 메모" id="ERD_TRT_MEMO" name="TRT_MEMO" rowspan="4" ></tagErd:itemText>
                                            <tagErd:fieldcontainerRelationObject idx="1"></tagErd:fieldcontainerRelationObject>
                                            <tagErd:fieldcontainerRelationObject idx="2"></tagErd:fieldcontainerRelationObject>
                                            <tagErd:fieldcontainerRelationObject idx="3"></tagErd:fieldcontainerRelationObject>
	                                        <tagErd:itemText type="hiddenfield" label="REQ_SEQ" name="REQ_SEQ" id="REQ_SEQ" value=""></tagErd:itemText>
	                                    ]
	                                },
                                     <tagErd:requestCenterColumn></tagErd:requestCenterColumn>
                         ]
                      },

<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>
	
					{
						xtype: 'panel',
						layout: 'border',
						border : false,
						title : '메모',
						items : [
							{
								region: 'north',
								title: '검색조건',
								height : (27*2) + 22,
								border : false,
								xtype : 'formPanel_ux',
								id : 'memoForm',
								layout: { type: 'table' , columns: 2 },
								items : [
									<tagErd:itemText type="textfield_ux" label="메모" name="WORDS" value="" placeholder="';'로 구분하면 다건조회 가능">
										listeners : {
											'render' : function(cmp) {
												cmp.getEl().on('keypress', function(e) {
													if (cmp.value != '' && e.getKey() == e.ENTER) {
														var me = this;
														var store = Ext.getStore("memoListStore").load({page : 1, limit : 999999 , params: cmp.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = cmp.up('form').getForm().getFieldValues(false);
													}
												});
											},
										}
									</tagErd:itemText>
									<%-- tagErd:itemCheckbox type="checkbox_ux" name="EXACT_YN" boxLabel="정확히 일치하는 테이블" value="Y" checked="false" --%><%-- /tagErd:itemCheckbox --%>
								],
								bbar : ['->',
								   <tagErd:button type="button" label="검색" iconCls="search" cls="btn_segmentedbutton">
									   listeners : { 
										   click : function(_this, e, eOpts) { 
											   if( this.up('form').getForm().isValid() ) {
												   var me = this;
												   //console.log( me.up('form').getValues )
												   var store = Ext.getStore("memoListStore").load({page : 1, limit : 999999 , params: me.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = me.up('form').getForm().getFieldValues(false);
											   }
										   }
										}
								  </tagErd:button>
								]
							}, {
								xtype : 'gridpanel',
								columnLines: true,
								region: 'center',
								rowLines : true,
								collapsible: false,
								id : 'rightMemo_gridpanel',
								title : '메모 목록',
								plugins: [
									{
										ptype: 'cellediting',
										clicksToEdit: 1
									},
									'gridfilters'
								],
								scrollable:true,
								<tagErd:store type="store" id="memoListStore" idProperty="MEMO_KEY" url="/entity/data/memoList.do" rootProperty="data" params="" autoLoad="true">

								</tagErd:store>
								tbar : ['->',
									<tagErd:button type="button" label="리로드" iconCls="search" cls="btn_segmentedbutton">
										listeners : {
											click : function(_this, e, eOpts) { 
												var store = Ext.getStore("memoListStore");
												store.reload();
											}
										}
									</tagErd:button>
									<tagErd:button type="button" label="메모 삭제" iconCls="search" id="erdRightMemoDelete" cls="btn_segmentedbutton">
										disabled : ${sessionScope._sessionVO.notModelerRole} ,
										listeners : {
											click : function(_this, e, eOpts) { 
												var grid = Ext.getCmp("rightMemo_gridpanel");
												var selectedRecords = grid.getSelectionModel().getSelection();
												for( var i=0; i < selectedRecords.length; i++) {
													if( selectedRecords[i].get("WORD_ID") == null || selectedRecords[i].get("WORD_ID") == ""){
														grid.getStore().remove(selectedRecords[i]);
													} else {
														selectedRecords[i].set("USE_YN", "N");
													}
												}
											}
										}
									</tagErd:button>
									<tagErd:button type="splitbutton" label="메모 추가" iconCls="search" id="erdRightMemoAdd" cls="btn_segmentedbutton">
										disabled : ${sessionScope._sessionVO.notModelerRole} ,
										listeners : {
											click : function(_this, e, eOpts) { 
												
												var store = Ext.getStore("memoListStore");
												
												var grid = Ext.getCmp("rightMemo_gridpanel");
												var selectedRecord = grid.getSelectionModel().getSelection()[0];
												
												var row = -1 ; // grid.store.indexOf(selectedRecord);
												/*
												var store = Ext.getStore("memoListStore");
												if( row < 0 ) {
													row = store.getTotalCount();
													if( row < 0 ) {
													   row = 0;
													}
												}
												*/
												store.insert(row+1, { });
			
											}
										},

										menu: {
											plain: true,
											disabled : ${sessionScope._sessionVO.notModelerRole} ,
											items: [ 
													{text: '3건 추가', id : 'rightMemo_addColumn3',
														disabled : ${sessionScope._sessionVO.notModelerRole} ,
														handler : function(_this, ev) {
															 var grid = Ext.getCmp("rightMemo_gridpanel");
															 var selectedRecord = grid.getSelectionModel().getSelection()[0];
															 var row = -1 ; // grid.store.indexOf(selectedRecord);
															 
															 var store = Ext.getStore("memoListStore");
															 /*
															 if( row < 0 ) {
																 row = store.getTotalCount();
																 if( row < 0 ) {
																	row = 0;
																 }
															 }
															 */
															 for(var i=0; i < 3 ; i++){
																 store.insert(row+i+1, { });
															 }
														}
													},
													{text: '5건 추가', id : 'rightMemo_addColumn5',
														disabled : ${sessionScope._sessionVO.notModelerRole} ,
														handler : function(_this, ev) {
															 var grid = Ext.getCmp("rightMemo_gridpanel");
															 var selectedRecord = grid.getSelectionModel().getSelection()[0];
															 var row = -1 ; // grid.store.indexOf(selectedRecord);
															 
															 var store = Ext.getStore("memoListStore");
															 /*
															 if( row < 0 ) {
																 row = store.getTotalCount();
																 if( row < 0 ) {
																	row = 0;
																 }
															 }
															 */
															 for(var i=0; i < 5 ; i++){
																 store.insert(row+i+1, { });
															 }
														}
													},
													{text: '10건 추가', id : 'rightMemo_addColumn10',
														disabled : ${sessionScope._sessionVO.notModelerRole} ,
														handler : function(_this, ev) {
															 var grid = Ext.getCmp("rightMemo_gridpanel");
															 var selectedRecord = grid.getSelectionModel().getSelection()[0];
															 var row = -1 ; //grid.store.indexOf(selectedRecord);
															 
															 var store = Ext.getStore("memoListStore");
															 /*
															 if( row < 0 ) {
																 row = store.getTotalCount();
																 if( row < 0 ) {
																	row = 0;
																 }
															 }
															 */
															 for(var i=0; i < 10 ; i++){
																 store.insert(row+i+1, { });
															 }
														}
													},
													{text: '다건 추가', id : 'rightMemo_addColumnMulti',
														disabled : ${sessionScope._sessionVO.notModelerRole} ,
														handler : function(_this, ev) {
															Ext.MessageBox.prompt('입력', '추가 할 컬럼 수(숫자만입력, 1~15사이 숫자):', function(btn, text) {
																	var rowCnt = text.replace(/[^0-9]/g,'');
																	
																	if( btn == 'ok') {
																		if( rowCnt > 15 || rowCnt < 1) {
																			Ext.MessageBox.alert('알림', '숫자는 1~15사이의 숫자를 입력하세요.')
																		} else {
																			
																			 var grid = Ext.getCmp("rightMemo_gridpanel");
																			 var selectedRecord = grid.getSelectionModel().getSelection()[0];
																			 var row = -1 ; //grid.store.indexOf(selectedRecord);
																			 
																			 var store = Ext.getStore("memoListStore");
																			 /*
																			 if( row < 0 ) {
																				 row = store.getTotalCount()-1;
																				 if( row < 0 ) {
																					row = 0;
																				 }
																			 }
																			 */
																			 for(var i=0; i < rowCnt ; i++){
																				 store.insert(row+i+1, { });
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
													{text: '공통컬럼 추가', id : 'rightMemo_addColumnCommon',
														disabled : ${sessionScope._sessionVO.notModelerRole} ,
														handler : function(_this, ev) {
															 var store = Ext.getStore("memoListStore");
															 var entity_id = Ext.getCmp('CENTER_RIGHT_TABLE_ENTITY_ID').getValue();
															 
														}
													},
											   ]   
										  },
									</tagErd:button>
									
									<tagErd:button type="button" label="저장" iconCls="search" id="erdRightMemoSave" cls="btn_segmentedbutton">
										disabled : ${sessionScope._sessionVO.notModelerRole} ,
										listeners : {
											click : function(_this, e, eOpts) { 
												var gridColumn = Ext.getCmp("rightMemo_gridpanel");
												gridColumn.submit('changed', '/memo/data/save.do', {
													showSaving : true,
													callback : function(form, success, response) {
														
														var res = Ext.decode(response.responseText);
														
													},
													success : function(batch, option) {
														Ext.MessageBox.hide();
														var store = Ext.getStore("memoListStore");
														store.reload();
														// store.commitChanges();
														// alert('성공');
													},
													failure : function() {
														Ext.MessageBox.hide();
														// alert('실패');
													}
												});
											}
										}
									</tagErd:button>
								],
								columns: [
									{ xtype: 'rownumberer', },
                                    { text: '등록일(시)', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>등록일(시)</div>', dataIndex: 'TRT_DT', width : 80, minWidth : 80, align:'center', filter: {type: 'date', dataIndex: 'TRT_DT'},
                                       renderer : function(value, metaData, record , rowIndex, colIndex, store, view) {
                                          if(Ext.util.Format.date(new Date(),"Y-m-d") == Ext.util.Format.date(value,"Y-m-d")) {
                                               return Ext.util.Format.date(value,"H:i:s");
                                          } else {
                                               return Ext.util.Format.date(value,"Y-m-d");
                                          }
                                       }
                                    },
                                    { text: '상단고정', xtype: 'checkcolumn', dataIndex: 'TOP_YN', width : 60, minWidth : 60, align:'center', menuDisabled : true, resizable : false,  sort : true,
                                    },

                                    { text: '테이블 물리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>테이블 물리 명</div>', dataIndex: 'ENTITY_NM', width : 120, minWidth : 100, align:'center', filter: {type: 'string', dataIndex: 'ENTITY_NM'},
                                    },
                                    { text: '테이블 논리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>테이블 논리 명</div>', dataIndex: 'TABL_NM', width : 120, minWidth : 100, align:'center', filter: {type: 'string', dataIndex: 'TABL_NM'},
                                    },
                                    { text: '등록자', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>등록자</div>', dataIndex: 'USR_NM', width : 100, minWidth : 80, align:'center', filter: {type: 'string', dataIndex: 'USR_NM'},
                                    },
                                    { text: '메모', header: '<div style="text-align:center;width:100%;"><div class="grid-header-textfield"></div><div class="grid-header-filter"></div>메모</div>', dataIndex: 'TABL_DESC', flex : 1, width : 120, minWidth : 100, filter: {type: 'string', dataIndex: 'TABL_DESC'}, cellWrap: true,
                                        
                                        editor :  {
                                            xtype: 'textarea', // 'htmleditor',
                                            grow : true,
                                            enableColors: true,
                                            enableAlignments: false
                                        },
                                        
                                        renderer: function(value, metaData, record , rowIndex, colIndex, store, view) {
                                            var link = new Array();
                                            if( record.get("USE_YN") == "N") {
                                                link.push('<div style="white-space: pre-wrap;"><del>' + (value ? value : '') + '</del></div>');
                                            } else {
                                                link.push('<div style="white-space: pre-wrap;">' + (value ? value : '') + '</div>');
                                            }
                                            return link.join(' ');
                                        },
                                    },
                                    { text: '처리여부', xtype: 'checkcolumn', dataIndex: 'TRT_YN', width : 60, minWidth : 60, align:'center', menuDisabled : true, resizable : false,  sort : true,
                                    },
								]
							}
						]
					},
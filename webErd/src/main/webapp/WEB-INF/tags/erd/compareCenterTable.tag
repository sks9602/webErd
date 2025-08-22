<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>

                    {
                        xtype: 'panel',
                        layout: 'border',
                        border : false,
                        items : [
                            {
                                region: 'north',
                                title: '테이블 검색조건',
                                height : 50+(24*3),
                                xtype : 'formPanel_ux',
                                collapsible : true,
                                id : 'tableForm',
                                border : false,
                                bbar : ['->',
                                        <tagErd:button type="button" label="검색" iconCls="search" cls="btn_segmentedbutton">
                                            listeners : {
                                                click : function(_this, e, eOpts) { 
                                                    if( this.up('form').getForm().isValid() ) {
                                                        var me = this;
                                                        var store = Ext.getStore("entityListStore").load({page : 1, limit : 999999 , params: me.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = me.up('form').getForm().getFieldValues(false);
                                                    }
                                                }
                                            }
                                        </tagErd:button>
                                        <%-- tagErd:button type="button" label="검색" iconCls="search" cls="btn_segmentedbutton">
                                            listeners : {
                                                click : function(_this, e, eOpts) { 
                                                    if( this.up('form').getForm().isValid() ) {
                                                        var me = this;
                                                        var store = Ext.getStore("entityListStore");
                                                        
                                                        store.clearFilter();
                                                        // store.load();
                                                        
                                                        store.filterBy(function(record) {
                                                            var entityNms = Ext.getCmp("LEFT_TABLE_ENTITY_NMS").getValue();
                                                        
                                                            var exactYn   = Ext.getCmp("LEFT_TABLE_EXACT_YN").checked;
                                                            var favorYn   = Ext.getCmp("LEFT_TABLE_FAVOR_YN").checked;
                                                            
                                                            var tablScd = Ext.getCmp("LEFT_TABLE_TABL_SCD").getValue();
                                                            
                                                            var entityNmArr = entityNms.split(";");
                         
                                                            var isFilterd = false;
                                                            
	                                                        if( entityNms == "" && favorYn == false && tablScd == ""  ) {
	                                                            return true;
	                                                        }
	                                                        
	                                                        if(entityNms == "" ) {
	                                                            isFilterd = true;
	                                                        } else {
		                                                        for( var i=0; i < entityNmArr.length; i++) {
	                                                                if( exactYn == true) {
	                                                                    isFilterd = record.get('ENTITY_NM')==entityNmArr[i].toUpperCase() || record.get('TABL_NM')==entityNmArr[i].toUpperCase();
	                                                                } else {
	                                                                    isFilterd = record.get('ENTITY_NM').indexOf(entityNmArr[i].toUpperCase())>=0 || record.get('TABL_NM').indexOf(entityNmArr[i].toUpperCase())>=0;
	                                                                }
		                                                            if( isFilterd ) {
	                                                                    break;
	                                                                }
		                                                        }
		                                                    }
		                                                    
		                                                    if( isFilterd && favorYn == true ) {
		                                                        if( record.get('FAVOR_YN') == "Y" ) {
		                                                            isFilterd = true;
		                                                        } else {
		                                                            isFilterd = false;
		                                                        }
		                                                    }
		                                                    
		                                                    if( isFilterd && tablScd  != "") {
		                                                        if( record.get('TABL_SCD_ALL').indexOf(tablScd) >= 0 ) {
		                                                            isFilterd = true;
		                                                        } else {
                                                                    isFilterd = false;
                                                                }
		                                                    }
		                                                    return isFilterd;
                                                        });
                                                    }
                                                }
                                            }
                                        </tagErd:button --%>
                                ],
                                items : [
                                    <tagErd:itemText type="textfield_ux" label="테이블" id="LEFT_TABLE_ENTITY_NMS" name="ENTITY_NMS" value="" placeholder="';'로 구분하면 다건조회 가능">
                                        listeners : {
                                            'render' : function(cmp) {
                                                cmp.getEl().on('keypress', function(e) {
                                                    if (cmp.value != '' && e.getKey() == e.ENTER) {
                                                        var store = Ext.getStore("entityListStore");
                                                        
                                                        store.clearFilter();
                                                        // store.load();
                                                        
                                                        store.filterBy(function(record) {
                                                            var entityNms = Ext.getCmp("LEFT_TABLE_ENTITY_NMS").getValue();
                                                        
                                                            var exactYn   = Ext.getCmp("LEFT_TABLE_EXACT_YN").checked;
                                                            var favorYn   = Ext.getCmp("LEFT_TABLE_FAVOR_YN").checked;
                                                            
                                                            var tablScd = Ext.getCmp("LEFT_TABLE_TABL_SCD").getValue();
                                                            
                                                            var entityNmArr = entityNms.split(";");
                         
                                                            var isFilterd = false;
                                                            
                                                            if( entityNms == "" && favorYn == false && tablScd == ""  ) {
                                                                return true;
                                                            }
                                                            
                                                            if(entityNms == "" ) {
                                                                isFilterd = true;
                                                            } else {
                                                                for( var i=0; i < entityNmArr.length; i++) {
                                                                    if( exactYn == true) {
                                                                        isFilterd = record.get('ENTITY_NM')==entityNmArr[i].toUpperCase() || record.get('TABL_NM')==entityNmArr[i].toUpperCase();
                                                                    } else {
                                                                        isFilterd = record.get('ENTITY_NM').indexOf(entityNmArr[i].toUpperCase())>=0 || record.get('TABL_NM').indexOf(entityNmArr[i].toUpperCase())>=0;
                                                                    }
                                                                    if( isFilterd ) {
                                                                        break;
                                                                    }
                                                                }
                                                            }
                                                            
                                                            if( isFilterd && favorYn == true ) {
                                                                if( record.get('FAVOR_YN') == "Y" ) {
                                                                    isFilterd = true;
                                                                } else {
                                                                    isFilterd = false;
                                                                }
                                                            }
                                                            
                                                            if( isFilterd && tablScd  != "") {
                                                                if( record.get('TABL_SCD_ALL').indexOf(tablScd) >= 0 ) {
                                                                    isFilterd = true;
                                                                } else {
                                                                    isFilterd = false;
                                                                }
                                                            }
                                                            return isFilterd;
                                                        });
                                                    }
                                                });
                                            },
                                        }
                                    </tagErd:itemText>
                                    <tagErd:itemCheckbox type="checkbox_ux" id="LEFT_TABLE_EXACT_YN" name="EXACT_YN" boxLabel="정확히 일치하는 테이블만 조회" value="Y" checked="false"></tagErd:itemCheckbox>
                                    <tagErd:itemCheckbox type="checkbox_ux" id="LEFT_TABLE_DIFFERENCT_YN" name="DIFFERENCT_YN" boxLabel="차이나는 컬럼만 조회" value="Y" checked="false"></tagErd:itemCheckbox>
                                ]
                           }, 
                           {   xtype : 'gridpanel',
                               region: 'center',
                               columnLines: true,
                               plugins: {
                                    cellediting: {
                                        editing : true,
                                        clicksToEdit: 1
                                    }
                               },
                               id : 'queryLeftTableColumn_gridpanel',
                               title : '테이블',
                               <tagErd:store type="store" id="entityListStore" idProperty="ENTITY_ID" url="/erd/import/compareList.do" rootProperty="data" expanded="true" params="PROJECT_ID : 'PROJECT'">
                                    // fields: store.tag로 이동
                               </tagErd:store>
                               tbar : [
                                   '->',
                                   <tagErd:button type="button" label="저장" iconCls="search" cls="btn_segmentedbutton"  id="btn_tableColumnSave">
			                            disabled : false ,
			                            listeners : {
			                                click : function(_this, e, eOpts) { 
			                                    var gridColumn = Ext.getCmp("queryLeftTableColumn_gridpanel");
			                                    gridColumn.submit('changed', '/entity/data/aliasSave.do', {
			                                        showSaving : true,
			                                        callback : function(form, success, response) {
			                                            
			                                        
			                                            var store = Ext.getStore("entityListStore");
			                                            store.reload();
			                                            Ext.getStore("entityListStore").load({page : 1, limit : 999999 , params: { 'PROJECT_ID' : 'PROJECT' }});
			                                            
			                                            // 테이블+컬럼 재조회 후 filter
			                                            Ext.getStore("tableLayoutStore").load({page : 1, limit : 999999 , params: {}}); 
			                                            Ext.getCmp("LEFT_ALL_TABLE_BTN_SEARCH").fireEvent ( "click", [] ); 
			                                        },
			                                        success : function(batch, option) {
			                                            Ext.MessageBox.hide();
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
                                   { xtype: 'rownumberer'},
                                   //{ header: '<div style="text-align:center;width:100%;">테이블 물리 명</div>', dataIndex: 'ENTITY_NM', flex: 1, minWidth : 120, },
                                   //{ header: '<div style="text-align:center;width:100%;">컬럼 물리 명</div>', dataIndex: 'COLMN_NM', flex: 1, minWidth : 120, },
                                   {
                                      header: 'ERD', columns: [
                                        {header: '<div style="text-align:center;width:100%;">테이블 물리 명</div>', dataIndex: 'ERD_ENTITY_NM', width:120,  minWidth : 120, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_ENTITY_NM") != record.get("DB_ENTITY_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">테이블 논리 명</div>', dataIndex: 'ERD_TABL_NM', width:120, minWidth : 120, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_TABL_NM") != record.get("DB_TABL_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">PK</div>', dataIndex: 'ERD_PK_YN', width:40, minWidth : 40, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_PK_YN") != record.get("DB_PK_YN") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">컬럼 물리 명</div>', dataIndex: 'ERD_COLMN_NM', flex: 1, width:150, minWidth : 120, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_COLMN_NM") != record.get("DB_COLMN_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">컬럼 논리 명</div>', dataIndex: 'ERD_ATTR_NM',  width:120,minWidth : 120, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_ATTR_NM") != record.get("DB_ATTR_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">DATA_TYPE</div>', dataIndex: 'ERD_DATA_TYPE', width:100, minWidth : 100, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_DATA_TYPE") != record.get("DB_DATA_TYPE") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">Not Null</div>', dataIndex: 'ERD_NOTNULL_YN', width:60,  minWidth : 60, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_NOTNULL_YN") != record.get("DB_NOTNULL_YN") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">기본값</div>', dataIndex: 'ERD_DEFAULT_VAL', width:100,  minWidth : 100, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_DEFAULT_VAL") != record.get("DB_DEFAULT_VAL") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">Foreign Key</div>', dataIndex: 'ERD_FK_COLMN_NM', width:120,  minWidth : 60, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_FK_COLMN_NM") != record.get("DB_FK_COLMN_NM") ? "red" : "", value);
                                                
                                            }
                                        },
                                        
                                      ]
                                   },
                                   {
                                      header: 'Excel(DB)', columns: [
                                        {header: '<div style="text-align:center;width:100%;">테이블 물리 명</div>', dataIndex: 'DB_ENTITY_NM', width:120,  minWidth : 120,  
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_ENTITY_NM") != record.get("DB_ENTITY_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">테이블 논리 명</div>', dataIndex: 'DB_TABL_NM', width:120, minWidth : 120, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_TABL_NM") != record.get("DB_TABL_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">PK</div>', dataIndex: 'DB_PK_YN', width:40, minWidth : 40, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_PK_YN") != record.get("DB_PK_YN") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">컬럼 물리 명</div>', dataIndex: 'DB_COLMN_NM', flex: 1, width:150, minWidth : 120, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_COLMN_NM") != record.get("DB_COLMN_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">컬럼 논리 명</div>', dataIndex: 'DB_ATTR_NM',  width:120,minWidth : 120, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_ATTR_NM") != record.get("DB_ATTR_NM") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">DATA_TYPE</div>', dataIndex: 'DB_DATA_TYPE', width:100, minWidth : 100, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_DATA_TYPE") != record.get("DB_DATA_TYPE") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">Not Null</div>', dataIndex: 'DB_NOTNULL_YN', width:60,  minWidth : 60, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_NOTNULL_YN") != record.get("DB_NOTNULL_YN") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">기본값</div>', dataIndex: 'DB_DEFAULT_VAL', width:100,  minWidth : 100, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_DEFAULT_VAL") != record.get("DB_DEFAULT_VAL") ? "red" : "", value);
                                            }
                                        },
                                        {header: '<div style="text-align:center;width:100%;">Foreign Key</div>', dataIndex: 'DB_FK_ENTITY_NM', width:120,  minWidth : 60, 
                                            renderer : function(value, metaData, record , rowIndex, colIndex, store, view ) {
                                                return Ext.String.format("<div style='color:{0}'>{1}</div>", record.get("ERD_FK_COLMN_NM") != record.get("DB_FK_COLMN_NM") ? "red" : "", value);
                                                
                                            }
                                        },
                                        
                                      ]
                                   },
                                ]
                           }
                         ]
                      },
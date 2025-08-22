<%@ tag language="java" pageEncoding="UTF-8"%>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>

               {
                   xtype: 'panel',
                   layout: 'border',
                   title : '전체 변경이력',
                   border : false,
                   items : [
                            {
                                region: 'north',
                                title: '검색조건',
                                height : 122,
                                border : false,
                                xtype : 'formPanel_ux',
                                collapsible : true,
                                id : 'allChangeHistoryForm',
                                layout: { type: 'table' , columns: 2 },
                                bbar : ['->',
                                   <tagErd:button type="button" label="검색" iconCls="search" cls="btn_segmentedbutton">
                                       listeners : { 
                                           click : function(_this, e, eOpts) { 
                                               if( this.up('form').getForm().isValid() ) {
                                                   var me = this;
                                                   //console.log( me.up('form').getValues )
                                                   var store = Ext.getStore("columnAllChangeLogStore").load({page : 1, limit : 999999 , params: me.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = me.up('form').getForm().getFieldValues(false);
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
                                                        var store = Ext.getStore("columnAllChangeLogStore").load({page : 1, limit : 999999 , params: cmp.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = cmp.up('form').getForm().getFieldValues(false);
                                                    }
                                                });
                                            },
                                        }
                                    </tagErd:itemText>
                                    <tagErd:itemCheckbox type="checkbox_ux" name="EXACT_YN" boxLabel="정확히 일치하는 테이블" value="Y" checked="false"></tagErd:itemCheckbox>
                                    <tagErd:itemText type="textfield_ux" label="컬럼 명" name="COLUMN_NMS" value="" placeholder="';'로 구분하면 다건조회 가능">
                                        listeners : {
                                            'render' : function(cmp) {
                                                cmp.getEl().on('keypress', function(e) {
                                                    if (cmp.value != '' && e.getKey() == e.ENTER) {
                                                        var me = this;
                                                        var store = Ext.getStore("columnAllChangeLogStore").load({page : 1, limit : 999999 , params: cmp.up('form').getValues(false, false, false, false)}); store.currentPage = 1; store.params = cmp.up('form').getForm().getFieldValues(false);
                                                    }
                                                });
                                            },
                                        },
                                    </tagErd:itemText>
                                    <tagErd:itemCheckbox type="checkbox_ux" name="EXACT_COLUMN_YN" boxLabel="정확히 일치하는 컬럼" value="Y" checked="false"></tagErd:itemCheckbox>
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
                                                value: Ext.Date.add(new Date(), Ext.Date.DAY, -7) ,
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
                                            {
                                                value : 'N',
                                                name : 'DEFAULT_LOAD',
                                                width : 20,
                                                height : 20,
                                                style : {padding : "0 5 0 5"},
                                                xtype : 'hidden',
                                            },
                                        
                                        ]
                                    },
                                ]
                            },
			                {   xtype : 'gridpanel',
			                    columnLines: true,
                                region: 'center',
			                    id : 'rightAllChangeHistory_gridpanel',
			                    // scrollable:true,
			                    title: '테이블 변경이력',
			                    rowLines : true,
			                    scrollable:true,
			                    plugins: [{
			                        ptype: 'gridfilters'
			                    }],
			                    <tagErd:store type="store" id="columnAllChangeLogStore" idProperty="LOG_ID" url="/project/data/chgAllLogList.do" rootProperty="data" expanded="false" params="DEFAULT_LOAD : 'Y'" autoLoad="true">
			                      // fields: store.tag로 이동
			                    </tagErd:store>
			                    // reference: 'grid1',
			                    tbar : ['->',
			                        <tagErd:button type="button" label="리로드" iconCls="search" cls="btn_segmentedbutton">
			                            listeners : {
			                                click : function(_this, e, eOpts) { 
			                                    var store = Ext.getStore("columnChangeLogStore");
			                                    store.reload();
			                                }
			                            }
			                        </tagErd:button>
			                    ],
			                    columns: [
			                        { xtype: 'rownumberer', },
			                        { text: '변경 일시', header: '<div style="text-align:center;width:100%;">변경 일시</div>',dataIndex: 'TRT_DT_FMT', align : 'center', width : 120, hidden : false,  sort : true,},
                                    { text: '테이블 논리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>테이블 논리 명</div>',dataIndex: 'TABL_NM', align : 'left', width : 100, hidden : false,  sort : true, filter: {type: 'string', dataIndex: 'TABL_NM'},},
                                    { text: '테이블 물리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>테이블 물리 명</div>',dataIndex: 'ENTITY_NM', align : 'left', width : 100, hidden : false,  sort : true, filter: {type: 'string', dataIndex: 'ENTITY_NM'},},
			                        { text: '구분', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>변경 대상</div>',dataIndex: 'CHG_DDL', align : 'center', width : 100, hidden : false,  sort : true, filter: {type: 'string', dataIndex: 'CHG_DDL'},},
			                        { text: '컬럼 물리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>컬럼 물리 명</div>',dataIndex: 'ATTR_NM', align : 'left', width : 100, hidden : false,  sort : true, filter: {type: 'string', dataIndex: 'ATTR_NM'},},
			                        { text: '컬럼 논리 명', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>컬럼 논리 명</div>',dataIndex: 'COLMN_NM', align : 'left', width : 100, hidden : false,  sort : true, filter: {type: 'string', dataIndex: 'COLMN_NM'},},
			                        { text: '변경 내용', header: '<div style="text-align:center;width:100%;"><div class="grid-header-filter"></div>변경 내용</div>', align : 'left', dataIndex: 'CHG_CTNT_ABR', width : 100,  sort : false, flex : 1, filter: {type: 'string', dataIndex: 'CHG_CTNT_ABR'},},
			                    ]
			                }, 
			          ]
			      }
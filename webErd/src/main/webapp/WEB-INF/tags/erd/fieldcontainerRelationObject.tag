<%@ tag language="java" pageEncoding="UTF-8"%>

<%@attribute name="idx"           type="java.lang.String" required="true"%>


       {
            xtype: 'fieldcontainer',
            fieldLabel: '상위테이블/관계',
            labelSeparator : '',
            layout: 'hbox',
            id : 'RELATION_FS_${idx}',
            padding : '0 0 1 0',
            style : {padding : "0 3 0 1"},
            labelWidth : 95,
            combineErrors: true,
            defaultType: 'textfield',
            colspan : 2,
            defaults: {
                hideLabel: 'true'
            },
        
            items: [                            
                {  
                    fieldLabel : '',
                    xtype: 'combo_ux', 
                    //cls : 'x-entity-down x-form-item-label x-form-item-label-required',
                    name: 'RELATION_DCD_${idx}',
                    id : 'RELATION_DCD_${idx}',
                    idx : ${idx},
                    msgTarget: 'side',
                    style : {padding : "0 5 0 0"},
                    allowBlank: true,
                    queryMode: 'local', // remote
                    anyMatch: true,
                    minChar : 2,
                    anchor: '100%',
                    value : '',
                    width : 100,
                    // flex: 5,
                    valueField : 'VALUE',
                    displayField: 'NAME',
                    forceSelection: true,
                    editable: true,
                    autocomplete: false,
                    filterPickList: true,
                    store : Ext.create('Ext.data.Store', {
                        fields: ['VALUE', 'NAME'],
                        data : [
                            {"VALUE":"", "NAME":"미선택"},
                            {"VALUE":"ADD", "NAME":"관계추가"},
                            {"VALUE":"UPD", "NAME":"관계수정"},
                            {"VALUE":"DEL", "NAME":"관계삭제"},
                        ]
                    }),
                    listeners : {
                        change : function(_this, newValue, oldValue, e) {
                            
                            var upEntityStore = Ext.getStore("UP_ENTITY_ID_"+ _this.idx +"store");
                            
                            // Ext.getStore("entityListStore"); // Ext.getStore("UP_ENTITY_ID_"+ _this.idx +"store");
                            var relationTypeStore = Ext.getStore("RELATION_TYPE_"+ _this.idx +"store");
                            
                            Ext.getCmp("RELATION_TYPE_"+_this.idx).setDisabled(false);
                            
                            upEntityStore.clearFilter();
                            relationTypeStore.clearFilter();

                            var entityStartEntity = Ext.getStore("relationParentEntityListStore");
                            console.log( entityStartEntity )
                            
                            upEntityStore.filterBy(function(_record) { 
                                var isExists = false;
                                for( var i=0; i < entityStartEntity.getCount() ; i++) {
                                    if( _record.get("ENTITY_ID") == entityStartEntity.getAt(i).get("START_ENTITY_ID") ) {
                                        isExists = true;
                                        
                                        break;
                                    } 
                                }

                                if( newValue == "ADD") {
                                    return !isExists;
                                } else {
                                    
                                    return isExists;
                                }
                            });
                            
                            Ext.getCmp("RELATION_TYPE_" + _this.idx).setValue("");
                            
                        }
                    },
                }, 
                {  
                    fieldLabel : '상위 테이블명/관계',
                    xtype: 'combo_ux', 
                    //cls : 'x-entity-up x-form-item-label x-form-item-label-required',
                    name: 'UP_ENTITY_ID_${idx}',
                    id : 'UP_ENTITY_ID_${idx}',
                    idx : ${idx},
                    msgTarget: 'side',
                    allowBlank: true,
                    queryMode: 'local', // remote
                    anyMatch: true,
                    minChar : 2,
                    anchor: '100%',
                    value : '',
                    width : 300,
                    // flex: 5,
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
                                '<tpl if="TABL_NM != \'\'">',
                                    '{TABL_NM} ({ENTITY_NM})',
                                '<tpl else>',
                                    '미선택',
                                '</tpl>',
                            '</div>'
                        )
                    },
                    store : Ext.create('Ext.data.Store', {
					    fields: Ext.getStore("entityListStore").getModel().getFields(),
					    id : 'UP_ENTITY_ID_${idx}store',
					    data: Ext.getStore("entityListStore").getData().items.map(record => record.getData())
					}), // Ext.getStore("entityListStore"), 
					/* Ext.create('Ext.data.Store',{
                            idProperty : 'data',
                            id : 'UP_ENTITY_ID_${idx}store',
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
                                       BBBB : 'BBB'
                                   }
                               },
                               root: {
                                    expanded:  true ,
                            },
                    }), */
                    listeners : {
                        
                        change : function(_this, newValue, oldValue, e) {
                            
                            if( newValue == Ext.getCmp("REQEUST_ENTITY_ID").getValue() ) {
                                Ext.getCmp("RELATION_TYPE_"+_this.idx).setValue("relNonIden");
                                // Ext.getCmp("RELATION_TYPE_"+_this.idx).setDisabled(true);
                                Ext.getCmp("RELATION_TYPE_"+_this.idx).setReadOnly(true);
                            } else {
                                // Ext.getCmp("RELATION_TYPE_"+_this.idx).setDisabled(false);
                                Ext.getCmp("RELATION_TYPE_"+_this.idx).setReadOnly(false);
                                
                                var relationTypeStore = Ext.getStore("RELATION_TYPE_"+ _this.idx +"store");
                                var relationDcd = Ext.getCmp("RELATION_DCD_"+_this.idx).getValue();
                                
                                var entityStartEntity = Ext.getStore("relationParentEntityListStore");
                                
                                if( relationDcd == "UPD") {
                                    for(var i=0;i < entityStartEntity.getCount() ; i++) {
                                        var entityStartRecord = entityStartEntity.getAt(i);
                                        if( newValue == entityStartEntity.getAt(i).get("START_ENTITY_ID") ) {
                                            relationTypeStore.filterBy(function(_record) { 
                                                if( entityStartEntity.getAt(i).get("NON_IDEN_YN") == "Y" && _record.get("VALUE") == "relNonIden") {
                                                    return false;
                                                } else if( entityStartEntity.getAt(i).get("RELATION_TYPE") == "rel1toN"
                                                           && entityStartEntity.getAt(i).get("NON_IDEN_YN") == "N" 
                                                           && _record.get("VALUE") == "rel1toN"  ) {
                                                    return false;
                                                } else if( entityStartEntity.getAt(i).get("RELATION_TYPE") == "rel1to1" && _record.get("VALUE") == "rel1to1"  ) {
                                                    return false;
                                                } else if( entityStartEntity.getAt(i).get("RELATION_TYPE") == "rel1to0_1" && _record.get("VALUE") == "rel1to0_1") {
                                                    return false;
                                                } else {
                                                    return true;
                                                }
                                            });
                                        }
                                    }
                                
                                } else if(relationDcd == "DEL") {
                                    for(var i=0;i < entityStartEntity.getCount() ; i++) {
                                        var entityStartRecord = entityStartEntity.getAt(i);
                                        if( newValue == entityStartEntity.getAt(i).get("START_ENTITY_ID") ) {
                                            relationTypeStore.filterBy(function(_record) { 
                                                if( entityStartEntity.getAt(i).get("NON_IDEN_YN") == "Y" && _record.get("VALUE") == "relNonIden") {
                                                    return true;
                                                } else if( entityStartEntity.getAt(i).get("RELATION_TYPE") == "rel1toN"
                                                           && entityStartEntity.getAt(i).get("NON_IDEN_YN") == "N" 
                                                           && _record.get("VALUE") == "rel1toN"  ) {
                                                    return true;
                                                } else if( entityStartEntity.getAt(i).get("RELATION_TYPE") == "rel1to1" && _record.get("VALUE") == "rel1to1"  ) {
                                                    return true;
                                                } else if( entityStartEntity.getAt(i).get("RELATION_TYPE") == "rel1to0_1" && _record.get("VALUE") == "rel1to0_1") {
                                                    return true;
                                                } else {
                                                    return false;
                                                }
                                            });
                                        }
                                    }
                                    
                                    Ext.getCmp("RELATION_TYPE_"+_this.idx).setDisabled(true);
                                }
                                
                            }
                            
                            console.log( _this.getStore().getCount(), _this.getStore().getTotalCount() );
                            /*
							Ext.getStore("relationColumnListStore").load({params : {
					                  "ENTITY_ID" : Ext.getCmp("REQEUST_ENTITY_ID").getValue(),
	                                  "RELATION_DCD_0" : Ext.getCmp("RELATION_DCD_0").getValue(),
	                                  "UP_ENTITY_ID_0" : Ext.getCmp("UP_ENTITY_ID_0").getValue(),
	                                  "RELATION_TYPE_0" : Ext.getCmp("RELATION_TYPE_0").getValue(),
					                  "RELATION_DCD_1" : Ext.getCmp("RELATION_DCD_1").getValue(),
	                                  "UP_ENTITY_ID_1" : Ext.getCmp("UP_ENTITY_ID_1").getValue(),
	                                  "RELATION_TYPE_1" : Ext.getCmp("RELATION_TYPE_1").getValue(),
					                  "RELATION_DCD_2" : Ext.getCmp("RELATION_DCD_2").getValue(),
					                  "UP_ENTITY_ID_2" : Ext.getCmp("UP_ENTITY_ID_2").getValue(),
	                                  "RELATION_TYPE_2" : Ext.getCmp("RELATION_TYPE_2").getValue(),
					                  "RELATION_DCD_3" : Ext.getCmp("RELATION_DCD_3").getValue(),
					                  "UP_ENTITY_ID_3" : Ext.getCmp("UP_ENTITY_ID_3").getValue(),
	                                  "RELATION_TYPE_3" : Ext.getCmp("RELATION_TYPE_3").getValue(),
                                  }
				            });
							relationColumnListStore.on("load",function(_this, _records, _successful, _eOpts) {
							     console.log( _records )
							
							})
                            */
                        }
                    },
                }, 
                {   
                    xtype: 'combo_ux',
                    name: 'RELATION_TYPE_${idx}',
                    id : 'RELATION_TYPE_${idx}',
                    idx : ${idx},
                    allowBlank: true,
                    width : '90',
                    style : {padding : "0 5 0 5"},
                    flex: 1,
                    value : '',
                    valueField : 'VALUE',
                    displayField: 'NAME',
                    store : Ext.create('Ext.data.Store', {
                        fields: ['VALUE', 'NAME'],
                        id : 'RELATION_TYPE_${idx}store',
                        data : [
                            {"VALUE":"", "NAME":"미선택"},
                            {"VALUE":"rel1toN", "NAME":"1:N"},
                            {"VALUE":"rel1to1", "NAME":"1:1"},
                            {"VALUE":"rel1to0_1", "NAME":"1:1/0"},
                            {"VALUE":"relNonIden", "NAME":"1:N(비식별)"},
                        ]
                    }),
                    listeners : {
                        change : function(_this, newValue, oldValue, e) {
                            console.log( _this.idx);
                        }
                    },
                },
                    
            ]
        },
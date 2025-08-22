<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form"%>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<%@ taglib prefix="tagErd"  tagdir="/WEB-INF/tags/erd"%>
<%@ page import="java.util.Locale" %>

<script>if( self != top ) top.location = self.location;</script>
<div id="loading"></div>
<center><br><br><font face='Arial' Size=3><b>Loading ERD.....</b></font><br></center>
<center style="display:none">
<pre>
사용하기 쉬운 온라인 ER 다이어그램 도구로 온라인에서 ER 다이어그램 그리기
    
WEB-ERD는 웹 기반으로 팀원들과 실시간으로 공유하고, ERD변경 신청 및 승인관리, 변경이력 조회가능을 제공하는 ERD관리도구입니다.
또한, 데이터베이스 SQL 쿼리문으로 추출할 수 있는 기능을 제공합니다.

https://www.web-erd.co.kr/에 접속해서 기능을 확인해보세요.
</pre>
</center>

<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, user-scalable=no, height=device-height, viewport-fit=cover, shrink-to-fit=no">
    <meta name="title" content="WEB ERD">
    <meta name="description" content="">
    <meta name="copyrigt" content="">
    <meta name="keywords" content="erd,erd online,online erd,web erd,erd web,er diagram,erd tool,erd editor,무료 온라인 ERD 도구, 무료 온라인 ER 다이어그램 도구, 무료 ER 다이어그램 도구, 무료 온라인 ERD 도구, 온라인으로 ERD 그리기, 무료 온라인 ERD 편집기, 무료 ERD 편집기, 무료 ER 다이어그램, 무료 ERD, ERD 예제, ER 다이어그램 예제">
    <!--  구글광고 -->
    <meta name="google-adsense-account" content="ca-pub-3403334507766304">
    <link rel="icon" href="/favicon.ico" type="image/x-icon">

    <title>WEB ERD</title>
    <script type="text/javascript">window.fiddleSessionId="16191347856604893430";</script><!-- hasCodeToTransform: false --><!-- framework css -->
    <link rel="stylesheet" href="/static/ext/classic/resources/MyApp-all.css">
    <link rel="stylesheet" href="/static/css/erd.css">
    <link rel="stylesheet" href="/static/css/ext.css">

    <!--  구글광고 -->
    <script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-pub-3403334507766304" crossorigin="anonymous"></script>
    
    <script type="text/javascript" src="/static/ext/ext-all.js"></script>

    <script src="https://cdn.jsdelivr.net/npm/@svgdotjs/svg.js@3.0/dist/svg.min.js"></script>

    <link href="https://cdn.jsdelivr.net/npm/svg.select.js@3.0.1/dist/svg.select.min.css" rel="stylesheet"/>
    <link href="https://fonts.googleapis.com/css?family=Nanum+Gothic" rel="stylesheet">
    <link href="https://fonts.googleapis.com/earlyaccess/nanumgothiccoding.css" rel="stylesheet">

    <script src="//code.jquery.com/jquery-3.7.0.min.js" integrity="sha256-2Pmvv0kuTBOenSvLm6bvfBSSHrUJ+3A7x6P5Ebd07/g="  crossorigin="anonymous"></script>
    <script src="//code.jquery.com/ui/1.12.0/jquery-ui.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/crypto-js/4.1.1/crypto-js.min.js"></script>
    <script type="text/javascript" src="https://cdnjs.cloudflare.com/ajax/libs/sockjs-client/1.1.5/sockjs.min.js"></script>

    <script src="/static/js/jQuery/plugin/jquery-minimap.js"></script>
    
    <script src="/static/js/svg/svg.draggable-table.js"></script>
    <script src="/static/js/svg/svg.draggable-resizer.js"></script>

    <script src="/static/js/erd/DrawDataLoad.js"></script>
    <script src="/static/js/erd/DrawSubjectArea.js"></script>
    <script src="/static/js/erd/DrawTable.js"></script>
    <script src="/static/js/erd/DrawRelation.js"></script>
    <script src="/static/js/erd/ErdAppFunction.js"></script>
    <script src="/static/js/erd/ErdDrawFunction.js"></script>
    <script src="/static/js/erd/ErdAuth.js"></script>
    <script src="/static/js/erd/QueryMakeFunction.js"></script>
    <script src="/static/js/erd/Socket.js"></script>
    
    <script src="/static/js/ext-ux/StringUtil.js"></script>
    <script src="/static/js/ext-ux/HoMessage.js"></script>
    <script src="/static/js/ext-ux/VType.js"></script>
    <script src="/static/js/ext-ux/ComboTreeGrid-domain.js"></script>
    <script src="/static/js/ext-ux/ComboTreeGrid-dataType.js"></script>
    <script src="/static/js/ext-ux/ComboTree.js"></script>
    <script src="/static/js/ext-ux/ComboTripple.js"></script>
    <script src="/static/js/ext-ux/ComboUx.js"></script>
    <script src="/static/js/ext-ux/FormFieldUx.js"></script>
    <script src="/static/js/ext-ux/FormPanel.js"></script>
    <script src="/static/js/ext-ux/ColumnCheck.js"></script>
    <script src="/static/js/ext-ux/CheckboxGrouping.js"></script>
    <style>
      span.addPopupMenu:before {
        content: "[+]";
      }

      span.addPopupMenuRemove:before {
        content: "[-]";
      }
    /*
    pre {
        background: #303030;
        color: #f1f1f1;
        padding: 10px 16px;
        border-radius: 2px;
        border-top: 4px solid #00aeef;
        -moz-box-shadow: inset 0 0 10px #000;
        box-shadow: inset 0 0 10px #000;
    }
    
    pre div {
        display: block;
        line-height: 1.5rem;
        counter-increment: line;
    }
    pre div:before {
          content: counter(line);
          display: inline-block;
          border-right: 1px solid #ddd;
          padding: 0.5em;
          margin-right: .5em;
          color: #888
    
    }
    */
<!--
로딩화면 만들기
 script type='text/javascript' src='/static/js/loadImg.js'></script>
<script type='text/javascript'>
    $(function(){
        $('img').imgPreload()
    })
</script -->
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- link href="http://maxcdn.bootstrapcdn.com/font-awesome/4.2.0/css/font-awesome.min.css" rel="stylesheet"  -->
    <!--  https://fontawesome.com/search  -->
    <style>

        
    </style>
    
    <script type="text/javascript">
        if (Ext.Loader) {
            Ext.Loader.setPath({
                'Ext.ux' : 'https://cdn.sencha.com/ext/commercial/7.3.0/packages/ux/src',
                // 'Ext.field' : 'http://127.0.0.1:9081/contents/extjs/field'
            });
        }

        
        Ext.override(Ext.panel.Panel, {   // Ext.grid.Panel
            
            getParamData : function(submitType) {
                var params = {};
                var me = this, store = this.getStore();
                var records;
                if( submitType.toLowerCase() == 'changed' ) {
                    records = store.getModifiedRecords();
                    console.log( records );

                    console.log( store.getNewRecords() );
                    // records.push.apply( records, store.getNewRecords() );
                    // or records = records.concat( store.getNewRecords() );
                }
                // selected 된 내용을 submit
                else if( submitType.toLowerCase() == 'checked' ) {
                    records = this.getSelectionModel().getSelection();
                }
                // Grid의 모든 내용을 submit
                else if( submitType.toLowerCase() == 'all' ) {
                    if( !store.getRange || !store.getCount ) {
                        hoAlert('지원되지 않는 형식 제출 방식 입니다.<br/>(submitType을 확인하세요.)');
                        return;
                    }
                    records = store.getRange(0, store.getCount( ) );

                }
                // 이외는 오류
                else {
                    hoAlert('구분자가 정확하지 않습니다.(changed/checked)', Ext.exptyFn, 2000);
                }

                var keys = [], keySet = new Set();
                
                // var fields = records&&records[0]  ? records[0].fields : store.config.fields;
                // var fields = store.config.fields;
                
                if( records&&records[0] ) {
                    for( var i=0; i<records[0].fields.length; i++){
                        if( records[0].fields[i]['name']) {
                            keys.push(records[0].fields[i]['name']);
                            keySet.add(records[0].fields[i]['name']);
                        }
                    }
                }
                
                for( var i=0;i<store.config.fields.length; i++) {
                    if( !keySet.has(store.config.fields[i]['name'])) {
                        keys.push(store.config.fields[i]['name']);
                    }
                }
                
                console.log( keys );
                
                /*
                var fields = [];
                if( records&&records[0] ) {
                    fields = records[0].fields;
                }
                
                for( var i=0; i<fields.length; i++){
                    var isExist = false;
                    if( fields[i]['name'] == 'id' ) {
                        break;
                    }
                    for( var j=0;j<store.config.fields.length; j++) {
                        if( fields[i]['name'] == store.config.fields[j]['name']) {
                            isExist = true;
                        } 
                    }
                    if( !isExist) {
                        fields.push(store.config.fields[j]);
                    }
                }
                
                
                for(var key =0; key< fields.length; key++){
                    if( fields[key]&&fields[key]['name'] ) {
                        console.log( fields[key]['name'] );
                        keys.push(fields[key]['name'] );
                        // keys.push(records[0].fields.get(key)['name'] );
                    }
                }
                */
                /*
                for(var key =0; key< fields.length; key++){
                    console.log( fields[key]['name'] );
                    keys.push(fields[key]['name'] );
                }
                console.log( " records.length : ", records.length)
                */
                
                for(var k=0;k < keys.length;k++){
                    params[keys[k]+"[]"] = params[keys[k]+"[]"]||[];
                    for(var j=0;j < records.length;j++){
                        params[keys[k]+"[]"].push(records[j].get(keys[k]));
                    }
                }
                
                return params;
            },
            /**
             *  submitType
             *     1. 'changed' : Grid중 변경된 내용을 submit
             *     2. 'checked' : Grid중 selected 된 내용을 submit
             *     3. 'all' : Grid의 모든 내용을 submit
             */
            submit : function(submitType, submitUri, option) {
                
                var me = this, store = this.getStore(), noQuestion = (option||{}).noQuestion, records;
                var showSaving = (option||{}).showSaving||false;
                var msgTxt = (option||{}).msgConfirm||'저장하시겠습니까?';
                var paramsArgs = (option||{}).params||{};
                var forceSave = (option||{}).forceSave||false;
                // 변경된 내용을 submit
                if( submitType.toLowerCase() == 'changed' ) {
                    records = store.getModifiedRecords();
                    console.log( records );

                    console.log( store.getNewRecords() );
                    // records.push.apply( records, store.getNewRecords() );
                    // or records = records.concat( store.getNewRecords() );
                }
                // selected 된 내용을 submit
                else if( submitType.toLowerCase() == 'checked' ) {
                    records = this.getSelectionModel().getSelection();
                }
                // Grid의 모든 내용을 submit
                else if( submitType.toLowerCase() == 'all' ) {
                    if( !store.getRange || !store.getCount ) {
                        hoAlert('지원되지 않는 형식 제출 방식 입니다.<br/>(submitType을 확인하세요.)');
                        return;
                    }
                    records = store.getRange(0, store.getCount( ) );

                }
                // 이외는 오류
                else {
                    hoAlert('구분자가 정확하지 않습니다.(changed/checked)', Ext.exptyFn, 2000);
                }

                if( !submitUri || typeof(submitUri) != 'string') {
                    hoAlert('기능이 정확하지 않습니다.', Ext.exptyFn, 2000);
                }

                /*
                 * (내부 함수)
                 * 저장 처리
                 */
                function  fs_submit() {
                    // 변경된 내용을 submit
                    if( submitType.toLowerCase() == 'changed'  ) {
                         
                        store.proxy.writer.params = {  }; // 'p_action_flag' : actionFlag
                        var params = paramsArgs; // 'p_action_flag' : actionFlag

                        var keys = [];

                        var fields = records&&records[0]  ? records[0].fields : store.config.fields;
                        
                        for(var key =0; key< fields.length; key++){
                            console.log( fields[key]['name'] );
                            keys.push(fields[key]['name'] );
                            // keys.push(records[0].fields.get(key)['name'] );
                        }
                        
                        console.log( " records.length : ", records.length)
                        for(var k=0;k < keys.length;k++){
                            params[keys[k]+"[]"] = params[keys[k]+"[]"]||[];
                            for(var j=0;j < records.length;j++){
                                params[keys[k]+"[]"].push(records[j].get(keys[k]));
                            }
                        }
                        /*
                        if( option && option.params ) {
                            for( var x in option.params) {
                                store.proxy.writer.params[x] = option.params[x];
                            }
                        }
                        */
                        // store.proxy.url = submitUri;
                        
                        Ext.applyIf(option||{}, {
                            /*
                            callback : function(batch, option) {
                                if( store.reload ) {
                                    store.reload()
                                }
                            },
                            */
                            success : function(batch, option) {
                                Ext.Msg.alert('Success',  getResultMessageGrid(batch, option)); // batch.operations[0].request.scope.reader.jsonData.message );
                                if( store.commitChanges ) {
                                    store.commitChanges();
                                } else {
                                    /*
                                    if( option && option.params && option.params['CODE'] ) {
                                        store.load({
                                            params: {
                                                'code': option.params['CODE'],
                                                'ROOT': '*'
                                            }
                                        });
                                    }
                                    */
                                }
                            },
                            failure : function(batch, option) {
                                Ext.Msg.alert('Fail',  getResultMessageGrid(batch, option));
                            }
                        });
        
                        option = Ext.applyIf({
                            url: submitUri, // store.proxy.url,
                            method: 'POST',
                            params: params
                        }, option||{});
                        
                        Ext.Ajax.request(option);
                        
                        // store.sync(option);
                    }
                    // selected 된 내용을 submit
                    else if( submitType.toLowerCase() == 'checked' || submitType.toLowerCase() == 'all') {
                        var params = paramsArgs; // 'p_action_flag' : actionFlag

                        var keys = [];
                        
                        for(var key =0; key< records[0].fields.length; key++){
                            keys.push(records[0].fields[key]['name'] );
                            // keys.push(records[0].fields.get(key)['name'] );
                        }
                        for(var k=0;k < keys.length;k++){
                            params[keys[k]+"[]"] = params[keys[k]+"[]"]||[];
                            for(var j=0;j < records.length;j++){
                                params[keys[k]+"[]"].push(records[j].get(keys[k]));
                            }
                        }
                        option = Ext.applyIf({
                            url: submitUri, // store.proxy.url,
                            method: 'POST',
                            params: params
                        }, option||{});

                        Ext.applyIf(option, {
                            success : function(response) {
                                Ext.Msg.alert('Success',  response.responseText.message );

                                store.commitChanges();
                            },
                            failure : function(response) {
                                Ext.Msg.alert('Fail',  response.responseText.message );
                            }
                        });

                        Ext.Ajax.request(option);
                    }
                }
                if( records.length > 0 || forceSave ) {
                    // 묻지 않고 바로 저장..
                    if (noQuestion) {
                        // 저장 처리 (내부 함수)
                        fs_submit()
                    } else {
                        hoConfirm( msgTxt , function(btn, text, opt) {
                            if( btn == 'yes' ) {
                                var mBox = Ext.MessageBox;
                                if( showSaving ) {
                                    Ext.MessageBox.show({
                                           msg: 'Saving your data, please wait...',
                                           progressText: 'Saving...',
                                           width:300,
                                           wait:true,
                                           waitConfig: {interval:200},
                                           icon:'ext-mb-download', //custom class in msg-box.html
                                           iconHeight: 50
                                    });
                                }
                                
                                // 저장 처리 (내부 함수)
                                fs_submit();
                                /*
                                setTimeout(function(){
                                    Ext.MessageBox.hide();
                                }, 300);
                                */
                            }
                        });
                    }
                } else {
                    // 묻지 않고 바로 저장..
                    if (noQuestion) {
                        Ext.create('widget.uxNotification', {
                            title: '알림',
                            position: 'br',
                            manager: 'form1',
                            iconCls: 'ux-notification-icon-error',
                            autoCloseDelay: 3000,
                            spacing: 20,
                            html: '변경된 내용이 없습니다.'
                        }).show();
                    } else {
                        hoAlert('변경된 내용이 없습니다.', Ext.exptyFn, 2000, this.getId());
                        // checkbox에 선택하라는 경고...
                        if( submitType == 'checked' ) {
                            var column = this.down('gridcolumn');
                            // Ext.get(column.getId() + '-titleEl').frame('blue', 1, 0.2).frame('blue', 1, 0.2);
                            Ext.get(column.getId()).frame('blue', 1, 0.2).frame('blue', 1, 0.2);
                        }
                    }
                }
            },
            getSelectedRecords : function() {
                return this.getSelectionModel().getSelection();
            },
            getNewRecords : function() {
                var store = this.getStore();
                return store.getNewRecords();
            },
            getModifiedRecords : function() {
                var store = this.getStore();
                return store.getModifiedRecords();
            },
            getRemovedRecords : function() {
                var store = this.getStore();
                return store.getRemovedRecords();
            },
            getTouchedRecords : function() {
                var store = this.getStore(), records = new Array;
                records.concat( store.getNewRecords() );
                records.concat( store.getModifiedRecords() );
                records.concat( store.getRemovedRecords() );
                return records;
            }
        });
        
        Ext.override(Ext.TabPanel, {
            setTabTitle: function( tabNo, newTitle ) {
                var _this = this;
                console.log( _this, _this.xtype, _this.items.items[tabNo] )
                // make sure we have a number and tab exists
                if( tabNo>=0 && !Ext.isEmpty( _this.items.items[tabNo]) ) {
                    var tabEl = _this.items.items[tabNo]; // walk down dom, update title span
                    Ext.getDom(tabEl).tab.btnEl.dom.innerText = newTitle; 
                }
             }
        });
        
        
        </script>

    <script>
    var relationFieldcontainerIdx = 0;
    
    var columnListStore = Ext.create('Ext.data.Store', {
            storeId: 'columnListStore',
            idProperty : 'data',

            fields: [
                
                { name : 'APLY_DT', type : 'string', format : '' },
                { name : 'APLY_USR_UID', type : 'string', format : '' },
                { name : 'ATTR_NM', type : 'string', format : '' },
                { name : 'COLMN_DESC', type : 'string', format : '' },
                { name : 'COLMN_ID', type : 'string', format : '' },
                { name : 'COLMN_NM', type : 'string', format : '' },
                { name : 'COLMN_SCD', type : 'string', format : '' },
                { name : 'COLMN_SCD_NM', type : 'string', format : '' },
                { name : 'COLOR', type : 'string', format : '' },
                { name : 'DATA_TYPE', type : 'string', format : '' },
                { name : 'DEFAULT_VAL', type : 'string', format : '' },
                { name : 'DML_DT', type : 'string', format : '' },
                { name : 'DML_DT_FMT', type : 'string', format : '' },
                { name : 'DML_TCD', type : 'string', format : '' },
                { name : 'DML_TCD_NM', type : 'string', format : '' },
                { name : 'DOMAIN_ID', type : 'string', format : '' },
                { name : 'DTYPE', type : 'string', format : '' },
                { name : 'ENTITY_ID', type : 'string', format : '' },
                { name : 'FK_COLMN_ID', type : 'string', format : '' },
                { name : 'FK_ENTITY_ID', type : 'string', format : '' },
                { name : 'FK_ENTITY_NM', type : 'string', format : '' },
                { name : 'ID', type : 'string', format : '' },
                { name : 'LEN1', type : 'string', format : '' },
                { name : 'LEN2', type : 'string', format : '' },
                { name : 'NOTNULL_YN', type : 'string', format : '' },
                { name : 'NOTNULL_YN_BOOL', type : 'bool', format : '' },
                { name : 'NUMB_MTH', type : 'string', format : '' },
                { name : 'PK_YN', type : 'string', format : '' },
                { name : 'PK_YN_BOOL', type : 'bool', format : '' },
                { name : 'SEQ', type : 'string', format : '' },
                { name : 'TABL_SCD_030', type : 'bool', format : '' },
                { name : 'TABL_SCD_040', type : 'bool', format : '' },
                { name : 'TABL_SCD_050', type : 'bool', format : '' },
                { name : 'TABL_SCD_060', type : 'bool', format : '' },
                { name : 'TABL_SCD_070', type : 'bool', format : '' },
                { name : 'TRT_DT', type : 'string', format : '' },
                { name : 'TRT_USR_UID', type : 'string', format : '' },
                { name : 'UP_ENTITY_ID', type : 'string', format : '' },
                { name : 'USE_YN', type : 'string', format : '' },
                { name : 'VERSN', type : 'string', format : '' },
            ],
            
            autoLoad:  true ,
            proxy : {
                   type : 'ajax',
                   url : '/entity/data/columnList.do',
                   reader : {
                       type : 'json',
                       rootProperty : 'data',
                       totalProperty: 'totalCount' 
                   },
                   extraParams: {
                       ENTITY_ID : Ext.getCmp("REQEUST_ENTITY_ID") ? Ext.getCmp("REQEUST_ENTITY_ID").getValue() : ""
                   }
               },
               root: {
                    expanded:  false ,
            },
        });

    var entityStore = Ext.create('Ext.data.Store',{
            // xtype : 'store',
            storeId: 'entityListStore',
            idProperty : 'data',
            fields: [
                { name : 'ALIAS_NM', type : 'string', format : '' },
                { name : 'APLY_DT', type : 'string', format : '' },
                { name : 'APLY_USR_UID', type : 'string', format : '' },
                { name : 'COLUMN_CNT', type : 'int', format : '' },
                { name : 'DML_DT', type : 'string', format : '' },
                { name : 'DML_TCD', type : 'string', format : '' },
                { name : 'DML_TCD_NM', type : 'string', format : '' },
                { name : 'ENTITY_ID', type : 'string', format : '' },
                { name : 'ENTITY_NM', type : 'string', format : '' },
                { name : 'ENTITY_TCD', type : 'string', format : '' },
                { name : 'FAVOR_YN', type : 'string', format : '' },
                { name : 'PROJECT_ID', type : 'string', format : '' },
                { name : 'TABL_DESC', type : 'string', format : '' },
                { name : 'TABL_NM', type : 'string', format : '' },
                { name : 'TABL_SCD', type : 'string', format : '' },
                { name : 'TABL_SCD_030', type : 'bool', format : '' },
                { name : 'TABL_SCD_030_COL_CNT', type : 'int', format : '' },
                { name : 'TABL_SCD_040', type : 'bool', format : '' },
                { name : 'TABL_SCD_040_COL_CNT', type : 'int', format : '' },
                { name : 'TABL_SCD_050', type : 'bool', format : '' },
                { name : 'TABL_SCD_050_COL_CNT', type : 'int', format : '' },
                { name : 'TABL_SCD_060', type : 'bool', format : '' },
                { name : 'TABL_SCD_060_COL_CNT', type : 'int', format : '' },
                { name : 'TABL_SCD_070', type : 'bool', format : '' },
                { name : 'TABL_SCD_070_COL_CNT', type : 'int', format : '' },
                { name : 'TABL_SCD_ALL', type : 'string', format : '' },
                { name : 'TABL_SCD_NM', type : 'string', format : '' },
                { name : 'TRT_DT', type : 'string', format : '' },
                { name : 'TRT_USR_UID', type : 'string', format : '' },
                { name : 'USE_YN', type : 'string', format : '' },
                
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
                       INCLUDE_REQUEST_ENTITY : 'Y'
                   }
               },
               root: {
                    expanded:  true ,
            },
        });
    
    entityStore.on("load", function( _this, records, successful, operation, eOpts )  {
        Ext.getStore("requestCenterTableStore").loadData(records);
        Ext.getStore("UP_ENTITY_ID_0store").loadData(records);
        Ext.getStore("UP_ENTITY_ID_1store").loadData(records);
        Ext.getStore("UP_ENTITY_ID_2store").loadData(records);
        Ext.getStore("UP_ENTITY_ID_3store").loadData(records);
    })
    
    var relationColumnListStore = Ext.create('Ext.data.Store',{
        idProperty : 'data',
        storeId: 'relationColumnListStore',
        fields: [
            { name : 'APLY_DT', type : 'string', format : '' },
            { name : 'APLY_USR_UID', type : 'string', format : '' },
            { name : 'ATTR_NM', type : 'string', format : '' },
            { name : 'COLMN_DESC', type : 'string', format : '' },
            { name : 'COLMN_ID', type : 'string', format : '' },
            { name : 'COLMN_NM', type : 'string', format : '' },
            { name : 'COLMN_SCD', type : 'string', format : '' },
            { name : 'COLMN_SCD_NM', type : 'string', format : '' },
            { name : 'COLOR', type : 'string', format : '' },
            { name : 'DATA_TYPE', type : 'string', format : '' },
            { name : 'DEFAULT_VAL', type : 'string', format : '' },
            { name : 'DML_DT', type : 'string', format : '' },
            { name : 'DML_DT_FMT', type : 'string', format : '' },
            { name : 'DML_TCD', type : 'string', format : '' },
            { name : 'DML_TCD_NM', type : 'string', format : '' },
            { name : 'DOMAIN_ID', type : 'string', format : '' },
            { name : 'DTYPE', type : 'string', format : '' },
            { name : 'ENTITY_ID', type : 'string', format : '' },
            { name : 'FK_COLMN_ID', type : 'string', format : '' },
            { name : 'FK_ENTITY_ID', type : 'string', format : '' },
            { name : 'FK_ENTITY_NM', type : 'string', format : '' },
            { name : 'ID', type : 'string', format : '' },
            { name : 'LEN1', type : 'string', format : '' },
            { name : 'LEN2', type : 'string', format : '' },
            { name : 'NOTNULL_YN', type : 'string', format : '' },
            { name : 'NOTNULL_YN_BOOL', type : 'bool', format : '' },
            { name : 'NUMB_MTH', type : 'string', format : '' },
            { name : 'PK_YN', type : 'string', format : '' },
            { name : 'PK_YN_BOOL', type : 'bool', format : '' },
            { name : 'SEQ', type : 'string', format : '' },
            { name : 'TABL_SCD_030', type : 'bool', format : '' },
            { name : 'TABL_SCD_040', type : 'bool', format : '' },
            { name : 'TABL_SCD_050', type : 'bool', format : '' },
            { name : 'TABL_SCD_060', type : 'bool', format : '' },
            { name : 'TABL_SCD_070', type : 'bool', format : '' },
            { name : 'TRT_DT', type : 'string', format : '' },
            { name : 'TRT_USR_UID', type : 'string', format : '' },
            { name : 'UP_ENTITY_ID', type : 'string', format : '' },
            { name : 'USE_YN', type : 'string', format : '' },
            { name : 'VERSN', type : 'string', format : '' },

        ],
        autoLoad:  false ,
        proxy : {
            type : 'ajax',
            url : '/entity/request/relationColumnList.do',
            reader : {
                type : 'json',
                rootProperty : 'data',
            },
            extraParams: {
            },
        },
     });

    var relationParentEntityListStore = Ext.create('Ext.data.Store',{
        idProperty : 'data',
        storeId: 'relationParentEntityListStore',
        fields: [
            { name : 'START_ENTITY_ID', type : 'string', format : '' },
        ],
        autoLoad:  false ,
        proxy : {
            type : 'ajax',
            url : '/entity/request/relationParentEntityList.do',
            reader : {
                type : 'json',
                rootProperty : 'data',
            },
            extraParams: {
            },
        },
     });
/*
    function fieldcontainerRelationObject(idx) { 
    	relationFieldcontainerIdx ++;
	    var fieldcontainerRelationObject = {
	        xtype: 'fieldcontainer',
	        fieldLabel: '상위테이블/관계',
	        labelSeparator : '',
	        layout: 'hbox',
	        id : 'RELATION_FS_'+idx,
	        padding : '0 0 1 0',
	        style : {padding : "0 3 0 1"},
	        labelWidth : 95,
	        combineErrors: true,
	        defaultType: 'textfield',
	        colspan : relationFieldcontainerIdx <=  4 ? 2 : 3,
	        defaults: {
	            hideLabel: 'true'
	        },
	    
	        items: [                            
                {  
                    fieldLabel : '',
                    xtype: 'combo_ux', // '', // combotipple_ux, tagfield
                    //cls : 'x-entity-down x-form-item-label x-form-item-label-required',
                    name: 'RELATION_DCD_'+idx,
                    id : 'RELATION_DCD_'+idx,
                    idx : idx,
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
                            {"VALUE":"INSERT", "NAME":"관계추가"},
                            {"VALUE":"UPDATE", "NAME":"관계수정"},
                            {"VALUE":"DELETE", "NAME":"관계삭제"},
                        ]
                    }),
                    listeners : {
                        change : function(_this, newValue, oldValue, e) {
                            // console.log( _this.idx);
                        }
                    },
                }, 
	        	{  
                    fieldLabel : '상위 테이블명/관계',
                    xtype: 'combo_ux', // '', // combotipple_ux, tagfield
                    //cls : 'x-entity-up x-form-item-label x-form-item-label-required',
                    name: 'UP_ENTITY_ID_'+idx,
                    id : 'UP_ENTITY_ID_'+idx,
                    idx : idx,
                    msgTarget: 'side',
                    allowBlank: true,
                    queryMode: 'local', // remote
                    anyMatch: true,
                    minChar : 2,
                    anchor: '100%',
                    value : '',
                    width : 300,
                    // flex: 5,
                    valueField : 'ENTITY_NM',
                    displayField: 'TABL_NM',
                    forceSelection: true,
                    editable: true,
                    autocomplete: false,
                    displayTpl: '{TABL_NM} ({ENTITY_NM})',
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
                    store : Ext.create('Ext.data.Store',{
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
                                       BLANK : 'Y'
                                   }
                               },
                               root: {
                                    expanded:  true ,
                            },
                    }),
                    listeners : {
                    	change : function(_this, newValue, oldValue, e) {
                            // console.log( _this.idx);
                    	}
                    },
                }, 
                {   
                    xtype: 'combo_ux',
                    name: 'RELATION_TYPE_'+idx,
                    id : 'RELATION_TYPE_'+idx,
                    idx : idx,
                    allowBlank: true,
                    width : '90',
                    style : {padding : "0 5 0 5"},
                    flex: 1,
                    value : '',
                    valueField : 'VALUE',
                    displayField: 'NAME',
                    store : Ext.create('Ext.data.Store', {
                        fields: ['VALUE', 'NAME'],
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
                            // console.log( _this.idx);
                        }
                    },
                },
//              ** 
//                {  
//	                    fieldLabel : '테이블명',
//	                    xtype: 'combo_ux', // '', // combotipple_ux, tagfield
//	                    //cls : 'x-entity-down x-form-item-label x-form-item-label-required',
//	                    name: 'DOWN_ENTITY_ID',
//	                    id : 'DOWN_ENTITY_ID_'+idx,
//	                    msgTarget: 'side',
//	                    style : {padding : "0 5 0 0"},
//	                    allowBlank: true,
//	                    queryMode: 'local', // remote
//	                    anyMatch: true,
//	                    minChar : 2,
//	                    anchor: '100%',
//	                    value : '',
//	                    width : 200,
//	                    // flex: 5,
//	                    valueField : 'ENTITY_NM',
//	                    displayField: 'TABL_NM',
//	                    forceSelection: true,
//	                    editable: true,
//	                    autocomplete: false,
//	                    displayTpl: '{TABL_NM} ({ENTITY_NM})',
//	                    filterPickList: true,
//	                    listConfig: {
//	                        itemTpl: new Ext.XTemplate(
//	                            '<div>',
//	                            '{ENTITY_NM} -- {TABL_NM}',
//	                            '</div>'
//	                        )
//	                    },
//	                    store : Ext.getStore("entityListStore"),
//	                }, 
//	                **
//	                **
//	                {
//	                    xtype: 'button',
//	                    text: '+',
//	                    handler: addFieldcontainerRelationObject
//	                },
//                    {
//                        xtype: 'button',
//                        text: '-',
//                        disabled : relationFieldcontainerIdx <=  4 ? true : false,
//                        visible : relationFieldcontainerIdx <=  4 ? false : true,
//                        handler: removeFieldcontainerRelationObject
//                    },
//                   ** 
//	                
	                ]
	            };
	    return  fieldcontainerRelationObject;
    }
*/

    function addFieldcontainerRelationObject(btn) {
        var form = btn.up('form'); // this is a better approach

        var xtypeCounts = {};
        
        form.items.each(function(item) {
            var xtype = item.xtype;
            if (!xtypeCounts[xtype]) {
                xtypeCounts[xtype] = 0;
            }
            xtypeCounts[xtype]++;
        });
        
        // form.setHeight(53+(23*3) + (xtypeCounts.fieldcontainer*23))
        form.add(fieldcontainerRelationObject());
    	
    }
    
    function removeFieldcontainerRelationObject(btn) {
        var form = btn.up('form'); // this is a better approach
        
        var fieldcontainer = btn.up('fieldcontainer');
        
        if( fieldcontainer.id == relationFieldcontainerIdx1 ) {
        	return ;
        }
        
        form.remove(fieldcontainer.id, false);
       
        var xtypeCounts = {};

        form.items.each(function(item) {
            var xtype = item.xtype;
            if (!xtypeCounts[xtype]) {
                xtypeCounts[xtype] = 0;
            }
            xtypeCounts[xtype]++;
        });
        
        // form.setHeight(53+(23*3) + (xtypeCounts.fieldcontainer*23))	
    }
            
    Ext.onReady(function() {
        
        Ext.create('Ext.container.Viewport', {
            layout: 'border',
            margins: '0 0 0 0',
            style : {padding : "0 0 5 0"},
            items: [{
	                region: 'west',
	                margin: '0 0 0 -2',
	                padding : "0 0 0 5",
	                collapsible: true,
	                title: '테이블 신규/변경/삭제 신청 목록',
	                xtype: 'panel',  // TabPanel itself has no title
	                layout: 'card',
	                // layout: 'accordion',
	                id : "TABLE_PANEL",
	                split: true,
	                border: true,
	                width: 600,      // First tab active by default
	                    
	                items: [
	                    <%-- 요청목록 --%>
	                    <tagErd:requestLeftList></tagErd:requestLeftList>
	                ]
	            }, 
                 {  /*
                     region: 'east',
                     margin: '0 0 0 -2',
                     padding : "0 5 0 0",
                     xtype: 'panel', // TabPanel itself has no title
                     collapsible: true,
                     border: true,
                     split: true,
                     autoScroll: true,
                     */

                     region: 'center',
                     margin: '0 0 0 -2',
                     xtype: 'panel', // TabPanel itself has no title
                     border: true,
                     split: true,
                     title: '신규/변경/삭제 신청',
                     id : "rightSqlArea-PANEL",
                     layout: 'fit',
                     items : [
                    	 
                         {
                             xtype: 'panel', 
                             region: 'center',
                             border : true,
                             // layout: 'border',
                             flex:1,
                             // height: viewSize.height-86,
                             
                             id : 'ERD-SUBJECTS-PANEL',
                             layout: 'fit',
                             items : [
                            	 <tagErd:requestCenterTable></tagErd:requestCenterTable>
                             ]
                         }
                     ]
                 },
                 {
                     region: 'east',
                     margin: '0 0 0 -2',
                     title: '테이블+컬럼',
                     xtype: 'panel', // TabPanel itself has no title
                     layout: 'card',
                     collapsible: true,
                     width: 400,      // First tab active by default
                     split: true,
                     border : true,
                     id : "TABLE_COLUMN_PANEL",
                     items: [
                         <tagErd:queryLeftAllTable></tagErd:queryLeftAllTable>
                     ]   
                  }, 

	        ]
	  });

        if (document.all) {
            // document.all.loading.style.visibility='hidden';
            var el = Ext.get("loading"); 
            el.fadeOut({
                   duration: 1000,
                   callback: function () {
                       el.hide();
                   }
            });
            //el.setOpacity(0);
            //el.hide();
        }
        if (document.layers) {
            // document.loading.visibility='hidden';
            var el = Ext.get("loading"); 
            el.fadeOut({
                   duration: 1000,
                   callback: function () {
                       el.hide();
                   }
            });
            //el.setOpacity(0);
            //el.hide();
        }
        if (document.getElementById) {
            // document.getElementById('loading').style.visibility='hidden';
            var el = Ext.get("loading"); 
            el.fadeOut({
                   duration: 1000,
                   callback: function () {
                       el.hide();
                   }
            });
            //el.setOpacity(0);
            //el.hide();
        }

    });

    Ext.on('resize', function() { 
        var viewSize = Ext.getBody().getViewSize();
        
        Ext.get('centerRightTableColumn_gridpanel').setHeight(viewSize.height - (53+(23*3))-32);

        //Ext.get('rightSqlArea-PANEL').setHeight(viewSize.height - (53+(23*3))-32);
        //Ext.get('rightSqlArea').setHeight(viewSize.height-53+(23*3)-32);

    });
    </script>
    

</head>
<body>
    <form name="projectForm" method="post" action="/erd/erd.do">
        <input type="hidden" name="PROJECT_ID" value=""/>
        <input type="hidden" name="CURRENT_ERD_YN" value=""/>
    </form>
    <form name="projectVersionForm" method="post" action="/erd/erd.do">
        <input type="hidden" name="PROJECT_ID" value="${sessionScope._sessionVO.projectId}"/>
        <input type="hidden" name="NEW_VERSN" value=""/>
    </form>
</body>
</html>
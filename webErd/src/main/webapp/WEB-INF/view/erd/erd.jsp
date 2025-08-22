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
    
WEB-ERD는 웹 기반으로 팀원들과 실시간으로 공유하고, ERD변경 신청 및 승인관리, 변경이력 조회기능을 제공하는 ERD관리도구입니다.
또한, 변경요청 관리 및 DML과 DDL생성 기능을 제공합니다.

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
    <meta name="description" content="온라인에서 ER 다이어그램 관리합니다.">
    <meta name="copyrigt" content="">
    <meta name="robots" content="index, follow">
    <meta name="keywords" content="erd,erd online,online erd,web erd,erd web,er diagram,erd tool,erd editor,무료 온라인 ERD 도구, 무료 온라인 ER 다이어그램 도구, 무료 ER 다이어그램 도구, 무료 온라인 ERD 도구, 온라인으로 ERD 그리기, 무료 온라인 ERD 편집기, 무료 ERD 편집기, 무료 ER 다이어그램, 무료 ERD, ERD 예제, ER 다이어그램 예제">
    <meta property="og:url" content="https://www.web-erd.co.kr">
    <meta property="og:title" content="ERD">
    <meta property="og:type" content="website">
    <meta property="og:image" content="https://www.web-erd.co.kr/static/image/erd.png">
    <meta property="og:description" content="Entity Relationship Diagram">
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
    var drawDataLoad = new DrawDataLoad();
    var erdAuth   = new ErdAuth();
    drawDataLoad.loadData();
    erdAuth.loadData();
    
    <tagErd:itemCode type="ext-js-store" name="DATA_TYPE" cdGrp="DATA_TYPE" firstText="" value=""></tagErd:itemCode>
    /*
    // var socket = new WebSocket("ws://www.web-erd.co.kr/ws/chat");
    var socket = new WebSocket("ws://127.0.0.1:9273/ws/chat");

    var roomId = '${sessionScope._sessionVO.projectId}', userNm = '${sessionScope._sessionVO.usrNm}';

    function socketEnterRoom(ws){
        // if (!isOpen(ws)) return;
        var jsonMsg =  {"type" : "ENTER", "roomId": roomId , "sender": userNm , "message": ""};
        ws.send(JSON.stringify(jsonMsg));
    }

    socket.onopen = function (e) {
        // 
        socketEnterRoom(socket);
    };

    function socketStartEdit() {
        if (!isOpen(socket)) return;
        
        var jsonMsg =  {"type" : "START", "roomId": roomId , "sender": userNm , "message": ""};
        socket.send(JSON.stringify(jsonMsg));
    }
    
    function isOpen(ws) { 
        console.log( ws.readyState, ws.OPEN );
        return ws.readyState === ws.OPEN ;
    }
    
    socket.onmessage = function (e) {
        // alert( e.data );
        var json = Ext.JSON.decode(e.data);
        console.log(json);
        if( json.type == "START" || json.type == "END" ) {
            Ext.Msg.alert('안내',  Ext.JSON.decode(e.data).message , function() {
                
            });
        }
    }

    socket.onclose = function (e) {
        console.log( '연결 끊김' )
    }

    function socketSendMessage( msg) {
        if (!isOpen(socket)) return;
        
        var jsonMsg = {"type" : "TALK", "roomId": roomId , "sender": userNm, "message": msg};
        socket.send(JSON.stringify(jsonMsg));
    }
    
    function socketEndEdit() {
        if (!isOpen(socket)) return;
        
        var jsonMsg =  {"type" : "END", "roomId": roomId , "sender": userNm , "message": ""};
        socket.send(JSON.stringify(jsonMsg));
    }
    
    function socketExitRoom() {
        if (!isOpen(socket)) return;
        var jsonMsg = {"type" : "QUIT", "roomId": roomId , "sender": userNm, "message": ""};
        
        socket.send(JSON.stringify(jsonMsg));
    }

    window.onbeforeunload = function() {
        socketExitRoom();
    };
    */
    Ext.onReady(function() {
        <%-- 로그인 하지 않은 경우 로그인 창 --%>
        <c:if test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
            ErdAppFunction.loginWindow(true);
        </c:if>
        
        var viewSize = Ext.getBody().getViewSize();     
        
        Ext.create('Ext.container.Viewport', {
            layout: 'border',
            margins: '0 0 0 0',
            style : {padding : "0 5 0 5"},
            items: [{
                region: 'north',
                
                border: false,
                margin: '0 0 0 0', // '5 5 5 5',
                items: [
                    {   xtype : 'panel',
                        html: '<h3 id="erd-title" class="x-panel-header"><c:if test="${sessionScope._sessionVO.projectNm != null }">${sessionScope._sessionVO.projectNm}</c:if></h3>',
                        dock: 'bottom',
                        bbar : [ 
                        	    <c:if test="${sessionScope._sessionVO.auth == 'MANAGER' || sessionScope._sessionVO.auth == 'MODELER'}">
                                {text: '현재 조회중인 버전:',  xtype: 'tbtext',
                                 }
                                 ,Ext.create('Ext.form.ComboBox', {
                                	 id : 'topVersionComboBox',
                                     store: {
                                         storeId : 'versnComboListStore',
                                         fields: [ {name : 'VERSN' , type : 'int'}, 
                                        	       {name:'VERSN_NM' , type : 'string'} 
                                         ],
                                         autoLoad: true,
                                         proxy : {
                                               type : 'ajax',
                                               url : '/project/data/versnList.do',
                                               reader : {
                                                   type : 'json',
                                                   rootProperty : 'data',
                                                   totalProperty: 'totalCount' 
                                               },
                                               extraParams: {
                                                   
                                               },
                                         },
                                     },
                                     /* 
                                     Ext.create('Ext.data.Store', {
                                         fields: ['VERSN', 'VERSN_NM'],
                                         data : [
                                        	 <c:forEach var="item" items="${versnList}">
                                        	    {"VERSN":"${item.VERSN}", "VERSN_NM":"${item.VERSN_NM}"},
                                        	 </c:forEach>
                                         ]
                                     }), 
                                     */
                                     queryMode: 'local',
                                     value : ${sessionScope._sessionVO.version},
                                     valueField: 'VERSN',
                                     tpl: Ext.create('Ext.XTemplate',
                                         '<tpl for=".">',
                                             '<div class="x-boundlist-item">{VERSN_NM}</div>',
                                         '</tpl>'
                                     ),
                                     displayTpl: Ext.create('Ext.XTemplate',
                                         '<tpl for=".">',
                                             '{VERSN_NM}',
                                         '</tpl>'
                                     ), 
                                     listeners : {
                                    	 change : function(_this, newValue, oldValue, evt) {
                                    		if( newValue != oldValue ) {
	                                    		var doc = document.projectVersionForm;
	                                    		
	                                    		doc.NEW_VERSN.value = newValue;
	                                    		
	                                    		doc.target = '_self';
	                                    		doc.submit();
                                    		}
                                    	 }
                                     }
                                 })   
                                 , '|'
                                ,{text: '백업 버전 목록', id: 'topListVersion',
                                    handler : function() {
                                        var project_id = ''; 
                                        var _animateTarget = 'topListVersion';
                                        ErdAppFunction.listVersionWindow( _animateTarget);
                                    }
                                 }
                                 , '|',
                                </c:if>
                                {text: '프로젝트 관리', 
                                	/*
                                    handler : function() {
                                        var project_id = ''; 
                                        var _animateTarget = 'topAddProject';
                                        ErdAppFunction.addProjectWindow(project_id, _animateTarget);
                                    },
                                    */
                                    menu : [
                                    	{text: '프로젝트 신규등록', id: 'topAddProject', 
                                    		  handler: function() { 
                                    			  var project_id = ''; 
                                    			  var _animateTarget = 'topAddProject';
                                    			  ErdAppFunction.addProjectWindow(project_id, _animateTarget);
                                    		  } 
                                        },
                                        <c:if test="${sessionScope._sessionVO.usrUid != null && sessionScope._sessionVO.usrUid != 'GUEST' }">
                                        {text: '프로젝트 수정', id: 'topEditProject', 
                                            handler : function() {
                                                ErdAppFunction.editProjectWindow('${sessionScope._sessionVO.projectId}', 'topEditProject');
                                            },
                                        },
                                        </c:if>
                                        {text: '프로젝트 공유신청', id: 'topApplyProject', 
                                            handler : function() {
                                                var _animateTarget = 'topApplyProject';
                                                ErdAppFunction.applyProjectWindow(_animateTarget);
                                            },
                                         },
                                         {text: '프로젝트 목록 열기', id: 'topListProject', 
                                             handler : function() {
                                                 ErdAppFunction.listProjectWindow();
                                             },
                                          },
                                          <%-- 로그인 한 경우 로그인 창 --%>
                                          {text: '프로젝트 참여자 관리', id: 'topManagerUserList', 
                                             handler : function() {
                                                 var _animateTarget = 'topManagerUserList';
                                                 ErdAppFunction.managerUserListWindow(_animateTarget);
                                             },
                                          },
                                    ]
                                  },
                                  <c:if test="${sessionScope._sessionVO.auth == 'MANAGER' || sessionScope._sessionVO.auth == 'MODELER'}">
                                  '|',
                                  {text: '엑셀자료 Import', 
                                	menu : [
			                                  {text: '테이블레이아웃 Import', id: 'topExcelImportLayout', 
			                                            handler : function() {
			                                            	<c:choose>
			                                            	   <c:when test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
			                                            	       Ext.Msg.alert(
			                                                           '오류',
			                                                           'Guest계정은 Impoert할 수 없습니다.<br/>로그인 후 사용해주세요.'
			                                                       ); 
			                                            	   </c:when>
			                                                   <c:otherwise>
			                                                       var _animateTarget = 'topExcelImportLayout';
			                                                       ErdAppFunction.importLayoutExcelWindow(_animateTarget);
			                                                   </c:otherwise>
			                                            	</c:choose>
			                                            },
			                                  }, 
			                                  {
			                                	  text: 'ERD와 엑셀자료 비교', 
			                                      menu : [
			                                    	  {text: 'Step-1) ERD와 비교할 자료 UPLOAD', id: 'topExcelImportCompare', 
		                                                  handler : function() {
		                                                      <c:choose>
		                                                         <c:when test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
		                                                             Ext.Msg.alert(
		                                                                 '오류',
		                                                                 'Guest계정은 Impoert할 수 없습니다.<br/>로그인 후 사용해주세요.'
		                                                             ); 
		                                                         </c:when>
		                                                         <c:otherwise>
		                                                             var _animateTarget = 'topExcelImportCompare';
		                                                             ErdAppFunction.importCompareExcelWindow(_animateTarget);
		                                                         </c:otherwise>
		                                                      </c:choose>
		                                                  },
		                                              }, 
		                                              {text: 'Step-2) ERD vs UPLOAD자료 비교', id: 'topCompareErdVSImport', 
		                                                  handler : function() {
		                                                      <c:choose>
		                                                         <c:when test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
		                                                             Ext.Msg.alert(
		                                                                 '오류',
		                                                                 'Guest계정은 Impoert할 수 없습니다.<br/>로그인 후 사용해주세요.'
		                                                             ); 
		                                                         </c:when>
		                                                         <c:otherwise>
		                                                             window.open('/erd/import/compare.do', '_blank');
		                                                         </c:otherwise>
		                                                      </c:choose>
		                                                  },
		                                              }, 
			                                    	]
			                                  }
                                              
                                            ]
                                  },
                                  </c:if>
                                  '|',
                                  {text: '쿼리 Maker', id: 'topSqlQueryMaker', 
                                     handler : function() {
	                                     <c:choose>
	                                         <c:when test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
	                                             Ext.Msg.alert(
	                                                 '오류',
	                                                 'Guest계정은 Impoert할 수 없습니다.<br/>로그인 후 사용해주세요.'
	                                             ); 
	                                         </c:when>
	                                         <c:otherwise>
	                                             window.open('/erd/query.do', '_query_maker');
	                                         </c:otherwise>
	                                      </c:choose>
                                     },
                                  },
                                  '|',
                                  {text: 'DB모델 신규/변경요청', id: 'topErdRequest', 
                                     handler : function() {
                                         <c:choose>
                                         <c:when test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
                                             Ext.Msg.alert(
                                                 '오류',
                                                 'Guest계정은 Impoert할 수 없습니다.<br/>로그인 후 사용해주세요.'
                                             ); 
                                         </c:when>
                                         <c:otherwise>
                                         window.open('/erd/request.do', '_db_request');
                                         </c:otherwise>
                                      </c:choose>
                                    	 
                                     },
                                  },
                                  '|',
                                  {text: '프로젝트 일정관리', id: 'topProjectPms', 
                                      handler : function() {
                                          <c:choose>
                                          <c:when test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
                                              Ext.Msg.alert(
                                                  '오류',
                                                  '로그인 후 사용해주세요.'
                                              ); 
                                          </c:when>
                                          <c:otherwise>
                                             window.open('/pms/pms.do', '_pms_management');
                                          </c:otherwise>
                                       </c:choose>
                                       
                                    	  
                                      },
                                  },
                                  '->',
                                  <c:if test="${sessionScope._sessionVO.usrUid == null || sessionScope._sessionVO.usrUid == 'GUEST' }">
                                  {text: '회원가입', id: 'topRegistUser', 
                                      handler : function() {
                                          ErdAppFunction.addUserWindow(this.id);
                                      },
                                  },'|',
                                  {text: 'Login', id: 'topLogin', 
                                      handler : function() {
                                          ErdAppFunction.loginWindow(false);
                                      },
                                  },'|',                                
                                  '${sessionScope._sessionVO.usrNm}님, 반갑습니다.',
                                  </c:if>
                                  <%-- 로그인 한 경우 로그인 창 --%>
                                  <c:if test="${sessionScope._sessionVO.usrUid != null && sessionScope._sessionVO.usrUid != 'GUEST' }">
                                  {text: '${sessionScope._sessionVO.usrNm}님의 로그인 정보 변경', id: 'topEditUser', 
                                      handler : function() {
                                          ErdAppFunction.editUserWindow(this.id)
                                      },
                                  },
                                  '|',
                                  {text: 'Logout', id: 'topLogout', 
                                     handler : function() {

                                         Ext.Msg.confirm('확인', '로그아웃하시겠습니까?', function(btn) {
                                             if( btn == 'yes') {
                                                 var response = Ext.Ajax.request({
                                                      async: false,
                                                      url: '/common/login/logout.do',
                                                      params: {
                                                              
                                                      }
                                                  });
                                                 
                                                  console.log( Ext.decode(response.responseText) )
                                                  if( Ext.decode(response.responseText).success == true ) {
                                                      Ext.Msg.alert('성공', '로그아웃되었습니다.', function() {
                                                          self.location.href = '/erd/erd.do';
                                                      });
                                                      
                                                      
                                                  }
                                                  
                                             }
                                         });
                                     },
                                  },
                                  </c:if>
                        ]
                    }
                ]
            }, {
                region: 'west',
                collapsible: true,
                title: '도메인/테이블/업무영역',
                xtype: 'tabpanel', // TabPanel itself has no title
                // layout: 'accordion',
                id : "LEFT-PANEL",
                split: true,
                border: true,
                width: 350,   // First tab active by default
                listeners : {
                    collapse : function ( _this, eOpts ) {
                        var minimaps = Ext.dom.Query.select("div[id^=minimap]");
                        for(var i=0; i<minimaps.length; i++) {
                            Ext.get(minimaps[i].id).setLeft(30+35);
                        }
                        // Ext.get('minimap').setLeft(30+25);
                    },
                    expand : function( _this, eOpts) {
                        var minimaps = Ext.dom.Query.select("div[id^=minimap]");
                        for(var i=0; i<minimaps.length; i++) {
                            Ext.get(minimaps[i].id).setLeft(Ext.getCmp('LEFT-PANEL').getWidth()+35);
                        }
                            // Ext.get('minimap').setLeft(Ext.getCmp('LEFT-PANEL').getWidth()+25);
                    },
                    resize : function( element, info, eOpts ) {
                        var minimaps = Ext.dom.Query.select("div[id^=minimap]");
                        for(var i=0; i<minimaps.length; i++) {
                            Ext.get(minimaps[i].id).setLeft(Ext.getCmp('LEFT-PANEL').getWidth()+35);
                        }
                        // if( element && Ext.get('minimap') ) {
                            // Ext.get('minimap').setLeft(element.getWidth()+25);
                        // }
                    }
                },
                    
                items: [
                    <%-- 도메인 --%>
                    <tagErd:erdLeftDomain></tagErd:erdLeftDomain>
                    <%-- 업무영역 --%>
                    <tagErd:erdLeftSubject></tagErd:erdLeftSubject>
                    <%-- 공통컬럼 --%>
                    <tagErd:erdLeftCommonColumn></tagErd:erdLeftCommonColumn>
                    <%-- 테이블 --%>
                    <tagErd:erdLeftTable></tagErd:erdLeftTable>
                    <%-- 시퀀스 --%>
                    <tagErd:erdLeftSequence></tagErd:erdLeftSequence>
                ]
            }, 
            {
                region: 'east',
                title: '전체 테이블 레이아웃/단어사전/메모',
                xtype: 'tabpanel', // TabPanel itself has no title
                split: true,
                collapsible: true,
                collapsed : true,
                activeTab: 0,     // First tab active by default
                width: 650,   // First tab active by default
                margin: '0 0 0 -2',
                border : true,
                id : "RIGHT-PANEL",
                items: [
                        <%-- 전체테이블 --%>
                        <tagErd:erdRightAllTable></tagErd:erdRightAllTable>
                        <%-- 단어사전 --%>
                        <tagErd:erdRightWord></tagErd:erdRightWord>
                        <%-- 메모 --%>
                        <tagErd:erdRightMemo></tagErd:erdRightMemo>
                        <%-- 모든 변경이력 --%>
                        <tagErd:erdRightAllChangeHistory></tagErd:erdRightAllChangeHistory>
                ]   
             }, 
             {
                 region: 'center',
                 xtype: 'panel', // TabPanel itself has no title
                 border: true,
                 margin: '0 0 0 -2',
                 layout: 'border',
                 items: [
                         <%-- 버튼 영역 --%>
                         <tagErd:erdCenterTopButton></tagErd:erdCenterTopButton>
                         {
                             xtype: 'panel', 
                             region: 'center',
                             border : true,
                             layout: 'border',
                             flex:1,
                             height: viewSize.height-86,
                             id : 'ERD-SUBJECTS-PANEL',
                             items : [
                                 {
                                     xtype: 'tabpanel', // TabPanel itself has no title
                                     region: 'center',
                                     // scrollable  : true,
                                     id : 'ERD-SUBJECTS',
                                     border : false,
                                     listeners : {
                                         tabchange : function ( tabPanel, newCard, oldCard, eOpts ) {
                                        	
                                        	drawDataLoad.setSelectedSubject(newCard.id);
                                        	 
                                            if( drawDataLoad.subjectEntityViewType && drawDataLoad.subjectEntityViewType[newCard.id] ) {
                                            	Ext.getCmp("LOGICAL_PHYSICAL_VIEW_BUTTON").setValue(drawDataLoad.subjectEntityViewType[newCard.id]||'LOGICAL_PHYSICAL');
                                             }
                                        	 
                                            erdAuth.startOrCheckSubjectEditInfo(newCard.getId(), false);
                                            Ext.getCmp('DRAW_BUTTON').setValue('pointer')
                                         }
                                     },
                                     items : [
         
                                     ]
                                 }, 
                                 <%-- 선택된 테이블 정보 --%>
                                 <tagErd:erdCenterRightTable></tagErd:erdCenterRightTable>
                                 
                             ]
                         }
         
                 ]
             }/*, {
                 region: 'south',
                 html: '',
                 border: false,
                 margin: '0 0 5 0'
             }*/
        ]
  });

    /* 첫번째 업무영역 그리기 */
    var subjectAreaDatas = drawDataLoad.getSubjectAreaData();
    
    if( subjectAreaDatas && subjectAreaDatas[0] && subjectAreaDatas[0]["SUBJECT_NM"]) {
    	ErdDrawFunction.drawErdPage(subjectAreaDatas, 0, drawDataLoad);
    }
    

        
        // var draw = SVG().addTo("#subj_1").size( 8000 , viewSize.height-98 ); // 
        /*
        var draw = SVG().addTo("#subj_1-innerCt").size( 8000 , viewSize.height-98 ); //  5000 

        for( var i=0; i<8000/50; i++ ) {
            draw.path("M " + (i*50) + " 0 l 0 5000").attr({ 
                fill: 'none',
                stroke: '#000', 
                'stroke-width': i%2==0 ? 0.5 : 0.1
            });
            draw.text(function(t) {t.tspan(i*50).dx(i*50).dy(10)} );
        }


        for( var i=0; i<5000/50; i++ ) {
            draw.path("M 0 " + (i*50) + " l 8000 0").attr({ 
                    fill: 'none',
                    stroke: '#000', 
                'stroke-width': i%2==0 ? 0.5 : 0.1
                });
            draw.text(function(t) {t.tspan(i*50).dx(0).dy(i*50)} );
        }
        */
        // draw.size(8000, 5000);
    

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

    <c:if test="${sessionScope._sessionVO.projectSettingYn != 'Y' }">
    ErdAppFunction.editProjectWindow('${sessionScope._sessionVO.projectId}', 'topEditProject');
    </c:if>
    
    /*
    var infoWindow = Ext.create('Ext.window.Window', {
        title: '안내',
        height: 540,
        width: 700,
        layout: 'vbox',
        id : 'id_INFO_WINDOW',
        items: [{
            xtype: 'panel',
            html: document.getElementById('help').innerHTML
        }
        ]
    }).show();
    */
});

    Ext.on('resize', function() { 
        var viewSize = Ext.getBody().getViewSize();
        
        Ext.get('ERD-SUBJECTS-PANEL').setHeight(viewSize.height-86+26-26);
        Ext.get('ERD-SUBJECTS').setHeight(viewSize.height-86+26-26);

        Ext.getCmp('ERD-SUBJECTS-PANEL').setHeight(viewSize.height-86+26-26);
        Ext.getCmp('ERD-SUBJECTS').setHeight(viewSize.height-86+26-26);
        
        var subjectAreaDatas = drawDataLoad.getSubjectAreaData();
        for( var i=0;i<subjectAreaDatas.length ; i++) {
            if( Ext.get(subjectAreaDatas[i]) ) {
                Ext.get(subjectAreaDatas[i]["SUBJECT_ID"]).setHeight(viewSize.height-83+24-16);
                Ext.getCmp(subjectAreaDatas[i]["SUBJECT_ID"]).setHeight(viewSize.height-83+24-16);
            }
        }

        var minimaps = Ext.dom.Query.select("div[id^=minimap]");
        for(var i=0; i<minimaps.length; i++) {
            Ext.get(minimaps[i].id).setTop(viewSize.height-83+24-70-24);
            Ext.get(minimaps[i].id).setLeft(Ext.getCmp('LEFT-PANEL').getWidth()+25);
        }
        //Ext.get('minimap').setTop(viewSize.height-83+24-70-24);
        //Ext.get('minimap').setLeft(Ext.getCmp('LEFT-PANEL').getWidth()+25);
        
        /*
        Ext.get('ERD-SUBJECTS-body').setHeight(viewSize.height-83);
        Ext.get('ERD-SUBJECTS-body').setHeight(viewSize.height-83);
        */


    });
    
    /*
    window.onbeforeunload = function() {
        return "사이트를 나가시겠습니까?"; 
    };
    */
    </script>
    
    </head>
<body>
<!-- 
로딩화면 만들기
div class="images">
    <ul>
        <li>
            <img class="main-img" src="https://smallenvelop.com/demo/image-loading/images/1.jpg">
        </li>   
        <li>
            <img class="main-img" src="https://smallenvelop.com/demo/image-loading/images/2.jpg">
        </li>   
    </ul>
</div -->
    <form name="projectForm" method="post" action="/erd/erd.do">
        <input type="hidden" name="PROJECT_ID" value=""/>
        <input type="hidden" name="CURRENT_ERD_YN" value=""/>
    </form>
    <form name="projectVersionForm" method="post" action="/erd/erd.do">
        <input type="hidden" name="PROJECT_ID" value="${sessionScope._sessionVO.projectId}"/>
        <input type="hidden" name="NEW_VERSN" value=""/>
    </form>
    <div id="help" style="display:none">
<pre>
web-erd는 온라인 erd관리(online erd tool)도구입니다.
아래와 같은 특징을 가지고 있습니다.
** 무료사용시 프로젝트는 2개/테이블은 9개까지 생성가능합니다.
(프로젝트/테이블을 추가 등록하시려면, 구매 후 이용하시기 바랍니다. *구매방법 추후 안내/web.erd.tools@gmail.com)

1. 권한은 운영자 vs 모델러 vs 개발자로 구분됨
   - 운영자 : 프로젝트 생성/개발자 공유신청시 승인, 테이블/컬럼 관리(개발자가 테이블/컬럼 변경신청시 승인 및 반영)
   - 모델러 : 테이블/컬럼 관리(개발자가 테이블/컬럼 변경신청시 승인 및 반영)
   - 개발자 : ERD조회, 테이블/컬럼 변경신청
2. 데이터모델 공유기능 제공
   - 프로젝트별 공유코드가 관리되고, 개발자가 공유코드를 통해 공유신청 후 운영자가 승인하여 프로젝트 공유가능
3. 다운로드(svg) 기능 제공
   - 화면에 보이는 ERD를 svg로 다운로드 가능
4. 버전 백업
   - 모델러는 프로젝트를 최대 3개의 버전으로 백업 가능
5. 도메인/업무영역관리
6. Oracle/MariaDB 데이터타입 제공
7. 개발자별 편의 기능 제공
   - 즐겨찾는 업무영역/테이블 관리
   - 테이블/컬럼속성 색상 설정
   - 개인별 테이블 위치 이동 가능
8. 공통컬럼 관리
   - 모든 테이블에 공통으로 적용되어야 할 컬럼 관리하여 일괄 적용
9. 논리모델에 한글입력시 단어사전 자동 등록(* ' '띄어쓰기로 구분)
10. 컬럼 변경이력 조회기능
    - 컬럼명/데이터 타입 등 변경시 변경이력 관리
11. 테이블/컬럼 변경신청 및 승인관리
    - 개발자 신청 후 모델러 승인
12. 메모관리
    - 테이블별 메모/ 컬럼 메모 기능
13. 쿼리 생성기능
    - DML/DDL 생성기능 제공
14. mini-map제공
15. 서버별 반영상태 관리
    - 개발/테스트/검증/운영 서버별 반영 여부 관리
</pre>
    </div>
</body>
</html>
    
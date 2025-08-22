/*!
* @svgdotjs/svg.draggable.js - An extension for svg.js which allows to drag elements with your mouse
* @version 3.0.3 - Fixed Version
*/
(function(svg_js) {
    'use strict';

    function _classCallCheck(instance, Constructor) {
        if (!(instance instanceof Constructor)) {
            throw new TypeError("Cannot call a class as a function");
        }
    }

    function _defineProperties(target, props) {
        for (var i = 0; i < props.length; i++) {
            var descriptor = props[i];
            descriptor.enumerable = descriptor.enumerable || false;
            descriptor.configurable = true;
            if ("value" in descriptor) descriptor.writable = true;
            Object.defineProperty(target, descriptor.key, descriptor);
        }
    }

    function _createClass(Constructor, protoProps, staticProps) {
        if (protoProps) _defineProperties(Constructor.prototype, protoProps);
        if (staticProps) _defineProperties(Constructor, staticProps);
        Object.defineProperty(Constructor, "prototype", {
            writable: false
        });
        return Constructor;
    }

    var getCoordsFromEvent = function getCoordsFromEvent(ev) {
        if (ev.changedTouches) {
            ev = ev.changedTouches[0];
        }

        return {
            x: ev.clientX,
            y: ev.clientY
        };
    };

    var DragHandler = /*#__PURE__*/function() {
        function DragHandler(el, direction, relationInfo, StartOrEnd) {
            this.direction = direction;
            this.relationInfo = relationInfo;
            this.StartOrEnd = StartOrEnd;
            
            this.clickTimes = [];
            
            this.min = { x: 0, y: 0 };
            this.max = { x: 0, y: 0 }

            _classCallCheck(this, DragHandler);

            el.remember('_draggable', this);
            this.el = el;
            this.drag = this.drag.bind(this);
            this.startDrag = this.startDrag.bind(this);
            this.endDrag = this.endDrag.bind(this);
        }

        _createClass(DragHandler, [{
            key: "init",
            value: function init(enabled) {
                if (enabled) {
                    this.el.off('mousedown.drag');
                    this.el.off('touchstart.drag');
                    this.el.on('mousedown.drag', this.startDrag);
                    this.el.on('touchstart.drag', this.startDrag, {
                        passive: false
                    });
                } else {
                    this.el.off('mousedown.drag');
                    this.el.off('touchstart.drag');
                }
            }
        }, {
            key: "startDrag",
            value: function startDrag(ev) {
                var isMouse = !ev.type.indexOf('mouse');

                if (isMouse && ev.which !== 1 && ev.buttons !== 0) {
                    return;
                }

                if (this.el.dispatch('beforedrag', {
                    event: ev,
                    handler: this
                }).defaultPrevented) {
                    return;
                }

                ev.preventDefault();
                ev.stopPropagation();

                this.init(false);
                this.box = this.el.bbox();
                this.lastClick = this.el.point(getCoordsFromEvent(ev));

                var eventMove = (isMouse ? 'mousemove' : 'touchmove') + '.drag';
                var eventEnd = (isMouse ? 'mouseup' : 'touchend') + '.drag';

                svg_js.on(window, eventMove, this.drag, this, {
                    passive: false
                });
                svg_js.on(window, eventEnd, this.endDrag, this, {
                    passive: false
                });
        
                this.el.fire('dragstart', {
                    event: ev,
                    handler: this,
                    box: this.box
                });
            }
        }, {
            key: "drag",
            value: function drag(ev) {
                var box = this.box;
                var lastClick = this.lastClick;
                var currentClick = this.el.point(getCoordsFromEvent(ev));

                var dx = currentClick.x - lastClick.x;
                var dy = currentClick.y - lastClick.y;

                if (!dx && !dy) return box;

                /*
                if (this.el.transform().translateX < 0 && dx < 0) {
                    dx += Math.abs(dx);
                } else if (this.el.transform().translateY < 0 && dy < 0) {
                    dy += Math.abs(dy);
                }
                */



                /*
                // 현재 선택된 업무영역이 편집 가능 한 경우.
                if( !erdAuth.isEditable()) {
                    return box;
                }
                */

                var mX = this.el.transform().translateX + box.x + box.w / 2;
                var mY = this.el.transform().translateY + box.y + box.h / 2;

                var tableGrp = null;
                var tableRect = null;
                var tableGrpBox = null;

                // 테이블 경계 정보 가져오기
                if (this.relationInfo && this.StartOrEnd != "") {
                    tableGrp = SVG(".table_" + this.relationInfo["SUBJECT_ID"] + "_" + this.relationInfo[this.StartOrEnd + "_ENTITY_ID"]);
                    tableRect = SVG(".rect_" + this.relationInfo["SUBJECT_ID"] + "_" + this.relationInfo[this.StartOrEnd + "_ENTITY_ID"]);

                    if (tableGrp && tableRect) {
                        tableGrpBox = {
                            left: Math.ceil(tableGrp.transform().translateX)
                            , right: Math.ceil(tableGrp.transform().translateX + tableRect.width())
                            , top: Math.ceil(tableGrp.transform().translateY)
                            , bottom: Math.ceil(tableGrp.transform().translateY + tableRect.height()) + 15  // DrawTable.CONSTANT.COLUMN_HIGHT
                        };

                        
                        if ((mX <= tableGrpBox.left - 1 || mX >= tableGrpBox.right + 1) && this.direction == 'h') { //  
                            this.el.attr("cursor", "s-resize");
                            this.direction = 'v';
                            this.el.remember("direction", "y");

                        }
                        else if ((mY <= tableGrpBox.top - 3 || mY >= tableGrpBox.bottom + 1) && this.direction == 'v') { //  
                            this.el.attr("cursor", "e-resize");
                            this.direction = 'h';
                            this.el.remember("direction", "x");

                        }
                    }
                }
                
                // var x = (box.x + (this.direction == 'v' ? 0 : dx));
                // var y = (box.y + (this.direction == 'h' ? 0 : dy));
                
                var x = (box.x + dx);
                var y = (box.y + dy);

                // console.log('>', this.direction, '|', Math.round(box.x), Math.round(x), '|', Math.round(box.y),Math.round(y) )

                var _position = this.el.remember("position");
                
                if (this.relationInfo && tableGrpBox) {
                    if( _position == 'l') {
                        x = 0;
                        if( mY <= tableGrpBox.top) {
                            _position = 't';
                            y = 0;
                            x = 0.2; // tableGrpBox.left-mX;
                        } else if( mY >= tableGrpBox.bottom ) {
                            _position = 'b';
                            y = 0;
                            x = 0.2; // tableGrpBox.right-mX;
                        }
                    } else if( _position == 't') {
                        y = 0;
                        if (mX <= tableGrpBox.left) {
                            _position = 'l';
                            x = 0;
                            y = 0.2; // tableGrpBox.top-mY;
                        }else if (mX >= tableGrpBox.right) {
                            _position = 'r';
                            x = 0;
                            y = 0.2; // tableGrpBox.top-mY;
                        }
                    } else if( _position == 'r') {
                        x = 0;
                        if( mY <= tableGrpBox.top) {
                            _position = 't';
                            y = 0;
                            x = -0.2; // tableGrpBox.right-mX;
                        } else if( mY >= tableGrpBox.bottom ) {
                            _position = 'b';
                            y = 0;
                            x = -0.2; // tableGrpBox.right-mX;
                        }
                    } else if( _position == 'b') {
                        y = 0;
                        if (mX <= tableGrpBox.left) {
                            _position = 'l';
                            x = 0;
                            y = -0.2; // tableGrpBox.bottom-mY;
                        }else if (mX >= tableGrpBox.right) {
                            _position = 'r';
                            x = 0;
                            y = -0.2; // tableGrpBox.bottom-mY;
                        }
                        
                    } else {
                        x = (box.x + (this.direction == 'v' ? 0 : dx));
                        y = (box.y + (this.direction == 'h' ? 0 : dy));
                    }
                    
                    /*
                    if (mX <= tableGrpBox.left) {
                        //x = Math.max(0, x);
                        _position = 'l';
                        // console.log( _position )
                    }else if (mX >= tableGrpBox.right) {
                        // x = Math.min(0, x);
                        _position = 'r';
                    }

                    if( mY <= tableGrpBox.top) {
                        // y = Math.max(0, y);
                        _position = 't';
                    }
                    if( mY >= tableGrpBox.bottom ) {
                        // y = Math.min(0, y);
                        _position = 'b';
                    }
                    
                    if (_position == "") {
                        _position = this.el.remember("position");
                    }
                    */
                    this.el.remember("position", _position);
                    // console.log( " _position : " + _position, x, y );
                }
               
                if (this.el.transform().translateX + this.el.width() > drawDataLoad.getSelectedSubject().WIDTH) {
                    x = 0;
                }
                if (this.el.transform().translateY + this.el.height() > drawDataLoad.getSelectedSubject().HEIGHT) {
                    y = 0;
                }
                // box 업데이트
                this.box = new svg_js.Box(x, y, box.w, box.h);
                this.lastClick = currentClick;

                if (this.el.dispatch('dragmove', {
                    event: ev,
                    handler: this,
                    box: this.box,
                    position: _position
                }).defaultPrevented) {
                    return;
                }

                
                this.move(x, y);
            }
        }, {
            key: "move",
            value: function move(x, y) {
                if( this.el.type == 'g') {
                    if (this.el.transform().translateX <= 0) {
                        x = 1; // +Math.abs(this.el.transform().translateX);
                    } else if (this.el.transform().translateY <= 0) {
                        y = 1; // +Math.abs(this.el.transform().translateY);
                    }
                }
                
                if (this.el.type === 'svg') {
                    svg_js.G.prototype.move.call(this.el, x, y);
                } else {
                    if( this.el.type == 'g' || this.el.remember("relation_SorE") == "start" || this.el.remember("relation_SorE") == "end" ) {
                        this.el.translate(x, y);
                    } else {
                        this.el.move(x, y);
                    }
                    // 
                    
                }
            }
        }, {
            key: "endDrag",
            value: function endDrag(ev) {
                this.drag(ev);
        
                var _position = this.el.remember("position") || "";

                this.el.fire('dragend', {
                    event: ev,
                    handler: this,
                    box: this.box,
                    position: _position
                });

                // 이동 거리가 작으면 click으로 간주하고 fire (새로 추가)
                /*
                if (distance < 5) {  // threshold 5px, 필요에 따라 조정 (e.g., 3~10px)
                    this.el.fire('click', { event: ev });
        
                    // doubleclick 체크 (새로 추가: 최근 두 클릭 시간이 300ms 이내)
                    if (this.clickTimes.length === 2 && (this.clickTimes[1] - this.clickTimes[0]) <= 300) {
                        this.el.fire('dblclick', { event: ev });
                        this.clickTimes = [];  // 리셋
                    }
                } else {
                    this.clickTimes = [];  // drag로 판정되면 click 시간 리셋
                }
                */
                
                // 이벤트 해제
                svg_js.off(window, 'mousemove.drag');
                svg_js.off(window, 'touchmove.drag');
                svg_js.off(window, 'mouseup.drag');
                svg_js.off(window, 'touchend.drag');

                // 초기 이벤트 재연결
                this.init(true);
            }
        }]);

        return DragHandler;
    }();

    svg_js.extend(svg_js.Element, {
        draggable: function draggable(_enable, direction, relationInfo, StartOrEnd) {
            var enable = (_enable == undefined || _enable == null) ? true : _enable;
            var dragHandler = this.remember('_draggable') || new DragHandler(this, direction, relationInfo, StartOrEnd);
            dragHandler.init(enable);
            return this;
        }
    });

})(SVG);
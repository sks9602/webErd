<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PMS Scheduler</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    
    <!-- Vue.js -->
    <script src="https://cdn.jsdelivr.net/npm/vue@3.2.47/dist/vue.global.prod.js"></script>    
    <!-- jQuery -->
    <script src="https://cdn.jsdelivr.net/npm/jquery@3.7.1/dist/jquery.min.js"></script>

    <!-- Bootstrap 5 JS (with Popper.js) -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>
     <link rel="stylesheet" href="/static/css/pms/pms.css">   
    <!-- DateUtils -->
    <script src="/static/js/pms/DateUtils.js"></script>
</head>
<body>
    <div id="app" class="pms-scheduler">
        <div class="top-panel">
            <div class="project-info">
                <div class="project-info-row">
                    <span>프로젝트명: <span id="projectName">{{ projectInfo.name }}</span></span>
                    <span>프로젝트일정: <span id="projectPeriod">{{ projectInfo.period }}</span></span>
                    <button @click="openPopupProject" class="manage-project-btn">프로젝트관리<!--  openProjectDialog --></button>
                    <button @click="openPopupDeveloper" class="manage-project-btn">참여자관리<!--  openProjectDialog --></button>
                    <button @click="submitData" class="submit-btn">저장</button>
                </div>
                <div class="project-info-row">
                    <span>전체일수: <span id="totalDays">{{ projectInfo.totalDays }}</span></span>
                    <span>업무일수: <span id="workingDays">{{ projectInfo.workingDays }}</span></span>
                    <span>진행일수: <span id="progressDays">{{ projectInfo.progressDays }}</span></span>
                    <div class="progress-container">
                        <div class="progress-bar">
                            <div class="progress-fill" :style="{ width: projectInfo.progress + '%' }"></div>
                            <div class="progress-text">{{ projectInfo.progress }}%</div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="right-panel">
                <div class="stats-panel">
                    <div class="stat-box">시작전: {{ stats.notStarted }} ({{ stats.notStartedPercent }}%)</div>
                    <div class="stat-box">진행중: {{ stats.inProgress }} ({{ stats.inProgressPercent }}%)</div>
                    <div class="stat-box">테스트: {{ stats.testing }} ({{ stats.testingPercent }}%)</div>
                    <div class="stat-box">완료: {{ stats.completed }} ({{ stats.completedPercent }}%)</div>
                </div>
                <div class="date-filter-container">
                    <span>조회기간:</span>
                    <input type="date" v-model="filter.startDate">
                    <span>~</span>
                    <input type="date" v-model="filter.endDate">
                    <button @click="filterSchedules">검색</button>
                </div>
            </div>
        </div>

        <div class="pms-container">
            <div class="left">
                <div class="left-header">
                    <div class="title-col">
                        <div class="combobox-group">
                            <select v-model="filter.menu1" style="width: 50%;">
                                <option value="">1단계 메뉴</option>
                                <option v-for="menu in uniqueMenu1" :key="menu" :value="menu">{{ menu }}</option>
                            </select>
                            <span>></span>
                            <select v-model="filter.menu2" style="width: 50%;">
                                <option value="">2단계 메뉴</option>
                                <option v-for="menu in uniqueMenu2" :key="menu" :value="menu">{{ menu }}</option>
                            </select>
                        </div>
                        <div>
                            <span>3단계 메뉴</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'title' }" @click="sortBy('title')">↕</span>
                        </div>
                    </div>
                    <div class="status-col">
                        <div>
                            <span>상태</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'status' }" @click="sortBy('status')">↕</span>
                        </div>
                        <select v-model="filter.status">
                            <option value="">전체</option>
                            <option v-for="status in statuses" :key="status" :value="status">{{ status }}</option>
                        </select>
                    </div>
                    <div class="developer-col">
                        <div>
                            <span>개발자</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'developer' }" @click="sortBy('developer')">↕</span>
                        </div>
                        <select v-model="filter.developer">
                            <option value="">전체</option>
                            <option v-for="dev in developers" :key="dev" :value="dev">{{ dev }}</option>
                        </select>
                    </div>
                    <div class="progress-col">
                        <div>
                            <span>진행율</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'progress' }" @click="sortBy('progress')">↕</span>
                        </div>
                        <select v-model="filter.progress">
                            <option value="">전체</option>
                            <option v-for="prog in progressOptions" :key="prog" :value="prog">{{ prog }}</option>
                        </select>
                    </div>
                    <div class="date-col">
                        <div class="filter-group">
                            <span>일정</span>
                            <select v-model="filter.dateType">
                                <option value="all">전체</option>
                                <option value="plan">계획</option>
                                <option value="actual">실행</option>
                            </select>
                            <span class="sort-icon" @click="sortBy('date')">↕</span>
                        </div>
                        <div class="date-input-group">
                            <input type="date" v-model="filter.dateStart">
                            <span>~</span>
                            <input type="date" v-model="filter.dateEnd">
                        </div>
                    </div>
                    <div class="todo-col">TO DO</div>
                    <div class="sr-col">SR</div>
                    <div class="note-col">비고</div>
                </div>
                <div class="title-area">
                    <div class="pms-row" v-for="item in filteredData" :key="item.id" :class="{ highlightable: true }">
                        <div class="rowspan-cell title-col" @click="toggleRow(item.id)">
                            <span>{{ item.menu1 }} > {{ item.menu2 }}</span>
                            <span>{{ item.menu3 }}</span>
                        </div>
                        <div class="rowspan-cell status-col">
                            <select v-model="item.status">
                                <option value="">선택</option>
                                <option v-for="status in statuses" :key="status" :value="status">{{ status }}</option>
                            </select>
                        </div>
                        <div class="rowspan-cell developer-col">
                            <select v-model="item.developer">
                                <option value="">선택</option>
                                <option v-for="dev in developers" :key="dev" :value="dev">{{ dev }}</option>
                            </select>
                        </div>
                        <div class="rowspan-cell progress-col">
                            <span class="progress-status">{{ getProgressStatus(item) }}</span>
                            <input type="number" class="progress-input" v-model="item.progress" min="0" max="100" step="10">
                        </div>
                        <div class="rowspan-cell date-col">
                            <div class="date-row">
                                <div class="date-input-group">
                                    <span class="date-label">계획</span>
                                    <input type="date" v-model="item.planStart">
                                    <span class="date-label">~</span>
                                    <input type="date" v-model="item.planEnd">
                                    <span class="duration-label">{{ calculateDuration(item.planStart, item.planEnd, item.planStartHalfDay, item.planEndHalfDay) }}</span>
                                </div>
                                <!-- div class="half-day-checkbox">
                                    <input type="checkbox" v-model="item.planStartHalfDay" true-value="Y" false-value="N">
                                    <span>시작 반일</span>
                                    <input type="checkbox" v-model="item.planEndHalfDay" true-value="Y" false-value="N">
                                    <span>종료 반일</span>
                                </div -->
                            </div>
                            <div class="date-row">
                                <div class="date-input-group">
                                    <span class="date-label">실행</span>
                                    <input type="date" v-model="item.actualStart">
                                    <span class="date-label">~</span>
                                    <input type="date" v-model="item.actualEnd">
                                    <span class="duration-label">{{ calculateDuration(item.actualStart, item.actualEnd, item.actualStartHalfDay, item.actualEndHalfDay) }}</span>
                                </div>
                                <!-- div class="half-day-checkbox">
                                    <input type="checkbox" v-model="item.actualStartHalfDay" true-value="Y" false-value="N">
                                    <span>시작 반일</span>
                                    <input type="checkbox" v-model="item.actualEndHalfDay" true-value="Y" false-value="N">
                                    <span>종료 반일</span>
                                </div -->
                            </div>
                        </div>
                        <div class="rowspan-cell todo-col">{{ item.todo }}</div>
                        <div class="rowspan-cell sr-col">{{ item.sr }}</div>
                        <div class="rowspan-cell note-col">
                            <textarea v-model="item.note"></textarea>
                        </div>
                    </div>
                </div>
            </div>
            <div class="right">
                <div class="header">
                    <div class="header-scroll-container">
                        <div class="date-header-container">
                            <div class="month-row">
                                <div class="month-cell" v-for="month in monthSpans" :key="month.month" :style="{ width: month.days * 24 + 'px' }">{{ month.month }}</div>
                            </div>
                            <div class="day-row">
                                <div class="day-cell" :class="{ 'today-cell': isToday(day), 'holiday': isHoliday(day) }" v-for="day in filteredDays" :key="day">{{ day.getDate() }}</div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="data-area">
                    <div class="pms-row" v-for="(item, index) in filteredData" :key="item.id">
                        <div class="data-col" v-for="day in filteredDays" :key="day" :class="{ 'holiday': isHoliday(day) }">
                        </div>
                        <div class="resizable-movable plan-bar" v-if="item.planStart && item.planEnd" :style="getBarStyle(item, 'plan', index)" @mousedown="startDrag($event, item, 'plan')">
                            <div class="handle" @mousedown.stop="startResize($event, item, 'plan', 'left')"></div>
                            <div class="handle" @mousedown.stop="startResize($event, item, 'plan', 'right')"></div>
                        </div>
                        <div class="resizable-movable actual-bar" v-if="item.actualStart && item.actualEnd" :style="getBarStyle(item, 'actual', index)" @mousedown="startDrag($event, item, 'actual')">
                            <div class="handle" @mousedown.stop="startResize($event, item, 'actual', 'left')"></div>
                            <div class="handle" @mousedown.stop="startResize($event, item, 'actual', 'right')"></div>
                        </div>
                    </div>
                    <div class="today-line" v-if="todayLinePosition" :style="{ left: todayLinePosition + 'px', height : todayLineHeight + 'px' }"></div>
                </div>
            </div>
        </div>

        <!-- Project Management Dialog -->
        <div id="project-dialog" v-if="showProjectDialog">
            <div class="dialog-content">
                <h2>프로젝트 관리</h2>
                <div class="form-group">
                    <label>프로젝트명</label>
                    <input type="text" v-model="projectForm.name">
                </div>
                <div class="form-group">
                    <label>프로젝트 시작일</label>
                    <input type="date" v-model="projectForm.startDate">
                </div>
                <div class="form-group">
                    <label>프로젝트 종료일</label>
                    <input type="date" v-model="projectForm.endDate">
                </div>
                <div class="form-actions">
                    <button @click="saveProject">저장</button>
                    <button @click="showProjectDialog = false">취소</button>
                </div>
            </div>
        </div>
        
		<div id="ajax-dialog" class="modal fade" tabindex="-1" aria-labelledby="dialogTitle" aria-hidden="true">
		    <div class="modal-dialog modal-lg modal-dialog-centered">
		        <div id="ajax-popup-content" :style="{ width: popupSize.width + 'px',  height : popupSize.height + 'px' }">
		            <!-- Content loaded via Ajax from myPopup.jsp -->
		        </div>
		    </div>
		</div>
			
        <!-- Form for Submitting Last Changed Item -->
        <form id="data-form" action="/api/submit-data" method="POST">
            <input v-if="lastChangedItem" type="hidden" name="id" :value="lastChangedItem.id">
            <input v-if="lastChangedItem" type="hidden" name="menu1" :value="lastChangedItem.menu1">
            <input v-if="lastChangedItem" type="hidden" name="menu2" :value="lastChangedItem.menu2">
            <input v-if="lastChangedItem" type="hidden" name="menu3" :value="lastChangedItem.menu3">
            <input v-if="lastChangedItem" type="hidden" name="status" :value="lastChangedItem.status">
            <input v-if="lastChangedItem" type="hidden" name="developer" :value="lastChangedItem.developer">
            <input v-if="lastChangedItem" type="hidden" name="planStart" :value="lastChangedItem.planStart">
            <input v-if="lastChangedItem" type="hidden" name="planEnd" :value="lastChangedItem.planEnd">
            <input v-if="lastChangedItem" type="hidden" name="planStartHalfDay" :value="lastChangedItem.planStartHalfDay">
            <input v-if="lastChangedItem" type="hidden" name="planEndHalfDay" :value="lastChangedItem.planEndHalfDay">
            <input v-if="lastChangedItem" type="hidden" name="actualStart" :value="lastChangedItem.actualStart">
            <input v-if="lastChangedItem" type="hidden" name="actualEnd" :value="lastChangedItem.actualEnd">
            <input v-if="lastChangedItem" type="hidden" name="actualStartHalfDay" :value="lastChangedItem.actualStartHalfDay">
            <input v-if="lastChangedItem" type="hidden" name="actualEndHalfDay" :value="lastChangedItem.actualEndHalfDay">
            <input v-if="lastChangedItem" type="hidden" name="todo" :value="lastChangedItem.todo">
            <input v-if="lastChangedItem" type="hidden" name="sr" :value="lastChangedItem.sr">
            <input v-if="lastChangedItem" type="hidden" name="progress" :value="lastChangedItem.progress">
            <input v-if="lastChangedItem" type="hidden" name="note" :value="lastChangedItem.note">
        </form>
    </div>

    <script>
    function generateUUID() {
        return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
            const r = Math.random() * 16 | 0, v = c === 'x' ? r : (r & 0x3 | 0x8);
            return v.toString(16);
        });
    }

        const app = Vue.createApp({
            setup: function() {

                const developers = Vue.ref(['John Doe', 'Jane Smith', 'Alice Johnson', 'Bob Brown']);
                const fixedHolidays = Vue.ref(['2025-05-05']);
                const projectSchedule = Vue.ref([
                    { date: '2025-05-05', type: 'holiday' },
                    { date: '2025-05-15', type: 'milestone', description: 'Phase 1 Complete' },
                    { date: '2025-05-20', type: 'start', description: 'Phase 2 Start' }
                ]);

                const projectInfo = Vue.ref({
                    name: 'Sample Project',
                    period: '2025-01-01 ~ 2025-12-31',
                    totalDays: DateUtils.diffDays('2025-01-01', '2025-12-31'),
                    workingDays: DateUtils.calculateWorkingDays('2025-01-01', '2025-12-31', false, false, fixedHolidays.value, []),
                    progressDays: 100,
                    progress: 30
                });
                
                
                const today = new Date();
                const filter = Vue.ref({
                    startDate: DateUtils.formatDate(DateUtils.addDays(today, -15)),
                    endDate: DateUtils.formatDate(DateUtils.addDays(today, 30)),
                    menu1: '',
                    menu2: '',
                    menu3: '',
                    status: '',
                    developer: '',
                    progress: '',
                    dateType: 'all',
                    dateStart: '',
                    dateEnd: ''
                });
                const flatData = Vue.ref([
                    {
                        id: 1,
                        menu1: 'Module A',
                        menu2: 'Feature 1',
                        menu3: 'Task 1',
                        status: '시작전',
                        developer: 'John Doe',
                        planStart: '2025-05-01',
                        planEnd: '2025-05-15',
                        planStartHalfDay: 'N',
                        planEndHalfDay: 'Y',
                        actualStart: '',
                        actualEnd: '',
                        actualStartHalfDay: 'N',
                        actualEndHalfDay: 'N',
                        todo: 5,
                        sr: 2,
                        progress: 0,
                        note: 'Initial planning'
                    },
                    {
                        id: 2,
                        menu1: 'Module A',
                        menu2: 'Feature 2',
                        menu3: 'Task 2',
                        status: '진행중',
                        developer: 'Jane Smith',
                        planStart: '2025-05-10',
                        planEnd: '2025-05-11',
                        planStartHalfDay: 'Y',
                        planEndHalfDay: 'N',
                        actualStart: '2025-05-10',
                        actualEnd: '2025-05-20',
                        actualStartHalfDay: 'Y',
                        actualEndHalfDay: 'Y',
                        todo: 3,
                        sr: 1,
                        progress: 50,
                        note: 'In progress'
                    },
                    {
                        id: 3,
                        menu1: 'Module A',
                        menu2: 'Feature 2',
                        menu3: 'Task 2',
                        status: '진행중',
                        developer: 'Jane Smith',
                        planStart: '2025-05-10',
                        planEnd: '2025-05-11',
                        planStartHalfDay: 'N',
                        planEndHalfDay: 'Y',
                        actualStart: '2025-05-10',
                        actualEnd: '2025-05-20',
                        actualStartHalfDay: 'Y',
                        actualEndHalfDay: 'Y',
                        todo: 3,
                        sr: 1,
                        progress: 50,
                        note: 'In progress'
                    },

                    {
                        id: 4,
                        menu1: 'Module B',
                        menu2: 'Feature 1',
                        menu3: 'Task 3',
                        status: '테스트',
                        developer: 'Alice Johnson',
                        planStart: '2025-05-15',
                        planEnd: '2025-05-30',
                        planStartHalfDay: 'N',
                        planEndHalfDay: 'N',
                        actualStart: '2025-05-15',
                        actualEnd: '2025-05-28',
                        actualStartHalfDay: 'N',
                        actualEndHalfDay: 'Y',
                        todo: 1,
                        sr: 0,
                        progress: 90,
                        note: 'Testing phase'
                    },
                ]);
                
                
                const users = Vue.ref([
                    { id: 1, name: 'John Doe', email: 'john@example.com', date: '2023-01-01', status: 'Active', departmentId: 1, rowStatus: 'update', selected: false },
                    { id: 2, name: 'Jane Smith', email: 'jane@example.com', date: '2023-02-01', status: 'Pending', departmentId: 2, rowStatus: 'update', selected: false }
                ]);

                
                const statuses = Vue.ref(['시작전', '진행중', '테스트', '완료']);
                const progressOptions = Vue.ref([0, 50, 100]);
                const sortColumn = Vue.ref('');
                const sortDirection = Vue.ref(1);
                const showProjectDialog = Vue.ref(false);
                const projectForm = Vue.ref({
                    name: '',
                    startDate: '',
                    endDate: ''
                });
                const dragState = Vue.ref(null);
                const lastChangedItem = Vue.ref(null);

                const showAjaxDialog = Vue.ref(false);
                
                const popupProjectForm = Vue.ref({
                    name: '프로젝트명000',
                    startDate: '',
                    endDate: ''
                });
                const popupSize = Vue.ref({
                    width : 500,
                    height : 500
                })

                let popupApp = null; // To store the Vue instance for the popup

                const openPopupProject = () => {
                    // Reset form data
                    popupProjectForm.value = {
                        name: '프로젝트명1111',
                        startDate: '2025-01-01',
                        endDate: '2025-12-31'
                    };
                    
                    popupSize.value = {
                        width : 500,
                        height : 500
                    }
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/project.do', '#ajax-popup-content');
                };

                const openPopupDeveloper = () => {
                    // Reset form data
                    popupProjectForm.value = {
                        name: '',
                        startDate: '',
                        endDate: ''
                    };
                    
                    popupSize.value = {
                    	width : 800,
                    	height : 800
                    }
                    
                    users.value = [
                        { id: 1, name: 'John Doe', email: 'john@example.com', date: '2023-01-01', status: 'Active', departmentId: 1, rowStatus: 'update', selected: false },
                        { id: 2, name: 'Jane Smith', email: 'jane@example.com', date: '2023-02-01', status: 'Pending', departmentId: 2, rowStatus: 'update', selected: false }
                    ];
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/developer.do', '#ajax-popup-content');
                };
                
                const closeAjaxDialog = () => {
                    const modalEl = document.getElementById('ajax-dialog');
                    const modal = bootstrap.Modal.getInstance(modalEl) || new bootstrap.Modal(modalEl);
                    modal.hide();
                    if (popupApp) {
                        popupApp.unmount();
                        popupApp = null;
                    }
                    $('#ajax-popup-content').empty();
                };

                const fetchAjaxContent = (url, targetElement) => {
                    $.ajax({
                        url: url,
                        method: 'GET',
                        dataType: 'html',
                        success: (html) => {
                            $(targetElement).html(html);
                            mountPopupVue(url);
                            const modalEl = document.getElementById('ajax-dialog');
                            const modal = new bootstrap.Modal(modalEl, { backdrop: 'static' });
                            modal.show();
                        },
                        error: (error) => {
                            console.error('Ajax 팝업 로딩 실패:', error);
                            $(targetElement).html('<p>팝업 내용을 불러오는 데 실패했습니다.</p>');
                            const modalEl = document.getElementById('ajax-dialog');
                            const modal = new bootstrap.Modal(modalEl, { backdrop: 'static' });
                            modal.show();
                        }
                    });
                };
                
                const mountPopupVue = (_url) => {
                    // Define a Vue app for the popup
	                if( _url == '/pms/popup/project.do') {
	                    popupApp = Vue.createApp({
	                        setup() {
	                            const form = popupProjectForm; // Share the reactive form data
	                            const saveNewProject = () => {
	                                if (!form.value.name || !form.value.startDate || !form.value.endDate) {
	                                    alert('모든 필드를 입력해주세요.');
	                                    return;
	                                }
	                                $.ajax({
	                                    url: '/api/project-form',
	                                    method: 'POST',
	                                    data: JSON.stringify(form.value),
	                                    contentType: 'application/json',
	                                    success: () => {
	                                        projectInfo.value.name = form.value.name;
	                                        projectInfo.value.period = `${form.value.startDate} ~ ${form.value.endDate}`;
	                                        projectInfo.value.totalDays = DateUtils.diffDays(form.value.startDate, form.value.endDate);
	                                        closeAjaxDialog();
	                                    },
	                                    error: (err) => {
	                                        console.error('프로젝트 저장 실패:', err);
	                                        alert('프로젝트 저장에 실패했습니다.');
	                                    }
	                                });
	                            };
	
	                            const cancelPopup = () => {
	                                closeAjaxDialog();
	                            };
	
	                            return {
	                                form,
	                                saveNewProject,
	                                cancelPopup
	                            };
	                        },
	                        mounted() {
	                        	this.$el.querySelectorAll('.mui-datepicker').forEach((element) => {
	                                new mui.DatePicker(element, {
	                                    format: 'YYYY-MM-DD',
	                                    onChange: (date) => {
	                                        const input = element.id === 'newProjectStartDate' ? 'startDate' : 'endDate';
	                                        form.value[input] = date ? dayjs(date).format('YYYY-MM-DD') : '';
	                                    }
	                                });
	                            });
	                        }
	                    });
	                    // Mount the Vue app on the popup content
	                    popupApp.mount('#ajax-popup-content');
	                } else if( _url == '/pms/popup/project.do') {
                        popupApp = Vue.createApp({
                            setup() {
                                const form = users; // Share the reactive form data
    
                                const cancelPopup = () => {
                                    closeAjaxDialog();
                                };
    
                                return {
                                    form,
                                    cancelPopup
                                };
                            },
                            mounted() {

                            }
                        });
                        // Mount the Vue app on the popup content
                        popupApp.mount('#ajax-popup-content');
	                }
                };
                
                // Watch flatData for changes and update lastChangedItem
                Vue.watch(flatData, (newData, oldData) => {
                    const changedItem = newData.find((item, index) => {
                        const oldItem = oldData[index];
                        return Object.keys(item).some(key => item[key] !== oldItem[key]);
                    });
                    if (changedItem) {
                        lastChangedItem.value = { ...changedItem };
                    }
                }, { deep: true });

                // Unique menu1, menu2, menu3
                const uniqueMenu1 = Vue.computed(function() {
                    return [...new Set(flatData.value.map(item => item.menu1))].sort();
                });
                const uniqueMenu2 = Vue.computed(function() {
                    if (!filter.value.menu1) {
                        // If no menu1 selected, return all unique menu2 values
                        return [...new Set(flatData.value.map(item => item.menu2))].sort();
                      }
                      // Filter menu2 values where menu1 matches filter.menu1
                      return [
                        ...new Set(
                          flatData.value
                            .filter(item => item.menu1 === filter.value.menu1)
                            .map(item => item.menu2)
                        ),
                      ].sort();
                });
                const uniqueMenu3 = Vue.computed(function() {
                    return [...new Set(flatData.value.map(item => item.menu3))].sort();
                });

                // Stats with percentages
                const stats = Vue.computed(function() {
                    const total = flatData.value.length;
                    const notStarted = flatData.value.filter(item => item.status === '시작전').length;
                    const inProgress = flatData.value.filter(item => item.status === '진행중').length;
                    const testing = flatData.value.filter(item => item.status === '테스트').length;
                    const completed = flatData.value.filter(item => item.status === '완료').length;
                    return {
                        notStarted,
                        inProgress,
                        testing,
                        completed,
                        notStartedPercent: total ? ((notStarted / total) * 100).toFixed(1) : 0,
                        inProgressPercent: total ? ((inProgress / total) * 100).toFixed(1) : 0,
                        testingPercent: total ? ((testing / total) * 100).toFixed(1) : 0,
                        completedPercent: total ? ((completed / total) * 100).toFixed(1) : 0
                    };
                });

                // Month spans for colspan
                const monthSpans = Vue.computed(function() {
                    const start = new Date(filter.value.startDate+"T00:00:00");
                    const end = new Date(filter.value.endDate+"T00:00:00");
                    const months = [];
                    let current = new Date(start.getFullYear(), start.getMonth(), 1);
                    while (current <= end) {
                        const monthEnd = new Date(current.getFullYear(), current.getMonth() + 1, 0);
                        const monthStart = new Date(Math.max(current, start));
                        const monthEndDate = new Date(Math.min(monthEnd, end));
                        const days = DateUtils.diffDays(monthStart, monthEndDate) + 1;
                        if (days > 0) {
                            months.push({
                                month: current.getFullYear() + '-' + String(current.getMonth() + 1).padStart(2, '0'),
                                days
                            });
                        }
                        current = new Date(current.getFullYear(), current.getMonth() + 1, 1);
                    }
                    return months;
                });

                // Filtered days
                const filteredDays = Vue.computed(function() {
                    const start = new Date(filter.value.startDate+"T00:00:00");
                    const end = new Date(filter.value.endDate+"T00:00:00");
                    const days = [];
                    let current = new Date(start);
                    while (current <= end) {
                        days.push(new Date(current));
                        current = DateUtils.addDays(current, 1);
                    }
                    return days;
                });

                // Filter schedules
                const filterSchedules = function() {
                    // Trigger re-computation of filteredData
                };

                // Sort data
                const sortBy = function(column) {
                    if (sortColumn.value === column) {
                        sortDirection.value *= -1;
                    } else {
                        sortColumn.value = column;
                        sortDirection.value = 1;
                    }
                    flatData.value.sort(function(a, b) {
                        let valA = a[column] || '';
                        let valB = b[column] || '';
                        if (column === 'date') {
                            valA = a.planStart || '';
                            valB = b.planStart || '';
                        }
                        return valA > valB ? sortDirection.value : -sortDirection.value;
                    });
                };

                // Toggle row visibility
                const toggleRow = function(id) {
                    // Implement row toggle logic if needed
                };

                // Calculate duration with half-day support
                const calculateDuration = function(start, end, startHalfDay, endHalfDay) {
                    if (!start || !end) return 0;
                    var  workDay = DateUtils.calculateWorkingDays(start, end, startHalfDay === 'Y', endHalfDay === 'Y', fixedHolidays.value, []);
                    
                    return workDay%1 == 0 ? workDay+'.0' : workDay;
                };

                // Progress status with half-day support
                const getProgressStatus = function(item) {
                    const today = new Date();
                    const planStart = item.planStart ? DateUtils.adjustHalfDay(item.planStart, item.planStartHalfDay === 'Y') : null;
                    const planEnd = item.planEnd ? DateUtils.adjustHalfDay(item.planEnd, item.planEndHalfDay === 'Y') : null;
                    const actualStart = item.actualStart ? DateUtils.adjustHalfDay(item.actualStart, item.actualStartHalfDay === 'Y') : null;
                    const actualEnd = item.actualEnd ? DateUtils.adjustHalfDay(item.actualEnd, item.actualEndHalfDay === 'Y') : null;

                    if (!planStart || !planEnd) return '시작전';
                    if (!actualStart && today < planStart) return '시작전';
                    if (!actualStart) return '지연(미착수)';
                    if (actualEnd && actualEnd <= planEnd) return '조기진행';
                    if (actualEnd && actualEnd > planEnd) return '지연완료';
                    if (today > planEnd) return '지연-계획도과';
                    return '진행중';
                };

                // Bar styling with half-day support based on left position
                const getBarStyle = function(item, type, index) {
                    const startKey = type === 'plan' ? 'planStart' : 'actualStart';
                    const endKey = type === 'plan' ? 'planEnd' : 'actualEnd';
                    const startHalfDayKey = type === 'plan' ? 'planStartHalfDay' : 'actualStartHalfDay';
                    const endHalfDayKey = type === 'plan' ? 'planEndHalfDay' : 'actualEndHalfDay';
                    if (!item[startKey] || !item[endKey]) return {};

                    const start = new Date(item[startKey]+"T00:00:00" );
                    const end = DateUtils.addDays(new Date(item[endKey]+"T00:00:00"), 1);
                    const filterStart = new Date(filter.value.startDate+"T00:00:00");
                    const filterEnd = new Date(filter.value.endDate+"T00:00:00");
                    
                    if (end < filterStart || start > filterEnd) return {};

                    
                    let startIndex = DateUtils.diffDays(filterStart, start);
                    if (item[startHalfDayKey] === 'Y') startIndex += 0.5;
                    let endIndex = DateUtils.diffDays(filterStart, end);
                    if (item[endHalfDayKey] === 'Y') endIndex -= 0.5;
                    
                    
                    // console.log(" item[endHalfDayKey] : " + item[endHalfDayKey] );
                    
                    const left = startIndex * 24;
                    const width = (endIndex - startIndex ) * 24;
                    const top = type === 'plan' ? 0 : 20;

                    return {
                        left: left+'px',
                        width: width+'px',
                        top: top+'px'
                    };
                };

                // Holiday check
                const isHoliday = function(day) {
                    return DateUtils.isHoliday(day, fixedHolidays.value, []);
                };

                // Today check
                const isToday = function(day) {
                    return DateUtils.isSameDate(day, new Date());
                };

                const todayLineHeight = Vue.computed(function() {
                    return Math.max(filteredData.length*40, window.innerHeight-100);
                });
                // Today line position
                const todayLinePosition = Vue.computed(function() {
                    const today = new Date();
                    const filterStart = new Date(filter.value.startDate+"T00:00:00");
                    if (today < filterStart || today > new Date(filter.value.endDate+"T00:00:00")) return null;
                    const daysDiff = DateUtils.diffDays(filterStart, today);
                    return daysDiff * 24;
                });

                // Drag and drop with 12px (half-day) precision and left-based half-day flags
                const startDrag = function(event, item, type) {
                    event.preventDefault();
                    const startKey = type === 'plan' ? 'planStart' : 'actualStart';
                    const endKey = type === 'plan' ? 'planEnd' : 'actualEnd';
                    const startHalfDayKey = type === 'plan' ? 'planStartHalfDay' : 'actualStartHalfDay';
                    const endHalfDayKey = type === 'plan' ? 'planEndHalfDay' : 'actualEndHalfDay';
                    dragState.value = {
                        item,
                        type,
                        startX: event.clientX,
                        offsetLeft: event.target.offsetLeft,
                        originalStart: item[startKey],
                        originalEnd: item[endKey],
                        originalStartHalfDay: item[startHalfDayKey],
                        originalEndHalfDay: item[endHalfDayKey]
                    };
                    document.addEventListener('mousemove', drag);
                    document.addEventListener('mouseup', stopDrag);
                };

                const drag = function(event) {
                    
                    if (!dragState.value) return;
                    
                    const { item, type, startX, offsetLeft, originalStart, originalEnd, originalStartHalfDay, originalEndHalfDay } = dragState.value;
                    
                    const startKey = type === 'plan' ? 'planStart' : 'actualStart';
                    const endKey = type === 'plan' ? 'planEnd' : 'actualEnd';
                    const startHalfDayKey = type === 'plan' ? 'planStartHalfDay' : 'actualStartHalfDay';
                    const endHalfDayKey = type === 'plan' ? 'planEndHalfDay' : 'actualEndHalfDay';
                    const deltaX = event.clientX - startX;
                    
                    const halfDaysMoved = Math.round(deltaX / 12); // 12px = 0.5 days
                    //const isHalfOffset = offsetLeft%24 === 0 ? false : true;
                    //const daysMoved = Math.floor((halfDaysMoved + (isHalfOffset?1:0))/ 2);
                    const daysMoved = Math.floor(halfDaysMoved/ 2);
                    const isHalfDay = halfDaysMoved % 2 !== 0;
                    
                    const width = event.target.style.width.replace(/px/g,''); 
                    const newStart = DateUtils.addDays(originalStart, (originalStartHalfDay === "Y" ? 0.5 : 0) + halfDaysMoved*0.5); 
                    const newEnd = DateUtils.addDays(originalEnd, (originalEndHalfDay === "Y" ? 0.5 : 1) + halfDaysMoved*0.5); 
                    
                    const leftPx = DateUtils.diffDays(new Date(filter.value.startDate+"T00:00:00"), newStart) * 24;
                    
                    item[startKey] = DateUtils.formatDate(newStart);
                    item[endKey] = DateUtils.formatDate(DateUtils.getHours(newEnd) == '12'? newEnd : DateUtils.addDays(newEnd, -1));
                    item[startHalfDayKey] = leftPx % 24 === 0 ? 'N' : 'Y';
                    item[endHalfDayKey] = DateUtils.getHours(newEnd) == '12' ? 'Y':'N'; // leftPx%24 === 0 ? originalEndHalfDay : (originalStartHalfDay==="Y" ? "N" : "Y");
                    
                    // console.log( ">>> " , item[endHalfDayKey]  );
                };

                const stopDrag = function() {
                    dragState.value = null;
                    document.removeEventListener('mousemove', drag);
                    document.removeEventListener('mouseup', stopDrag);
                };

                // Resize with 12px (half-day) precision and left-based half-day flags
                const startResize = function(event, item, type, side) {
                    event.preventDefault();
                    const startKey = type === 'plan' ? 'planStart' : 'actualStart';
                    const endKey = type === 'plan' ? 'planEnd' : 'actualEnd';
                    const startHalfDayKey = type === 'plan' ? 'planStartHalfDay' : 'actualStartHalfDay';
                    const endHalfDayKey = type === 'plan' ? 'planEndHalfDay' : 'actualEndHalfDay';
                    dragState.value = {
                        item,
                        type,
                        side,
                        startX: event.clientX,
                        originalStart: item[startKey],
                        originalEnd: item[endKey],
                        originalStartHalfDay: item[startHalfDayKey],
                        originalEndHalfDay: item[endHalfDayKey]
                    };
                    document.addEventListener('mousemove', resize);
                    document.addEventListener('mouseup', stopResize);
                };

                const resize = function(event) {
                    if (!dragState.value) return;
                    const { item, type, side, startX, originalStart, originalEnd, originalStartHalfDay, originalEndHalfDay } = dragState.value;
                    const startKey = type === 'plan' ? 'planStart' : 'actualStart';
                    const endKey = type === 'plan' ? 'planEnd' : 'actualEnd';
                    const startHalfDayKey = type === 'plan' ? 'planStartHalfDay' : 'actualStartHalfDay';
                    const endHalfDayKey = type === 'plan' ? 'planEndHalfDay' : 'actualEndHalfDay';
                    const deltaX = event.clientX - startX;
                    const halfDaysChanged = Math.round(deltaX / 12); // 12px = 0.5 days
                    const daysChanged = Math.floor(halfDaysChanged / 2);
                    const isHalfDay = halfDaysChanged % 2 !== 0;
                    if (side === 'left') {
                        const newStart = DateUtils.addDays(originalStart, daysChanged);
                        if (newStart <= new Date(item[endKey]+"T00:00:00")) {
                        
                            const leftPx = (DateUtils.diffDays(new Date(filter.value.startDate+"T00:00:00"), newStart) + (isHalfDay ? 0.5 : 0)) * 24;
                            
                            item[startKey] = DateUtils.formatDate(newStart);
                            item[startHalfDayKey] = leftPx % 24 === 0 ? 'N' : 'Y';
                        }
                    } else {
                        const newEnd = DateUtils.addDays(originalEnd, (originalEndHalfDay === "Y" ? 0.5 : 1) + halfDaysChanged*0.5); // daysChanged+(isHalfDay ? 0.5 : 1));
                
                        if (newEnd > new Date(originalStart + (originalStartHalfDay==="Y"?"T12:00:00":"T00:00:00"))) {
                        
                            const leftPx = (DateUtils.diffDays(new Date(filter.value.startDate+"T00:00:00"), newEnd)) * 24;
                            
                            item[endKey] = DateUtils.formatDate(DateUtils.getHours(newEnd) == '12'? newEnd : DateUtils.addDays(newEnd, -1)); 
                            item[endHalfDayKey] = leftPx % 24 === 0 ? 'N' : 'Y';
                        }
                    }
                };

                const stopResize = function() {
                    dragState.value = null;
                    document.removeEventListener('mousemove', resize);
                    document.removeEventListener('mouseup', stopResize);
                };

                // Submit form data
                const submitData = function() {
                    if (lastChangedItem.value) {
                        document.getElementById('data-form').submit();
                    } else {
                        console.warn('No changes to submit');
                    }
                };

                // Project dialog
                const openProjectDialog = function() {
                    $.ajax({
                        url: '/api/project-form',
                        method: 'GET',
                        success: function(data) {
                            projectForm.value = {
                                name: data.name || projectInfo.value.name,
                                startDate: data.startDate || projectInfo.value.period.split(' ~ ')[0],
                                endDate: data.endDate || projectInfo.value.period.split(' ~ ')[1]
                            };
                            showProjectDialog.value = true;
                        },
                        error: function(err) {
                            console.error('Failed to load project form:', err);
                        }
                    });
                };

                const saveProject = function() {
                    $.ajax({
                        url: '/api/project-form',
                        method: 'POST',
                        data: JSON.stringify(projectForm.value),
                        contentType: 'application/json',
                        success: function() {
                            projectInfo.value.name = projectForm.value.name;
                            projectInfo.value.period = `${projectForm.value.startDate} ~ ${projectForm.value.endDate}`;
                            projectInfo.value.totalDays = DateUtils.diffDays(projectForm.value.startDate, projectForm.value.endDate);
                            showProjectDialog.value = false;
                        },
                        error: function(err) {
                            console.error('Failed to save project:', err);
                        }
                    });
                };

                // Filtered data
                const filteredData = Vue.computed(function() {
                    let result = flatData.value;
                    if (filter.value.menu1) {
                        result = result.filter(item => item.menu1 === filter.value.menu1);
                    }
                    if (filter.value.menu2) {
                        result = result.filter(item => item.menu2 === filter.value.menu2);
                    }
                    if (filter.value.status) {
                        result = result.filter(item => item.status === filter.value.status);
                    }
                    if (filter.value.developer) {
                        result = result.filter(item => item.developer === filter.value.developer);
                    }
                    if (filter.value.progress !== '') {
                        result = result.filter(item => item.progress === Number(filter.value.progress));
                    }
                    if (filter.value.startDate && filter.value.endDate) {
                        const filterStart = new Date(filter.value.startDate+"T00:00:00");
                        const filterEnd = new Date(filter.value.endDate+"T00:00:00");
                        result = result.filter(function(item) {
                            const start = new Date(item.planStart);
                            const end = new Date(item.planEnd);
                            return start <= filterEnd && end >= filterStart;
                        });
                    }
                    if (filter.value.dateType !== 'all' && filter.value.dateStart && filter.value.dateEnd) {
                        const filterStart = new Date(filter.value.dateStart);
                        const filterEnd = new Date(filter.value.dateEnd);
                        const startKey = filter.value.dateType === 'plan' ? 'planStart' : 'actualStart';
                        const endKey = filter.value.dateType === 'plan' ? 'planEnd' : 'actualEnd';
                        result = result.filter(function(item) {
                            const start = item[startKey] ? new Date(item[startKey]) : null;
                            const end = item[endKey] ? new Date(item[endKey]) : null;
                            return start && end && start <= filterEnd && end >= filterStart;
                        });
                    }
                    return result;
                });

                // Scroll synchronization
                Vue.onMounted(function() {
                    const titleArea = document.querySelector('.title-area');
                    const dataArea = document.querySelector('.data-area');
                    const headerScroll = document.querySelector('.date-header-container');
                    titleArea.addEventListener('scroll', function() {
                        dataArea.scrollTop = titleArea.scrollTop;
                    });
                    dataArea.addEventListener('scroll', function() {
                        titleArea.scrollTop = dataArea.scrollTop;
                    });
                    dataArea.addEventListener('scroll', function() {
                        console.log('1');
                        headerScroll.scrollLeft = dataArea.scrollLeft;
                    });
                    headerScroll.addEventListener('scroll', function() {
                        console.log('2');
                        dataArea.scrollLeft = headerScroll.scrollLeft;
                    });
                });

                return {
                    projectInfo,
                    stats,
                    filter,
                    flatData,
                    developers,
                    statuses,
                    progressOptions,
                    sortColumn,
                    sortDirection,
                    showProjectDialog,
                    projectForm,
                    uniqueMenu1,
                    uniqueMenu2,
                    uniqueMenu3,
                    monthSpans,
                    filteredDays,
                    filterSchedules,
                    sortBy,
                    toggleRow,
                    calculateDuration,
                    getProgressStatus,
                    getBarStyle,
                    isHoliday,
                    isToday,
                    todayLineHeight,
                    todayLinePosition,
                    openProjectDialog,
                    saveProject,
                    filteredData,
                    startDrag,
                    startResize,
                    submitData,
                    lastChangedItem,
                    
                    showAjaxDialog,
                    openPopupProject,
                    closeAjaxDialog,
                    
                    openPopupDeveloper,
                    popupSize,
                    
                    users
                };
            }
        }).mount('#app');
    </script>
</body>
</html>
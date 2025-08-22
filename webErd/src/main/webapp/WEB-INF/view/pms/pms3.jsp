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
                    <span>프로젝트명: <span id="projectName">{{ projectInfo.NAME }}</span></span>
                    <span>프로젝트일정: <span id="projectPeriod">{{ projectInfo.PERIOD }}</span></span>
                    <button @click="openPopupProject" class="manage-project-btn">프로젝트관리<!--  openProjectDialog --></button>
                    <button @click="openPopupDeveloper" class="manage-project-btn">참여자관리<!--  openProjectDialog --></button>
                    <button @click="submitData" class="submit-btn">저장</button>
                </div>
                <div class="project-info-row">
                    <span>전체일수: <span id="totalDays">{{ projectInfo.TOTAL_DAYS }}</span></span>
                    <span>업무일수: <span id="workingDays">{{ projectInfo.WORKING_DAYS }}</span></span>
                    <span>진행일수: <span id="progressDays">{{ projectInfo.PROGRESS_DAYS }}</span></span>
                    <div class="progress-container">
                        <div class="progress-bar">
                            <div class="progress-fill" :style="{ width: projectInfo.PROGRESS + '%' }"></div>
                            <div class="progress-text">{{ projectInfo.PROGRESS }}%</div>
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
                            <option v-for="developer in developers" :key="developer.USR_UID" :value="developer.USR_UID">{{ developer.USR_NM }}</option>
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
                                <option v-for="developer in developers" :key="developer.USR_UID" :value="developer.USR_UID">{{ developer.USR_NM }}</option>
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
		    <div class="modal-dialog modal-lg modal-dialog-centered" :style="{ width: popupSize.width + 'px', height: popupSize.height + 'px' }">
		        <div id="ajax-popup-content">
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

        const app = Vue.createApp({
            setup: function() {
            	const isLoading = Vue.ref(false);
                const error = Vue.ref(null);
                
                // const developers = Vue.ref(['John Doe', 'Jane Smith', 'Alice Johnson', 'Bob Brown']);
                const fixedHolidays = Vue.ref([]);

                const projectInfo = Vue.ref({
                    NAME: '',
                    START_DT : '',
                    END_DT : '',
                    PERIOD: '', // 2025-01-01 ~ 2025-12-31
                    TOTAL_DAYS: 0, // DateUtils.diffDays('2025-01-01', '2025-12-31'),
                    WORKING_DAYS: 0, // DateUtils.calculateWorkingDays('2025-01-01', '2025-12-31', false, false, fixedHolidays.value, []),
                    PROGRESS_DAYS: 0, // 100,
                    PROGRESS: 0 // 30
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

                const departments = Vue.ref([
                    { id: 1, name: '개발팀' },
                    { id: 2, name: '디자인팀' }
                ]);
                
                const developers = Vue.ref([
                	/*
                    { USR_UID: 1, USR_NM: 'John Doe', EMAIL: 'john@example.com', AUTH_CD: 'MANAGER', ROW_STATUS: '', USE_YN : 'Y' },
                    { USR_UID: 2, USR_NM: 'Jane Smith', EMAIL: 'jane@example.com', AUTH_CD: 'DEVELOPER', ROW_STATUS: '', USE_YN : 'Y' }
                    */
                ]);

             // Fetch holidays via AJAX
                const fetchHolidays = async () => {
                    try {
                        isLoading.value = true;
                        const response = await $.ajax({
                            url: '/pms/data/holidays.do',
                            method: 'GET',
                            dataType: 'json'
                        });
                        console.log(response )
                        fixedHolidays.value = response.holiday; // .holidays || []; // Adjust based on your API response structure
                    } catch (err) {
                        console.error('Failed to fetch holidays:', err);
                        error.value = 'Failed to load holidays. Please try again later.';
                    } finally {
                        isLoading.value = false;
                    }
                };
                
             // Fetch project info via AJAX
                const fetchProjectInfo = async () => {
                    try {
                        isLoading.value = true;
                        const response = await $.ajax({
                            url: '/pms/data/projectInfo.do',
                            method: 'GET',
                            dataType: 'json'
                        });
                        projectInfo.value =                         {
                            NAME: response.projectInfo.PROJECT_NM || 'Sample Project',
                            START_DT: response.projectInfo.START_DT,
                            END_DT: response.projectInfo.END_DT,
                            PERIOD: response.projectInfo.START_DT && response.projectInfo.END_DT
                                ? response.projectInfo.START_DT +' ~ ' + response.projectInfo.END_DT
                                : 'N/A',
                            TOTAL_DAYS: response.projectInfo.START_DT && response.projectInfo.END_DT 
                                ? DateUtils.diffDays(response.projectInfo.START_DT, response.projectInfo.END_DT)+1 
                                : 0,
                            WORKING_DAYS: response.projectInfo.START_DT && response.projectInfo.END_DT 
                                ? DateUtils.calculateWorkingDays(
                                	response.projectInfo.START_DT, 
                                	response.projectInfo.END_DT, 
                                    false, 
                                    false, 
                                    fixedHolidays.value, 
                                    []
                                  )+1
                                : 0,
                            PROGRESS_DAYS: 0,
                            PROGRESS: 0
                        };
                        projectInfo.value.PROGRESS_DAYS = DateUtils.calculateWorkingDays(
                                response.projectInfo.START_DT, 
                                DateUtils.today('-'), 
                                false, 
                                false, 
                                fixedHolidays.value, 
                                []
                              )+1;
                        projectInfo.value.PROGRESS = Math.round((projectInfo.value.PROGRESS_DAYS/projectInfo.value.WORKING_DAYS)*100);
                        
                    } catch (err) {
                        console.error('Failed to fetch project info:', err);
                        error.value = 'Failed to load project information. Please try again later.';
                    } finally {
                        isLoading.value = false;
                    }
                };

                const fetchDevelopers = async () => {
                    try {
                        isLoading.value = true;
                        const response = await $.ajax({
                            url: '/pms/data/developers.do',
                            method: 'GET',
                            dataType: 'json'
                        });
                        developers.value = response.developers; // .holidays || []; // Adjust based on your API response structure
                    } catch (err) {
                        console.error('Failed to fetch holidays:', err);
                        error.value = 'Failed to load holidays. Please try again later.';
                    } finally {
                        isLoading.value = false;
                    }
                };
                
                // Fetch data when component is mounted
                Vue.onMounted(async () => {
                    await Promise.all([fetchHolidays(), fetchProjectInfo(), fetchDevelopers() ]);
                });
                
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
                
                const popupSize = Vue.ref({
                    width : 500,
                    height : 500
                })

                let popupApp = null; // To store the Vue instance for the popup

                const openPopupProject = () => {
                    popupSize.value = {
                        width : 500,
                        height : 500
                    }
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/project.do', '#ajax-popup-content');
                };

                const openPopupDeveloper = () => {
                    
                    popupSize.value = {
                    	width : 800,
                    	height : 800
                    }
                    
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/developer.do', '#ajax-popup-content');
                };
                
                const closeAjaxDialog = () => {
                    const modalEl = document.getElementById('ajax-dialog');
                    const modal = bootstrap.Modal.getInstance(modalEl) || new bootstrap.Modal(modalEl);
                    modal.hide();
                    
                    // 모든 modal-backdrop 제거
                    document.querySelectorAll('.modal-backdrop').forEach(backdrop => backdrop.remove());
                    document.body.classList.remove('modal-open'); // body의 modal-open 클래스 제거
                    document.body.style.overflow = ''; // 스크롤 잠금 해제
                    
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

                const makeid = (_length) =>{
                    let result = '';
                    const characters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
                    const charactersLength = characters.length;
                    let counter = 0;
                    while (counter < _length) {
                      result += characters.charAt(Math.floor(Math.random() * charactersLength));
                      counter += 1;
                      if( counter%4 == 0 && counter!= 16 ) {
                          result += "-";
                      }
                    }
                    return result;
                };
                
                const mountPopupVue = (_url) => {
                    // Define a Vue app for the popup
                    
	                if( _url == '/pms/popup/project.do') {
	                    popupApp = Vue.createApp({
	                        setup() {
	                        	const error = Vue.ref({});
	                            const form = projectInfo; // Share the reactive form data
	                            
	                            const showSaveConfirmation = () => {
                                    error.value = {
                                    		NAME: form.value.NAME ? '' : '프로젝트명을 입력해주세요.',
                                    	    START_DT: form.value.START_DT ? '' : '프로젝트 시작일자를 입력해주세요.',
                                    	    END_DT: form.value.END_DT ? '' : '프로젝트 종료일자를 입력해주세요.'
                                        };
                                    
                                    if (!form.value.NAME || !form.value.START_DT || !form.value.END_DT) {
                                        alert('모든 필드를 입력해주세요.');
                                        return;
                                    }
                                    
                                    const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                    modal.show();
                                    
                                    // saveNewProject();
	                            }
	                            
	                            const saveNewProject = () => {
	                                $.ajax({
	                                    url: '/pms/save/project.do',
	                                    method: 'POST',
	                                    data: JSON.stringify(form.value),
	                                    contentType: 'application/json',
	                                    success: () => {
	                                        
                                            //const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                            //modal.hide();
	                                    	
	                                        projectInfo.value.NAME = form.value.NAME;
	                                        projectInfo.value.START_DT = form.value.START_DT;
	                                        projectInfo.value.END_DT = form.value.END_DT;
	                                        projectInfo.value.PERIOD = form.value.START_DT +' ~ ' + form.value.END_DT;
	                                        projectInfo.value.TOTAL_DAYS = DateUtils.diffDays(form.value.START_DT, form.value.END_DT);
	                                        projectInfo.value.WORKING_DAYS =  DateUtils.calculateWorkingDays(
															                                        		form.value.START_DT, 
															                                        		form.value.END_DT, 
																                                            false, 
																                                            false, 
																                                            fixedHolidays.value, 
																                                            []
																                                          )+1 ;
	                                        projectInfo.value.PROGRESS_DAYS = DateUtils.calculateWorkingDays(
																	                                        form.value.START_DT, 
																	                                        DateUtils.today('-'), 
																	                                        false, 
																	                                        false, 
																	                                        fixedHolidays.value, 
																	                                        []
																	                                      )+1;
	                                        projectInfo.value.PROGRESS = Math.round((projectInfo.value.PROGRESS_DAYS/projectInfo.value.WORKING_DAYS)*100);
                                            
	                                        const successModal = new bootstrap.Modal(document.getElementById('saveSuccessModal'));
                                            successModal.show();
                                            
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
	                                error,
	                                showSaveConfirmation,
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
	                } else if( _url == '/pms/popup/developer.do') {
                        popupApp = Vue.createApp({
                            setup() {
                                const errors = Vue.ref({});
                                const deletedRows = Vue.ref([]);
                                const selectedFile = Vue.ref({}); // 선택된 파일 저장
                                // const localDevelopers = Vue.ref(JSON.parse(JSON.stringify(developers.value)));
                                
                                developers.value.forEach(developer => {
                                    errors.value[developer.USR_UID] = { 
                                        USR_NM: '', 
                                        EMAIL: '' , 
                                        AUTH_CD: '' 
                                    };
                                });
                                errors.value['FILE'] = { 
                                    FILE : ''
                                }
                                const addRow = () => {
                                	// const newId = developers.value.length ? Math.max(...developers.value.map(u => u.id)) + 1 : 1;
                                	const newId = makeid(16);
                                    developers.value.push({
                                    	USR_UID: newId,
                                        USR_NM: '',
                                        EMAIL: '',
                                        AUTH_CD: 'DEVELOPER',
                                        ROW_STATUS: 'inserted',
                                        USE_YN: 'Y'
                                    });
                                    errors.value[newId] = { USR_NM: '', EMAIL: '', AUTH_CD: '' };
                                };
                               // 개발자 선택행 삭제
                                const deleteSelected = () => {
                                	developers.value.forEach(developer => {
                                        if (developer.SELECTED && developer.ROW_STATUS !== 'inserted') {
                                            developer.ROW_STATUS = 'deleted';
                                        }
                                	});
                                	
                                    developers.value = developers.value.filter(developer => {
                                        if (developer.SELECTED && developer.ROW_STATUS == 'inserted' ) {
                                        	return false;
                                        } else {
                                        	return true;
                                        }
                                        // return !developer.SELECTED;
                                    });
                                };
                                // 개발자 선택행 삭제 취로
                                const undeleteSelected = () => {
                                    developers.value.forEach(developer => {
                                        if (developer.SELECTED && developer.ROW_STATUS === 'deleted') {
                                            developer.ROW_STATUS = 'updated';
                                        }
                                    });
                                };
                                
                                const restoreRow = (item) => {
                                    developers.value.push({ ...item, ROW_STATUS: 'updated', SELECTED: false });
                                    deletedRows.value = deletedRows.value.filter(row => row.USR_UID !== item.USR_UID);
                                };

                                const getDepartmentName = (departmentId) => {
                                    const dept = departments.value.find(d => d.id === departmentId);
                                    return dept ? dept.name : '';
                                };

                                const updateRowStatus = (item) => {
                                    if (item.ROW_STATUS !== 'inserted') {
                                        item.ROW_STATUS = 'updated';
                                    }
                                };

                                const isReadOnly = (item) => {
                                	if( item.ROW_STATUS == 'inserted') {
                                		return false;
                                	} else {
                                		return true;
                                	}
                                }
                                const showSaveConfirmation = () => {
                                	errors.value = {};
                                    developers.value.forEach(developer => {
                                        errors.value[developer.USR_UID] = {
                                            USR_NM: '',
                                            EMAIL: '',
                                            AUTH_CD: ''
                                        };
                                    });
                                    errors.value['FILE'] = { 
                                        FILE : ''
                                    }
                                    // 유효성 검사
                                    let isValid = true;
                                    developers.value.forEach(developer => {
                                        errors.value[developer.USR_UID] = {
                                            USR_NM: developer.USR_NM ? '' : '이름을 입력해주세요.',
                                            EMAIL: developer.EMAIL && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(developer.EMAIL) ? '' : '유효한 이메일을 입력해주세요.',
                                            AUTH_CD: developer.AUTH_CD ? '' : '권한을 선택해주세요.',
                                            // date: user.date ? '' : '날짜를 입력해주세요.',
                                            // status: user.status ? '' : '상태를 선택해주세요.',
                                            // departmentId: user.departmentId ? '' : '부서를 선택해주세요.'
                                        };
                                        if (Object.values(errors.value[developer.USR_UID]).some(error => error)) {
                                            isValid = false;
                                        }
                                    });

                                    if (!isValid) {
                                        alert('모든 필드를 올바르게 입력해주세요.');
                                        return;
                                    }
                                    
                                    const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                    modal.show();
                                };

                                const saveNewDevelopers = () => {
                                	const formData = new FormData();
                                	
                                	formData.append('developers', JSON.stringify(developers.value));
                                	if (selectedFile.value) {
                                        formData.append('DEVELOPER_FILE', selectedFile.value);
                                        formData.append('DEVELOPER_FILE_CATEGORY', 'PMS');
                                        formData.append('DEVELOPER_SECTION_NM', 'PMS');
                                	}
                                    
                                    $.ajax({
                                        url: '/pms/save/developer.do',
                                        method: 'POST',
                                        data:  formData, // JSON.stringify({ developers: developers.value, deletedRows: deletedRows.value }),
                                        processData: false,
                                        contentType: false,
                                        // contentType: 'application/json',
                                        success: () => {
                                        	fetchDevelopers();
                                        	
                                            const successModal = new bootstrap.Modal(document.getElementById('saveSuccessModal'));
                                            successModal.show();
                                            closeAjaxDialog();
                                        },
                                        error: (err) => {
                                            console.error('참여자 저장 실패:', err);
                                            alert('참여자 저장에 실패했습니다.');
                                        }
                                    });
                                };

                                const cancelNewDevelopers = () => {
                                	fetchDevelopers();
                                	
                                    closeAjaxDialog();
                                };

                                const cancelPopup = () => {
                                    closeAjaxDialog();
                                };

                             // 파일 선택 시 처리
                                const handleFileChange = (event) => {
                                    const files = event.target.files;
                                    selectedFile.value = files[0];
                                    
                                    // 파일 유효성 검사
                                    const maxSize = 10 * 1024 * 1024; // 10MB
                                    const allowedTypes = ['application/vnd.ms-excel', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'];
                                    
                                    // error.value.file = '';
                                    if (!allowedTypes.includes(files[0].type)) {
                                        errors.value['FILE'] = {
                                            FILE : '허용되지 않은 파일 형식입니다.'
                                        };
                                        selectedFile.value = {};
                                        return;
                                    }
                                    if (files[0].size > maxSize) {
                                        errors.value['FILE'] = {
                                            FILE : '파일 크기는 10MB를 초과할 수 없습니다.'
                                        };
                                        
                                        selectedFile.value = {};
                                        return;
                                    }
                                };
                                
                                return {
                                	developers,
                                    departments,
                                    errors,
                                    deletedRows,
                                    addRow,
                                    deleteSelected,
                                    undeleteSelected,
                                    restoreRow,
                                    getDepartmentName,
                                    updateRowStatus,
                                    showSaveConfirmation,
                                    saveNewDevelopers,
                                    cancelNewDevelopers,
                                    cancelPopup,
                                    isReadOnly,
                                    handleFileChange
                                };
                            },
                            mounted() {
                                // 추가적인 초기화 작업이 필요하면 여기에 작성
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
                                name: data.name || projectInfo.value.USR_NM,
                                startDate: data.startDate || projectInfo.value.PERIOD.split(' ~ ')[0],
                                endDate: data.endDate || projectInfo.value.PERIOD.split(' ~ ')[1]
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
                            projectInfo.value.NAME = projectForm.value.name;
                            projectInfo.value.PERIOD = `${projectForm.value.startDate} ~ ${projectForm.value.endDate}`;
                            projectInfo.value.TOTAL_DAYS = DateUtils.diffDays(projectForm.value.startDate, projectForm.value.endDate);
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
                    departments,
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
                    popupSize
                };
            }
        }).mount('#app');
    </script>
</body>
</html>
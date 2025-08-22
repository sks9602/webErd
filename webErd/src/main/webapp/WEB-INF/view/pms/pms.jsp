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
    <script src="https://cdn.jsdelivr.net/npm/lodash@4.17.21/lodash.min.js"></script>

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
                    <div class="project-info-row">
	                    <div style="width:305px; display: inline-block;">프로젝트명 : <span id="projectName">{{ projectInfo.NAME }}</span></div>
	                    
		                    <button v-if="projectInfo.AUTH_CD === 'MANAGER'" @click="openPopupProject" class="manage-project-btn">프로젝트관리<!--  openProjectDialog --></button>
		                    <button v-if="projectInfo.AUTH_CD === 'MANAGER'" @click="openPopupDeveloper" class="manage-project-btn">참여자관리<!--  openProjectDialog --></button>
		                    <button v-if="projectInfo.AUTH_CD === 'MANAGER'" @click="openPopupMenuExcel" class="manage-project-btn">업무관리(업로드)</button><!--  @click="submitData" class="submit-btn" -->
		                    <button v-if="projectInfo.AUTH_CD === 'MANAGER'" @click="openPopupMenu({STEP_NM : filter.STEP_NM, IS_NEW:true, DIFF_LEVEL:'', PRIOR_LEVEL : '', USR_UID: '', STATUS_NM:''})" class="manage-project-btn">업무추가(1건)</button><!--  @click="submitData" class="submit-btn" -->
		                    <button v-if="projectInfo.AUTH_CD === 'MANAGER'" @click="openPopupHoliday" class="manage-project-btn">휴일관리</button><!--  @click="submitData" class="submit-btn" -->
	                    
                    </div>
                </div>
                <div class="project-info-row">
                    <div style="width:305px; display: inline-block;">프로젝트일정 : <span id="projectPeriod">{{ projectInfo.PERIOD }}</span></div>                
                    <span>전체일수: <span id="totalDays">{{ projectInfo.TOTAL_DAYS }}</span></span>
                    <span>업무일수: <span id="workingDays">{{ projectInfo.WORKING_DAYS }}</span></span>
                    <span>진행일수: <span id="progressDays">{{ projectInfo.PROGRESS_DAYS }}</span></span>
                    <div class="progress-container">
                        <div class="progress-bar">
                            <div class="progress-fill" :style="{ width: projectInfo.PRCS_RT + '%' }"></div>
                            <div class="progress-text">{{ projectInfo.PRCS_RT }}%</div>
                        </div>
                    </div>
                </div>
                <div class="project-info-row">

                    <div v-if="projectInfo.AUTH_CD === 'MANAGER'">
                        담당자 수정모드 : 
                        <select v-model="projectInfo.EDIT_MODE" style="height: 20px;" @change="saveProjectEditMode">
                                <option v-for="editMode in editModes" :key="editMode" :value="editMode">{{ editMode}}</option>
                           </select>
                    </div>
                    <div v-else-if="projectInfo.AUTH_CD === 'DEVELOPER'">
                        [{{projectInfo.EDIT_MODE}}수정가능] <button @click="fetchProjectInfo" class="manage-edit-btn">수정모드 재조회</button>
                    </div>

                    <div>
                    단계 :  <select v-model="filter.STEP_NM" style="height: 23px;" @change="fetchMenus">
                                <option v-for="stepNm in stepNms" :key="stepNm.STEP_NM" :value="stepNm.STEP_NM" :selected="stepNm.SELECTED==='Y'">{{ stepNm.STEP_NM }} <span v-if="stepNm.PLAN_START_YMD&&stepNm.PLAN_END_YMD">({{ stepNm.PLAN_START_YMD }} ~ {{ stepNm.PLAN_END_YMD }})</span></option>
                           </select>
                     </div>
	                <div class="date-filter-container">
	                    <span>조회기간:</span>
	                    <input type="date" v-model="filter.startDate">
	                    <span>~</span>
	                    <input type="date" v-model="filter.endDate">
	                    <!-- button @click="filterSchedules">검색</button -->
	                </div>
                     <input type="checkbox" v-model="filter.noPlanYn" value="Y"/>계획일정없는 업무 조회
                     <input type="checkbox" v-model="filter.viewWeek" value="Y"/>주단위 조회
                </div>
            </div>
            <div class="right-panel">
                <div class="stats-panel">
                    <div class="stat-box">시작전: {{ stats.notStarted }} ({{ stats.notStartedPercent }}%)</div>
                    <div class="stat-box">진행중: {{ stats.inProgress }} ({{ stats.inProgressPercent }}%)</div>
                    <div class="stat-box">테스트요청: {{ stats.inProgress }} ({{ stats.testReqPercent }}%)</div>
                    <div class="stat-box">테스트중: {{ stats.testing }} ({{ stats.testingPercent }}%)</div>
                    <div class="stat-box">완료: {{ stats.completed }} ({{ stats.completedPercent }}%)</div>
                </div>

		        <div class="summary-div" >
		            <div class="summary-row">
		                <div class="cell total" :class="{ expanded: showDeveloperStaticDetails }" @click="toggleDeveloperStaticDetails">총계</div>
                        <div class="cell numeric">투입  {{ developerStaticsTotal.WORK_DAY_CNT }}일</div>
                        <div class="cell numeric">난이도 상  {{ developerStaticsTotal.LEVEL_HIGH_CNT }}건</div>
                        <div class="cell numeric">난이도 중  {{ developerStaticsTotal.LEVEL_MID_CNT }}건</div>
                        <div class="cell numeric">난이도 하  {{ developerStaticsTotal.LEVEL_LOW_CNT }}건</div>
                        <div class="cell numeric">소요 {{ developerStaticsTotal.REQ_CNT }}일</div>
                        <div class="cell numeric">계획 {{ developerStaticsTotal.PLAN_CNT }}일</div>
		                <div class="cell numeric">실행 {{ developerStaticsTotal.EXEC_CNT }}일</div>
		            </div>
		            <div class="details" :class="{ show: showDeveloperStaticDetails }">
		                <div class="detail-row" v-for="developerStatic in developerStatics" :key="developerStatic.USR_UID">
		                    <div class="cell">{{ developerStatic.USR_NM }}</div>
                            <div class="cell numeric">{{ developerStatic.WORK_DAY_CNT }}일</div>
                            <div class="cell numeric">{{ developerStatic.LEVEL_HIGH_CNT }}건</div>
                            <div class="cell numeric">{{ developerStatic.LEVEL_MID_CNT }}건</div>
                            <div class="cell numeric">{{ developerStatic.LEVEL_LOW_CNT }}건</div>
                            <div class="cell numeric">{{ developerStatic.REQ_CNT }}일</div>
                            <div class="cell numeric">{{ developerStatic.PLAN_CNT }}일</div>
		                    <div class="cell numeric">{{ developerStatic.EXEC_CNT }}일</div>
		                </div>
		            </div>
		        </div>

            </div>
        </div>

        <div class="pms-container">
            <div class="left">
                <div class="left-header">
                    <div class="title-col">
                        <div class="combobox-group">
                            <select v-model="filter.menu1" style="width: 50%;">
                                <option value="">1단계 업무</option>
                                <option v-for="menu in uniqueMenu1" :key="menu" :value="menu">{{ menu }}</option>
                            </select>
                            <span>></span>
                            <select v-model="filter.menu2" style="width: 50%;">
                                <option value="">2단계 업무</option>
                                <option v-for="menu in uniqueMenu2" :key="menu" :value="menu">{{ menu }}</option>
                            </select>
                        </div>
                        <div>
                            <span>3단계 업무</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'title' }" @click="sortBy('title')">↕</span>
                        </div>
                    </div>
                    <div class="diff-col">
                        <div class="filter-group">
	                       <select v-model="filter.diffLevel" style="width: 80%;">
	                            <option value="">난이도</option>
	                            <option v-for="diffLevel in diffLevels" :key="diffLevel" :value="diffLevel">{{ diffLevel }}</option>
	                        </select>
	                        <span class="sort-icon" @click="sortBy('DIFF_LEVEL')">↕</span>
	                    </div>
                       <div>
                           <select v-model="filter.priorLevel" style="width: 85%;">
                                <option value="">우선순위</option>
                                <option v-for="diffLevel in diffLevels" :key="diffLevel" :value="diffLevel">{{ diffLevel }}</option>
                            </select>
                            <span class="sort-icon" @click="sortBy('PRIOR_LEVEL')">↕</span>
                        </div>
                      </div>
                   <div class="developer-col">
                        <div class="filter-group">
	                       <select v-model="filter.developer" style="width: 80%;">
	                            <option value="">담당자</option>
	                            <option v-for="developer in developers" :key="developer.USR_UID" :value="developer.USR_UID">{{ developer.USR_NM }}</option>
	                        </select>
                            <span class="sort-icon" :class="{ active: sortColumn === 'DEVELOPER' }" @click="sortBy('DEVELOPER')">↕</span>
                        </div>
                         <div>
                            <span>소요일</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'REQ_DAY_CNT' }" @click="sortBy('REQ_DAY_CNT')">↕</span>
                        </div>
                    </div>
                    <div class="status-col">
                        <div>
                            <span>상태</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'STATUS_NM' }" @click="sortBy('STATUS_NM')">↕</span>
                        </div>
                        <select v-model="filter.status">
                            <option value="">전체</option>
                            <option v-for="status in statuses" :key="status" :value="status">{{ status }}</option>
                        </select>
                    </div>
 
                    <div class="progress-col">
                        <div>
                            <span>진행율</span>
                            <span class="sort-icon" :class="{ active: sortColumn === 'PRCS_RT' }" @click="sortBy('PRCS_RT')">↕</span>
                        </div>
                        <!-- select v-model="filter.progress">
                            <option value="">전체</option>
                            <option v-for="prog in progressOptions" :key="prog" :value="prog">{{ prog }}</option>
                        </select -->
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
                    <!-- div class="sr-col">SR</div -->
                    <div class="note-col">비고</div>
                </div>
                <div class="title-area">
                    <div class="pms-row" v-for="item in filteredData" :key="item.MENU_ID" :class="{ highlightable: true }">
					<!-- 트리 뷰 -->
					    <div v-if="filter.viewTree">
					        <!-- tree-node
					            v-for="node in filteredData"
					            :key="node.MENU_ID"
					            :node="node"
					            :level="0"
					            @node-click="onNodeClick"
					        ></tree-node -->
					    </div>
<div class="rowspan-cell title-col" v-if="!filter.viewTree">
  <span>
    <span
      class="menu-link"
      @click="showContextMenu($event, item, 'MENU1_NM')"
      @contextmenu.prevent="showContextMenu($event, item, 'MENU1_NM')"
    >{{ item.MENU1_NM }}</span>
    <span> > </span>
    <template v-if="item.MENU2_NM && item.MENU2_NM.includes('>')">
      <span
        v-for="(subMenu, index) in item.MENU2_NM.split('>')"
        :key="index"
        class="menu-link"
        @click="showContextMenu($event, item, 'MENU2_NM', index)"
        @contextmenu.prevent="showContextMenu($event, item, 'MENU2_NM', index)"
      >
        {{ subMenu.trim() }}
        <span v-if="index < item.MENU2_NM.split('>').length - 1"> > </span>
      </span>
    </template>
    <template v-else>
      <span
        class="menu-link"
        @click="showContextMenu($event, item, 'MENU2_NM')"
        @contextmenu.prevent="showContextMenu($event, item, 'MENU2_NM')"
      >{{ item.MENU2_NM }}</span>
    </template>
  </span>
  <span
    class="menu menu-link"
    @click.prevent="showContextMenu($event, item, 'MENU_NM')"
    @contextmenu.prevent="showContextMenu($event, item, 'MENU_NM')"
  >{{ item.MENU_NM }}</span>

  <!-- Context Menu -->
  <div
    class="dropdown-menu"
    :id="'context-menu-' + item.MENU_ID"
    :style="{ position: 'fixed', top: contextMenuPosition.y + 'px', left: contextMenuPosition.x + 'px', display: contextMenuVisible && contextMenuItem && contextMenuItem.MENU_ID === item.MENU_ID ? 'block' : 'none', zIndex: 1000 }"
    
  >
    <a class="dropdown-item" href="#" @click.prevent="handleEditMenu(item, contextMenuField, contextMenuIndex)">'{{ getSelectedMenuName() }}'의 업무 수정</a>
    <a class="dropdown-item" href="#" @click.prevent="handleAddSubMenu(item, contextMenuField, contextMenuIndex)">'{{ getSelectedMenuName() }}'의 하위업무 등록</a>
  </div>
</div>
                        <div class="rowspan-cell diff-col">
                            <div class="date-row">
	                            <select v-model="item.DIFF_LEVEL"  :disabled="disableByEditMode('MANAGER', item)" style="width:80%">
	                                <option value="">난이도</option>
	                                <option v-for="diffLevel in diffLevels" :key="diffLevel" :value="diffLevel">{{ diffLevel }}</option>
	                            </select>
                            </div>
                            <div class="date-row">
                                <select v-model="item.PRIOR_LEVEL"  :disabled="disableByEditMode('MANAGER', item)">
                                    <option value="">우선순위</option>
                                    <option v-for="diffLevel in diffLevels" :key="diffLevel" :value="diffLevel">{{ diffLevel }}</option>
                                </select>
                            </div>

                        </div>
                        <div class="rowspan-cell developer-col">
                            <div class="date-row">
	                            <select v-model="item.DEVELOPER"  :disabled="disableByEditMode('MANAGER', item)">
	                                <option value="">담당자</option>
	                                <option v-for="developer in developers" :key="developer.USR_UID" :value="developer.USR_UID">{{ developer.USR_NM }}</option>
	                            </select>
                            </div>
                            <div class="date-row">
                                <input type="number" class="progress-input" v-model="item.REQ_DAY_CNT" min="0" max="365" step="1" placeholder="소요일"  :disabled="disableByEditMode('MANAGER', item)">일
                            </div>
                        </div>
                        <div class="rowspan-cell status-col">
                            <select v-model="item.STATUS_NM"  :disabled="disableByEditMode('DEVELOPER', item)">
                                <option value="">상태</option>
                                <option v-for="status in statuses" :key="status" :value="status">{{ status }}</option>
                            </select>
                        </div>
                        <div class="rowspan-cell progress-col">
                            <span class="progress-status"  :class="getProgressStatusClass(item)">{{ getProgressStatus(item) }}</span>
                            <input type="number" class="progress-input" v-model="item.PRCS_RT" min="0" max="100" step="10" :disabled="disableByEditMode('DEVELOPER', item)">%
                        </div>
                        <div class="rowspan-cell date-col">
                            <div class="date-row">
                                <div class="date-input-group">
                                    <span class="date-label">계획</span>
                                    <input type="date" v-model="item.PLAN_START_YMD" :class="getDateClass(item, 'plan')"  :disabled="disableByEditMode('DEVELOPER-PLAN', item)">
                                    <span class="date-label">~</span>
                                    <input type="date" v-model="item.PLAN_END_YMD" :class="getDateClass(item, 'plan')" :disabled="disableByEditMode('DEVELOPER-PLAN', item)">
                                    <span class="duration-label">{{ item.PLAN_DAY_CNT }}</span>
                                </div>
                                <!-- div class="half-day-checkbox">
                                    <input type="checkbox" v-model="item.PLAN_START_HALF_YN" true-value="Y" false-value="N">
                                    <span>시작 반일</span>
                                    <input type="checkbox" v-model="item.PLAN_END_HALF_YN" true-value="Y" false-value="N">
                                    <span>종료 반일</span>
                                </div -->
                            </div>
                            <div class="date-row">
                                <div class="date-input-group">
                                    <span class="date-label">실행</span>
                                    <input type="date" v-model="item.ACTUAL_START_YMD" :class="getDateClass(item, 'actual')"  :disabled="disableByEditMode('DEVELOPER', item)">
                                    <span class="date-label">~</span>
                                    <input type="date" v-model="item.ACTUAL_END_YMD" :class="getDateClass(item, 'actual')"  :disabled="disableByEditMode('DEVELOPER', item)">
                                    <span class="duration-label">{{ item.ACTUAL_DAY_CNT }}</span>
                                </div>
                                <!-- div class="half-day-checkbox">
                                    <input type="checkbox" v-model="item.ACTUAL_START_HALF_YN" true-value="Y" false-value="N">
                                    <span>시작 반일</span>
                                    <input type="checkbox" v-model="item.ACTUAL_END_HALF_YN" true-value="Y" false-value="N">
                                    <span>종료 반일</span>
                                </div -->
                            </div>
                        </div>
                        <div class="rowspan-cell todo-col" @click="openPopupTodo(item)">{{ item.TODO_CNT }}</div>
                        <!-- div class="rowspan-cell sr-col" _click="openPopupSr">__item.SR_CNT__</div -->
                        <div class="rowspan-cell note-col">
                            <textarea v-model="item.MEMO"></textarea>
                        </div>
                    </div>
                </div>
            </div>
            <div class="right">
                <div class="header">
                    <div class="header-scroll-container">
                        <div class="date-header-container">
                            <div class="month-row">
                                <div class="month-cell" v-for="month in monthSpans" :key="month.month" :style="{ width: month.days * (filter.viewWeek ? 8 : 24) + 'px' }">{{ month.month }}</div>
                            </div>
                            <div class="day-row">
                                <div :class="{ 'week-cell-header': filter.viewWeek, 'day-cell': !filter.viewWeek, 'today-cell': isToday(day), 'holiday': isHoliday(day) }" v-for="(day, index) in filteredDayHeaders" :key="day" :data-bs-toggle="isHoliday(day) ? 'tooltip' : ''" :data-bs-title="getHolidayName(day)" :data-bs-placement="'top'">{{ filter.viewWeek ? formatWeekRange(day) : day.getDate() }}</div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="data-area">
                    <div class="pms-row" v-for="(item, index) in filteredData" :key="item.MENU_ID">
                        <div v-for="day in filteredDays" :key="day" :class="{ 'data-week-col': filter.viewWeek, 'data-col': !filter.viewWeek, 'holiday': isHoliday(day) }">
                        </div>
                        <div class="resizable-movable plan-bar" v-if="item.PLAN_START_YMD && item.PLAN_END_YMD" :style="getBarStyle(item, 'plan', index)" @mousedown="startDrag($event, item, 'plan')">
                            <div class="handle" @mousedown.stop="startResize($event, item, 'plan', 'left')" :style="getResizerStyle(item, 'plan', index)"></div>
                            <div class="handle" @mousedown.stop="startResize($event, item, 'plan', 'right')" :style="getResizerStyle(item, 'plan', index)"></div>
                            <div class="custom-tooltip">{{ item.MENU1_NM}}&gt;{{ item.MENU2_NM }}&gt;{{ item.MENU3_NM || 'Task' }}</div>
                        </div>
                        <div class="resizable-movable actual-bar" v-if="item.ACTUAL_START_YMD && item.ACTUAL_END_YMD" :style="getBarStyle(item, 'actual', index)" @mousedown="startDrag($event, item, 'actual')">
                            <div class="handle" @mousedown.stop="startResize($event, item, 'actual', 'left')" :style="getResizerStyle(item, 'actual', index)"></div>
                            <div class="handle" @mousedown.stop="startResize($event, item, 'actual', 'right')" :style="getResizerStyle(item, 'actual', index)"></div>
                        </div>
                    </div>
                    <div class="today-line" v-if="todayLinePosition" :style="{ left: todayLinePosition + 'px', height : todayLineHeight + 'px' }"  :data-bs-toggle="'tooltip'" :data-bs-title="'오늘'" :data-bs-placement="'top'"></div>
                    
                    <div class="eventday-line" v-for="eventDay in filteredEventDays" :style="{ left: eventDay.LEFT_POSITION + 'px', height : todayLineHeight + 'px' , 'background-color' : eventDay.COLOR}"  :data-bs-toggle="'tooltip'" :data-bs-title="eventDay.EVENT_NM" :data-bs-placement="'top'"></div>
                </div>
            </div>
        </div>
        
        <div class="position-fixed bottom-0 end-0 p-3" style="z-index: 11">
            <div v-for="(toast, index) in toasts" :key="index" class="toast" role="alert" aria-live="assertive" aria-atomic="true" ref="toastElements">
                <div class="toast-header">
                    <strong class="me-auto">{{ toast.title }}</strong>
                    <button type="button" class="btn-close" data-bs-dismiss="toast" aria-label="Close"></button>
                </div>
                <div class="toast-body">
                    {{ toast.message }}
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
            <input v-if="lastChangedItem" type="hidden" name="MENU_ID" :value="lastChangedItem.MENU_ID">
            <input v-if="lastChangedItem" type="hidden" name="STEP_NM" :value="lastChangedItem.STEP_NM">
            <input v-if="lastChangedItem" type="hidden" name="MENU1_NM" :value="lastChangedItem.MENU1_NM">
            <input v-if="lastChangedItem" type="hidden" name="MENU2_NM" :value="lastChangedItem.MENU2_NM">
            <input v-if="lastChangedItem" type="hidden" name="MENU3_NM" :value="lastChangedItem.MENU3_NM">
            <input v-if="lastChangedItem" type="hidden" name="STATUS_NM" :value="lastChangedItem.STATUS_NM">
            <input v-if="lastChangedItem" type="hidden" name="DEVELOPER" :value="lastChangedItem.DEVELOPER">
            <input v-if="lastChangedItem" type="hidden" name="PLAN_START_YMD" :value="lastChangedItem.PLAN_START_YMD">
            <input v-if="lastChangedItem" type="hidden" name="PLAN_END_YMD" :value="lastChangedItem.PLAN_END_YMD">
            <input v-if="lastChangedItem" type="hidden" name="PLAN_START_HALF_YN" :value="lastChangedItem.PLAN_START_HALF_YN">
            <input v-if="lastChangedItem" type="hidden" name="PLAN_END_HALF_YN" :value="lastChangedItem.PLAN_END_HALF_YN">
            <input v-if="lastChangedItem" type="hidden" name="ACTUAL_START_YMD" :value="lastChangedItem.ACTUAL_START_YMD">
            <input v-if="lastChangedItem" type="hidden" name="ACTUAL_END_YMD" :value="lastChangedItem.ACTUAL_END_YMD">
            <input v-if="lastChangedItem" type="hidden" name="ACTUAL_START_HALF_YN" :value="lastChangedItem.ACTUAL_START_HALF_YN">
            <input v-if="lastChangedItem" type="hidden" name="ACTUAL_END_HALF_YN" :value="lastChangedItem.ACTUAL_END_HALF_YN">
            <input v-if="lastChangedItem" type="hidden" name="TODO_CNT" :value="lastChangedItem.TODO_CNT">
            <input v-if="lastChangedItem" type="hidden" name="SR_CNT" :value="lastChangedItem.SR_CNT">
            <input v-if="lastChangedItem" type="hidden" name="PRCS_RT" :value="lastChangedItem.PRCS_RT">
            <input v-if="lastChangedItem" type="hidden" name="MEMO" :value="lastChangedItem.MEMO">
        </form>
    </div>
    <script type="module" src="/static/js/pms/pms.js"></script>
</body>
</html>
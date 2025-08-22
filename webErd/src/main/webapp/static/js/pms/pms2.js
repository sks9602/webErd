

        const app = Vue.createApp({
            setup: function() {
                const isLoading = Vue.ref(false);
                const error = Vue.ref(null);
                
                // 개발자 통계
                const showDeveloperStaticDetails = Vue.ref(false);
                
                // const developers = Vue.ref(['John Doe', 'Jane Smith', 'Alice Johnson', 'Bob Brown']);
                const fixedHolidays = Vue.ref([]);

                const isSorting = Vue.ref(false); // 정렬 중인지 추적하는 플래그
                // 단계 명
                const stepNms = Vue.ref([]);
                
                // 이벤트 일자
                const eventDays = Vue.ref([]);
                
                const projectInfo = Vue.ref({
                    NAME: '',
                    START_DT : '',
                    END_DT : '',
                    PERIOD: '', // 2025-01-01 ~ 2025-12-31
                    TOTAL_DAYS: 0, // DateUtils.diffDays('2025-01-01', '2025-12-31'),
                    WORKING_DAYS: 0, // DateUtils.calculateWorkingDays('2025-01-01', '2025-12-31', false, false, fixedHolidays.value, []),
                    PROGRESS_DAYS: 0, // 100,
                    PROGRESS: 0, // 30
                    AUTH_CD : "DEVELOPER",
                    EDIT_MODE : '본인계획일정',
                    DEVELOPER_UID : ''
                });
                
                const today = new Date();
                const filter = Vue.ref({
                    startDate: DateUtils.formatDate(DateUtils.addDays(today, -15)),
                    endDate: DateUtils.formatDate(DateUtils.addDays(today, 30)),
                    diffLevel:'',
                    priorLevel:'',
                    STEP_NM: '',
                    noPlanYn: 'N',
                    menu1: '',
                    menu2: '',
                    menu3: '',
                    status: '',
                    developer: '',
                    progress: '',
                    dateType: 'all',
                    dateStart: '',
                    dateEnd: '',
                    viewWeek : false,  // 주단위 조회여부 
                    viewviewTree : false // 트리형태로 보기
                });
                const menuData = Vue.ref([]);
                const menuDataOld = Vue.ref([]);
                const menuDataOri = Vue.ref([]);
                const toasts = Vue.ref([]);
                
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
                
                let popupApp = null; // To store the Vue instance for the popup
                const isInitialLoad = Vue.ref(true);
                const isMenuPopup = Vue.ref(false);
                
                const statuses = Vue.ref(['시작전', '진행중', '테스트요청', '테스트중', '완료']);
                const diffLevels = Vue.ref(['상', '중', '하']);
                const editModes = Vue.ref(['전체수정가능', '계획일정', '본인계획일정', '실행일정', '본인실행일정']);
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
           
                const formatWeekRange = (weekStart) => {
                    const weekEnd = DateUtils.addDays(weekStart, 6);
                    const startMonth = weekStart.getMonth() + 1;
                    const startDay = weekStart.getDate();
                    const endMonth = weekEnd.getMonth() + 1;
                    const endDay = weekEnd.getDate();
                    return startDay +' ~ ' + endDay;
                };
                const expandedNodes = Vue.ref({}); // Track expanded state of nodes
                
                // 노드 클릭 이벤트 처리
                const onNodeClick = (eventData) => {
                    const { node, level, hasChildren } = eventData;
                    
                    console.log('노드 클릭:', {
                        name: node.MENU_NM,
                        id: node.MENU_ID,
                        level: level,
                        hasChildren: hasChildren,
                        url: node.MENU_URL
                    });
                    
                    // 자식이 없고 URL이 있는 경우 메뉴 동작 실행
                    if (!hasChildren && node.MENU_URL) {
                        this.executeMenu(node);
                    }
                };
                
                // 모든 노드 펼치기 (재귀적)
                const expandAll = () => {
                    toggleAllNodes(filteredData.value, true);
                };
                
                // 모든 노드 접기 (재귀적)
                const collapseAll= () => {
                    toggleAllNodes(filteredData.value, false);
                };
                
                // 재귀적으로 모든 노드 상태 변경
                const toggleAllNodes= (nodes, expanded) => {
                    nodes.forEach(node => {
                        if (node.children && node.children.length > 0) {
                            $set(node, 'expanded', expanded);
                            toggleAllNodes(node.children, expanded);
                        }
                    });
                }

                const developerStaticsTotal = Vue.computed(() => {
                    const grouped = {
                            WORK_DAY_CNT : 0,
                            LEVEL_HIGH_CNT: 0,
                            LEVEL_MID_CNT: 0,
                            LEVEL_LOW_CNT: 0,
                            REQ_CNT: 0,
                            PLAN_CNT: 0,
                            EXEC_CNT: 0
                        };
                    menuData.value.forEach(item => {
                        // PLAN_DAY_CNT와 ACTUAL_DAY_CNT 합산
                        if( item.DIFF_LEVEL === "상") {
                            grouped.LEVEL_HIGH_CNT += 1;
                        } else if( item.DIFF_LEVEL === "중") {
                            grouped.LEVEL_MID_CNT += 1;
                        } else if( item.DIFF_LEVEL === "하") {
                            grouped.LEVEL_LOW_CNT += 1;
                        }  
                        grouped.REQ_CNT += Number(item.REQ_DAY_CNT) || 0;
                        grouped.PLAN_CNT += Number(item.PLAN_DAY_CNT) || 0;
                        grouped.EXEC_CNT += Number(item.ACTUAL_DAY_CNT) || 0;
                    });
                    developers.value.forEach(item => {
                         grouped.WORK_DAY_CNT += Math.floor(Number(item.WORK_DAY_CNT||'0'));
                    });
                    // console.log( grouped )
                    // 객체를 배열로 변환하여 반환
                    return grouped;
                });
                
                /* 담당자별 누적 시작 */
                const developerStatics = Vue.computed(() => {
                    // DEVELOPER별로 그룹화된 데이터를 저장할 객체
                    const grouped = {};
                    
                    developers.value.forEach(item => {
                        grouped[item.USR_UID] = {
                             USR_UID: item.USR_UID,
                             USR_NM: item.USR_NM,
                             WORK_DAY_CNT: Math.floor(Number(item.WORK_DAY_CNT||'0')),
                             LEVEL_HIGH_CNT: 0,
                             LEVEL_MID_CNT: 0,
                             LEVEL_LOW_CNT: 0,
                             REQ_CNT: 0,
                             PLAN_CNT: 0,
                             EXEC_CNT: 0    
                        }
                    });
                    
                    // menuData 순회하여 그룹화
                    menuData.value.forEach(item => {
                        const developerId = item.DEVELOPER || 'unknown'; // DEVELOPER가 없는 경우 대비
                        const developerName = item.USR_NM || '미지정'; // USR_NM이 없는 경우 대비
                        const workDayCnt = Math.floor(Number(item.WORK_DAY_CNT))|| 0; // USR_NM이 없는 경우 대비
                        
                        if (!grouped[developerId]) {
                            grouped[developerId] = {
                                USR_UID: developerId,
                                USR_NM: developerName,
                                WORK_DAY_CNT: workDayCnt,
                                LEVEL_HIGH_CNT: 0,
                                LEVEL_MID_CNT: 0,
                                LEVEL_LOW_CNT: 0,
                                REQ_CNT: 0,
                                PLAN_CNT: 0,
                                EXEC_CNT: 0
                            };
                        }
                        // PLAN_DAY_CNT와 ACTUAL_DAY_CNT 합산
                        if( item.DIFF_LEVEL === "상") {
                            grouped[developerId].LEVEL_HIGH_CNT += 1;
                        } else if( item.DIFF_LEVEL === "중") {
                            grouped[developerId].LEVEL_MID_CNT += 1;
                        } else if( item.DIFF_LEVEL === "하") {
                            grouped[developerId].LEVEL_LOW_CNT += 1;
                        }  
                        
                        grouped[developerId].REQ_CNT += Number(item.REQ_DAY_CNT) || 0;
                        grouped[developerId].PLAN_CNT += Number(item.PLAN_DAY_CNT) || 0;
                        grouped[developerId].EXEC_CNT += Number(item.ACTUAL_DAY_CNT) || 0;
                    });

                    // 객체를 배열로 변환하여 반환
                    return Object.values(grouped);
                });
                    
                // 총계 클릭 시 토글
                const toggleDeveloperStaticDetails = () => {
                    showDeveloperStaticDetails.value = !showDeveloperStaticDetails.value;
                };
                /* 담당자별 끝  */
                
                const getHolidayName = (day) => {
                    const formattedDate = DateUtils.formatDate(day);
                    const holiday = fixedHolidays.value.filter(item => item.USE_YN === 'Y').find(h => h.HOLIDAY_YMD === formattedDate);
                    let holidayName = day.getDay() === 0 ? "일요일" : (day.getDay() === 6 ? "토요일" : "");
                    
                    if( holiday && holiday.HOLIDAY_NM ) {
                        holidayName += ( (holidayName ? ", " : "")+ holiday.HOLIDAY_NM)
                    }
                    
                    return holidayName;
                    // return holiday && holiday.HOLIDAY_NM ? holiday.HOLIDAY_NM : '';
                };
                
                const popupSize = Vue.ref({
                    width : 500,
                    height : 500
                })

                // Fetch holidays via AJAX
                const fetchStepNms = async () => {
                    try {
                        isLoading.value = true;
                        const response = await $.ajax({
                            url: '/pms/data/stepNm.do',
                            method: 'GET',
                            dataType: 'json'
                        });
                        stepNms.value = response.stepNm; // .holidays || []; // Adjust based on your API response structure
                        
                        if( stepNms.value.length == 0 ) {
                            alert('상단의 [프로젝트관리],[참여자관리],[업무관리],[휴일관리]를 클릭하여 등록하십시오.')
                        }
                        
                        
                        const defaultSelectedStep = stepNms.value.find(step => step.SELECTED === 'Y');
                        
                        if (defaultSelectedStep) {
                            filter.value.STEP_NM = defaultSelectedStep.STEP_NM;
                            await fetchMenus();
                        } else if (stepNms.value && stepNms.value.length > 0) {
                            filter.value.STEP_NM = stepNms.value[0].STEP_NM;
                            const planEndYmd = stepNms.value[0].PLAN_END_YMD;
                            const plaStartYmd = stepNms.value[0].PLAN_START_YMD;
                            
                            filter.value.startDate = DateUtils.formatDate(DateUtils.addDays(new Date(planEndYmd+"T00:00:00"), -45)) > plaStartYmd ? DateUtils.formatDate(DateUtils.addDays(new Date(planEndYmd+"T00:00:00"), -45)) : plaStartYmd;
                            filter.value.endDate = planEndYmd;
                            
                            // STEP_NM이 변경되었으므로 fetchMenus 호출
                            await fetchMenus();
                        }
                        
                    } catch (err) {
                        console.error('Failed to fetch stepNms:', err);
                        error.value = 'Failed to load stepNms. Please try again later.';
                    } finally {
                        isLoading.value = false;
                    }
                };
                
                // 툴팁 초기화 함수
                const initializeTooltips = () => {
                    // 기존 툴팁 제거
                    const existingTooltips = document.querySelectorAll('.tooltip');
                    existingTooltips.forEach(tooltip => tooltip.remove());
            
                    // 새 툴팁 초기화
                    if (fixedHolidays.value.length > 0 || filteredEventDays.value.length > 0) {
                        const tooltipTriggerList = document.querySelectorAll('[data-bs-toggle="tooltip"]');
                        tooltipTriggerList.forEach(tooltipTriggerEl => {
                              new bootstrap.Tooltip(tooltipTriggerEl);
                        });
                     }
                };
    
                // filter.startDate와 filter.endDate 감시
                Vue.watch(
                  [() => filter.value.startDate, () => filter.value.endDate],
                  () => {
                      Vue.nextTick(() => {
                          initializeTooltips();
                      });
                  },
                  { deep: true }
                );
    
             // Fetch holidays via AJAX
                const fetchHolidays = async () => {
                    try {
                        isLoading.value = true;
                        const response = await $.ajax({
                            url: '/pms/data/holidays.do',
                            method: 'GET',
                            dataType: 'json'
                        });
                        fixedHolidays.value = (response.holiday || []);
                        
                        // 툴팁 초기화
                        if (fixedHolidays.value.length > 0) {
                            const tooltipTriggerList = document.querySelectorAll('[data-bs-toggle="tooltip"]');
                            tooltipTriggerList.forEach(tooltipTriggerEl => {
                                new bootstrap.Tooltip(tooltipTriggerEl);
                            });
                        }
                        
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
                                  )
                                : 0,
                            PROGRESS_DAYS: 0,
                            PRCS_RT: 0,
                            AUTH_CD : response.projectInfo.AUTH_CD,
                            EDIT_MODE : response.projectInfo.EDIT_MODE,
                            DEVELOPER_UID : response.projectInfo.DEVELOPER_UID
                        };
                        projectInfo.value.PROGRESS_DAYS = DateUtils.calculateWorkingDays(
                                response.projectInfo.START_DT, 
                                DateUtils.today('-'), 
                                false, 
                                false, 
                                fixedHolidays.value, 
                                []
                              );
                        projectInfo.value.PRCS_RT = Math.round((projectInfo.value.PROGRESS_DAYS/projectInfo.value.WORKING_DAYS)*100);
                        
                        eventDays.value = response.eventDays;
                        
                        console.log( eventDays.value );
                        
                        showToast( '조회되었습니다.' );
                    } catch (err) {
                        console.error('Failed to fetch project info:', err);
                        error.value = 'Failed to load project information. Please try again later.';
                    } finally {
                        isLoading.value = false;
                    }
                };
                
                const filteredEventDays = Vue.computed(function() {
                    const start = filter.value.startDate;
                    const end = filter.value.endDate;
                    
                    let result = eventDays.value;

                    if (start) {
                        result = result.filter(item => item.EVENT_YMD >= start);
                    }

                    if (end) {
                        result = result.filter(item => item.EVENT_YMD <= end);
                    }                
                    result.forEach((day) => { day.LEFT_POSITION = eventDayLinePosition(day)});
                    
                    return result;
                });
                
                const fetchDevelopers = async () => {
                    try {
                        isLoading.value = true;
                        const response = await $.ajax({
                            url: '/pms/data/developers.do',
                            method: 'GET',
                            dataType: 'json'
                        });
                        developers.value = response.developers; // Adjust based on your API response structure
                    } catch (err) {
                        console.error('Failed to fetch holidays:', err);
                        error.value = 'Failed to load holidays. Please try again later.';
                    } finally {
                        isLoading.value = false;
                    }
                };

                const fetchMenus = async () => {
                    try {
                        isLoading.value = true;
                        const response = await $.ajax({
                            url: '/pms/data/menus.do',
                            method: 'GET',
                            data: { STEP_NM : filter.value.STEP_NM},
                            dataType: 'json'
                        });
                        // menuData.value = response.menus; // Adjust based on your API response structure
                        
                        // menuData.value.splice(0, menuData.value.length, ...response.menus);
                        
                        /*
                        menuDataOri.value = JSON.parse(JSON.stringify(response.menus));
                        if( filter.value.viewTree) {
                            _menuData = transformToTreeData(menuDataOri.value);
                        } else {
                            _menuData = transformToTreeData(menuDataOri.value);
                        }
                        */
                       
                        _menuData = transformToFlatData(JSON.parse(JSON.stringify(response.menus)));
                         
                        menuData.value = JSON.parse(JSON.stringify(_menuData));
                        menuDataOld.value = JSON.parse(JSON.stringify(_menuData));
                        
                        // menuData.value = JSON.parse(JSON.stringify(response.menus));
                        // menuDataOld.value = JSON.parse(JSON.stringify(response.menus));
                        
                        // menuDataOld.value.splice(0, menuDataOld.value.length, ...response.menus);
                    } catch (err) {
                        console.error('Failed to fetch holidays:', err);
                        error.value = 'Failed to load holidays. Please try again later.';
                    } finally {
                        isLoading.value = false;
                        isInitialLoad.value = false; // 초기 로드 완료
                    }
                };
                
                // Fetch data when component is mounted
                Vue.onMounted(async () => {
                    await Promise.all([fetchStepNms(), fetchHolidays(), fetchProjectInfo(), fetchDevelopers() ]); // , fetchMenus()
                    
                    // 툴팁 초기화
                    if (fixedHolidays.value.length > 0) {
                        const tooltipTriggerList = document.querySelectorAll('[data-bs-toggle="tooltip"]');
                        tooltipTriggerList.forEach(tooltipTriggerEl => {
                            new bootstrap.Tooltip(tooltipTriggerEl);
                        });
                    }
                
                });

                const transformToFlatData = (menus) => {
                    // 메뉴를 ID로 빠르게 조회하기 위한 맵 생성
                    const menuMap = new Map();
                    menus.forEach(menu => menuMap.set(menu.MENU_ID, menu));
                
                    // 최하위 메뉴 식별: MENU_ID가 UP_MENU_ID로 참조되지 않는 메뉴
                    const upMenuIds = new Set(menus.map(menu => menu.UP_MENU_ID).filter(id => id));
                    const leafMenus = menus.filter(menu => !upMenuIds.has(menu.MENU_ID));
                
                    // 결과 배열 생성
                    const result = leafMenus.map(menu => {
                        // 경로 추적
                        const path = [];
                        let currentId = menu.MENU_ID;
                        while (currentId && menuMap.has(currentId)) {
                            const currentMenu = menuMap.get(currentId);
                            path.unshift({ id: currentMenu.MENU_ID, name: currentMenu.MENU_NM });
                            currentId = currentMenu.UP_MENU_ID;
                        }
                
                        // DEPTH 계산 (최상위 포함 경로 길이)
                        const depth = path.length;
                
                        // MENU1_ID, MENU1_NM: 최상위 메뉴 정보
                        const menu1 = path[0] || { id: '', name: '' };
                        const menu1Id = menu1.id || '';
                        const menu1Nm = menu1.name || '';
                
                        // MENU2_ID, MENU2_NM: 중간 메뉴 (최상위 제외, DEPTH 2면 빈 문자열)
                        let menu2Id = '';
                        let menu2Nm = '';
                        if (depth > 2) {
                            const middlePath = path.slice(1, -1); // 최상위와 최하위 제외
                            menu2Id = middlePath.map(item => item.id).join('>');
                            menu2Nm = middlePath.map(item => item.name).join('>');
                        }
                
                        // MENU3_ID: MENU_ID와 동일
                        const menu3Id = menu.MENU_ID;
                
                        // 원본 속성 복사 및 새 속성 추가
                        return {
                            ...menu, // 추가 속성 포함 복사
                            MENU1_ID: menu1Id,
                            MENU2_ID: menu2Id,
                            MENU1_NM: menu1Nm,
                            MENU2_NM: menu2Nm,
                            MENU3_ID: menu3Id
                        };
                    });
                
                    return result;
                }
                
                /**
                 * 계층형 메뉴 데이터를 트리 구조로 변환하는 함수
                 * @param {Array} menuData - 메뉴 데이터 배열
                 * @returns {Array} 트리 구조의 메뉴 데이터
                 */
                const transformToTreeData = (menuData) => {
                    // 메뉴 ID를 키로 하는 맵 생성
                    const menuMap = new Map();
                    const rootNodes = [];
                    
                    // 1단계: 모든 메뉴 아이템을 맵에 저장하고 children 배열 초기화
                    menuData.forEach(item => {
                        menuMap.set(item.MENU_ID, {
                            ...item,
                            children: []
                        });
                    });
                    
                    // 2단계: 각 메뉴 아이템을 부모에 연결하거나 루트 노드로 분류
                    menuData.forEach(item => {
                        const currentNode = menuMap.get(item.MENU_ID);
                        
                        // UP_MENU_ID가 있고 부모가 존재하는 경우
                        if (item.UP_MENU_ID && menuMap.has(item.UP_MENU_ID)) {
                            const parentNode = menuMap.get(item.UP_MENU_ID);
                            parentNode.children.push(currentNode);
                        } else {
                            // 부모가 없는 경우 루트 노드로 분류
                            rootNodes.push(currentNode);
                        }
                    });
                    
                    // 3단계: LEVEL과 LEAF 속성 설정
                    function setLevelAndLeaf(nodes, level = 0) {
                        nodes.forEach(node => {
                            node.LEVEL = level;
                            node.LEAF = node.children.length === 0;
                            
                            if (node.children.length > 0) {
                                setLevelAndLeaf(node.children, level + 1);
                            }
                        });
                    }
                    
                    // 4단계: START_YMD와 END_YMD 설정 (하위 항목 기준)
                    function setDateRangeFromChildren(nodes) {
                        nodes.forEach(node => {
                            // 자식 노드들을 먼저 처리 (후위 순회)
                            if (node.children.length > 0) {
                                setDateRangeFromChildren(node.children);
                                
                                // 자식 노드들의 START_YMD와 END_YMD 수집
                                const childrenStartDates = [];
                                const childrenEndDates = [];
                                
                                node.children.forEach(child => {
                                    if (child.START_YMD) {
                                        childrenStartDates.push(child.START_YMD);
                                    }
                                    if (child.END_YMD) {
                                        childrenEndDates.push(child.END_YMD);
                                    }
                                });
                                
                                // 자신의 START_YMD가 없을 경우 하위 항목의 MIN(START_YMD)로 설정
                                if (!node.START_YMD && childrenStartDates.length > 0) {
                                    node.START_YMD = Math.min(...childrenStartDates);
                                }
                                
                                // 자신의 END_YMD가 없을 경우 하위 항목의 MAX(END_YMD)로 설정
                                if (!node.END_YMD && childrenEndDates.length > 0) {
                                    node.END_YMD = Math.max(...childrenEndDates);
                                }
                            }
                        });
                    }
                    
                    setLevelAndLeaf(rootNodes);
                    setDateRangeFromChildren(rootNodes);
                    
                    return rootNodes;
                }

                const openPopupProject = () => {
                    popupSize.value = {
                        width : 900,
                        height : 500
                    }
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/project.do', '#ajax-popup-content');
                };

                const openPopupDeveloper = () => {
                    
                    popupSize.value = {
                        width : 1200,
                        height : 800
                    }
                    
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/developer.do', '#ajax-popup-content');
                };
                
                const openPopupMenuExcel = () => {
                    popupSize.value = {
                        width : 1000,
                        height : 500
                    }
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/menuExcel.do', '#ajax-popup-content');
                };
                
                // Toggle row visibility
                const openPopupMenu = function(item, col, idx) {
                    console.log(item, col, idx)
                    popupSize.value = {
                        width : 800,
                        height : 500
                    }
                    fetchAjaxContent('/pms/popup/menu.do', '#ajax-popup-content', item, col, idx);
                    
                    isMenuPopup.value = true;
                    // fetchAjaxContent('/pms/popup/menuExcel.do', '#ajax-popup-content');
                };

                const openPopupTodo = (item) => {
                    popupSize.value = {
                        width : 1000,
                        height : 800
                    }
                    
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/todo.do', '#ajax-popup-content', item);
                };

                const openPopupHoliday = () => {
                    
                    popupSize.value = {
                        width : 800,
                        height : 800
                    }
                    
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/holiday.do', '#ajax-popup-content');
                };

                const openPopupSr = () => {
                    popupSize.value = {
                        width : 1000,
                        height : 900
                    }
                    // Load content and mount Vue
                    fetchAjaxContent('/pms/popup/sr.do', '#ajax-popup-content');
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

                const fetchAjaxContent = (url, targetElement, item, col, idx) => {
                    
                    $.ajax({
                        url: url,
                        method: 'GET',
                        dataType: 'html',
                        success: (html) => {
                            $(targetElement).html(html);
                            mountPopupVue(url, item, col, idx);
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
                
                const mountPopupVue = (_url, item, col, idx) => {
                    // Define a Vue app for the popup
                    
                    if( _url == '/pms/popup/project.do') {
                        popupApp = Vue.createApp({
                            setup() {
                                const error = Vue.ref({});
                                const errors = Vue.ref({});
                                
                                const form = projectInfo; // Share the reactive form data
                                
                                eventDays.value.forEach(eventDay => {
                                    errors.value[eventDay.EVENT_UID] = { 
                                        EVENT_YMD: '', 
                                        EVENT_NM: '' 
                                    };
                                });
                                                                
                                const showSaveConfirmation = () => {
                                    error.value = {
                                            NAME: form.value.NAME ? '' : '프로젝트명을 입력해주세요.',
                                            START_DT: form.value.START_DT ? '' : '프로젝트 시작일자를 입력해주세요.',
                                            END_DT: form.value.END_DT ? '' : '프로젝트 종료일자를 입력해주세요.'
                                    };
                                    
                                    
                                    // 유효성 검사
                                    let isValid = true;
                                    eventDays.value.forEach(eventDay => {
                                        errors.value[eventDay.EVENT_UID] = {
                                            EVENT_YMD: eventDay.EVENT_YMD ? '' : '일자를 입력해주세요.',
                                            EVENT_NM: eventDay.EVENT_NM ? '' : '이벤트 명을 입력해주세요.',
                                        };
                                        if (Object.values(errors.value[eventDay.EVENT_UID]).some(error => error)) {
                                            isValid = false;
                                        }
                                    });
                                    
                                    if (!form.value.NAME || !form.value.START_DT || !form.value.END_DT || !isValid) {
                                        alert('모든 필드를 입력해주세요.');
                                        return;
                                    }
                                    
                                    const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                    modal.show();
                                    
                                    // saveNewProject();
                                }

                                const updateRowStatus = (eventDay) => {
                                    if (eventDay.ROW_STATUS !== 'inserted') {
                                        eventDay.ROW_STATUS = 'updated';
                                    }
                                };
                                
                                
                                const addRow = () => {
                                    // const newId = developers.value.length ? Math.max(...developers.value.map(u => u.id)) + 1 : 1;
                                    const newId = makeid(16);
                                    eventDays.value.push({
                                        EVENT_UID: newId,
                                        SELECTED: '',
                                        EVENT_YMD: '',
                                        EVENT_TIME: '',
                                        EVENT_NM: '', 
                                        COLOR: '',
                                        MEMO: '', 
                                        ROW_STATUS: 'inserted'
                                    });
                                    errors.value[newId] = { EVENT_YMD: '', EVENT_NM: '' };
                                
                                };

                                const deleteSelected = () => {
                                    eventDays.value.forEach(eventDay => {
                                        if (eventDay.SELECTED && eventDay.ROW_STATUS !== 'inserted') {
                                            eventDay.ROW_STATUS = 'deleted';
                                        }
                                    });
                                    
                                    eventDays.value = eventDays.value.filter(eventDay => {
                                        if (eventDay.SELECTED && eventDay.ROW_STATUS == 'inserted' ) {
                                            return false;
                                        } else {
                                            return true;
                                        }
                                        // return !developer.SELECTED;
                                    });
                                };
                                
                                const saveNewProject = () => {
                                    $.ajax({
                                        url: '/pms/save/project.do',
                                        method: 'POST',
                                        data: JSON.stringify({  ...form.value, eventDays: eventDays.value }),
                                        contentType: 'application/json',
                                        success: () => {
                                            
                                            //const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                            //modal.hide();
                                            fetchProjectInfo(); 
                                            /*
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
                                                                                                          ) ;
                                            projectInfo.value.PROGRESS_DAYS = DateUtils.calculateWorkingDays(
                                                                                                            form.value.START_DT, 
                                                                                                            DateUtils.today('-'), 
                                                                                                            false, 
                                                                                                            false, 
                                                                                                            fixedHolidays.value, 
                                                                                                            []
                                                                                                          );
                                            projectInfo.value.PRCS_RT = Math.round((projectInfo.value.PROGRESS_DAYS/projectInfo.value.WORKING_DAYS)*100);
                                            */
                                            
                                            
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
                                    errors,
                                    eventDays,
                                    addRow,
                                    updateRowStatus,
                                    deleteSelected,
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
                                const fileInput = Vue.ref(null);
                                const toastElements = Vue.ref(null);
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
                               // 담당자 선택행 삭제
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
                                // 담당자 선택행 삭제 취로
                                const undeleteSelected = () => {
                                    developers.value.forEach(developer => {
                                        if (developer.SELECTED && developer.ROW_STATUS === 'deleted') {
                                            developer.ROW_STATUS = 'updated';
                                        }
                                    });
                                };
                                
                                const calculateDayCnt = (item) => {
                                    item.WORK_DAY_CNT = Math.floor(calculateDuration(item.START_YMD, item.END_YMD, false, false));
                                    updateRowStatus(item)
                                }
                                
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
                                            // STATUS_NM: user.STATUS_NM ? '' : '상태를 선택해주세요.',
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
                                        formData.append('DEVELOPER_FILE', fileInput.value.files[0]);
                                        formData.append('DEVELOPER_FILE_CATEGORY', 'PMS');
                                        formData.append('DEVELOPER_SECTION_NM', 'PMS');
                                    }

                                    console.log( selectedFile.value )

                                    $.ajax({
                                        url: '/pms/save/developer.do',
                                        method: 'POST',
                                        data : formData, // JSON.stringify({ developers: developers.value, deletedRows: deletedRows.value }),
                                        processData : false,
                                        contentType : false,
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
                                    const maxSize = 20 * 1024 * 1024; // 20MB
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
                                            FILE : '파일 크기는 20MB를 초과할 수 없습니다.'
                                        };
                                        
                                        selectedFile.value = {};
                                        return;
                                    }
                                };
                                
                                return {
                                    developers,
                                    departments,
                                    fileInput,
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
                                    handleFileChange,
                                    calculateDayCnt
                                };
                            },
                            mounted() {
                                // 추가적인 초기화 작업이 필요하면 여기에 작성
                            }
                        });
                        // Mount the Vue app on the popup content
                        popupApp.mount('#ajax-popup-content');
                    } else if( _url == '/pms/popup/todo.do') {
                        popupApp = Vue.createApp({
                            setup() {
                                const errors = Vue.ref({});
                                const deletedRows = Vue.ref([]);
                                const todos = Vue.ref([]);
                                
                                todos.value.forEach(todo => {
                                    errors.value[todo.TODO_UID] = { 
                                        TODO: '', 
                                        PLAN_YMD: '' , 
                                        TRT_YMD: '' 
                                    };
                                });

                                const fetchTodos = async (item) => {
                                    try {
                                        isLoading.value = true;
                                        const response = await $.ajax({
                                            url: '/pms/data/todos.do',
                                            data : item,
                                            method: 'GET',
                                            dataType: 'json'
                                        });

                                        todos.value = response.todos || []; // 응답이 없으면 빈 배열로 초기화
                                        // todos 데이터 로드 후 errors 초기화
                                        errors.value = {};
                                        todos.value.forEach(todo => {
                                            errors.value[todo.TODO_UID] = {
                                                TODO: '',
                                                PLAN_YMD: '',
                                                TRT_YMD: ''
                                            };
                                        })
                                        
                                    } catch (err) {
                                        console.error('Failed to fetch todo:', err);
                                        error.value = 'Failed to load todo. Please try again later.';
                                    } finally {
                                        isLoading.value = false;
                                    }
                                }
                                
                                const addRow = () => {
                                    const newId = makeid(16);
                                    todos.value.push({
                                        STEP_NM: item.STEP_NM,
                                        MENU_ID: item.MENU_ID,
                                        TODO_UID: newId,
                                        TODO: '',
                                        RGIST_DT: DateUtils.today('-'),
                                        PLAN_YMD: '',
                                        TRT_YMD: '',
                                        ROW_STATUS: 'inserted'
                                    });
                                    errors.value[newId] = { TODO: '', PLAN_YMD: '', TRT_YMD: '' };
                                };
                               // 담당자 선택행 삭제
                                const deleteSelected = () => {
                                    todos.value.forEach(todo => {
                                        if (todo.SELECTED && todo.ROW_STATUS !== 'inserted') {
                                            todo.ROW_STATUS = 'deleted';
                                        }
                                    });
                                    
                                    todos.value = todos.value.filter(todo => {
                                        if (todo.SELECTED && todo.ROW_STATUS == 'inserted' ) {
                                            return false;
                                        } else {
                                            return true;
                                        }
                                        // return !todo.SELECTED;
                                    });
                                };
                                // 담당자 선택행 삭제 취로
                                const undeleteSelected = () => {
                                    todos.value.forEach(todo => {
                                        if (todo.SELECTED && todo.ROW_STATUS === 'deleted') {
                                            todo.ROW_STATUS = 'updated';
                                        }
                                    });
                                };

                                const updateRowStatus = (item) => {
                                    if (item.ROW_STATUS !== 'inserted') {
                                        item.ROW_STATUS = 'updated';
                                    }
                                };

                                const isReadOnly = (item) => {
                                    if( item.TRT_YMD !=null && item.TRT_YMD != "" ) {
                                        return true;
                                    } else {
                                        return false;
                                    }
                                }
                                const showSaveConfirmation = () => {
                                    errors.value = {};
                                    todos.value.forEach(todo => {
                                        errors.value[todo.TODO_UID] = {
                                            TODO: '',
                                            PLAN_YMD: '',
                                            TRT_YMD: ''
                                        };
                                    });

                                    // 유효성 검사
                                    let isValid = true;
                                    todos.value.forEach(todo => {
                                        errors.value[todo.TODO_UID] = {
                                            TODO: todo.TODO ? '' : '할일(TODO)을 입력해주세요.'
                                        };
                                        if (Object.values(errors.value[todo.TODO_UID]).some(error => error)) {
                                            isValid = false;
                                        }
                                    });

                                    if (!isValid) {
                                        alert('필드를 올바르게 입력해주세요.');
                                        return;
                                    }
                                    
                                    const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                    modal.show();
                                };

                                const saveTodos = () => {

                                    $.ajax({
                                        url: '/pms/save/todo.do',
                                        method: 'POST',
                                        data : JSON.stringify({ todos: todos.value }),
                                        processData : false,
                                        contentType : false,
                                        // contentType: 'application/json',
                                        success: (data, textStatus, jqXHR) => {
                                            //console.log( data )
                                            //console.log( textStatus )
                                            //console.log( textStatus )
                                             
                                            
                                            const item = menuData.value.find(item => item.STEP_NM === data.modelMap.STEP_NM
                                                                                     && item.MENU_ID === data.modelMap.MENU_ID);
                                            if (item) {
                                                // 반응형 데이터 갱신
                                                item.TODO_CNT = data.modelMap.cudCount;
                                                // menuData 변경으로 인해 watch가 트리거되므로 별도 저장 로직 불필요
                                            } else {
                                                console.warn('No item found with STEP_NM: '+ data.modelMap.STEP_NM + ', MENU_ID: ' + data.modelMap.MENU_ID );
                                            }
                                            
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

                                const cancelTodoPopup = () => {
                                    closeAjaxDialog();
                                };

                                const cancelPopup = () => {
                                    closeAjaxDialog();
                                };
                                
                                return {
                                    todos,
                                    errors,
                                    deletedRows,
                                    addRow,
                                    deleteSelected,
                                    undeleteSelected,
                                    updateRowStatus,
                                    showSaveConfirmation,
                                    saveTodos,
                                    cancelTodoPopup,
                                    cancelPopup,
                                    fetchTodos,
                                    isReadOnly
                                };
                            },
                            mounted() {
                                this.fetchTodos(item);
                                // 추가적인 초기화 작업이 필요하면 여기에 작성
                            }
                        });
                        // Mount the Vue app on the popup content
                        popupApp.mount('#ajax-popup-content');
                    } else if( _url == '/pms/popup/menuExcel.do') {
                        popupApp = Vue.createApp({
                            setup() {
                                const error = Vue.ref({});
                                const fileInput = Vue.ref(null);
                                const selectedFile = Vue.ref(null); // 선택된 파일 저장
                                const deleteAll = Vue.ref(false); // "모두 삭제 후 등록" 체크박스 상태
                                
                                const showSaveConfirmation = () => {
                                    error.value = {
                                            FILE: fileInput.value && fileInput.value.files.length > 0 ? '' : '업로드할 파일을 입력해주세요.'
                                        };
                                    
                                    if (!fileInput.value || fileInput.value.files.length === 0) {
                                        alert('파일을 선택해주세요.');
                                        return;
                                    }
                                    
                                    const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                    modal.show();
                                    
                                    // saveNewProject();
                                }
                                
                                const saveMenu = () => {
                                    const formData = new FormData();
                                    
                                    formData.append('MENU_FILE', fileInput.value.files[0]);  // selectedFile.value
                                    formData.append('MENU_FILE_CATEGORY', 'PMS');
                                    formData.append('MENU_SECTION_NM', 'PMS');
                                    formData.append('DELETE_ALL', deleteAll.value ? 'Y' : 'N'); // 체크박스 상태 전송
                                    
                                    $.ajax({
                                        url: '/pms/upload/menus.do',
                                        method: 'POST',
                                        data:  formData, // JSON.stringify({ developers: developers.value, deletedRows: deletedRows.value }),
                                        processData: false,
                                        contentType: false,
                                        // contentType: 'application/json',
                                        success: () => {
                                            fetchStepNms();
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
    
                                const cancelPopup = () => {
                                    
                                    closeAjaxDialog();
                                };

                                // 파일 선택 시 처리
                                const handleFileChange = (event) => {
                                    const files = event.target.files;
                                    selectedFile.value = files[0];
                                    
                                    // 파일 유효성 검사
                                    const maxSize = 20 * 1024 * 1024; // 20MB
                                    const allowedTypes = ['application/vnd.ms-excel', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'];
                                    
                                    // error.value.file = '';
                                    if (!allowedTypes.includes(files[0].type)) {
                                        error.value = {
                                            FILE : '허용되지 않은 파일 형식입니다.'
                                        };
                                        selectedFile.value = {};
                                        return;
                                    }
                                    if (files[0].size > maxSize) {
                                        errors.value['FILE'] = {
                                            FILE : '파일 크기는 20MB를 초과할 수 없습니다.'
                                        };
                                        
                                        selectedFile.value = {};
                                        return;
                                    }
                                };
                                
                                const downloadMenu = () => {
                                    window.open('/download/menu.do', '_blank');
                                }
                                return {
                                    error,
                                    fileInput,
                                    deleteAll,
                                    showSaveConfirmation,
                                    saveMenu,
                                    cancelPopup,
                                    handleFileChange,
                                    downloadMenu
                                };
                            },
                            mounted() {
                                
                            }
                        });
                        // Mount the Vue app on the popup content
                        popupApp.mount('#ajax-popup-content');
                    } else if( _url == '/pms/popup/menu.do') {
                        console.log( item , col, idx )
                        popupApp = Vue.createApp({
                            setup() {
                                const error = Vue.ref({});
                                const form  = Vue.reactive(item); // Vue.ref(JSON.parse(JSON.stringify(item)));
                                const formOri = Vue.ref(JSON.parse(JSON.stringify(item))); // _.cloneDeep(item); // 
                                isMenuPopup.value = true;
                                console.log( "isMenuPopup.value ", isMenuPopup.value )
                                const showSaveConfirmation = () => {
                                    error.value = {
                                            STEP_NM: form.STEP_NM  ? '' : '단계명을 선택(입력)해주세요.',
                                            MENU_ID: form.MENU_ID ? '' : '업무 3단계 코드를 입력해주세요.',
                                            MENU3_NM: form.MENU3_NM ? '' : '업무 3단계 명을 입력해주세요.',
                                            PLAN_YMD: !form.PLAN_START_YMD||!form.PLAN_END_YMD||form.PLAN_START_YMD+(form.PLAN_START_HALF_YN === 'Y' ? '12' : '00') <= form.PLAN_END_YMD+(form.PLAN_END_HALF_YN === 'Y' ? '12' : '00') ? '' : '계획 종료일은 계획시작일 이후로 입력해주세요.',
                                            ACTUAL_YMD: !form.ACTUAL_START_YMD||!form.ACTUAL_END_YMD||form.ACTUAL_START_YMD+(form.ACTUAL_START_HALF_YN === 'Y' ? '12' : '00') <= form.ACTUAL_END_YMD+(form.ACTUAL_END_HALF_YN === 'Y' ? '12' : '00') ? '' : '실행 종료일은 계획시작일 이후로 입력해주세요.',
                                        };
                                    
                                    if (!form.STEP_NM || !form.MENU_ID || !form.MENU3_NM || error.value.PLAN_YMD || error.value.ACTUAL_YMD ) {
                                        alert('입력값을 확인해주세요.');
                                        return;
                                    }
                                    
                                    const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                    modal.show();
                                    
                                    // saveNewProject();
                                }
                                
                                const showDeleteConfirmation  = () => {
                                    const modal = new bootstrap.Modal(document.getElementById('confirmDeleteModal'));
                                    modal.show();
                                }
                                
                                const saveMenu = () => {
                                    $.ajax({
                                        url: '/pms/save/menu.do',
                                        method: 'POST',
                                        data: JSON.stringify(form),
                                        contentType: 'application/json',
                                        success: () => {
                                            fetchStepNms();
                                            closeAjaxDialog();
                                        },
                                        error: (err) => {
                                            console.error('메뉴 저장 실패:', err);
                                            alert('메뉴 저장에 실패했습니다.');
                                        }
                                    });
                                    isMenuPopup.value = false;
                                };

                                const deleteMenu = () => {
                                    $.ajax({
                                        url: '/pms/delete/menu.do',
                                        method: 'POST',
                                        data: JSON.stringify(form),
                                        contentType: 'application/json',
                                        success: () => {
                                            fetchStepNms();
                                            closeAjaxDialog();
                                        },
                                        error: (err) => {
                                            console.error('메뉴 저장 실패:', err);
                                            alert('메뉴 저장에 실패했습니다.');
                                        }
                                    });
                                    isMenuPopup.value = false;
                                };
                                
                                const cancelPopup = () => {
                                    closeAjaxDialog();
                                    Object.assign(item, formOri.value)
                                    isMenuPopup.value = false;
                                };
    
                                return {
                                    form,
                                    error,
                                    stepNms,
                                    developers,
                                    statuses,
                                    showSaveConfirmation,
                                    saveMenu,
                                    showDeleteConfirmation,
                                    deleteMenu,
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
                    } else if( _url == '/pms/popup/holiday.do') {
                        popupApp = Vue.createApp({
                            setup() {
                                const errors = Vue.ref({});
                                const deletedRows = Vue.ref([]);
                                const selectedFile = Vue.ref({}); // 선택된 파일 저장
                                
                                fixedHolidays.value.forEach(holiday => {
                                    errors.value[holiday.HOLIDAY_UID] = { 
                                        HOLIDAY_YMD: '', 
                                        HOLIDAY_NM: '' , 
                                        USE_YN: '' 
                                    };
                                });

                                const addRow = () => {
                                    // const newId = holidays.value.length ? Math.max(...holidays.value.map(u => u.id)) + 1 : 1;
                                    const newId = makeid(16);
                                    fixedHolidays.value.push({
                                        HOLIDAY_UID: 'PJT-'+newId,
                                        HOLIDAY_YMD: '',
                                        HOLIDAY_NM: '',
                                        USE_YN: 'Y',
                                        ROW_STATUS:'inserted'
                                    });
                                    errors.value['PJT-'+newId] = { HOLIDAY_UID: '', HOLIDAY_YMD: '', HOLIDAY_NM: '', USE_YN : '' };
                                };
                               // 담당자 선택행 삭제
                                const deleteSelected = () => {
                                    fixedHolidays.value.forEach(holiday => {
                                        if (holiday.SELECTED && holiday.ROW_STATUS !== 'inserted') {
                                            holiday.ROW_STATUS = 'deleted';
                                        }
                                    });
                                    
                                    fixedHolidays.value = fixedHolidays.value.filter(holiday => {
                                        if (holiday.SELECTED && holiday.ROW_STATUS == 'inserted' ) {
                                            return false;
                                        } else {
                                            return true;
                                        }
                                        // return !holiday.SELECTED;
                                    });
                                };
                                // 담당자 선택행 삭제 취로
                                const undeleteSelected = () => {
                                    fixedHolidays.value.forEach(holiday => {
                                        if (holiday.SELECTED && holiday.ROW_STATUS === 'deleted') {
                                            holiday.ROW_STATUS = 'updated';
                                        }
                                    });
                                };
                                
                                const restoreRow = (item) => {
                                    fixedHolidays.value.push({ ...item, ROW_STATUS: 'updated', SELECTED: false });
                                    deletedRows.value = deletedRows.value.filter(row => row.USR_UID !== item.USR_UID);
                                };

                                const updateRowStatus = (item) => {
                                    if (item.ROW_STATUS !== 'inserted') {
                                        item.ROW_STATUS = 'updated';
                                    }
                                };

                                const isReadOnly = (item) => {
                                    if( item.HOLIDAY_UID.indexOf('CMN') === 0 ) {
                                        return true;
                                    } else {
                                        return false;
                                    }
                                }
                                const showSaveConfirmation = () => {
                                    errors.value = {};
                                    fixedHolidays.value.forEach(holiday => {
                                        errors.value[holiday.HOLIDAY_UID] = {
                                            HOLIDAY_YMD: '',
                                            HOLIDAY_NM: '',
                                            USE_YN: 'Y'
                                        };
                                    });
                                    // 유효성 검사
                                    let isValid = true;
                                    fixedHolidays.value.forEach(holiday => {
                                        errors.value[holiday.HOLIDAY_UID] = {
                                            HOLIDAY_YMD: holiday.HOLIDAY_YMD ? '' : '일자를 입력해주세요.',
                                            HOLIDAY_NM: holiday.HOLIDAY_NM ? '' : '휴일명을 입력해주세요.',
                                        };
                                        if (Object.values(errors.value[holiday.HOLIDAY_UID]).some(error => error)) {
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

                                const saveNewHolidays = () => {
                                    $.ajax({
                                        url: '/pms/save/holiday.do',
                                        method: 'POST',
                                        data : JSON.stringify({ holidays: fixedHolidays.value}), 
                                        processData : false,
                                        contentType : false,
                                        // contentType: 'application/json',
                                        success: () => {
                                            fetchHolidays();
                                            
                                            const successModal = new bootstrap.Modal(document.getElementById('saveSuccessModal'));
                                            successModal.show();
                                            closeAjaxDialog();
                                        },
                                        error: (err) => {
                                            console.error('휴일 저장 실패:', err);
                                            alert('휴일 저장에 실패했습니다.');
                                        }
                                    });
                                };

                                const cancelNewHolidays = () => {
                                    fetchDevelopers();
                                    
                                    closeAjaxDialog();
                                };

                                const cancelPopup = () => {
                                    closeAjaxDialog();
                                };


                                return {
                                    fixedHolidays,
                                    errors,
                                    deletedRows,
                                    addRow,
                                    deleteSelected,
                                    undeleteSelected,
                                    restoreRow,
                                    updateRowStatus,
                                    showSaveConfirmation,
                                    saveNewHolidays,
                                    cancelNewHolidays,
                                    cancelPopup,
                                    isReadOnly
                                };
                            },
                            mounted() {
                                // 추가적인 초기화 작업이 필요하면 여기에 작성
                            }
                        });
                        // Mount the Vue app on the popup content
                        popupApp.mount('#ajax-popup-content');
                    } else if( _url == '/pms/popup/sr.do') {
                        popupApp = Vue.createApp({
                            setup() {
                                const error = Vue.ref({});
                                const images = Vue.ref([]);
                                const isDragging = Vue.ref(false);

                                const handleDragOver = () => {
                                    isDragging.value = true;
                                };
                                
                                const handleDragLeave = () => {
                                    isDragging.value = false;
                                };
                                
                                const handleDrop = (event) => {
                                    isDragging.value = false;
                                    error.value['IMAGE'] = '';
                                    const files = event.dataTransfer.files;
                                    processFiles(files);
                                };
                                
                                const handleFileSelect = (event) => {
                                    error.value['IMAGE'] = '';
                                    const files = event.target.files;
                                    processFiles(files);
                                };
                                
                                const handlePaste = (event) => {
                                    error.value['IMAGE'] = '';
                                    const items = (event.clipboardData || event.originalEvent.clipboardData).items;
                                    for (const item of items) {
                                        if (item.type.startsWith('image/')) {
                                            const file = item.getAsFile();
                                            processFiles([file]);
                                        } else {
                                            error.value['IMAGE'] = '이미지 파일만 붙여넣기 가능합니다.';
                                        }
                                    }
                                };
                                const processFiles = (files) => {
                                    for (const file of files) {
                                        if (file && file.type.startsWith('image/')) {
                                            const reader = new FileReader();
                                            reader.onload = (e) => {
                                                images.value.push(e.target.result);
                                            };
                                            reader.readAsDataURL(file);
                                        } else {
                                            error.value['IMAGE'] = '이미지 파일만 업로드 가능합니다.';
                                        }
                                    }
                                };
                                const deleteImage = (index) => {
                                    images.value.splice(index, 1);
                                };
                                
                                const showSaveConfirmation = () => {
                                    
                                    const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                                    modal.show();
                                    
                                    // saveNewProject();
                                }
                                
                                const saveSr = () => {
                                    const formData = new FormData();
                                    
                                    $.ajax({
                                        url: '/pms/save/sr.do',
                                        method: 'POST',
                                        data:  formData, // JSON.stringify({ developers: developers.value, deletedRows: deletedRows.value }),
                                        processData: false,
                                        contentType: false,
                                        // contentType: 'application/json',
                                        success: () => {
                                            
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
    
                                const cancelPopup = () => {
                                    
                                    closeAjaxDialog();
                                };

                                
                                return {
                                    error,
                                    images,
                                    handleDragOver,
                                    handleDragLeave,
                                    handleDrop,
                                    handleFileSelect,
                                    handlePaste,
                                    processFiles,
                                    deleteImage,
                                    showSaveConfirmation,
                                    saveSr,
                                    cancelPopup
                                };
                            },
                            mounted() {
                                
                            }
                        });
                        
                        popupApp.mount('#ajax-popup-content');
                    }
                };

                const submitChangedItem = async (changedItem) => {
                    if ( isMenuPopup.value ) {
                        return;
                    }
                    
                    try {
                        const response = await $.ajax({
                            url: '/pms/save/menu.do', // 서버의 저장 엔드포인트
                            method: 'POST',
                            data: JSON.stringify(changedItem),
                            contentType: 'application/json',
                            dataType: 'json'
                        });
                        
                        showToast(response ? '저장되었습니다.' : '저장에 실패했습니다.');
                        // 성공 처리
                        console.log('Item saved successfully:', response);
                        // 필요 시 UI 업데이트 (예: 성공 메시지 표시)
                        // alert('변경 사항이 저장되었습니다.');
                        
                    } catch (err) {
                        console.error('Failed to save item:', err);
                        // 에러 처리
                        // alert('변경 사항 저장에 실패했습니다.');
                    }
                };
                
                // const submitChangedItemDebounced = _.debounce(submitChangedItem, 300); // 1초 대기, 1000
                
                // 디바운스 함수를 저장할 Map
                const debouncedFunctions = new Map();
        
                // 디바운스 함수 생성 및 가져오기
                const getDebouncedFunction = (changedItem) => {
                    if (!debouncedFunctions.has(changedItem.STEP_NM + "_" + changedItem.MENU_ID)) {
                        debouncedFunctions.set(changedItem.STEP_NM + "_" + changedItem.MENU_ID, _.debounce((changedItem) => {
                            submitChangedItem(changedItem);
                        }, 1000));
                    }
                    return debouncedFunctions.get(changedItem.STEP_NM + "_" + changedItem.MENU_ID);
                };
        
                // Watch menuData for changes and update lastChangedItem
                Vue.watch(menuData, (newData, oldData) => {
                    if (isInitialLoad.value || isSorting.value ) {
                        console.log('Initial load, skipping submit');
                        return;
                    }
                    console.log( " isMenuPopup.value : ", isMenuPopup.value);
                    if ( isMenuPopup.value ) {
                        return;
                    }
                    
                    // 데이터가 유효한지 확인
                    if (!newData || !oldData || !Array.isArray(newData) || !Array.isArray(oldData)) {
                        return;
                    }
                    
                    
                    const changedItem = newData.find((item, index) => {
                        const oldItem = menuDataOld.value[index];
                        if (!oldItem || !item) return false;
                        
                        // PLAN_START_YMD와 PLAN_END_YMD 비교
                        if (item.PLAN_START_YMD && item.PLAN_END_YMD) {
                            const startDate = new Date(item.PLAN_START_YMD);
                            const endDate = new Date(item.PLAN_END_YMD);
                            if (startDate > endDate) {
                                let msg = [];
                                if( item.MENU1_NM) {
                                    msg.push( item.MENU1_NM );
                                }
                                if( item.MENU2_NM) {
                                    msg.push( item.MENU2_NM );
                                }
                                
                                if( item.MENU3_NM) {
                                    msg.push( item.MENU3_NM );
                                }
                                
                                alert('업무 "' + msg + '"의 계획 시작일은 계획 종료일보다 클 수 없습니다.');
                                
                                // 변경 전 값으로 복원
                                item.PLAN_START_YMD = oldItem.PLAN_START_YMD;
                                item.PLAN_END_YMD = oldItem.PLAN_END_YMD;
                                item.PLAN_START_HALF_YN = oldItem.PLAN_START_HALF_YN;
                                item.PLAN_END_HALF_YN = oldItem.PLAN_END_HALF_YN;

                                return false; // 저장 방지
                            }
                        }
                        
                        if (item.ACTUAL_START_YMD && item.ACTUAL_END_YMD) {
                            const startDate = new Date(item.ACTUAL_START_YMD);
                            const endDate = new Date(item.ACTUAL_END_YMD);
                            if (startDate > endDate) {
                                let msg = [];
                                if( item.MENU1_NM) {
                                    msg.push( item.MENU1_NM );
                                }
                                if( item.MENU2_NM) {
                                    msg.push( item.MENU2_NM );
                                }
                                
                                if( item.MENU3_NM) {
                                    msg.push( item.MENU3_NM );
                                }
                                
                                alert('업무 "' + msg.join(' > ') + '"의 실행 시작일은 실행 종료일보다 클 수 없습니다.');
                                
                                // 변경 전 값으로 복원
                                item.ACTUAL_START_YMD = oldItem.ACTUAL_START_YMD;
                                item.ACTUAL_END_YMD = oldItem.ACTUAL_END_YMD;
                                item.ACTUAL_START_HALF_YN = oldItem.ACTUAL_START_HALF_YN;
                                item.ACTUAL_END_HALF_YN = oldItem.ACTUAL_END_HALF_YN;

                                return false; // 저장 방지
                            }
                        }
                        return Object.keys(item).some(key => item[key] !== oldItem[key]);
                    });                    
                    
                    
                    /*
                    const changedItem = newData.find((item, index) => {
                        const oldItem = oldData[index];
                        if (!oldItem || !item) return false;

                        return Object.keys(item).some(key => item[key] !== oldItem[key]);
                    });
                    */
                    if (changedItem) {
                          // PLAN_START_YMD와 REQ_DAY_CNT가 모두 존재하는 경우
                        if (changedItem.REQ_DAY_CNT && changedItem.PLAN_START_YMD && !changedItem.PLAN_END_YMD) {
                            // PLAN_START_YMD를 Date 객체로 변환
                            const startDate = new Date(changedItem.PLAN_START_YMD + "T00:00:00");
                            // REQ_DAY_CNT만큼 날짜를 더함
                            const endDate = DateUtils.addDays(startDate, Number(changedItem.REQ_DAY_CNT)-1);
                            // PLAN_END_YMD를 포맷팅하여 설정
                            changedItem.PLAN_END_YMD = DateUtils.formatDate(endDate);
                        }
                          
                        if( (changedItem.STATUS_NM == '진행중' || changedItem.STATUS_NM == '테스트요청'  || changedItem.STATUS_NM ==  '테스트중'  || changedItem.STATUS_NM ==  '완료')){
                           if( !changedItem.ACTUAL_START_YMD ) {
                                changedItem.ACTUAL_START_YMD = DateUtils.today('-');
                            }
                                
                            let diff = 0;
                            if( changedItem.PLAN_START_YMD && changedItem.PLAN_END_YMD ) {
                                diff = calculateDuration(changedItem.PLAN_START_YMD, changedItem.PLAN_END_YMD, changedItem.PLAN_START_HALF_YN, changedItem.PLAN_END_HALF_YN);
                            } else {
                                diff = changedItem.REQ_DAY_CNT;
                            }
                             
                            if( diff && diff > 0 && !changedItem.ACTUAL_END_YMD) {
                                const startDate = new Date(changedItem.ACTUAL_START_YMD + "T00:00:00");
                                const endDate = DateUtils.addDays(startDate, diff-1);
                                changedItem.ACTUAL_END_YMD = DateUtils.formatDate(endDate);
                            }
                        }
                        
                        changedItem.PLAN_DAY_CNT = calculateDuration(changedItem.PLAN_START_YMD, changedItem.PLAN_END_YMD, changedItem.PLAN_START_HALF_YN, changedItem.PLAN_END_HALF_YN);
                        changedItem.ACTUAL_DAY_CNT = calculateDuration(changedItem.ACTUAL_START_YMD, changedItem.ACTUAL_END_YMD, changedItem.ACTUAL_START_HALF_YN, changedItem.ACTUAL_END_HALF_YN);
                         
                        lastChangedItem.value = { ...changedItem };
                        
                        menuDataOld.value = JSON.parse(JSON.stringify(menuData.value));
                        
                        // submitChangedItemDebounced(changedItem);
                        const debouncedSubmit = getDebouncedFunction(changedItem);
                        debouncedSubmit(changedItem);
                        
                    }
                }, { deep: true, immediate: true });

                Vue.watchEffect(() => {
                    // console.log('menuData changed:', JSON.stringify(menuData.value));
                });
                
                
                // Unique MENU1_NM, MENU2_NM, MENU3_NM
                const uniqueMenu1 = Vue.computed(function() {
                    return [...new Set(menuData.value.map(item => item.MENU1_NM))].sort();
                });
                const uniqueMenu2 = Vue.computed(function() {
                    if (!filter.value.menu1) {
                        // If no MENU1_NM selected, return all unique MENU2_NM values
                        return [...new Set(menuData.value.map(item => item.MENU2_NM))].sort();
                    }
                    // Filter MENU2_NM values where MENU1_NM matches filter.MENU1_NM
                    return [
                      ...new Set(
                        menuData.value
                          .filter(item => item.MENU1_NM === filter.value.menu1)
                          .map(item => item.MENU2_NM)
                      ),
                    ].sort();
                });
                const uniqueMenu3 = Vue.computed(function() {
                    return [...new Set(menuData.value.map(item => item.MENU3_NM))].sort();
                });

                // Stats with percentages
                const stats = Vue.computed(function() {
                    const total = menuData.value.length;
                    const notStarted = menuData.value.filter(item => item.STATUS_NM === '시작전').length;
                    const inProgress = menuData.value.filter(item => item.STATUS_NM === '진행중').length;
                    const testReq = menuData.value.filter(item => item.STATUS_NM === '테스트요청').length;
                    const testing = menuData.value.filter(item => item.STATUS_NM === '테스트중').length;
                    const completed = menuData.value.filter(item => item.STATUS_NM === '완료').length;
                    return {
                        notStarted,
                        inProgress,
                        testing,
                        completed,
                        notStartedPercent: total ? ((notStarted / total) * 100).toFixed(1) : 0,
                        inProgressPercent: total ? ((inProgress / total) * 100).toFixed(1) : 0,
                        testReqPercent: total ? ((testReq / total) * 100).toFixed(1) : 0,
                        testingPercent: total ? ((testing / total) * 100).toFixed(1) : 0,
                        completedPercent: total ? ((completed / total) * 100).toFixed(1) : 0
                    };
                });

                // Month spans for colspan
                const monthSpans = Vue.computed(function() {
                    let start = new Date(filter.value.startDate+"T00:00:00");
                    let end = new Date(filter.value.endDate+"T00:00:00");
                    
                    const months = [];
                    let current = new Date(start); ; // new Date(start.getFullYear(), start.getMonth(), 1);
                    
                    if (filter.value.viewWeek) {
                        const weekStart = new Date(current);
                        weekStart.setDate(current.getDate() - (current.getDay() === 0 ? 6 : current.getDay() - 1));
                        current = new Date(weekStart);
                        
                        start = new Date(current);
                        const weekEnd = new Date(filter.value.endDate+"T00:00:00");
                        weekEnd.setDate(end.getDate() + 7-end.getDay());
                        end = new Date(weekEnd);
                    }
                    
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
                const filteredDayHeaders = Vue.computed(function() {
                    const start = new Date(filter.value.startDate+"T00:00:00");
                    let end = new Date(filter.value.endDate+"T00:00:00");
                    const days = [];
                    
                    if (filter.value.viewWeek) {
                        // 주 단위 조회 (unchecked)
                        let current = new Date(start);
                        
                        const weekEnd = new Date(filter.value.endDate+"T00:00:00");
                        weekEnd.setDate(end.getDate() + 7-end.getDay());
                        end = new Date(weekEnd);
                        
                        while (current <= end) {
                            // 주의 첫 날(월요일)로 설정
                            const weekStart = new Date(current);
                            weekStart.setDate(current.getDate() - (current.getDay() === 0 ? 6 : current.getDay() - 1));
                            if (weekStart <= end) {
                                days.push(weekStart);
                            }
                            current = DateUtils.addDays(current, 7); // 다음 주로 이동
                        }
                    } else {
                        let current = new Date(start);
                        while (current <= end) {
                            days.push(new Date(current));
                            current = DateUtils.addDays(current, 1);
                        }
                    }
                    return days;
                });

                // Filtered days
                const filteredDays = Vue.computed(function() {
                    const start = new Date(filter.value.startDate+"T00:00:00");
                    let end = new Date(filter.value.endDate+"T00:00:00");
                    const days = [];
                    
                    let current = new Date(start);
                    if (filter.value.viewWeek) {
                        const weekStart = new Date(current);
                        weekStart.setDate(current.getDate() - (current.getDay() === 0 ? 6 : current.getDay() - 1));
                        current = new Date(weekStart);
                        
                        const weekEnd = new Date(filter.value.endDate+"T00:00:00");
                        weekEnd.setDate(end.getDate() + 7-end.getDay());
                        end = new Date(weekEnd);
                    }
                    
                    while (current <= end) {
                        days.push(new Date(current));
                        current = DateUtils.addDays(current, 1);
                    }
                    
                    return days;
                });
                
                Vue.watch(filteredDays, () => {
                    // 기존 툴팁 제거
                    const existingTooltips = document.querySelectorAll('.tooltip');
                    existingTooltips.forEach(tooltip => tooltip.remove());

                    // fixedHolidays가 로드된 경우에만 툴팁 초기화
                    if (fixedHolidays.value.length > 0) {
                        const tooltipTriggerList = document.querySelectorAll('[data-bs-toggle="tooltip"]');
                        tooltipTriggerList.forEach(tooltipTriggerEl => {
                            new bootstrap.Tooltip(tooltipTriggerEl);
                        });
                    }
                });
                
                // Filter schedules
                const filterSchedules = function() {
                    // Trigger re-computation of filteredData
                };

                // Sort data
                const sortBy = function(column) {
                    isSorting.value = true; // 정렬 시작
                    
                    if (sortColumn.value === column) {
                        sortDirection.value *= -1;
                    } else {
                        sortColumn.value = column;
                        sortDirection.value = 1;
                    }
                    menuData.value.sort(function(a, b) {
                        let valA = a[column] || '';
                        let valB = b[column] || '';
                        if (column === 'date') {
                            valA = a.PLAN_START_YMD || '';
                            valB = b.PLAN_START_YMD || '';
                        }
                        return valA > valB ? sortDirection.value : -sortDirection.value;
                    });
                    
                    Vue.nextTick(() => {
                        isSorting.value = false; // 정렬 완료
                    });
                };


                // Calculate duration with half-day support
                const calculateDuration = function(start, end, startHalfDay, endHalfDay, type) {
                    if (!start || !end) return 0;
                    var  workDay = DateUtils.calculateWorkingDays(start, end, startHalfDay === 'Y', endHalfDay === 'Y', fixedHolidays.value, []);
                    
                    return workDay%1 == 0 ? workDay+'.0' : workDay;
                };
                // Progress STATUS_NM with half-day support
                const getProgressStatusClass = function(item) {
                    const today = new Date();
                    const planStart = item.PLAN_START_YMD ? DateUtils.adjustHalfDay(item.PLAN_START_YMD, item.PLAN_START_HALF_YN === 'Y', 'START') : null;
                    const planEnd = item.PLAN_END_YMD ? DateUtils.addDays(DateUtils.adjustHalfDay(item.PLAN_END_YMD, item.PLAN_END_HALF_YN === 'Y', 'END'), 1) : null;
                    const actualStart = item.ACTUAL_START_YMD ? DateUtils.adjustHalfDay(item.ACTUAL_START_YMD, item.ACTUAL_START_HALF_YN === 'Y', 'START') : null;
                    const actualEnd = item.ACTUAL_END_YMD ? DateUtils.addDays(DateUtils.adjustHalfDay(item.ACTUAL_END_YMD, item.ACTUAL_END_HALF_YN === 'Y', 'END'), 1) : null;

                    /*
                    const isDone = (item.STATUS_NM ==='테스트요청' || item.STATUS_NM ==='테스트중' || item.STATUS_NM ==='완료' ) ? true : false
                    if (!planStart || !planEnd) return 'true';
                    if (item.STATUS_NM ==='시작전' && today > planStart ) return 'true';
                    if (item.STATUS_NM ==='시작전') return '시작전';
                    if (!actualStart && today < planStart) return '시작전';
                    if (!actualStart) return '지연(미착수)';
                    if (!isDone && actualStart && actualStart < planStart) return '조기착수';
                    if (isDone && actualEnd && actualEnd < planEnd) return '조기완료';
                    if (isDone && actualEnd && DateUtils.isSameDateTime(actualEnd, planEnd)) return '적기완료';
                    if (isDone && actualEnd && actualEnd > planEnd) return '지연완료';
                    if (today > planEnd) return '지연-계획도과';
                    return '진행중';
                    */
                    const isDone = (item.STATUS_NM ==='테스트요청' || item.STATUS_NM ==='테스트중' || item.STATUS_NM ==='완료' ) ? true : false;
                    const isGoing = (item.STATUS_NM ==='진행중' && item.STATUS_NM ==='테스트요청' || item.STATUS_NM ==='테스트중' || item.STATUS_NM ==='완료' ) ? true : false;
                    
                    if (!planStart || !planEnd) return 'text-error';

                    if (item.STATUS_NM ==='시작전' && today > DateUtils.addDays(planEnd, 1.5) ) return 'text-error';
                    if (item.STATUS_NM ==='시작전' && today > DateUtils.addDays(planStart, 1.5) ) return 'text-warn';
                    if (item.STATUS_NM ==='시작전') return '';
                    
                    if (isGoing && !actualStart) return 'text-warn';
                    
                    if (item.STATUS_NM ==='진행중' && actualStart && actualStart < planStart) return '';
                    if (item.STATUS_NM ==='진행중' && actualStart && DateUtils.isSameDateTime(actualStart, planStart)) return '';
                    if (item.STATUS_NM ==='진행중' && actualStart && actualStart > today) return 'text-error';
                    if (item.STATUS_NM ==='진행중' && actualStart && actualStart > DateUtils.addDays(planStart, 1.5)) return 'text-warn';
                    
                    if (isDone && actualEnd && today < actualEnd) return 'text-error';
                    if (isDone && actualEnd && actualEnd < planEnd) return '';
                    if (isDone && actualEnd && DateUtils.isSameDateTime(actualEnd, planEnd)) return '';
                    if (isDone && actualEnd && actualEnd > DateUtils.addDays(planEnd, 1.5)) return 'text-warn';
                    
                    return '';
                };
                
                const getDateClass = function(item, type) {

                    const startKey = type === 'plan' ? 'PLAN_START_YMD' : 'ACTUAL_START_YMD';
                    const endKey = type === 'plan' ? 'PLAN_END_YMD' : 'ACTUAL_END_YMD';
                    
                    if( item[startKey] && item[endKey] && item[startKey] > item[endKey] ){
                        return 'text-error';
                    } else {
                        return '';
                    }
                }
                // Progress STATUS_NM with half-day support
                const getProgressStatus = function(item) {
                    const today = new Date();
                    const planStart = item.PLAN_START_YMD ? DateUtils.adjustHalfDay(item.PLAN_START_YMD, item.PLAN_START_HALF_YN === 'Y', 'START') : null;
                    const planEnd = item.PLAN_END_YMD ? DateUtils.addDays(DateUtils.adjustHalfDay(item.PLAN_END_YMD, item.PLAN_END_HALF_YN === 'Y', 'END'), 1) : null;
                    const actualStart = item.ACTUAL_START_YMD ? DateUtils.adjustHalfDay(item.ACTUAL_START_YMD, item.ACTUAL_START_HALF_YN === 'Y', 'START') : null;
                    const actualEnd = item.ACTUAL_END_YMD ? DateUtils.addDays(DateUtils.adjustHalfDay(item.ACTUAL_END_YMD, item.ACTUAL_END_HALF_YN === 'Y', 'END'), 1) : null;

                    const isDone = (item.STATUS_NM ==='테스트요청' || item.STATUS_NM ==='테스트중' || item.STATUS_NM ==='완료' ) ? true : false;
                    const isGoing = (item.STATUS_NM ==='진행중' && item.STATUS_NM ==='테스트요청' || item.STATUS_NM ==='테스트중' || item.STATUS_NM ==='완료' ) ? true : false;
                    
                    if (!planStart || !planEnd) return '계획미등록';

                    if (item.STATUS_NM ==='시작전' && today > planEnd ) return '지연-계획도과';
                    if (item.STATUS_NM ==='시작전' && today > planStart ) return '지연(미착수)';
                    if (item.STATUS_NM ==='시작전') return '시작전';
                    
                    if (isGoing && !actualStart) return '실적미등록';
                    
                    if (item.STATUS_NM ==='진행중' && actualStart && actualStart < planStart) return '조기착수';
                    if (item.STATUS_NM ==='진행중' && actualStart && DateUtils.isSameDateTime(actualStart, planStart)) return '적기착수';
                    if (item.STATUS_NM ==='진행중' && actualStart && actualStart > today) return '실적일정오류';
                    if (item.STATUS_NM ==='진행중' && actualStart && actualStart > planStart) return '지연착수';
                    
                    if (isDone && actualEnd && today < actualEnd) return '실적일정오류';
                    if (isDone && actualEnd && actualEnd < planEnd) return '조기완료';
                    if (isDone && actualEnd && DateUtils.isSameDateTime(actualEnd, planEnd)) return '적기완료';
                    if (isDone && actualEnd && actualEnd > planEnd) return '지연완료';
                    

                    return item.STATUS_NM;
                };
                
                const disableByEditMode = (authCd, item) => {
                    if( projectInfo.value.AUTH_CD === 'MANAGER' ) {
                        return false;
                    } else {
                        if( projectInfo.value.EDIT_MODE === '전체수정가능') {
                            return false;
                        } else if( projectInfo.value.EDIT_MODE === '계획일정') {
                            if( authCd === 'DEVELOPER-PLAN' || authCd === 'DEVELOPER') {
                                return false;
                            } else {
                                return true;
                            }
                        } else if( projectInfo.value.EDIT_MODE === '본인계획일정') {
                            if( (authCd === 'DEVELOPER-PLAN' || authCd === 'DEVELOPER') && item.DEVELOPER === projectInfo.value.DEVELOPER_UID) {
                                return false;
                            } else {
                                return true;
                            }
                        } else if( projectInfo.value.EDIT_MODE === '실행일정') {
                            if( authCd === 'DEVELOPER') {
                                return false;
                            } else {
                                return true;
                            }
                        } else if( projectInfo.value.EDIT_MODE === '본인실행일정') {
                            if( authCd === 'DEVELOPER' && item.DEVELOPER === projectInfo.value.DEVELOPER_UID) {
                                return false;
                            } else {
                                return true;
                            }
                        } else {
                            return true;
                        }
                    }
                }
                
                const getResizerStyle = function(item, type, index) {
                    let bgColor = "", cursor = "" ;
                    if( type === 'plan' ) {
                        if( projectInfo.value.AUTH_CD === 'DEVELOPER' ) {
                            if( projectInfo.value.EDIT_MODE === '실행일정' || projectInfo.value.EDIT_MODE === '본인실행일정' ) {
                                bgColor = "#6c757d";
                                cursor = "default";
                            } else if( projectInfo.value.EDIT_MODE === '본인계획일정') {
                                if( item.DEVELOPER !== projectInfo.value.DEVELOPER_UID) {
                                    bgColor = "#6c757d";
                                    cursor = "default";
                                } 
                            }
                        }
                    } else if( type === 'actual' ) {
                        if( projectInfo.value.AUTH_CD === 'DEVELOPER' ) {
                            if( projectInfo.value.EDIT_MODE === '본인실행일정' || projectInfo.value.EDIT_MODE === '본인계획일정') {
                                if( item.DEVELOPER !== projectInfo.value.DEVELOPER_UID) {
                                    bgColor = "#000000";
                                    cursor = "default";
                                } 
                            }
                        }
                    }
                    return {
                        background: bgColor,
                        cursor: cursor,
                    }
                    
                }
                // Bar styling with half-day support based on left position
                const getBarStyle = function(item, type, index) {
                    let bgColor = "", cursor = "" ;
                    if( type === 'plan' ) {
                        if( projectInfo.value.AUTH_CD === 'DEVELOPER' ) {
                            if( projectInfo.value.EDIT_MODE === '실행일정' || projectInfo.value.EDIT_MODE === '본인실행일정') {
                                bgColor = "rgb(115 121 130 / 30%)";
                                cursor = "default";
                            } else if( projectInfo.value.EDIT_MODE === '본인계획일정') {
                                if( item.DEVELOPER !== projectInfo.value.DEVELOPER_UID) {
                                    bgColor = "rgb(115 121 130 / 30%)";
                                    cursor = "default";
                                } 
                            }
                        }
                    } else if( type === 'actual' ) {
                        if( projectInfo.value.AUTH_CD === 'DEVELOPER' ) {
                            if( projectInfo.value.EDIT_MODE === '본인실행일정' || projectInfo.value.EDIT_MODE === '본인계획일정') {
                                if( item.DEVELOPER !== projectInfo.value.DEVELOPER_UID) {
                                    bgColor = "rgb(10 10 10 / 40%)";
                                    cursor = "default";
                                } 
                            }
                        }
                    }
                    const startKey = type === 'plan' ? 'PLAN_START_YMD' : 'ACTUAL_START_YMD';
                    const endKey = type === 'plan' ? 'PLAN_END_YMD' : 'ACTUAL_END_YMD';
                    const startHalfDayKey = type === 'plan' ? 'PLAN_START_HALF_YN' : 'ACTUAL_START_HALF_YN';
                    const endHalfDayKey = type === 'plan' ? 'PLAN_END_HALF_YN' : 'ACTUAL_END_HALF_YN';
                    if (!item[startKey] || !item[endKey]) return {};

                    const start = new Date(item[startKey]+"T00:00:00" );
                    
                    const end = DateUtils.addDays(new Date(item[endKey]+"T00:00:00"), 1);
                    let filterStart = new Date(filter.value.startDate+"T00:00:00");
                    const filterEnd = new Date(filter.value.endDate+"T00:00:00");
                    
                    if (filter.value.viewWeek) {
                        let current = new Date(filterStart);
                        const weekStart = new Date(current);
                        weekStart.setDate(current.getDate() - (current.getDay() === 0 ? 6 : current.getDay() - 1));
                        filterStart = new Date(weekStart);
                    }
                    
                    if (end < filterStart || start > filterEnd) return { visibility : 'hidden'};

                    
                    let startIndex = DateUtils.diffDays(filterStart, start);
                    if (item[startHalfDayKey] === 'Y') startIndex += 0.5;
                    let endIndex = DateUtils.diffDays(filterStart, end);
                    if (item[endHalfDayKey] === 'Y') endIndex -= 0.5;
                    
                    
                    // console.log(" item[endHalfDayKey] : " + item[endHalfDayKey] );
                    
                    const left = startIndex * (filter.value.viewWeek ? 8 : 24);
                    const width = (endIndex - startIndex ) * (filter.value.viewWeek ? 8 : 24);
                    const top = type === 'plan' ? 0 : 20;

                    return {
                        left: left+'px',
                        width: width+'px',
                        top: top+'px',
                        background: bgColor,
                        cursor: cursor,
                        visibility : (type != 'plan' && item['STATUS_NM'] == '시작전') ? 'hidden' : 'visible'
                        // display : (type != 'plan' && item['STATUS_NM'] == '시작전') ? 'none' : 'block'
                    };
                };

                // Holiday check
                const isHoliday = function(day) {
                    return DateUtils.isHoliday(day, fixedHolidays.value, []);
                };

                const isHolidayNotWeekend = function(day) {
                    return DateUtils.isHolidayNotWeekend(day, fixedHolidays.value, []);
                };
                
                // Today check
                const isToday = function(day) {
                    return DateUtils.isSameDate(day, new Date());
                };

                const todayLineHeight = Vue.computed(function() {
                    return Math.max(filteredData.value.length*40, window.innerHeight-100);
                });
                // Today line position
                const todayLinePosition = Vue.computed(function() {
                    const today = new Date();
                    let filterStart = new Date(filter.value.startDate+"T00:00:00");
                    
                    if (filter.value.viewWeek) {
                        let current = new Date(filterStart);
                        const weekStart = new Date(current);
                        weekStart.setDate(current.getDate() - (current.getDay() === 0 ? 6 : current.getDay() - 1));
                        filterStart = new Date(weekStart);
                    }
                    
                    if (today < filterStart || today > new Date(filter.value.endDate+"T00:00:00")) return null;
                    const daysDiff = DateUtils.diffDays(filterStart, today);
                    return daysDiff * (filter.value.viewWeek ? 8 : 24);
                });
                
                const eventDayLinePosition = function(day) {
                    const eventDay = new Date(day.EVENT_YMD+"T00:00:00");
                    let filterStart = new Date(filter.value.startDate+"T00:00:00");
                    
                    if (filter.value.viewWeek) {
                        let current = new Date(filterStart);
                        const weekStart = new Date(current);
                        weekStart.setDate(current.getDate() - (current.getDay() === 0 ? 6 : current.getDay() - 1));
                        filterStart = new Date(weekStart);
                    }
                    
                    if (eventDay < filterStart || eventDay > new Date(filter.value.endDate+"T00:00:00")) return null;
                    const daysDiff = DateUtils.diffDays(filterStart, eventDay);
                    return daysDiff * (filter.value.viewWeek ? 8 : 24) + (filter.value.viewWeek ? 4 : 12);
                };

                // Drag and drop with 12px (half-day) precision and left-based half-day flags
                const startDrag = function(event, item, type) {
                    if( type === 'plan' ) {
                        if( projectInfo.value.AUTH_CD === 'DEVELOPER' ) {
                            if( projectInfo.value.EDIT_MODE === '실행일정') {
                                return;
                            } else if( projectInfo.value.EDIT_MODE === '본인계획일정') {
                                if( item.USR_UID !== projectInfo.value.DEVELOPER_UID) {
                                    return;
                                } 
                            }
                        }
                    }
                    
                    event.preventDefault();
                    const startKey = type === 'plan' ? 'PLAN_START_YMD' : 'ACTUAL_START_YMD';
                    const endKey = type === 'plan' ? 'PLAN_END_YMD' : 'ACTUAL_END_YMD';
                    const startHalfDayKey = type === 'plan' ? 'PLAN_START_HALF_YN' : 'ACTUAL_START_HALF_YN';
                    const endHalfDayKey = type === 'plan' ? 'PLAN_END_HALF_YN' : 'ACTUAL_END_HALF_YN';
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
                    
                    const startKey = type === 'plan' ? 'PLAN_START_YMD' : 'ACTUAL_START_YMD';
                    const endKey = type === 'plan' ? 'PLAN_END_YMD' : 'ACTUAL_END_YMD';
                    const startHalfDayKey = type === 'plan' ? 'PLAN_START_HALF_YN' : 'ACTUAL_START_HALF_YN';
                    const endHalfDayKey = type === 'plan' ? 'PLAN_END_HALF_YN' : 'ACTUAL_END_HALF_YN';
                    const deltaX = event.clientX - startX;
                    
                    const halfDaysMoved = Math.round(deltaX / (filter.value.viewWeek ? 4 : 12)); // 12px = 0.5 days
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
                    item[startHalfDayKey] = leftPx % (filter.value.viewWeek ? 8 : 24) === 0 ? 'N' : 'Y';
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
                    const startKey = type === 'plan' ? 'PLAN_START_YMD' : 'ACTUAL_START_YMD';
                    const endKey = type === 'plan' ? 'PLAN_END_YMD' : 'ACTUAL_END_YMD';
                    const startHalfDayKey = type === 'plan' ? 'PLAN_START_HALF_YN' : 'ACTUAL_START_HALF_YN';
                    const endHalfDayKey = type === 'plan' ? 'PLAN_END_HALF_YN' : 'ACTUAL_END_HALF_YN';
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
                    const startKey = type === 'plan' ? 'PLAN_START_YMD' : 'ACTUAL_START_YMD';
                    const endKey = type === 'plan' ? 'PLAN_END_YMD' : 'ACTUAL_END_YMD';
                    const startHalfDayKey = type === 'plan' ? 'PLAN_START_HALF_YN' : 'ACTUAL_START_HALF_YN';
                    const endHalfDayKey = type === 'plan' ? 'PLAN_END_HALF_YN' : 'ACTUAL_END_HALF_YN';
                    const deltaX = event.clientX - startX;
                    const halfDaysChanged = Math.round(deltaX / (filter.value.viewWeek ? 4 : 12)); // 12px = 0.5 days
                    const daysChanged = Math.floor(halfDaysChanged / 2);
                    const isHalfDay = halfDaysChanged % 2 !== 0;
                    if (side === 'left') {
                        const newStart = DateUtils.addDays(originalStart, daysChanged);
                        if (newStart <= new Date(item[endKey]+"T00:00:00")) {
                        
                            const leftPx = (DateUtils.diffDays(new Date(filter.value.startDate+"T00:00:00"), newStart) + (isHalfDay ? 0.5 : 0)) * (filter.value.viewWeek ? 8 : 24);
                            
                            item[startKey] = DateUtils.formatDate(newStart);
                            item[startHalfDayKey] = leftPx % (filter.value.viewWeek ? 8 : 24) === 0 ? 'N' : 'Y';
                        }
                    } else {
                        const newEnd = DateUtils.addDays(originalEnd, (originalEndHalfDay === "Y" ? 0.5 : 1) + halfDaysChanged*0.5); // daysChanged+(isHalfDay ? 0.5 : 1));
                
                        if (newEnd > new Date(originalStart + (originalStartHalfDay==="Y"?"T12:00:00":"T00:00:00"))) {
                        
                            const leftPx = (DateUtils.diffDays(new Date(filter.value.startDate+"T00:00:00"), newEnd)) * (filter.value.viewWeek ? 8 : 24);
                            
                            item[endKey] = DateUtils.formatDate(DateUtils.getHours(newEnd) == '12'? newEnd : DateUtils.addDays(newEnd, -1)); 
                            item[endHalfDayKey] = leftPx % (filter.value.viewWeek ? 8 : 24) === 0 ? 'N' : 'Y';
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
                const saveProjectEditMode = function() {
                    $.ajax({
                        url: '/pms/save/projectEditMode.do',
                        method: 'POST',
                        data: JSON.stringify(projectInfo.value),
                        contentType: 'application/json',
                        success: function(isSuccess) {
                            showToast( isSuccess ? '저장되었습니다.' : '저장에 실패했습니다.' );
                        },
                        error: function(err) {
                            showToast( '저장에 실패했습니다.' );
                        }
                    });
                };
                
                // Filtered data
                const filteredData = Vue.computed(function() {
                    isSorting.value = true; // 정렬 시작
                    
                    let result = menuData.value;
                    if (filter.value.diffLevel) {
                        result = result.filter(item => item.DIFF_LEVEL === filter.value.diffLevel);
                    }
                    if (filter.value.priorLevel) {
                        result = result.filter(item => item.PRIOR_LEVEL === filter.value.priorLevel);
                    }
                    if (filter.value.menu1) {
                        result = result.filter(item => item.MENU1_NM === filter.value.menu1);
                    }
                    if (filter.value.menu2) {
                        result = result.filter(item => item.MENU2_NM === filter.value.menu2);
                    }
                    if (filter.value.status) {
                        result = result.filter(item => item.STATUS_NM === filter.value.status);
                    }
                    if (filter.value.developer) {
                        result = result.filter(item => item.DEVELOPER === filter.value.developer);
                    }
                    if (filter.value.progress !== '') {
                        result = result.filter(item => item.PRCS_RT === Number(filter.value.progress));
                    }
                    // noPlanYn 체크박스 필터링
                    if (filter.value.noPlanYn === true) {
                        result = result.filter(item => !item.PLAN_START_YMD || !item.PLAN_END_YMD);
                    }

                    if (filter.value.startDate && filter.value.endDate) {
                        const filterStart = new Date(filter.value.startDate+"T00:00:00");
                        const filterEnd = new Date(filter.value.endDate+"T00:00:00");
                        
                        result = result.filter(function(item) {
                            const planStart = new Date(item.PLAN_START_YMD);
                            const planEnd = new Date(item.PLAN_END_YMD);
                            const actualStart = new Date(item.ACTUAL_START_YMD);
                            const actualEnd = new Date(item.ACTUAL_END_YMD);
                            
                            return (planStart <= filterEnd && planEnd >= filterStart)
                                   ||(actualStart <= filterEnd && actualEnd >= filterStart)
                                   ||item.PLAN_START_YMD==null||item.PLAN_START_YMD==""
                                   ||item.PLAN_END_YMD==null||item.PLAN_END_YMD=="";
                        });
                    }
                    if (filter.value.dateType !== 'all' && filter.value.dateStart && filter.value.dateEnd) {
                        const filterStart = new Date(filter.value.dateStart);
                        const filterEnd = new Date(filter.value.dateEnd);
                        const startKey = filter.value.dateType === 'plan' ? 'PLAN_START_YMD' : 'ACTUAL_START_YMD';
                        const endKey = filter.value.dateType === 'plan' ? 'PLAN_END_YMD' : 'ACTUAL_END_YMD';
                        result = result.filter(function(item) {
                            const start = item[startKey] ? new Date(item[startKey]) : null;
                            const end = item[endKey] ? new Date(item[endKey]) : null;
                            return start && end && start <= filterEnd && end >= filterStart;
                        });
                    }
                    Vue.nextTick(() => {
                        isSorting.value = false; // 정렬 완료
                    })
                    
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
                        headerScroll.scrollLeft = dataArea.scrollLeft;
                    });
                    headerScroll.addEventListener('scroll', function() {
                        dataArea.scrollLeft = headerScroll.scrollLeft;
                    });
                });
               
                Vue.onUnmounted(() => {
                    const toastElements = app._instance.refs.toastElements;
                    if (toastElements) {
                        toastElements.forEach((element) => {
                            element.removeEventListener('hide.bs.toast', () => {
                                element.classList.add('hide');
                            });
                            element.removeEventListener('hidden.bs.toast', () => {
                                toasts.value.splice(index, 1);
                            });
                        });
                    }
                });
                
                const showToast = function(msg) {
                    toasts.value.push({
                        title: '알림',
                        message: msg
                    });

                    Vue.nextTick(() => {
                        const toastElements = document.querySelectorAll('.toast');
                        toastElements.forEach((element, index) => {
                            const toast = new bootstrap.Toast(element, {
                                autohide: true,
                                delay: 3000
                            });
                            toast.show();
                            
                            element.addEventListener('hidden.bs.toast', () => {
                                toasts.value.splice(index, 1);
                            });
                        });
                    });
                }
                return {
                    projectInfo,
                    stats,
                    filter,
                    menuData,
                    stepNms,
                    developers,
                    departments,
                    showDeveloperStaticDetails,
                    toggleDeveloperStaticDetails,
                    developerStaticsTotal,
                    developerStatics,
                    statuses,
                    diffLevels,
                    editModes,
                    progressOptions,
                    sortColumn,
                    sortDirection,
                    showProjectDialog,
                    projectForm,
                    uniqueMenu1,
                    uniqueMenu2,
                    uniqueMenu3,
                    monthSpans,
                    filteredDayHeaders,
                    filteredDays,
                    filterSchedules,
                    isSorting,
                    sortBy,
                    openPopupMenu,
                    calculateDuration,
                    getProgressStatusClass,
                    getDateClass,
                    getProgressStatus,
                    getResizerStyle,
                    getBarStyle,
                    isHoliday,
                    isHolidayNotWeekend,
                    isToday,
                    todayLineHeight,
                    todayLinePosition,
                    eventDayLinePosition,
                    openProjectDialog,
                    saveProject,
                    filteredData,
                    startDrag,
                    startResize,
                    submitData,
                    lastChangedItem,
                    fetchProjectInfo,
                    
                    getHolidayName,
                    
                    showAjaxDialog,
                    openPopupProject,
                    closeAjaxDialog,
                    
                    openPopupDeveloper,
                    openPopupMenuExcel,
                    openPopupTodo,
                    openPopupHoliday,
                    openPopupSr,
                    popupSize,
                    fetchMenus,
                    saveProjectEditMode,
                    disableByEditMode,
                    
                    toasts,
                    showToast,
                    formatWeekRange,
                    filteredEventDays,
                    onNodeClick
                };
            }
        });
        
        
const TreeNode = {
    props: {
        node: {
            type: Object,
            required: true
        },
        level: {
            type: Number,
            default: 0
        }
    },
    template: `
        <li class="tree-item" :style="{ 'padding-left': (level * 20) + 'px' }">
            <div 
                class="tree-node"
                :class="{ 'has-children': hasChildren, 'expanded': node.expanded }"
                :data-level="level"
                @click="toggleNode"
            >
                <span 
                    class="expand-icon"
                    :class="{ 'expanded': node.expanded, 'no-children': !hasChildren }"
                >
                    <span v-if="hasChildren" class="material-icons">
                        {{ node.expanded ? 'expand_more' : 'chevron_right' }}
                    </span>
                </span>
                <div class="menu-info">
                    <div class="menu-name" :title="node.MENU_NM">
                        {{ node.MENU_NM }}
                    </div>
                    <div class="menu-details">
                        <span class="menu-id badge bg-secondary">{{ node.MENU_ID }}</span>
                        <span class="step-badge badge bg-primary">{{ node.STEP_NM }}</span>
                        <span class="level-badge badge bg-info">Level {{ level }}</span>
                        <span v-if="node.MENU_URL" class="menu-url badge bg-light text-dark">
                            URL: {{ node.MENU_URL }}
                        </span>
                        <span v-if="node.STATUS_NM" class="status-badge badge" :class="getStatusClass(node.STATUS_NM)">
                            {{ getProgressStatus(node) }}
                        </span>
                        <span v-if="node.DEVELOPER" class="developer-badge badge bg-warning text-dark">
                            {{ getDeveloperName(node.DEVELOPER) }}
                        </span>
                        <span v-if="node.PLAN_START_YMD && node.PLAN_END_YMD" class="date-range">
                            {{ node.PLAN_START_YMD }} ~ {{ node.PLAN_END_YMD }}
                        </span>
                    </div>
                    <button 
                        v-if="!hasChildren"
                        class="btn btn-sm btn-outline-primary menu-action"
                        @click.stop="openMenuPopup(node)"
                    >
                        Edit
                    </button>
                </div>
            </div>
            <ul 
                v-if="hasChildren"
                class="children-list"
                :class="{ 'expanded': node.expanded, 'collapsed': !node.expanded }"
            >
                <tree-node
                    v-for="child in node.children"
                    :key="child.MENU_ID"
                    :node="child"
                    :level="level + 1"
                    @node-click="$emit('node-click', $event)"
                ></tree-node>
            </ul>
        </li>
    `,
    computed: {
        hasChildren() {
            return this.node.children && this.node.children.length > 0;
        },
        getProgressStatus() {
            return (node) => this.$root.getProgressStatus(node);
        },
        getStatusClass() {
            return (status) => {
                switch (status) {
                    case '시작전': return 'bg-secondary';
                    case '진행중': return 'bg-info';
                    case '테스트요청': return 'bg-warning';
                    case '테스트중': return 'bg-primary';
                    case '완료': return 'bg-success';
                    default: return 'bg-light text-dark';
                }
            };
        },
        getDeveloperName() {
            return (developerId) => {
                const developer = this.$root.developers.find(d => d.USR_UID === developerId);
                return developer ? developer.USR_NM : '미지정';
            };
        }
    },
    methods: {
        toggleNode() {
            if (this.hasChildren) {
                this.node.expanded = !this.node.expanded;
                console.log(`${this.node.MENU_NM} (${this.node.MENU_ID}) Level ${this.level} ${this.node.expanded ? '펼침' : '접힘'}`);
            }
            this.$emit('node-click', {
                node: this.node,
                level: this.level,
                hasChildren: this.hasChildren
            });
        },
        openMenuPopup(node) {
            this.$root.openPopupMenu(node);
        }
    }
};

// 앱 인스턴스에 컴포넌트 등록
app.component('tree-node', TreeNode);

// 애플리케이션 마운트
app.mount('#app');
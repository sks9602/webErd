import { createApp, ref } from 'https://cdn.jsdelivr.net/npm/vue@3.2.47/dist/vue.esm-browser.prod.js';

export default function createDeveloperPopup({ developers, departments, fetchDevelopers, closeAjaxDialog, makeid }) {
  return createApp({
    setup() {
        // 모든 ref()는 일관되게 사용 (Vue.ref가 아닌 ref 사용)
        const errors = ref({});
        const fileInput = ref(null);
        const toastElements = ref(null);
        const deletedRows = ref([]);
        const selectedFile = ref({}); // 선택된 파일 저장
        
        // developers를 로컬 반응형 변수로 복사하여 완전한 반응성 보장
        const localDevelopers = ref([...developers.value || []]);
        
        console.log('초기 localDevelopers:', localDevelopers.value);
        
        // errors 객체 초기화
        const initializeErrors = () => {
            const newErrors = {};
            localDevelopers.value.forEach(developer => {
                newErrors[developer.USR_UID] = { 
                    USR_NM: '', 
                    EMAIL: '' , 
                    AUTH_CD: '' 
                };
            });
            newErrors['FILE'] = { 
                FILE : ''
            };
            errors.value = newErrors;
        };
        
        // 초기 에러 설정
        initializeErrors();
        
        const addRow = () => {
            console.log('addRow 함수 호출됨'); // 디버깅용
            
            const newId = makeid(16);
            const newDeveloper = {
                USR_UID: newId,
                USR_NM: '',
                EMAIL: '',
                AUTH_CD: 'DEVELOPER',
                ROW_STATUS: 'inserted',
                USE_YN: 'Y',
                START_YMD: '',
                END_YMD: '',
                WORK_DAY_CNT: 0,
                SELECTED: false
            };
            
            // localDevelopers에 새로운 행 추가
            localDevelopers.value.push(newDeveloper);
            
            // 원본 developers도 업데이트 (외부 상태와 동기화)
            developers.value.push(newDeveloper);
            
            // 에러 객체에도 새로운 항목 추가
            errors.value[newId] = { 
                USR_NM: '', 
                EMAIL: '', 
                AUTH_CD: '' 
            };
            
            console.log('새로운 개발자 추가됨:', newDeveloper); // 디버깅용
            console.log('현재 localDevelopers 배열:', localDevelopers.value); // 디버깅용
            console.log('localDevelopers 길이:', localDevelopers.value.length); // 디버깅용
        };
        
        // 담당자 선택행 삭제
        const deleteSelected = () => {
            localDevelopers.value.forEach(developer => {
                if (developer.SELECTED && developer.ROW_STATUS !== 'inserted') {
                    developer.ROW_STATUS = 'deleted';
                }
            });
            
            localDevelopers.value = localDevelopers.value.filter(developer => {
                if (developer.SELECTED && developer.ROW_STATUS == 'inserted' ) {
                    return false;
                } else {
                    return true;
                }
            });
            
            // 원본 developers도 업데이트
            developers.value = [...localDevelopers.value];
        };
        
        // 담당자 선택행 삭제 취소
        const undeleteSelected = () => {
            const updatedDevelopers = localDevelopers.value.map(developer => {
                if (developer.SELECTED && developer.ROW_STATUS === 'deleted') {
                    console.log(`ROW_STATUS 변경: ${developer.USR_UID} -> updated`); // 디버깅용
                    return { ...developer, ROW_STATUS: 'updated' };
                }
                return developer;
            });
        
            // 반응형 업데이트를 위해 새로운 배열로 할당
            localDevelopers.value = updatedDevelopers;
        
            // 원본 developers 동기화
            developers.value = [...localDevelopers.value];
        };
        
        const calculateDayCnt = (item) => {
            console.log('calculateDayCnt 호출됨:', item.USR_UID);
            
            // localDevelopers 배열에서 해당 항목을 찾아서 직접 수정
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                // calculateDuration 함수가 정의되어 있어야 함
                if (typeof calculateDuration === 'function') {
                    localDevelopers.value[developerIndex].WORK_DAY_CNT = Math.floor(calculateDuration(item.START_YMD, item.END_YMD, false, false));
                } else {
                    // calculateDuration 함수가 없는 경우 간단한 날짜 계산
                    if (item.START_YMD && item.END_YMD) {
                        const startDate = new Date(item.START_YMD);
                        const endDate = new Date(item.END_YMD);
                        const timeDiff = endDate.getTime() - startDate.getTime();
                        localDevelopers.value[developerIndex].WORK_DAY_CNT = Math.ceil(timeDiff / (1000 * 3600 * 24)) + 1;
                    } else {
                        localDevelopers.value[developerIndex].WORK_DAY_CNT = 0;
                    }
                }
                
                // ROW_STATUS 업데이트
                updateRowStatus(localDevelopers.value[developerIndex]);
                
                // 원본 developers도 동기화
                const originalIndex = developers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
                if (originalIndex !== -1) {
                    developers.value[originalIndex].WORK_DAY_CNT = localDevelopers.value[developerIndex].WORK_DAY_CNT;
                    developers.value[originalIndex].ROW_STATUS = localDevelopers.value[developerIndex].ROW_STATUS;
                }
            }
        }
        
        const restoreRow = (item) => {
            localDevelopers.value.push({ ...item, ROW_STATUS: 'updated', SELECTED: false });
            developers.value.push({ ...item, ROW_STATUS: 'updated', SELECTED: false });
            deletedRows.value = deletedRows.value.filter(row => row.USR_UID !== item.USR_UID);
        };

        const getDepartmentName = (departmentId) => {
            const dept = departments.value.find(d => d.id === departmentId);
            return dept ? dept.name : '';
        };

        const updateRowStatus = (item) => {
            console.log('updateRowStatus 호출됨:', item.USR_UID, '현재 상태:', item.ROW_STATUS);
            
            // localDevelopers 배열에서 해당 항목을 찾아서 직접 수정
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                if (localDevelopers.value[developerIndex].ROW_STATUS !== 'inserted') {
                    localDevelopers.value[developerIndex].ROW_STATUS = 'updated';
                    console.log('ROW_STATUS 변경됨:', localDevelopers.value[developerIndex].USR_UID, '-> updated');
                    
                    // Vue의 반응성을 강제로 트리거
                    localDevelopers.value = [...localDevelopers.value];
                }
                // 원본 developers도 동기화
                const originalIndex = developers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
                if (originalIndex !== -1) {
                    developers.value[originalIndex].ROW_STATUS = localDevelopers.value[developerIndex].ROW_STATUS;
                }
            }
        };

        // 입력 필드 업데이트 함수들 추가
        const updateUserName = (item, value) => {
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                localDevelopers.value[developerIndex].USR_NM = value;
                updateRowStatus(localDevelopers.value[developerIndex]);
            }
        };

        const updateEmail = (item, value) => {
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                localDevelopers.value[developerIndex].EMAIL = value;
                updateRowStatus(localDevelopers.value[developerIndex]);
            }
        };

        const updateAuthCode = (item, value) => {
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                localDevelopers.value[developerIndex].AUTH_CD = value;
                updateRowStatus(localDevelopers.value[developerIndex]);
            }
        };

        const updateUseYn = (item, value) => {
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                localDevelopers.value[developerIndex].USE_YN = value;
                updateRowStatus(localDevelopers.value[developerIndex]);
            }
        };

        const updateStartDate = (item, value) => {
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                localDevelopers.value[developerIndex].START_YMD = value;
                calculateDayCnt(localDevelopers.value[developerIndex]);
            }
        };

        const updateEndDate = (item, value) => {
            const developerIndex = localDevelopers.value.findIndex(dev => dev.USR_UID === item.USR_UID);
            if (developerIndex !== -1) {
                localDevelopers.value[developerIndex].END_YMD = value;
                calculateDayCnt(localDevelopers.value[developerIndex]);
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
            // 에러 객체 재초기화
            initializeErrors();
            
            // 유효성 검사
            let isValid = true;
            localDevelopers.value.forEach(developer => {
                errors.value[developer.USR_UID] = {
                    USR_NM: developer.USR_NM ? '' : '이름을 입력해주세요.',
                    EMAIL: developer.EMAIL && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(developer.EMAIL) ? '' : '유효한 이메일을 입력해주세요.',
                    AUTH_CD: developer.AUTH_CD ? '' : '권한을 선택해주세요.',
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
            
            // localDevelopers를 원본에 반영
            developers.value = [...localDevelopers.value];
            
            formData.append('developers', JSON.stringify(localDevelopers.value));
            if (selectedFile.value && fileInput.value && fileInput.value.files[0]) {
                formData.append('DEVELOPER_FILE', fileInput.value.files[0]);
                formData.append('DEVELOPER_FILE_CATEGORY', 'PMS');
                formData.append('DEVELOPER_SECTION_NM', 'PMS');
            }

            console.log('저장할 데이터:', localDevelopers.value);

            $.ajax({
                url: '/pms/save/developer.do',
                method: 'POST',
                data : formData,
                processData : false,
                contentType : false,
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
            developers: localDevelopers, // 템플릿에서는 localDevelopers를 사용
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
            calculateDayCnt,
            updateUserName,
            updateEmail,
            updateAuthCode,
            updateUseYn,
            updateStartDate,
            updateEndDate
        };
    },
    mounted() {
        console.log('Developer popup mounted'); // 디버깅용
        console.log('초기 localDevelopers:', this.developers); // 디버깅용
        
        // Vue DevTools에서 확인하기 위한 전역 참조
        window.vueDevInstance = this;
    }
  });
}
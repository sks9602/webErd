import { createApp, ref, reactive, nextTick, triggerRef } from 'https://cdn.jsdelivr.net/npm/vue@3.2.47/dist/vue.esm-browser.prod.js';

export default function createHolidayPopup({ fixedHolidays, fetchHolidays, closeAjaxDialog, makeid, DateUtils }) {
  return createApp({
    setup() {
        const errors = ref({});
        const deletedRows = ref([]);
        const selectedFile = ref({});
        const forceUpdateKey = ref(0); // 강제 리렌더링을 위한 키
        
        fixedHolidays.value.forEach(holiday => {
            errors.value[holiday.HOLIDAY_UID] = { 
                HOLIDAY_YMD: '', 
                HOLIDAY_NM: '' , 
                USE_YN: '' 
            };
        });

        // 강제 리렌더링 함수
        const forceUpdate = () => {
            forceUpdateKey.value++;
        };

        const addRow = async () => {
            const newId = makeid(16);
            const newHoliday = {
                HOLIDAY_UID: 'PJT-'+newId,
                HOLIDAY_YMD: '',
                HOLIDAY_NM: '',
                USE_YN: 'Y',
                ROW_STATUS:'inserted',
                SELECTED: false
            };
            
            fixedHolidays.value.push(newHoliday);
            errors.value['PJT-'+newId] = { 
                HOLIDAY_UID: '', 
                HOLIDAY_YMD: '', 
                HOLIDAY_NM: '', 
                USE_YN: '' 
            };
            
            // 반응성 강제 트리거
            triggerRef(fixedHolidays);
            forceUpdate();
            await nextTick();
        };

        // 선택행 삭제
        const deleteSelected = async () => {
            // 먼저 deleted 상태로 변경
            fixedHolidays.value.forEach(holiday => {
                if (holiday.SELECTED && holiday.ROW_STATUS !== 'inserted') {
                    holiday.ROW_STATUS = 'deleted';
                }
            });
            
            // inserted 상태인 행들은 배열에서 완전히 제거
            fixedHolidays.value = fixedHolidays.value.filter(holiday => {
                return !(holiday.SELECTED && holiday.ROW_STATUS === 'inserted');
            });
            
            // 선택 상태 초기화
            fixedHolidays.value.forEach(holiday => {
                if (holiday.SELECTED && holiday.ROW_STATUS === 'deleted') {
                    holiday.SELECTED = false;
                }
            });
            
            // 반응성 강제 트리거
            triggerRef(fixedHolidays);
            forceUpdate();
            await nextTick();
        };

        // 선택행 삭제 취소
        const undeleteSelected = async () => {
            fixedHolidays.value.forEach(holiday => {
                if (holiday.SELECTED && holiday.ROW_STATUS === 'deleted') {
                    holiday.ROW_STATUS = 'updated';
                    holiday.SELECTED = false; // 선택 상태 해제
                }
            });
            
            // 반응성 강제 트리거
            triggerRef(fixedHolidays);
            forceUpdate();
            await nextTick();
        };
        
        const restoreRow = (item) => {
            fixedHolidays.value.push({ ...item, ROW_STATUS: 'updated', SELECTED: false });
            deletedRows.value = deletedRows.value.filter(row => row.USR_UID !== item.USR_UID);
        };

        const updateRowStatus = async (item) => {
            if (item.ROW_STATUS !== 'inserted') {
                item.ROW_STATUS = 'updated';
            }
            
            // 반응성 강제 트리거
            triggerRef(fixedHolidays);
            forceUpdate();
            await nextTick();
        };

        const isReadOnly = (item) => {
            return item.HOLIDAY_UID.indexOf('CMN') === 0;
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
                // deleted 상태인 항목은 검사에서 제외
                if (holiday.ROW_STATUS === 'deleted') {
                    return;
                }
                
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
                data: JSON.stringify({ holidays: fixedHolidays.value}), 
                processData: false,
                contentType: 'application/json', // contentType 수정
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
            fetchHolidays(); // fetchDevelopers -> fetchHolidays로 수정
            closeAjaxDialog();
        };

        const cancelPopup = () => {
            closeAjaxDialog();
        };

        return {
            fixedHolidays,
            errors,
            deletedRows,
            forceUpdateKey,
            addRow,
            deleteSelected,
            undeleteSelected,
            restoreRow,
            updateRowStatus,
            showSaveConfirmation,
            saveNewHolidays,
            cancelNewHolidays,
            cancelPopup,
            isReadOnly,
            forceUpdate
        };
    },
    mounted() {
        // 추가적인 초기화 작업이 필요하면 여기에 작성
    }
  });
}
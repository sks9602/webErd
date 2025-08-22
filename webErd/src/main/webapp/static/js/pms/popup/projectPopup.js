import { createApp, ref, reactive, nextTick, triggerRef } from 'https://cdn.jsdelivr.net/npm/vue@3.2.47/dist/vue.esm-browser.prod.js';

export default function createProjectPopup({ projectInfo, eventDays, closeAjaxDialog, fetchProjectInfo, DateUtils, makeid }) {
  return createApp({
    setup() {
      const error = ref({});
      const errors = ref({});

      const form = projectInfo; // Share the reactive form data
      const forceUpdateKey = ref(0); // 강제 리렌더링을 위한 키
console.log(form)
      // 강제 리렌더링 함수
      const forceUpdate = () => {
          forceUpdateKey.value++;
      };
        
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
          // deleted 상태인 항목은 검사에서 제외
          if (eventDay.ROW_STATUS === 'deleted') {
            return;
          }
          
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
      };

      const updateRowStatus = async(eventDay) => {
        if (eventDay.ROW_STATUS !== 'inserted') {
          eventDay.ROW_STATUS = 'updated';
        }
        
        // 반응성 강제 트리거
        triggerRef(eventDays);
        forceUpdate();
        await nextTick();
      };

      const addRow = async () => {
        const newId = makeid(16);
        const newEventDay = {
          EVENT_UID: newId,
          SELECTED: false,
          EVENT_YMD: '',
          EVENT_TIME: '',
          EVENT_NM: '',
          COLOR: '#0000ff',
          MEMO: '',
          ROW_STATUS: 'inserted'
        };
        
        eventDays.value.push(newEventDay);
        errors.value[newId] = { EVENT_YMD: '', EVENT_NM: '' };
        
        // 반응성 강제 트리거
        triggerRef(eventDays);
        forceUpdate();
        await nextTick();
      };

      const deleteSelected = async () => {
        // 먼저 deleted 상태로 변경
        eventDays.value.forEach(eventDay => {
          if (eventDay.SELECTED && eventDay.ROW_STATUS !== 'inserted') {
            eventDay.ROW_STATUS = 'deleted';
          }
        });

        // inserted 상태인 행들은 배열에서 완전히 제거
        eventDays.value = eventDays.value.filter(eventDay => {
          return !(eventDay.SELECTED && eventDay.ROW_STATUS === 'inserted');
        });
        
        // 선택 상태 초기화
        eventDays.value.forEach(eventDay => {
          if (eventDay.SELECTED && eventDay.ROW_STATUS === 'deleted') {
            eventDay.SELECTED = false;
          }
        });
        
        // 반응성 강제 트리거
        triggerRef(eventDays);
        forceUpdate();
        await nextTick();
      };

      // 선택행 삭제 취소 함수 추가
      const undeleteSelected = async () => {
        eventDays.value.forEach(eventDay => {
          if (eventDay.SELECTED && eventDay.ROW_STATUS === 'deleted') {
            eventDay.ROW_STATUS = 'updated';
            eventDay.SELECTED = false; // 선택 상태 해제
          }
        });
        
        // 반응성 강제 트리거
        triggerRef(eventDays);
        forceUpdate();
        await nextTick();
      };

      const saveNewProject = () => {
        $.ajax({
          url: '/pms/save/project.do',
          method: 'POST',
          data: JSON.stringify({ ...form.value, eventDays: eventDays.value }),
          contentType: 'application/json',
          success: () => {
            fetchProjectInfo();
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

      // 취소 기능 추가 - 수정사항 초기화
      const cancelNewProject = () => {
        fetchProjectInfo(); // 원본 데이터로 다시 로드
        closeAjaxDialog();
      };

      const cancelPopup = () => {
        closeAjaxDialog();
      };

      return {
        form,
        error,
        errors,
        eventDays,
        forceUpdateKey,
        addRow,
        updateRowStatus,
        deleteSelected,
        undeleteSelected, // 추가
        showSaveConfirmation,
        saveNewProject,
        cancelNewProject, // 추가
        cancelPopup,
        forceUpdate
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
}
import { createApp } from 'https://cdn.jsdelivr.net/npm/vue@3.2.47/dist/vue.esm-browser.prod.js';

export default function createMenuPopup({ developers, departments, fetchStepNms, fetchDevelopers, closeAjaxDialog, makeid, isMenuPopup, stepNms, statuses, _menuData, menuItem , col, idx }) {
  return createApp({
        setup() {
            const error = Vue.ref({STEP_NM: '',
                                    MENU_ID: '',
                                    MENU_NM: '',});
            // const form  = Vue.reactive({...menuItem.value, UP_MENU_NM: menuItem.UP_MENU_NM || "" }); // Vue.ref(JSON.parse(JSON.stringify(item)));
            const form  = menuItem; //{...item, UP_MENU_NM: item.UP_MENU_NM || "" }; // Vue.ref(JSON.parse(JSON.stringify(item)));
            const formOri = Vue.ref(JSON.parse(JSON.stringify(menuItem.value))); // _.cloneDeep(item); // 
            isMenuPopup.value = true;
            
            const showSaveConfirmation = async () => {
                console.log( (form.value.STEP_NM=="" && form.value.STEP_NM_NEW), form.value.STEP_NM, ((form.value.STEP_NM=="" && form.value.STEP_NM_NEW) || form.value.STEP_NM))
                error.value = {
                        STEP_NM: ((form.value.STEP_NM=="" && form.value.STEP_NM_NEW) || form.value.STEP_NM)  ? '' : '단계명을 선택(입력)해주세요.',
                        MENU_ID: form.value.MENU_ID ? '' : '업무 코드를 입력해주세요.',
                        MENU_NM: form.value.MENU_NM ? '' : '업무 명을 입력해주세요.',
                        // PLAN_YMD: !form.PLAN_START_YMD||!form.PLAN_END_YMD||form.PLAN_START_YMD+(form.PLAN_START_HALF_YN === 'Y' ? '12' : '00') <= form.PLAN_END_YMD+(form.PLAN_END_HALF_YN === 'Y' ? '12' : '00') ? '' : '계획 종료일은 계획시작일 이후로 입력해주세요.',
                        // ACTUAL_YMD: !form.ACTUAL_START_YMD||!form.ACTUAL_END_YMD||form.ACTUAL_START_YMD+(form.ACTUAL_START_HALF_YN === 'Y' ? '12' : '00') <= form.ACTUAL_END_YMD+(form.ACTUAL_END_HALF_YN === 'Y' ? '12' : '00') ? '' : '실행 종료일은 계획시작일 이후로 입력해주세요.',
                    };
                console.log( error.value )
                
                if (!form.value.STEP_NM || !form.value.MENU_ID || !form.value.MENU_NM ) {
                    await Vue.nextTick(); // UI 업데이트 보장
                    
                    alert('입력값을 확인해주세요.');
                    return;
                }
                
                const modal = new bootstrap.Modal(document.getElementById('confirmSaveModal'));
                modal.show();
                
                // saveNewProject();
            }
            
            const findUpMenuNm = async () => {
                console.log( form.value.UP_MENU_NM );
                
                let upItem = _menuData.value.find(menu => { return menu.STEP_NM === form.value.STEP_NM && menu.MENU_ID === form.value.UP_MENU_ID} );
                
                form.value.UP_MENU_NM = upItem ? upItem.MENU_NM : "";
                console.log( " form.UP_MENU_NM  ", form.value.UP_MENU_NM  )
                await Vue.nextTick();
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
                Object.assign(menuItem.value, formOri.value)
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
                cancelPopup,
                findUpMenuNm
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
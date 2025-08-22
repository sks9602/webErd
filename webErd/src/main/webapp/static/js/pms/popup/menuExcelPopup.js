import { createApp, ref } from 'https://cdn.jsdelivr.net/npm/vue@3.2.47/dist/vue.esm-browser.prod.js';

export default function createMenuExcelPopup({ menuData, fetchMenus, fetchStepNms, fetchDevelopers, closeAjaxDialog }) {
  return createApp({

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
}
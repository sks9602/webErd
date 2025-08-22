<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content" data-width="500px" data-height="400px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">프로젝트관리</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body" :key="forceUpdateKey">
        <div class="mb-2 d-flex align-items-center" style="gap:10px;">
            <div class="mb-3" style="width: 80%;">
                <label for="newProjectName" class="form-label pms-form-label">프로젝트명</label>
                <input type="text" id="newProjectName" v-model="form.NAME"  class="form-control form-control-sm pms-title"  :class="{ 'is-invalid': error.NAME }" placeholder="프로젝트명을 입력하세요." aria-label="프로젝트명">
                <div class="invalid-feedback">{{ error.NAME }}</div>
                
            </div>
            <div class="mb-3">
                <label class="form-label pms-form-label">프로젝트기간</label>
                <div class="d-flex align-items-center gap-2">
                    <input type="date" id="newProjectStartDate" v-model="form.START_DT" class="form-control form-control-sm"  :class="{ 'is-invalid': error.START_DT }"  style="max-width: 150px;" aria-label="프로젝트 시작일">
                    <div class="invalid-feedback">{{ error.START_DT }}</div>
                    <span>~</span>
                    <input type="date" id="newProjectEndDate" v-model="form.END_DT" class="form-control form-control-sm"  :class="{ 'is-invalid': error.END_DT }" style="max-width: 150px;" aria-label="프로젝트 종료일">
                    <div class="invalid-feedback">{{ error.END_DT }}</div>
                </div>
            </div>
        </div>
        <div class="mb-3">
            <label class="form-label pms-form-label">프로젝트 이벤트 관리</label>
            <div class="mb-3">
                <button type="button" class="btn btn-sm btn-primary me-2" @click="addRow" aria-label="행 추가">행 추가</button>
                <button type="button" class="btn btn-sm btn-danger me-2" @click="deleteSelected" aria-label="선택행 삭제">선택 행 삭제</button>
                <button type="button" class="btn btn-sm btn-warning me-2" @click="undeleteSelected" aria-label="선택행 삭제 취소">선택 행 삭제취소</button>
            </div>
            <table class="table table-bordered table-sm">
                <thead>
                    <tr>
                        <th style="text-align:center;width:40px;">선택</th>
                        <th style="text-align:center;width:230px;">일시</th>
                        <th style="text-align:center;width:200px;">이벤트 명</th>
                        <th style="text-align:center;width:60px;">표시색</th>
                        <th style="text-align:center;">비고</th>
                        <th style="text-align:center;">행 상태</th>
                    </tr>
                </thead>
                <tbody>
                    <tr v-for="(eventDay, index) in eventDays" 
                        :key="`${eventDay.EVENT_UID}-${forceUpdateKey}`">
                        <td style="text-align:center;">
                            <input type="checkbox" v-model="eventDay.SELECTED" >
                        </td>
                        <td style="text-align:center;">
                           <div class="date-input-group" :class="{ 'is-invalid': errors[eventDay.EVENT_UID]?.EVENT_YMD }">
                               <input type="date" v-model="eventDay.EVENT_YMD" 
                                      class="form-control form-control-sm" 
                                      :class="{ 'is-invalid': errors[eventDay.EVENT_UID]?.EVENT_YMD }"  
                                      :disabled="eventDay.ROW_STATUS === 'deleted'"
                                      @input="updateRowStatus(eventDay)" />
                               <input type="time" v-model="eventDay.EVENT_TIME" 
                                      class="form-control form-control-sm" 
                                      id="appt" name="appt" style="width:120px;"
                                      :disabled="eventDay.ROW_STATUS === 'deleted'"
                                      @input="updateRowStatus(eventDay)">
                           </div>
                           <div class="invalid-feedback">{{ errors[eventDay.EVENT_UID]?.EVENT_YMD }}</div>
                        </td>
                        <td style="text-align:center;">
                           <input type="text" class="form-control form-control-sm" 
                                  v-model="eventDay.EVENT_NM"  
                                  :class="{ 'is-invalid': errors[eventDay.EVENT_UID]?.EVENT_NM }"
                                  @input="updateRowStatus(eventDay)" style="width:100%;">
                           <div class="invalid-feedback">{{ errors[eventDay.EVENT_UID]?.EVENT_NM }}</div>
                        </td>
                        <td>
                           <input type="color" class="form-control form-control-color" 
                                  v-model="eventDay.COLOR" value="#0000ff" title="Choose a color"
                                  @input="updateRowStatus(eventDay)">
                        </td>
                        <td style="text-align:center;">
                           <input type="text" class="form-control form-control-sm" 
                                  v-model="eventDay.MEMO" style="width:100%;"
                                  @input="updateRowStatus(eventDay)">
                        </td>
                        <td style="text-align:center;">
                                {{ eventDay.ROW_STATUS }}
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>
    <div class="modal-footer bd-example m-0 border-0" style="margin: .25rem .125rem;">
        <button type="button" class="btn btn-primary" @click="showSaveConfirmation" aria-label="프로젝트 저장">저장</button>
        <button type="button" class="btn btn-secondary" @click="cancelNewProject" aria-label="취소">취소</button>
    </div>
    
    <!-- Save Confirmation Modal -->
    <div class="modal fade" id="confirmSaveModal" tabindex="-1" aria-labelledby="confirmSaveModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content modal-alert">
                <div class="modal-header">
                    <h5 class="modal-title" id="confirmSaveModalLabel">확인</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="닫기"></button>
                </div>
                <div class="modal-body">
                    변경 사항을 저장하시겠습니까?
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">취소</button>
                    <button type="button" class="btn btn-primary" @click="saveNewProject">저장</button>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Save Success Modal -->
    <div class="modal fade" id="saveSuccessModal" tabindex="-1" aria-labelledby="saveSuccessModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content modal-alert">
                <div class="modal-header">
                    <h5 class="modal-title" id="saveSuccessModalLabel">성공</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="닫기"></button>
                </div>
                <div class="modal-body">
                    변경 사항이 성공적으로 저장되었습니다!
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-primary" data-bs-dismiss="modal">확인</button>
                </div>
            </div>
        </div>
    </div>
</div>
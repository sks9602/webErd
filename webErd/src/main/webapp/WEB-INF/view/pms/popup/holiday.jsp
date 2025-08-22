<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content" data-width="1200px" data-height="800px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">휴일 관리</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body">
        <div class="mb-3">
            <button type="button" class="btn btn-sm btn-primary me-2" @click="addRow" aria-label="행 추가">행 추가</button>
            <button type="button" class="btn btn-sm btn-danger me-2" @click="deleteSelected" aria-label="선택행 삭제">선택 행 삭제</button>
            <button type="button" class="btn btn-sm btn-warning me-2" @click="undeleteSelected" aria-label="선택행 삭제 취소">선택 행 삭제취소</button>
        </div>
        <table class="table table-bordered table-sm">
            <thead>
                <tr>
                    <th style="text-align:center;width:40px;">선택</th>
                    <th style="text-align:center;width:30px;">No</th>
                    <th style="text-align:center;width:150px;">휴일</th>
                    <th style="text-align:center;">휴일명</th>
                    <th style="text-align:center;">사용여부</th>
                    <th style="text-align:center;">행 상태</th>
                </tr>
            </thead>
            <tbody :key="forceUpdateKey">
                <tr v-for="(item, index) in fixedHolidays" :key="`${item.HOLIDAY_UID}-${forceUpdateKey}`">
                    <td style="text-align:center;">
                        <input type="checkbox" v-model="item.SELECTED">
                    </td>
                    <td style="text-align:center;">{{index+1}}</td>
                    <td>
                        <input type="date" v-model="item.HOLIDAY_YMD" 
                               class="form-control form-control-sm" 
                               :class="{ 'is-invalid': errors[item.HOLIDAY_UID] && errors[item.HOLIDAY_UID].HOLIDAY_YMD }" 
                               @input="updateRowStatus(item)" 
                               :readonly="isReadOnly(item)">
                        <div class="invalid-feedback" v-if="errors[item.HOLIDAY_UID]">
                            {{ errors[item.HOLIDAY_UID].HOLIDAY_YMD }}
                        </div>
                    </td>
                    <td>
                        <input type="text" v-model="item.HOLIDAY_NM" 
                               class="form-control form-control-sm" 
                               :class="{ 'is-invalid': errors[item.HOLIDAY_UID] && errors[item.HOLIDAY_UID].HOLIDAY_NM }" 
                               @input="updateRowStatus(item)" 
                               style="width:100%;" 
                               :readonly="isReadOnly(item)">
                        <div class="invalid-feedback" v-if="errors[item.HOLIDAY_UID]">
                            {{ errors[item.HOLIDAY_UID].HOLIDAY_NM }}
                        </div>
                    </td>
                    <td>
                        <select v-model="item.USE_YN" 
                                class="form-select form-select-sm" 
                                @change="updateRowStatus(item)">
                            <option value="Y">사용</option>
                            <option value="N">미사용</option>
                        </select>
                    </td>
                    <td style="text-align:center;">
                        {{ item.ROW_STATUS || '' }}
                    </td>
                </tr>
            </tbody>
        </table>
    </div>
    
    <div class="modal-footer bd-example m-0 border-0" style="margin: .25rem .125rem;">
        <button type="button" class="btn btn-primary" @click="showSaveConfirmation" aria-label="휴일 저장">저장</button>
        <button type="button" class="btn btn-secondary" @click="cancelNewHolidays" aria-label="취소">취소</button>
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
                    <button type="button" class="btn btn-primary" @click="saveNewHolidays">저장</button>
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
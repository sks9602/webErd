<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content"  data-width="1200px" data-height="800px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">TODO 목록</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body">
        <div class="mb-3">
            <button type="button" class="btn btn-sm btn-primary me-2" @click="addRow" aria-label="행 추가">행 추가</button>
            <button type="button" class="btn btn-sm btn-danger me-2" @click="deleteSelected" aria-label="선택행 삭제">선택 행 삭제</button>
            <button type="button" class="btn btn-sm btn-danger me-2" @click="undeleteSelected" aria-label="선택행 삭제 츼소">선택 행 삭제취소</button>
            <!-- button type="button" class="btn btn-sm btn-success" @click="showSaveConfirmation" aria-label="저장">저장</button -->
        </div>
        <table class="table table-bordered table-sm">
            <thead>
                <tr>
                    <th style="text-align:center;width:40px;">선택</th>
                    <th style="text-align:center;width:30px;">No</th>
                    <!-- th style="text-align:center;">부서</th -->
                    <th style="text-align:center;">할일</th>
                    <th style="text-align:center;width:90px;">등록일</th>
                    <th style="text-align:center;width:100px;">처리예정일</th>
                    <th style="text-align:center;width:100px;">처리완료일</th>
                    <th style="text-align:center;width:80px;">행 상태</th>
                </tr>
            </thead>
            <tbody>
                <tr v-for="(item, index) in todos" :key="item.TODO_UID">
                    <td style="text-align:center;"><input type="checkbox" v-model="item.SELECTED"></td>
                    <td style="text-align:center;">{{index+1}}</td>
                    <!-- td>
                        <select v-model="item.departmentId" class="form-select form-select-sm" :class="{ 'is-invalid': errors[item.id].departmentId }" @change="updateRowStatus(item)">
                            <option value="">선택</option>
                            <option v-for="dept in departments" :key="dept.id" :value="dept.id">{{ dept.name }}</option>
                        </select>
                        <div class="invalid-feedback">{{ errors[item.id].departmentId }}</div>
                    </td -->
                    <td>
                        <textarea v-model="item.TODO" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.TODO_UID].TODO }" @input="updateRowStatus(item)" style="width:100%;'"  :readonly="isReadOnly(item)"></textarea>
                        <div class="invalid-feedback">{{ errors[item.TODO_UID].TODO }}</div>
                    </td>
                    <td>
                        <div style="text-align:center;width:90px;">{{ item.RGIST_YMD }}</div>
                    </td>
                    <td>
                        <input type="date" v-model="item.PLAN_YMD" class="form-control form-control-sm" @input="updateRowStatus(item)">
                   </td>
                    <!-- td>
                        <input type="date" v-model="item.date" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.id].date }" @input="updateRowStatus(item)">
                        <div class="invalid-feedback">{{ errors[item.id].date }}</div>
                    </td -->
                    <td>
                        <input type="date" v-model="item.TRT_YMD" class="form-control form-control-sm" @input="updateRowStatus(item)">
                    </td>
                    <td>
                        {{ item.ROW_STATUS }}
                    </td>
                </tr>
            </tbody>
        </table>
        <!-- h6>삭제된 행</h6>
        <table class="table table-bordered table-sm">
            <thead>
                <tr>
                    <th>부서</th>
                    <th>행 상태</th>
                    <th>작업</th>
                </tr>
            </thead>
            <tbody>
                <tr v-for="item in deletedRows" :key="item.id">
                    <td>{{ getDepartmentName(item.departmentId) }}</td>
                    <td>{{ item.rowStatus }}</td>
                    <td>
                        <button type="button" class="btn btn-sm btn-warning" @click="restoreRow(item)">복원</button>
                    </td>
                </tr>
            </tbody>
        </table -->

	   <!-- 파일 업로드 필드 추가 -->
    </div>
    

   
    <div class="modal-footer bd-example m-0 border-0" style="margin: .25rem .125rem;">
        <button type="button" class="btn btn-primary" @click="showSaveConfirmation" aria-label="TODO 저장">저장</button>
        <button type="button" class="btn btn-secondary" @click="cancelTodoPopup" aria-label="취소">취소</button>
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
                    <button type="button" class="btn btn-primary" @click="saveTodos">저장</button>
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
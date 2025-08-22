<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content"  data-width="1200px" data-height="800px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">참여자 관리</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body">
        <div class="mb-3">
            <button type="button" class="btn btn-sm btn-primary me-2" @click="addRow" aria-label="행 추가">행 추가</button>
            <button type="button" class="btn btn-sm btn-danger me-2" @click="deleteSelected" aria-label="선택 삭제">선택 삭제</button>
            <!-- button type="button" class="btn btn-sm btn-success" @click="showSaveConfirmation" aria-label="저장">저장</button -->
        </div>
        <table class="table table-bordered table-sm">
            <thead>
                <tr>
                    <th></th>
                    <th>이름</th>
                    <th>이메일</th>
                    <th>날짜</th>
                    <th>상태</th>
                    <th>부서</th>
                    <th>행 상태</th>
                </tr>
            </thead>
            <tbody>
                <tr v-for="item in developers" :key="item.id">
                    <td><input type="checkbox" v-model="item.selected"></td>
                    <td>
                        <input type="text" v-model="item.name" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.id].name }" @input="updateRowStatus(item)">
                        <div class="invalid-feedback">{{ errors[item.id].name }}</div>
                    </td>
                    <td>
                        <input type="email" v-model="item.email" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.id].email }" @input="updateRowStatus(item)">
                        <div class="invalid-feedback">{{ errors[item.id].email }}</div>
                    </td>
                    <td>
                        <input type="date" v-model="item.date" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.id].date }" @input="updateRowStatus(item)">
                        <div class="invalid-feedback">{{ errors[item.id].date }}</div>
                    </td>
                    <td>
                        <select v-model="item.status" class="form-select form-select-sm" :class="{ 'is-invalid': errors[item.id].status }" @change="updateRowStatus(item)">
                            <option value="">선택</option>
                            <option value="Active">Active</option>
                            <option value="Inactive">Inactive</option>
                        </select>
                        <div class="invalid-feedback">{{ errors[item.id].status }}</div>
                    </td>
                    <td>
                        <select v-model="item.departmentId" class="form-select form-select-sm" :class="{ 'is-invalid': errors[item.id].departmentId }" @change="updateRowStatus(item)">
                            <option value="">선택</option>
                            <option v-for="dept in departments" :key="dept.id" :value="dept.id">{{ dept.name }}</option>
                        </select>
                        <div class="invalid-feedback">{{ errors[item.id].departmentId }}</div>
                    </td>
                    <td>
                        <input type="hidden" v-model="item.rowStatus" class="form-control form-control-sm" >
                        {{ item.rowStatus }}
                    </td>
                </tr>
            </tbody>
        </table>
        <h6>삭제된 행</h6>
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
        </table>
    </div>
    <div class="modal-footer bd-example m-0 border-0" style="margin: .25rem .125rem;">
        <button type="button" class="btn btn-primary" @click="showSaveConfirmation" aria-label="참여자 저장">저장</button>
        <button type="button" class="btn btn-secondary" @click="cancelNewDevelopers" aria-label="취소">취소</button>
    </div>

    <!-- Save Confirmation Modal -->
    <div class="modal fade" id="confirmSaveModal" tabindex="-1" aria-labelledby="confirmSaveModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="confirmSaveModalLabel">확인</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="닫기"></button>
                </div>
                <div class="modal-body">
                    변경 사항을 저장하시겠습니까?
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">취소</button>
                    <button type="button" class="btn btn-primary" @click="saveNewDevelopers">저장</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Save Success Modal -->
    <div class="modal fade" id="saveSuccessModal" tabindex="-1" aria-labelledby="saveSuccessModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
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
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content"  data-width="1200px" data-height="800px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">참여자 관리</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body">
        <div class="mb-3">
            <button type="button" class="btn btn-sm btn-primary me-2" @click="addRow" aria-label="행 추가">행 추가</button>
            <button type="button" class="btn btn-sm btn-danger me-2" @click="deleteSelected" aria-label="선택행 삭제">선택 행 삭제</button>
            <button type="button" class="btn btn-sm btn-warning me-2" @click="undeleteSelected" aria-label="선택행 삭제 츼소">선택 행 삭제취소</button>
            <!-- button type="button" class="btn btn-sm btn-success" @click="showSaveConfirmation" aria-label="저장">저장</button -->
        </div>
        <table class="table table-bordered table-sm">
            <thead>
                <tr>
                    <th style="text-align:center;width:40px;">선택</th>
                    <th style="text-align:center;width:30px;">No</th>
                    <!-- th style="text-align:center;">부서</th -->
                    <th style="text-align:center;width:150px;">이름</th>
                    <th style="text-align:center;">이메일</th>
                    <th style="text-align:center;width:260px;">참여 기간</th>
                    <th style="text-align:center;">작업일</th>
                    <th style="text-align:center;">권한</th>
                    <th style="text-align:center;">사용여부</th>
                    <th style="text-align:center;">행 상태</th>
                </tr>
            </thead>
            <tbody>
                <tr v-for="(item, index) in developers" :key="item.USR_UID">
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
                        <input type="text" v-model="item.USR_NM" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.USR_UID].USR_NM }" @input="updateUserName(item, $event.target.value)" style="width:100%;">
                        <div class="invalid-feedback">{{ errors[item.USR_UID].USR_NM }}</div>
                    </td>
                    <td>
                        <input type="email" v-model="item.EMAIL" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.USR_UID].EMAIL }" @input="updateEmail(item, $event.target.value)" :readonly="isReadOnly(item)">
                        <div class="invalid-feedback">{{ errors[item.USR_UID].EMAIL }}</div>
                    </td>
                    <td>
                        <div style="display: flex; align-items: center; gap: 5px;">
                            <input type="date" v-model="item.START_YMD" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.USR_UID].START_YMD }" @change="updateStartDate(item, $event.target.value)" aria-label="참여 시작일" style="width: 110px;">
                            <span>~</span>
                            <input type="date" v-model="item.END_YMD" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.USR_UID].END_YMD }" @change="updateEndDate(item, $event.target.value)" aria-label="참여 종료일" style="width: 110px;">
                        </div>
                        <div class="invalid-feedback">{{ errors[item.USR_UID].YMD }}</div>
                    </td>
                    <!-- td>
                        <input type="date" v-model="item.date" class="form-control form-control-sm" :class="{ 'is-invalid': errors[item.id].date }" @input="updateRowStatus(item)">
                        <div class="invalid-feedback">{{ errors[item.id].date }}</div>
                    </td -->
                    <td style="text-align:right">
                        {{ item.WORK_DAY_CNT }} 일
                    </td>
                    <td>
                        <select v-model="item.AUTH_CD" class="form-select form-select-sm" :class="{ 'is-invalid': errors[item.USR_UID].AUTH_CD }" @change="updateAuthCode(item, $event.target.value)">
                            <option value="">선택</option>
                            <option value="MANAGER">관리자</option>
                            <option value="DEVELOPER">개발자</option>
                        </select>
                        <div class="invalid-feedback">{{ errors[item.USR_UID].AUTH_CD }}</div>
                    </td>
                    <td>
                        <select v-model="item.USE_YN" class="form-select form-select-sm" @change="updateUseYn(item, $event.target.value)">
                            <option value="Y">사용</option>
                            <option value="N">미사용</option>
                        </select>
                        <!-- div class="invalid-feedback">{{ errors[item.id].status }}</div -->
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
       <div>
           <label for="projectFile" class="form-label pms-form-label">참여자 등록 파일</label>
            <div class="input-group">
                <input type="file" id="projectFile" ref="fileInput" class="form-control form-control-sm" :class="{ 'is-invalid': errors['FILE'].FILE }" @change="handleFileChange" accept=".xlsx,.xls">
                <a href="/system/file/download.do?fileType=developer" class="btn btn-sm btn-outline-secondary" download aria-label="샘플 파일 다운로드">Sample파일 다운로드</a>
            </div>
           <div class="invalid-feedback">{{ errors['FILE'].FILE }}</div>
           <small class="form-text text-muted">허용된 파일 형식: xls, xlsx (최대 20MB) / 2행부터 입력됩니다.</small><br/>
           <small class="form-text text-muted">[엑셀양식]</small><br/>
           <small class="form-text text-muted">(A열)개발자명|(B열)EMAIL주소|(C열)권한(입력값:관리자/개발자)|(D열)사용여부(입력값:사용/미사용)</small>
       </div>
    </div>
    

   
    <div class="modal-footer bd-example m-0 border-0" style="margin: .25rem .125rem;">
        <button type="button" class="btn btn-primary" @click="showSaveConfirmation" aria-label="참여자 저장">저장</button>
        <button type="button" class="btn btn-secondary" @click="cancelNewDevelopers" aria-label="취소">취소</button>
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
                    <button type="button" class="btn btn-primary" @click="saveNewDevelopers">저장</button>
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
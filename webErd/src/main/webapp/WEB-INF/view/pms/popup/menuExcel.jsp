<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content" data-width="500px" data-height="400px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">메뉴 업로드</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body">
        <div class="mb-3">
            <button type="button" class="btn btn-sm btn-primary me-2" @click="downloadMenu" aria-label="행 추가">메뉴 목록 다운로드</button>
        </div>
        <div class="mb-3 form-check">
            <input type="checkbox" id="deleteAll" v-model="deleteAll" class="form-check-input">
            <label for="deleteAll" class="form-check-label">이전 등록자료 모두 삭제 후 업로드 자료 등록</label>
        </div>
       <div class="mb-3">
           <label for="projectFile" class="form-label pms-form-label">메뉴 목록 파일</label>
            <div class="input-group">
           <input type="file" id="menuFile" ref="fileInput" class="form-control form-control-sm" :class="{ 'is-invalid': error.FILE }" @change="handleFileChange" accept=".xlsx,.xls">
                <a href="/system/file/download.do?fileType=menu" class="btn btn-sm btn-outline-secondary" download aria-label="샘플 파일 다운로드">Sample파일 다운로드</a>
            </div>
           <div class="invalid-feedback">{{ error.FILE }}</div>
           <small class="form-text text-muted">허용된 파일 형식: xls, xlsx (최대 20MB) / 2행부터 입력됩니다.</small><br/>
           <small class="form-text text-muted">[엑셀양식]</small><br/>
           <small class="form-text text-muted">(A열)단계(분석/설계/개발/테스트)(*필수)|(B열)업무코드(*필수)|(C열)업무명(*필수)|(D열)상위 업무코드(*첫단계일 경우 빈값)|(E열)난이도|(F열)우선순위|(G열)소요예정일|(H열)참여자명|(I열)계획시작일|(J열)계획종료일|(K열)실행시작일|(L열)실행종료일|(M열)상태명('빈값'/시작전/진행중/테스트중/완료)|(N열)비고|(O열)삭제일경우 '삭제 or D'</small><br/>
           <small class="form-text text-muted">[* (L열)계획시작일시~(O열)실행종료일시]</small><br/>
           <small class="form-text text-muted"> - 반일 경우 : "YYYYMMDD 12"로 입력</small><br/>
           <small class="form-text text-muted"> - 온일 경우 : "YYYYMMDD"로 입력</small>
       </div>
    </div>
    <div class="modal-footer bd-example m-0 border-0" style="margin: .25rem .125rem;">
        <button type="button" class="btn btn-primary" @click="showSaveConfirmation" aria-label="프로젝트 저장">저장</button>
        <!-- button type="button" class="btn btn-secondary" @click="cancelNewProject" aria-label="취소">취소</button -->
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
                    업로드하시겠습니까?
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">취소</button>
                    <button type="button" class="btn btn-primary" @click="saveMenu">저장</button>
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
                    변경 사항이 성공적으로 업로드되었습니다!
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-primary" data-bs-dismiss="modal">확인</button>
                </div>
            </div>
        </div>
    </div>
</div>
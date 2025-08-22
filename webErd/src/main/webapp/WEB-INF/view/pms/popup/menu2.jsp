<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<div class="modal-content" data-width="500px" data-height="400px">
    <div class="modal-header">
        <h5 class="modal-title" id="dialogTitle">업무 관리</h5>
        <button type="button" class="btn-close" @click="cancelPopup" aria-label="팝업 닫기"></button>
    </div>
    <div class="modal-body">
        <!-- Row 1: 단계명 -->
        <div class="mb-2 d-flex align-items-center flex-column">
            <div class="d-flex align-items-center w-100"  :class="{ 'is-invalid': error.STEP_NM }">
	            <label for="stepName" class="form-label pms-form-label me-2" style="width: 180px;">단계 명(*필수)</label>
	            <select class="form-select form-select-sm" aria-label="단계" style="width:50%" v-model="form.STEP_NM" :disabled="!form.IS_NEW">
	                <option v-for="stepNm in stepNms" :key="stepNm.STEP_NM" :value="stepNm.STEP_NM">{{ stepNm.STEP_NM }}</option>
	                <option value="">신규 단계 추가</option>
	            </select>
	            <input type="text" id="stepName" v-model="form.STEP_NM_NEW" style="width:50%" class="form-control form-control-sm pms-title flex-grow-1" :class="{ 'is-invalid': error.STEP_NM }" placeholder="단계명을 입력하세요." aria-label="단계명" :style="{ visibility : (form.STEP_NM === '') ? 'visible' : 'hidden'}">
            </div>
            <div class="invalid-feedback">{{ error.STEP_NM }}</div>
        </div>

        <!-- Row 2: 업무 1단계/2단계 -->
        <div class="mb-2 d-flex align-items-center">
            <label class="form-label pms-form-label me-2" style="width: 183px;">업무 1/2단계</label>
            <div class="d-flex flex-grow-1 gap-2">
                <input type="text" id="menu1Id" v-model="form.MENU1_ID" class="form-control form-control-sm" :class="{ 'is-invalid': error.MENU1_ID }" placeholder="ID1" aria-label="업무1단계ID" style="width: 20%;">
                <input type="text" id="menu1Name" v-model="form.MENU1_NM" class="form-control form-control-sm" :class="{ 'is-invalid': error.MENU1_NM }" placeholder="업무1" aria-label="업무1단계명" style="width: 30%;">
                <input type="text" id="menu2Id" v-model="form.MENU2_ID" class="form-control form-control-sm" :class="{ 'is-invalid': error.MENU2_ID }" placeholder="ID2" aria-label="업무2단계ID" style="width: 20%;">
                <input type="text" id="menu2Name" v-model="form.MENU2_NM" class="form-control form-control-sm" :class="{ 'is-invalid': error.MENU2_NM }" placeholder="업무2" aria-label="업무2단계명" style="width: 30%;">
            </div>
        </div>

        <!-- Row 3: 업무 3단계 -->
        <div class="mb-2 d-flex align-items-center flex-column">
            <div class="d-flex align-items-center w-100"  :class="{ 'is-invalid': error.MENU_ID||error.MENU3_NM }">
	            <label class="form-label pms-form-label me-2" style="width: 142px;">업무 3단계(*필수)</label>
	            <div class="d-flex flex-grow-1 gap-2">
	                <input type="text" id="menu3Id" v-model="form.MENU_ID" class="form-control form-control-sm" :class="{ 'is-invalid': error.MENU_ID }" placeholder="ID3" aria-label="업무3단계ID" style="width: 20%;"  :readonly="form.MENU_ID">
	                <input type="text" id="menu3Name" v-model="form.MENU3_NM" class="form-control form-control-sm" :class="{ 'is-invalid': error.MENU3_NM }" placeholder="업무3" aria-label="업무3단계명" style="width: 80%;">
	            </div>
	        </div>
            <div class="invalid-feedback">{{ error.MENU_ID }}</div>
            <div class="invalid-feedback">{{ error.MENU3_NM }}</div>
        </div>

        <!-- Row 4: 난이도 / 소요일 -->
        <div class="mb-2 d-flex align-items-center">
            <label class="form-label pms-form-label me-2" style="width: 142px;">난이도/우선순위</label>
            <div class="d-flex flex-grow-1 gap-2">
                <select id="diffLevel" v-model="form.DIFF_LEVEL" class="form-select form-select-sm" :class="{ 'is-invalid': error.DIFF_LEVEL }" aria-label="난이도" style="width: 150px;">
                    <option value="">난이도 선택</option>
                    <option value="상">상</option>
                    <option value="중">중</option>
                    <option value="하">하</option>
                </select>
                <select id="diffLevel" v-model="form.PRIOR_LEVEL" class="form-select form-select-sm" :class="{ 'is-invalid': error.DIFF_LEVEL }" aria-label="난이도" style="width: 150px;">
                    <option value="">우선순위 선택</option>
                    <option value="상">상</option>
                    <option value="중">중</option>
                    <option value="하">하</option>
                </select>
            </div>
        </div>

        <!-- Row 5: 담당자 / 상태 / 진행율 -->
        <div class="mb-2 d-flex align-items-center">
            <label class="form-label pms-form-label me-2" style="width: 142px;">담당자/소요일/상태</label>
            <div class="d-flex flex-grow-1 gap-2">
                <select id="usrUid" v-model="form.DEVELOPER" class="form-select form-select-sm" aria-label="담당자" style="width: 150px;">
                    <option value="">담당자 선택</option>
                    <option v-for="developer in developers" :key="developer.USR_UID" :value="developer.USR_UID">{{ developer.USR_NM }}</option>
                </select>
                <input type="number" id="reqDayCnt" v-model="form.REQ_DAY_CNT" class="form-control form-control-sm" :class="{ 'is-invalid': error.REQ_DAY_CNT }" placeholder="소요일" aria-label="소요일" style="width: 100px;"><span>일</span>
                <select id="statusNm" v-model="form.STATUS_NM" class="form-select form-select-sm" :class="{ 'is-invalid': error.STATUS_NM }" aria-label="상태" style="width: 150px;">
                    <option value="">진행상태 선택</option>
                    <option v-for="status in statuses" :key="status" :value="status">{{ status }}</option>
                </select>
                <input type="number" id="prcsRt" v-model="form.PRCS_RT" class="form-control form-control-sm" :class="{ 'is-invalid': error.PRCS_RT }" placeholder="진행율(%)" min="0" max="100" aria-label="진행율" style="width: 100px;"><span>%</span>
            </div>
        </div>

        <!-- Row 6: 계획 시작/종료일 -->
        <div class="mb-2 d-flex align-items-center flex-column"> 
            <div class="d-flex flex-grow-1 gap-2 align-items-center w-100" :class="{ 'is-invalid': error.PLAN_YMD }">
                <label class="form-label pms-form-label me-2" style="width: 135px;">계획일</label>
                <input type="date" id="planStartYmd" v-model="form.PLAN_START_YMD" class="form-control form-control-sm" :class="{ 'is-invalid': error.PLAN_START_YMD }" aria-label="계획시작일" style="width: 120px;">
                <div class="form-check">
                    <input type="checkbox" id="planStartHalfYn" v-model="form.PLAN_START_HALF_YN" class="form-check-input" aria-label="계획시작일반나절">
                    <label class="form-check-label" for="planStartHalfYn">반나절</label>
                </div>
                <span>~</span>
                <input type="date" id="planEndYmd" v-model="form.PLAN_END_YMD" class="form-control form-control-sm" :class="{ 'is-invalid': error.PLAN_END_YMD }" aria-label="계획종료일" style="width: 120px;">
                <div class="form-check">
                    <input type="checkbox" id="planEndHalfYn" v-model="form.PLAN_END_HALF_YN" class="form-check-input" aria-label="계획종료일반나절">
                    <label class="form-check-label" for="planEndHalfYn">반나절</label>
                </div>
            </div>
            <div class="invalid-feedback">{{ error.PLAN_YMD }}</div>
        </div>

        <!-- Row 7: 실행 시작/종료일 -->
        <div class="mb-2 d-flex align-items-center flex-column">
            <div class="d-flex flex-grow-1 gap-2 align-items-center w-100" :class="{ 'is-invalid': error.ACTUAL_YMD }">
                <label class="form-label pms-form-label me-2" style="width: 135px;">실행일</label>
                <input type="date" id="actualStartYmd" v-model="form.ACTUAL_START_YMD" class="form-control form-control-sm" :class="{ 'is-invalid': error.ACTUAL_START_YMD }" aria-label="실행시작일" style="width: 120px;">
                <div class="form-check">
                    <input type="checkbox" id="actualStartHalfYn" v-model="form.ACTUAL_START_HALF_YN" class="form-check-input" aria-label="실행시작일반나절">
                    <label class="form-check-label" for="actualStartHalfYn">반나절</label>
                </div>
                <span>~</span>
                <input type="date" id="actualEndYmd" v-model="form.ACTUAL_END_YMD" class="form-control form-control-sm" :class="{ 'is-invalid': error.ACTUAL_END_YMD }" aria-label="실행종료일" style="width: 120px;">
                <div class="form-check">
                    <input type="checkbox" id="actualEndHalfYn" v-model="form.ACTUAL_END_HALF_YN" class="form-check-input" aria-label="실행종료일반나절">
                    <label class="form-check-label" for="actualEndHalfYn">반나절</label>
                </div>
            </div>
            <div class="invalid-feedback">{{ error.ACTUAL_YMD }}</div>
        </div>

        <!-- Row 8: 비고 -->
        <div class="mb-2 d-flex align-items-center">
            <label for="memo" class="form-label pms-form-label me-2" style="width: 180px;">비고</label>
            <textarea id="memo" v-model="form.MEMO" class="form-control form-control-sm flex-grow-1" style="height:60px" :class="{ 'is-invalid': error.MEMO }" placeholder="비고를 입력하세요." aria-label="비고" rows="1"></textarea>
            <div class="invalid-feedback">{{ error.MEMO }}</div>
        </div>
    </div>
    <div class="modal-footer bd-example m-0 border-0" style="margin: .25rem .125rem;">
        <button type="button" class="btn btn-primary" @click="showSaveConfirmation" aria-label="업무 저장">저장</button>
        <button v-if="!form.IS_NEW" type="button" class="btn btn-danger" @click="showDeleteConfirmation" aria-label="업무 삭제">삭제</button>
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
                    <button type="button" class="btn btn-primary" @click="saveMenu">저장</button>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="confirmDeleteModal" tabindex="-1" aria-labelledby="confirmSaveModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content modal-alert">
                <div class="modal-header">
                    <h5 class="modal-title" id="confirmSaveModalLabel">확인</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="닫기"></button>
                </div>
                <div class="modal-body">
                    선택된 업무를 삭제하시겠습니까?
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">취소</button>
                    <button type="button" class="btn btn-primary" @click="deleteMenu">저장</button>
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
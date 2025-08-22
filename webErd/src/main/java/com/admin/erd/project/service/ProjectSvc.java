package com.admin.erd.project.service;

import java.io.File;
import java.util.HashMap;
import java.util.Map;

import org.apache.commons.lang3.RandomStringUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.ui.ModelMap;

import com.common.login.vo.LoginVo;
import com.myframework.dao.MyFrameworkSqlDao;
import com.myframework.sql.SqlParamMap;
import com.myframework.sql.SqlResultList;
import com.myframework.sql.SqlResultMap;
import com.myframework.util.ExcelUtil;
import com.myframework.vo.MyFrameworkLoginVO;
import com.myframework.was.file.handler.vo.FileProcessVO;
import com.myframework.was.file.handler.vo.MultipartFileHandler;
import com.myframework.was.file.handler.vo.MultipartFileVO;
import com.myframework.was.param.RequestParamMap;
import com.myframework.was.response.MyFrameworkResponseCud;
import com.myframework.was.response.MyFrameworkResponseData;
import com.myframework.was.response.MyFrameworkResponseGrid;

import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;

@Service("projectSvc")
@Slf4j
public class ProjectSvc {

	@Autowired
	private MyFrameworkSqlDao sqlDao;

	@Autowired
	private MultipartFileHandler multipartFileHandler;

	public void dbaseList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectDbaseList", sqlParamMap);

		model.addAttribute("dataList", list);
	}

	@Transactional
	public void updateUserProject(ModelMap model, RequestParamMap paramMap) {
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		sqlDao.update("mapper.erd.project.updateUserProject", sqlParamMap);
	}
	
	@Transactional
	public MyFrameworkResponseCud projectInsert(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			SqlResultMap<String, Object> uidProject = sqlDao.select("mapper.erd.user.selectUid", sqlParamMap);
			sqlParamMap.put("PROJECT_ID", "P"+uidProject.getString("UID"));
			sqlParamMap.put("VERSN", 1);
			
			SqlResultMap<String, Object> uidSubject  = sqlDao.select("mapper.erd.user.selectUid", sqlParamMap);
			sqlParamMap.put("SUBJECT_ID", "S"+uidSubject.getString("UID"));
			
			Integer result = sqlDao.insert("mapper.erd.project.saveProject", sqlParamMap);
	
			sqlParamMap.put("CD_GRP", "TABL_SCD");
			sqlDao.update("mapper.erd.project.updateUserProject", sqlParamMap);
			log.info(" projectSave : " + result);

			LoginVo loginVo = (LoginVo) request.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);

			sqlParamMap.put("USR_UID", loginVo.getUsrUid());
			sqlParamMap.put("AUTH_CD", "MANAGER");
			sqlParamMap.put("BASE_YN", "Y");
			sqlParamMap.put("APPR_SCD", "APPR_SCD_APP"); // 승인
			
			sqlDao.update("mapper.erd.project.saveUserProject", sqlParamMap );
			
			sqlDao.insert("com.dao.system.CodeDao.deleteCodeProject", sqlParamMap);
			
			String [] tablScds = paramMap.getValues("TABL_SCD");
			for( String tablScd : tablScds) {
				SqlParamMap<String, Object> sqlParamMapTablScd = new SqlParamMap<String, Object>();
				
				sqlParamMapTablScd.put("PROJECT_ID", sqlParamMap.getString("PROJECT_ID"));
				sqlParamMapTablScd.put("CD_GRP", "TABL_SCD");
				sqlParamMapTablScd.put("CD", tablScd);
				
				sqlDao.insert("com.dao.system.CodeDao.insertCodeProject", sqlParamMapTablScd);
			}

			// 업무영역 정보 등록
			sqlParamMap.put("SESSION_PROJECT_ID", "P"+uidProject.getString("UID"));
			sqlParamMap.put("SESSION_VERSN", 1);
			sqlParamMap.put("VERSN", 1);
			sqlParamMap.put("VERSN_NM", "배포버전");
			
			sqlDao.insert("mapper.erd.project.insertVersnInfo", sqlParamMap);

			sqlDao.insert("mapper.erd.subject.saveSubject", sqlParamMap);
			
			// 기본 도메인 정보 등록 
			// TODO - DB변경시 도메인 변경..
			if( paramMap.get("DBASE_ORI") !=null && !paramMap.get("DBASE_ORI").equals(paramMap.get("DBASE")) ) {
				sqlDao.insert("mapper.erd.domain.deleteDomainOfProject", sqlParamMap);
				sqlDao.insert("mapper.erd.domain.insertDomainByDB", sqlParamMap);
			}
			
			if( result == 1 || result == 2 ) {
				myFrameworkResponseCud.setCudCount(result);
				myFrameworkResponseCud.setSuccess(true);
				myFrameworkResponseCud.setMessage("저장되었습니다.");
			} else {
				myFrameworkResponseCud.setSuccess(false);
				myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			}
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}

	@Transactional
	public MyFrameworkResponseCud projectInsertByVersn(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			SqlResultMap<String, Object> uidProject = sqlDao.select("mapper.erd.user.selectUid", sqlParamMap);
			sqlParamMap.put("PROJECT_ID", "P"+uidProject.getString("UID"));
			sqlParamMap.put("VERSN", 1);
						
			Integer result = sqlDao.insert("mapper.erd.project.saveProject", sqlParamMap);
	
			sqlParamMap.put("CD_GRP", "TABL_SCD");
			sqlDao.update("mapper.erd.project.updateUserProject", sqlParamMap);
			log.info(" projectSave : " + result);

			LoginVo loginVo = (LoginVo) request.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);

			sqlParamMap.put("USR_UID", loginVo.getUsrUid());
			sqlParamMap.put("AUTH_CD", "MANAGER");
			sqlParamMap.put("BASE_YN", "Y");
			sqlParamMap.put("APPR_SCD", "APPR_SCD_APP"); // 승인
			
			sqlDao.update("mapper.erd.project.saveUserProject", sqlParamMap );
			
			sqlDao.insert("com.dao.system.CodeDao.deleteCodeProject", sqlParamMap);
			
			String [] tablScds = paramMap.getValues("TABL_SCD");
			for( String tablScd : tablScds) {
				SqlParamMap<String, Object> sqlParamMapTablScd = new SqlParamMap<String, Object>();
				
				sqlParamMapTablScd.put("PROJECT_ID", sqlParamMap.getString("PROJECT_ID"));
				sqlParamMapTablScd.put("CD_GRP", "TABL_SCD");
				sqlParamMapTablScd.put("CD", tablScd);
				
				sqlDao.insert("com.dao.system.CodeDao.insertCodeProject", sqlParamMapTablScd);
			}

			// 업무영역 정보 등록
			sqlParamMap.put("SESSION_PROJECT_ID", "P"+uidProject.getString("UID"));
			sqlParamMap.put("SESSION_VERSN", 1);
			
			// 기본 도메인 정보 등록 
			// TODO - DB변경시 도메인 변경..
			if( paramMap.get("DBASE_ORI") !=null && !paramMap.get("DBASE_ORI").equals(paramMap.get("DBASE")) ) {
				sqlDao.insert("mapper.erd.domain.deleteDomainOfProject", sqlParamMap);
				sqlDao.insert("mapper.erd.domain.insertDomainByDB", sqlParamMap);
			}
			
			sqlParamMap = new SqlParamMap<String, Object>();
			
			sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
			sqlParamMap.put("SESSION_VERSN", paramMap.get("VERSN"));
			sqlParamMap.put("VERSN", 1 );
			sqlParamMap.put("NEW_PROJECT_ID", "P"+uidProject.getString("UID"));
			sqlParamMap.put("SESSION_USR_UID", paramMap.get("SESSION_USR_UID"));
			sqlParamMap.put("VERSN_NM", "배포버전");
			
			sqlDao.insert("mapper.erd.project.insertVersnInfo", sqlParamMap);
			
			sqlDao.insert("mapper.erd.project.copyObjectVersnDOMAIN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_ALIAS_NM", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_ATTR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_FAVOR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_INDEX", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_INDEX_COLUMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_MEMO", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOLMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOLMN_ATTR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOLMN_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOMMON_COLMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnINDX", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnINDX_COLMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnINDX_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnRELATION", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnRELATION_ATTR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSEQNC", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSEQNC_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_ENTITY", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_ENTITY_USR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_FAVOR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_RELATION", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_RELATION_USR", sqlParamMap);


			
			if( result == 1 || result == 2 ) {
				myFrameworkResponseCud.setCudCount(result);
				myFrameworkResponseCud.setSuccess(true);
				myFrameworkResponseCud.setMessage("저장되었습니다.");
			} else {
				myFrameworkResponseCud.setSuccess(false);
				myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			}
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}

	@Transactional
	public MyFrameworkResponseCud versnChange(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			SqlResultMap<String, Object> versn = sqlDao.select("mapper.erd.project.selectNewVersn", sqlParamMap);

			// 배포버전 정보를 수정.
			sqlParamMap.put("BEFORE_VERSN", 1);
			sqlParamMap.put("AFTER_VERSN", versn.get("VERSN"));
						
			Integer result = sqlDao.update("mapper.erd.project.updateVersnNameInfo", sqlParamMap);
			sqlDao.update("mapper.erd.project.updateVersnAll", sqlParamMap);
	
			// 대상버전을 배포버전으로 변경
			sqlParamMap = new SqlParamMap<String, Object>();
			sqlParamMap.putAll(paramMap.getMap());
			
			sqlParamMap.put("BEFORE_VERSN", paramMap.get("DEPLOY_TGT_VERSN"));
			sqlParamMap.put("VERSN_NM", "배포버전");
			sqlParamMap.put("AFTER_VERSN", 1);
			
			sqlDao.update("mapper.erd.project.updateVersnNameInfo", sqlParamMap);
			sqlDao.update("mapper.erd.project.updateVersnAll", sqlParamMap);

			
			if( result == 1 || result == 2 ) {
				myFrameworkResponseCud.setCudCount(result);
				myFrameworkResponseCud.setSuccess(true);
				myFrameworkResponseCud.setMessage("저장되었습니다.");
			} else {
				myFrameworkResponseCud.setSuccess(false);
				myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			}
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	@Transactional
	public MyFrameworkResponseCud projectUpdate(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			
			
			
			Integer result = sqlDao.insert("mapper.erd.project.saveProject", sqlParamMap);
	
			sqlParamMap.put("CD_GRP", "TABL_SCD");
			sqlDao.update("mapper.erd.project.updateUserProject", sqlParamMap);
			log.info(" projectSave : " + result);

			
			sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("PROJECT_ID"));
			sqlParamMap.put("SESSION_VERSN", paramMap.get("VERSN"));
			
			sqlDao.insert("mapper.erd.subject.saveSubject", sqlParamMap);
			
			sqlDao.insert("com.dao.system.CodeDao.deleteCodeProject", sqlParamMap);
			
			String [] tablScds = paramMap.getValues("TABL_SCD");
			for( String tablScd : tablScds) {
				SqlParamMap<String, Object> sqlParamMapTablScd = new SqlParamMap<String, Object>();
				
				sqlParamMapTablScd.put("PROJECT_ID", sqlParamMap.getString("PROJECT_ID"));
				sqlParamMapTablScd.put("CD_GRP", "TABL_SCD");
				sqlParamMapTablScd.put("CD", tablScd);
				
				sqlDao.insert("com.dao.system.CodeDao.insertCodeProject", sqlParamMapTablScd);
			}
			
			if( result == 1 || result == 2 ) {
				myFrameworkResponseCud.setCudCount(result);
				myFrameworkResponseCud.setSuccess(true);
				myFrameworkResponseCud.setMessage("저장되었습니다.");
				
				LoginVo loginVo = (LoginVo) request.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);
			
				if( paramMap.get("PROJECT_ID").equals(loginVo.getProjectId())) {
					
					loginVo.setProjectNm(paramMap.get("PROJECT_NM"));
					
					request.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY, loginVo);
				}
			
			} else {
				myFrameworkResponseCud.setSuccess(false);
				myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			}
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	public void projectList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectProjectList", sqlParamMap);

		model.addAttribute("dataList", list);
	}
	
	public MyFrameworkResponseData projectDetail(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultMap<String, Object> detail = null;
		
		// 세션기준 프로젝트 정보.
		if( "Y".equals( sqlParamMap.getString("SESSION_YN"))) {
			detail = sqlDao.select("mapper.erd.project.selectProjectDetailBySession", sqlParamMap);
		} else {
			detail = sqlDao.select("mapper.erd.project.selectProjectDetail", sqlParamMap);
		}
		
		if("Y".equals(sqlParamMap.getString("COMMON_COLUMN"))) {
			SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.column.selectCommonColumnList", sqlParamMap);
			myFrameworkResponseData.put("commonColumnList", list);
		}
		
		myFrameworkResponseData.put("detail", detail);
		myFrameworkResponseData.put("totalCount", 0);
		
		return myFrameworkResponseData;
	}
	
	public void projectSubjectList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectProjectSubjecList", sqlParamMap);

		model.addAttribute("dataList", list);
	}

	public void projectLoingUser(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		LoginVo loginVo = (LoginVo) request.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);

		Map<String, String> loginUser = new HashMap<String, String>();
		loginUser.put("AUTH",  loginVo.getAuth());
		loginUser.put("USER_ID",  loginVo.getUsrUid());
		loginUser.put("LOGINED_YN",  "GUEST".equals(loginVo.getUsrUid()) ? "N" : "Y");
		
		model.addAttribute("data", loginUser);
	}

	@Transactional
	public MyFrameworkResponseCud projectApply(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			
			
			SqlResultMap<String, Object> projectInfo = sqlDao.select("mapper.erd.project.selectProjectByShareId", sqlParamMap);
			
			if( projectInfo!=null && !StringUtils.isEmpty(projectInfo.getString("PROJECT_ID"))) {
				sqlParamMap.put("PROJECT_ID", projectInfo.get("PROJECT_ID"));
				Integer result = sqlDao.insert("mapper.erd.project.applyProject", sqlParamMap);

				if( result == 1 || result == 2 ) {
					myFrameworkResponseCud.setCudCount(result);
					myFrameworkResponseCud.setSuccess(true);
					myFrameworkResponseCud.setMessage("저장되었습니다.");
				}
			} else {
				myFrameworkResponseCud.setSuccess(true);
				myFrameworkResponseCud.setErrorMessage("프로젝트 신청결과는 '프로젝트 열기'메뉴에서 확인하시기 바랍니다.<br/>프로젝트 공유코드가 정확하지 않을 경우 신청되지 않습니다.");
			}
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	public void userList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		if(StringUtils.isNotEmpty(paramMap.get("USR_NM"))) {
			sqlParamMap.put("USR_NMS", paramMap.get("USR_NM").split("\\;"));
		}
		if(StringUtils.isNotEmpty(paramMap.get("LOGIN_ID"))) {
			sqlParamMap.put("LOGIN_IDS", paramMap.get("LOGIN_ID").split("\\;"));
		}		
		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectUserList", sqlParamMap);

		model.addAttribute("dataList", list);
	}

	@Transactional
	public MyFrameworkResponseCud userStatusSave(ModelMap model, RequestParamMap paramMap) throws Exception {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		// sqlParamMap.putAll(paramMap.getMap());

		try {
			
			String [] usr_uids= paramMap.getValues("USR_UID");
			
			for( int i=0; i<usr_uids.length; i++ ) {

				sqlParamMap = new SqlParamMap<String, Object>();

				sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
				sqlParamMap.put("LOGIN_ID", paramMap.getValues("LOGIN_ID")[i]);
				
				String usr_uid = usr_uids[i];
				log.info("usr_uid : [" + usr_uid +"], {}", StringUtils.isEmpty(usr_uid));
				
				if( StringUtils.isEmpty(usr_uid)) {
					SqlResultMap<String, Object> userInfo = sqlDao.select("mapper.erd.project.selectUserUidByLoginId", sqlParamMap);
					
					if( userInfo == null ) {
						continue;
					}
					usr_uid = userInfo.getString("USR_UID");
				}
				if( StringUtils.isEmpty(usr_uid)) {
					continue;
				}
				sqlParamMap.put("USR_UID", usr_uid);
				sqlParamMap.put("AUTH_CD", paramMap.getValues("AUTH_CD")[i]);
				sqlParamMap.put("APPR_SCD", paramMap.getValues("APPR_SCD")[i]);
				
				Integer result = sqlDao.update("mapper.erd.project.saveUserStatus", sqlParamMap);

			}

			SqlResultMap<String, Object> authInfo = sqlDao.select("mapper.erd.project.selectCountOfAuth", sqlParamMap);
		
			if( authInfo.getInt("MANAGER_CNT") == 0 ) {
				throw new Exception("관리자는 1명이상 등록되어있어야 저장가능합니다.");
			}
			myFrameworkResponseCud.setCudCount(usr_uids.length);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");

		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			myFrameworkResponseCud.put("message", e.getMessage());
			
			throw e;
		}
		return myFrameworkResponseCud;
	}


	public void projectChgLogList(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseGrid myFrameworkResponseGrid = MyFrameworkResponseGrid.builder().modelMap(model).build();

		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectProjectChgLogList", sqlParamMap);

		myFrameworkResponseGrid.setData(list);
	}
	
	public void projectChgAllLogList(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseGrid myFrameworkResponseGrid = MyFrameworkResponseGrid.builder().modelMap(model).build();

		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		if(StringUtils.isNotEmpty(paramMap.get("ENTITY_NMS"))) {
			sqlParamMap.put("ENTITY_NM", paramMap.get("ENTITY_NMS").split(";"));
		}
		if(StringUtils.isNotEmpty(paramMap.get("COLUMN_NMS"))) {
			sqlParamMap.put("COLUMN_NM", paramMap.get("COLUMN_NMS").split(";"));
		}
		
		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectProjectChgAllLogList", sqlParamMap);

		myFrameworkResponseGrid.setData(list);
	}
	
	public void selectProjectCdList(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();

		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		sqlParamMap.put("CD_GRP", "TABL_SCD");
		
		SqlResultList<SqlResultMap<String, Object>> listTablScd = sqlDao.selectList("mapper.erd.project.selectProjectCdList", sqlParamMap);
		SqlResultList<SqlResultMap<String, Object>> listVersion = sqlDao.selectList("mapper.erd.project.selectProjectVersionList", sqlParamMap);

		myFrameworkResponseData.put("data", listTablScd);
		myFrameworkResponseData.put("versnList", listVersion);


	}
	
	public void projectSnippetList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectProjectSnippetList", sqlParamMap);

		model.addAttribute("dataList", list);
	}

	public MyFrameworkResponseData projectSnippetDetail(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultMap<String, Object> detail = null;
		
		detail = sqlDao.select("mapper.erd.project.selectProjectSnippetDetail", sqlParamMap);

		
		myFrameworkResponseData.put("detail", detail);
		myFrameworkResponseData.put("totalCount", 0);
		
		return myFrameworkResponseData;
	}
	
	@Transactional
	public MyFrameworkResponseCud projectSnippetSave(ModelMap model, RequestParamMap paramMap) throws Exception {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			
			sqlParamMap.putAll(paramMap.getMap());
			
			if(StringUtils.isEmpty(sqlParamMap.getString("SNIPPET_UID"))) {

				SqlResultMap<String, Object> uid = sqlDao.select("mapper.erd.user.selectUid", sqlParamMap);
				sqlParamMap.put("SNIPPET_UID", "S"+uid.getString("UID"));
			}
			
			Integer result = sqlDao.update("mapper.erd.project.insertProjectSnippeInfo", sqlParamMap);

			myFrameworkResponseCud.put("SNIPPET_UID", sqlParamMap.getString("SNIPPET_UID"));
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");

		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			myFrameworkResponseCud.put("message", e.getMessage());
			
			throw e;
		}
		return myFrameworkResponseCud;
	}

	public MyFrameworkResponseData projectCount(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultMap<String, Object> detail = sqlDao.select("mapper.erd.project.selectProjectCount", sqlParamMap);

		myFrameworkResponseData.put("detail", detail);
		myFrameworkResponseData.put("totalCount", 0);
		
		return myFrameworkResponseData;
	}

	public void projectBuyList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectProjectBuyList", sqlParamMap);

		model.addAttribute("dataList", list);
	}

	public void projectBuyDetail(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultMap<String, Object> data = sqlDao.select("mapper.erd.project.selectProjectBuyDetail", sqlParamMap);

		model.addAttribute("data", data);
	}
	
	public void versnList(ModelMap model, RequestParamMap paramMap) {
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.project.selectProjectVersionList", sqlParamMap);

		model.addAttribute("dataList", list);
	}
	
	
	@Transactional
	public MyFrameworkResponseCud versnInsert(ModelMap model, RequestParamMap paramMap) throws Exception {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			SqlResultMap<String, Object> versn = sqlDao.select("mapper.erd.project.selectNewVersn", sqlParamMap);

			sqlParamMap.put("VERSN", versn.get("VERSN"));
			
			Integer result = sqlDao.insert("mapper.erd.project.insertVersnInfo", sqlParamMap);
			
			// sqlDao.update("mapper.erd.project.updateProjectVersn", sqlParamMap);
			
			sqlDao.insert("mapper.erd.project.copyObjectVersnDOMAIN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_ALIAS_NM", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_ATTR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_FAVOR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_INDEX", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_INDEX_COLUMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_MEMO", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnENTITY_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOLMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOLMN_ATTR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOLMN_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnCOMMON_COLMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnINDX", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnINDX_COLMN", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnINDX_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnRELATION", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnRELATION_ATTR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSEQNC", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSEQNC_SCD", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_ENTITY", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_ENTITY_USR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_FAVOR", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_RELATION", sqlParamMap);
			sqlDao.insert("mapper.erd.project.copyObjectVersnSUBJECT_RELATION_USR", sqlParamMap);
			
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");

		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			myFrameworkResponseCud.put("message", e.getMessage());
			
			throw e;
		}
		return myFrameworkResponseCud;
	}
	
	@Transactional
	public MyFrameworkResponseCud versnUpdate(ModelMap model, RequestParamMap paramMap) throws Exception {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		

		try {
			
			String [] versns = paramMap.getValues("VERSN");
			
			for(int i=0; i<versns.length; i++) {
				sqlParamMap = new SqlParamMap<String, Object>();

				sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
				sqlParamMap.put("VERSN", versns[i]);
				sqlParamMap.put("VERSN_NM", paramMap.getValues("VERSN_NM")[i]);
				sqlParamMap.put("SESSION_USR_UID", paramMap.get("SESSION_USR_UID"));
				
				Integer result = sqlDao.insert("mapper.erd.project.updateVersnNmInfo", sqlParamMap);
			}
			
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");

		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
			myFrameworkResponseCud.put("message", e.getMessage());
			
			throw e;
		}
		return myFrameworkResponseCud;
	}

	
	@Transactional
	public MyFrameworkResponseCud versnDelete(ModelMap model, RequestParamMap paramMap) throws Exception {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());		

		try {
			
			Integer result = sqlDao.delete("mapper.erd.project.deleteVersnAll", sqlParamMap);
			
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("삭제되었습니다.");

		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("삭제시 오류가 발생했습니다.");
			myFrameworkResponseCud.put("message", e.getMessage());
			
			throw e;
		}
		return myFrameworkResponseCud;
	}
	
	/**
	 * Import Excel upload
	 * @param model
	 * @param paramMap
	 * @return
	 */
	@Transactional
	public MyFrameworkResponseCud importExcelLayout(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			
			LoginVo loginVo = (LoginVo) req.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);

			paramMap.put("EXCEL_IMPORT_type", "excel");
			// 첨부파일 저장.
			MultipartFileVO multipartFileVO = multipartFileHandler.getMultipartFileList(req, loginVo, "EXCEL_IMPORT", sqlParamMap.getString("srYmdhmsSno"), paramMap);
			
			FileProcessVO fileProcessVO = FileProcessVO.builder().percentage(0).build();
			
			req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY, fileProcessVO);
			
			log.info( multipartFileVO.toString() );
			
			sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
			sqlParamMap.put("ERD_ACT_BEFORE_IMPORT", paramMap.get("ERD_ACT_BEFORE_IMPORT"));
			// 이전 IMPORT자료 삭제
			sqlDao.insert("mapper.erd.entity.deleteDdTableLayout", sqlParamMap);
			// 기존 erd 처리
			if( "REPLACE".equals(paramMap.get("ERD_ACT_BEFORE_IMPORT"))) {
				SqlResultMap<String, Object> verion = sqlDao.select("mapper.erd.entity.selectBackupVersion", sqlParamMap);
				sqlParamMap.put("BACKUP_VERSION", verion.getString("BACKUP_VERSN"));
				sqlParamMap.put("SESSION_VERSN", 1);
				sqlParamMap.put("SESSION_USR_UID", loginVo.getUsrUid());
				
				sqlDao.insert("mapper.erd.entity.updateERDVersionBeforImport", sqlParamMap);
			}
			
			int result = 0;
			

			
			for( HashMap<String, Object> addedFile : multipartFileVO.getAddedFileList()) {
				String filePath = addedFile.get("FILE_PATH")+"/"+addedFile.get("SAVED_FILE_NM");
				Workbook workbook = ExcelUtil.getWorkBook(filePath);
				
				if( workbook == null ) {
					myFrameworkResponseCud.setSuccess(false);
					myFrameworkResponseCud.setErrorMessage("EXCEL파일이 아닙니다.");
				}
				Sheet sheet = ExcelUtil.getSheet(workbook, 0);
				
				int rows=sheet.getPhysicalNumberOfRows();
				
				int rowindex=1;
				
				if( StringUtils.isNotEmpty(paramMap.get("START_ROW_NUM"))) {
					int _rowindex = Integer.parseInt(paramMap.get("START_ROW_NUM"));
					
					rowindex = Math.max(0, _rowindex-1);
				}
						
				for(;rowindex<rows;rowindex++){
					Row row=ExcelUtil.getRow(sheet, rowindex);
					
					if(row !=null){
						sqlParamMap = new SqlParamMap<String, Object>();
						
						sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
						sqlParamMap.put("SESSION_VERSN", 1);
						sqlParamMap.put("ERD_ACT_BEFORE_IMPORT", paramMap.get("ERD_ACT_BEFORE_IMPORT"));
						sqlParamMap.put("ENTITY_TCD", ExcelUtil.getCellValue(sheet, rowindex, 0 ));
						sqlParamMap.put("ENTITY_NM", ExcelUtil.getCellValue(sheet, rowindex, 1 ));
						sqlParamMap.put("TABL_NM", ExcelUtil.getCellValue(sheet, rowindex, 2 ));
						sqlParamMap.put("SEQ",  Double.parseDouble(ExcelUtil.getCellValue(sheet, rowindex, 3 ))*10  +  ("Y".equals(ExcelUtil.getCellValue(sheet, rowindex, 7 )) ? 100 : 300) );
						sqlParamMap.put("COLMN_NM", ExcelUtil.getCellValue(sheet, rowindex, 4 ));
						sqlParamMap.put("ATTR_NM", ExcelUtil.getCellValue(sheet, rowindex, 5 ));
						sqlParamMap.put("DATA_TYPE", ExcelUtil.getCellValue(sheet, rowindex, 6 ));
						sqlParamMap.put("PK_YN", ExcelUtil.getCellValue(sheet, rowindex, 7 ));
						sqlParamMap.put("NOTNULL_YN", ExcelUtil.getCellValue(sheet, rowindex, 8));
						sqlParamMap.put("FK_ENTITY_NM", ExcelUtil.getCellValue(sheet, rowindex, 9));
						sqlParamMap.put("FK_COLMN_NM", ExcelUtil.getCellValue(sheet, rowindex, 10));
						sqlParamMap.put("COLMN_DESC", ExcelUtil.getCellValue(sheet, rowindex, 11));
						sqlParamMap.put("DEFAULT_VAL", ExcelUtil.getCellValue(sheet, rowindex, 12));

						result += sqlDao.insert("mapper.erd.entity.insertDdTableLayout_excelImport", sqlParamMap);
					
						if( rowindex%50==0 && Math.round(100*rowindex/rows) <= 90) {
							fileProcessVO.setPercentage( Math.round(100*rowindex/rows) );
							
							req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY, fileProcessVO);
						}
					}
				}
				
				workbook.close();
				
				File file = new File(filePath);
				if( file.exists()) {
					file.deleteOnExit();
				}
			}
			
			fileProcessVO.setPercentage( 92 );
			
			sqlParamMap = new SqlParamMap<String, Object>();
			String log_id = RandomStringUtils.random(10, true, true);
			
			sqlParamMap.put("LOG_ID", log_id);
			sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
			sqlParamMap.put("SESSION_VERSN", 1);
			sqlParamMap.put("ERD_ACT_BEFORE_IMPORT", paramMap.get("ERD_ACT_BEFORE_IMPORT"));
			sqlDao.insert("mapper.erd.entity.insertDdTableLayout_Entity", sqlParamMap);
			fileProcessVO.setPercentage( 93 );
			sqlDao.insert("mapper.erd.entity.updateDdTableLayout_EntityId", sqlParamMap);
			fileProcessVO.setPercentage( 94 );
			sqlDao.insert("mapper.erd.entity.updateDdTableLayout_ForeignKeyEntityId", sqlParamMap);
			fileProcessVO.setPercentage( 95 );
			sqlDao.insert("mapper.erd.entity.updateDdTableLayout_ForeignKeyColumnId", sqlParamMap);
			fileProcessVO.setPercentage( 96 );
			
			sqlDao.insert("mapper.erd.entity.insertEntityWhichImported", sqlParamMap);
			sqlDao.insert("mapper.erd.entity.insertEntityScdWhichImported", sqlParamMap);
			fileProcessVO.setPercentage( 97 );
			sqlDao.insert("mapper.erd.entity.insertColumnWhichImported", sqlParamMap);
			sqlDao.insert("mapper.erd.entity.insertColumnScdWhichImported", sqlParamMap);
			fileProcessVO.setPercentage( 98 );
			sqlDao.insert("mapper.erd.entity.insertRelationWhichImported", sqlParamMap);
			fileProcessVO.setPercentage( 99 );

			sqlParamMap.put("TRT_USR_UID", loginVo.getUsrUid()); 
			
			// 변경 로그 반영
			sqlDao.insert("mapper.erd.project.projectChgLog", sqlParamMap);

			fileProcessVO.setPercentage( 100 );
			
			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
			loginVo.setVersion("1");
			req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY, loginVo);
		} catch(Exception e) {
			e.printStackTrace();
			
			FileProcessVO fileProcessVO = FileProcessVO.builder().percentage(-1).build();
			req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY, fileProcessVO);
			
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	/**
	 * Import Excel upload
	 * @param model
	 * @param paramMap
	 * @return
	 */
	@Transactional
	public MyFrameworkResponseCud importExcelCompare(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		try {
			
			LoginVo loginVo = (LoginVo) req.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);

			paramMap.put("EXCEL_IMPORT_type", "excel");
			// 첨부파일 저장.
			MultipartFileVO multipartFileVO = multipartFileHandler.getMultipartFileList(req, loginVo, "EXCEL_IMPORT", sqlParamMap.getString("srYmdhmsSno"), paramMap);
			
			FileProcessVO fileProcessVO = FileProcessVO.builder().percentage(0).build();
			
			req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY, fileProcessVO);
			
			log.info( multipartFileVO.toString() );
			
			sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
			sqlParamMap.put("ERD_ACT_BEFORE_IMPORT", paramMap.get("ERD_ACT_BEFORE_IMPORT"));
			// 이전 IMPORT자료 삭제
			sqlDao.insert("mapper.erd.entity.deleteDdTableLayout", sqlParamMap);
			
			int result = 0;
			
			for( HashMap<String, Object> addedFile : multipartFileVO.getAddedFileList()) {
				String filePath = addedFile.get("FILE_PATH")+"/"+addedFile.get("SAVED_FILE_NM");
				Workbook workbook = ExcelUtil.getWorkBook(filePath);
				
				if( workbook == null ) {
					myFrameworkResponseCud.setSuccess(false);
					myFrameworkResponseCud.setErrorMessage("EXCEL파일이 아닙니다.");
				}
				Sheet sheet = ExcelUtil.getSheet(workbook, 0);
				
				int rows=sheet.getPhysicalNumberOfRows();
				
				int rowindex=1;
				
				if( StringUtils.isNotEmpty(paramMap.get("START_ROW_NUM"))) {
					int _rowindex = Integer.parseInt(paramMap.get("START_ROW_NUM"));
					
					rowindex = Math.max(0, _rowindex-1);
				}
						
				for(;rowindex<rows;rowindex++){
					Row row=ExcelUtil.getRow(sheet, rowindex);
					
					if(row !=null){
						sqlParamMap = new SqlParamMap<String, Object>();
						
						sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
						sqlParamMap.put("SESSION_VERSN", 1);
						sqlParamMap.put("ERD_ACT_BEFORE_IMPORT", paramMap.get("ERD_ACT_BEFORE_IMPORT"));
						sqlParamMap.put("ENTITY_TCD", ExcelUtil.getCellValue(sheet, rowindex, 0 ));
						sqlParamMap.put("ENTITY_NM", ExcelUtil.getCellValue(sheet, rowindex, 1 ));
						sqlParamMap.put("TABL_NM", ExcelUtil.getCellValue(sheet, rowindex, 2 ));
						sqlParamMap.put("SEQ",  Double.parseDouble(ExcelUtil.getCellValue(sheet, rowindex, 3 ))*10  +  ("Y".equals(ExcelUtil.getCellValue(sheet, rowindex, 7 )) ? 100 : 300) );
						sqlParamMap.put("COLMN_NM", ExcelUtil.getCellValue(sheet, rowindex, 4 ));
						sqlParamMap.put("ATTR_NM", ExcelUtil.getCellValue(sheet, rowindex, 5 ));
						sqlParamMap.put("DATA_TYPE", ExcelUtil.getCellValue(sheet, rowindex, 6 ));
						sqlParamMap.put("PK_YN", ExcelUtil.getCellValue(sheet, rowindex, 7 ));
						sqlParamMap.put("NOTNULL_YN", ExcelUtil.getCellValue(sheet, rowindex, 8));
						sqlParamMap.put("FK_ENTITY_NM", ExcelUtil.getCellValue(sheet, rowindex, 9));
						sqlParamMap.put("FK_COLMN_NM", ExcelUtil.getCellValue(sheet, rowindex, 10));
						sqlParamMap.put("COLMN_DESC", ExcelUtil.getCellValue(sheet, rowindex, 11));
						sqlParamMap.put("DEFAULT_VAL", ExcelUtil.getCellValue(sheet, rowindex, 12));

						result += sqlDao.insert("mapper.erd.entity.insertDdTableLayout_excelImport", sqlParamMap);
					
						if( rowindex%50==0 && Math.round(100*rowindex/rows) <= 90) {
							fileProcessVO.setPercentage( Math.round(100*rowindex/rows) );
							
							req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY, fileProcessVO);
						}
					}
				}
				
				workbook.close();
				
				File file = new File(filePath);
				if( file.exists()) {
					file.deleteOnExit();
				}
			}
			
			fileProcessVO.setPercentage( 95 );
			
			sqlParamMap = new SqlParamMap<String, Object>();
			String log_id = RandomStringUtils.random(10, true, true);
			
			sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
			sqlParamMap.put("SESSION_VERSN", 1);
			sqlParamMap.put("ERD_ACT_BEFORE_IMPORT", paramMap.get("ERD_ACT_BEFORE_IMPORT"));
			sqlDao.insert("mapper.erd.entity.insertDdTableLayout_Entity", sqlParamMap);
			fileProcessVO.setPercentage( 96 );
			sqlDao.insert("mapper.erd.entity.updateDdTableLayout_EntityId", sqlParamMap);
			fileProcessVO.setPercentage( 97 );
			sqlDao.insert("mapper.erd.entity.updateDdTableLayout_ForeignKeyEntityId", sqlParamMap);
			fileProcessVO.setPercentage( 98 );
			sqlDao.insert("mapper.erd.entity.updateDdTableLayout_ForeignKeyColumnId", sqlParamMap);
			fileProcessVO.setPercentage( 99 );
			
			sqlDao.insert("mapper.erd.entity.deleteColumnDBWhichImported", sqlParamMap);
			sqlDao.insert("mapper.erd.entity.insertColumnDBWhichImported", sqlParamMap);

			sqlParamMap.put("TRT_USR_UID", loginVo.getUsrUid()); 

			
			fileProcessVO.setPercentage( 100 );
			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
			loginVo.setVersion("1");
			req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY, loginVo);
		} catch(Exception e) {
			e.printStackTrace();
			
			FileProcessVO fileProcessVO = FileProcessVO.builder().percentage(-1).build();
			req.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_FILE_UPLOAD_KEY, fileProcessVO);
			
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	@Transactional
	public void importCompareList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		MyFrameworkResponseGrid myFrameworkResponseGrid = MyFrameworkResponseGrid.builder().modelMap(model).build();

		// request파라미터 -> sql파라미터 
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());

		if(StringUtils.isNotEmpty(paramMap.get("ENTITY_NMS"))) {
			sqlParamMap.put("ENTITY_NM", paramMap.get("ENTITY_NMS").split(";"));
		}
		
		SqlResultList<SqlResultMap<String, Object>> list = sqlDao.selectList("mapper.erd.entity.selectImportCompareList", sqlParamMap);
	
		myFrameworkResponseGrid.setData(list);
	
	}
}

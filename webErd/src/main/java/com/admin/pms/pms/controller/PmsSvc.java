package com.admin.pms.pms.controller;

import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang3.StringUtils;
import org.apache.poi.openxml4j.util.ZipSecureFile;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.ui.ModelMap;
import org.springframework.web.multipart.MultipartFile;

import com.common.login.vo.LoginVo;
import com.myframework.dao.MyFrameworkSqlDao;
import com.myframework.sql.SqlParamMap;
import com.myframework.sql.SqlResultList;
import com.myframework.sql.SqlResultMap;
import com.myframework.util.ExcelUtil;
import com.myframework.vo.MyFrameworkLoginVO;
import com.myframework.was.file.handler.vo.MultipartFileHandler;
import com.myframework.was.file.handler.vo.MultipartFileVO;
import com.myframework.was.param.RequestParamMap;
import com.myframework.was.response.MyFrameworkResponseCud;
import com.myframework.was.response.MyFrameworkResponseData;

import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;

@Service("pmsSvc")
@Slf4j
public class PmsSvc {

	@Autowired
	private MyFrameworkSqlDao sqlDao;
	
	@Autowired
	private MultipartFileHandler multipartFileHandler;

	
	public void dataHolidays(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
	
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultList<SqlResultMap<String, Object>> holidays = sqlDao.selectList("mapper.pms.pms.selectHoliday", sqlParamMap);

		myFrameworkResponseData.put("holiday", holidays);
	}

	public void dataStepNm(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
	
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultList<SqlResultMap<String, Object>> stepNmList = sqlDao.selectList("mapper.pms.pms.selectStepNmList", sqlParamMap);
		
		myFrameworkResponseData.put("stepNm", stepNmList);
	}
	
	public void dataProject(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
	
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultMap<String, Object> projectInfo = sqlDao.select("mapper.pms.pms.selectProjectInfo", sqlParamMap);
		
		List<SqlResultMap<String, Object>> eventDays = sqlDao.selectList("mapper.pms.pms.selectProjectEventList", sqlParamMap);
		
		
		myFrameworkResponseData.put("projectInfo", projectInfo);
		myFrameworkResponseData.put("eventDays", eventDays);
	}

	public void dataDevelopers(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
	
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultList<SqlResultMap<String, Object>> developers = sqlDao.selectList("mapper.pms.pms.selectDevelopersList", sqlParamMap);
		
		
		myFrameworkResponseData.put("developers", developers);
	}

	public void dataMenus(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
	
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultList<SqlResultMap<String, Object>> menus = sqlDao.selectList("mapper.pms.pms.selectProjectMenu", sqlParamMap);
		
		
		myFrameworkResponseData.put("menus", menus);
	}
	
	public void dataTodos(ModelMap model, RequestParamMap paramMap) {
		MyFrameworkResponseData myFrameworkResponseData = MyFrameworkResponseData.builder().modelMap(model).build();
	
		SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
		sqlParamMap.putAll(paramMap.getMap());
		
		SqlResultList<SqlResultMap<String, Object>> todos = sqlDao.selectList("mapper.pms.pms.selectTodo", sqlParamMap);
		
		
		myFrameworkResponseData.put("todos", todos);
	}
		
	@Transactional
	public MyFrameworkResponseCud saveProject(ModelMap model, RequestParamMap paramMap) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		try {
			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
			sqlParamMap.putAll(paramMap.getMap());
						
			int result = sqlDao.update("mapper.pms.pms.saveProject", sqlParamMap);
			
			List<Map<String, Object>> eventDays =   paramMap.getList("eventDays");
			
			for( Map<String, Object> eventDay : eventDays ) {
				
				sqlParamMap = new SqlParamMap<String, Object>();
				sqlParamMap.putAll(eventDay);
				sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
				sqlParamMap.put("SESSION_USR_UID", paramMap.get("SESSION_USR_UID"));
				
				String rowStatus = null;
				
				if( eventDay.get("ROW_STATUS") != null ) {
					rowStatus = eventDay.get("ROW_STATUS").toString();
				}
				log.info("rowStatus {} ", rowStatus);
				if(rowStatus==null || "".equals(rowStatus)) {
					continue;
				}
				if("deleted".equals(rowStatus)) {
					result += sqlDao.update("mapper.pms.pms.deleteProjectEvent", sqlParamMap);
				} else {
					if( StringUtils.isNotEmpty(rowStatus)) {
						if( "inserted".equals(rowStatus)) {
							SqlResultMap<String, Object> uid = sqlDao.select("mapper.pms.pms.selectUid", sqlParamMap);
							
							sqlParamMap.put("EVENT_UID", uid.get("USR_UID"));
						}
						
						result += sqlDao.update("mapper.pms.pms.saveProjectEvent", sqlParamMap);
					}
				}
			}
			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}

	@Transactional
	public MyFrameworkResponseCud saveProjectEditMode(ModelMap model, RequestParamMap paramMap) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		try {
			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
			sqlParamMap.putAll(paramMap.getMap());
						
			int result = sqlDao.update("mapper.pms.pms.saveProjectEditMode", sqlParamMap);
			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	
	@Transactional
	public MyFrameworkResponseCud saveDeveloper(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		

		try {
			List<Map<String, Object>> developers =  paramMap.getList("developers");

			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
			
			int result = 0;
			
			for( Map<String, Object> developer : developers ) {
				String rowStatus = null;
				if( developer.get("ROW_STATUS") != null ) {
					rowStatus = developer.get("ROW_STATUS").toString();
				}
				
				sqlParamMap = new SqlParamMap<String, Object>();
				sqlParamMap.putAll(developer);
				sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
				
				if("deleted".equals(rowStatus)) {
					sqlDao.update("mapper.pms.pms.deleteProjectDeveloper", sqlParamMap);
				} else if("inserted".equals(rowStatus) || "updated".equals(rowStatus)) {
					if("inserted".equals(rowStatus)) {
						SqlResultMap<String, Object> uid = null;
						
						uid = sqlDao.select("mapper.pms.pms.selectUserByLoginId", sqlParamMap);
						
						log.info( "{}", uid );
						log.info( "StringUtils.isEmpty(uid.getString(USR_UID)) : {}", StringUtils.isEmpty(uid.getString("USR_UID")) );
						
						if( uid == null || StringUtils.isEmpty(uid.getString("USR_UID"))) {
							uid = sqlDao.select("mapper.pms.pms.selectUid", sqlParamMap);
						} 
	
						sqlParamMap.put("USR_UID", uid.get("USR_UID"));
					}	
					result = sqlDao.update("mapper.pms.pms.saveUser", sqlParamMap);
					
					sqlDao.update("mapper.pms.pms.saveProjectDeveloper", sqlParamMap);
				}
			}
			
			LoginVo loginVo = (LoginVo) req.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);

			paramMap.put("DEVELOPER_type", "excel");
			MultipartFileVO multipartFileVO = multipartFileHandler.getMultipartFileList(req, loginVo, "DEVELOPER", "random", paramMap);

			ZipSecureFile.setMinInflateRatio(0);

			if( multipartFileVO.getAddedFileList()!=null && multipartFileVO.getAddedFileList().size() > 0) {
				for( HashMap<String, Object> addedFile : multipartFileVO.getAddedFileList()) {
					String filePath = addedFile.get("FILE_PATH")+"/"+addedFile.get("SAVED_FILE_NM");

					Workbook workbook = ExcelUtil.getWorkBook(filePath);

					Sheet sheet = ExcelUtil.getSheet(workbook, 0);
					
					int rows=sheet.getPhysicalNumberOfRows();
					
					sqlParamMap = new SqlParamMap<String, Object>();
					
					for(int rowindex=1; rowindex<rows; rowindex++){
						sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
						sqlParamMap.put("USR_NM", ExcelUtil.getCellValue(sheet, rowindex, 0 ));
						sqlParamMap.put("EMAIL", ExcelUtil.getCellValue(sheet, rowindex, 1 ));
						
						if("관리자".equals(ExcelUtil.getCellValue(sheet, rowindex, 2 )) ) {
							sqlParamMap.put("AUTH_CD", "MANAGER");
						} else {
							sqlParamMap.put("AUTH_CD", "DEVELOPER");
						}
						
						if("미사용".equals(ExcelUtil.getCellValue(sheet, rowindex, 3 )) ) {
							sqlParamMap.put("USE_YN", "N");
						} else {
							sqlParamMap.put("USE_YN", "Y");
						}
						
						sqlParamMap.put("SESSION_USR_UID", loginVo.getUsrUid());
						
						SqlResultMap<String, Object> uid = sqlDao.select("mapper.pms.pms.selectUserByLoginId", sqlParamMap);

						if( uid == null || StringUtils.isEmpty(uid.getString("USR_UID"))) {
							uid = sqlDao.select("mapper.pms.pms.selectUid", sqlParamMap);
						} 

						sqlParamMap.put("USR_UID", uid.get("USR_UID"));
						
						result = sqlDao.update("mapper.pms.pms.saveUser", sqlParamMap);
						
						sqlDao.update("mapper.pms.pms.saveProjectDeveloper", sqlParamMap);						
					}
					workbook.close();
					
					File file = new File(filePath);
					if( file.exists()) {
						file.deleteOnExit();
					}
				}
			}

			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	
	@Transactional
	public MyFrameworkResponseCud uploadMenus(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		try {

			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();

			LoginVo loginVo = (LoginVo) req.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);
			
			// 이전 업로드 모두 삭제 후 재등록일 경우.
			if( "Y".equals(paramMap.get("DELETE_ALL"))) {
				sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());

				sqlDao.update("mapper.pms.pms.deleteProjectMenuAll", sqlParamMap);
			}
			int result = 0;

			paramMap.put("MENU_type", "excel");
			MultipartFileVO multipartFileVO = multipartFileHandler.getMultipartFileList(req, loginVo, "MENU", "random", paramMap);

			ZipSecureFile.setMinInflateRatio(0);
			
			if( multipartFileVO.getAddedFileList()!=null && multipartFileVO.getAddedFileList().size() > 0) {
				for( HashMap<String, Object> addedFile : multipartFileVO.getAddedFileList()) {
					String filePath = addedFile.get("FILE_PATH")+"/"+addedFile.get("SAVED_FILE_NM");

					Workbook workbook = ExcelUtil.getWorkBook(filePath);

					Sheet sheet = ExcelUtil.getSheet(workbook, 0);
					
					int rows=sheet.getPhysicalNumberOfRows();
					
					sqlParamMap = new SqlParamMap<String, Object>();
					
					for(int rowindex=1; rowindex<rows; rowindex++){
						sqlParamMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
						sqlParamMap.put("STEP_NM", ExcelUtil.getCellValue(sheet, rowindex, 0 ));
						log.info("{} / 0 / {}", rowindex, ExcelUtil.getCellValue(sheet, rowindex, 0 ));
						/*
						sqlParamMap.put("MENU1_ID", ExcelUtil.getCellValue(sheet, rowindex, 1 ));
						sqlParamMap.put("MENU1_NM", ExcelUtil.getCellValue(sheet, rowindex, 2 ));
						sqlParamMap.put("MENU2_ID", ExcelUtil.getCellValue(sheet, rowindex, 3 ));
						sqlParamMap.put("MENU2_NM", ExcelUtil.getCellValue(sheet, rowindex, 4 ));
						sqlParamMap.put("MENU_ID", ExcelUtil.getCellValue(sheet, rowindex, 5 ));
						
						sqlParamMap.put("MENU3_NM", ExcelUtil.getCellValue(sheet, rowindex, 6 ));
						*/
						sqlParamMap.put("MENU_ID", ExcelUtil.getCellValue(sheet, rowindex, 1 ));
						log.info("{} / 1 / {}", rowindex, ExcelUtil.getCellValue(sheet, rowindex, 1 ));
						sqlParamMap.put("MENU_NM", ExcelUtil.getCellValue(sheet, rowindex, 2 ));
						sqlParamMap.put("UP_MENU_ID", ExcelUtil.getCellValue(sheet, rowindex, 3 ));
						sqlParamMap.put("DIFF_LEVEL", ExcelUtil.getCellValue(sheet, rowindex, 4 ));
						sqlParamMap.put("PRIOR_LEVEL", ExcelUtil.getCellValue(sheet, rowindex, 5 ));
						sqlParamMap.put("REQ_DAY_CNT", ExcelUtil.getCellValue(sheet, rowindex, 6 ).replaceAll("[^0-9]", ""));
						sqlParamMap.put("USR_NM", ExcelUtil.getCellValue(sheet, rowindex, 7 ));

						String planStartDt = ExcelUtil.getCellValue(sheet, rowindex, 8 ).replaceAll(" \\-", "");
						String planStartYmd = null;
						String planStartHalfYn = "N";
						String planEndDt = ExcelUtil.getCellValue(sheet, rowindex, 9 ).replaceAll(" \\-", "");
						String planEndYmd = null;
						String planEndHalfYn = "N";
						
						if( StringUtils.isNotEmpty(planStartDt) && planStartDt.length() >= 8 ) {
							planStartYmd = planStartDt.substring(0, 8);
							if( planStartDt.length() > 8 ) {
								planStartHalfYn = "Y";
							}	
						}

						if( StringUtils.isNotEmpty(planEndDt) && planEndDt.length() >= 8 ) {
							planEndYmd = planEndDt.substring(0, 8);
							if( planEndDt.length() > 8 ) {
								planEndHalfYn = "Y";
							}	
						}
						
						sqlParamMap.put("PLAN_START_YMD", planStartYmd );
						sqlParamMap.put("PLAN_START_HALF_YN", planStartHalfYn );
						sqlParamMap.put("PLAN_END_YMD", planEndYmd );
						sqlParamMap.put("PLAN_END_HALF_YN", planEndHalfYn );

						String actualStartDt = ExcelUtil.getCellValue(sheet, rowindex, 10 ).replaceAll("[^0-9]", "");
						String actualStartYmd = null;
						String actualStartHalfYn = "N";
						
						String actualEndDt = ExcelUtil.getCellValue(sheet, rowindex, 11 ).replaceAll("[^0-9]", "");
						String actualEndYmd = null;
						String actualEndHalfYn = "N";

						if( StringUtils.isNotEmpty(actualStartDt) && actualStartDt.length() >= 8 ) {
							actualStartYmd = actualStartDt.substring(0, 8);
							if( actualStartDt.length() > 8 ) {
								actualStartHalfYn = "Y";
							}	
						}
						
						if( StringUtils.isNotEmpty(actualEndDt) && actualEndDt.length() >= 8 ) {
							actualEndYmd = actualEndDt.substring(0, 8);
							if( actualEndDt.length() > 8 ) {
								actualEndHalfYn = "Y";
							}	
						}						
						sqlParamMap.put("ACTUAL_START_YMD", actualStartYmd );
						sqlParamMap.put("ACTUAL_START_HALF_YN", actualStartHalfYn );
						sqlParamMap.put("ACTUAL_END_YMD", actualEndYmd );
						sqlParamMap.put("ACTUAL_END_HALF_YN", actualEndHalfYn );

						// log.info(" {}, {}, {}, {}", planStartDt, planEndDt, actualStartDt, actualEndDt );
						
						String statusNm = null;
						statusNm = ExcelUtil.getCellValue(sheet, rowindex, 12 );
						if( "진행중".equals(statusNm)) {
							statusNm = "진행중";
						} else if( "테스트중".equals(statusNm)) {
							statusNm = "테스트중";
						} else if( "완료".equals(statusNm)) {
							statusNm = "완료";
						} else {
							statusNm = "시작전";
						}
						
						sqlParamMap.put("STATUS_NM", statusNm );
						sqlParamMap.put("MEMO", ExcelUtil.getCellValue(sheet, rowindex, 13 ) );
						if( "D".equals( ExcelUtil.getCellValue(sheet, rowindex, 14 ))
								|| "삭제".equals( ExcelUtil.getCellValue(sheet, rowindex, 14 ))) {
							sqlParamMap.put("DEL_YN", "Y" );
						} else {
							sqlParamMap.put("DEL_YN", "N" );
						}
						sqlParamMap.put("SESSION_USR_UID", loginVo.getUsrUid() );
						
						log.info("{}", sqlParamMap);
						sqlDao.update("mapper.pms.pms.saveUploadProjectMenu", sqlParamMap);						
					}
					workbook.close();
					
					File file = new File(filePath);
					if( file.exists()) {
						file.deleteOnExit();
					}
				}
			}

			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}
	
	@Transactional
	public MyFrameworkResponseCud saveMenu(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		try {

			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
			sqlParamMap.putAll(paramMap.getMap());
			
			int result = sqlDao.update("mapper.pms.pms.saveProjectMenu", sqlParamMap);						
			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}	
	
	@Transactional
	public MyFrameworkResponseCud deleteMenu(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		try {

			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
			sqlParamMap.putAll(paramMap.getMap());
			
			int result = sqlDao.update("mapper.pms.pms.deleteProjectMenu", sqlParamMap);						
			
			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}	
	
	@Transactional
	public MyFrameworkResponseCud saveTodo(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		try {
			List<Map<String, Object>> todos =  paramMap.getList("todos");

			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
			
			int result = 0;

			for( Map<String, Object> todo : todos ) {
				sqlParamMap = new SqlParamMap<String, Object>();
				sqlParamMap.putAll(todo);
				sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
				sqlParamMap.put("SESSION_USR_UID", paramMap.get("SESSION_USR_UID"));
				
				String rowStatus = null;
				
				if( todo.get("ROW_STATUS") != null ) {
					rowStatus = todo.get("ROW_STATUS").toString();
				}
					
				if("deleted".equals(rowStatus)) {
					sqlParamMap.put("DEL_YN", "Y");
				} else {
					if( "inserted".equals(rowStatus)) {
						SqlResultMap<String, Object> uid = sqlDao.select("mapper.pms.pms.selectUid", sqlParamMap);
						
						sqlParamMap.put("TODO_UID", uid.get("USR_UID"));
					}
					sqlParamMap.put("DEL_YN", "N");
				}
				result += sqlDao.update("mapper.pms.pms.saveTodo", sqlParamMap);

			}
			
			SqlResultMap<String, Object> todoCnt = sqlDao.select("mapper.pms.pms.selectTodoCount", sqlParamMap);
			
			// 남은 TODO건..
			myFrameworkResponseCud.setCudCount(todoCnt.getInt("CNT"));
			
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
			myFrameworkResponseCud.put("STEP_NM", sqlParamMap.getString("STEP_NM"));
			myFrameworkResponseCud.put("MENU_ID", sqlParamMap.getString("MENU_ID"));
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}	
	
	@Transactional
	public MyFrameworkResponseCud saveHoliday(ModelMap model, RequestParamMap paramMap, HttpServletRequest req) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = MyFrameworkResponseCud.builder().modelMap(model).build();
		
		try {
			List<Map<String, Object>> holidays =  paramMap.getList("holidays");

			SqlParamMap<String, Object> sqlParamMap = new SqlParamMap<String, Object>();
			
			int result = 0;
			
			List<String> holidayList = new ArrayList<String>();
			
			for( Map<String, Object> holiday : holidays ) {
				
				sqlParamMap = new SqlParamMap<String, Object>();
				sqlParamMap.putAll(holiday);
				sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
				sqlParamMap.put("SESSION_USR_UID", paramMap.get("SESSION_USR_UID"));
				
				String rowStatus = null;
				
				if( holiday.get("ROW_STATUS") != null ) {
					rowStatus = holiday.get("ROW_STATUS").toString();
				}
				log.info("rowStatus {} ", rowStatus);
				if(rowStatus==null || "".equals(rowStatus)) {
					continue;
				}
				if("deleted".equals(rowStatus)) {
					sqlParamMap.put("DEL_YN", "Y");
					if( String.valueOf( holiday.get("HOLIDAY_UID")).startsWith("CMN")) {
						result += sqlDao.update("mapper.pms.pms.saveProjectHoliday", sqlParamMap);
					} else {
						result += sqlDao.update("mapper.pms.pms.deleteProjectHoliday", sqlParamMap);
					}
				} else {
					if( StringUtils.isNotEmpty(rowStatus)) {
						result += sqlDao.update("mapper.pms.pms.saveProjectHoliday", sqlParamMap);
					}
					
					if( String.valueOf( holiday.get("HOLIDAY_UID")).startsWith("PJT")
						&& StringUtils.isNotEmpty(String.valueOf( holiday.get("ORI_HOLIDAY_YMD")))
						&& !String.valueOf( holiday.get("ORI_HOLIDAY_YMD")).equals(String.valueOf( holiday.get("HOLIDAY_YMD")).replaceAll("[^0-9]", "")) ) {
						
						sqlParamMap = new SqlParamMap<String, Object>();

						sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
						sqlParamMap.put("HOLIDAY_YMD", holiday.get("ORI_HOLIDAY_YMD"));
						
						result += sqlDao.update("mapper.pms.pms.deleteProjectHoliday", sqlParamMap);
					}
				}

				holidayList.add(holiday.get("HOLIDAY_YMD").toString().replaceAll("[^0-9]", ""));
			}
			sqlParamMap = new SqlParamMap<String, Object>();
			sqlParamMap.put("SESSION_PROJECT_ID", paramMap.get("SESSION_PROJECT_ID"));
			sqlParamMap.put("SESSION_USR_UID", paramMap.get("SESSION_USR_UID"));
			sqlParamMap.put("HOLIDAYS", holidayList);
			sqlDao.update("mapper.pms.pms.updateProjectWorkDayCnt", sqlParamMap);
			sqlDao.update("mapper.pms.pms.updateDeveloperWorkDayCnt", sqlParamMap);

			myFrameworkResponseCud.setCudCount(result);
			myFrameworkResponseCud.setSuccess(true);
			myFrameworkResponseCud.setMessage("저장되었습니다.");
		} catch(Exception e) {
			e.printStackTrace();
			myFrameworkResponseCud.setSuccess(false);
			myFrameworkResponseCud.setErrorMessage("저장시 오류가 발생했습니다.");
		}
		return myFrameworkResponseCud;
	}	
}

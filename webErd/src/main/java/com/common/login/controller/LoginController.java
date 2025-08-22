package com.common.login.controller;

import jakarta.annotation.Resource;

import org.apache.commons.lang3.StringUtils;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.support.SessionStatus;

import com.admin.erd.project.service.ProjectSvc;
import com.common.login.service.LoginService;
import com.common.login.vo.LoginVo;
import com.myframework.sql.SqlResultMap;
import com.myframework.vo.MyFrameworkLoginVO;
import com.myframework.was.param.RequestParamMap;
import com.myframework.was.response.MyFrameworkResponseData;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;

@Controller
@Slf4j
public class LoginController {

	@Resource(name = "loginService")
	private LoginService loginService;

	@Resource(name = "projectSvc")
	private ProjectSvc projectSvc;

	@RequestMapping(value="/")
	public String index(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		
		return "index";
	}
	
	/**
	 * 로그인 페이지로 이동
	 * @param model
	 * @param paramMap
	 * @return
	 */
	@RequestMapping(value={"/erd/erd.do", "/erd.do"})
	public String erd(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		LoginVo loginVo = (LoginVo) request.getSession().getAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY);
		
		log.info("LoginVo : {} " , loginVo);
		
		if( loginVo == null ) {
			loginVo = new LoginVo();
			
			log.info("loginVo.getProjectId() : {} " , loginVo.getProjectId());
			
			if( StringUtils.isEmpty(loginVo.getProjectId())) {
				loginVo.setProjectId("DEFAULT-PROJECT");
				loginVo.setProjectNm("제목없음");
				loginVo.setVersion("1.0");
				loginVo.setUsrNm("Guest");
				loginVo.setUsrUid("GUEST");
				loginVo.setEntityDisplayDaycnt("7");
				loginVo.setColumnDisplayDaycnt("7");
				loginVo.setAuth("MODELER"); // MANAGER > MODELER > VIEWER
				loginVo.setDbase("MariaDB");
				loginVo.setProjectSettingYn("Y");
			}
			
			request.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY, loginVo);
		}

		if( "Y".equals(request.getParameter("CURRENT_ERD_YN"))) {
			loginVo.setCurrentErdYn("Y");
		} else {
			loginVo.setCurrentErdYn("N");
		}
		
		if( StringUtils.isNotEmpty(paramMap.get("PROJECT_ID"))) {
			MyFrameworkResponseData myFrameworkResponseData = projectSvc.projectDetail(model, paramMap);
			
			SqlResultMap<String, Object> detail = (SqlResultMap<String, Object>) myFrameworkResponseData.getModelMap().get("detail");
			
			loginVo.setProjectId(detail.getString("PROJECT_ID"));
			loginVo.setProjectNm(detail.getString("PROJECT_NM"));
			loginVo.setVersion(detail.getString("VERSN"));
			loginVo.setDbase(detail.getString("DBASE"));

			loginVo.setEntityDisplayDaycnt(detail.getString("ENTITY_DISPLAY_DAYCNT"));
			loginVo.setColumnDisplayDaycnt(detail.getString("COLMN_DISPLAY_DAYCNT"));
			loginVo.setAuth(detail.getString("AUTH_CD")); // MANAGER > MODELER > VIEWER
			
			loginVo.setProjectSettingYn(detail.getString("PROJECT_SETTING_YN"));
			
			if( StringUtils.isNotEmpty(paramMap.get("NEW_VERSN")) ) {
				loginVo.setVersion(paramMap.get("NEW_VERSN"));
			}
			
			projectSvc.updateUserProject(model, paramMap);
			
			request.getSession().setAttribute(MyFrameworkLoginVO.MY_FRAMEWORK_LOGIN_SESSION_KEY, loginVo);
		}
		
		paramMap.put("SESSION_PROJECT_ID", loginVo.getProjectId());
		paramMap.put("SESSION_CURRENT_ERD_YN", loginVo.getCurrentErdYn());
		
		projectSvc.selectProjectCdList(model, paramMap);
		return "erd/erd";
	}
	
	@RequestMapping(value="/erd/query.do")
	public String query(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		
		return "erd/query";
	}
	
	@RequestMapping(value="/erd/request.do")
	public String request(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		
		return "erd/request";
	}
	
	/**
	 * 로그인 페이지로 이동
	 * @param model
	 * @param paramMap
	 * @return
	 */
	@RequestMapping(value="/common/login/loginView.do")
	public String loginView(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
			
		return "common/login/login.loginView";
	}
	
	/**
	 * 로그인 처리
	 */
	@RequestMapping(value="/common/login/login.do")
	public String login(ModelMap model, RequestParamMap paramMap, HttpServletRequest request, HttpServletResponse response, SessionStatus status) {
		
		MyFrameworkResponseData myFrameworkResponseData = loginService.login( model, paramMap, request, status);
		
		return "jsonView";
	}
	

	/**
	 * 로그아웃 처리
	 */
	@RequestMapping(value="/common/login/logout.do")
	public String logout(ModelMap model, RequestParamMap paramMap, HttpServletRequest request, SessionStatus status) {
		
		MyFrameworkResponseData myFrameworkResponseData = loginService.logout( model, paramMap, request, status);
		
		return "jsonView";
	}
	
	/**
	 * [화면] IP등록 팝업 조회.
	 * @param model
	 * @param paramMap
	 * @return
	 */
	@RequestMapping(value="/staff/system/system/user/popupIpView.do")
	public String popupIpView(ModelMap model, RequestParamMap paramMap) {
		
		return "staff/popup/system/user.popupIpView";
	}	
	
}

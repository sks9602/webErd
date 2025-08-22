package com.admin.erd.project.controller;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;

import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;

import com.admin.erd.project.service.ProjectSvc;
import com.myframework.was.param.RequestParamMap;
import com.myframework.was.response.MyFrameworkResponseCud;
import com.myframework.was.response.MyFrameworkResponseData;

import lombok.extern.slf4j.Slf4j;

@Controller
@Slf4j
public class ProjectCtrl {

	@Resource(name = "projectSvc")
	private ProjectSvc projectSvc;
	
	@RequestMapping(value="/dbase/data/list.do")
	public ResponseEntity dbaseList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.dbaseList(model, paramMap);
		
		return ResponseEntity.ok(model.getAttribute("dataList"));
	}

	@RequestMapping(value="/project/data/insert.do")
	public String projectSave(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.projectInsert(model, paramMap, request);
		
		return "jsonView";
	}

	@RequestMapping(value="/project/data/insertByVersn.do")
	public String projectInsertByVersn(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.projectInsertByVersn(model, paramMap, request);
		
		return "jsonView";
	}

	@RequestMapping(value="/project/data/versnChange.do")
	public String versnChange(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.versnChange(model, paramMap, request);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/update.do")
	public String projectUpdate(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.projectUpdate(model, paramMap, request);
		
		return "jsonView";
	}

	@RequestMapping(value="/project/data/list.do")
	public ResponseEntity projectList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectList(model, paramMap);
		
		return ResponseEntity.ok(model.getAttribute("dataList"));
	}

	@RequestMapping(value="/project/data/detail.do")
	public String projectDetail(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseData myFrameworkResponseData = projectSvc.projectDetail(model, paramMap);
		
		return "jsonView";
	}

	@RequestMapping(value="/project/data/subjectList.do")
	public String subjectList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectSubjectList(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/loginUser.do")
	public String projectUser(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectLoingUser(model, paramMap, request);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/apply.do")
	public String projectApply(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.projectApply(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/userList.do")
	public ResponseEntity userList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.userList(model, paramMap);
		
		return ResponseEntity.ok(model.getAttribute("dataList"));
	}

	@RequestMapping(value="/project/data/userStatusSave.do")
	public String userStatusSave(ModelMap model, RequestParamMap paramMap, HttpServletRequest request)  throws Exception {
	
		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.userStatusSave(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/chgLogList.do")
	public String projectChgLogList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectChgLogList(model, paramMap);
		
		return "jsonView";
	}
	
	
	@RequestMapping(value="/project/data/chgAllLogList.do")
	public String projectChgAllLogList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectChgAllLogList(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/snippetList.do")
	public ResponseEntity projectSnippetList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectSnippetList(model, paramMap);
		
		return ResponseEntity.ok(model.getAttribute("dataList"));
	}

	@RequestMapping(value="/project/data/snippetDetail.do")
	public String projectSnippetDetail(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseData myFrameworkResponseData = projectSvc.projectSnippetDetail(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/snippetSave.do")
	public String projectSnippetSave(ModelMap model, RequestParamMap paramMap, HttpServletRequest request)  throws Exception {
	
		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.projectSnippetSave(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/count.do")
	public String damainDetail(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseData myFrameworkResponseData = projectSvc.projectCount(model, paramMap);
		
		return "jsonView";
	}

	@RequestMapping(value="/project/data/buyList.do")
	public ResponseEntity projectBuyList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectBuyList(model, paramMap);
		
		return ResponseEntity.ok(model.getAttribute("dataList"));
	}

	@RequestMapping(value="/project/data/buyDetail.do")
	public String projectBuyDetail(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.projectBuyDetail(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/versnList.do")
	public ResponseEntity versnList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		projectSvc.versnList(model, paramMap);
		
		return ResponseEntity.ok(model.getAttribute("dataList"));
	}
	
	@RequestMapping(value="/project/data/versnInsert.do")
	public String versnInsert(ModelMap model, RequestParamMap paramMap, HttpServletRequest request)  throws Exception {
	
		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.versnInsert(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/data/versnUpdate.do")
	public String versnUpdate(ModelMap model, RequestParamMap paramMap, HttpServletRequest request)  throws Exception {
	
		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.versnUpdate(model, paramMap);
		
		return "jsonView";
	}	

	@RequestMapping(value="/project/data/versnDelete.do")
	public String versnDelete(ModelMap model, RequestParamMap paramMap, HttpServletRequest request)  throws Exception {
	
		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.versnDelete(model, paramMap);
		
		return "jsonView";
	}	
	
	@RequestMapping(value="/project/import/excelLayout.do")
	public String importExcelLayout(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.importExcelLayout(model, paramMap, request);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/project/import/excelCompare.do")
	public String importExceCompare(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		MyFrameworkResponseCud myFrameworkResponseCud = projectSvc.importExcelCompare(model, paramMap, request);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/erd/import/compare.do")
	public String importCompare(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		return "erd/compare";
	}
	
	
	@RequestMapping(value="/erd/import/compareList.do")
	public String importCompareList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		projectSvc.importCompareList(model, paramMap, request);
		
		return "jsonView";
	}
}

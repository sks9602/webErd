package com.admin.pms.pms.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.multipart.MultipartFile;

import com.myframework.was.param.RequestParamMap;
import com.myframework.was.response.MyFrameworkResponseCud;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;

@Controller
@Slf4j
public class PmsController {
	@Resource(name = "pmsSvc")
	private PmsSvc pmsSvc;
	
	@RequestMapping(value="/pms/pms.do")
	public String pms(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/pms";
	}
	
	@RequestMapping(value="/pms/data/holidays.do")
	public String dataHolidays(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		pmsSvc.dataHolidays(model, paramMap);
		
		return "jsonView";
	}

	@RequestMapping(value="/pms/data/stepNm.do")
	public String dataStepNm(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		pmsSvc.dataStepNm(model, paramMap);
		
		return "jsonView";
	}
	
	@RequestMapping(value="/pms/data/projectInfo.do")
	public String dataProject(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		pmsSvc.dataProject(model, paramMap);
		
		return "jsonView";
	}

	@RequestMapping(value="/pms/data/developers.do")
	public String dataDevelopers(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		pmsSvc.dataDevelopers(model, paramMap);
		
		return "jsonView";
	}

	@RequestMapping(value="/pms/data/menus.do")
	public String dataMenus(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		pmsSvc.dataMenus(model, paramMap);
		
		return "jsonView";
	}

	@RequestMapping(value="/pms/data/todos.do")
	public String dataTodos(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {

		pmsSvc.dataTodos(model, paramMap);
		
		return "jsonView";
	}
	
	
	@RequestMapping(value="/pms/popup/project.do")
	public String popupProject(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/popup/project";
	}

	@RequestMapping(value="/pms/popup/developer.do")
	public String popupDeveloper(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/popup/developer";
	}
	
	@RequestMapping(value="/pms/popup/menu.do")
	public String popupMenu(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/popup/menu";
	}
	
	@RequestMapping(value="/pms/popup/menuExcel.do")
	public String popupMenuExcel(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/popup/menuExcel";
	}
	
	@RequestMapping(value="/pms/popup/todo.do")
	public String popupTodo(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/popup/todo";
	}
	
	@RequestMapping(value="/pms/popup/sr.do")
	public String popupSr(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/popup/sr";
	}
	
	@RequestMapping(value="/pms/popup/holiday.do")
	public String popupHoliday(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/popup/holiday";
	}
	
	@RequestMapping(value="/pms/save/project.do")
	public ResponseEntity<Boolean> saveProject(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.saveProject(model, paramMap);
		
		return ResponseEntity.ok(myFrameworkResponseCud.getSuccess());
	}

	@RequestMapping(value="/pms/save/projectEditMode.do")
	public ResponseEntity<Boolean> saveProjectEditMode(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.saveProjectEditMode(model, paramMap);
		
		return ResponseEntity.ok(myFrameworkResponseCud.getSuccess());
	}
	
	@PostMapping(value="/pms/save/developer.do")
	public ResponseEntity<Boolean> saveDeveloper(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.saveDeveloper(model, paramMap, request);
		
		return ResponseEntity.ok(myFrameworkResponseCud.getSuccess());
	}
	
	@PostMapping(value="/pms/upload/menus.do")
	public ResponseEntity<Boolean> uploadMenus(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.uploadMenus(model, paramMap, request);
		
		return ResponseEntity.ok(myFrameworkResponseCud.getSuccess());
	}
	
	@PostMapping(value="/pms/save/menu.do")
	public ResponseEntity<Boolean> saveMenu(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.saveMenu(model, paramMap, request);
		
		return ResponseEntity.ok(myFrameworkResponseCud.getSuccess());
	}

	@PostMapping(value="/pms/delete/menu.do")
	public ResponseEntity<Boolean> deleteMenuPopup(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.deleteMenu(model, paramMap, request);
		
		return ResponseEntity.ok(myFrameworkResponseCud.getSuccess());
	}
	
	@PostMapping(value="/pms/save/todo.do")
	public ResponseEntity<MyFrameworkResponseCud> saveTodo(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.saveTodo(model, paramMap, request);
		
		return ResponseEntity.ok(myFrameworkResponseCud);
	}
	
	@PostMapping(value="/pms/save/holiday.do")
	public ResponseEntity<Boolean> saveHoliday(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		
		MyFrameworkResponseCud myFrameworkResponseCud = pmsSvc.saveHoliday(model, paramMap, request);
		
		return ResponseEntity.ok(myFrameworkResponseCud.getSuccess());
	}
}

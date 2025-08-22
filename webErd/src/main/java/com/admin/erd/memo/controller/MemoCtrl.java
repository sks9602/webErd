package com.admin.erd.memo.controller;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;

import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;

import com.admin.erd.memo.service.MemoSvc;
import com.myframework.was.param.RequestParamMap;

import lombok.extern.slf4j.Slf4j;

@Controller
@Slf4j
public class MemoCtrl {

	@Resource(name = "memoSvc")
	private MemoSvc memoSvc;
	
	@RequestMapping(value="/memo/data/list.do")
	public ResponseEntity dbaseList(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
	
		memoSvc.dataList(model, paramMap);
		
		return ResponseEntity.ok(model.getAttribute("dataList"));
	}

}

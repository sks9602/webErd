package com.admin.pms.pjt.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;

import com.myframework.was.param.RequestParamMap;

import jakarta.servlet.http.HttpServletRequest;
import lombok.extern.slf4j.Slf4j;

@Controller
@Slf4j
public class PjtController {

	@RequestMapping(value="/pms/pjt.do")
	public String pms(ModelMap model, RequestParamMap paramMap, HttpServletRequest request) {
		return "pms/pjt";
	}
}

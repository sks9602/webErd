package com.admin.pms.pms.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;

import com.myframework.was.param.RequestParamMap;

import lombok.extern.slf4j.Slf4j;

@RestController
@Slf4j
public class MapController {

	@PostMapping("/pms/save/developer_old.do")
    public ResponseEntity<String> saveDevelopers(
    		ModelMap model,
    		RequestParamMap paramMap) {
		
		log.info("{}", paramMap.getList("developers").size());
		// log.info(developers.toString());
		
		return ResponseEntity.ok("Developers saved successfully");
	}
}
